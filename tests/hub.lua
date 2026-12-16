-- Loads every plugin the way the game does, against a stand-in for Daylight UI,
-- and checks each one joins the hub and registers its settings.
--   luajit tests/hub.lua
-- Each plugin's .toc files run in order, the hub from lib/ where the .toc says
-- Libs\DaylightVault, with the addon name and a private table as `...`. Then
-- its ADDON_LOADED fires, then PLAYER_LOGIN.

local failures = 0
local function check(ok, what)
    if not ok then
        failures = failures + 1
        print("FAIL " .. what)
    end
end

-- The game -------------------------------------------------------------------

local frames, loaded = {}, {}
function CreateFrame()
    local f = { events = {} }
    function f:RegisterEvent(e) self.events[e] = true end
    function f:UnregisterAllEvents() self.events = {} end
    function f:SetScript(_, fn) self.onEvent = fn end
    frames[#frames + 1] = f
    return f
end
local function fire(event, ...)
    for _, f in ipairs(frames) do
        if f.events[event] and f.onEvent then f.onEvent(f, event, ...) end
    end
end
C_AddOns = { IsAddOnLoaded = function(name) return loaded[name] ~= nil, loaded[name] == true end }
local errors = {}
function geterrorhandler() return function(err) errors[#errors + 1] = tostring(err) end end

-- Daylight UI ----------------------------------------------------------------

local plugins, modules = {}, {}
DaylightUI = {
    API = { major = 1, minor = 30, For = function(name) return { name = name } end },
}
function DaylightUI:RegisterPlugin(name, spec) plugins[name] = spec end
function DaylightUI:RegisterModule(name, spec) modules[name] = spec end

-- The plugins ----------------------------------------------------------------

local function folders()
    local out = {}
    for name in io.popen('ls plugins'):lines() do
        if io.open("plugins/" .. name .. "/" .. name .. ".toc") then out[#out + 1] = name end
    end
    return out
end

local function tocFiles(name)
    local out = {}
    for line in io.lines("plugins/" .. name .. "/" .. name .. ".toc") do
        line = line:gsub("\r", "")
        if line ~= "" and not line:match("^#") then out[#out + 1] = line:gsub("\\", "/") end
    end
    return out
end

local names = folders()
check(#names > 0, "found the plugins")
for _, name in ipairs(names) do
    loaded[name] = false
    local ns = {}
    for _, file in ipairs(tocFiles(name)) do
        local path = file:match("^Libs/DaylightVault/(.+)$")
        path = path and ("lib/DaylightVault/" .. path) or ("plugins/" .. name .. "/" .. file)
        local chunk, err = loadfile(path)
        check(chunk ~= nil, name .. ": " .. tostring(err))
        if chunk then
            local ok, runErr = pcall(chunk, name, ns)
            check(ok, name .. " loading " .. file .. ": " .. tostring(runErr))
        end
    end
    loaded[name] = true
    fire("ADDON_LOADED", name)
end
fire("PLAYER_LOGIN")

for _, name in ipairs(names) do
    local p = plugins[name]
    check(p ~= nil, name .. " registered as a plugin")
    check(p and p.family == "Daylight Vault", name .. " is in the Daylight Vault family")
    check(modules[name] ~= nil, name .. " registered its settings")
    check(modules[name] and modules[name].plugin == name, name .. "'s settings belong to it")
    check(DaylightVault.Has(name), name .. " joined the hub")
end
for _, err in ipairs(errors) do check(false, "error: " .. err) end

-- A plugin that joins before its other files load still starts once, after.
local started = 0
loaded.Late = false
DaylightVault.Join("Late", { ready = function() started = started + 1 end })
check(started == 0, "ready waits for the plugin's files")
loaded.Late = true
fire("ADDON_LOADED", "Late")
fire("ADDON_LOADED", "Late")
check(started == 1, "ready runs once, at the plugin's ADDON_LOADED")

print(string.format("%d plugins, %s", #names, failures == 0 and "all good" or failures .. " failed"))
os.exit(failures == 0 and 0 or 1)
