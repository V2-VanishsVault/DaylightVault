# Lustre Vault: plan

**Brief so far:** Visual tweaks and additions for an enhanced experience.

Status: waiting for the full brief. Fill in Features and Tasks from it, then hand this plan to the plugin's session.

## Open questions

- Which tweaks and additions, and which come first? (DisplayVault's arrows, palettes, gradients, bar textures, tooltip looks, item colors and glow styles are candidates.)
- Does it restyle Daylight UI's own frames (Paint, shell styles, accents, themes) or add new pieces, or both?
- Is any of it a theme (`me.AddTheme`) players apply in one click?

## Features

_One section per feature, in build order: what it does in play; its settings page and rows; the Daylight UI calls it uses (API.md section and version); anything missing from the API (an upstream pull request, docs/UPSTREAM.md); its saved data; how to check it in game; its gallery shot. Mark which reach 1.0._

## Tasks

- [ ] Port or rewrite the agreed DisplayVault features to these standards, one feature per pull request
- [ ] One settings page per feature, each with a live sample where it helps (`sample`)
- [ ] Media: art made by us (tools/LustreVault/ holds the generators and sources)
- [ ] README: every feature, its settings, commands and API
- [ ] Store: `store/LustreVault/curseforge.md`, `wago.md`, the gallery shot list and the screenshots
- [ ] Icon: `Media/icon.png`, white on transparent (Daylight UI tints it)
- [ ] 1.0 release from its workflow
