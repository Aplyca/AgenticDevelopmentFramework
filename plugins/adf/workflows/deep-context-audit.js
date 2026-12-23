export const meta = {
  name: 'deep-context-audit',
  description: 'Audit every agent-instruction and process file against the repository in parallel, then cross-check the files against each other for contradictions',
  whenToUse: 'Monthly, after a process change or a framework upgrade, or before onboarding someone. Read-only. The single-context version is the /adf:context-audit skill.',
  phases: [
    { title: 'Inventory', model: 'sonnet', detail: 'list instruction, process, hook and CI files' },
    { title: 'Check', model: 'sonnet', detail: 'one agent per file verifies its claims against the repository; one sweeps the spec folders for names and tracker quotes' },
    { title: 'Cross-check', model: 'sonnet', detail: 'find contradictions between files and say which one wins' },
  ],
}

// Each step's model matches the agent that does the same work (COST-MODEL.md § Dynamic workflows): pinned here, so a run from an Opus session doesn't fan out on Opus.
const READ_ONLY = 'Do not modify, create, or delete any file, and do not run commands that write, install, deploy, or migrate. Read files and run read-only commands only.'

const INVENTORY_SCHEMA = {
  type: 'object',
  required: ['files'],
  properties: { files: { type: 'array', items: { type: 'string' } } },
}

const FILE_SCHEMA = {
  type: 'object',
  required: ['file', 'findings', 'policy'],
  properties: {
    file: { type: 'string' },
    findings: {
      type: 'array',
      items: {
        type: 'object',
        required: ['category', 'line', 'claim', 'evidence', 'fix'],
        properties: {
          category: { type: 'string', enum: ['PROCESS', 'FALSE CLAIM', 'STALE', 'UNVERIFIED', 'HYGIENE'] },
          line: { type: 'integer' },
          claim: { type: 'string' },
          evidence: { type: 'string' },
          fix: { type: 'string' },
        },
      },
    },
    policy: {
      type: 'array',
      description: 'policy statements this file makes, for the cross-file check',
      items: {
        type: 'object',
        required: ['topic', 'statement', 'line'],
        properties: {
          topic: { type: 'string', enum: ['base branch', 'protected branches', 'merge method', 'release process', 'review rule', 'pull request state', 'commit convention', 'branch naming', 'spec requirement', 'approval gate', 'outward actions', 'other'] },
          statement: { type: 'string' },
          line: { type: 'integer' },
        },
      },
    },
  },
}

const SPEC_RECORDS_SCHEMA = {
  type: 'object',
  required: ['findings'],
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        required: ['file', 'line', 'claim', 'evidence', 'fix'],
        properties: {
          file: { type: 'string' },
          line: { type: 'integer' },
          claim: { type: 'string' },
          evidence: { type: 'string' },
          fix: { type: 'string' },
        },
      },
    },
  },
}

const CONTRADICTIONS_SCHEMA = {
  type: 'object',
  required: ['contradictions'],
  properties: {
    contradictions: {
      type: 'array',
      items: {
        type: 'object',
        required: ['topic', 'sides', 'winner', 'wrongAction', 'fix'],
        properties: {
          topic: { type: 'string' },
          sides: { type: 'string', description: 'file:line and what each says' },
          winner: { type: 'string', description: 'which file wins by precedence, and why' },
          wrongAction: { type: 'string', description: 'what an agent following that precedence would wrongly do' },
          fix: { type: 'string' },
        },
      },
    },
  },
}

const scopeHint = typeof args === 'string' && args.trim() ? `Limit the inventory to: ${args.trim()}.` : ''

phase('Inventory')
const inventory = await agent(
  `List the agent-instruction and process files in this repository. ${READ_ONLY} ${scopeHint}
Include when present: AGENTS.md and every nested AGENTS.md, any CLAUDE.md or CLAUDE.local.md (a finding: Claude Code reads it instead of AGENTS.md), any GEMINI.md (a finding: Antigravity loads it beside AGENTS.md), .gemini/settings.json, .claude/rules/*, project-specific .claude/skills/*/SKILL.md and .claude/agents/*, .claude/settings.json, .claude/hooks/config.sh, docs/CONSTITUTION.md, CONTRIBUTING.md, README.md, specs/README.md, the pull request template, CI workflow files, git hook scripts, and the ADR and PDR index READMEs. Exclude node_modules, build output, and .claude/worktrees.`,
  { label: 'inventory', phase: 'Inventory', schema: INVENTORY_SCHEMA, model: 'sonnet', effort: 'low' },
)

if (!inventory) {
  log('The inventory step did not return — no file was checked.')
  return { files: [], findings: [], contradictions: [], incomplete: ['inventory'] }
}
const files = inventory.files
if (files.length === 0) {
  log('No instruction files found.')
  return { files: [], findings: [], contradictions: [] }
}
log(`${files.length} files to check.`)

const checked = await pipeline(files, (file) =>
  agent(
    `Audit ${file} against the repository. ${READ_ONLY}
- Every command it mentions exists (manifest script, Makefile target, binary). Don't run anything that writes.
- Every path it references exists.
- What it says hooks, CI, and git hooks do matches the scripts and workflow files.
- Enforcement claims ("required", "protected", "blocked"): check what you can read-only; report the rest as UNVERIFIED, never as true.
- Versions and environment variables match the version files, manifests, and env template.
- PROCESS (decision 0099): a project line that asks for a stop, an approval, or a flow the framework's process doesn't have, or contradicts it ("ask before each commit", "confirm every step"). The framework's process is AGENTS.md § How work flows and § Delivery rules, the lanes, and the skills. Not a finding when a PDR records it as a deliberate override or the framework honors it (the § Delivery rules CUSTOMIZE note for a person marking pull requests ready). The fix drops the line or records it as a PDR.
- Hygiene: owner/last_updated/scope metadata present and not older than the file's last meaningful change (git log -1 --format=%cs -- ${file}); leftover template placeholders; generic advice; over ~200 lines for always-loaded files; instructions the agent follows by default anyway; copies of what one command or file already shows (script lists, trees, versions); material only some tasks need in an always-loaded file; a "don't" with no statement of what to do instead.
Also extract every POLICY statement it makes (base branch, protected branches, merge method, release process, review rule, pull request draft/ready state, commit convention, branch naming, when a spec is required, the approval gate, outward actions), with line numbers.`,
    { label: `check:${file}`, phase: 'Check', schema: FILE_SCHEMA, model: 'sonnet' },
  ).then((result) => (result ? { ...result, file } : null)),
)

const results = checked.filter(Boolean)

// Spec folders are records, not instructions: one agent sweeps them for what belongs in the tracker.
const sweepSpecs = !scopeHint || /specs/.test(args)
const specRecords = sweepSpecs
  ? await agent(
      `Sweep the spec folders (specs/*/spec.md, plan.md, tasks.md) for words that belong in the tracker, not the repository (specs/README.md § Records name roles). ${READ_ONLY} ${scopeHint}
- A person's name or handle attributing a decision: an approvals: line, a clarification's attribution, a change request's Requested line, an assumption, the gate results. Decisions are attributed to a role (requester, developer, tech lead, legal); an agent such as @adf:spec-analyzer isn't a person.
- A quote or text copied from the tracker (the description, a comment), or "the requester said…": the tracker: link holds people's words.
Report each with the file, the line, and the role or restatement to use instead. None found is a valid answer.`,
      { label: 'check:spec-records', phase: 'Check', schema: SPEC_RECORDS_SCHEMA, model: 'sonnet' },
    ).catch(() => null)
  : null
const policies = results.flatMap((result) => result.policy.map((statement) => ({ file: result.file, ...statement })))

phase('Cross-check')
const crossCheck = await agent(
  `These are policy statements extracted from the repository's instruction and process files:
${JSON.stringify(policies, null, 1)}

Find every CONTRADICTION: two files that disagree on the same topic. Precedence: docs/CONSTITUTION.md overrides AGENTS.md; a nested AGENTS.md overrides the root for its folder; accepted ADRs and PDRs record decisions the instruction files must reflect. For each contradiction name the winning file, what an agent following that precedence would wrongly do, and the fix (amend which file; a PDR if a rule changes rather than being restated). Read the files to confirm before reporting. ${READ_ONLY}`,
  { label: 'cross-check', phase: 'Cross-check', schema: CONTRADICTIONS_SCHEMA, model: 'sonnet' },
).catch(() => null)

const findings = [
  ...results.flatMap((result) => result.findings.map((finding) => ({ file: result.file, ...finding }))),
  ...(specRecords ? specRecords.findings.map((finding) => ({ category: 'HYGIENE', ...finding })) : []),
]
const order = { PROCESS: 0, 'FALSE CLAIM': 1, STALE: 2, UNVERIFIED: 3, HYGIENE: 4 }
findings.sort((a, b) => order[a.category] - order[b.category] || a.file.localeCompare(b.file))
const contradictions = crossCheck ? crossCheck.contradictions : []
// A file check, the spec sweep, or the cross-check that didn't return is not a clean bill: say what wasn't checked.
const incomplete = [
  ...files.filter((file) => !results.some((result) => result.file === file)).map((file) => `check:${file}`),
  ...(sweepSpecs && !specRecords ? ['check:spec-records'] : []),
  ...(crossCheck ? [] : ['cross-check']),
]

log(`${contradictions.length} contradictions, ${findings.length} file findings across ${results.length} of ${files.length} files.`)
if (incomplete.length > 0) log(`Steps that did not return — not checked: ${incomplete.join(', ')}.`)

return { files: results.map((result) => result.file), contradictions, findings, incomplete }
