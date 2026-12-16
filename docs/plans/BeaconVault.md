# Beacon Vault: plan

**Brief so far:** Visual markers and sounds on collectible resources in the world, like the Lueur addon does.

Status: waiting for the full brief. Fill in Features and Tasks from it, then hand this plan to the plugin's session.

## Open questions

- Which resources: herbs, ore, chests, fishing pools, treasure, quest objects?
- Markers where: on the object in the world, on the minimap, on the world map, at the screen's edge?
- What WoW: Forever lets an addon see of nearby objects (check with Daylight UI's `tools/api.lua` and the game's UI source on the `forever` branch before designing).
- Sounds: which events, our own sound files?

## Features

_One section per feature, in build order: what it does in play; its settings page and rows; the Daylight UI calls it uses (API.md section and version); anything missing from the API (an upstream pull request, docs/UPSTREAM.md); its saved data; how to check it in game; its gallery shot. Mark which reach 1.0._

## Tasks

- [ ] Research what the client exposes for nearby gatherables (a short write-up in this plan before any code)
- [ ] Markers and sounds per resource type, each with its own setting
- [ ] Media: our own marker art and sounds (tools/BeaconVault/)
- [ ] README: every feature, its settings, commands and API
- [ ] Store: `store/BeaconVault/curseforge.md`, `wago.md`, the gallery shot list and the screenshots
- [ ] Icon: `Media/icon.png`, white on transparent (Daylight UI tints it)
- [ ] 1.0 release from its workflow
