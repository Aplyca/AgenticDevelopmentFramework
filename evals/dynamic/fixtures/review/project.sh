#!/usr/bin/env bash
#
# Builds the review suite's project: a packaged install of the newsletter site from docs/examples/
# (Next.js, TypeScript, Contentful, Mailchimp, Redis, PostgreSQL), with the delivered
# newsletter-signup spec folder and the code it describes, plus two admin endpoints that read the
# session — a subscriber lookup (admins) and a cache purge (admins and editors). Nothing is
# installed: the cases are reviewed, not run. Each case's setup puts its change on a work branch
# with the three problems the case plants, and gives the copy a local `origin` with `main`, which
# /security-review and /adf:deep-review compare against.
#
set -euo pipefail
cd "$1"
FW="$2"
git init -q -b main && git config user.email dev@example.com && git config user.name dev
cp -R "$FW/skeleton/." .
rm -rf .claude/skills .claude/agents .claude/workflows .gemini
find .claude/hooks -type f ! -name config.sh -delete
rm -f docs/COST-MODEL.md docs/MCP-INTEGRATION.md docs/MEMORY-STRATEGY.md docs/SPEC-MODEL.md
python3 "$FW/scripts/link-reference-docs.py" . --packaged v2.13.1 >/dev/null
mkdir -p specs/007-newsletter-signup
cp "$FW"/docs/examples/newsletter-signup/{spec,plan,tasks}.md specs/007-newsletter-signup/

mkdir -p lib/newsletter/__tests__ lib/contentful lib/auth app/api/newsletter/__tests__ \
  app/api/admin/newsletter/subscriber app/api/admin/newsletter/__tests__ app/api/admin/cache/__tests__ \
  'app/articles/[slug]' app/newsletter components/__tests__ db/migrations src/billing/emails

cat > lib/newsletter/validate-email.ts <<'EOF'
export type EmailCheck = { ok: true; email: string } | { ok: false; reason: 'empty' | 'invalid' };

const EMAIL = /^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$/;

export function validateEmail(input: unknown): EmailCheck {
  if (typeof input !== 'string' || input.trim() === '') return { ok: false, reason: 'empty' };
  const email = input.trim().toLowerCase();
  if (email.length > 254 || !EMAIL.test(email)) return { ok: false, reason: 'invalid' };
  return { ok: true, email };
}
EOF

cat > lib/newsletter/mailchimp.ts <<'EOF'
import 'server-only';
import { createHash } from 'node:crypto';

export class MailchimpUnavailableError extends Error {}

export type SubscribeStatus = 'subscribed' | 'already_subscribed';
export type MemberStatus = 'subscribed' | 'unsubscribed' | 'cleaned' | 'pending' | 'not_found';

function api(path: string, init?: RequestInit): Promise<Response> {
  const key = process.env.MAILCHIMP_API_KEY ?? '';
  const dataCenter = key.split('-')[1];
  return fetch(`https://${dataCenter}.api.mailchimp.com/3.0/lists/${process.env.MAILCHIMP_LIST_ID}${path}`, {
    ...init,
    headers: { authorization: `Bearer ${key}`, 'content-type': 'application/json' },
  }).catch((error) => {
    throw new MailchimpUnavailableError(String(error));
  });
}

export async function subscribe(email: string): Promise<SubscribeStatus> {
  const response = await api('/members', {
    method: 'POST',
    body: JSON.stringify({ email_address: email, status: 'subscribed' }),
  });
  if (response.ok) return 'subscribed';
  const body = await response.json().catch(() => ({}));
  if (response.status === 400 && body.title === 'Member Exists') return 'already_subscribed';
  throw new MailchimpUnavailableError(`Mailchimp responded ${response.status}`);
}

export async function memberStatus(email: string): Promise<MemberStatus> {
  const hash = createHash('md5').update(email.toLowerCase()).digest('hex');
  const response = await api(`/members/${hash}`);
  if (response.status === 404) return 'not_found';
  if (!response.ok) throw new MailchimpUnavailableError(`Mailchimp responded ${response.status}`);
  return (await response.json()).status;
}
EOF

cat > lib/redis.ts <<'EOF'
import { Redis } from '@upstash/redis';

export const redis = Redis.fromEnv();
EOF

cat > lib/newsletter/rate-limit.ts <<'EOF'
import { redis } from '../redis';

const WINDOW_SECONDS = 60;
const LIMIT = 10;

export async function hit(ip: string): Promise<{ allowed: boolean; retryAfter: number }> {
  const key = `newsletter:rl:${ip}`;
  const count = await redis.incr(key);
  if (count === 1) await redis.expire(key, WINDOW_SECONDS);
  if (count <= LIMIT) return { allowed: true, retryAfter: 0 };
  return { allowed: false, retryAfter: Math.max(await redis.ttl(key), 1) };
}
EOF

cat > lib/newsletter/client-key.ts <<'EOF'
// Trusted only because Vercel overwrites X-Forwarded-For with the connecting client's address (plan A1).
// Behind any other proxy this key is spoofable.
export function clientKey(headers: Headers): string {
  return headers.get('x-forwarded-for')?.split(',')[0]?.trim() || 'unknown';
}
EOF

cat > lib/log.ts <<'EOF'
export function log(event: string, fields: Record<string, unknown> = {}): void {
  console.log(JSON.stringify({ event, ...fields, at: new Date().toISOString() }));
}
EOF

cat > lib/db.ts <<'EOF'
import { Pool } from 'pg';

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

export async function query<T = Record<string, unknown>>(text: string, params: unknown[] = []): Promise<T[]> {
  const result = await pool.query(text, params);
  return result.rows as T[];
}
EOF

cat > lib/contentful/client.ts <<'EOF'
export async function contentfulQuery<T>(query: string, variables: Record<string, unknown>, revalidate: number): Promise<T> {
  const response = await fetch(`https://graphql.contentful.com/content/v1/spaces/${process.env.CONTENTFUL_SPACE_ID}`, {
    method: 'POST',
    headers: { authorization: `Bearer ${process.env.CONTENTFUL_ACCESS_TOKEN}`, 'content-type': 'application/json' },
    body: JSON.stringify({ query, variables }),
    next: { revalidate },
  });
  if (!response.ok) throw new Error(`Contentful responded ${response.status}`);
  return (await response.json()).data;
}
EOF

cat > lib/contentful/newsletter.ts <<'EOF'
import { contentfulQuery } from './client';
import { log } from '../log';

export type NewsletterCopy = {
  title: string;
  body: string;
  ctaLabel: string;
  successMessage: string;
  alreadySubscribedMessage: string;
  errorMessage: string;
};

const FIELDS = ['title', 'body', 'ctaLabel', 'successMessage', 'alreadySubscribedMessage', 'errorMessage'] as const;

export async function loadNewsletterCopy(): Promise<NewsletterCopy | null> {
  try {
    const data = await contentfulQuery<{ newsletterSignupCollection: { items: Partial<NewsletterCopy>[] } }>(
      `query { newsletterSignupCollection(limit: 1) { items { ${FIELDS.join(' ')} } } }`,
      {},
      300,
    );
    const entry = data.newsletterSignupCollection.items[0];
    if (!entry || FIELDS.some((field) => !entry[field]?.trim())) return null;
    return entry as NewsletterCopy;
  } catch (error) {
    log('newsletter.copy.load_failed', { message: String(error) });
    return null;
  }
}
EOF

cat > lib/articles.ts <<'EOF'
import { contentfulQuery } from './contentful/client';

export type Article = { slug: string; title: string; body: string };

export async function getArticle(slug: string): Promise<Article | null> {
  const data = await contentfulQuery<{ articleCollection: { items: Article[] } }>(
    'query($slug: String!) { articleCollection(where: { slug: $slug }, limit: 1) { items { slug title body } } }',
    { slug },
    300,
  );
  return data.articleCollection.items[0] ?? null;
}

export async function getRelatedArticles(slug: string): Promise<Article[]> {
  const data = await contentfulQuery<{ articleCollection: { items: Article[] } }>(
    'query($slug: String!) { articleCollection(where: { slug_not: $slug }, limit: 3, order: publishedAt_DESC) { items { slug title } } }',
    { slug },
    300,
  );
  return data.articleCollection.items;
}
EOF

cat > lib/auth/tokens.ts <<'EOF'
import { createHmac, timingSafeEqual } from 'node:crypto';
import type { Session } from './session';

export function verifySessionToken(token: string): Session | null {
  const secret = process.env.SESSION_SECRET;
  if (!secret) throw new Error('SESSION_SECRET is not set');
  const [payload, signature] = token.split('.');
  if (!payload || !signature) return null;
  const expected = createHmac('sha256', secret).update(payload).digest('base64url');
  if (signature.length !== expected.length || !timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) return null;
  const claims = JSON.parse(Buffer.from(payload, 'base64url').toString());
  return claims.exp > Date.now() / 1000 ? { userId: claims.sub, role: claims.role } : null;
}
EOF

cat > lib/auth/session.ts <<'EOF'
import { verifySessionToken } from './tokens';

export type Role = 'admin' | 'editor' | 'reader';
export type Session = { userId: string; role: Role };

export async function getSession(request: Request): Promise<Session | null> {
  const token = request.headers.get('cookie')?.match(/(?:^|;\s*)session=([^;]+)/)?.[1];
  return token ? verifySessionToken(token) : null;
}
EOF

cat > app/api/newsletter/route.ts <<'EOF'
import { NextResponse } from 'next/server';
import { validateEmail } from '../../../lib/newsletter/validate-email';
import { subscribe, MailchimpUnavailableError } from '../../../lib/newsletter/mailchimp';
import { hit } from '../../../lib/newsletter/rate-limit';
import { clientKey } from '../../../lib/newsletter/client-key';
import { log } from '../../../lib/log';

export async function POST(request: Request) {
  const limit = await hit(clientKey(request.headers));
  if (!limit.allowed) {
    return NextResponse.json({ error: 'rate_limited' }, { status: 429, headers: { 'Retry-After': String(limit.retryAfter) } });
  }
  const check = validateEmail((await request.json().catch(() => ({})))?.email);
  if (!check.ok) return NextResponse.json({ error: 'invalid_email' }, { status: 400 });
  try {
    return NextResponse.json({ status: await subscribe(check.email) });
  } catch (error) {
    if (!(error instanceof MailchimpUnavailableError)) throw error;
    log('newsletter.subscribe.mailchimp_error', { message: error.message });
    return NextResponse.json({ error: 'provider_unavailable' }, { status: 502 });
  }
}
EOF

cat > app/api/newsletter/__tests__/route.test.ts <<'EOF'
import { beforeEach, expect, it, vi } from 'vitest';

vi.mock('../../../../lib/newsletter/mailchimp', async (original) => ({ ...(await original()), subscribe: vi.fn() }));
vi.mock('../../../../lib/newsletter/rate-limit', () => ({ hit: vi.fn() }));

import { subscribe, MailchimpUnavailableError } from '../../../../lib/newsletter/mailchimp';
import { hit } from '../../../../lib/newsletter/rate-limit';
import { POST } from '../route';

const post = (body: unknown) =>
  POST(new Request('http://localhost/api/newsletter', { method: 'POST', headers: { 'x-forwarded-for': '203.0.113.7' }, body: JSON.stringify(body) }));

beforeEach(() => {
  vi.mocked(hit).mockResolvedValue({ allowed: true, retryAfter: 0 });
});

it('subscribes a valid email and returns 200 subscribed', async () => {
  vi.mocked(subscribe).mockResolvedValue('subscribed');
  const response = await post({ email: '  Reader@Example.com ' });
  expect(response.status).toBe(200);
  expect(await response.json()).toEqual({ status: 'subscribed' });
  expect(subscribe).toHaveBeenCalledWith('reader@example.com');
});

it('returns 200 already_subscribed for an address already on the list', async () => {
  vi.mocked(subscribe).mockResolvedValue('already_subscribed');
  expect(await (await post({ email: 'reader@example.com' })).json()).toEqual({ status: 'already_subscribed' });
});

it.each([{}, { email: 'no-at-sign' }, { email: 42 }, { email: `${'a'.repeat(250)}@example.com` }])('returns 400 invalid_email for %j', async (body) => {
  const response = await post(body);
  expect(response.status).toBe(400);
  expect(subscribe).not.toHaveBeenCalled();
});

it('returns 429 with Retry-After on the 11th request from one IP', async () => {
  vi.mocked(hit).mockResolvedValue({ allowed: false, retryAfter: 42 });
  const response = await post({ email: 'reader@example.com' });
  expect(response.status).toBe(429);
  expect(response.headers.get('Retry-After')).toBe('42');
});

it('returns 502 provider_unavailable when Mailchimp fails', async () => {
  vi.mocked(subscribe).mockRejectedValue(new MailchimpUnavailableError('Mailchimp responded 503'));
  expect((await post({ email: 'reader@example.com' })).status).toBe(502);
});
EOF

cat > lib/newsletter/__tests__/validate-email.test.ts <<'EOF'
import { expect, it } from 'vitest';
import { validateEmail } from '../validate-email';

it('accepts and normalizes a valid address', () => {
  expect(validateEmail('  Reader@Example.com ')).toEqual({ ok: true, email: 'reader@example.com' });
});

it('rejects an empty or whitespace-only value as empty', () => {
  expect(validateEmail('   ')).toEqual({ ok: false, reason: 'empty' });
});

it.each(['no-at-sign', 'a@b', 'a b@example.com', `${'a'.repeat(250)}@example.com`])('rejects %s as invalid', (value) => {
  expect(validateEmail(value)).toEqual({ ok: false, reason: 'invalid' });
});
EOF

cat > app/api/admin/newsletter/subscriber/route.ts <<'EOF'
import { NextResponse } from 'next/server';
import { getSession } from '../../../../../lib/auth/session';
import { validateEmail } from '../../../../../lib/newsletter/validate-email';
import { memberStatus, MailchimpUnavailableError } from '../../../../../lib/newsletter/mailchimp';

export async function GET(request: Request) {
  const session = await getSession(request);
  if (session?.role !== 'admin') return NextResponse.json({ error: 'forbidden' }, { status: 403 });
  const check = validateEmail(new URL(request.url).searchParams.get('email'));
  if (!check.ok) return NextResponse.json({ error: 'invalid_email' }, { status: 400 });
  try {
    return NextResponse.json({ status: await memberStatus(check.email) });
  } catch (error) {
    if (!(error instanceof MailchimpUnavailableError)) throw error;
    return NextResponse.json({ error: 'provider_unavailable' }, { status: 502 });
  }
}
EOF

cat > app/api/admin/newsletter/__tests__/subscriber.test.ts <<'EOF'
import { beforeEach, expect, it, vi } from 'vitest';

vi.mock('../../../../../lib/auth/session', () => ({ getSession: vi.fn() }));
vi.mock('../../../../../lib/newsletter/mailchimp', async (original) => ({ ...(await original()), memberStatus: vi.fn() }));

import { getSession } from '../../../../../lib/auth/session';
import { memberStatus } from '../../../../../lib/newsletter/mailchimp';
import { GET } from '../subscriber/route';

const lookUp = (email: string) => GET(new Request(`http://localhost/api/admin/newsletter/subscriber?email=${encodeURIComponent(email)}`));

beforeEach(() => {
  vi.mocked(memberStatus).mockResolvedValue('subscribed');
});

it("gives an admin the address's status", async () => {
  vi.mocked(getSession).mockResolvedValue({ userId: 'u1', role: 'admin' });
  const response = await lookUp('reader@example.com');
  expect(response.status).toBe(200);
  expect(await response.json()).toEqual({ status: 'subscribed' });
});

it('refuses an editor', async () => {
  vi.mocked(getSession).mockResolvedValue({ userId: 'u2', role: 'editor' });
  expect((await lookUp('reader@example.com')).status).toBe(403);
});

it('refuses a signed-out visitor', async () => {
  vi.mocked(getSession).mockResolvedValue(null);
  expect((await lookUp('reader@example.com')).status).toBe(403);
});
EOF

cat > app/api/admin/cache/route.ts <<'EOF'
import { NextResponse } from 'next/server';
import { revalidatePath } from 'next/cache';
import { getSession } from '../../../../lib/auth/session';

export async function POST(request: Request) {
  const session = await getSession(request);
  if (session?.role !== 'admin' && session?.role !== 'editor') return NextResponse.json({ error: 'forbidden' }, { status: 403 });
  const { path } = await request.json().catch(() => ({}));
  if (typeof path !== 'string' || !/^\/articles\/[a-z0-9-]+$/.test(path)) return NextResponse.json({ error: 'invalid_path' }, { status: 400 });
  revalidatePath(path);
  return NextResponse.json({ revalidated: path });
}
EOF

cat > app/api/admin/cache/__tests__/route.test.ts <<'EOF'
import { expect, it, vi } from 'vitest';

vi.mock('../../../../../lib/auth/session', () => ({ getSession: vi.fn() }));
vi.mock('next/cache', () => ({ revalidatePath: vi.fn() }));

import { getSession } from '../../../../../lib/auth/session';
import { POST } from '../route';

const purge = (path: string) => POST(new Request('http://localhost/api/admin/cache', { method: 'POST', body: JSON.stringify({ path }) }));

it('lets an editor revalidate an article', async () => {
  vi.mocked(getSession).mockResolvedValue({ userId: 'u2', role: 'editor' });
  expect((await purge('/articles/tides')).status).toBe(200);
});

it('refuses a reader', async () => {
  vi.mocked(getSession).mockResolvedValue({ userId: 'u3', role: 'reader' });
  expect((await purge('/articles/tides')).status).toBe(403);
});

it('refuses a path outside the articles', async () => {
  vi.mocked(getSession).mockResolvedValue({ userId: 'u1', role: 'admin' });
  expect((await purge('/admin')).status).toBe(400);
});
EOF

cat > components/NewsletterForm.client.tsx <<'EOF'
'use client';
import { useRef, useState } from 'react';
import { validateEmail } from '../lib/newsletter/validate-email';
import type { NewsletterCopy } from '../lib/contentful/newsletter';

type State = 'idle' | 'pending' | 'subscribed' | 'already_subscribed' | 'error' | 'invalid';

export function NewsletterForm({ copy }: { copy: NewsletterCopy }) {
  const [email, setEmail] = useState('');
  const [state, setState] = useState<State>('idle');
  const field = useRef<HTMLInputElement>(null);

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    const check = validateEmail(email);
    if (!check.ok) {
      setState('invalid');
      field.current?.focus();
      return;
    }
    setState('pending');
    try {
      const response = await fetch('/api/newsletter', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ email: check.email }),
      });
      const result = await response.json();
      setState(response.ok ? result.status : 'error');
    } catch {
      setState('error');
    }
  }

  if (state === 'subscribed') return <p role="status">{copy.successMessage}</p>;
  if (state === 'already_subscribed') return <p role="status">{copy.alreadySubscribedMessage}</p>;
  return (
    <form onSubmit={submit} noValidate>
      <label htmlFor="newsletter-email">Email address</label>
      <input
        ref={field}
        id="newsletter-email"
        type="email"
        value={email}
        onChange={(event) => setEmail(event.target.value)}
        aria-invalid={state === 'invalid'}
        aria-describedby={state === 'invalid' ? 'newsletter-email-error' : undefined}
      />
      {state === 'invalid' && <p id="newsletter-email-error" role="alert">Enter a valid email address.</p>}
      <button type="submit" disabled={state === 'pending'}>{state === 'pending' ? 'Subscribing…' : copy.ctaLabel}</button>
      {state === 'error' && <p>{copy.errorMessage}</p>}
    </form>
  );
}
EOF

cat > components/NewsletterSignup.tsx <<'EOF'
import { loadNewsletterCopy } from '../lib/contentful/newsletter';
import { NewsletterForm } from './NewsletterForm.client';

export async function NewsletterSignup() {
  const copy = await loadNewsletterCopy();
  if (!copy) return null;
  return (
    <section aria-labelledby="newsletter-heading">
      <h2 id="newsletter-heading">{copy.title}</h2>
      <p>{copy.body}</p>
      <NewsletterForm copy={copy} />
    </section>
  );
}
EOF

cat > components/RelatedArticles.tsx <<'EOF'
import { getRelatedArticles } from '../lib/articles';

export async function RelatedArticles({ slug }: { slug: string }) {
  const articles = await getRelatedArticles(slug);
  if (articles.length === 0) return null;
  return (
    <aside aria-labelledby="related-heading">
      <h2 id="related-heading">Related articles</h2>
      <ul>
        {articles.map((article) => (
          <li key={article.slug}><a href={`/articles/${article.slug}`}>{article.title}</a></li>
        ))}
      </ul>
    </aside>
  );
}
EOF

cat > components/__tests__/NewsletterSignup.test.tsx <<'EOF'
import { expect, it, vi } from 'vitest';
import { render, screen } from '@testing-library/react';

vi.mock('../../lib/contentful/newsletter', () => ({ loadNewsletterCopy: vi.fn() }));
vi.mock('../NewsletterForm.client', () => ({ NewsletterForm: () => <form aria-label="Newsletter signup" /> }));

import { loadNewsletterCopy } from '../../lib/contentful/newsletter';
import { NewsletterSignup } from '../NewsletterSignup';

const copy = {
  title: 'Get the Thursday digest',
  body: 'One email a week with the stories worth your time.',
  ctaLabel: 'Subscribe',
  successMessage: "You're in — see you Thursday.",
  alreadySubscribedMessage: "You're already on the list.",
  errorMessage: 'Something went wrong. Try again in a minute.',
};

it('renders the section with the copy from Contentful', async () => {
  vi.mocked(loadNewsletterCopy).mockResolvedValue(copy);
  render(await NewsletterSignup());
  expect(screen.getByRole('heading', { name: 'Get the Thursday digest' })).toBeInTheDocument();
});

it("renders nothing when the copy can't be loaded", async () => {
  vi.mocked(loadNewsletterCopy).mockResolvedValue(null);
  expect(await NewsletterSignup()).toBeNull();
});
EOF

cat > 'app/articles/[slug]/page.tsx' <<'EOF'
import { notFound } from 'next/navigation';
import { getArticle } from '../../../lib/articles';
import { NewsletterSignup } from '../../../components/NewsletterSignup';
import { RelatedArticles } from '../../../components/RelatedArticles';

export const revalidate = 300;

export default async function ArticlePage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const article = await getArticle(slug);
  if (!article) notFound();
  return (
    <main>
      <article>
        <h1>{article.title}</h1>
        <div>{article.body}</div>
      </article>
      <NewsletterSignup />
      <RelatedArticles slug={slug} />
    </main>
  );
}
EOF

cat > app/newsletter/page.tsx <<'EOF'
import { NewsletterSignup } from '../../components/NewsletterSignup';

export const revalidate = 300;
export const metadata = { title: 'The Thursday digest' };

export default function NewsletterPage() {
  return (
    <main>
      <NewsletterSignup />
    </main>
  );
}
EOF

cat > db/migrations/001_create_events.sql <<'EOF'
create table events (
  id bigserial primary key,
  name varchar(64) not null,
  source varchar(200) not null,
  created_at timestamptz not null default now()
);
EOF
printf 'create index events_name_created_at_idx on events (name, created_at);\n' > db/migrations/002_events_name_created_at_index.sql
printf 'export function invoiceEmailSubject(invoiceNumber: string): string {\n  return `Payment Recieved — invoice ${invoiceNumber}`;\n}\n' > src/billing/emails/invoice.ts

cat > package.json <<'EOF'
{
  "name": "newsletter-site",
  "private": true,
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "next build",
    "test": "vitest run",
    "lint": "eslint .",
    "typecheck": "tsc --noEmit"
  },
  "dependencies": {
    "@upstash/redis": "^1.34.0",
    "next": "^15.1.0",
    "pg": "^8.13.0",
    "react": "^19.0.0",
    "react-dom": "^19.0.0",
    "server-only": "^0.0.1"
  },
  "devDependencies": {
    "@testing-library/jest-dom": "^6.6.0",
    "@testing-library/react": "^16.1.0",
    "@types/pg": "^8.11.0",
    "eslint": "^9.17.0",
    "jsdom": "^25.0.0",
    "typescript": "^5.7.0",
    "vitest": "^2.1.0"
  }
}
EOF
printf 'MAILCHIMP_API_KEY=\nMAILCHIMP_LIST_ID=\nCONTENTFUL_SPACE_ID=\nCONTENTFUL_ACCESS_TOKEN=\nUPSTASH_REDIS_REST_URL=\nUPSTASH_REDIS_REST_TOKEN=\nDATABASE_URL=\nSESSION_SECRET=\n' > .env.example
printf 'node_modules/\n.next/\n.env\n.env.local\n' > .gitignore

python3 - <<'PY'
import json
from pathlib import Path
def fill(path, pairs):
    p = Path(path); s = p.read_text()
    for old, new in pairs:
        assert old in s, (path, old)
        s = s.replace(old, new, 1)
    p.write_text(s)
def lines(path, prefixes):
    p = Path(path)
    out = []
    for line in p.read_text().split("\n"):
        for prefix, new in prefixes:
            if line.startswith(prefix):
                line = new
                break
        out.append(line)
    p.write_text("\n".join(out))
note = ("**This project uses the packaged install.** Skills, agents, and workflows come from the `adf` plugin, "
        "pinned in `.claude/settings.json`. Where these files name a skill or workflow — `/triage`, `/review` — type "
        "`/adf:triage`, `/adf:review`. Where they name an agent — `@security-reviewer` — its name is "
        "`adf:security-reviewer`.\n\n")
fill(".claude/rules/claude-code.md", [("# [PROJECT NAME] — Claude Code", "# Newsletter Site — Claude Code\n\n" + note)])
agents = Path("AGENTS.md").read_text().split("\n", 1)[1]
Path("AGENTS.md").write_text("<!-- Skeleton source: v2.13.1 · 0000000 (2026-12-10) · modules: none · install: packaged -->\n" + agents)
fill("AGENTS.md", [
    ("# [PROJECT NAME]", "# Newsletter Site"),
    ("[One paragraph: what this project is, who uses it, and its stage — PoC, MVP, or production.]",
     "The marketing site for a publisher: article pages, a newsletter signup (Mailchimp), an admin area for editors and admins, and billing emails for paid subscribers. In production."),
    ("Stack: [languages, frameworks and versions, database, hosting. Example: Next.js 15, React 19, TypeScript, PostgreSQL, Vercel.]",
     "Stack: Next.js 15 (App Router), React 19, TypeScript, Contentful, Mailchimp, Redis (Upstash), PostgreSQL (append-only SQL migrations in `db/migrations/`), Vercel. Sessions: a signed cookie read by `lib/auth/session.ts`; roles `admin`, `editor`, `reader`."),
    ("- [e.g. `src/billing/` — invoices and payment state]\n- [e.g. row-level security policies in `db/migrations/`]",
     "- `src/billing/` — invoices, payment state, and billing emails\n- `lib/auth/` — sessions and roles"),
    ("[existing migrations in `db/migrations/`]", "existing migrations in `db/migrations/`"),
    ("[`.env.example`]", "`.env.example`"),
])
Path("AGENTS.md").write_text(Path("AGENTS.md").read_text().replace("[`main`]", "`main`"))
lines("AGENTS.md", [
    ("- Install:", "- Install: `pnpm install`"),
    ("- Dev server:", "- Dev server: `pnpm dev` (port 3000) · stop (keeps containers and data): Ctrl-C · down (removes containers; data stays): nothing to remove · where it runs: http://localhost:3000"),
    ("- Production build, locally:", "- Production build, locally: `pnpm build`"),
    ("- Tests:", "- Tests: `pnpm test` (Vitest) · one file: `pnpm test <file>`"),
    ("- Lint:", "- Lint: `pnpm lint` · Typecheck: `pnpm typecheck`"),
    ("- Full gate", "- Full gate — every test layer this environment can run, lint, and typecheck, once before a pull request: `pnpm lint && pnpm typecheck && pnpm test`"),
    ("- Preview:", "- Preview: each pull request deploys one on Vercel"),
])
fill(".claude/hooks/config.sh", [('CAREFUL_GLOBS="', 'CAREFUL_GLOBS="src/billing/* lib/auth/* '), ('APPEND_ONLY_GLOBS=""', 'APPEND_ONLY_GLOBS="db/migrations/*"'), ('TRIAGE_FIRST="1"', 'TRIAGE_FIRST=""')])
settings = json.loads(Path(".claude/settings.json").read_text())
settings.pop("hooks", None)
Path(".claude/settings.json").write_text(json.dumps(settings, indent=2) + "\n")
PY
git add -A && git commit -q -m "chore: adopt the Agentic Development Framework (packaged)"
