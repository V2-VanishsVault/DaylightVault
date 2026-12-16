-- Lustre Vault: visual tweaks and additions for Daylight UI.
-- Joins the Daylight Vault hub, which lists it under Daylight Vault in Daylight
-- UI's options, then starts its settings. What it builds is planned in
-- docs/plans/LustreVault.md.

local ADDON, ns = ...
local Vault = DaylightVault
local L = Vault.Locale()
ns.L = L

-- The newest Daylight UI calls this plugin uses. Raise it with the first
-- call from a newer API version (API.md, "The promise").
ns.NEEDS = { 1, 29 }

Vault.Join(ADDON, {
    needs = ns.NEEDS,
    color = "f2c46d",
    blurb = L["Visual tweaks and additions for Daylight UI."],
    ready = function(me, API)
        ns.me, ns.API = me, API
        ns.RegisterSettings()
    end,
})
