# The unit and integration testing specification

What a project's unit and integration tests must look like, and how they're run by tier and by
feature suite, in a project with the `unit` module
([decision 0058](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0058-test-tiers-and-feature-suites-with-vitest.md)).
`/adf-dev:unit` sets up a suite that meets it and audits one against it. The tests for a change
are written the way every test is — test first, with `/adf:write-tests` and `/adf:implement` —
following the project's `.claude/rules/testing.md`, § Tiers and feature suites included.

**This file is the specification, and there are no templates.** A project writes its configuration
and its tests to it. A suite is done when every requirement holds and its runs prove it: `npm run
test:smoke`, `npm run test:critical`, and `npm test` pass, and one test per tier was seen failing.

Each requirement has an ID (`S1`, `T2`, …) so an audit or a review can name the one a suite misses.
A project that departs from one on purpose records it, with the reason, in
`.claude/rules/testing.md` § Tiers and feature suites.

## Terms

| Term | Meaning |
|---|---|
| **Unit test** | One module through its public interface, with only the system's boundary mocked |
| **Integration test** | Several of the app's own modules, or a module and a real local dependency (a test database), together; no browser |
| **Browser test** | A component in a real browser engine, with no backend behind it: what a simulated DOM can't show — layout, a media query, focus, the keyboard (B) |
| **Tier** | How soon a test must run: `@smoke`, `@critical`, or regression |
| **Feature suite** | The feature or module a test verifies; its folder |

## The engine

**Vitest**, in TypeScript, for a JavaScript or TypeScript app. A project on another stack keeps its
own runner and follows T and U below; the module doesn't apply, and a departure is recorded.

## Suite layout — `S`

- **S1.** Vitest is a dev dependency of the app's own `package.json`, pinned to an exact version
  (no `^` or `~`), with the lockfile committed. `vite` is its required peer, so it is a pinned dev
  dependency too, at a version Vitest's `peerDependencies` accepts: without it, Vitest stops at start-up
  with `Cannot find package 'vite'`. Its configuration is `vitest.config.ts`.
- **S2.** Two Vitest **projects** in that configuration: `unit` (`*.test.ts`, `*.test.tsx`) and
  `integration` (`*.int.test.ts`), so `--project integration` runs the slower layer alone — and a
  third, `browser` (`*.browser.test.ts`, `*.browser.test.tsx`), where the project opts in (B). Each
  file runs in one project: `unit` excludes the others' files, keeping Vitest's default excludes
  (`...configDefaults.exclude`), which a project's own `exclude` replaces.
- **S3.** Tests live in their feature suite's folder — `tests/<suite>/`, or beside the code in
  `src/<suite>/` when the project colocates — never in a folder named for the layer (`unit/`).
  One test file per module or behavior, named after it.
- **S4.** The test environment is `node` unless the feature suite renders components, where it's `jsdom` or
  `happy-dom` for that feature suite's files only. A behavior a simulated DOM can't show — layout, a
  media query, focus, the keyboard — is a browser test (B), never a jsdom test that mocks
  `matchMedia` or focus: that proves the mock. Coverage is a report (`@vitest/coverage-v8`), never a gate
  that decides done: a test is judged by what it asserts (`.claude/rules/testing.md`).
- **S5.** Integration tests own their data and use a dedicated test database or in-memory store,
  never the developer's own; no real third party (`.claude/rules/testing.md` § External service
  mocking).

## Tiers — `T`

- **T1.** Three cumulative tiers. `@smoke` ⊂ `@critical` ⊂ regression:

  | Tier | Holds | Runs |
  |---|---|---|
  | `@smoke` | One fast test per critical behavior; seconds in all | After a phase that changed shared code, configuration, or the stack |
  | `@critical` | The acceptance criteria of delivered features, and every smoke test | Before the local check; every pull request, in CI |
  | Regression | Every test, tagged or not | In the full gate, once before delivery in every lane; nightly; before a release |

- **T2.** A test carries **only its lowest tier**, as `@smoke` or `@critical` in its title or its
  `describe`'s (`test('rejects an empty email @smoke', …)`). Tagging a `describe` tags its tests.
  An untagged test is regression only. Tags are in the title because Vitest filters by name (`-t`),
  which every version supports.
- **T3.** Scripts in `package.json`:
  - `test` — `vitest run`, the regression run;
  - `test:smoke` — `vitest run -t @smoke`; with a browser project,
    `vitest run --project unit --project integration -t @smoke` (B4);
  - `test:critical` — `vitest run -t "@smoke|@critical"`; with WebKit, it names `unit`,
    `integration`, and `browser` the same way (B4);
  - `test:regression` — `vitest run`, so a pipeline names the tier it means;
  - `test:watch` — `vitest`, for a developer.

  With the `docker` module, `make test` takes `tier=<smoke|critical|regression>` and `suite=<name>`
  and runs these in the configured mode, so an agent never needs to know which one.
- **T4.** The smoke tier is seconds: a test that needs a network, a database, or a second of setup
  is `@critical` at most. If `test:smoke` outgrows about ten seconds, `/adf-dev:unit audit` names
  the slowest tests to demote.
- **T5.** A delivered feature adds at least one `@critical` test for its main acceptance criterion;
  a bug fix's regression test is untagged, and is promoted when the bug could cost users the flow.
- **T6.** A tier's test is never skipped to pass. A failing test is diagnosed; a flaky one is fixed
  or marked `skip` with the reason and a tracker link.

## Feature suites — `U`

- **U1.** The project's feature suites are listed in `docs/TEST-SUITES.md`: each feature suite's name (kebab-case,
  singular feature words), its folder or folders for each layer, and what it covers. An agent picks
  a feature suite from the list; a new feature suite is added there first.
- **U2.** A feature suite runs by path, so any tier and layer is reachable:
  - `npm test -- tests/billing` — the feature suite, regression;
  - `npm run test:critical -- tests/billing` — the feature suite's critical tests;
  - `npm test -- --project integration tests/billing` — one layer of one feature suite.
  With the `docker` module, `make test suite=billing tier=critical`, which resolves the feature suite's
  paths from `docs/TEST-SUITES.md`'s table (T3).
- **U3.** `vitest related <file> --run` (or `--changed`) runs the tests for what changed; an agent uses it
  while iterating on a change that crosses feature suites, then runs each affected feature suite once.
- **U4.** An end-to-end flow that spans feature suites is tagged `@suite:<name>` for each in `e2e/`
  (`/adf-dev:e2e`); unit and integration tests need no feature suite tag, since their folder is it.

## Browser project — `B` (opt-in)

A project without one meets every other requirement as written.

- **B1.** **For critical UI, on the developer's yes.** A project adds the `browser` project when a
  component's behavior needs a real browser to prove — a complex form's keyboard flow, a modal's
  focus trap, a responsive layout, a difference between engines. It holds that component's many
  states, which would be slow end to end; the end-to-end suite keeps the flows across pages, with
  the backend behind them (`/adf-dev:e2e`). Utility functions, hooks, and components that need no
  layout or browser API stay in `unit`.
- **B2.** **The engine:** Vitest browser mode with the Playwright provider. `@vitest/browser-playwright`,
  at Vitest's own version, and its required peer `playwright` are dev dependencies pinned exactly
  (S1), with the UI framework's render package where components need one (`vitest-browser-react`,
  `vitest-browser-vue`, `vitest-browser-svelte`). The project's `browser` settings: `enabled: true`,
  `provider: playwright()`, `headless: true` — Vitest's default opens a window outside CI, and a
  container has no display — and `screenshotDirectory` set to a git-ignored folder
  (`test-results/vitest/`), so a failure's screenshot is kept and never committed.
- **B3.** **Each browser is an instance that names its project:** Chromium always,
  `{ browser: 'chromium', name: 'browser' }`; WebKit only where Safari matters,
  `{ browser: 'webkit', name: 'browser-webkit' }`. An instance's own `name` is its project's, so
  `--project browser` runs the Chromium tests alone. Playwright's WebKit on Linux is a WebKit build,
  not Safari: it catches engine differences, and a green run isn't Safari sign-off. A change that must
  work in Safari is checked there by a person, and `tasks.md` § Gate results says so.
- **B4.** **A browser test is `@critical` at most:** a browser takes more than a second to start (T4).
  Vitest collects a browser project's tests inside the browser, so a name filter alone still starts
  it: `test:smoke` names the projects it runs (T3), and a smoke run never starts a browser. With
  WebKit, `test:critical` names `unit`, `integration`, and `browser`, and `browser-webkit` runs with
  the regression tier: it doubles the browser's time, and an engine difference rarely needs every
  pull request.
- **B5.** **Tests use the page the way a person does:** elements found by role and accessible name,
  label, or text (`page.getByRole`), and assertions on what a person perceives — shown, hidden,
  focused, at a viewport size (`page.viewport()`) — never a CSS class or a computed style
  (`.claude/rules/testing.md` § What NOT to test). Visual comparison (`toMatchScreenshot`) isn't part
  of it; a project that adds it records the departure.
- **B6.** **Docker mode,** with the `docker` module: the browser runs in the `tools` service, which
  shares the app's dependency volume (`/adf-dev:dev-env`'s D6, D7).
  - **A glibc image** — Debian or Ubuntu, a release Playwright supports — for the Dockerfile's
    `runtime` stage, which every other stage starts from. Playwright's browsers don't run on musl
    (Alpine), and the native binaries some toolchains install (SWC, esbuild) differ between musl and
    glibc, so the app and the tools can't share one volume across them. The production image moves
    too: it runs the app the `build` stage installed on that image.
  - **The browser in the `tools` stage only,** never in `runtime`, `base`, or `dev`, which the app's
    service and the production build start from:
    `ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright`, outside the checkout and the dependency volume
    that mount over `/app`, then
    `RUN npx --no-install playwright install --with-deps --only-shell chromium` — a headless run
    uses the headless shell — and, with B3's WebKit, `webkit` too. The `tools` stage
    builds on the dependency install, not on the code (D6), so the browser's layers are rebuilt only
    when the lockfile changes, and every checkout with the same lockfile shares them.
  - **`make deps` builds the tools image first** (`$(COMPOSE) build tools`, cached while the
    lockfile is unchanged), so a new `playwright` in the lockfile brings its browser. Without it,
    the next run stops with `Executable doesn't exist`.
  - **The `tools` service** gets `shm_size: 1gb`, since Docker's 64 MB default starves Chromium, and
    `init: true`, which reaps the browser's processes. Never `ipc: host`: it shares the host's IPC
    namespace with the container `make run` runs any command in (D5).
- **B7.** **Native mode, or no `docker` module:** the browsers are installed on the host, at the
  version the lockfile pins. Native `make build` runs `npx --no-install playwright install chromium`
  (and `webkit`) after the dependency install; without the `docker` module,
  `docs/getting-started/DEV-SETUP.md` names that command.
- **B8.** **CI:** the job that runs `test:critical` installs the browser first —
  `npx --no-install playwright install --with-deps --only-shell chromium` — or runs in the
  Playwright image of the same version (`mcr.microsoft.com/playwright:v<version>-noble`). With
  WebKit, the regression job installs `webkit` too.

## Test first — `F`

- **F1.** **Red before the code**, at every tier and in every lane
  (`.claude/rules/testing.md` § Red, then green).
- **F2.** **The lowest layer that proves it:** a rule is a unit test in `node`; a component that
  needs no layout or browser API, a unit test in `jsdom` or `happy-dom`; one that does, a browser
  test (B); modules that must agree, an integration test; the whole stack in a browser, an
  end-to-end test (`/adf-dev:e2e`, F2). Without a browser project, a behavior only a browser shows
  is tested end to end.
- **F3.** **Run what you change** (`.claude/rules/testing.md` § Verification budget): the tests you
  wrote or changed while iterating, by name (`npx --no-install vitest run <file> -t "<name>"`) or their
  file when it runs in seconds — with the `docker` module, through `make test` with the one-file
  variable `AGENTS.md` § Quick reference names (`t=<file>`, `dev-env`'s C3), which runs
  them in the configured mode, never on the host; the feature suite once when a phase ends; `test:critical` before the
  local check; `test` once before delivery.
- **F4.** **Evidence:** `tasks.md` § Gate results records each tier run, its command and counts, and
  the red seen before the green.

## Where each fact lives

| Fact | Lives in |
|---|---|
| The tests, the configuration | `tests/`, `src/`, `vitest.config.ts` |
| The feature suites | `docs/TEST-SUITES.md` |
| The engine's version | `package.json`, exactly |
| Which browsers the browser project runs | `vitest.config.ts`, its instances (B3) |
| The browser's version | `playwright` in `package.json`, exactly; the image and each install take it from there (B6–B8) |
| How to run a tier or a feature suite | `AGENTS.md` § Quick reference, and `make help` |
| The conventions every session follows, and the project's departures | `.claude/rules/testing.md` § Tiers and feature suites |

## Conformance

`/adf-dev:unit` checks in this order, and reports each gap as the requirement's ID, what the
project has, and the change:

1. **Layout:** S1–S5.
2. **Tiers:** T1–T6 — the scripts exist, each tier's run passes, every smoke test is tagged and fast.
3. **Feature suites:** U1–U4 — every folder under the test roots is in `docs/TEST-SUITES.md`, and the reverse.
4. **Browser project,** where there is one: B1–B8 — `npm test -- --project browser` passes (in
   Docker mode, through `make test`, after `make deps`), and a smoke run starts no browser.

The F requirements are how tests get written; a review checks them on each change.
