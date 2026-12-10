-- No Whammies: press-your-luck sounds for Bountiful Harvest gathering in WoW Forever.
local ADDON, ns = ...

local NW = {}
ns.NW = NW
_G.NoWhammies = NW

local PREFIX = "|cffffd100No Whammies:|r "
local TALENT_NAME = "Bountiful Harvest"
local LOOT_WINDOW_SECONDS = 2.5 -- how long after a gather cast we wait for the loot window

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------

-- Scarce materials (English names). Matched case-insensitively against loot.
-- Add more in game with /nw addscarce <item name>.
NW.DEFAULT_SCARCE = {
    -- Herbalism
    "Frilled Lichen", "Rosecap", "Stranglevine", "Scarce Herb Seeds",
    -- Mining
    "Pyrite", "Bauxite", "Pitchblende",
    -- Skinning
    "Pristine Leather", "Pristine Hide", "Pristine Scale",
}

-- Gathering casts. Spell IDs are localized to names at login; English names
-- are a fallback. Add more in game with /nw addspell <spell name>.
local GATHER_SPELL_IDS = {
    2366, 2368, 3570, 11993,  -- Herb Gathering
    2575, 2576, 3564, 10248,  -- Mining
    8613, 8617, 8618, 10768,  -- Skinning
}
NW.DEFAULT_GATHER_NAMES = { "Herb Gathering", "Herbalism", "Mining", "Skinning", "Cultivation" }

-- Hand-picked game sounds shown at the top of the menu. Keys missing from
-- this client's SOUNDKIT table are hidden automatically.
NW.BUILTIN_SOUNDS = {
    { header = "Spin-worthy" },
    { "Bonus roll: start",          "UI_BONUS_LOOT_ROLL_START" },
    { "Bonus roll: spinning coin",  "UI_BONUS_LOOT_ROLL_LOOP" },
    { "Bonus roll: end",            "UI_BONUS_LOOT_ROLL_END" },
    { "Alarm clock 2",              "ALARM_CLOCK_WARNING_2" },
    { "Alarm clock 3",              "ALARM_CLOCK_WARNING_3" },
    { "Countdown tick",             "UI_BATTLEGROUND_COUNTDOWN_TIMER" },
    { "Countdown finished",         "UI_BATTLEGROUND_COUNTDOWN_FINISHED" },
    { "Menu click",                 "IG_MAINMENU_OPTION_CHECKBOX_ON" },
    { "Menu click (soft)",          "IG_MAINMENU_OPTION_CHECKBOX_OFF" },
    { "Tab click",                  "IG_CHARACTER_INFO_TAB" },
    { "Page turn",                  "IG_ABILITY_PAGE_TURN" },
    { "Coin clink",                 "LOOT_WINDOW_COIN_SOUND" },
    { "Quest log scroll",           "UI_QUEST_ROLLING_FORWARD_01" },
    { header = "Jackpots" },
    { "Epic loot toast",            "UI_EPICLOOT_TOAST" },
    { "Legendary loot toast",       "UI_LEGENDARY_LOOT_TOAST" },
    { "Raid loot won",              "UI_RAID_LOOT_TOAST_LESSER_ITEM_WON" },
    { "Warforged loot",             "UI_WARFORGED_ITEM_LOOT_TOAST" },
    { "Personal loot banner",       "UI_PERSONAL_LOOT_BANNER" },
    { "Mission success cheers",     "UI_MISSION_SUCCESS_CHEERS" },
    { "Mission success",            "UI_GARRISON_MISSION_COMPLETE_MISSION_SUCCESS" },
    { "New record!",                "UI_CHALLENGES_NEW_RECORD" },
    { "World quest complete",       "UI_WORLDQUEST_COMPLETE" },
    { "Dig site complete",          "UI_DIG_SITE_COMPLETION_TOAST" },
    { "Store purchase delivered",   "UI_IG_STORE_PURCHASE_DELIVERED_TOAST_01" },
    { "Gift unwrap",                "UI_STORE_UNWRAP" },
    { "Building complete",          "UI_GARRISON_TOAST_BUILDING_COMPLETE" },
    { "Quest complete",             "IG_QUEST_LIST_COMPLETE" },
    { "Auto quest complete",        "UI_AUTO_QUEST_COMPLETE" },
    { "Dungeon rewards",            "LFG_REWARDS" },
    { "Ready check",                "READY_CHECK" },
    { "Queue pop",                  "PVP_THROUGH_QUEUE" },
    { "Anvil (repair)",             "ITEM_REPAIR" },
    { "Reforge",                    "UI_REFORGING_REFORGE" },
    { "Void storage unlock",        "UI_VOID_STORAGE_UNLOCK" },
    { "Thanks for playing",         "UI_70_BOOST_THANKSFORPLAYING" },
    { header = "Whammies" },
    { "Quest failed",               "IG_QUEST_FAILED" },
    { "Quest abandoned",            "IG_QUEST_LOG_ABANDON_QUEST" },
    { "Mission failed",             "UI_GARRISON_MISSION_COMPLETE_MISSION_FAIL_STINGER" },
    { "Delete character",           "GS_CHARACTER_SELECTION_DEL_CHARACTER" },
    { "Invite declined",            "IG_PLAYER_INVITE_DECLINE" },
    { "Loss of control",            "UI_LOSS_OF_CONTROL_START" },
    { "Raid warning",               "RAID_WARNING" },
    { "Boss emote warning",         "RAID_BOSS_EMOTE_WARNING" },
    { "Boss whisper warning",       "UI_RAID_BOSS_WHISPER_WARNING" },
    { "Invasion alert",             "UI_GARRISON_TOAST_INVASION_ALERT" },
    { "Aggro select",               "IG_CREATURE_AGGRO_SELECT" },
    { header = "Misc" },
    { "Whisper",                    "TELL_MESSAGE" },
    { "Party invite",               "IG_PLAYER_INVITE" },
    { "Battle.net toast",           "UI_BNET_TOAST" },
    { "Map ping",                   "MAP_PING" },
    { "Auction house open",         "AUCTION_WINDOW_OPEN" },
    { "Backpack open",              "IG_BACKPACK_OPEN" },
    { "Spellbook open",             "IG_SPELLBOOK_OPEN" },
    { "Quest log open",             "IG_QUEST_LOG_OPEN" },
    { "Enter queue",                "PVP_ENTER_QUEUE" },
}

-- Sounds shipped with the addon (always shown).
NW.BUNDLED_FILES = {
    { "Whammy! foghorn", "whammy.mp3" },
}

-- Your own sound files: drop these into Interface\AddOns\NoWhammies\Sounds\
-- Only the ones actually present show up in the menu.
NW.CUSTOM_FILES = {
    { "Custom: spin.ogg",    "spin.ogg" },
    { "Custom: spin.mp3",    "spin.mp3" },
    { "Custom: whammy.ogg",  "whammy.ogg" },
    { "Custom: jackpot.ogg", "jackpot.ogg" },
    { "Custom: jackpot.mp3", "jackpot.mp3" },
}

-- Audio channels sounds can play through. Volume follows that channel's
-- slider in Options > System > Audio.
NW.CHANNELS = {
    { "Master",         "Master" },
    { "Sound effects",  "SFX" },
    { "Music",          "Music" },
    { "Ambience",       "Ambience" },
    { "Dialog",         "Dialog" },
}

-- Casts shorter than this never start a spin (e.g. Cultivation growing a herb).
local MIN_GATHER_CAST = 0.5

local DEFAULTS = {
    enabled = true,
    requireTalent = false,      -- true = only play when Bountiful Harvest is detected
    spinSound = "kit:UI_BONUS_LOOT_ROLL_START",
    spinStyle = "tick",         -- "tick" = slowing wheel clicks, "once" = play once and let it finish,
                                -- "cast" = play once and cut it off when the cast ends
    whammySound = "file:whammy.mp3",  -- bundled foghorn
    jackpotSound = "kit:UI_WORLDQUEST_COMPLETE",
    jackpotEnabled = true,
    goodSound = "kit:UI_GARRISON_TOAST_INVASION_ALERT",
    goodEnabled = true,
    goodMin = 0,                -- 0 = auto: near your best haul of that material; N = N or more items
    showText = true,
    textScale = 3.0,
    textPos = nil,              -- { point, relativePoint, x, y }
    channel = "Master",         -- see NW.CHANNELS
    resultDelay = 0.25,
    extraScarce = {},           -- [lowercased name] = true
    extraSpells = {},           -- [lowercased name] = true
    talentSpellID = nil,        -- cached once detected
    debug = false,
    stats = { gathers = 0, jackpots = 0, goods = 0, whammies = 0 },
    yields = {},                -- [lowercased material] = { n = gathers seen, best = biggest haul }
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local db

local function Print(msg) print(PREFIX .. msg) end
NW.Print = Print

local function Debug(msg) if db and db.debug then Print("|cff888888[debug]|r " .. msg) end end

local function IsSecret(v)
    return type(issecretvalue) == "function" and issecretvalue(v)
end

local function SpellName(spellID)
    if not spellID or IsSecret(spellID) then return nil end
    if C_Spell and C_Spell.GetSpellName then
        local ok, name = pcall(C_Spell.GetSpellName, spellID)
        if ok and name then return name end
    end
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
        if ok and type(info) == "table" then return info.name end
    end
    if GetSpellInfo then
        local ok, name = pcall(GetSpellInfo, spellID)
        if ok then return name end
    end
end

local function CopyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

---------------------------------------------------------------------------
-- Sound playback
---------------------------------------------------------------------------

-- Sound values are strings: "kit:SOUNDKIT_KEY", "id:12345", "file:name.ogg", or "none".
function NW:SoundLabel(value)
    if not value or value == "none" then return "None" end
    local kind, arg = value:match("^(%a+):(.+)$")
    if kind == "kit" then
        for _, s in ipairs(NW.BUILTIN_SOUNDS) do
            if s[2] == arg then return s[1] end
        end
        return NW.PrettyKitName(arg)
    elseif kind == "file" then
        for _, list in ipairs({ NW.BUNDLED_FILES, NW.CUSTOM_FILES }) do
            for _, f in ipairs(list) do
                if f[2] == arg then return f[1] end
            end
        end
        return "Custom: " .. arg
    elseif kind == "id" then
        return "Sound ID " .. arg
    end
    return value
end

function NW:SoundExists(value)
    local kind, arg = (value or ""):match("^(%a+):(.+)$")
    if kind == "kit" then return SOUNDKIT ~= nil and SOUNDKIT[arg] ~= nil end
    return value == "none" or kind == "file" or kind == "id"
end

-- "UI_BONUS_LOOT_ROLL_START" -> "Bonus loot roll start"
function NW.PrettyKitName(key)
    local name = key:gsub("^UI_", ""):gsub("^IG_", ""):gsub("_", " "):lower()
    return (name:gsub("^%l", string.upper))
end

local function SoundPath(file)
    return "Interface\\AddOns\\" .. ADDON .. "\\Sounds\\" .. file
end

-- WoW can't list folders, so test whether a custom file exists by starting
-- it and stopping it instantly. Cached for the session (new files need a
-- game restart anyway).
local filePresent = {}
function NW:CustomFilePresent(file)
    if filePresent[file] ~= nil then return filePresent[file] end
    local soundOn = true
    if C_CVar and C_CVar.GetCVar then soundOn = C_CVar.GetCVar("Sound_EnableAllSound") ~= "0" end
    if not soundOn then return true end -- can't tell with sound off; show everything
    local ok, willPlay, handle = pcall(PlaySoundFile, SoundPath(file), "Master")
    if handle and StopSound then pcall(StopSound, handle, 0) end
    filePresent[file] = (ok and willPlay) and true or false
    return filePresent[file]
end

local function StopHandle(handle)
    if handle and StopSound then pcall(StopSound, handle, 150) end
end

-- Some game sounds loop forever, so every sound is cut off after maxSeconds.
local MAX_SOUND_SECONDS = 12
local function AutoStop(handle, maxSeconds)
    if handle then C_Timer.After(maxSeconds or MAX_SOUND_SECONDS, function() StopHandle(handle) end) end
    return handle
end

-- Returns a sound handle (or nil).
function NW:Play(value, maxSeconds)
    if not value or value == "none" then return end
    local channel = db.channel or "Master"
    local kind, arg = value:match("^(%a+):(.+)$")

    if kind == "kit" or kind == "id" then
        local id = (kind == "kit") and (SOUNDKIT and SOUNDKIT[arg]) or tonumber(arg)
        if not id then return end
        -- forceNoDuplicates = false: start a new copy even while the same
        -- sound is still playing, so rapid spins and wheel clicks layer
        -- instead of waiting for the previous one to finish.
        local ok, willPlay, handle = pcall(PlaySound, id, channel, false)
        if not ok then
            ok, willPlay, handle = pcall(PlaySound, id, nil, false)
        end
        return AutoStop(ok and willPlay and handle or nil, maxSeconds)
    elseif kind == "file" then
        local path = SoundPath(arg)
        local ok, willPlay, handle = pcall(PlaySoundFile, path, channel)
        if not (ok and willPlay) then
            Debug("Couldn't play " .. path .. " (is the file there? /reload after adding files)")
            return nil
        end
        return AutoStop(handle, maxSeconds)
    end
end

---------------------------------------------------------------------------
-- Bountiful Harvest detection
---------------------------------------------------------------------------

local talentState = { known = false, rank = nil, checked = false }
NW.talentState = talentState

local function ScanTraitConfig(configID)
    if not (C_Traits and configID) then return end
    local info = C_Traits.GetConfigInfo(configID)
    if not (info and info.treeIDs) then return end
    for _, treeID in ipairs(info.treeIDs) do
        for _, nodeID in ipairs(C_Traits.GetTreeNodes(treeID) or {}) do
            local node = C_Traits.GetNodeInfo(configID, nodeID)
            if node and (node.activeRank or 0) > 0 then
                local entryID = (node.activeEntry and node.activeEntry.entryID)
                    or (node.entryIDs and node.entryIDs[1])
                local entry = entryID and C_Traits.GetEntryInfo(configID, entryID)
                local def = entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
                if def then
                    local spellID = def.spellID or def.overriddenSpellID
                    local name = def.overrideName
                    if not name or name == "" then name = SpellName(spellID) end
                    if name == TALENT_NAME then
                        return true, spellID, node.activeRank
                    end
                end
            end
        end
    end
end

local function DetectTalent()
    -- 1) Cached spell ID from an earlier detection
    if db.talentSpellID and IsPlayerSpell and IsPlayerSpell(db.talentSpellID) then
        return true
    end

    -- 2) Look the spell up by name (works when the talent is a known passive)
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, TALENT_NAME)
        if ok and type(info) == "table" and info.spellID and IsPlayerSpell and IsPlayerSpell(info.spellID) then
            db.talentSpellID = info.spellID
            return true
        end
    end

    -- 3) A passive aura with that name
    if C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName then
        local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, "player", TALENT_NAME, "HELPFUL")
        if ok and aura then return true end
    end

    -- 4) Walk the trait (talent) configs. Legacy trees may live in their own config.
    if C_Traits then
        local configs = {}
        if C_ClassTalents and C_ClassTalents.GetActiveConfigID then
            local ok, id = pcall(C_ClassTalents.GetActiveConfigID)
            if ok and id then configs[#configs + 1] = id end
        end
        if C_Traits.GetConfigIDBySystemID then
            for systemID = 1, 64 do
                local ok, id = pcall(C_Traits.GetConfigIDBySystemID, systemID)
                if ok and id then configs[#configs + 1] = id end
            end
        end
        for _, configID in ipairs(configs) do
            local ok, found, spellID, rank = pcall(ScanTraitConfig, configID)
            if ok and found then
                if spellID then db.talentSpellID = spellID end
                return true, rank
            end
        end
    end

    return false
end

function NW:RefreshTalent()
    local known, rank = DetectTalent()
    talentState.known = known and true or false
    talentState.rank = rank
    talentState.checked = true
    Debug("Bountiful Harvest detected: " .. tostring(talentState.known) .. (rank and (" (rank " .. rank .. ")") or ""))
    if NW.OnStateChanged then NW.OnStateChanged() end
end

function NW:IsActive()
    if not db.enabled then return false end
    if not db.requireTalent then return true end
    return talentState.known
end

---------------------------------------------------------------------------
-- Name tables
---------------------------------------------------------------------------

local gatherNames = {}
local scarceNames = {}

function NW:RebuildNames()
    wipe(gatherNames)
    for _, id in ipairs(GATHER_SPELL_IDS) do
        local name = SpellName(id)
        if name then gatherNames[name:lower()] = true end
    end
    for _, name in ipairs(NW.DEFAULT_GATHER_NAMES) do gatherNames[name:lower()] = true end
    for name in pairs(db.extraSpells) do gatherNames[name] = true end

    wipe(scarceNames)
    for _, name in ipairs(NW.DEFAULT_SCARCE) do scarceNames[name:lower()] = true end
    for name in pairs(db.extraScarce) do scarceNames[name] = true end
end

-- Previews from the options (picking a sound, Test buttons): cut the last
-- preview off first so browsing the list doesn't stack long sounds on top
-- of each other. Real spins don't use this and still overlap freely.
local previewHandle
function NW:Preview(value, maxSeconds)
    StopHandle(previewHandle)
    previewHandle = self:Play(value, maxSeconds)
    return previewHandle
end

local function IsGatherSpell(spellID)
    local name = SpellName(spellID)
    return name and gatherNames[name:lower()] or false, name
end

---------------------------------------------------------------------------
-- The wheel
---------------------------------------------------------------------------

local spin = {
    token = 0,        -- bumping this cancels any running tick loop
    castGUID = nil,
    handle = nil,     -- sound handle for "once" style so it can be cut off
}
local awaitingLootUntil = nil

function NW:StartSpin(duration)
    self:StopSpin(true)
    spin.token = spin.token + 1
    local token = spin.token

    if db.spinStyle == "once" or db.spinStyle == "cast" then
        spin.handle = self:Play(db.spinSound)
        return
    end

    -- Wheel clicks that slow down as the cast finishes.
    local endTime = GetTime() + math.max(duration or 1.5, 0.3)
    local interval = 0.08
    local function tick()
        if spin.token ~= token then return end
        self:Play(db.spinSound, 2.5)
        interval = interval * 1.12
        if GetTime() + interval < endTime then
            C_Timer.After(interval, tick)
        end
    end
    tick()
end

-- keepSound: let a "once" spin clip finish (used when the cast succeeds).
-- The "cast" style always stops with the cast.
function NW:StopSpin(keepSound)
    spin.token = spin.token + 1
    if not keepSound or db.spinStyle == "cast" then StopHandle(spin.handle) end
    spin.handle = nil
end

---------------------------------------------------------------------------
-- On-screen WHAMMY! / BIG BUCKS! message (movable, scalable)
---------------------------------------------------------------------------

local msgFrame, mover

local function CreateMessageFrame()
    if msgFrame then return end
    msgFrame = CreateFrame("Frame", "NoWhammiesMessage", UIParent)
    msgFrame:SetSize(600, 64)
    msgFrame:SetFrameStrata("HIGH")
    msgFrame:SetMovable(true)
    msgFrame:SetClampedToScreen(true)
    msgFrame:Hide()

    msgFrame.text = msgFrame:CreateFontString(nil, "OVERLAY")
    msgFrame.text:SetFont(STANDARD_TEXT_FONT, 32, "THICKOUTLINE")
    msgFrame.text:SetPoint("TOP", 0, 0)

    -- What you got, on its own line under the headline, a bit smaller
    msgFrame.detail = msgFrame:CreateFontString(nil, "OVERLAY")
    msgFrame.detail:SetFont(STANDARD_TEXT_FONT, 20, "THICKOUTLINE")
    msgFrame.detail:SetPoint("TOP", msgFrame.text, "BOTTOM", 0, -2)

    local fade = msgFrame:CreateAnimationGroup()
    local alpha = fade:CreateAnimation("Alpha")
    alpha:SetFromAlpha(1)
    alpha:SetToAlpha(0)
    alpha:SetStartDelay(1.5)
    alpha:SetDuration(0.6)
    fade:SetScript("OnFinished", function()
        if not (mover and mover:IsShown()) then msgFrame:Hide() end
    end)
    msgFrame.fade = fade

    -- Drag handle shown while unlocked
    mover = CreateFrame("Frame", nil, msgFrame)
    mover:SetAllPoints()
    mover:EnableMouse(true)
    mover:RegisterForDrag("LeftButton")
    mover:Hide()
    local bg = mover:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.1, 0.6, 1.0, 0.35)
    local hint = mover:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOP", mover, "BOTTOM", 0, -2)
    hint:SetText("Drag to move. Type /nw move or click Lock text when done.")
    mover:SetScript("OnDragStart", function() msgFrame:StartMoving() end)
    mover:SetScript("OnDragStop", function()
        msgFrame:StopMovingOrSizing()
        local point, _, relPoint, x, y = msgFrame:GetPoint()
        db.textPos = { point, relPoint, x, y }
    end)
end

function NW:ApplyMessageLayout()
    CreateMessageFrame()
    msgFrame:SetScale(db.textScale or 1)
    msgFrame:ClearAllPoints()
    local p = db.textPos
    if p then
        msgFrame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        -- Offsets are in the frame's scaled units, so divide to keep it near the same spot.
        msgFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 180 / (db.textScale or 1))
    end
end

function NW:ResetMessageLayout()
    db.textPos = nil
    db.textScale = DEFAULTS.textScale
    self:ApplyMessageLayout()
    self:ShowText("WHAMMY!", 1.0, 0.2, 0.2, true, "1x Peacebloom")
end

function NW:IsMessageMoverShown()
    return mover ~= nil and mover:IsShown()
end

function NW:HideMessageMover()
    if not mover or not mover:IsShown() then return end
    mover:Hide()
    msgFrame:SetFrameStrata("HIGH")
    msgFrame:Hide()
end

function NW:ToggleMessageMover()
    CreateMessageFrame()
    if mover:IsShown() then
        self:HideMessageMover()
    else
        self:ApplyMessageLayout()
        msgFrame.fade:Stop()
        msgFrame:SetAlpha(1)
        msgFrame.text:SetText("WHAMMY!")
        msgFrame.text:SetTextColor(1.0, 0.2, 0.2)
        msgFrame.detail:SetText("1x Peacebloom")
        msgFrame.detail:SetTextColor(1.0, 0.2, 0.2)
        msgFrame:SetFrameStrata("FULLSCREEN_DIALOG") -- above the options window
        mover:Show()
        msgFrame:Show()
    end
end

-- force: show even if the on-screen message is turned off (for previews)
-- detail: optional second, smaller line (e.g. "1x Peacebloom")
function NW:ShowText(text, r, g, b, force, detail)
    if not (db.showText or force) then return end
    CreateMessageFrame()
    msgFrame.text:SetText(text)
    msgFrame.text:SetTextColor(r, g, b)
    msgFrame.detail:SetText(detail or "")
    msgFrame.detail:SetTextColor(r, g, b)
    msgFrame.fade:Stop()
    msgFrame:SetAlpha(1)
    msgFrame:Show()
    if not mover:IsShown() then msgFrame.fade:Play() end
end

-- outcome: "jackpot" (scarce material), "good" (a big haul), or "whammy".
function NW:Resolve(outcome, detail, isTest)
    local s = isTest and { gathers = 0, jackpots = 0, goods = 0, whammies = 0 } or db.stats
    s.goods = s.goods or 0
    s.gathers = s.gathers + 1
    C_Timer.After(db.resultDelay or 0, function()
        if outcome == "jackpot" then
            s.jackpots = s.jackpots + 1
            if db.jackpotEnabled then self:Play(db.jackpotSound) end
            self:ShowText("BIG BUCKS!", 0.2, 1.0, 0.2, false, detail or "Scarce material")
        elseif outcome == "good" then
            s.goods = s.goods + 1
            if db.goodEnabled then self:Play(db.goodSound) end
            self:ShowText("GOOD HARVEST!", 1.0, 0.82, 0.0, false, detail)
        else
            s.whammies = s.whammies + 1
            self:Play(db.whammySound)
            self:ShowText("WHAMMY!", 1.0, 0.2, 0.2, false, detail)
        end
        if NW.OnStateChanged then NW.OnStateChanged() end
    end)
end

-- Simulated roll for testing from the menu or /nw test.
-- outcome: "jackpot", "good", "whammy", or nil for random.
function NW:TestRoll(outcome)
    self:StartSpin(1.8)
    C_Timer.After(1.8, function()
        self:StopSpin(true)
        if outcome == nil then
            local r = math.random()
            outcome = r < 0.2 and "jackpot" or (r < 0.5 and "good" or "whammy")
        end
        local detail = (outcome == "jackpot" and "Pyrite") or (outcome == "good" and "7x Copper Ore")
            or "1x Peacebloom"
        self:Resolve(outcome, detail, true)
    end)
end

-- How many items count as a good haul of this material.
-- Fixed when goodMin is set; otherwise learned: about 3/4 of your best haul
-- of that material (after 3 gathers of it), never fewer than 2.
function NW:GoodThreshold(material)
    if (db.goodMin or 0) > 0 then return db.goodMin end
    local y = material and db.yields[material:lower()]
    if not y or y.n < 3 then return 3 end
    return math.max(2, math.ceil(y.best * 0.75))
end

local function ScanLoot()
    local n = GetNumLootItems and GetNumLootItems() or 0
    local total, mainName, mainQty = 0, nil, 0
    for slot = 1, n do
        local _, name, qty = GetLootSlotInfo(slot)
        if IsSecret(name) then name = nil end
        if IsSecret(qty) then qty = nil end
        -- Item links too, in case the slot name is unavailable
        local link = GetLootSlotLink and GetLootSlotLink(slot)
        local linkName = link and not IsSecret(link) and link:match("%[(.-)%]")
        name = name or linkName
        if name then
            Debug("Loot slot " .. slot .. ": " .. tostring(qty or 1) .. "x " .. name)
            if scarceNames[name:lower()] then return "jackpot", name end
            qty = tonumber(qty) or 1
            if qty > 0 then -- coins report 0
                total = total + qty
                if qty > mainQty then mainName, mainQty = name, qty end
            end
        end
    end
    if not mainName then return "whammy", nil end
    local need = NW:GoodThreshold(mainName)
    local key = mainName:lower()
    local y = db.yields[key] or { n = 0, best = 0 }
    y.n = y.n + 1
    if total > y.best then y.best = total end
    db.yields[key] = y
    local haul = total .. "x " .. mainName
    Debug("Haul " .. haul .. " (good at " .. need .. "+)")
    if total >= need then return "good", haul end
    return "whammy", haul
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local frame = CreateFrame("Frame")
local handlers = {}

local function SafeRegister(event, unit)
    if unit and frame.RegisterUnitEvent then
        pcall(frame.RegisterUnitEvent, frame, event, unit)
    else
        pcall(frame.RegisterEvent, frame, event)
    end
end

function handlers.ADDON_LOADED(name)
    if name ~= ADDON then return end
    NoWhammiesDB = NoWhammiesDB or {}
    db = NoWhammiesDB
    CopyDefaults(DEFAULTS, db)
    -- v2: new default spin + bundled whammy sound, unless the player picked their own
    if (db.version or 1) < 2 then
        if db.spinSound == "kit:IG_MAINMENU_OPTION_CHECKBOX_ON" then db.spinSound = DEFAULTS.spinSound end
        if db.whammySound == "kit:IG_QUEST_FAILED" then db.whammySound = DEFAULTS.whammySound end
        db.version = 2
    end
    -- v3: Master on/off checkbox became a channel choice
    if db.version < 3 then
        if db.masterChannel == false then db.channel = "SFX" end
        db.masterChannel = nil
        db.version = 3
    end
    NW.db = db
    NW:RebuildNames()
    NW:ApplyMessageLayout()
    if NW.BuildOptions then NW.BuildOptions() end
end

local warnedMissing = false
function handlers.PLAYER_LOGIN()
    NW:RebuildNames() -- spell names are reliably available now
    C_Timer.After(3, function()
        NW:RefreshTalent()
        if db.enabled and db.requireTalent and not talentState.known and not warnedMissing then
            warnedMissing = true
            Print("Bountiful Harvest wasn't detected on this character, so I'm staying quiet. "
                .. "If you do have it, type |cffffff00/nw always|r to play sounds anyway.")
        end
    end)
end

local refreshPending = false
local function QueueTalentRefresh()
    if refreshPending or not db then return end
    refreshPending = true
    C_Timer.After(1, function()
        refreshPending = false
        NW:RefreshTalent()
    end)
end
handlers.TRAIT_CONFIG_UPDATED = QueueTalentRefresh
handlers.TRAIT_CONFIG_LIST_UPDATED = QueueTalentRefresh
handlers.SPELLS_CHANGED = QueueTalentRefresh
handlers.PLAYER_TALENT_UPDATE = QueueTalentRefresh

function handlers.UNIT_SPELLCAST_START(unit, castGUID, spellID)
    if unit ~= "player" or not db or not NW:IsActive() then return end
    local isGather, name = IsGatherSpell(spellID)
    if db.debug and name then Debug("Cast start: " .. name .. " (" .. tostring(spellID) .. ")") end
    if not isGather then return end

    local duration = 1.5
    local endMS = select(5, UnitCastingInfo("player"))
    if endMS and not IsSecret(endMS) then duration = endMS / 1000 - GetTime() end
    if duration < MIN_GATHER_CAST then
        -- Too quick to be a real gather (e.g. Cultivation growing the herb)
        Debug("Ignoring short cast: " .. tostring(name))
        spin.ignoreGUID = castGUID
        return
    end
    spin.castGUID = castGUID
    spin.castEnd = GetTime() + math.max(duration, 0) + 1
    NW:StartSpin(duration)
end

function handlers.UNIT_SPELLCAST_SUCCEEDED(unit, castGUID, spellID)
    if unit ~= "player" or not db or not NW:IsActive() then return end
    local isGather, name = IsGatherSpell(spellID)
    if not isGather then return end
    if castGUID and not IsSecret(castGUID) and castGUID == spin.ignoreGUID then return end
    Debug("Gather succeeded: " .. tostring(name))
    NW:StopSpin(true)
    spin.castGUID = nil
    -- Loot already opened mid-cast and was scored; don't wait for another window.
    if castGUID and not IsSecret(castGUID) and castGUID == spin.resolvedGUID then return end
    awaitingLootUntil = GetTime() + LOOT_WINDOW_SECONDS
end

local function OnCastEnded(unit, castGUID)
    if unit ~= "player" or not spin.castGUID then return end
    if castGUID and not IsSecret(castGUID) and castGUID ~= spin.castGUID then return end
    Debug("Gather cast stopped/failed")
    spin.castGUID = nil
    NW:StopSpin(false)
end
handlers.UNIT_SPELLCAST_FAILED = OnCastEnded
handlers.UNIT_SPELLCAST_INTERRUPTED = OnCastEnded

function handlers.LOOT_READY()
    -- Some clients open the loot window just before the cast "succeeds".
    if not awaitingLootUntil and spin.castGUID and GetTime() <= (spin.castEnd or 0) then
        spin.resolvedGUID = spin.castGUID
        spin.castGUID = nil
        NW:StopSpin(true)
        awaitingLootUntil = GetTime() + LOOT_WINDOW_SECONDS
    end
    if not awaitingLootUntil then return end
    local inTime = GetTime() <= awaitingLootUntil
    awaitingLootUntil = nil
    if not inTime then return end
    local outcome, detail = ScanLoot()
    NW:Resolve(outcome, detail)
end

frame:SetScript("OnEvent", function(_, event, ...)
    local h = handlers[event]
    if h then h(...) end
end)

SafeRegister("ADDON_LOADED")
SafeRegister("PLAYER_LOGIN")
SafeRegister("LOOT_READY")
SafeRegister("TRAIT_CONFIG_UPDATED")
SafeRegister("TRAIT_CONFIG_LIST_UPDATED")
SafeRegister("SPELLS_CHANGED")
SafeRegister("PLAYER_TALENT_UPDATE")
SafeRegister("UNIT_SPELLCAST_START", "player")
SafeRegister("UNIT_SPELLCAST_SUCCEEDED", "player")
SafeRegister("UNIT_SPELLCAST_FAILED", "player")
SafeRegister("UNIT_SPELLCAST_INTERRUPTED", "player")

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------

local SLOTS = { spin = "spinSound", whammy = "whammySound", good = "goodSound", jackpot = "jackpotSound" }

local HELP = {
    "|cffffff00/nw|r - open the options menu",
    "|cffffff00/nw test|r [jackpot||good||whammy] - simulate a gather roll",
    "|cffffff00/nw good|r <N||auto> - items needed for a good harvest (auto learns per material)",
    "|cffffff00/nw on||off|r - turn the addon on or off",
    "|cffffff00/nw always|r - play sounds even if Bountiful Harvest isn't detected",
    "|cffffff00/nw auto|r - only play sounds when Bountiful Harvest is detected",
    "|cffffff00/nw sound|r <spin||whammy||good||jackpot> <kit KEY||id NUMBER||file NAME.ogg||none>",
    "|cffffff00/nw addscarce|r <item name> - count another item as scarce",
    "|cffffff00/nw addspell|r <spell name> - count another spell as a gather",
    "|cffffff00/nw move|r - unlock/lock the on-screen message to drag it",
    "|cffffff00/nw stats|r, |cffffff00/nw resetstats|r, |cffffff00/nw debug|r",
}

local function Stats()
    local s = db.stats
    local pct = s.gathers > 0 and (s.jackpots / s.gathers * 100) or 0
    return string.format("%d gathers, %d jackpots, %d good, %d whammies (%.1f%% jackpot rate)",
        s.gathers, s.jackpots, s.goods or 0, s.whammies, pct)
end
NW.StatsText = Stats

SLASH_NOWHAMMIES1 = "/nw"
SLASH_NOWHAMMIES2 = "/nowhammies"
SlashCmdList.NOWHAMMIES = function(msg)
    msg = strtrim(msg or "")
    local cmd, rest = msg:match("^(%S*)%s*(.-)$")
    cmd = (cmd or ""):lower()

    if cmd == "" or cmd == "options" or cmd == "config" then
        if NW.OpenOptions then NW.OpenOptions() end
    elseif cmd == "test" then
        local r = rest:lower()
        NW:TestRoll((r == "jackpot" or r == "good" or r == "whammy") and r or nil)
    elseif cmd == "on" or cmd == "off" then
        db.enabled = (cmd == "on")
        Print(db.enabled and "On." or "Off.")
    elseif cmd == "always" or cmd == "auto" then
        db.requireTalent = (cmd == "auto")
        Print(db.requireTalent and "Sounds only play when Bountiful Harvest is detected."
            or "Sounds play on every gather, talent or not.")
    elseif cmd == "sound" then
        local slot, kind, arg = rest:match("^(%S+)%s*(%S*)%s*(.-)$")
        local key = slot and SLOTS[slot:lower()]
        kind = (kind or ""):lower()
        if not key then
            Print("Usage: /nw sound <spin||whammy||good||jackpot> <kit KEY||id NUMBER||file NAME.ogg||none>")
        elseif kind == "none" then
            db[key] = "none"
            Print(slot .. " sound off.")
        elseif (kind == "kit" or kind == "id" or kind == "file") and arg ~= "" then
            db[key] = kind .. ":" .. arg
            Print(slot .. " sound set to " .. NW:SoundLabel(db[key]) .. ".")
            NW:Preview(db[key])
        else
            Print("Usage: /nw sound <spin||whammy||good||jackpot> <kit KEY||id NUMBER||file NAME.ogg||none>")
        end
    elseif cmd == "addscarce" and rest ~= "" then
        db.extraScarce[rest:lower()] = true
        NW:RebuildNames()
        Print("Added scarce item: " .. rest)
    elseif cmd == "addspell" and rest ~= "" then
        db.extraSpells[rest:lower()] = true
        NW:RebuildNames()
        Print("Added gather spell: " .. rest)
    elseif cmd == "good" then
        local v = tonumber(rest)
        db.goodMin = (v and v > 0) and math.floor(v) or 0
        Print(db.goodMin > 0 and ("Good harvest: " .. db.goodMin .. "+ items.")
            or "Good harvest: auto (about 3/4 of your best haul of each material).")
        if NW.OnStateChanged then NW.OnStateChanged() end
    elseif cmd == "move" then
        NW:ToggleMessageMover()
    elseif cmd == "stats" then
        Print(Stats())
    elseif cmd == "resetstats" then
        db.stats = { gathers = 0, jackpots = 0, goods = 0, whammies = 0 }
        Print("Stats reset.")
    elseif cmd == "debug" then
        db.debug = not db.debug
        Print("Debug " .. (db.debug and "on: casts and loot will print to chat." or "off."))
        if db.debug then NW:RefreshTalent() end
    else
        for _, line in ipairs(HELP) do Print(line) end
    end
end

-- Addon compartment (minimap addon menu) entry
function NoWhammies_OnCompartmentClick()
    if NW.OpenOptions then NW.OpenOptions() end
end
