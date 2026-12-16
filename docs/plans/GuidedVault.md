# Guided Vault: plan

**Brief so far:** Leveling and quest guidance in the Daylight UI ecosystem: a restyle of the Polestar addon (preferred), or our own guide built for Daylight UI.

Status: waiting for the full brief. Fill in Features and Tasks from it, then hand this plan to the plugin's session.

## Open questions

- Polestar's license and whether its author welcomes a restyle plugin. A restyle that ships none of Polestar's code (only Paint / skins over its windows, `me.RegisterSkin`) needs Polestar installed; anything that copies its code or data needs permission.
- If we build our own: where the guide content comes from, and its scope for 1.0.

## Features

_One section per feature, in build order: what it does in play; its settings page and rows; the Daylight UI calls it uses (API.md section and version); anything missing from the API (an upstream pull request, docs/UPSTREAM.md); its saved data; how to check it in game; its gallery shot. Mark which reach 1.0._

## Tasks

- [ ] Read Polestar's license and structure; decide restyle or rebuild with you
- [ ] Restyle path: `me.RegisterSkin("Polestar", ...)` and our own pieces on its frames, never copying its code
- [ ] Rebuild path: a plan of its own, written once the content source is settled
- [ ] README: every feature, its settings, commands and API
- [ ] Store: `store/GuidedVault/curseforge.md`, `wago.md`, the gallery shot list and the screenshots
- [ ] Icon: `Media/icon.png`, white on transparent (Daylight UI tints it)
- [ ] 1.0 release from its workflow
