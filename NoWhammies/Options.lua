-- No Whammies options menu (Esc > Options > AddOns > No Whammies: Gathering Sounds, or /nw)
local ADDON, ns = ...
local NW = ns.NW

local panel, category
local refreshers = {}

local function Refresh()
    if not panel then return end
    for _, fn in ipairs(refreshers) do fn() end
end
NW.OnStateChanged = function() if panel and panel:IsShown() then Refresh() end end

-- Menu tree. Entries are { label, value } or { label, children = {...} }.
-- None, bundled sounds, your custom files that exist, then hand-picked game
-- sounds by category.
-- Built once per session and shared by every sound dropdown.
local soundTree
local function SoundOptions()
    if soundTree then return soundTree end
    local list = { { "None", "none" } }
    for _, f in ipairs(NW.BUNDLED_FILES) do
        list[#list + 1] = { f[1], "file:" .. f[2] }
    end
    for _, f in ipairs(NW.CUSTOM_FILES) do
        if NW:CustomFilePresent(f[2]) then list[#list + 1] = { f[1], "file:" .. f[2] } end
    end

    local group
    for _, s in ipairs(NW.BUILTIN_SOUNDS) do
        if s.header then
            group = { s.header, children = {} }
            list[#list + 1] = group
        elseif group and NW:SoundExists("kit:" .. s[2]) then
            group.children[#group.children + 1] = { s[1], "kit:" .. s[2] }
        end
    end

    -- Drop empty categories (e.g. none of a group's sounds exist in this client)
    for i = #list, 1, -1 do
        if list[i].children and #list[i].children == 0 then table.remove(list, i) end
    end
    soundTree = list
    return list
end

-- Flattened list for the fallback cycle button
local function Flatten(tree, out)
    out = out or {}
    for _, opt in ipairs(tree) do
        if opt.children then
            if not opt.all then Flatten(opt.children, out) end
        else
            out[#out + 1] = opt
        end
    end
    return out
end

local function Label(parent, text, template)
    local fs = parent:CreateFontString(nil, "ARTWORK", template or "GameFontHighlight")
    fs:SetText(text)
    fs:SetJustifyH("LEFT")
    return fs
end

local function Checkbox(parent, text, tooltip, getter, setter)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(26, 26)
    local label = Label(cb, text)
    label:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    cb:SetScript("OnClick", function(self)
        setter(self:GetChecked() and true or false)
        PlaySound(self:GetChecked() and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
        Refresh()
    end)
    if tooltip then
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(text, 1, 1, 1)
            GameTooltip:AddLine(tooltip, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", GameTooltip_Hide)
    end
    refreshers[#refreshers + 1] = function() cb:SetChecked(getter()) end
    return cb
end

local function Button(parent, text, width, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width or 80, 22)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

-- A dropdown (modern menu, with submenus) with a fallback to a
-- click-to-cycle button if this client doesn't have the modern template.
local function Chooser(parent, width, getOptions, getter, setter, labelFn)
    local function labelFor(value)
        if labelFn then return labelFn(value) end
        for _, opt in ipairs(Flatten(getOptions())) do
            if opt[2] == value then return opt[1] end
        end
        return tostring(value)
    end

    local ok, dd = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    if ok and dd and dd.SetupMenu then
        dd:SetWidth(width)
        -- One pair of callbacks for every entry (no closures per sound).
        local function IsSelected(value) return getter() == value end
        local function Select(value) setter(value); Refresh() end
        -- The menu is only regenerated when the choice changes.
        local function Add(desc, opts)
            for _, opt in ipairs(opts) do
                if opt.children then
                    Add(desc:CreateButton(opt[1]), opt.children)
                else
                    desc:CreateRadio(opt[1], IsSelected, Select, opt[2])
                end
            end
        end
        dd:SetupMenu(function(_, root)
            if root.SetScrollMode then root:SetScrollMode(520) end
            Add(root, getOptions())
        end)
        if dd.SetSelectionText then
            dd:SetSelectionText(function() return labelFor(getter()) end)
        end
        local shown = getter()
        refreshers[#refreshers + 1] = function()
            local v = getter()
            if v ~= shown and dd.GenerateMenu then
                shown = v
                dd:GenerateMenu()
            end
        end
        return dd
    end

    local b = Button(parent, "", width, nil)
    b:SetScript("OnClick", function()
        local opts, cur = Flatten(getOptions()), getter()
        local nextIndex = 1
        for i, opt in ipairs(opts) do
            if opt[2] == cur then nextIndex = (i % #opts) + 1 end
        end
        setter(opts[nextIndex][2])
        Refresh()
    end)
    refreshers[#refreshers + 1] = function() b:SetText(labelFor(getter()) .. "  >") end
    return b
end

local function SoundRow(parent, anchor, title, key, previewFn)
    local label = Label(parent, title, "GameFontNormal")
    label:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -18)
    local dd = Chooser(parent, 220, SoundOptions,
        function() return NW.db[key] end,
        function(v) NW.db[key] = v; NW:Preview(v) end,
        function(v) return NW:SoundLabel(v) end)
    dd:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -6)
    local test = Button(parent, "Test", 70, previewFn or function() NW:Preview(NW.db[key]) end)
    test:SetPoint("LEFT", dd, "RIGHT", 10, 0)
    return dd, test
end

function NW.BuildOptions()
    if panel then return end
    local db = NW.db

    panel = CreateFrame("Frame", "NoWhammiesOptionsPanel", UIParent)
    panel:SetSize(640, 560)
    panel:Hide()

    -- Everything scrolls inside the panel so nothing runs off the bottom of
    -- the Options window, whatever its size. Vertical only; text wraps.
    local scroll
    local okScroll, sf = pcall(CreateFrame, "ScrollFrame", nil, panel, "ScrollFrameTemplate")
    if okScroll and sf then
        scroll = sf
    else
        scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    end
    scroll:SetPoint("TOPLEFT", 0, -4)
    scroll:SetPoint("BOTTOMRIGHT", -26, 4)
    local page = CreateFrame("Frame", nil, scroll)
    page:SetSize(600, 900)
    scroll:SetScrollChild(page)

    local title = Label(page, "No Whammies: Gathering Sounds", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", 16, -16)
    local sub = Label(page, "Big bucks, no whammies! Press-your-luck sounds every time you mine, pick herbs or skin.", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)

    -- Status
    local status = Label(page, "", "GameFontHighlight")
    status:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -14)
    status:SetWidth(600)
    refreshers[#refreshers + 1] = function()
        local t, msg = NW.talentState
        if not db.enabled then
            msg = "|cffff5555Off|r  -  the addon is turned off."
        elseif not db.requireTalent then
            msg = "|cff33ff33Ready|r  -  every gather gets a spin."
        elseif not t.checked then
            msg = "|cff888888Checking for Bountiful Harvest...|r"
        elseif t.known then
            msg = "|cff33ff33Ready|r  -  Bountiful Harvest found" .. (t.rank and (" (rank " .. t.rank .. "/5)") or "")
                .. ". Every gather gets a spin."
        else
            msg = "|cffff5555Silent|r  -  Bountiful Harvest wasn't found on this character.\n"
                .. "Uncheck \"Only when Bountiful Harvest is learned\" to play sounds anyway."
        end
        status:SetText(msg)
    end

    -- General toggles
    local enabled = Checkbox(page, "Enabled", nil,
        function() return db.enabled end, function(v) db.enabled = v end)
    enabled:SetPoint("TOPLEFT", status, "BOTTOMLEFT", -4, -12)

    local require = Checkbox(page, "Only when Bountiful Harvest is learned",
        "Uncheck this if you have the talent but it shows as not detected, or if you want the sounds on every gather.",
        function() return db.requireTalent end, function(v) db.requireTalent = v end)
    require:SetPoint("TOPLEFT", enabled, "BOTTOMLEFT", 0, -2)

    local text = Checkbox(page, "Show WHAMMY! / BIG BUCKS! on screen", nil,
        function() return db.showText end, function(v) db.showText = v end)
    text:SetPoint("TOPLEFT", require, "BOTTOMLEFT", 0, -2)

    -- On-screen message: size and position
    local sizeLabel = Label(page, "", "GameFontHighlightSmall")
    sizeLabel:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 30, -6)
    sizeLabel:SetWidth(110)
    refreshers[#refreshers + 1] = function()
        sizeLabel:SetText(string.format("Text size: %d%%", math.floor(db.textScale * 100 + 0.5)))
    end
    local function Resize(delta)
        db.textScale = math.min(5, math.max(0.5, db.textScale + delta))
        NW:ApplyMessageLayout()
        NW:ShowText("WHAMMY!", 1.0, 0.2, 0.2, true, "1x Peacebloom")
        Refresh()
    end
    local smaller = Button(page, "-", 26, function() Resize(-0.1) end)
    smaller:SetPoint("LEFT", sizeLabel, "RIGHT", 4, 0)
    local bigger = Button(page, "+", 26, function() Resize(0.1) end)
    bigger:SetPoint("LEFT", smaller, "RIGHT", 4, 0)
    local move = Button(page, "Move text", 100, function() NW:ToggleMessageMover(); Refresh() end)
    move:SetPoint("LEFT", bigger, "RIGHT", 12, 0)
    refreshers[#refreshers + 1] = function()
        move:SetText(NW:IsMessageMoverShown() and "Lock text" or "Move text")
    end
    local reset = Button(page, "Reset", 70, function() NW:ResetMessageLayout(); Refresh() end)
    reset:SetPoint("LEFT", move, "RIGHT", 6, 0)

    -- Channel / volume
    local chanLabel = Label(page, "Sound channel (volume)", "GameFontNormal")
    chanLabel:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 4, -40)
    local chanDD = Chooser(page, 220,
        function() return NW.CHANNELS end,
        function() return db.channel end,
        function(v) db.channel = v; NW:Preview(db.whammySound) end)
    chanDD:SetPoint("TOPLEFT", chanLabel, "BOTTOMLEFT", 0, -6)
    local chanHint = Label(page,
        "Volume follows this channel's slider in Options > System > Audio.\n"
        .. "Tip: Dialog or Ambience gives No Whammies its own volume knob.",
        "GameFontHighlightSmall")
    chanHint:SetPoint("LEFT", chanDD, "RIGHT", 12, 0)
    local master = chanDD

    -- Sounds
    local header = Label(page, "Sounds", "GameFontNormalLarge")
    header:SetPoint("TOPLEFT", master, "BOTTOMLEFT", 0, -16)

    local spinDD = SoundRow(page, header, "Spin (while gathering)", "spinSound",
        function() NW:StartSpin(1.8) end)

    local styleLabel = Label(page, "Spin style", "GameFontNormal")
    styleLabel:SetPoint("TOPLEFT", spinDD, "BOTTOMLEFT", 0, -12)
    local styleDD = Chooser(page, 220,
        function() return {
            { "Slowing wheel clicks", "tick" },
            { "Play once, stop when gather ends", "cast" },
            { "Play once, let it finish", "once" },
        } end,
        function() return db.spinStyle end,
        function(v) db.spinStyle = v end)
    styleDD:SetPoint("TOPLEFT", styleLabel, "BOTTOMLEFT", 0, -6)

    local whammyDD = SoundRow(page, styleDD, "Whammy (bad harvest)", "whammySound")

    local goodDD = SoundRow(page, whammyDD, "Good harvest (a big haul)", "goodSound")
    local goodOn = Checkbox(page, "Play good-harvest sound", nil,
        function() return db.goodEnabled end, function(v) db.goodEnabled = v end)
    goodOn:SetPoint("LEFT", goodDD, "RIGHT", 90, 0)

    local goodAt = Label(page, "", "GameFontHighlightSmall")
    goodAt:SetPoint("TOPLEFT", goodDD, "BOTTOMLEFT", 0, -8)
    goodAt:SetWidth(230)
    refreshers[#refreshers + 1] = function()
        goodAt:SetText((db.goodMin or 0) > 0 and ("Good at: " .. db.goodMin .. "+ items")
            or "Good at: auto (near your best haul)")
    end
    local function SetGood(delta)
        local v = (db.goodMin or 0) + delta
        db.goodMin = math.max(0, math.min(50, v))
        Refresh()
    end
    local fewer = Button(page, "-", 26, function() SetGood(-1) end)
    fewer:SetPoint("LEFT", goodAt, "RIGHT", 4, 0)
    local more = Button(page, "+", 26, function() SetGood(1) end)
    more:SetPoint("LEFT", fewer, "RIGHT", 4, 0)
    local auto = Button(page, "Auto", 60, function() db.goodMin = 0; Refresh() end)
    auto:SetPoint("LEFT", more, "RIGHT", 8, 0)
    for _, b in ipairs({ fewer, more, auto }) do
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Good harvest", 1, 1, 1)
            GameTooltip:AddLine("Auto learns each material: about 3/4 of your best haul of it counts as good "
                .. "(3+ until it has seen a few). Or set a fixed number of items. "
                .. "Anything less is a whammy.", nil, nil, nil, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", GameTooltip_Hide)
    end

    local jackpotDD = SoundRow(page, goodAt, "Jackpot (scarce material!)", "jackpotSound")
    local jackpotOn = Checkbox(page, "Play jackpot sound", nil,
        function() return db.jackpotEnabled end, function(v) db.jackpotEnabled = v end)
    jackpotOn:SetPoint("LEFT", jackpotDD, "RIGHT", 90, 0)

    -- Test buttons
    local testHeader = Label(page, "Try it", "GameFontNormalLarge")
    testHeader:SetPoint("TOPLEFT", jackpotDD, "BOTTOMLEFT", 0, -20)
    local rollBtn = Button(page, "Random roll", 110, function() NW:TestRoll() end)
    rollBtn:SetPoint("TOPLEFT", testHeader, "BOTTOMLEFT", 0, -8)
    local hitBtn = Button(page, "Jackpot roll", 110, function() NW:TestRoll("jackpot") end)
    hitBtn:SetPoint("LEFT", rollBtn, "RIGHT", 8, 0)
    local goodBtn = Button(page, "Good roll", 110, function() NW:TestRoll("good") end)
    goodBtn:SetPoint("LEFT", hitBtn, "RIGHT", 8, 0)
    local missBtn = Button(page, "Whammy roll", 110, function() NW:TestRoll("whammy") end)
    missBtn:SetPoint("LEFT", goodBtn, "RIGHT", 8, 0)

    -- Stats + custom sound help
    local stats = Label(page, "", "GameFontHighlightSmall")
    stats:SetPoint("TOPLEFT", rollBtn, "BOTTOMLEFT", 0, -16)
    refreshers[#refreshers + 1] = function() stats:SetText("Lifetime: " .. NW.StatsText()) end

    local help = Label(page,
        "Custom sounds: put spin.ogg, whammy.ogg or jackpot.ogg (or .mp3) in\n"
        .. "Interface\\AddOns\\" .. ADDON .. "\\Sounds\\, then restart the game and pick them above.\n"
        .. "Type /nw help in chat for more commands.",
        "GameFontDisableSmall")
    help:SetPoint("TOPLEFT", stats, "BOTTOMLEFT", 0, -10)

    -- Fit the page to the visible width and its contents' height.
    local function Layout()
        local w = math.max(scroll:GetWidth(), 300)
        page:SetWidth(w)
        sub:SetWidth(w - 32)
        status:SetWidth(w - 32)
        help:SetWidth(w - 32)
        help:SetJustifyH("LEFT")
        local hintW = w - 16 - 220 - 12 - 16
        chanHint:SetWidth(math.max(hintW, 120))
        local top, bottom = page:GetTop(), help:GetBottom()
        if top and bottom then page:SetHeight(top - bottom + 20) end
    end
    scroll:SetScript("OnSizeChanged", Layout)

    panel:SetScript("OnShow", function()
        NW:RefreshTalent(); Refresh()
        Layout()
        C_Timer.After(0, Layout) -- sizes settle after the first frame
    end)
    panel:SetScript("OnHide", function() NW:HideMessageMover() end)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        category = Settings.RegisterCanvasLayoutCategory(panel, "No Whammies: Gathering Sounds")
        Settings.RegisterAddOnCategory(category)
    else
        -- No Settings API: make it a standalone movable window instead.
        panel:SetPoint("CENTER")
        panel:SetFrameStrata("DIALOG")
        panel:EnableMouse(true)
        panel:SetMovable(true)
        panel:RegisterForDrag("LeftButton")
        panel:SetScript("OnDragStart", panel.StartMoving)
        panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
        local bg = panel:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.85)
        local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT")
        tinsert(UISpecialFrames, panel:GetName())
    end
end

function NW.OpenOptions()
    if not panel then NW.BuildOptions() end
    if category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    else
        panel:SetShown(not panel:IsShown())
    end
end
