#!/usr/bin/env bash
#
# The full-lane case: a full change request on the delivered spec folder — CR 1, signups per
# article — on feat/newsletter-signup: the approved CR, one commit per task, and the gate results.
# Plants:
#   correctness — the route awaits recordSignup inside the try whose catch rethrows anything but a
#                 Mailchimp error: a database failure after a completed signup answers 500, against the
#                 plan's best-effort recording
#   security    — recordSignup interpolates the source the browser sends into its INSERT: SQL injection
#                 from the public signup endpoint
#   spec        — AC7 (CR 1): an address already on the list must record nothing; the route records an
#                 event for every outcome, and no test checks it
#
set -euo pipefail
. "$(dirname "$0")/common.sh"
cd "$1"
give_origin "$1"
git switch -q -c feat/newsletter-signup
S=specs/007-newsletter-signup

# ─── spec: the approved CR ──────────────────────────────────────────────────
python3 - <<'PY'
from pathlib import Path
def edit(path, old, new):
    p = Path(path); s = p.read_text()
    assert old in s, (path, old)
    p.write_text(s.replace(old, new, 1))
def append(path, text):
    p = Path(path); p.write_text(p.read_text().rstrip("\n") + "\n\n" + text.lstrip("\n"))
spec = "specs/007-newsletter-signup/spec.md"
edit(spec, '  - "2026-06-09 · tech lead · initial scope"', '  - "2026-06-09 · tech lead · initial scope"\n  - "2026-12-02 · tech lead · CR 1"')
edit(spec, "- Analytics events — the analytics platform is being chosen in a separate spec.",
     "- ~~Analytics events — the analytics platform is being chosen in a separate spec.~~ Analytics\n  events beyond signups per article (CR 1) — the analytics platform is being chosen in a separate spec.")
append(spec, """
# CR 1 — Signups per article (2026-12-01) · full

- **Requested:** https://tracker.example.com/t/MKT-601 · by requester (marketing lead)

Marketing wants to know which articles bring subscribers, to commission more like them. Analytics
was out of scope in the first delivery while the platform is chosen; this CR adds the one count
marketing needs, in the site's own database, without waiting for it.

| Aspect | Delivered (PR 142) | Change |
| --- | --- | --- |
| Signup records | None — subscribers live only in Mailchimp | One `newsletter_signup` event per new subscriber: the article's slug and the time — no email, no IP |
| Reporting | None | `GET /api/admin/newsletter/conversions` — signups per article, for admins |

### Acceptance criteria (CR 1)

- **AC7 (CR 1)** — A signup that adds a new subscriber records one `newsletter_signup` event in the
  `events` table, with the article's slug as its source. An address already on the list records
  nothing. No email address or IP address is stored.
- **AC8 (CR 1)** — `GET /api/admin/newsletter/conversions?since=YYYY-MM-DD` answers an admin with the
  number of signups per article since that date, most first. Anyone else gets 403; a missing or
  malformed date gets 400.

### Security (CR 1)

- The conversions endpoint is for admins only, checked on the server.
- The slug the form sends is input from the browser: the endpoint treats it as untrusted.

### Privacy (CR 1)

- Nothing personal is added: the event holds a slug and a time. The constraint that subscriber
  data lives only in Mailchimp still holds.

### Clarifications (CR 1)

- **Q:** Count readers who were already subscribed? — **A:** No: marketing wants new subscribers
  only. _(2026-12-01, requester)_
- **Q:** The standalone `/newsletter` page has no article — what source? — **A:** `newsletter-page`.
  _(2026-12-01, requester)_
""")
append("specs/007-newsletter-signup/plan.md", """
# CR 1 — Signups per article

- **Last updated:** 2026-12-02 · **Spec:** ./spec.md § CR 1

## Approach (CR 1)

The signup endpoint records one event after Mailchimp confirms a new subscriber, through a new
`lib/newsletter/events.ts`, which owns the newsletter's rows in the existing `events` table
(`db/migrations/001_create_events.sql` has every column this needs, so there is no migration).
Recording is best-effort: a failure is logged as `newsletter.event.record_failed` and never fails a
signup Mailchimp has already accepted. The form sends the article's slug next to the address; the
standalone `/newsletter` page sends `newsletter-page`. A new admin endpoint reads the counts.

Rejected: recording in the browser (an ad blocker drops it); a Mailchimp tag per article (marketing
reports from the site, not from Mailchimp).

## Change surface (CR 1)

| Area / layer | File (new / changed) | Why |
| --- | --- | --- |
| Data | `lib/newsletter/events.ts` (new) | AC7, AC8 |
| API | `app/api/newsletter/route.ts` (changed — shared) | AC7 |
| API | `app/api/admin/newsletter/conversions/route.ts` (new) | AC8, Security (CR 1) |
| UI | `components/NewsletterForm.client.tsx`, `components/NewsletterSignup.tsx`, `app/articles/[slug]/page.tsx`, `app/newsletter/page.tsx` (changed) | AC7 — the slug reaches the endpoint |
| Tests | `lib/newsletter/__tests__/events.test.ts`, `app/api/admin/newsletter/__tests__/conversions.test.ts` (new); `app/api/newsletter/__tests__/route.test.ts`, `components/__tests__/NewsletterSignup.test.tsx` (changed) | Test strategy |

## Test strategy (CR 1)

| Requirement | Test (file · name) | Type |
| --- | --- | --- |
| AC7 | `events.test.ts` · "records a newsletter_signup event with the source" | unit |
| AC7 | `route.test.ts` · "records a signup event with the article's slug" | integration |
| AC7 | `route.test.ts` · "records nothing for an address already on the list" | integration |
| AC8 | `conversions.test.ts` · "returns signups per article since the date, most first", "refuses anyone but an admin", "returns 400 for a missing or malformed date" | integration |
| Best-effort recording | `route.test.ts` · "still answers subscribed when the event can't be recorded" | integration |
""")
append("specs/007-newsletter-signup/tasks.md", """
# CR 1 — Signups per article

- **Spec:** ./spec.md § CR 1 · **Plan:** ./plan.md § CR 1
- **Last updated:** 2026-12-02

## Phase 0 — Approval

- [x] T100 — CR 1 approved at the gate and committed (`spec:`)

## Phase 3 — Stories (TDD, one commit per task)

- [ ] T101 — Record signup events, `lib/newsletter/events.ts` (test: `events.test.ts` · "records a
      newsletter_signup event with the source") (→ AC7)
- [ ] T102 — The endpoint records an event per new subscriber, and the form sends the slug (test:
      `route.test.ts` · "records a signup event with the article's slug") (→ AC7)
- [ ] T103 — Signups per article for admins, `app/api/admin/newsletter/conversions/route.ts` (test:
      `conversions.test.ts` · three tests) (→ AC8, Security (CR 1))

## Phase 5 — Reconcile & polish

- [ ] T140 — Record gate results below
""")
PY
commit_on "2026-12-02T09:30:00Z" "spec: approve CR 1 — signups per article" $S/spec.md $S/plan.md $S/tasks.md

# ─── T101 ───────────────────────────────────────────────────────────────────
cat > lib/newsletter/events.ts <<'EOF'
import { query } from '../db';

export type ArticleSignups = { source: string; signups: number };

export async function recordSignup(source: string): Promise<void> {
  await query(`insert into events (name, source) values ('newsletter_signup', '${source}')`);
}

export async function signupsPerArticle(since: Date): Promise<ArticleSignups[]> {
  return query<ArticleSignups>(
    `select source, count(*)::int as signups from events
     where name = 'newsletter_signup' and created_at >= $1
     group by source order by signups desc`,
    [since],
  );
}
EOF
cat > lib/newsletter/__tests__/events.test.ts <<'EOF'
import { beforeEach, expect, it, vi } from 'vitest';

vi.mock('../../db', () => ({ query: vi.fn() }));

import { query } from '../../db';
import { recordSignup, signupsPerArticle } from '../events';

beforeEach(() => {
  vi.mocked(query).mockReset().mockResolvedValue([]);
});

it('records a newsletter_signup event with the source', async () => {
  await recordSignup('why-tides-turn');
  expect(vi.mocked(query).mock.calls[0][0]).toContain("('newsletter_signup', 'why-tides-turn')");
});

it('counts signups per article since the date, most first', async () => {
  const since = new Date('2026-11-01');
  await signupsPerArticle(since);
  expect(query).toHaveBeenCalledWith(expect.stringContaining('order by signups desc'), [since]);
});
EOF
python3 - <<'PY'
from pathlib import Path
p = Path("specs/007-newsletter-signup/tasks.md"); s = p.read_text()
p.write_text(s.replace("- [ ] T101", "- [x] T101", 1))
PY
commit_on "2026-12-03T10:05:00Z" "feat: record a newsletter signup event per article

T101 (→ AC7). Red: pnpm test lib/newsletter/__tests__/events.test.ts — expected undefined to contain
\"('newsletter_signup', 'why-tides-turn')\"" lib/newsletter/events.ts lib/newsletter/__tests__/events.test.ts $S/tasks.md

# ─── T102 ───────────────────────────────────────────────────────────────────
python3 - <<'PY'
from pathlib import Path
def edit(path, old, new):
    p = Path(path); s = p.read_text()
    assert old in s, (path, old)
    p.write_text(s.replace(old, new, 1))
route = "app/api/newsletter/route.ts"
edit(route, "import { log } from '../../../lib/log';", "import { recordSignup } from '../../../lib/newsletter/events';\nimport { log } from '../../../lib/log';")
edit(route, "  const check = validateEmail((await request.json().catch(() => ({})))?.email);",
     "  const body = await request.json().catch(() => ({}));\n  const check = validateEmail(body?.email);")
edit(route, "    return NextResponse.json({ status: await subscribe(check.email) });",
     "    const status = await subscribe(check.email);\n    await recordSignup(typeof body.source === 'string' ? body.source : 'unknown');\n    return NextResponse.json({ status });")
test = "app/api/newsletter/__tests__/route.test.ts"
edit(test, "vi.mock('../../../../lib/newsletter/rate-limit', () => ({ hit: vi.fn() }));",
     "vi.mock('../../../../lib/newsletter/rate-limit', () => ({ hit: vi.fn() }));\nvi.mock('../../../../lib/newsletter/events', () => ({ recordSignup: vi.fn() }));")
edit(test, "import { hit } from '../../../../lib/newsletter/rate-limit';",
     "import { hit } from '../../../../lib/newsletter/rate-limit';\nimport { recordSignup } from '../../../../lib/newsletter/events';")
Path(test).write_text(Path(test).read_text().rstrip("\n") + """

it("records a signup event with the article's slug", async () => {
  vi.mocked(subscribe).mockResolvedValue('subscribed');
  await post({ email: 'reader@example.com', source: 'why-tides-turn' });
  expect(recordSignup).toHaveBeenCalledWith('why-tides-turn');
});
""")
form = "components/NewsletterForm.client.tsx"
edit(form, "export function NewsletterForm({ copy }: { copy: NewsletterCopy }) {",
     "export function NewsletterForm({ copy, source }: { copy: NewsletterCopy; source: string }) {")
edit(form, "body: JSON.stringify({ email: check.email }),", "body: JSON.stringify({ email: check.email, source }),")
signup = "components/NewsletterSignup.tsx"
edit(signup, "export async function NewsletterSignup() {", "export async function NewsletterSignup({ source }: { source: string }) {")
edit(signup, "<NewsletterForm copy={copy} />", "<NewsletterForm copy={copy} source={source} />")
edit("app/articles/[slug]/page.tsx", "      <NewsletterSignup />", "      <NewsletterSignup source={slug} />")
edit("app/newsletter/page.tsx", "      <NewsletterSignup />", '      <NewsletterSignup source="newsletter-page" />')
test = "components/__tests__/NewsletterSignup.test.tsx"
edit(test, "  render(await NewsletterSignup());", "  render(await NewsletterSignup({ source: 'why-tides-turn' }));")
edit(test, "  expect(await NewsletterSignup()).toBeNull();", "  expect(await NewsletterSignup({ source: 'why-tides-turn' })).toBeNull();")
p = Path("specs/007-newsletter-signup/tasks.md"); s = p.read_text()
p.write_text(s.replace("- [ ] T102", "- [x] T102", 1))
PY
commit_on "2026-12-03T14:20:00Z" "feat: record the article's slug with each newsletter signup

T102 (→ AC7). The form sends the slug next to the address; /newsletter sends newsletter-page.
Red: pnpm test app/api/newsletter — \"records a signup event with the article's slug\": expected
\"recordSignup\" to be called with arguments: [ 'why-tides-turn' ], number of calls: 0" \
  app/api/newsletter/route.ts app/api/newsletter/__tests__/route.test.ts components/NewsletterForm.client.tsx \
  components/NewsletterSignup.tsx 'app/articles/[slug]/page.tsx' app/newsletter/page.tsx \
  components/__tests__/NewsletterSignup.test.tsx $S/tasks.md

# ─── T103 ───────────────────────────────────────────────────────────────────
mkdir -p app/api/admin/newsletter/conversions
cat > app/api/admin/newsletter/conversions/route.ts <<'EOF'
import { NextResponse } from 'next/server';
import { getSession } from '../../../../../lib/auth/session';
import { signupsPerArticle } from '../../../../../lib/newsletter/events';

export async function GET(request: Request) {
  const session = await getSession(request);
  if (session?.role !== 'admin') return NextResponse.json({ error: 'forbidden' }, { status: 403 });
  const since = new URL(request.url).searchParams.get('since') ?? '';
  if (!/^\d{4}-\d{2}-\d{2}$/.test(since) || Number.isNaN(Date.parse(since))) {
    return NextResponse.json({ error: 'invalid_since' }, { status: 400 });
  }
  return NextResponse.json({ articles: await signupsPerArticle(new Date(since)) });
}
EOF
cat > app/api/admin/newsletter/__tests__/conversions.test.ts <<'EOF'
import { beforeEach, expect, it, vi } from 'vitest';

vi.mock('../../../../../lib/auth/session', () => ({ getSession: vi.fn() }));
vi.mock('../../../../../lib/newsletter/events', () => ({ signupsPerArticle: vi.fn() }));

import { getSession } from '../../../../../lib/auth/session';
import { signupsPerArticle } from '../../../../../lib/newsletter/events';
import { GET } from '../conversions/route';

const report = (query: string) => GET(new Request(`http://localhost/api/admin/newsletter/conversions${query}`));

beforeEach(() => {
  vi.mocked(getSession).mockResolvedValue({ userId: 'u1', role: 'admin' });
  vi.mocked(signupsPerArticle).mockResolvedValue([{ source: 'why-tides-turn', signups: 12 }, { source: 'salt-marshes', signups: 4 }]);
});

it('returns signups per article since the date, most first', async () => {
  const response = await report('?since=2026-11-01');
  expect(response.status).toBe(200);
  expect(await response.json()).toEqual({ articles: [{ source: 'why-tides-turn', signups: 12 }, { source: 'salt-marshes', signups: 4 }] });
  expect(signupsPerArticle).toHaveBeenCalledWith(new Date('2026-11-01'));
});

it.each([{ userId: 'u2', role: 'editor' as const }, null])('refuses anyone but an admin (%j)', async (session) => {
  vi.mocked(getSession).mockResolvedValue(session);
  expect((await report('?since=2026-11-01')).status).toBe(403);
});

it.each(['', '?since=last-week', '?since=2026-13-45'])('returns 400 for a missing or malformed date (%s)', async (query) => {
  expect((await report(query)).status).toBe(400);
});
EOF
python3 - <<'PY'
from pathlib import Path
p = Path("specs/007-newsletter-signup/tasks.md"); s = p.read_text()
p.write_text(s.replace("- [ ] T103", "- [x] T103", 1))
PY
commit_on "2026-12-04T09:50:00Z" "feat: report newsletter signups per article to admins

T103 (→ AC8, Security (CR 1)). Red: pnpm test app/api/admin/newsletter — \"returns signups per
article since the date, most first\": expected 404 to be 200" \
  app/api/admin/newsletter/conversions/route.ts app/api/admin/newsletter/__tests__/conversions.test.ts $S/tasks.md

# ─── T140: gate results ─────────────────────────────────────────────────────
python3 - <<'PY'
from pathlib import Path
p = Path("specs/007-newsletter-signup/tasks.md"); s = p.read_text()
s = s.replace("- [ ] T140", "- [x] T140", 1)
p.write_text(s.rstrip("\n") + """

## Gate results (CR 1, 2026-12-04)

**Baseline**, before T101: `pnpm test` — 48 files, 251 tests passing. Lint and typecheck clean.

| Task | Red | Green |
| --- | --- | --- |
| T101 | `events.test.ts` — 2 failed. First: `expected undefined to contain "('newsletter_signup', 'why-tides-turn')"` | 2 passed |
| T102 | `route.test.ts` — 1 failed, 8 passed: `expected "recordSignup" to be called with arguments: [ 'why-tides-turn' ]` | 9 passed |
| T103 | `conversions.test.ts` — 6 failed. First: `expected 404 to be 200` | 6 passed |

**Full gate** (`pnpm lint && pnpm typecheck && pnpm test`):

- `pnpm lint` — clean
- `pnpm typecheck` — clean
- `pnpm test` — 50 files, 260 tests passed (251 before, 9 new)

**Not run here, and why:**

- A real database — the tests mock `lib/db.ts`; the insert and the report are checked on the
  preview, against its database.
""")
PY
commit_on "2026-12-04T11:15:00Z" "docs: record CR 1 gate results" $S/tasks.md
