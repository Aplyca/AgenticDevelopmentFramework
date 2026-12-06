# Browser — a browser project beside `unit` and `integration`

`/adf-dev:unit` reads this for the browser mode (step 4), with
`<this skill's base directory>/SPECIFICATION.md`, and the set up mode reads it from step 3 once the
developer chose the browser project. The requirement IDs below are the specification's.

1. **Triage it.** `/adf:triage`, the careful lane at least, done when "`npm test -- --project browser`
   passes, a smoke run starts no browser, and one browser test was seen failing".
2. **Agree on what it's for.** Name the components that need a real browser and why — the layout,
   the focus, the keyboard (B1) — and the browsers: Chromium, and WebKit only where Safari matters
   (B3). List the packages and their versions (B2): `@vitest/browser-playwright` at Vitest's own
   version, `playwright` at its newest release at least two weeks old, and the UI framework's render
   package. In Docker mode on a musl base (Alpine), say what moves to glibc: the `runtime` stage, and
   with it every image, the production one included (B6). The developer decides. Wait.
3. **Write the configuration (S2, B2–B4).**
   - In `vitest.config.ts`, add the `browser` project: `*.browser.test.ts` and `*.browser.test.tsx`,
     `enabled: true`, `provider: playwright()`, `headless: true`, the instances with their names,
     and `screenshotDirectory` set to a folder `.gitignore` lists.
   - Make `unit` exclude `*.int.test.ts` and the browser files, with `...configDefaults.exclude`.
   - Name the projects in `test:smoke` and, with WebKit, in `test:critical` (T3).
   - Add the packages, pinned exactly, with the project's package manager, so the lockfile changes
     with them — in Docker mode through `make run`, never on the host (`/adf-dev:dev-env`'s M11).
4. **Install the browser where the tests run.**
   - **Docker mode (B6).** In the app's Dockerfile: the glibc image for `runtime`, the `tools` stage
     built `FROM base` (`/adf-dev:dev-env`'s D6), and in it `PLAYWRIGHT_BROWSERS_PATH` and the
     browser install. In `compose.yaml`'s tools service: `shm_size: 1gb` and `init: true`. In
     `ops/docker/Makefile`, `deps` builds the tools image first. Then `make build`, which rebuilds
     the images from the new lockfile and runs `make deps`.
   - **Native mode (B7).** In `ops/native/Makefile`, `build` installs the browsers after the
     dependencies. In Docker mode, check this file by reading it — never by running it.
   - **No `docker` module (B7).** Run the browser install on the host, and name it in
     `docs/getting-started/DEV-SETUP.md`.
5. **Write one browser test.** For the first component step 2 named, pin one behavior it has
   (B5): write the test in its feature suite's folder, run it green, break the behavior on purpose,
   watch the test fail for its assertion, and restore it (`.claude/rules/testing.md` § Red, then
   green). Tag it `@critical` when it's a delivered feature's main criterion (T5, B4).
6. **Prove it.** Run the browser project — `npm test -- --project browser`, or in Docker mode
   `make run cmd='npx --no-install vitest run --project browser'` — then `test:smoke`, and check that
   its output names no browser project, and `test:critical`.
7. **Fill the project's copies:**
   - `.claude/rules/testing.md` § Tiers and feature suites: the browser project's command, the
     browsers, and any departure with why;
   - `AGENTS.md` § Quick reference: the browser project's command;
   - `docs/getting-started/DEV-SETUP.md`: where the browser comes from, and in Docker mode that a
     `playwright` upgrade needs `make deps`;
   - the CI pipeline, where it runs `test:critical`: the browser install before the run, or the
     Playwright image, and `webkit` in the regression job with WebKit (B8). Say what the pipeline
     change is, and make it in this task.
