-- Options.lua: the options window. Everything the /rolls commands do, as switches,
-- sliders and buttons. Also listed under the game's Options > AddOns.
-- The content scrolls (mouse wheel); the window can be resized at the corner.
local ADDON_NAME, ns = ...
local St, L = ns.St, ns.L

local format, max, min = string.format, math.max, math.min

local Options = {}
ns.Options = Options

local W = 380
local PAD = 16
local COL_W = (W - PAD * 2 - 8) / 2
local BAR = 30          -- title bar
local BOTTOM = 18       -- room for the resize grip
local DEFAULT_H = 560   -- default window height (the rest scrolls)

local frame
local controls = {}

local function Apply()
    local o = ns.db.opts
    controls.liveStay:SetValue(o.liveStay or 5)
    controls.sound100:SetChecked(o.sound100)
    controls.hideRollChat:SetChecked(o.hideRollChat)
    controls.scale:SetValue(math.floor((o.scale or 1) * 100 + 0.5))
    controls.minimap:SetChecked(not o.minimapHide)
    controls.style:Update()
    controls.ahSource:Update()
    controls.battleOffer:SetChecked(o.battleOffer)
    controls.battleAnnounce:SetChecked(o.battleAnnounce)
    controls.questDungeon:SetChecked(o.questLootDungeon)
    controls.questWorld:SetChecked(o.questLootWorld)
    controls.questIcon:SetChecked(o.questIcon ~= false)
    controls.questIconScale:SetValue(math.floor((o.questIconScale or 1) * 100 + 0.5))
    controls.questIconTime:SetValue(o.questIconTime or 3)
    controls.questDoneHint:SetChecked(o.questDoneHint ~= false)
    controls.questDoneSound:SetChecked(o.questDoneSound == true)
    controls.realIcon:SetChecked(o.realIcon ~= false)
    controls.realIconScale:SetValue(math.floor((o.realIconScale or 1) * 100 + 0.5))
    controls.realIconTime:SetValue(o.realIconTime or 61)
    -- Simple on / off switches (on unless switched off): minimap tooltip, gold per hour.
    for _, f in ipairs(controls.flags or {}) do f.box:SetChecked(o[f.key] ~= false) end
    if controls.farmAuto then controls.farmAuto:SetChecked(o.farmAutoStart == true) end
    if controls.farmValue then controls.farmValue:Update() end
    if controls.conflicts and ns.Conflicts then controls.conflicts:SetText(ns.Conflicts:Text()) end
    if controls.titleSurname then controls.titleSurname:SetChecked(o.titleSurname == true) end
end

local function Build()
    frame = St.Window("NibbelzLootOptionsFrame", W, DEFAULT_H, L["Options"], "options")
    frame:Place({ "CENTER", UIParent, "CENTER", 0, 60 })
    frame:SetFrameStrata("DIALOG")
    frame:Hide()
    tinsert(UISpecialFrames, "NibbelzLootOptionsFrame")

    local logo = frame.bar:CreateTexture(nil, "OVERLAY")
    logo:SetSize(16, 16)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    logo:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.title:ClearAllPoints()
    frame.title:SetPoint("LEFT", logo, "RIGHT", 6, 0)
    frame.title:SetText("|cffffd100Nibbelz|r Loot  |cff9a9a9a" .. L["Options"] .. "|r")
    -- The addon version, top right (left of the close button).
    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local version = getMeta and getMeta(ADDON_NAME, "Version")
    if version then
        local v = St.Text(frame.bar, 10, "RIGHT")
        v:SetPoint("RIGHT", -34, 0)
        v:SetText("v" .. version)
        v:SetTextColor(1, 1, 1, 0.45)
    end

    -- Everything below the title bar scrolls; a thin bar on the right shows where.
    local scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", 0, -BAR)
    scroll:SetPoint("BOTTOMRIGHT", 0, BOTTOM)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(W, 10)
    scroll:SetScrollChild(content)
    local track = St.Fill(frame, { 1, 1, 1, 0.04 }, "ARTWORK")
    track:SetPoint("TOPRIGHT", -4, -BAR - 4)
    track:SetPoint("BOTTOMRIGHT", -4, BOTTOM + 4)
    track:SetWidth(3)
    local thumb = frame:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    local function UpdateThumb()
        local range = scroll:GetVerticalScrollRange()
        if range <= 0.5 then
            track:Hide(); thumb:Hide()
            return
        end
        local h, view = track:GetHeight(), scroll:GetHeight()
        local th = max(20, h * view / (view + range))
        local r, g, b = St.Accent()
        thumb:SetColorTexture(r, g, b, 0.7)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", track, "TOPRIGHT", 0, -(h - th) * scroll:GetVerticalScroll() / range)
        track:Show(); thumb:Show()
    end
    local function ScrollTo(v)
        scroll:SetVerticalScroll(max(0, min(scroll:GetVerticalScrollRange(), v)))
        UpdateThumb()
    end
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta) ScrollTo(self:GetVerticalScroll() - delta * 40) end)
    scroll:SetScript("OnScrollRangeChanged", function(self) ScrollTo(self:GetVerticalScroll()) end)

    -- Each category: a header you click to fold it, and a body with its settings.
    -- Layout() stacks them; folded bodies are hidden (saved in opts.optFolded).
    local sections = {}
    local rows = {}       -- button rows share the width and grow with the window
    local body, y         -- the category being built, and the next free y in it
    local Layout

    local function Section(key, text)
        local header = CreateFrame("Button", nil, content)
        header:SetHeight(20)
        local arrow = St.Text(header, 11)
        arrow:SetPoint("LEFT", PAD - 2, 0)
        arrow:SetWidth(12)
        local fs = St.Section(header, text)
        fs:SetPoint("LEFT", arrow, "RIGHT", 2, 0)
        local line = St.Fill(header, { 1, 1, 1, 0.06 }, "BORDER")
        line:SetPoint("LEFT", fs, "RIGHT", 8, 0)
        line:SetPoint("RIGHT", header, "RIGHT", -PAD, 0)
        line:SetHeight(1)
        header:SetScript("OnClick", function()
            local folded = ns.db.opts.optFolded
            folded[key] = not folded[key] or nil
            Layout()
        end)
        header:SetScript("OnEnter", function() fs:SetTextColor(St.Accent()) end)
        header:SetScript("OnLeave", function() fs:SetTextColor(St.SectionColor()) end)
        body = CreateFrame("Frame", nil, content)
        y = 2
        sections[#sections + 1] = { key = key, header = header, arrow = arrow, body = body }
    end
    local function EndSection()
        sections[#sections].h = y + 6
    end
    local function Full(widget, h)
        widget:SetPoint("TOPLEFT", PAD, -y)
        widget:SetPoint("TOPRIGHT", -PAD, -y)
        y = y + h
    end
    -- Widgets side by side; slots = the row's column count (a lone button in a
    -- two-column row stays half wide).
    local function Row(widgets, slots)
        for i, w in ipairs(widgets) do
            if i == 1 then
                w:SetPoint("TOPLEFT", PAD, -y)
            else
                w:SetPoint("LEFT", widgets[i - 1], "RIGHT", 8, 0)
            end
        end
        rows[#rows + 1] = { widgets = widgets, slots = slots or #widgets }
        y = y + 28
    end
    local function Note(text, h)
        local fs = St.Text(body, 10)
        fs:SetPoint("TOPLEFT", PAD, -y)
        fs:SetPoint("RIGHT", body, "RIGHT", -PAD, 0)
        fs:SetWordWrap(true)
        fs:SetText(text)
        fs:SetTextColor(1, 1, 1, 0.5)
        y = y + h
    end
    local function Btn(label, onClick) return St.Button(body, label, COL_W, 22, onClick) end

    -- General
    Section("general", L["GENERAL"])
    controls.minimap = St.Checkbox(body, L["Show minimap button"], function(on)
        ns.Minimap:SetShown(on)
    end)
    Full(controls.minimap, 26)
    -- AH prices, window style and gold per dungeon (formerly the "Others" category).
    local function SourceLabel(key)
        for _, src in ipairs(ns.AH_SOURCES) do
            if src.key == key then return src.label end
        end
        return L["Automatic"]
    end
    controls.ahSource = St.Dropdown(body, COL_W, 22, function()
        return L["AH prices: "] .. SourceLabel(ns.db.opts.ahSource or "auto")
    end, function()
        local cur = ns.db.opts.ahSource or "auto"
        local function Pick(key)
            return function()
                ns.db.opts.ahSource = key
                ns.ResetAHMisses()
                controls.ahSource:Update()
                ns.Notify()
            end
        end
        local items = { { L["Automatic"], Pick("auto"), nil, cur == "auto" } }
        for _, src in ipairs(ns.AH_SOURCES) do
            local text = src.label
            if not src.available() then text = "|cff777777" .. text .. " (" .. L["not installed"] .. ")|r" end
            items[#items + 1] = { text, Pick(src.key), nil, cur == src.key }
        end
        return items
    end)
    -- A new style needs a UI reload.
    local function StyleLabel(key)
        for _, t in ipairs(St.THEMES) do
            if t.key == key then return L[t.label] end
        end
        return L[St.THEMES[1].label]
    end
    controls.style = St.Dropdown(body, COL_W, 22, function()
        return L["Style: "] .. StyleLabel(ns.db.opts.theme)
    end, function()
        local items = {}
        for _, t in ipairs(St.THEMES) do
            local key = t.key
            items[#items + 1] = { L[t.label], function()
                if ns.db.opts.theme == key then return end
                ns.db.opts.theme = key
                controls.style:Update()
                St.ReloadPrompt(L["The new window style is used after a UI reload. Reload now?"])
            end, nil, key == ns.db.opts.theme }
        end
        return items
    end)
    -- Gold per dungeon in chat: all of them with the total, or one dungeon on its own.
    local goldMenu = St.Dropdown(body, COL_W, 22, function() return L["Gold per dungeon in chat"] end, function()
        local items = { { L["All dungeons + total"], function() ns.PrintGold() end } }
        local places = ns.GoldByPlace(ns.db.rolls)
        table.sort(places, function(a, b) return a.place < b.place end)
        for _, p in ipairs(places) do
            local place = p.place
            items[#items + 1] = { place, function() ns.PrintGoldPlace(place) end }
        end
        return items
    end)
    Row({ goldMenu, controls.style })
    -- AH prices on their own row, with their note right below.
    Row({ controls.ahSource }, 2)
    Note(L["AH prices are taken when an item drops. Older items without a price look it up once."], 34)
    -- Window titles: the character's first name, or with the surname.
    controls.titleSurname = St.Checkbox(body, L["Show the surname in window titles"], function(on)
        ns.db.opts.titleSurname = on or nil
        St.RefreshTitles()
    end)
    Full(controls.titleSurname, 26)
    -- What the minimap button's tooltip shows: two columns, three switches each.
    local tipHead = St.Text(body, 11)
    tipHead:SetPoint("TOPLEFT", PAD, -(y + 4))
    tipHead:SetText(L["Minimap tooltip"])
    tipHead:SetTextColor(1, 1, 1, 0.9)
    y = y + 22
    controls.flags = controls.flags or {}
    local function FlagBox(label, key)
        local cb = St.Checkbox(body, label, function(on) ns.db.opts[key] = on end)
        controls.flags[#controls.flags + 1] = { box = cb, key = key }
        return cb
    end
    Row({ FlagBox(L["This run"], "tipRun"), FlagBox(L["Gold per hour"], "tipFarm") })
    Row({ FlagBox(L["Gold won (today)"], "tipToday"), FlagBox(L["Undermine Reals today"], "tipReals") })
    Row({ FlagBox(L["Gold won (total)"], "tipTotal"), FlagBox(L["Mouse shortcuts"], "tipKeys") })
    EndSection()

    -- Loot roll window
    Section("roll", L["LOOT ROLL WINDOW"])
    controls.scale = St.Slider(body, L["Window size"], 60, 150, 5,
        function(v) return v .. "%" end,
        function(v)
            ns.db.opts.scale = v / 100
            ns.Live:ApplyScale()
            ns.History:ApplyScale()
            ns.GroupStats:ApplyScale()
            ns.Battle:ApplyScale()
            ns.Share:ApplyScale()
            ns.Reals:ApplyScale()
            ns.Farm:ApplyScale()
            ns.BattleHistory:ApplyScale()
        end)
    Full(controls.scale, 44)
    -- 0 = never opens by itself, 1-60 s after the last roll, STAY_OPEN = stays open.
    controls.liveStay = St.Slider(body, L["Window stays open after the last roll"], 0, ns.STAY_OPEN, 1,
        function(v)
            if v <= 0 then return L["Never opens"] end
            if v >= ns.STAY_OPEN then return L["Stays open"] end
            return format(L["%d sec"], v)
        end,
        function(v) ns.db.opts.liveStay = v end)
    Full(controls.liveStay, 44)
    controls.sound100 = St.Checkbox(body, L["Play a sound when someone rolls a 100"], function(on)
        ns.db.opts.sound100 = on
    end)
    Full(controls.sound100, 26)
    controls.hideRollChat = St.Checkbox(body, L["Hide the roll messages in chat"], function(on)
        ns.db.opts.hideRollChat = on
    end)
    Full(controls.hideRollChat, 26)
    Note(L["The window empties after each dungeon and when you leave the group. All rolls stay in the roll history."], 34)
    Row({ Btn(L["Show loot roll window"], function() ns.Live:Toggle() end),
        Btn(L["Preview with test rolls"], function() ns.TestRolls() end) })
    Row({ Btn(L["Remove test rolls"], function() ns.ClearTest() end) }, 2)
    EndSection()

    -- (The roll history's demo / delete buttons are in its own title bar now.)

    -- The other windows, one click away (a block of four).
    Section("windows", L["MENUS"])
    Row({ Btn(L["Roll history"], function() ns.History:Toggle() end),
        Btn(L["Fair share"], function() ns.Share:Toggle() end) })
    Row({ Btn(L["Player stats"], function() ns.GroupStats:Toggle() end),
        Btn(L["Undermine Reals"], function() ns.Reals:Toggle() end) })
    Row({ Btn(L["Gold per hour"], function() ns.Farm:Toggle() end) }, 2)
    EndSection()

    -- On / off switches stored as opts[key] (on unless false), refreshed in Apply().
    controls.flags = controls.flags or {}
    local function Flag(label, key, onChange)
        local cb = St.Checkbox(body, label, function(on)
            ns.db.opts[key] = on
            if onChange then onChange(on) end
        end)
        Full(cb, 26)
        controls.flags[#controls.flags + 1] = { box = cb, key = key }
        return cb
    end
    local function RefreshFarm() if ns.Farm then ns.Farm:Refresh(true) end end

    -- Gold per hour: what the window shows, what "per hour" counts, auto start.
    Section("farm", L["GOLD PER HOUR"])
    local BASIS = { { "best", "Best value" }, { "vendor", "Vendor value" }, { "ah", "AH value" }, { "de", "Disenchant value" } }
    controls.farmValue = St.Dropdown(body, COL_W * 2 + 8, 22, function()
        local cur = ns.db.opts.farmValue or "best"
        for _, b in ipairs(BASIS) do if b[1] == cur then return L["Per hour counts: "] .. L[b[2]] end end
        return L["Per hour counts: "] .. L["Best value"]
    end, function()
        local items = {}
        for _, b in ipairs(BASIS) do
            local key = b[1]
            items[#items + 1] = { L[b[2]], function()
                ns.db.opts.farmValue = key
                controls.farmValue:Update()
                RefreshFarm()
            end, nil, (ns.db.opts.farmValue or "best") == key }
        end
        return items
    end)
    Full(controls.farmValue, 28)
    Note(L["Coins always count. \"Best value\" takes the highest of vendor, AH and disenchant value for each item."], 34)
    Flag(L["Show money looted"], "farmShowMoney", RefreshFarm)
    Flag(L["Show vendor value"], "farmShowVendor", RefreshFarm)
    Flag(L["Show AH value"], "farmShowAH", RefreshFarm)
    Flag(L["Show disenchant value"], "farmShowDE", RefreshFarm)
    Flag(L["Show the most valuable item"], "farmShowBest", RefreshFarm)
    Flag(L["Show the number of items looted"], "farmShowCount", RefreshFarm)
    controls.farmAuto = St.Checkbox(body, L["Start a session by itself when you loot"], function(on)
        ns.db.opts.farmAutoStart = on
    end)
    Full(controls.farmAuto, 26)
    local clearFarm = Btn(L["Delete farm history"], function()
        St.Confirm(L["Delete all farm sessions? This cannot be undone."], function() ns.Farm:ClearHistory() end)
    end)
    clearFarm.danger = true
    if clearFarm.Paint then clearFarm:Paint() end
    Row({ Btn(L["Gold per hour"], function() ns.Farm:Toggle() end), clearFarm })
    EndSection()

    -- Loot icons: quest items to loot (tooltip line, icon after the kill) and the
    -- Undermine Real reminder after a boss kill.
    local function SubTitle(text)
        local fs = St.Text(body, 11)
        fs:SetPoint("TOPLEFT", PAD, -y)
        fs:SetText(text)
        fs:SetTextColor(1, 1, 1, 0.9)
        y = y + 20
    end
    Section("lootIcons", L["LOOT ICONS"])
    -- The two icons, each switched on its own: quest item after a kill, Undermine Real.
    controls.questIcon = St.Checkbox(body, L["Quest item icon"], function(on)
        ns.db.opts.questIcon = on
        if not on and ns.QuestMobs:IsMoving() then
            ns.QuestMobs:SetMoving(false)
            controls.questIconMove.text:SetText(L["Move icon"])
        end
    end)
    controls.realIcon = St.Checkbox(body, L["Undermine Real icon"], function(on)
        ns.db.opts.realIcon = on
        if not on and ns.Reals:IsReminderMoving() then
            ns.Reals:SetReminderMoving(false)
            controls.realIconMove.text:SetText(L["Move icon"])
        end
        if not on then ns.Reals:HideReminder() end
        if ns.Conflicts then controls.conflicts:SetText(ns.Conflicts:Text()) end
    end)
    Row({ controls.questIcon, controls.realIcon })
    -- Another addon that does the same (NaowhForever's Real reminder, Questie's tooltips).
    controls.conflicts = St.Text(body, 10)
    controls.conflicts:SetPoint("TOPLEFT", PAD, -y)
    controls.conflicts:SetPoint("RIGHT", body, "RIGHT", -PAD, 0)
    controls.conflicts:SetWordWrap(true)
    controls.conflicts:SetJustifyV("TOP")
    controls.conflicts:SetHeight(40)
    controls.conflicts:SetTextColor(1, 0.6, 0.3, 1)
    y = y + 44
    SubTitle(L["Quest loot"])
    controls.questDungeon = St.Checkbox(body, L["Mark enemies to loot for a quest in dungeons"], function(on)
        ns.db.opts.questLootDungeon = on
    end)
    Full(controls.questDungeon, 26)
    controls.questWorld = St.Checkbox(body, L["Mark enemies to loot for a quest outdoors"], function(on)
        ns.db.opts.questLootWorld = on
    end)
    Full(controls.questWorld, 26)
    Note(L["A line in the tooltip shows enemies that drop an item your quest still needs."], 34)
    -- After killing one: the quest item's icon pops up on screen.
    controls.questIconScale = St.Slider(body, L["Icon size"], 50, 250, 10,
        function(v) return v .. "%" end,
        function(v)
            ns.db.opts.questIconScale = v / 100
            ns.QuestMobs:ApplyScale()
        end)
    Full(controls.questIconScale, 44)
    controls.questIconTime = St.Slider(body, L["Icon shown for"], 1, 10, 1,
        function(v) return format(L["%d sec"], v) end,
        function(v) ns.db.opts.questIconTime = v end)
    Full(controls.questIconTime, 44)
    controls.questIconMove = Btn(L["Move icon"], function()
        local on = ns.QuestMobs:SetMoving(not ns.QuestMobs:IsMoving())
        controls.questIconMove.text:SetText(on and L["Done moving"] or L["Move icon"])
    end)
    Row({ controls.questIconMove }, 2)
    -- When the last item of a quest objective is looted: a hint, and a sound if wanted.
    controls.questDoneHint = St.Checkbox(body, L["Hint when all items of a quest are looted"], function(on)
        ns.db.opts.questDoneHint = on
    end)
    Full(controls.questDoneHint, 26)
    controls.questDoneSound = St.Checkbox(body, L["Play a sound then"], function(on)
        ns.db.opts.questDoneSound = on
    end)
    Full(controls.questDoneSound, 26)
    y = y + 8

    -- Undermine Reals: blink a Real after a boss that drops one, until you loot it.
    SubTitle(L["Undermine Reals"])
    controls.realIconScale = St.Slider(body, L["Icon size"], 50, 250, 10,
        function(v) return v .. "%" end,
        function(v)
            ns.db.opts.realIconScale = v / 100
            ns.Reals:ApplyReminderScale()
        end)
    Full(controls.realIconScale, 44)
    controls.realIconTime = St.Slider(body, L["Icon shown for"], 1, 61, 1,
        function(v)
            if v >= 61 then return L["Until looted"] end
            return format(L["%d sec"], v)
        end,
        function(v) ns.db.opts.realIconTime = v end)
    Full(controls.realIconTime, 44)
    Note(L["Right-click the blinking Real to hide it. /reals test shows it, /reals debug prints boss kills in chat."], 30)
    controls.realIconMove = Btn(L["Move icon"], function()
        local on = ns.Reals:SetReminderMoving(not ns.Reals:IsReminderMoving())
        controls.realIconMove.text:SetText(on and L["Done moving"] or L["Move icon"])
    end)
    Row({ controls.realIconMove }, 2)
    EndSection()

    -- Loot battle
    Section("battle", L["LOOT BATTLE"])
    controls.battleOffer = St.Checkbox(body, L["Remind me of the battle when entering a dungeon"], function(on)
        ns.db.opts.battleOffer = on
    end)
    Full(controls.battleOffer, 26)
    controls.battleAnnounce = St.Checkbox(body, L["Post the result in group chat (my battles)"], function(on)
        ns.db.opts.battleAnnounce = on
    end)
    Full(controls.battleAnnounce, 26)
    -- Past battles: a list (right-click one to delete it), or delete them all.
    local clearBattles = Btn(L["Delete battle history"], function()
        local n = #(ns.db.battles or {})
        if n == 0 then return end
        St.Confirm(format(L["Delete the whole loot battle history (%d battles)? This cannot be undone."], n), function()
            wipe(ns.db.battles)
            ns.BattleHistory:Refresh()
        end)
    end)
    clearBattles.danger = true
    clearBattles:Paint()
    Row({ Btn(L["Loot battle"], function() ns.Battle:Command() end),
        Btn(L["Battle history"], function() ns.BattleHistory:Toggle() end) })
    Row({ clearBattles }, 2)
    EndSection()

    local hint = St.Text(content, 10)
    hint:SetWordWrap(true)
    hint:SetText("/nl   ·   /rolls   ·   /rollhistory   ·   /lootbattle   ·   /fairshare   ·   /reals   ·   /rolls options")
    hint:SetTextColor(1, 1, 1, 0.35)

    -- Stack the categories (folded ones show just their header) and size the rows.
    Layout = function()
        local width = frame:GetWidth()
        content:SetWidth(width)
        local folded = ns.db.opts.optFolded
        local cy = 10
        for _, s in ipairs(sections) do
            s.header:ClearAllPoints()
            s.header:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -cy)
            s.header:SetPoint("RIGHT", content, "RIGHT", 0, 0)
            cy = cy + 20
            local open = not folded[s.key]
            s.arrow:SetText(open and "-" or "+")
            s.arrow:SetTextColor(1, 1, 1, 0.5)
            s.body:ClearAllPoints()
            if open then
                s.body:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -cy)
                s.body:SetPoint("RIGHT", content, "RIGHT", 0, 0)
                s.body:SetHeight(s.h)
                s.body:Show()
                cy = cy + s.h
            else
                s.body:Hide()
                cy = cy + 6
            end
        end
        hint:ClearAllPoints()
        hint:SetPoint("TOPLEFT", content, "TOPLEFT", PAD, -(cy + 4))
        hint:SetPoint("RIGHT", content, "RIGHT", -PAD, 0)
        content:SetHeight(cy + 34)
        local inner = width - PAD * 2
        for _, r in ipairs(rows) do
            local w = (inner - 8 * (r.slots - 1)) / r.slots
            for _, b in ipairs(r.widgets) do b:SetWidth(w) end
        end
        ScrollTo(scroll:GetVerticalScroll())
    end

    ns.db.opts.optFolded = ns.db.opts.optFolded or {}
    frame.defaultH = DEFAULT_H
    frame:SetHeight(DEFAULT_H)
    -- OnShow first: St.Resizable and the layout hook into it afterwards.
    frame:SetScript("OnShow", Apply)
    St.Resizable(frame, W, 220, 760, 1200, Layout)
    frame:HookScript("OnSizeChanged", Layout)
    frame:HookScript("OnShow", function() C_Timer.After(0, Layout) end)
    -- Closing the options ends moving the quest item icon.
    frame:HookScript("OnHide", function()
        if ns.QuestMobs:IsMoving() then
            ns.QuestMobs:SetMoving(false)
            controls.questIconMove.text:SetText(L["Move icon"])
        end
        if ns.Reals:IsReminderMoving() then
            ns.Reals:SetReminderMoving(false)
            controls.realIconMove.text:SetText(L["Move icon"])
        end
    end)
    Layout()
end

-- An entry under Options > AddOns that opens the window.
local function RegisterBlizzard()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    panel.name = "Nibbelz Loot"
    local title = St.Text(panel, 16)
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cffffd100Nibbelz|r Loot")
    local note = St.Text(panel, 11)
    note:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    note:SetText(L["Settings are in their own window."])
    note:SetTextColor(1, 1, 1, 0.7)
    local open = St.Button(panel, L["Open options"], 180, 24, function()
        if SettingsPanel and SettingsPanel:IsShown() then pcall(HideUIPanel, SettingsPanel) end
        Options:Open()
    end)
    open:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -14)
    local category = Settings.RegisterCanvasLayoutCategory(panel, "Nibbelz Loot")
    Settings.RegisterAddOnCategory(category)
end

function Options:Init()
    Build()
    pcall(RegisterBlizzard)
end

function Options:Open()
    if not frame then return end
    frame:Show()
    frame:Raise()
end

function Options:Toggle()
    if not frame then return end
    if frame:IsShown() then frame:Hide() else self:Open() end
end

-- Keep the window in step when a /rolls command changes a setting.
function Options:Sync()
    if frame and frame:IsShown() then Apply() end
end
