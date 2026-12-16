-- luacheck settings for the hub and every plugin.
-- Run from the repository's top folder:  luacheck lib plugins
-- WoW: Forever runs Lua 5.1 with the game's own globals on top.

std = "lua51"
max_line_length = 140
codes = true

exclude_files = {
    ".luacheckrc",
    "tools/",
    ".github/",
    "dist/",
    "reference/",
    "plugins/*/Libs/",
}

-- The hub is the one global Vault code sets; a plugin keeps everything else
-- in its addon table (local ADDON, ns = ...).
globals = {}
files["lib/DaylightVault/"] = { globals = { "DaylightVault" } }

read_globals = {
    -- Daylight UI and the hub
    "DaylightUI",
    "DaylightVault",

    -- Frames
    "CreateFrame",
    "UIParent",

    -- Game API
    "C_AddOns",
    "C_Timer",
    "GetLocale",
    "GetTime",
    "InCombatLockdown",
    "geterrorhandler",
    "issecretvalue",

    -- WoW's Lua helpers
    "strsplit",
    "strtrim",
}
