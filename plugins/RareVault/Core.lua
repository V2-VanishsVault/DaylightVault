-- Rare Vault: finds rare creatures and tells you when one is near.
-- Joins the Daylight Vault hub, which lists it under Daylight Vault in Daylight
-- UI's options, then starts its settings. What it builds is planned in
-- docs/plans/RareVault.md.

local ADDON, ns = ...
local Vault = DaylightVault
local L = Vault.Locale()
ns.L = L

-- The newest Daylight UI calls this plugin uses. Raise it with the first
-- call from a newer API version (API.md, "The promise").
ns.NEEDS = { 1, 29 }

Vault.Join(ADDON, {
    needs = ns.NEEDS,
    color = "b48ef0",
    blurb = L["Finds rare creatures and tells you when one is near."],
    ready = function(me, API)
        ns.me, ns.API = me, API
        ns.RegisterSettings()
    end,
})
