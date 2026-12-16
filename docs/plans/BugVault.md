# Bug Vault: plan

**Brief so far:** A bug catching, display and reporting tool, with an API for other addon authors. Later: Divide and Conquer mode, performance reporting, and more.

Status: waiting for the full brief. Fill in Features and Tasks from it, then hand this plan to the plugin's session.

## Open questions

- Load before Daylight UI to catch errors from the very start (the experimental `!BugVault` folder and no `Dependencies`)? Daylight UI refuses an addon that *requires* it without the plugin tag, but one that only lists it in `OptionalDeps` keeps working: settle the folder name, the load order and how it joins the hub (the hub already registers late at PLAYER_LOGIN for this).
- Reporting: copy for authors, save to disk, anything else (a link, a formatted issue)?
- The API: what other addons can do (register as an error source, get their errors, add context to a report, be told when theirs happen).
- Divide and Conquer and performance reporting: scope for 1.0 or later?

## Features

*One section per feature, in build order: what it does in play; its settings page and rows; the Daylight UI calls it uses (API.md section and version); anything missing from the API (an upstream pull request, docs/UPSTREAM.md); its saved data; how to check it in game; its gallery shot. Mark which reach 1.0.*

## Tasks

- [ ] Port the experimental catcher, window, bug button, data text and `/bugvault`, rewritten to these standards
- [ ] Its errors in `BugVaultDB` (needed before Daylight UI starts), settings in its module
- [ ] A documented public API (`BugVault.API`) with a version promise like Daylight UI's, and a section in its README for authors
- [ ] Later: Divide and Conquer mode; performance reporting
- [ ] README: every feature, its settings, commands and API
- [ ] Store: `store/BugVault/curseforge.md`, `wago.md`, the gallery shot list and the screenshots
- [ ] Icon: `Media/icon.png`, white on transparent (Daylight UI tints it)
- [ ] 1.0 release from its workflow
