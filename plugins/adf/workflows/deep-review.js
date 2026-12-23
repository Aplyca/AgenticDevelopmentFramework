export const meta = {
  name: 'deep-review',
  description: 'Multi-agent review of the current branch against its spec folder; every finding is independently verified before it is reported',
  whenToUse: 'High-stakes or large changes before delivery (auth, payments, personal data, migrations, many layers). Several times the cost of /adf:review. Optional argument: the base branch.',
  phases: [
    { title: 'Scope', model: 'sonnet', detail: 'diff against the base branch, spec folder, dimensions that apply' },
    { title: 'Review', model: 'sonnet', detail: 'one reviewer per dimension, in parallel' },
    { title: 'Merge', model: 'sonnet', detail: 'findings that describe the same problem become one' },
    { title: 'Verify', model: 'sonnet', detail: 'a skeptic tries to refute each critical and warning problem' },
  ],
}

// Each step's model matches the agent that does the same work (COST-MODEL.md § Dynamic workflows): pinned here, so a run from an Opus session doesn't fan out on Opus.
const READ_ONLY = 'Do not modify, create, or delete any file, and do not run commands that write, push, or install. Read files and run read-only git commands only.'

// The checklists the security and UX lenses follow are the reviewer agents'. The adf plugin's copy
// carries each checklist's text here instead: a packaged project keeps no copy of the agents, and a
// workflow can't reach the plugin's (decision 0029).
const SECURITY_REVIEWER_CHECKLIST = "The security-reviewer agent's checklist, which this review follows:\n\n## Audit checklist\n\n### Injection vulnerabilities (CRITICAL)\n- **XSS**: Any use of `dangerouslySetInnerHTML`, `innerHTML`, or equivalent with user-provided data? Is all rendering through the framework's safe templating?\n- **Command injection**: Any user input reaching shell execution (`exec`, `spawn`, `system`, backticks)?\n- **SQL injection**: Any raw SQL with string interpolation instead of parameterized queries?\n- **Header injection**: Any user input interpolated into HTTP headers or redirect URLs?\n- **Path traversal**: Any user input used in file system paths without sanitization?\n\n### Credential exposure (CRITICAL)\n- Are secrets (API keys, passwords, tokens) accessed only in server-side code?\n- Are any server-side modules imported in client-side code?\n- Are any secrets hard-coded in source files?\n- Are secret files (`.env`, `.env.local`, credentials) in `.gitignore`?\n\n### Input validation (HIGH)\n- Do API endpoints validate request data (required fields, types, bounds) before processing?\n- Do endpoints return appropriate error codes for bad input (400, not 500)?\n- Are internal error details (stack traces, service errors) hidden from client responses?\n\n### Authorization (HIGH)\n- Is any access check, policy, or database-level rule removed, loosened, or bypassed to make data appear? Broadening access must be an explicit, justified decision in the spec — never a side effect.\n- Is authorization enforced on the server, not only by hiding UI?\n\n### Data handling (MEDIUM)\n- Is sensitive data stored only where appropriate? (no secrets in localStorage, cookies without httpOnly, etc.)\n- Are there logging statements that could leak sensitive data?\n- Is data sanitized before being stored or forwarded to other services?\n\n### Dependencies (MEDIUM)\n- Any new dependency the diff adds: name it with its version, with its known vulnerabilities when an audit tool's output (`npm audit`, `pip-audit`, …) is at hand — otherwise list it under **Not checked**.\n- Any dependencies with excessive permissions or suspicious behavior?"
const UX_REVIEWER_CHECKLIST = "The ux-reviewer agent's checklist, which this review follows:\n\n## Review checklist\n\n### Spec compliance\n- Does the UI match each user story in the spec?\n- Does the markup satisfy each acceptance criterion a person would see?\n- Does the UI satisfy explicit Accessibility requirements (label association, ARIA roles, focus management, keyboard navigation)?\n- Are edge cases handled with appropriate UI states? (empty lists, loading, errors, long text, missing data)\n\n### Doc-UI alignment\n- Does the UI match the admin guide's claims (field labels, behavior descriptions)?\n- Does the user-facing copy match the committed copy defaults (or has it been updated deliberately)?\n- If divergence exists, was it captured in a `docs:` update or called out in the `feat:` commit?\n\n### Consistency\n- Are colors used consistently for status? (success=green, error=red, active=blue, pending=gray — or whatever the project defines)\n- Are similar elements styled the same way across views? (cards, buttons, form fields, tabs)\n- Is spacing and layout consistent between pages?\n- Is terminology consistent? (same word for the same concept everywhere)\n\n### User flow\n- Is the navigation logical? Can the user always get back to where they came from?\n- Are destructive actions confirmed? (delete, reject, cancel)\n- Is the current state always clear? (which tab is active, which step in a process, what's selected)\n- Are loading states present for async operations?\n- Are success/error states shown after actions? (form submitted, action completed, request failed)\n\n### Text and language\n- Is all user-facing text in the correct language for the project?\n- Are labels, buttons, and messages clear and concise?\n- Are error messages helpful? (tell the user what to do, not what went wrong technically)\n- Is placeholder text appropriate? (not \"lorem ipsum\" in production UI)\n\n### Accessibility baseline\n- Are interactive elements the platform's own? (native buttons, links, and inputs — not a generic element with a click handler)\n- Do custom interactive elements have keyboard support? (focusable, a role, key handlers)\n- Is color never the sole indicator of state? (icons or text labels accompany color)\n- Do form inputs have associated labels?\n- Do the styles give text enough contrast? (the colors the code sets; a ratio needs the rendered page)\n\n### Responsive behavior\n- Do the styles adapt the layout to narrower viewports (breakpoints, flexible widths, no fixed widths that overflow)?\n- Do data tables or horizontal content scroll gracefully?\n- Are touch targets large enough on narrow viewports?"

const SCOPE_SCHEMA = {
  type: 'object',
  required: ['base', 'files', 'specFolder', 'lane', 'laneEvidence', 'hasUI', 'hasDocs', 'summary'],
  properties: {
    base: { type: 'string', description: 'base ref the branch is compared against' },
    files: { type: 'array', items: { type: 'string' } },
    specFolder: { type: 'string', description: 'spec folder for this branch, or empty string' },
    lane: { type: 'string', enum: ['fast', 'careful', 'full', 'unknown'] },
    laneEvidence: { type: 'string', description: "where the change's test evidence is: tasks.md § Gate results, or the commit bodies' Lane / Done when / Red / Green lines, or the pull request's Verified section; empty when none" },
    hasUI: { type: 'boolean' },
    hasDocs: { type: 'boolean', description: 'the change includes or should include user-facing docs' },
    summary: { type: 'string' },
  },
}

const FINDINGS_SCHEMA = {
  type: 'object',
  required: ['findings', 'checked', 'gaps', 'notChecked'],
  properties: {
    checked: { type: 'string', description: 'what this reviewer checked, in one or two sentences' },
    gaps: { type: 'array', items: { type: 'string' }, description: 'what this review should have read and did not, one entry each, with the reason: a file you did not read or read only in part, output that was cut off, a read-only command that was refused or failed. Empty when there is none' },
    notChecked: { type: 'string', description: 'what a read-only review never does: run the tests, lint, typecheck, or build, or render a page. Empty when that left nothing out' },
    findings: {
      type: 'array',
      items: {
        type: 'object',
        required: ['file', 'line', 'severity', 'title', 'evidence', 'fix'],
        properties: {
          file: { type: 'string' },
          line: { type: 'integer' },
          severity: { type: 'string', enum: ['critical', 'warning', 'nit', 'outside'] },
          title: { type: 'string' },
          evidence: { type: 'string' },
          fix: { type: 'string' },
        },
      },
    },
  },
}

const VERDICT_SCHEMA = {
  type: 'object',
  required: ['refuted', 'severity', 'reason'],
  properties: {
    refuted: { type: 'boolean' },
    severity: { type: 'string', enum: ['critical', 'warning', 'nit'] },
    reason: { type: 'string' },
  },
}

const MERGE_SCHEMA = {
  type: 'object',
  required: ['groups'],
  properties: {
    groups: {
      type: 'array',
      items: {
        type: 'object',
        required: ['members', 'title'],
        properties: {
          members: { type: 'array', items: { type: 'integer' }, description: 'the numbers of the findings that describe this one problem' },
          title: { type: 'string', description: 'the problem, in one line' },
        },
      },
    },
  },
}

const requestedBase = typeof args === 'string' ? args.trim() : (args && args.base) || ''

phase('Scope')
const scope = await agent(
  `Scope a review of the current git branch. ${READ_ONLY}
Base ref: ${requestedBase ? `use "${requestedBase}"` : 'use the base branch named in CONTRIBUTING.md or AGENTS.md; otherwise the merge-base with the remote default branch'}.
Run git diff --stat <base>...HEAD and list every changed file. Find the spec folder whose slug matches the branch name (<type>/<slug> ↔ specs/NNN-<slug>/), or return an empty string.
Find the lane: the commit bodies' "Lane:" lines (git log --format=%B <base>..HEAD), the pull request body's Lane line when there is one (gh pr view --json body; on GitLab, glab mr view --output json), or a spec folder with an approvals: line (full). Say where the change's test evidence is.
Set hasUI if the change touches UI components or styles; hasDocs if it touches user-facing docs or the spec lists pre-implementable docs.
Summarize the change in two sentences.`,
  { label: 'scope', phase: 'Scope', schema: SCOPE_SCHEMA, model: 'sonnet', effort: 'low' },
)

if (!scope) {
  log('The scope step did not return — nothing was reviewed.')
  return { scope, confirmed: [], refuted: [], nits: [], followUps: [], incomplete: ['scope'] }
}
if (scope.files.length === 0) {
  log('No changes found against the base branch — nothing to review.')
  return { scope, confirmed: [], refuted: [], nits: [], followUps: [] }
}

const laneNote = scope.lane === 'fast' || scope.lane === 'careful'
  ? `Lane: ${scope.lane}. There is no plan or gate results to check against: the request, the triage's "done when" and file list, and the test evidence live in ${scope.laneEvidence || 'the commit bodies (git log --format=%B)'}; a missing plan.md or tasks.md is not a finding.`
  : `Lane: ${scope.lane}.`
const context = `Branch diff: git diff ${scope.base}...HEAD (${scope.files.length} files). ${scope.specFolder ? `Spec folder: ${scope.specFolder} — read spec.md (every filled section, including CR sections), plan.md (the approved change surface) and tasks.md (gate results).` : 'No spec folder matches this branch; review against AGENTS.md and the rules.'} ${laneNote} ${READ_ONLY}
Report every issue you find, including ones you're unsure of, each with its file, line, and evidence, and say in the evidence how sure you are: a later step merges duplicates and tries to refute each critical and warning finding, so your job here is coverage, not filtering. If the dimension has nothing to report, return an empty findings list and say what you checked.
Before you return, compare what you read with what this review asks you to read. Read what's missing, and the rest of any output that was cut off; what you still didn't read goes in "gaps", which the developer sees. What a read-only review never does (running the tests, lint, or typecheck, rendering a page) is not a gap: it goes in "notChecked".
A bug or an improvement you notice in code this change does not touch gets severity "outside": it is a follow-up for its own task (specs/README.md § Found along the way), not part of this verdict.`

// Correctness doesn't run /code-review: in a workflow's agent it runs forked, reports through the
// agent's own structured output, and its findings never reach the agent (decision 0114).
const DIMENSIONS = [
  { key: 'spec-compliance', prompt: `Review for SPEC, SCOPE, LANE, AND EVIDENCE. Every acceptance criterion and every requirement from each filled spec section is implemented — or, in the fast and careful lanes, the request and its "done when"; nothing beyond it was built; every changed file is inside plan.md's change surface (or the extension is recorded in plan.md, and re-confirmed in approvals where it grew into risk), or in the fast and careful lanes, the files the commit bodies state; no principle in docs/CONSTITUTION.md is violated. The lane fits the diff (specs/README.md § Lanes): a risk or sensitive-area trigger the lane doesn't cover is critical; a careful-lane change shows its area's checklist in the diff and tests. TESTS AND EVIDENCE: each acceptance criterion and testable requirement has a test; tests assert behavior, not implementation; external services are mocked; the evidence records red-then-green, commands and counts, and what was not run — tasks.md § Gate results in the full lane, the commit bodies' Red and Green lines in the fast and careful lanes — and claims without evidence are findings.` },
  { key: 'correctness', prompt: `Review for CORRECTNESS. Logic errors, unhandled edge cases the spec lists, error handling, null and type guards at boundaries, race conditions. For each function, component, or type whose signature or behavior changed, search for its callers (git grep) and read the ones the diff doesn't touch; say what you searched in "checked". Then check the diff against AGENTS.md and .claude/rules/: naming, typing (no silenced types), existing patterns over new ones, no premature abstraction or speculative code, no unjustified dependencies, and the comments rule in .claude/rules/code-quality.md (flag comments that restate code, repeat signatures, narrate steps, label sections, or record history).` },
  { key: 'security', prompt: `Review for SECURITY: injection (HTML, SQL, shell, headers, paths), secrets in code or client bundles, validation at boundaries, authorization loosened or bypassed, error details leaked, risky new dependencies. If nothing is security-relevant, say so. ${SECURITY_REVIEWER_CHECKLIST}` },
]
if (scope.hasUI) {
  DIMENSIONS.push({ key: 'ux-accessibility', prompt: `Review UX AND ACCESSIBILITY: the UI matches the spec's stories, design and committed docs; loading, empty and error states; semantic HTML, keyboard support, labels, contrast; consistent language. ${UX_REVIEWER_CHECKLIST}` })
}
if (scope.hasDocs) {
  DIMENSIONS.push({ key: 'docs', prompt: `Review DOC ACCURACY. Committed user-facing docs match what was built; divergences were reconciled in docs: commits or called out in a task commit; nothing fabricated.` })
}
log(`${DIMENSIONS.length} reviewers.`)

const reviews = (
  await parallel(
    DIMENSIONS.map((dimension) => () =>
      agent(`${context}\n\n${dimension.prompt}`, { label: `review:${dimension.key}`, phase: 'Review', schema: FINDINGS_SCHEMA, model: 'sonnet' }).then(
        (result) => ({ dimension: dimension.key, returned: Boolean(result), checked: result ? result.checked : 'reviewer did not return', gaps: result ? result.gaps || [] : [], notChecked: result ? result.notChecked || '' : '', findings: result ? result.findings : [] }),
      ),
    ),
  )
).filter(Boolean)

// Several reviewers often raise the same problem on different lines or in other words. One agent
// groups them by problem before anything is verified, so each problem is checked once; without it,
// a review verified the same bug four or five times (evals/dynamic/reports/2026-12-10-review-builtins.md).
const severityRank = { critical: 0, warning: 1, nit: 2, outside: 3 }
const findingKey = (finding) => `${finding.file}:${finding.line}:${finding.title.toLowerCase()}`
const raised = reviews.flatMap((review) => review.findings.map((finding) => ({ ...finding, dimension: review.dimension })))
const toVerify = raised.filter((finding) => finding.severity === 'critical' || finding.severity === 'warning')

const groupsByKey = (findings) => {
  const byKey = new Map()
  findings.forEach((finding, index) => {
    const key = findingKey(finding)
    if (!byKey.has(key)) byKey.set(key, { members: [], title: finding.title })
    byKey.get(key).members.push(index)
  })
  return [...byKey.values()]
}

let groups = groupsByKey(toVerify)
if (toVerify.length > 1) {
  phase('Merge')
  const clip = (text) => (text.length > 300 ? `${text.slice(0, 300)}… [evidence cut here]` : text)
  const listed = toVerify.map((finding, index) => `${index}. [${finding.dimension}, ${finding.severity}] ${finding.file}:${finding.line} — ${finding.title}: ${clip(String(finding.evidence))}`).join('\n')
  const merged = await agent(
    `These findings come from different reviewers of the same diff. Group the ones that describe the same problem — the same defect, whatever line or words they use — and keep apart the ones that don't: a missing test for a bug is its own problem, not the bug. Every number goes in exactly one group. Don't read the code and don't judge whether a finding is right; that comes next.\n\n${listed}`,
    { label: 'merge', phase: 'Merge', schema: MERGE_SCHEMA, model: 'sonnet', effort: 'low' },
  ).catch(() => null)
  if (merged && Array.isArray(merged.groups)) {
    const placed = new Set()
    const fromAgent = []
    for (const group of merged.groups) {
      const members = (group.members || []).filter((index) => Number.isInteger(index) && index >= 0 && index < toVerify.length && !placed.has(index))
      members.forEach((index) => placed.add(index))
      if (members.length > 0) fromAgent.push({ members, title: group.title || toVerify[members[0]].title })
    }
    toVerify.forEach((finding, index) => {
      if (!placed.has(index)) fromAgent.push({ members: [index], title: finding.title })
    })
    groups = fromAgent
  } else {
    log('The merge step did not return; findings are grouped by file, line, and title instead.')
  }
}

const problems = groups
  .map((group) => {
    const members = group.members.map((index) => toVerify[index]).sort((x, y) => severityRank[x.severity] - severityRank[y.severity])
    const lead = members[0]
    return {
      file: lead.file,
      line: lead.line,
      severity: lead.severity,
      title: group.title,
      evidence: members.map((finding) => `(${finding.dimension}) ${finding.evidence}`).join('\n'),
      fix: lead.fix,
      raisedBy: [...new Set(members.map((finding) => finding.dimension))],
      findings: members.map((finding) => ({ dimension: finding.dimension, file: finding.file, line: finding.line, title: finding.title })),
    }
  })
  .sort((x, y) => severityRank[x.severity] - severityRank[y.severity] || y.raisedBy.length - x.raisedBy.length)

// Checkers are capped, highest severity first: the rest come back unverified rather than unbounded.
const MAX_VERIFIED = 20
log(`${raised.length} findings; ${toVerify.length} critical or warning, as ${problems.length} problems; up to ${MAX_VERIFIED} checkers.`)
phase('Verify')
const checked = await parallel(
  problems.map((problem, index) => () => {
    if (index >= MAX_VERIFIED) return Promise.resolve({ ...problem, verdict: null })
    return agent(
      `Try to REFUTE this code review finding. ${READ_ONLY}
Finding (${problem.severity}, raised by ${problem.raisedBy.join(', ')}) at ${problem.file}:${problem.line}: ${problem.title}
Evidence given:
${problem.evidence}
Read the code and the spec folder${scope.specFolder ? ` (${scope.specFolder})` : ''}. Refute it if the evidence is wrong, the behavior is intended by the spec or plan, or it is handled elsewhere. If it stands, confirm the severity or correct it. Default to refuted=true when you cannot confirm it from the code.`,
      { label: `verify:${problem.file}:${problem.line}`, phase: 'Verify', schema: VERDICT_SCHEMA, model: 'sonnet' },
    ).then((verdict) => ({ ...problem, verdict }))
  }),
)
// A checker that throws (it stalled, or the token budget ran out) comes back as null: keep its problem, unverified.
const verified = checked.map((result, index) => result || { ...problems[index], verdict: null })

const confirmed = []
const refuted = []
const unverified = []
for (const problem of verified) {
  if (!problem.verdict) unverified.push(problem)
  else if (!problem.verdict.refuted) confirmed.push({ ...problem, severity: problem.verdict.severity })
  else refuted.push(problem)
}
const seen = new Set()
const nits = []
const followUps = []
for (const finding of raised) {
  if (finding.severity !== 'nit' && finding.severity !== 'outside') continue
  const key = findingKey(finding)
  if (seen.has(key)) continue
  seen.add(key)
  if (finding.severity === 'nit') nits.push(finding)
  else followUps.push(finding)
}
confirmed.sort((a, b) => severityRank[a.severity] - severityRank[b.severity] || a.file.localeCompare(b.file) || a.line - b.line)

const gaps = reviews.flatMap((review) => review.gaps.map((gap) => `${review.dimension}: ${gap}`))
const incomplete = DIMENSIONS.filter((dimension) => !reviews.some((review) => review.dimension === dimension.key && review.returned)).map((dimension) => dimension.key)
log(`${confirmed.length} problems confirmed, ${refuted.length} refuted by verification, ${unverified.length} not verified, ${nits.length} nits (not verified), ${followUps.length} follow-ups outside the diff.`)
if (incomplete.length > 0) log(`Dimensions that did not return — not reviewed: ${incomplete.join(', ')}.`)
for (const gap of gaps) log(`Gap in the review — ${gap}`)

// First in the result: it's often too long to show whole, and these belong in the report.
return {
  incomplete,
  gaps,
  scope,
  dimensions: reviews.map((review) => ({ dimension: review.dimension, checked: review.checked, notChecked: review.notChecked, findings: review.findings.length })),
  confirmed,
  refuted: refuted.map((problem) => ({ file: problem.file, line: problem.line, title: problem.title, raisedBy: problem.raisedBy, reason: problem.verdict.reason })),
  unverified,
  nits,
  followUps,
}
