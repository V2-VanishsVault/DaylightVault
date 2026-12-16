-- Daylight Vault: the hub every Vault plugin shares.
--
-- Each plugin embeds this file (the build copies lib/DaylightVault into its
-- Libs folder). Joining through it lists the plugin under one "Daylight Vault"
-- entry in Daylight UI's options rail, the plugin's own pages indented under
-- its name, instead of a section of its own (RegisterPlugin's family, API
-- 1.30). There is no hub addon: the first Vault plugin to join makes the
-- entry, the rest join it. An older Daylight UI ignores family and gives each
-- plugin its own section, so nothing here breaks on it.
--
-- Several plugins may ship different copies of this file. The newest one
-- loaded wins and keeps what older ones already recorded.
--
--   local Vault = DaylightVault
--   local L = Vault.Locale()
--   Vault.Join("LustreVault", {
--       addon = "LustreVault",             -- its folder, when not the name
--       needs = { 1, 29 },                 -- what the plugin itself calls
--       color = "f2c46d",                  -- its diamond and accent
--       blurb = L["One line about it."],
--       ready = function(me, API) ... end, -- once Daylight UI has taken it and
--   })                                     -- all the plugin's files have loaded
--
-- Join can be the first thing a plugin's first file does: ready waits for the
-- plugin's ADDON_LOADED, so it may call what any of its files define.
--
-- A plugin may load before Daylight UI on purpose (Bug Vault, in the folder
-- !BugVault with no dependencies, catches every addon's errors as they load):
-- it joins at once and is registered with Daylight UI at PLAYER_LOGIN.

local MINOR = 2

local Vault = DaylightVault
if Vault and (Vault.minor or 0) >= MINOR then return end
Vault = Vault or {}
DaylightVault = Vault
Vault.minor = MINOR

Vault.FAMILY = "Daylight Vault"
Vault.COLOR = "8fb8de"
-- The oldest Daylight UI any Vault plugin runs on; a plugin may ask for more.
Vault.NEEDS = { 1, 29 }

Vault.members = Vault.members or {}
Vault.order = Vault.order or {}
Vault.waiting = Vault.waiting or {}

-- The higher of two { major, minor } pairs, so a plugin can't ask for less
-- than the hub needs.
local function newer(a, b)
    if type(a) ~= "table" then return b end
    if a[1] ~= b[1] then return a[1] > b[1] and a or b end
    return (a[2] or 0) >= (b[2] or 0) and a or b
end

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

local function register(name, spec)
    local DUI = DaylightUI
    local API = DUI and DUI.API
    if not API or API.major ~= Vault.NEEDS[1] then return false end
    local def = copy(spec)
    def.ready = nil
    def.needs = newer(spec.needs, Vault.NEEDS)
    def.family = Vault.FAMILY
    def.familyColor = Vault.COLOR
    DUI:RegisterPlugin(name, def)
    Vault.members[name].joined = true
    Vault.StartWhenLoaded(name)
    return true
end

-- Runs a joined plugin's ready, once.
function Vault.Start(name)
    local m = Vault.members[name]
    if not m or not m.joined or m.started then return end
    m.started = true
    local API = DaylightUI.API
    if type(m.spec.ready) == "function" then m.spec.ready(API.For(name), API) end
end

-- ready runs when all of the plugin's files have loaded: now if they have
-- (a plugin joining at login, or later), else at its ADDON_LOADED.
function Vault.StartWhenLoaded(name)
    local addon = Vault.members[name].spec.addon or name
    local _, loaded = C_AddOns.IsAddOnLoaded(addon)
    if loaded then return Vault.Start(name) end
    Vault.loading = Vault.loading or {}
    Vault.loading[addon] = name
    if Vault.loader then return end
    local f = CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    -- Through Vault, so the newest copy's code runs even when an older copy
    -- made the frame.
    f:SetScript("OnEvent", function(_, _, loadedAddon) Vault.Loaded(loadedAddon) end)
    Vault.loader = f
end

-- One plugin's error is reported but doesn't keep the others out.
function Vault.Loaded(addon)
    local name = Vault.loading and Vault.loading[addon]
    if not name then return end
    Vault.loading[addon] = nil
    local ok, err = pcall(Vault.Start, name)
    if not ok then geterrorhandler()(err) end
end

-- A plugin that loads before Daylight UI (Bug Vault catches errors from the
-- start) can't register yet. At PLAYER_LOGIN Daylight UI is set up but hasn't
-- started its modules: the same moment a plugin loading after it registers.
-- Through Vault, not a local, so the newest copy's code does it even when an
-- older copy made the frame.
function Vault.JoinWaiting()
    local list = Vault.waiting
    Vault.waiting = {}
    for _, name in ipairs(list) do
        local m = Vault.members[name]
        -- One plugin's error is reported but doesn't keep the others out.
        if m and not m.joined then
            local ok, err = pcall(register, name, m.spec)
            if not ok then geterrorhandler()(err) end
        end
    end
end

local function waitForLogin()
    if Vault.waiter then return end
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_LOGIN")
    f:SetScript("OnEvent", function(self)
        self:UnregisterAllEvents()
        Vault.JoinWaiting()
    end)
    Vault.waiter = f
end

-- Joins the hub as plugin `name` (its addon folder). Registers with Daylight
-- UI now when it has loaded, else at login. Returns true when registered now.
-- Without Daylight UI, or with another major, ready never runs.
function Vault.Join(name, spec)
    if type(name) ~= "string" or name == "" then error("DaylightVault.Join: the plugin needs a name", 2) end
    if Vault.members[name] then error("DaylightVault.Join: " .. name .. " has joined already", 2) end
    spec = spec or {}
    Vault.members[name] = { name = name, spec = spec, joined = false }
    Vault.order[#Vault.order + 1] = name
    if DaylightUI and DaylightUI.API then return register(name, spec) end
    Vault.waiting[#Vault.waiting + 1] = name
    waitForLogin()
    return false
end

-- The Vault plugins running, in the order they joined: { name, joined }.
function Vault.Members()
    local out = {}
    for i, name in ipairs(Vault.order) do
        local m = Vault.members[name]
        out[i] = { name = m.name, joined = m.joined }
    end
    return out
end

function Vault.Has(name)
    local m = Vault.members[name]
    return m ~= nil and m.joined
end

-- A plugin's locale table. L["Some words"] reads as the words themselves
-- until a Locales file for the player's language sets them.
function Vault.Locale()
    return setmetatable({}, { __index = function(_, key) return key end })
end
