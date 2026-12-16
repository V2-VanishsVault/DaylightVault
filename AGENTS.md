# Notes for AI coding tools

Daylight Vault is a monorepo of World of Warcraft: Forever plugins for Daylight UI. Before writing code:

1. Read [CONTRIBUTING.md](CONTRIBUTING.md). It is binding: Daylight UI's standards, our patterns, and what a pull request must meet.
2. Read Daylight UI's `API.md`. Locally it is in the fork at `~/Developer/Game Mods/DaylightUI/API.md` (keep that checkout on `main`, pulled from upstream). It is the reference for every call; never invent a call that isn't in it or in Daylight UI's files. The web copy at daylightui.com/plugins/guide can lag behind the repository's.
3. Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for how the hub and plugins fit, and the plugin's plan in [docs/plans/](docs/plans/).

Rules that reviews come back on most:

- WoW: Forever runs the modern client (Interface 16001, Midnight 12.x rules): secret values in combat and under restrictions, `C_*` namespaces. Code for old Classic clients usually doesn't work. Check a game function with Daylight UI's `luajit tools/api.lua <Name>` before using it.
- Never copy Daylight UI's code, art or text, or any other addon's, into this repository. Daylight UI is source-available, not open source. Reading its files to learn how it works is fine; write your own code.
- Use API.md's calls first. When none fits, the fix is a pull request to Daylight UI (our fork, one feature per pull request, their tests passing), tracked in docs/UPSTREAM.md, not a dependency on internals. An internal used as a stopgap is marked `-- Internal:` and listed there.
- Plugins join through `DaylightVault.Join` (lib/DaylightVault), never `DaylightUI:RegisterPlugin` directly.
- Work in one plugin per change. Don't edit `lib/`, `tools/` or `.github/` from a plugin's change; those are their own pull requests.
- Run `bun install` once so the git hooks run; never bypass them with `--no-verify`. Commit messages and pull request titles are Conventional Commits with our scopes (CONTRIBUTING.md, "Commits and pull requests").
- Never push to `main`, merge pull requests, create tags or run releases unless the person you're working for asks.
- Commit messages end with the attribution line your tool gives you.
