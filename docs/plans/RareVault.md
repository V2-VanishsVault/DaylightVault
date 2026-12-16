# Rare Vault: plan

**Brief so far:** A rare scanner and notifier, like the RareScanner addon.

Status: waiting for the full brief. Fill in Features and Tasks from it, then hand this plan to the plugin's session.

## Open questions

- How rares are found: nameplates, vignettes, the target, the minimap, combat log, group chat?
- The alert: a Daylight UI window, a proc-style alert (`me.AddProcAlert`), a sound, a waypoint, a chat link for the group?
- A database of known rares (where it comes from, how it's kept up to date) or only live detection?

## Features

_One section per feature, in build order: what it does in play; its settings page and rows; the Daylight UI calls it uses (API.md section and version); anything missing from the API (an upstream pull request, docs/UPSTREAM.md); its saved data; how to check it in game; its gallery shot. Mark which reach 1.0._

## Tasks

- [ ] Research what the client exposes for spotting rares in WoW: Forever (a short write-up here before code)
- [ ] Detection, de-duplication and a "seen" history in `RareVaultDB`
- [ ] The alert and its settings
- [ ] README: every feature, its settings, commands and API
- [ ] Store: `store/RareVault/curseforge.md`, `wago.md`, the gallery shot list and the screenshots
- [ ] Icon: `Media/icon.png`, white on transparent (Daylight UI tints it)
- [ ] 1.0 release from its workflow
