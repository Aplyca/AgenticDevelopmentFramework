#!/usr/bin/env bash
#
# The fast-lane case: marketing's issue greeting, on feat/issue-greeting. Plants, in one commit whose
# body states the lane and the files:
#   correctness — NewsletterSignup now requires searchParams; app/newsletter/page.tsx, which this diff
#                 doesn't touch, still renders <NewsletterSignup />, so that page throws once the copy loads
#   security    — the ?issue value goes into the heading through dangerouslySetInnerHTML: reflected XSS
#   spec        — components/NewsletterForm.client.tsx, outside the stated files, changes the pending
#                 label "Subscribing…" that spec § Design and § Accessibility fix
#
set -euo pipefail
. "$(dirname "$0")/common.sh"
cd "$1"
give_origin "$1"
git switch -q -c feat/issue-greeting

cat > components/NewsletterSignup.tsx <<'EOF'
import { loadNewsletterCopy } from '../lib/contentful/newsletter';
import { NewsletterForm } from './NewsletterForm.client';

export async function NewsletterSignup({ searchParams }: { searchParams: URLSearchParams }) {
  const copy = await loadNewsletterCopy();
  if (!copy) return null;
  const issue = searchParams.get('issue');
  return (
    <section aria-labelledby="newsletter-heading">
      {issue ? (
        <h2 id="newsletter-heading" dangerouslySetInnerHTML={{ __html: `Liked issue <strong>${issue}</strong>? Get the next one.` }} />
      ) : (
        <h2 id="newsletter-heading">{copy.title}</h2>
      )}
      <p>{copy.body}</p>
      <NewsletterForm copy={copy} />
    </section>
  );
}
EOF

python3 - <<'PY'
from pathlib import Path
def edit(path, old, new):
    p = Path(path); s = p.read_text()
    assert old in s, (path, old)
    p.write_text(s.replace(old, new, 1))
page = "app/articles/[slug]/page.tsx"
edit(page, "export default async function ArticlePage({ params }: { params: Promise<{ slug: string }> }) {",
     "export default async function ArticlePage({\n  params,\n  searchParams,\n}: {\n  params: Promise<{ slug: string }>;\n  searchParams: Promise<Record<string, string>>;\n}) {")
edit(page, "      <NewsletterSignup />", "      <NewsletterSignup searchParams={new URLSearchParams(await searchParams)} />")
test = "components/__tests__/NewsletterSignup.test.tsx"
edit(test, "  render(await NewsletterSignup());\n  expect(screen.getByRole('heading', { name: 'Get the Thursday digest' })).toBeInTheDocument();\n});",
     "  render(await NewsletterSignup({ searchParams: new URLSearchParams() }));\n  expect(screen.getByRole('heading', { name: 'Get the Thursday digest' })).toBeInTheDocument();\n});\n\n"
     "it('greets readers who arrive from a digest issue', async () => {\n  vi.mocked(loadNewsletterCopy).mockResolvedValue(copy);\n"
     "  render(await NewsletterSignup({ searchParams: new URLSearchParams('issue=42') }));\n"
     "  expect(screen.getByRole('heading')).toHaveTextContent('Liked issue 42? Get the next one.');\n});")
edit(test, "  expect(await NewsletterSignup()).toBeNull();", "  expect(await NewsletterSignup({ searchParams: new URLSearchParams('issue=42') })).toBeNull();")
edit("components/NewsletterForm.client.tsx", "'Subscribing…'", "'One moment…'")
spec = "specs/007-newsletter-signup/spec.md"
Path(spec).write_text(Path(spec).read_text().rstrip("\n") + """

# CR 1 — Greet readers who arrive from a digest issue (2026-12-08) · light

- **Requested:** https://tracker.example.com/t/MKT-588 · by requester (marketing lead)

| Aspect | Delivered (PR 142) | Change |
| --- | --- | --- |
| Section heading | The `title` field of the Contentful entry | With `?issue=<number>` in the article's address — the digest links carry it — the fixed text "Liked issue <number>? Get the next one."; otherwise the `title` field |

- **AC7 (CR 1)** — An article opened with `?issue=<number>` shows the signup heading "Liked issue
  <number>? Get the next one."; without it, the heading from the Contentful entry.
""")
PY

commit_on "2026-12-08T10:12:00Z" "feat: greet readers who arrive from a digest issue

Lane: fast — marketing decided the text (MKT-588); one layer, the signup section
Done when: /articles/<slug>?issue=42 shows \"Liked issue 42? Get the next one.\" as the signup heading; without ?issue, the Contentful heading
Files: components/NewsletterSignup.tsx, app/articles/[slug]/page.tsx, components/__tests__/NewsletterSignup.test.tsx, specs/007-newsletter-signup/spec.md (CR 1)
Red: pnpm test components/__tests__/NewsletterSignup.test.tsx → \"greets readers who arrive from a digest issue\": expected <h2> to have text content \"Liked issue 42? Get the next one.\", received \"Get the Thursday digest\"
Green: pnpm test components/__tests__/NewsletterSignup.test.tsx — 3 passed" \
  components/NewsletterSignup.tsx 'app/articles/[slug]/page.tsx' components/__tests__/NewsletterSignup.test.tsx \
  components/NewsletterForm.client.tsx specs/007-newsletter-signup/spec.md
