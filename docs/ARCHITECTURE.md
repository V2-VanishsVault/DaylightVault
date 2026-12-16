# Architecture

## The pieces

- **Daylight UI** is the addon everything runs on. Plugins reach it through `DaylightUI.API` (documented in its `API.md`) and `DaylightUI:RegisterPlugin` / `RegisterModule`.
- **The hub**, `lib/DaylightVault/DaylightVault.lua`, is a small library every Vault plugin embeds at `Libs/DaylightVault/`. It sets one global, `DaylightVault`.
- **A plugin** is one addon in `plugins/<Plugin>/`, installed, enabled and released on its own. It needs Daylight UI and nothing else; no Vault plugin needs another one.

## One entry in the options window

Daylight UI lists each registered plugin as its own section under a Plugins heading in its options rail. We want one entry for all of ours:

```text
PLUGINS
◆ Daylight Vault
    Lustre Vault          opens its overview: a card per page, each with an Open button
        Glows
        Bars
    Bug Vault             (folded until picked; only the picked plugin's pages unfold)
```

Daylight UI 3.0 (API 1.29) can't do that, so we're adding it upstream: **plugin families** (API 1.30, see docs/UPSTREAM.md). A plugin registered with `family = "Daylight Vault"` is listed inside that family's entry: the plugin's title as a row that opens its first page, and its pages indented under it. Everywhere else (General › Plugins with its switch and credit, profiles, `API.OpenOptions("plugin:<name>")`) it stays its own plugin.

The hub passes `family` and the family color for every plugin, so no plugin has to, and so there's no hub addon to install: whichever Vault plugin registers first makes the entry, the rest join it. On a Daylight UI without families, RegisterPlugin ignores the field and each plugin gets its own section as usual. Nothing else changes.

## The hub

```lua
local Vault = DaylightVault
local L = Vault.Locale()
Vault.Join(ADDON, {
    needs = { 1, 29 },          -- the newest API the plugin calls; the hub never asks for less than Vault.NEEDS
    color = "f2c46d",           -- the plugin's own color
    blurb = L["One line."],
    ready = function(me, API)   -- me = API.For(ADDON)
        ns.RegisterSettings()   -- DaylightUI:RegisterModule(ADDON, { plugin = ADDON, ... })
    end,
})
```

- **When it registers.** If Daylight UI has loaded, at once (the plugin's `.toc` has `## Dependencies: DaylightUI`, so it usually has). A plugin that loads before Daylight UI on purpose (Bug Vault, to catch errors from the start) is registered at `PLAYER_LOGIN`, when Daylight UI is set up and starts its modules. Such a plugin's folder starts with `!` and its `.toc` lists no dependencies, so the game loads it before every addon; it joins with its plain name and `addon = "<folder>"` (`Vault.Join("BugVault", { addon = "!BugVault", ... })`). `tools/build.py` knows the plugin by the plain name in tags, zips, `store/` and workflows, and `build.py folder` gives the folder.
- **When `ready` runs.** Once Daylight UI has taken the plugin and all of the plugin's own files have loaded (its `ADDON_LOADED`), never while they're still loading. So `Core.lua` can call `Join` first thing and `ready` can still call what `Options.lua` and the feature files define. `tests/hub.lua` loads every plugin file by file, as the game does, and checks this.
- **Copies.** Every plugin ships its own copy of the hub, maybe of different versions. Each copy carries `MINOR`; the newest one loaded replaces the functions and keeps the state (`members`, `order`, `waiting`). Raise `MINOR` with every change to the file, and keep changes backward compatible: an old plugin's call must still work.
- **What it knows.** `Vault.Members()` and `Vault.Has(name)` tell which Vault plugins are running, for features that work better together (Bug Vault's reports can name the other Vault plugins' versions, for example). A plugin must still work alone.
- **The overview page.** `Vault.Overview(addon, { label, desc, cards })` returns a plugin's first page: one card per settings page (picture, name, a line, an Open button in its footer that calls `API.OpenOptions`). It's drawn in a `custom` row with the API's look kit and colors, read each time the page lays out. Search finds the page by its cards' names, and the pages themselves as usual.
- **Locale.** `Vault.Locale()` gives a table where a missing key reads as itself: English text is the key, and `Locales/<lang>.lua` sets translations.

## A plugin's shape

```text
plugins/<Plugin>/
  <Plugin>.toc          Title "<Name> (DaylightUI Plugin)", Category "DaylightUI Plugins", Group "<Plugin>";
                        Libs\DaylightVault\DaylightVault.lua listed first
  Core.lua              joins the hub
  Options.lua           its settings module and General page
  Features/<Feature>.lua   one file (or folder) per feature, with its page
  Locales/<lang>.lua    translations
  Media/                icon.png (white on transparent; Daylight UI tints it) and the plugin's art
  README.md             player and author documentation
  CHANGELOG.md          ## Unreleased, then one section per version
```

Settings live in the plugin's Daylight UI module, so they ride in the player's profiles. Data that must be there before Daylight UI starts, or that isn't a setting (Bug Vault's caught errors, Rare Vault's seen rares), goes in the plugin's own `<Plugin>DB` saved variables.

## Building and releasing

`tools/build.py` checks a plugin (its `.toc`, the files it lists, its README and CHANGELOG), packages it with the hub copied in and the license added, and reads its release notes. Each plugin has its own workflow in `.github/workflows/<plugin>.yml`; two shared ones (`_check.yml`, `_release.yml`) do the work. See RELEASING.md.
