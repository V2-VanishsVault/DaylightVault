# Bug Vault (DaylightUI Plugin)

Catches every addon's Lua errors, shows them in a Daylight UI window and helps you report them. Has an API other addons can hook into.

> Status: in development. Not released yet. The plan is in [docs/plans/BugVault.md](../../docs/plans/BugVault.md).

## Requirements

- World of Warcraft: Forever (Interface 16001)
- [Daylight UI](https://www.daylightui.com/) 3.0 or newer (plugin API 1.29)

## Installing

Download the zip from the [releases](https://github.com/V2-VanishsVault/DaylightVault/releases?q=BugVault) (CurseForge and Wago after 1.0) and unzip it into `Interface/AddOns`. The folder must be named `!BugVault`: the `!` makes the game load it before every other addon, so it catches errors from the moment they load.

## Where to find it

Open Daylight UI's options (`/dui`). Under **Plugins**, open **Daylight Vault**, then **Bug Vault**. Its pages are listed under its name.

## Features

_Filled in as features land. Each one gets a short section: what it does in play, where its settings are, and a screenshot from `store/BugVault/gallery/`._

## Settings

| Page | What's on it |
|---|---|
| General | About Bug Vault |

## Commands

None yet.

## For addon authors

None yet.

## Reporting a problem

Open an [issue](https://github.com/V2-VanishsVault/DaylightVault/issues/new/choose) and pick Bug Vault. Include the full error text if there was one.
