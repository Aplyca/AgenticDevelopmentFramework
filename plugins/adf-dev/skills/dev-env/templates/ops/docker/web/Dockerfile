# syntax=docker/dockerfile:1

# The app's images. The base stage is the runtime and the dependencies; dev is the app for local
# development (`target: dev` in compose.yaml); tools is what the checks and `make run` start; prod is
# the production build, for `make prod`. Every line marked CUSTOMIZE is the stack's.

# CUSTOMIZE: the base image, pinned to a version — e.g. the Node.js image the newsletter site runs on.
# A glibc one (Debian, Ubuntu) where the tools run a browser: the unit module's browser project
# doesn't run on musl (Alpine).
FROM <image>:<version> AS base
WORKDIR /app

# CUSTOMIZE: the dependency manifests, then the install, so the layer is rebuilt only when they change.
# It fills a new dependency volume (compose.yaml's deps); make deps keeps that volume up to date.
COPY <manifests> ./
RUN <install command>

# The app for local development: `target: dev` in compose.yaml
FROM base AS dev
COPY . .

# CUSTOMIZE: the port the app listens on, as compose.yaml publishes it
EXPOSE 3000
# CUSTOMIZE: the dev command, listening on every interface so the published port reaches it
CMD ["<dev command>"]

# The tools: what make deps, test, lint, format, typecheck, and run start — `target: tools` in
# compose.yaml's tools service, with the whole checkout mounted over /app. It builds on base, not
# dev: it needs no copy of the code, so a code change never rebuilds what it adds, and every checkout
# with the same lockfile shares its layers (D6). No Docker CLI: a tool that needs the Docker daemon
# gets a service of its own (D8).
FROM base AS tools
# CUSTOMIZE: what only the checks need and the app doesn't — a system library a linter loads, the
# unit module's browser (its B6) — or nothing
CMD ["sh"]

# Optional: the production build, as a deploy builds it, and the production server — `target: prod`
# in compose.yaml's web-prod. Delete it with that service if the project has no production-like run.
FROM dev AS prod
# CUSTOMIZE: the production build command
RUN <build command>
# CUSTOMIZE: drop the development dependencies the build needed, as the deploy does — e.g.
# `npm prune --omit=dev` — so the server runs without the test runner, the linters, or Playwright,
# and an import of one at run time fails here, not in production. Delete the line if the deploy
# keeps them. The image isn't smaller for it: the install layer below still holds them, so an image
# shipped as it is, that must be small, copies the pruned app into a stage of its own.
RUN <prune command>
# CUSTOMIZE: the production server, listening on every interface
CMD ["<production server command>"]
