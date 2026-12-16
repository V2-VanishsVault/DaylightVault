# Daylight Vault: the overall plan

Status: **foundation laid, waiting for the full brief.** The per-plugin plans below hold what's known so far and the questions the brief has to answer before a plugin's work starts.

## Phase 0: Foundation (this pull request)

- [x] Fresh monorepo: `lib/`, `plugins/`, `store/`, `tools/`, `docs/`
- [x] The hub (`lib/DaylightVault`): joins each plugin to the Daylight Vault family, waits for Daylight UI when a plugin loads first, newest copy wins
- [x] Five plugin skeletons that load, join the hub and show a General page
- [x] Build tool: check, package (hub embedded), touched, released, set-version, notes, link-lib
- [x] One workflow per plugin (CI + release), shared check and release workflows, repository checks
- [x] CODEOWNERS, CONTRIBUTING, pull request and issue templates, AGENTS.md
- [x] Architecture, releasing and upstream docs
- [ ] Push to GitHub, branch rules on `main` (needs the repository name settled)
- [ ] Daylight UI: plugin families pull request (docs/UPSTREAM.md)

## Phase 1: Plan each plugin (after the brief)

For each plugin, turn its brief into `docs/plans/<Plugin>.md`: features in order, each with what it does in play, its settings page, the Daylight UI calls it uses, what's missing from the API (an upstream pull request each), its data, and its tasks. Mark what reaches 1.0.

## Phase 2: Build in parallel

One agent session per plugin, each in its own worktree and branch, working only in `plugins/<Plugin>/`, `store/<Plugin>/` and `tools/<Plugin>/`. Changes to `lib/`, `tools/build.py` or the workflows go through this session, one pull request at a time, so the sessions never collide. Upstream Daylight UI work gets its own sessions in the fork, one feature each.

Every session works from: AGENTS.md, CONTRIBUTING.md, Daylight UI's API.md, ARCHITECTURE.md and its plugin's plan. Each feature is a pull request into `main` with its README, CHANGELOG and store updates.

## Phase 3: Store pages and 1.0

- Icon (`Media/icon.png`, white on transparent) and store branding per plugin
- Gallery screenshots per the shot list in `store/<Plugin>/gallery/README.md`, taken in game
- CurseForge and Wago descriptions finished in `store/<Plugin>/`
- 1.0 release of each plugin from its workflow
- You create the CurseForge and Wago projects; we add the upload steps (RELEASING.md, "Store uploads")

## Order of work

1. Push the foundation; plugin families upstream (every plugin's options layout depends on it, but nothing blocks on it: without it each plugin shows on its own).
2. Bug Vault first among the plugins: its error catching helps every other plugin's development, and a working version exists in the experimental repository to port from.
3. The rest in parallel, in whatever order the brief sets.

## Carried over from the experimental repository

`V2-VanishsVault/DaylightVault` (today's name, formerly Dream Arrows Classic) has two plugins built against API 1.25:

- `app/!BugVault` (1.0.0): a working error catcher with a Daylight UI window, bug button, data text and `/bugvault`. Port into Bug Vault, rewritten to these standards.
- `app/DisplayVault` (1.0.0): map arrows, palettes, gradients, bar textures, tooltip looks, item colors, glow styles. A candidate for Lustre Vault's first features, pending the brief.

Its tooling (build.py, the CI and release workflows) is the base of this repository's.
