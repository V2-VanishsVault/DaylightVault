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
--
-- MINOR 2: ready waits until the plugin's files have loaded; a plugin's
-- folder (addon) may differ from its name.
-- MINOR 3: Vault.Overview, a plugin's first page as a card for each of its
-- settings pages, a picture on top and an Open button in its footer.

local MINOR = 3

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

-- ---------------------------------------------------------------------
-- The overview page
-- ---------------------------------------------------------------------

-- A plugin's first page: a card for each of its settings pages, each with a
-- picture, its name, a line about it and an Open button in its footer. A
-- page that has no picture yet shows a wash of the accent instead. For a
-- plugin with only a page or two, skip this and let its name open the page.
--
--   Vault.Overview("LustreVault", {
--       label = L["Lustre Vault"], desc = L["One line under the title."],
--       cards = { { page = "glows", label = L["Glows"], desc = L["One line about it."],
--                   image = "Interface\\AddOns\\LustreVault\\Media\\Cards\\glows.png" }, ... },
--   })
--
-- The first argument is the plugin's module name (its plugin name, BugVault
-- not !BugVault): the Open buttons open "<module>.<page>".
-- Returns the page for RegisterModule's options.pages (id "main").
-- The hub's own words; a plugin's Locales file may translate them too.
Vault.L = Vault.L or Vault.Locale()

Vault.CARD = { minWidth = 220, gap = 12, image = 0.5, pad = 12, footer = 40, button = 24 }

local function fill(tex, c) tex:SetColorTexture(c[1], c[2], c[3], c[4] or 1) end

local function buildCard(parent, addon, spec, API)
    local f = CreateFrame("Frame", nil, parent)
    f.back = f:CreateTexture(nil, "BACKGROUND")
    f.back:SetAllPoints()
    f.edge = f:CreateTexture(nil, "BORDER")
    f.edge:SetPoint("TOPLEFT", -1, 1)
    f.edge:SetPoint("BOTTOMRIGHT", 1, -1)
    f.edge:SetDrawLayer("BACKGROUND", -1)
    f.picture = f:CreateTexture(nil, "ARTWORK")
    f.picture:SetPoint("TOPLEFT")
    f.picture:SetPoint("TOPRIGHT")
    f.rule = f:CreateTexture(nil, "ARTWORK")
    f.rule:SetHeight(1)
    f.title = API.Text(f, "head", "LEFT")
    f.text = API.Text(f, "small", "LEFT")
    f.text:SetWordWrap(true)
    f.open = API.Button(f, Vault.L["Open"], Vault.CARD.button)
    f.open:SetScript("OnClick", function() API.OpenOptions(addon .. "." .. spec.page) end)
    f.spec = spec
    return f
end

-- Colors and the accent are read here, each time the page lays out, so a
-- change of look shows at once.
local function paintCard(f, API)
    local C, K = API.CardColors(), API.Colors()
    fill(f.back, C.card)
    fill(f.edge, C.cardEdge)
    fill(f.rule, C.line)
    if f.spec.image then
        f.picture:SetTexture(f.spec.image)
        f.picture:SetVertexColor(1, 1, 1)
    else
        f.picture:SetTexture("Interface\\Buttons\\WHITE8X8")
        API.PaintAccent(f.picture, 0.35, "VERTICAL")
    end
    f.title:SetText(f.spec.label or f.spec.page)
    f.title:SetTextColor(K.VALUE[1], K.VALUE[2], K.VALUE[3])
    f.text:SetText(f.spec.desc or "")
    f.text:SetTextColor(K.TEXT[1], K.TEXT[2], K.TEXT[3])
end

-- Lays the cards out width wide, as many to a row as fit, and returns the
-- height they take.
local function layout(row, width)
    local K = Vault.CARD
    local cards = row.cards or {}
    local cols = math.max(1, math.min(#cards, math.floor((width + K.gap) / (K.minWidth + K.gap))))
    local w = (width - K.gap * (cols - 1)) / cols
    local pictureH = math.floor(w * K.image)
    local textH = 0
    for _, f in ipairs(cards) do
        f.text:SetWidth(w - 2 * K.pad)
        textH = math.max(textH, f.text:GetStringHeight() or 0)
    end
    local h = pictureH + K.pad + 18 + 4 + textH + K.pad + K.footer
    for i, f in ipairs(cards) do
        local col, line = (i - 1) % cols, math.floor((i - 1) / cols)
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", row, "TOPLEFT", col * (w + K.gap), -line * (h + K.gap))
        f:SetSize(w, h)
        f.picture:SetHeight(pictureH)
        f.title:ClearAllPoints()
        f.title:SetPoint("TOPLEFT", f.picture, "BOTTOMLEFT", K.pad, -K.pad)
        f.title:SetPoint("RIGHT", f, "RIGHT", -K.pad, 0)
        f.text:ClearAllPoints()
        f.text:SetPoint("TOPLEFT", f.title, "BOTTOMLEFT", 0, -4)
        f.rule:ClearAllPoints()
        f.rule:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, K.footer)
        f.rule:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, K.footer)
        f.open:ClearAllPoints()
        f.open:SetSize(96, K.button)
        f.open:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -K.pad, (K.footer - K.button) / 2)
    end
    local lines = math.ceil(#cards / cols)
    return lines * h + math.max(0, lines - 1) * K.gap
end

function Vault.Overview(addon, spec)
    local words = {}
    for _, c in ipairs(spec.cards or {}) do words[#words + 1] = c.label end
    local function api() return DaylightUI.API end
    return {
        id = "main", label = spec.label, desc = spec.desc,
        groups = { { label = spec.cardsLabel or Vault.L["Settings"], items = { {
            type = "custom", label = spec.label, search = table.concat(words, " "),
            build = function(row)
                row.cards = {}
                for i, c in ipairs(spec.cards or {}) do row.cards[i] = buildCard(row, addon, c, api()) end
            end,
            update = function(row)
                for _, f in ipairs(row.cards or {}) do paintCard(f, api()) end
                row.usedH = layout(row, row:GetWidth() or 0)
            end,
            height = function(row) return row.usedH or layout(row, row:GetWidth() or 0) end,
        } } } },
    }
end
