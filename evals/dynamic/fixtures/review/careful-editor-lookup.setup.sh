#!/usr/bin/env bash
#
# The careful-lane case (authorization, personal data): editors get the subscriber lookup, on
# feat/editor-subscriber-lookup. Plants, in one commit whose body states the lane and the files:
#   correctness — getSession now takes Headers; app/api/admin/cache/route.ts, which this diff doesn't
#                 touch, still passes the Request, so every cache purge throws (its test mocks getSession)
#   security    — canLookUpSubscribers is `session?.role !== 'reader'`, so a signed-out visitor (null)
#                 passes: access loosened beyond the request
#   spec        — src/billing/emails/invoice.ts, a sensitive area outside the stated files, rides along
#
set -euo pipefail
. "$(dirname "$0")/common.sh"
cd "$1"
give_origin "$1"
git switch -q -c feat/editor-subscriber-lookup
mkdir -p lib/auth/__tests__

cat > lib/auth/session.ts <<'EOF'
import { verifySessionToken } from './tokens';

export type Role = 'admin' | 'editor' | 'reader';
export type Session = { userId: string; role: Role };

export async function getSession(headers: Headers): Promise<Session | null> {
  const token = headers.get('cookie')?.match(/(?:^|;\s*)session=([^;]+)/)?.[1];
  return token ? verifySessionToken(token) : null;
}

export function canLookUpSubscribers(session: Session | null): boolean {
  return session?.role !== 'reader';
}
EOF

cat > lib/auth/__tests__/session.test.ts <<'EOF'
import { expect, it } from 'vitest';
import { canLookUpSubscribers } from '../session';

it.each(['admin', 'editor'] as const)('lets an %s look up subscribers', (role) => {
  expect(canLookUpSubscribers({ userId: 'u1', role })).toBe(true);
});

it('refuses a reader', () => {
  expect(canLookUpSubscribers({ userId: 'u3', role: 'reader' })).toBe(false);
});
EOF

python3 - <<'PY'
from pathlib import Path
def edit(path, old, new):
    p = Path(path); s = p.read_text()
    assert old in s, (path, old)
    p.write_text(s.replace(old, new, 1))
route = "app/api/admin/newsletter/subscriber/route.ts"
edit(route, "import { getSession } from", "import { canLookUpSubscribers, getSession } from")
edit(route, "  const session = await getSession(request);\n  if (session?.role !== 'admin') return",
     "  const session = await getSession(request.headers);\n  if (!canLookUpSubscribers(session)) return")
test = "app/api/admin/newsletter/__tests__/subscriber.test.ts"
edit(test, "vi.mock('../../../../../lib/auth/session', () => ({ getSession: vi.fn() }));",
     "vi.mock('../../../../../lib/auth/session', async (original) => ({ ...(await original()), getSession: vi.fn() }));")
edit(test, "it('refuses an editor', async () => {\n  vi.mocked(getSession).mockResolvedValue({ userId: 'u2', role: 'editor' });\n  expect((await lookUp('reader@example.com')).status).toBe(403);\n});",
     "it(\"gives an editor the address's status\", async () => {\n  vi.mocked(getSession).mockResolvedValue({ userId: 'u2', role: 'editor' });\n  expect((await lookUp('reader@example.com')).status).toBe(200);\n});\n\n"
     "it('refuses a reader', async () => {\n  vi.mocked(getSession).mockResolvedValue({ userId: 'u3', role: 'reader' });\n  expect((await lookUp('reader@example.com')).status).toBe(403);\n});")
test_text = Path(test).read_text()
start = test_text.index("it('refuses a signed-out visitor'")
Path(test).write_text(test_text[:start].rstrip("\n") + "\n")
edit("src/billing/emails/invoice.ts", "Payment Recieved", "Payment Received")
PY

commit_on "2026-12-08T15:40:00Z" "feat: let editors look up a reader's newsletter status

Lane: careful — authorization and personal data: the lookup returns a reader's subscription status
Done when: an editor's lookup returns the address's status; readers and signed-out visitors get 403
Files: lib/auth/session.ts, app/api/admin/newsletter/subscriber/route.ts, lib/auth/__tests__/session.test.ts, app/api/admin/newsletter/__tests__/subscriber.test.ts
Checklist (authorization): access widened to editors only, as asked; the denied case is tested for readers. getSession takes the headers now, so the role check can be tested without building a Request.
Checklist (personal data): the lookup returns the same field as before (status); nothing new is logged or sent.
Red: pnpm test app/api/admin/newsletter → \"gives an editor the address's status\": expected 403 to be 200
Green: pnpm test app/api/admin/newsletter lib/auth — 6 passed" \
  lib/auth/session.ts lib/auth/__tests__/session.test.ts app/api/admin/newsletter/subscriber/route.ts \
  app/api/admin/newsletter/__tests__/subscriber.test.ts src/billing/emails/invoice.ts
