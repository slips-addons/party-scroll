local MODS = { plain = "", shift = "SHIFT-", ctrl = "CTRL-", alt = "ALT-" }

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
    local pos = self:GetAttribute("ps-pos") or 0
    local dir = button == "up" and -1 or 1
    local unit
    for i = 1, count do
        pos = pos + dir
        if pos < 1 then pos = count elseif pos > count then pos = 1 end
        local u = self:GetAttribute("ps-unit" .. pos)
        if u and UnitExists(u) then
            unit = u
            break
        end
    end
    self:SetAttribute("ps-pos", pos)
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
        if CompactPartyFrame and CompactPartyFrame.RefreshMembers then
            hooksecurefunc(CompactPartyFrame, "RefreshMembers", queueRefresh)
        end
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

local function describe(mod)
    return mod == "plain" and "the mouse wheel" or (mod .. " + mouse wheel")
end

SLASH_PARTYSCROLL1 = "/partyscroll"
SLASH_PARTYSCROLL2 = "/pscroll"
SlashCmdList.PARTYSCROLL = function(text)
    local mod = strlower(strtrim(text or ""))
    if MODS[mod] then
        PartyScrollDB.mod = mod
        refresh()
        say("cycling the party with " .. describe(mod) .. (pending and " once combat ends." or "."))
    else
        say("cycling the party with " .. describe(PartyScrollDB.mod) .. ". Change it: /partyscroll plain | shift | ctrl | alt")
    end
end
