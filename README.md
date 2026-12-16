# Daylight Vault

World of Warcraft: Forever plugins for [Daylight UI](https://www.daylightui.com/), by Vanish. Each plugin is its own addon, installed and released on its own. Installed together, they share one **Daylight Vault** entry in Daylight UI's options window: each plugin listed under it by name, its settings pages indented beneath.

| Plugin | Folder | What it is | Status |
|---|---|---|---|
| [Lustre Vault](plugins/LustreVault/README.md) | `plugins/LustreVault` | Visual tweaks and additions for a richer Daylight UI. | Planning |
| [Bug Vault](plugins/!BugVault/README.md) | `plugins/!BugVault` | Catches, shows and reports Lua errors, with an API for other addons. | Planning |
| [Beacon Vault](plugins/BeaconVault/README.md) | `plugins/BeaconVault` | Markers and sounds on gatherable resources. | Planning |
| [Rare Vault](plugins/RareVault/README.md) | `plugins/RareVault` | Finds rare creatures and tells you when one is near. | Planning |
| [Guided Vault](plugins/GuidedVault/README.md) | `plugins/GuidedVault` | Leveling and quest guidance in the Daylight UI look. | Planning |

## How it fits together

```text
lib/DaylightVault/     the hub every plugin embeds: joins Daylight UI as part of the Daylight Vault family
plugins/<Plugin>/      one addon: <Plugin>.toc, its Lua, Media, Locales, README.md, CHANGELOG.md (all of it ships)
store/<Plugin>/        CurseForge and Wago descriptions and the screenshot gallery (never ships)
tools/build.py         checks, versions and packages any plugin
tools/<Plugin>/        that plugin's generators and source art (never ships)
docs/                  architecture, releasing, and the plans
.github/workflows/     one workflow per plugin, two shared ones they call, and the repository checks
```

There is no hub addon to install. The first Vault plugin that loads makes the Daylight Vault entry and the others join it. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Requirements

- World of Warcraft: Forever (Interface 16001)
- Daylight UI 3.0 or newer. The shared Daylight Vault entry needs Daylight UI's plugin families (API 1.30, proposed upstream); with an older Daylight UI each plugin shows in its own section and everything else works the same.

## Playing from the repository

```bash
python3 tools/build.py link-lib
```

That links the hub into each plugin's `Libs/` folder (git ignores the links). Then link each plugin you want into the game's AddOns folder, named as its folder (fish):

```fish
ln -s (pwd)/plugins/LustreVault "/path/to/World of Warcraft/_forever_/Interface/AddOns/LustreVault"
```

`/reload` in game picks up changes.

## Checking a plugin

The same checks CI runs:

```bash
python3 tools/build.py check LustreVault
luacheck lib plugins
python3 tools/build.py package LustreVault
```

`package` writes `dist/<Plugin>-<version>.zip`, holding one `<Plugin>/` folder with the hub copied into `Libs/`, ready to unzip into `Interface/AddOns`.

## Releases

Each plugin has its own workflow, its own version and its own tags (`<Plugin>/v<version>`). See [docs/RELEASING.md](docs/RELEASING.md).

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) first. Every pull request is reviewed by the code owners and has to meet it.

## Our own work

Every plugin here is our own work. Daylight UI's files may be read to see how it works, and other addons may be looked at to see what players find useful, but none of their code, art or text is copied into this repository. Daylight UI is source-available, not open source: see its license.

## License

MIT, see [LICENSE](LICENSE). Daylight UI itself is not covered by it.
