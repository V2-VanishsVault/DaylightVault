-- Bug Vault's settings: a module of its own, saved in the player's Daylight UI
-- profile. Its first page is the one the plugin's name opens in the rail;
-- each feature adds a page after it.

local ADDON, ns = ...
local L = ns.L

ns.DEFAULTS = {}

function ns.RegisterSettings()
    DaylightUI:RegisterModule(ADDON, {
        plugin = ADDON,
        label = L["Bug Vault"],
        defaults = ns.DEFAULTS,
        options = { pages = {
            { id = "main", label = L["General"], desc = L["Catches, shows and reports Lua errors."],
              groups = {
                  { label = L["About"], items = {
                      { type = "text", label = L["Catches every addon's Lua errors, shows them in a Daylight UI window "
                          .. "and helps you report them. Has an API other addons can hook into."] },
                  } },
              } },
        } },
    })
end
