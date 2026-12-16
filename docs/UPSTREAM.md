# Daylight UI changes we need

When Daylight UI's API can't do something a plugin needs, we add it to Daylight UI instead of leaning on its internals. The work happens in our fork, [V2-VanishsVault/DaylightUI](https://github.com/V2-VanishsVault/DaylightUI), one branch and one pull request per feature, following [their contribution rules](https://github.com/dayightt/DaylightUI/blob/main/CONTRIBUTING.md): ask on their Discord before building a feature, the smallest diff that does it, `luajit tests/run.lua --par` passing, the checklist filled in honestly, and `CHANGELOG.md` / `PatchNotes.lua` left alone.

## Pull requests

| Feature | Branch | API | Status | Used by |
|---|---|---|---|---|
| Plugin families: plugins sharing one entry in the options rail, each plugin's pages indented under its name | `feature/plugin-families` | 1.30 (proposed) | In progress | The hub (every plugin) |

The API number is our proposal; upstream assigns the real one when it merges. When it does, set `Vault.NEEDS` and the docs to match.

## Internals in use

Every use of a Daylight UI internal (anything not in API.md) is listed here with the pull request that will replace it, and marked `-- Internal:` in the code.

| Where | What | Replaced by |
|---|---|---|
| _none_ | | |
