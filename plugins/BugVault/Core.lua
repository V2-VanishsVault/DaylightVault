-- Bug Vault: catches, shows and reports Lua errors.
-- Joins the Daylight Vault hub, which lists it under Daylight Vault in Daylight
-- UI's options, then starts its settings. What it builds is planned in
-- docs/plans/BugVault.md.

local ADDON, ns = ...
local Vault = DaylightVault
local L = Vault.Locale()
ns.L = L

-- The newest Daylight UI calls this plugin uses. Raise it with the first
-- call from a newer API version (API.md, "The promise").
ns.NEEDS = { 1, 29 }

Vault.Join(ADDON, {
    needs = ns.NEEDS,
    color = "e07a5f",
    blurb = L["Catches, shows and reports Lua errors."],
    ready = function(me, API)
        ns.me, ns.API = me, API
        ns.RegisterSettings()
    end,
})
