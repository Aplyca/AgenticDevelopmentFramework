# 0103: An opt-in browser project for component tests, beside jsdom

- **Status:** accepted
- **Date:** 2026-12-05
- **Amends:** [0058](0058-test-tiers-and-feature-suites-with-vitest.md) — the unit specification's
  layers; [0084](0084-docker-mode-needs-nothing-on-the-host.md) — the `tools` stage builds on the
  dependency install, and the tools service never shares the host's IPC namespace

## Context

The unit specification gave a project two Vitest projects, `unit` and `integration`, and one test
environment per feature suite: `node`, or `jsdom` or `happy-dom` where the suite renders components.
A simulated DOM has no layout, no CSS media queries, and only partial focus and event behavior. A
form's keyboard flow, a modal's focus trap, a responsive layout, or a difference between Chromium
and WebKit could only be tested end to end: the whole stack running, its backend behind it, and
seconds per test. The `e2e` module keeps one `@smoke` test per critical flow, so the many states of
one critical component had no cheap place to live.

An adopting project looking for a component test layer found nothing between jsdom and the
end-to-end suite ([#214](https://github.com/aplyca/AgenticDevelopmentFramework/issues/214)). Its
app and tools images were Alpine-based. Playwright doesn't support musl, and the native binaries
some toolchains install (SWC, esbuild) differ between musl and glibc, so a browser couldn't simply
be added to the tools image that shares the app's dependency volume.

Two traps showed up while working out the Docker side. Playwright's browsers live outside
`node_modules`, so a browser installed in the image and a `playwright` package in the dependency
volume drift apart when `make deps` upgrades it. And the template's `tools` stage built on `dev`,
after `COPY . .`, so every layer it added was rebuilt on each code change and was different in every
worktree: a browser there would cost each worktree its own few hundred megabytes.

## Decision

- **An opt-in third Vitest project, `browser`:** Vitest browser mode with the Playwright provider,
  for components whose behavior needs a real browser to prove. Its files are `*.browser.test.ts` and
  `*.browser.test.tsx`, in their feature suite's folder like every test; `unit` excludes them, and
  `integration`'s files, so each file runs in one project.
- **Chromium always, WebKit where Safari matters,** as instances that name their projects:
  `browser` and `browser-webkit`. Playwright's WebKit on Linux is a WebKit build, not Safari: it
  catches engine differences, and a green run isn't Safari sign-off.
- **The cheapest layer that proves the behavior:** node, then a simulated DOM, then the browser,
  then end to end. A jsdom test that mocks `matchMedia` to test a breakpoint proves the mock.
- **Browser tests are `@critical` at most.** A browser takes more than a second to start, and
  Vitest collects a browser project's tests inside the browser, so `test:smoke` names the `unit` and
  `integration` projects and a smoke run never starts one. With WebKit, `test:critical` leaves
  `browser-webkit` to the regression tier: it doubles the browser's time.
- **The configuration sets `headless: true`,** since Vitest's default opens a window outside CI and
  a container has no display, and keeps failure screenshots in one git-ignored folder. Tests find
  elements the way a person does and assert what a person perceives — never a style. Visual
  comparison isn't part of it.
- **Docker mode:**
  - a glibc image for the Dockerfile's `runtime` stage, which every other stage starts from, since
    `dev` and `tools` share the dependency volume;
  - the browser and its system libraries in the `tools` stage only, never in `dev`, which the
    production build starts from, at `PLAYWRIGHT_BROWSERS_PATH=/ms-playwright`, outside the
    checkout and the volume;
  - the production image starts over from `runtime` and copies in, in one layer, the app the
    `build` stage built and pruned of its development dependencies (dev-env's C11), so Playwright's
    packages, like the test runner's, never reach it — for every project, in the template;
  - the `tools` stage builds on the dependency install, not on `dev` — for every project, in the
    template and in D6 — so a code change never rebuilds what it adds, and checkouts with the same
    lockfile share its layers;
  - `make deps` builds the tools image first, so a new `playwright` in the lockfile brings its
    browser;
  - the tools service gets `shm_size` and `init: true`, and D5 forbids `ipc: host`, which would share
    the host's IPC namespace with the container `make run` runs any command in.
- **Native mode and CI install the browsers:** native `make build` after the dependency install;
  the CI job that runs `test:critical` before the run, or in the Playwright image.
- **`/adf-dev:unit` gains a `browser` mode** that adds the project to an existing suite; `set up`
  offers it.

## Consequences

- A critical component's states get a layer that runs in seconds, with no backend, and on every pull
  request. The end-to-end suite keeps the flows across pages.
- **Costs, all opt-in:**
  - Docker mode: the tools image gains the browser and its system libraries, roughly half a gigabyte
    to 0.8 GB, once per machine for each lockfile.
  - A lockfile change rebuilds the browser's layers, about a minute.
  - Moving an Alpine base to glibc grows the images by the base's difference, the production
    image's too: it runs the app installed on that base.
  - CI: the job that runs `test:critical` installs the browser first, roughly one to two minutes per
    pull request.
  - A browser test file takes a few seconds against under one in jsdom.
- Every Docker-mode project's `tools` stage moves to `FROM base`: a three-line Dockerfile change that
  `/adf-dev:dev-env`'s audit names (D6). Until it's made, nothing breaks; the tools image is just
  rebuilt with each code change.
- Every Docker-mode project with a production-like run gets a smaller production image: no
  development dependency and no package manager cache. The merge splits the first stage into
  `runtime` and `base`, renames `prod` to `build` with the prune after the build, and adds a `prod`
  that copies `/app` from it; an `ENV` the build set, or a file the install writes outside `/app`,
  moves to `prod` by hand.
- A project that never adds the browser project changes nothing else.

## Alternatives considered

- **Only jsdom or happy-dom.** Rejected: neither has layout, media queries, or a browser's focus
  handling. A test that mocks them proves the mock.
- **More end-to-end tests.** Rejected: each one needs the whole stack and takes seconds, and the
  suite keeps one smoke test per flow on purpose.
- **Playwright's component testing.** Rejected: still experimental, and a second runner with its
  own configuration and tiers beside Vitest.
- **In Docker mode, a separate service on the Playwright image.** Rejected: the browser tests import
  the app's code, so the service needs the app's whole dependency tree, a second install in a volume
  of its own per worktree. The image's Node.js may not match the app's.
- **The browser in a shared volume that `make deps` fills.** Rejected: one copy per machine, but
  every checkout's container installs from the same path, so Playwright's cleanup of browsers no
  installation uses can remove one another checkout still needs, and the volume grows with every
  version. In the image, the browser's version follows the lockfile.
- **Pruning in the production stage that builds on `dev`.** Rejected: it keeps the development
  dependencies out of what the server runs, but a later layer can't shrink an earlier one, so the
  install layer below still ships them, Playwright's packages included.
