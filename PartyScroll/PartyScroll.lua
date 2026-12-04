local MODS = { plain = "", shift = "SHIFT-", ctrl = "CTRL-", alt = "ALT-" }
local MOD_ORDER = { "plain", "shift", "ctrl", "alt" }
local MOD_LABELS = {
    plain = "Mouse wheel",
    shift = "Shift + mouse wheel",
    ctrl = "Ctrl + mouse wheel",
    alt = "Alt + mouse wheel",
}

local button = CreateFrame("Button", "PartyScrollButton", UIParent, "SecureActionButtonTemplate,SecureHandlerBaseTemplate")
button:RegisterForClicks("AnyDown", "AnyUp")
button:SetAttribute("type", "target")

-- Runs before the target action, in combat too. One wheel notch may arrive as a press, a release,
-- or both: step once per notch, and make the action fire on whichever arrived.
SecureHandlerWrapScript(button, "OnClick", button, [[
    local step = true
    if down then
        self:SetAttribute("ps-sawdown", true)
    elseif self:GetAttribute("ps-sawdown") then
        self:SetAttribute("ps-sawdown", nil)
        step = false
    end
    self:SetAttribute("useOnKeyDown", down and true or false)
    if not step then return end

    local count = self:GetAttribute("ps-count") or 0
    local wrap = self:GetAttribute("ps-wrap")
    local pos = self:GetAttribute("ps-pos") or 0
    local dir = button == "up" and -1 or 1
    if pos == 0 and dir < 0 then pos = count + 1 end
    local unit
    for i = 1, count do
        pos = pos + dir
        if pos < 1 or pos > count then
            if not wrap then break end
            pos = dir > 0 and 1 or count
        end
        local u = self:GetAttribute("ps-unit" .. pos)
        if u and UnitExists(u) then
            unit = u
            break
        end
    end
    if unit then self:SetAttribute("ps-pos", pos) end
    self:SetAttribute("unit", unit)
]])

local units = {}
local pending = false

-- Party members top to bottom as the raid-style party frames show them (so the Edit Mode sort,
-- by role or otherwise, is followed); group order when those frames are not in use.
local function readUnits()
    local list, seen = {}, {}
    local function add(unit)
        if unit and not seen[unit] and UnitExists(unit) then
            seen[unit] = true
            list[#list + 1] = unit
        end
    end
    local party = CompactPartyFrame
    if party and party:IsShown() and party.memberUnitFrames then
        for _, frame in ipairs(party.memberUnitFrames) do
            if frame:IsShown() then add(frame.unit) end
        end
    end
    if #list == 0 then
        add("player")
        for i = 1, 4 do add("party" .. i) end
    end
    return list
end

local function syncPosition()
    if InCombatLockdown() then return end
    local pos = 0
    for i, unit in ipairs(units) do
        if UnitIsUnit(unit, "target") then
            pos = i
            break
        end
    end
    button:SetAttribute("ps-pos", pos)
end

local function refresh()
    if InCombatLockdown() then
        pending = true
        return
    end
    pending = false
    units = IsInGroup() and readUnits() or {}
    button:SetAttribute("ps-count", #units)
    button:SetAttribute("ps-wrap", PartyScrollDB.wrap and true or false)
    for i = 1, 5 do
        button:SetAttribute("ps-unit" .. i, units[i])
    end
    syncPosition()

    ClearOverrideBindings(button)
    if #units > 1 then
        local prefix = MODS[PartyScrollDB.mod] or ""
        SetOverrideBindingClick(button, true, prefix .. "MOUSEWHEELUP", "PartyScrollButton", "up")
        SetOverrideBindingClick(button, true, prefix .. "MOUSEWHEELDOWN", "PartyScrollButton", "down")
    end
end

local queued = false
local function queueRefresh()
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = false
        refresh()
    end)
end

-- Options > AddOns > Party Scroll
local panel = CreateFrame("Frame")
panel.name = "Party Scroll"
panel:Hide()
local category
local radios = {}
local wrapCheck

local function updatePanel()
    for mod, radio in pairs(radios) do
        radio:SetChecked(PartyScrollDB.mod == mod)
    end
    if wrapCheck then wrapCheck:SetChecked(PartyScrollDB.wrap) end
end

local function setMod(mod)
    PartyScrollDB.mod = mod
    refresh()
    updatePanel()
end

local function setWrap(on)
    PartyScrollDB.wrap = on and true or false
    refresh()
    updatePanel()
end

local function label(parent, font, text)
    local fs = parent:CreateFontString(nil, "ARTWORK", font)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    return fs
end

local function buildPanel()
    local title = label(panel, "GameFontNormalLarge", "Party Scroll")
    title:SetPoint("TOPLEFT", 16, -16)

    local intro = label(panel, "GameFontHighlightSmall",
        "Scroll to cycle your target through your party, in the order the party frames show. Only active in a group.")
    intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    intro:SetWidth(560)

    local header = label(panel, "GameFontNormal", "Scroll with")
    header:SetPoint("TOPLEFT", intro, "BOTTOMLEFT", 0, -20)

    local anchor = header
    for _, mod in ipairs(MOD_ORDER) do
        local radio = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
        radio:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", anchor == header and 2 or 0, -8)
        local text = label(panel, "GameFontHighlight", MOD_LABELS[mod])
        text:SetPoint("LEFT", radio, "RIGHT", 6, 0)
        radio:SetHitRectInsets(0, -text:GetStringWidth() - 6, 0, 0)
        radio:SetScript("OnClick", function() setMod(mod) end)
        radios[mod] = radio
        anchor = radio
    end

    local zoom = label(panel, "GameFontDisableSmall",
        "The plain mouse wheel stops zooming the camera, and stops any action bound to it, while you are in a group.")
    zoom:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -10)
    zoom:SetWidth(560)

    wrapCheck = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    wrapCheck:SetPoint("TOPLEFT", zoom, "BOTTOMLEFT", -6, -16)
    local wrapText = label(panel, "GameFontHighlight", "Wrap around")
    wrapText:SetPoint("LEFT", wrapCheck, "RIGHT", 2, 0)
    wrapCheck:SetHitRectInsets(0, -wrapText:GetStringWidth() - 2, 0, 0)
    wrapCheck:SetScript("OnClick", function(self) setWrap(self:GetChecked()) end)

    local wrapNote = label(panel, "GameFontDisableSmall",
        "On: scrolling past the last member goes to the first, and the other way. Off: scrolling stops at the ends.")
    wrapNote:SetPoint("TOPLEFT", wrapCheck, "BOTTOMLEFT", 6, -2)
    wrapNote:SetWidth(560)

    local combat = label(panel, "GameFontDisableSmall", "A change made in combat takes effect when combat ends.")
    combat:SetPoint("TOPLEFT", wrapNote, "BOTTOMLEFT", 0, -20)

    panel:SetScript("OnShow", updatePanel)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("PLAYER_ROLES_ASSIGNED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_TARGET_CHANGED")
events:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= "PartyScroll" then return end
        PartyScrollDB = PartyScrollDB or {}
        if not MODS[PartyScrollDB.mod] then PartyScrollDB.mod = "plain" end
        if PartyScrollDB.wrap == nil then PartyScrollDB.wrap = true end
        if CompactPartyFrame and CompactPartyFrame.RefreshMembers then
            hooksecurefunc(CompactPartyFrame, "RefreshMembers", queueRefresh)
        end
        buildPanel()
    elseif event == "PLAYER_TARGET_CHANGED" then
        syncPosition()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if pending then refresh() else syncPosition() end
    else
        queueRefresh()
    end
end)

local function say(text)
    print("|cff66ccffParty Scroll|r: " .. text)
end

local function status()
    return strlower(MOD_LABELS[PartyScrollDB.mod]) .. ", wrap " .. (PartyScrollDB.wrap and "on" or "off")
end

SLASH_PARTYSCROLL1 = "/partyscroll"
SLASH_PARTYSCROLL2 = "/pscroll"
SlashCmdList.PARTYSCROLL = function(text)
    local cmd, arg = strsplit(" ", strlower(strtrim(text or "")), 2)
    if MODS[cmd] then
        setMod(cmd)
    elseif cmd == "wrap" then
        if arg == "on" then setWrap(true) elseif arg == "off" then setWrap(false) else setWrap(not PartyScrollDB.wrap) end
    elseif cmd == "" and category and not InCombatLockdown() then
        Settings.OpenToCategory(category:GetID())
        return
    else
        say(status() .. ". /partyscroll plain | shift | ctrl | alt | wrap on | wrap off")
        return
    end
    say(status() .. (pending and " (once combat ends)." or "."))
end
