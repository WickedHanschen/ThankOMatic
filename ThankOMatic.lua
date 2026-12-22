-- Thank-o-Matic: automatically emote at players who buff you.

-- Custom emotes, sent as "/e <text>" in random order.
-- {name} = the player who buffed you, {spell} = the buff they cast.
local EMOTES = {
    "tips their hat to {name} for the {spell}. Much obliged!",
    "feels the power of {spell} surge through them. Thanks, {name}!",
    "gives {name} a grateful high five.",
    "would follow {name} into any dungeon after that {spell}.",
    "adds {name} to their list of favorite people.",
    "glows a little brighter thanks to {name}.",
    "bows deeply to {name}. That {spell} is most appreciated!",
    "owes {name} a drink at the next tavern.",
    "flexes. That {spell} from {name} is really kicking in!",
    "writes a heartfelt thank-you note to {name}.",
    "salutes {name}. Buffed and ready for anything!",
    "feels like a whole new adventurer thanks to {name}.",
    "promises to name their next pet after {name}.",
    "radiates gratitude in the general direction of {name}.",
    "would hug {name}, but settles for a respectful nod.",
    "accepts the {spell} from {name} with great honor.",
    "thinks {name} deserves a statue in the capital.",
    "is now 37% more awesome thanks to {name}'s {spell}.",
    "cheers loudly for {name}, the hero of the hour!",
    "will sing songs of {name}'s generosity for ages to come.",
    "nods respectfully at {name}. Good looking out!",
    "feels ready to take on Onyxia herself thanks to {name}'s {spell}.",
    "makes a mental note: {name} is good people.",
    "shakes {name}'s hand firmly. Much appreciated!",
    "is touched by {name}'s kindness. Truly.",
    "now fears nothing, not even murlocs. Thanks, {name}!",
    "basks in the warm glow of {name}'s {spell}.",
    "tells everyone in Ironforge about {name}'s generosity.",
    "would give {name} a gold coin, but is saving for a mount.",
    "is officially in {name}'s debt.",
    "beams with joy. That {spell} came at just the right time, {name}!",
    "thanks {name} from the bottom of their heart.",
    "raises a mug of ale in honor of {name}.",
    "feels the {spell} and wonders how they ever lived without it. Thanks, {name}!",
    "will remember {name}'s kindness the next time they meet.",
    "grins from ear to ear. Cheers, {name}!",
    "is pretty sure {name} is the best player on this realm.",
    "feels smarter, stronger and more handsome thanks to {name}.",
    "promises to return the favor someday, {name}.",
    "gives {name} two thumbs up for the {spell}.",
    "dusts off their armor, freshly buffed by {name}.",
    "wishes {name} epic loot and swift travels.",
    "gratefully accepts {name}'s gift of {spell}.",
    "could kiss {name} right now. Figuratively.",
    "tips an imaginary hat to {name}, the legend.",
    "will defend {name} to the death. Or at least until the next corpse run.",
    "sends good vibes {name}'s way in return.",
    "declares {name} an honorary best friend.",
    "is now buffed and grateful. Thank you, {name}!",
    "salutes the generous {name}. May your hearthstone never be on cooldown!",
}
-- Buffs that never trigger a thank-you (exact English spell names).
-- Range-based auras and shouts that reapply on their own:
local IGNORE = {
    ["Devotion Aura"] = true, ["Retribution Aura"] = true, ["Concentration Aura"] = true,
    ["Sanctity Aura"] = true, ["Shadow Resistance Aura"] = true, ["Frost Resistance Aura"] = true,
    ["Fire Resistance Aura"] = true, ["Trueshot Aura"] = true, ["Leader of the Pack"] = true,
    ["Moonkin Aura"] = true, ["Battle Shout"] = true, ["Aspect of the Pack"] = true,
    ["Aspect of the Wild"] = true,

    -- Heals over time, healing procs and shields (direct heals never trigger anyway)
    ["Renew"] = true, ["Rejuvenation"] = true, ["Regrowth"] = true,
    ["First Aid"] = true, ["Power Word: Shield"] = true,
    ["Inspiration"] = true, ["Ancestral Fortitude"] = true, ["Healing Way"] = true,
}
-- The duration and freshness rules below already skip most of these; the list is a safety net.

local PER_PLAYER_COOLDOWN = 60 -- seconds before thanking the same person again
local GLOBAL_COOLDOWN = 3      -- seconds between any two thank-yous
local MIN_DURATION = 120       -- only buffs lasting longer than this (skips HoTs, procs, auras, shields)
local FRESH = 3                -- a buff counts only if it was cast within this many seconds
local SETTLE = 6               -- after a loading screen, ignore buffs for this long (the game re-lists them)
local MAX_WAIT = 120           -- a thank-you not sent within 2 minutes (you were AFK) is dropped

local index = 0
local lastGlobal = 0
local lastBySource = {}
local queue = {}
local settleUntil = 0
local lastSent -- the most recent entry sent, in case the game blocks it

local SendChat = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage

-- Gnomish engineering look: brass-to-electric-blue name and a gear-and-wrench icon
local TITLE = "|cffffbe28T|cffdfc53eh|cffbecb53a|cff9ed269n|cff7dd97fk|cff5ddf94-|cff3ce6aao|cff3ed9b8-|cff3fcbc6M|cff41bed5a|cff43b1e3t|cff44a3f1i|cff4696ffc|r"
local PREFIX = "|cff888888[|r" .. TITLE .. "|cff888888]|r "
local ICON = "Interface\\Icons\\Trade_Engineering"
local ON_TEXT = "|cff3ce6aaGears turning|r"
local OFF_TEXT = "|cffff5050Powered down|r"
local minimapButton

-- Some values can be hidden ("secret") from addons, mostly in combat; never touch those.
local function Readable(...)
    if not issecretvalue then return true end
    for i = 1, select("#", ...) do
        if issecretvalue((select(i, ...))) then return false end
    end
    return true
end

---------------------------------------------------------------------------
-- Sending
---------------------------------------------------------------------------
-- The built-in /thank emote: the game allows it at any time.
local function PlainThank(name)
    if C_ChatInfo and C_ChatInfo.PerformEmote then
        pcall(C_ChatInfo.PerformEmote, "THANK", name)
    elseif DoEmote then
        pcall(DoEmote, "THANK", name)
    end
end

local function SendThanks(entry)
    if ThankOMaticDB.textBlocked then
        PlainThank(entry.name)
        return
    end
    -- pick a random line, never the same one twice in a row
    if index == 0 or #EMOTES < 2 then
        index = math.random(#EMOTES)
    else
        local pick = math.random(#EMOTES - 1)
        if pick >= index then pick = pick + 1 end
        index = pick
    end
    -- escape "%" so gsub can't choke on odd names
    local safeName = entry.name:gsub("%%", "%%%%")
    local safeSpell = entry.spell:gsub("%%", "%%%%")
    local text = EMOTES[index]:gsub("{name}", safeName):gsub("{spell}", safeSpell)
    lastSent = entry
    SendChat(text, "EMOTE")
end

-- This client only lets addons send chat lines as a direct result of a key
-- press or click, so queued thank-yous go out on your next one (at most one
-- every GLOBAL_COOLDOWN seconds). Moving, casting, anything counts.
local function SendNextFromQueue()
    if #queue == 0 then return end
    if not ThankOMaticDB or not ThankOMaticDB.enabled then
        wipe(queue)
        return
    end
    -- chat can be locked down during some encounters; keep the queue for later
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return end

    local now = GetTime()
    if now - lastGlobal < GLOBAL_COOLDOWN then return end

    -- drop thank-yous that waited too long (you were AFK)
    while queue[1] and now - queue[1].time > MAX_WAIT do
        table.remove(queue, 1)
    end
    local entry = table.remove(queue, 1)
    if not entry then return end

    lastGlobal = now
    SendThanks(entry)
end

-- no parent, so it keeps working when the UI is hidden (Alt+Z)
local keyCatcher = CreateFrame("Frame", "ThankOMaticKeyCatcher")
keyCatcher:EnableKeyboard(true)
keyCatcher:SetPropagateKeyboardInput(true) -- every key still works normally
keyCatcher:SetScript("OnKeyDown", SendNextFromQueue)
-- clicks in the game world count too, for mouse-heavy players
WorldFrame:HookScript("OnMouseDown", SendNextFromQueue)

---------------------------------------------------------------------------
-- Finding who buffed you
---------------------------------------------------------------------------
local function NameFromGUID(guid)
    local name
    if UnitNameFromGUID then pcall(function() name = UnitNameFromGUID(guid) end) end
    if not Readable(name) then return nil end
    if not name and GetPlayerInfoByGUID then pcall(function() name = select(6, GetPlayerInfoByGUID(guid)) end) end
    if not Readable(name) or type(name) ~= "string" or name == "" then return nil end
    return (name:match("^([^%-]+)")) -- the plain name, without realm
end

local function HandleAura(aura)
    if type(aura) ~= "table" then return end
    local helpful, id, duration, expires, spell = aura.isHelpful, aura.auraInstanceID, aura.duration, aura.expirationTime, aura.name
    if not Readable(helpful, id, duration, expires, spell) then return end
    if not helpful or type(duration) ~= "number" or type(expires) ~= "number" or type(spell) ~= "string" then return end
    if IGNORE[spell] then return end

    -- only real, longer buffs (Fortitude, Intellect, Mark, Blessings...)
    if duration <= MIN_DURATION then return end
    -- only buffs cast just now, not old ones the game lists again
    local now = GetTime()
    if math.abs((expires - duration) - now) > FRESH then return end

    -- the caster comes from the buff itself, so they don't need to be targeted,
    -- grouped or on a nameplate; the unit the game names is a fallback
    local guid
    if C_UnitAuras and C_UnitAuras.GetAuraCasterGUID and id then
        pcall(function() guid = C_UnitAuras.GetAuraCasterGUID("player", id) end)
    end
    if not Readable(guid) then return end
    if not guid and type(aura.sourceUnit) == "string" and Readable(aura.sourceUnit) then
        guid = UnitGUID(aura.sourceUnit)
    end
    if type(guid) ~= "string" or not Readable(guid) then return end
    if not guid:match("^Player%-") or guid == UnitGUID("player") then return end

    if lastBySource[guid] and now - lastBySource[guid] < PER_PLAYER_COOLDOWN then return end
    local name = NameFromGUID(guid)
    if not name then return end
    lastBySource[guid] = now

    -- queue it; it goes out on your next key press or click
    queue[#queue + 1] = { name = name, spell = spell, time = now }
end

local function OnPlayerAura(updateInfo)
    -- a full update happens on login, zoning, etc.; those aren't new buffs
    if type(updateInfo) ~= "table" or not Readable(updateInfo.isFullUpdate) or updateInfo.isFullUpdate then return end
    if GetTime() < settleUntil then return end

    if type(updateInfo.addedAuras) == "table" and Readable(updateInfo.addedAuras) then
        for _, aura in ipairs(updateInfo.addedAuras) do
            pcall(HandleAura, aura)
        end
    end
    -- rebuffs (same buff cast again) show up as updated auras
    local updated = updateInfo.updatedAuraInstanceIDs
    if type(updated) == "table" and Readable(updated) and C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID then
        for _, id in ipairs(updated) do
            local ok, aura = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, "player", id)
            if ok and Readable(aura) then pcall(HandleAura, aura) end
        end
    end
end

---------------------------------------------------------------------------
-- On / off
---------------------------------------------------------------------------
local function SetEnabled(on)
    ThankOMaticDB.enabled = on
    if not on then wipe(queue) end
    if minimapButton then minimapButton.icon:SetDesaturated(not on) end
    PlaySound(on and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    print(PREFIX .. (on and "Contraption engaged. " .. ON_TEXT .. "!" or "Contraption switched off. " .. OFF_TEXT .. "."))
end

-- Older versions forced friendly nameplates on; give back the player's own setting once.
local function RestoreOldNameplateSetting()
    if ThankOMaticDB.savedPlates == nil or InCombatLockdown() then return end
    local SetCV = (C_CVar and C_CVar.SetCVar) or SetCVar
    pcall(SetCV, "nameplateShowFriends", ThankOMaticDB.savedPlates)
    ThankOMaticDB.savedPlates = nil
end

---------------------------------------------------------------------------
-- Minimap button: left-click toggles, drag moves it around the minimap
---------------------------------------------------------------------------
local function UpdateButtonPosition()
    local angle = math.rad(ThankOMaticDB.minimapAngle or 200)
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * 80, math.sin(angle) * 80)
end

local function ShowTooltip(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine(TITLE)
    GameTooltip:AddLine("A marvel of gnomish engineering", 0.6, 0.6, 0.6)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine("Status:", ThankOMaticDB.enabled and ON_TEXT or OFF_TEXT, 1, 0.82, 0)
    GameTooltip:AddDoubleLine("Mode:", ThankOMaticDB.textBlocked and "|cffffffff/thank only|r" or "|cffffffffCustom lines|r", 1, 0.82, 0)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("|cffffffffClick|r to flip the master switch", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("|cffffffffDrag|r to bolt it somewhere else", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end

local function CreateMinimapButton()
    local b = CreateFrame("Button", "ThankOMaticMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetPoint("TOPLEFT", 7, -5)

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17)
    icon:SetTexture(ICON)
    icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    icon:SetPoint("TOPLEFT", 7, -6)
    b.icon = icon

    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetPoint("TOPLEFT")

    b:SetScript("OnClick", function(self)
        SetEnabled(not ThankOMaticDB.enabled)
        ShowTooltip(self)
    end)
    b:SetScript("OnEnter", ShowTooltip)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    b:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            ThankOMaticDB.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
            UpdateButtonPosition()
        end)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

    minimapButton = b
    icon:SetDesaturated(not ThankOMaticDB.enabled)
    UpdateButtonPosition()
    if ThankOMaticDB.hideMinimap then b:Hide() end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ADDON_ACTION_BLOCKED")
f:RegisterUnitEvent("UNIT_AURA", "player")

f:SetScript("OnEvent", function(self, event, arg1, arg2)
    if event == "PLAYER_LOGIN" then
        ThankOMaticDB = ThankOMaticDB or {}
        if ThankOMaticDB.enabled == nil then ThankOMaticDB.enabled = true end
        RestoreOldNameplateSetting()
        CreateMinimapButton()
        return
    end

    if event == "PLAYER_ENTERING_WORLD" then
        -- after a loading screen the game re-lists every buff; wait until it's quiet
        settleUntil = GetTime() + SETTLE
        return
    end

    if event == "ADDON_ACTION_BLOCKED" then
        -- the game refused a custom line: switch to the built-in /thank for good
        if arg1 == "ThankOMatic" and not ThankOMaticDB.textBlocked then
            ThankOMaticDB.textBlocked = true
            print(PREFIX .. "The game won't let addons send custom lines here, so I'll use |cffffffff/thank|r from now on. Type |cffffffff/tb text|r to try custom lines again.")
            if lastSent then PlainThank(lastSent.name) end
        end
        return
    end

    -- UNIT_AURA
    if not ThankOMaticDB or not ThankOMaticDB.enabled then return end
    -- one bad aura must never break the addon
    pcall(OnPlayerAura, arg2)
end)

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
SLASH_THANKOMATIC1 = "/thankomatic"
SLASH_THANKOMATIC2 = "/tb"
SlashCmdList.THANKOMATIC = function(msg)
    if not ThankOMaticDB then return end
    local cmd = strtrim(msg or ""):lower()
    if cmd == "minimap" then
        ThankOMaticDB.hideMinimap = not ThankOMaticDB.hideMinimap
        minimapButton:SetShown(not ThankOMaticDB.hideMinimap)
        print(PREFIX .. (ThankOMaticDB.hideMinimap and "Minimap gizmo packed away." or "Minimap gizmo bolted back on."))
        return
    end
    if cmd == "text" then
        ThankOMaticDB.textBlocked = not ThankOMaticDB.textBlocked
        print(PREFIX .. (ThankOMaticDB.textBlocked and "Using |cffffffff/thank|r only." or "Using custom lines again."))
        return
    end
    SetEnabled(not ThankOMaticDB.enabled)
end
