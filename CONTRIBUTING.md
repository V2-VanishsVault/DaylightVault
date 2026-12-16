# Contributing to Daylight Vault

Every change reaches `main` through a pull request that a code owner (see `.github/CODEOWNERS`) approves. This page is what a pull request has to meet to be accepted. Review comes back on these points first.

Daylight Vault follows [Daylight UI's own standards](https://github.com/dayightt/DaylightUI/blob/main/README.md#contributing): its vision, its code style and its look rules apply here as if this were part of Daylight UI. Where this page and theirs differ, this page says so.

## Before you start

- **The reference.** Daylight UI's `API.md` (in its repository, and on [daylightui.com/plugins/guide](https://daylightui.com/plugins/guide)) is the only promised way to build on Daylight UI. Read the sections for what you're touching before you write a line. When the two copies differ, the repository's `API.md` for the Daylight UI version we target wins.
- **Ask first for big things.** Open an issue (or ask in the Discord) before a new feature, so we agree it fits before you build it. Bug fixes are welcome any time.
- **One plugin, one thing.** A pull request is one fix or one feature, in one plugin, with the smallest diff that does it. Hub (`lib/`) and tooling changes are their own pull requests.

## What every change has to meet

1. **It feels better to play.** Instant and clear in a fight, calm and pretty out of one, good without touching the options.
2. **Fight information never waits.** Animate freely, but nothing a fight needs waits for an animation.
3. **No cost when idle.** Nothing runs every frame while nothing is happening. Use events, throttles, or hide the frame.
4. **Safe in combat.** No taint. No hooks on the game's frames (`hooksecurefunc` on a game frame's method breaks the game's protected calls). Protected frames only touched out of combat. Secret values never compared, added, or tested in an `if`; pass them whole to setters. Check with `issecretvalue(x)`.
5. **Good defaults.** A default suits every class, role, group size and screen size.
6. **WoW: Forever only.** Interface 16001 runs on the modern client: secret values, `C_*` namespaces, Edit Mode. Code for old Classic clients usually doesn't apply. Check how the game really behaves (Daylight UI's `tools/api.lua`, or [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source) on the `forever` branch) instead of trusting memory.

## Building on Daylight UI

In order of preference:

1. **The promised calls** in `API.md`: `API.*`, the handle from `API.For(name)` (`me.Paint`, `me.On`, `me.Override`, `me.RegisterMover`...), `DaylightUI:RegisterModule`. They keep working from update to update.
2. **Nothing fits? Add it to Daylight UI.** Make the change in our fork of Daylight UI and send it upstream as its own pull request, following [their contribution rules](https://github.com/dayightt/DaylightUI/blob/main/CONTRIBUTING.md): one feature per pull request, their tests passing, their checklist filled in honestly. Track it in [docs/UPSTREAM.md](docs/UPSTREAM.md). A missing hook for plugins is a welcome upstream pull request.
3. **Only as a stopgap, Daylight UI's internals** (`DaylightUI:GetModule(name).ns`, `DaylightUI.Style`, `me.Hook`, `me.Wrap`). They can change in any update. Every use gets a comment starting `-- Internal:` that names what it uses and the upstream pull request that will replace it, and is listed in docs/UPSTREAM.md.

Never copy Daylight UI's code, art or text, or any other addon's, into this repository. Reading them to learn how they work is fine; write your own.

## Code style

Daylight UI's style, word for word where it applies:

- Lua 5.1, no `goto`. Plain ASCII in code and comments.
- Match the code around you. Before building something, look for where Daylight UI or another Vault plugin already does the same thing and do it the same way.
- Keep comments short and say why, not what. No chatty comments, no notes about how the code was written.
- A file starts with a short comment: what it is, and anything a reader must know before changing it.
- Fix the cause. Hiding a problem, switching a feature off, or defaulting it off isn't a fix.
- Reuse the helpers that exist instead of writing new copies.

### Patterns

- **Everything in the addon table.** `local ADDON, ns = ...` at the top of each file; share through `ns`. The only global Vault code sets is `DaylightVault`, the hub. A plugin that needs saved variables of its own (beyond its Daylight UI module) names them `<Plugin>DB`.
- **Join through the hub.** `Core.lua` calls `DaylightVault.Join(ADDON, { needs, color, blurb, ready })`; never `DaylightUI:RegisterPlugin` directly. `needs` names the newest API version the plugin calls, with a comment saying which call needs it.
- **Load order.** A plugin's `.toc` has `## Dependencies: DaylightUI`, so Daylight UI loads first. The one exception is a plugin that must load before every addon (Bug Vault): its folder starts with `!`, its `.toc` lists no dependencies, and it joins with `addon = "<folder>"`. `build.py check` holds both rules.
- **One settings module per plugin,** named after the plugin, registered in `ready`. Its first page (`main`) is what the plugin's name opens in the rail. Each feature adds a page after it. Every row has a `desc`. A card's on/off is its `switch`.
- **The overview.** A plugin with three or more settings pages makes its first page with `DaylightVault.Overview`: a card per settings page, with a picture, its name, one line about it and an Open button in the footer. Pictures are `Media/Cards/<page>.png`, 384x192, showing that page's feature in play; until one exists the card shows an accent wash. A plugin with one or two pages skips the overview: its name opens its settings.
- **Settings through Daylight UI.** `me.Get(ADDON, path)` / `me.Set(ADDON, path, value)`. Don't read settings while a file loads, except through `me.Get`, which API.md allows.
- **Events, not polling.** `me.On(event, fn)` for Daylight UI's events; a frame's `RegisterEvent` for the game's.
- **Paint and Attach, never move.** Restyle Daylight UI's frames with `me.Paint(kind, fn, { owns = {...} })`; add to them on `API.Attach(frame)`. Don't move, resize, show, hide or reparent Daylight UI's frames.
- **A feature is a file.** `Features/<Feature>.lua` (or a folder for a big one), listed in the `.toc` after `Core.lua`, with its settings page in the same file or beside it.

### Look

When a plugin draws its own window or control, it looks like Daylight UI:

- Windows and controls from the API's look kit: `API.Skin`, `API.Text`, `API.Button`, `API.Close`, `API.Switch`, `API.Input`, `API.Menu`, `API.Bar`, `API.Tab` and the rest. Never hand-build a control or use the game's templates.
- Text sizes `"tiny"`, `"small"`, `"body"`, `"head"`, `"title"`. Text colors from `API.Colors()` or `API.Accent()`, read when painting, never cached. No typed-in colors, no plain gray text.
- Calm text: values white, sentences soft white, labels tan. Color only the one or two words a glance needs.
- Things move: what appears, leaves, resizes or fills eases with `API.Fade` at `API.Speed.FAST`, `NORMAL` or `SLOW`.
- Re-read the look on Daylight UI's `StyleChanged` event.

A plugin may also give Daylight UI a look of its own (Lustre Vault does): that's allowed, and still goes through Paint and the look hooks API.md lists.

### Text

- Every string a player sees goes through the plugin's locale table: `L["Ready"]`, whole sentences with `%s` for the parts that change. English is the key; `Locales/<lang>.lua` files fill in translations.
- Write for players: short, plain words, what it does in play. Settings, chat lines, and changelog entries alike.

## Setting up

```bash
bun install
```

That installs the repository's tooling (Biome, rumdl, husky, lint-staged) and its git hooks. The plugins themselves are Lua and need none of it. You also need Python 3, LuaJIT and luacheck.

The hooks:

| Hook | Does |
|---|---|
| pre-commit | Refuses staged secrets (`.env` files, keys). Fixes the staged Markdown with rumdl and re-stages it. Runs Biome (fixing and re-staging) on staged JS, TS, JSON and CSS, and luacheck on staged Lua. Fails on anything it can't fix. |
| commit-msg | Checks the message: Conventional Commits with our scopes (below). |
| pre-push | Refuses pushes to `main`, then runs what CI runs: Biome, rumdl, luacheck and every plugin's build check. |

Don't skip them (`--no-verify`): CI runs the same checks and the branch rules require them.

## Testing in the game

`bun run dev:link` links every plugin into the game's AddOns folder (and the hub into each plugin's `Libs`), so `/reload` plays what's on disk. Whatever branch is checked out is what the game loads.

```bash
bun run dev:link -- --addons "/path/to/_forever_/Interface/AddOns"
bun run dev:link -- --addons "/path/to/_forever_/Interface/AddOns" --fork ~/path/to/DaylightUI
bun run dev:unlink -- --addons "/path/to/_forever_/Interface/AddOns"
```

Set `WOW_ADDONS` to the AddOns folder to leave out `--addons`. `--fork` also runs Daylight UI from a checkout of it, for testing a change we've made there: its folders (the core and every module) are moved into `AddOns.daylight-vault-backup` beside AddOns and linked to the checkout. `dev:unlink` takes every link away and moves them back. Quit the game, or at least log out, before linking or unlinking Daylight UI itself.

## Commits and pull requests

- **Conventional Commits**, scoped by plugin: `type(scope): subject`.
  - Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
  - Scopes: `lustre`, `bug`, `beacon`, `rare`, `guided` (one per plugin), `hub`, `tools`, `ci`, `docs`, `store`, `deps`, `repo`.
  - The subject reads like Daylight UI's own commits: one plain sentence, lower-case first word, no period, saying what changes for the player: `feat(lustre): let glows follow the accent color`, `fix(bug): keep the bug button in place after a reload`.
- Pull requests are squashed, so the pull request's **title** becomes the commit on `main`: it follows the same format, and CI checks it.
- Pull requests to Daylight UI itself follow Daylight UI's commit style instead (plain sentences, no type or scope).
- Fill in the pull request template honestly. "Not applicable" is a fine answer.
- Add a line under `## Unreleased` in the plugin's `CHANGELOG.md`, under New, Changed or Fixed. Unlike Daylight UI, we write release notes as we go: that section becomes the release's notes.
- A feature updates its documentation in the same pull request: the plugin's `README.md` (what it does, where its settings are, commands, API), and `store/<Plugin>/` (the store text and a row in the gallery's shot list).
- Before and after screenshots for anything visible.
- Don't change `## Version` in a feature pull request; releases do that (docs/RELEASING.md).

## Checks

CI runs these; the pre-push hook runs them too:

```bash
bun run check                       # Biome, rumdl, luacheck, every plugin's build check
python3 tools/build.py package <Plugin>
```

Then check it in game, with Daylight UI current: `/reload`, open the options (`/dui`), use the feature in and out of combat. `/dui plugintime` shows what the plugin costs. With BugSack or Bug Vault on, no errors.

## Bug reports

Open an issue with the bug form: which plugin, what you were doing, what you expected, and the full error text if there was one.
