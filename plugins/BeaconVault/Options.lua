-- Beacon Vault's settings: a module of its own, saved in the player's Daylight UI
-- profile. Its first page is the one the plugin's name opens in the rail;
-- each feature adds a page after it.

local ADDON, ns = ...
local L = ns.L

ns.DEFAULTS = {}

function ns.RegisterSettings()
    DaylightUI:RegisterModule(ADDON, {
        plugin = ADDON,
        label = L["Beacon Vault"],
        defaults = ns.DEFAULTS,
        options = { pages = {
            { id = "main", label = L["General"], desc = L["Markers and sounds on resources you can gather."],
              groups = {
                  { label = L["About"], items = {
                      { type = "text", label = L["Visual markers and sounds on collectible resources in the world: "
                          .. "herbs, ore, chests and more."] },
                  } },
              } },
        } },
    })
end
