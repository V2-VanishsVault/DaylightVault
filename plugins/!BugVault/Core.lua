-- Bug Vault: catches, shows and reports Lua errors.
-- Its folder is !BugVault, with no dependencies, so the game loads it before
-- every other addon, Daylight UI too, and it sees their errors as they load.
-- It joins the Daylight Vault hub as BugVault; the hub registers it with
-- Daylight UI at login, once Daylight UI has loaded, then starts its settings.
-- What it builds is planned in docs/plans/BugVault.md.

local ADDON, ns = ...      -- ADDON is the folder, !BugVault
ns.NAME = "BugVault"       -- the plugin's name in Daylight UI and the hub
local Vault = DaylightVault
local L = Vault.Locale()
ns.L = L

-- The newest Daylight UI calls this plugin uses. Raise it with the first
-- call from a newer API version (API.md, "The promise").
ns.NEEDS = { 1, 29 }

Vault.Join(ns.NAME, {
    addon = ADDON,
    needs = ns.NEEDS,
    color = "e07a5f",
    blurb = L["Catches, shows and reports Lua errors."],
    ready = function(me, API)
        ns.me, ns.API = me, API
        ns.RegisterSettings()
    end,
})
