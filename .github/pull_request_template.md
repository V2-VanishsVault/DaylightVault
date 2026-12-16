## What this changes

<!-- What was wrong, or what this adds, in one or two sentences. Link the issue. -->

**Plugin:** <!-- Lustre Vault / Bug Vault / Beacon Vault / Rare Vault / Guided Vault / hub (lib/) / tooling / docs -->

## How I checked it

<!-- What you did in game, and on which class / group size if it matters. -->

- [ ] One fix or feature, in one plugin (CONTRIBUTING.md)
- [ ] `bun run check` passes (Biome, rumdl, luacheck, plugin checks)
- [ ] The title is a Conventional Commit with our scope: `feat(lustre): ...`
- [ ] Checked in game with the current Daylight UI, no Lua errors
- [ ] Before and after screenshots (if anything visible changed)
- [ ] Nothing new runs every frame while idle
- [ ] Safe in combat (no secret values compared, no protected frames touched in combat, no hooks on game frames)
- [ ] Only calls from Daylight UI's API.md; any internal use is marked `-- Internal:` and listed in docs/UPSTREAM.md
- [ ] Every player-visible string goes through `L[...]`
- [ ] `CHANGELOG.md` has a line under Unreleased
- [ ] README and `store/<Plugin>/` updated for a new feature
