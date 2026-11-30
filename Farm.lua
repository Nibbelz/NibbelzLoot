-- Farm.lua: gold per hour. A farm session counts what you loot yourself (items
-- and coins) and the time, and works out what it is worth per hour: vendor value,
-- auction house value, disenchant value, the most valuable item. Finished
-- sessions go to a history (right-click one to delete it). Start, pause, stop and
-- reset in the "Gold per hour" window (/goldhour, Shift + right-click on the
-- minimap button, Options > Gold per hour). What the window shows is set in the
-- options (opts.farmShow*), the basis of the per-hour figure too (opts.farmValue).
local _, ns = ...
local St, L = ns.St, ns.L

local format, floor, max, min = string.format, math.floor, math.max, math.min
local sort, tinsert = table.sort, table.insert

local FM = {}
ns.Farm = FM

local KEEP = 50   -- sessions kept in the history

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant

-------------------------------------------------------------------------------
--  Prices
-------------------------------------------------------------------------------
local function Num(ok, v)
    if ok and type(v) == "number" and v > 0 then return floor(v) end
end

-- Disenchant value: TSM's "destroy" price, else the Auctionator price API (also
-- answered by NaowhForever when Auctionator is not installed). nil = none.
function ns.DisenchantValue(itemID, link)
    if not itemID then return nil end
    if _G.TSM_API and type(TSM_API.GetCustomPriceValue) == "function" then
        local v = Num(pcall(TSM_API.GetCustomPriceValue, "destroy", "i:" .. itemID))
        if v then return v end
    end
    local api = _G.Auctionator and Auctionator.API and Auctionator.API.v1
    if api then
        if type(api.GetDisenchantPriceByItemID) == "function" then
            local v = Num(pcall(api.GetDisenchantPriceByItemID, "NibbelzLoot", itemID))
            if v then return v end
        end
        if link and type(api.GetDisenchantPriceByItemLink) == "function" then
            local v = Num(pcall(api.GetDisenchantPriceByItemLink, "NibbelzLoot", link))
            if v then return v end
        end
    end
    return nil
end

local function Opts() return ns.db.opts end
local function Data()
    local db = ns.db
    db.farm = db.farm or { history = {} }
    db.farm.history = db.farm.history or {}
    return db.farm
end
local function Session() return ns.db and Data().session end

-- The value one item counts with for "per hour": vendor, AH, disenchant or the best of them.
local function ItemValue(it, basis)
    basis = basis or Opts().farmValue or "best"
    if basis == "vendor" then return it.sell or 0 end
    if basis == "ah" then return it.ah or 0 end
    if basis == "de" then return it.de or 0 end
    return max(it.sell or 0, it.ah or 0, it.de or 0)
end

-- Seconds farmed (running time only).
local function Elapsed(s)
    local t = s.elapsed or 0
    if s.since then t = t + (time() - s.since) end
    return max(0, t)
end

-- All sums of a session.
local function Totals(s)
    local t = { money = s.money or 0, vendor = 0, ah = 0, de = 0, value = 0, count = 0 }
    local best, bestV
    for _, it in pairs(s.items or {}) do
        t.vendor = t.vendor + (it.sell or 0) * it.n
        t.ah = t.ah + (it.ah or 0) * it.n
        t.de = t.de + (it.de or 0) * it.n
        t.value = t.value + ItemValue(it) * it.n
        t.count = t.count + it.n
        local v = ItemValue(it, "best")
        if v > 0 and (not bestV or v > bestV) then best, bestV = it, v end
    end
    t.best, t.bestV = best, bestV
    t.total = t.money + t.value
    t.secs = Elapsed(s)
    t.perHour = t.secs >= 60 and floor(t.total * 3600 / t.secs) or nil
    return t
end

local function Clock(secs)
    secs = floor(secs or 0)
    return format("%d:%02d:%02d", floor(secs / 3600), floor(secs % 3600 / 60), secs % 60)
end

-------------------------------------------------------------------------------
--  Session control
-------------------------------------------------------------------------------
function FM:Start()
    local d = Data()
    local s = d.session
    if not s then
        s = { t = time(), elapsed = 0, money = 0, items = {}, zone = GetRealZoneText and GetRealZoneText() or "?" }
        d.session = s
    end
    if not s.since then s.since = time() end
    self:Refresh()
end

function FM:Pause()
    local s = Session()
    if not (s and s.since) then return end
    s.elapsed = Elapsed(s)
    s.since = nil
    self:Refresh()
end

function FM:IsRunning()
    local s = Session()
    return s and s.since ~= nil or false
end

-- Stop: the session goes to the history (if anything was farmed).
function FM:Stop()
    local d = Data()
    local s = d.session
    if not s then return end
    s.elapsed = Elapsed(s)
    s.since = nil
    local t = Totals(s)
    if t.count > 0 or t.money > 0 then
        tinsert(d.history, 1, {
            t = s.t, secs = t.secs, zone = s.zone, money = t.money, vendor = t.vendor, ah = t.ah, de = t.de,
            count = t.count, best = t.best and { link = t.best.link, icon = t.best.icon, q = t.best.q, v = t.bestV } or nil,
            basis = Opts().farmValue or "best", value = t.value,
        })
        while #d.history > KEEP do table.remove(d.history) end
    end
    d.session = nil
    self:Refresh()
end

-- Reset: throw the running session away.
function FM:Reset()
    Data().session = nil
    self:Refresh()
end

-------------------------------------------------------------------------------
--  What you loot
-------------------------------------------------------------------------------
local patterns = {}
local function AddPattern(global, hasCount)
    local text = _G[global]
    if type(text) ~= "string" then return end
    local p = text:gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0"):gsub("%%%d*%%?%$?s", "(.+)"):gsub("%%%d*%%?%$?d", "(%%d+)")
    patterns[#patterns + 1] = { "^" .. p .. "$", hasCount }
end
AddPattern("LOOT_ITEM_SELF_MULTIPLE", true)
AddPattern("LOOT_ITEM_SELF", false)

local function AddItem(link, count)
    local s = Session()
    if not (s and s.since) then return end
    local id = GetItemInfoInstant(link)
    if not id then return end
    local function Apply()
        local name, _, q, _, _, _, _, _, _, icon, sell = GetItemInfo(link)
        local it = s.items[id]
        if not it then
            it = { link = link, n = 0, q = q, icon = icon, name = name,
                sell = sell or 0, ah = ns.AHLookup(id, link) or 0, de = ns.DisenchantValue(id, link) or 0 }
            s.items[id] = it
        end
        it.n = it.n + count
        FM:Refresh(true)
    end
    if GetItemInfo(link) or not (Item and Item.CreateFromItemLink) then
        Apply()
    else
        local ok, item = pcall(Item.CreateFromItemLink, Item, link)
        if ok and item and not item:IsItemEmpty() then item:ContinueOnItemLoad(Apply) else Apply() end
    end
end

-- Your own loot line ("You receive loot: [item]x2."): link and count, else nil.
local function OwnLoot(text)
    text = ns.Plain(text, "string")
    if not text then return nil end
    for _, p in ipairs(patterns) do
        local link, count = text:match(p[1])
        if link and link:find("|Hitem:", 1, true) then return link, p[2] and tonumber(count) or 1 end
    end
end

-- Coins: the money line, or (when it cannot be read in a fight) the next rise of your money.
local lastMoney, pendingUntil = nil, 0
local function AddMoney(copper)
    local s = Session()
    if not (s and s.since and copper and copper > 0) then return end
    s.money = (s.money or 0) + copper
    FM:Refresh(true)
end

local function AutoStart()
    if not Session() and Opts().farmAutoStart then FM:Start() end
end

-------------------------------------------------------------------------------
--  For the minimap tooltip
-------------------------------------------------------------------------------
function FM:TooltipLines()
    local s = ns.db and Session()
    if not s then return {} end
    local t = Totals(s)
    local lines = {}
    local state = s.since and "" or ("  |cff9a9a9a(" .. L["paused"] .. ")|r")
    lines[#lines + 1] = { L["Gold per hour"] .. state, t.perHour and (ns.Money(t.perHour) .. " / h") or "-" }
    lines[#lines + 1] = { format("%s  |cff9a9a9a%s|r", Clock(t.secs), s.zone or ""), ns.Money(t.total) }
    return lines
end

-------------------------------------------------------------------------------
--  Window
-------------------------------------------------------------------------------
local W = 300   -- narrow: it can stay open next to the game
local frame, rate, sub, stats, list, listBox, tabItems, tabHist, startBtn, stopBtn, resetBtn, detailBtn
local view = "items"   -- items | history

local BASIS_LABEL = { best = "Best value", vendor = "Vendor value", ah = "AH value", de = "Disenchant value" }

local function Show(key) return Opts()["farmShow" .. key] ~= false end

local function StatRows(t)
    local rows = {}
    local function Add(key, label, value)
        if Show(key) then rows[#rows + 1] = { label, value } end
    end
    Add("Money", L["Money looted"], ns.Money(t.money))
    Add("Vendor", L["Vendor value"], ns.Money(t.vendor))
    Add("AH", L["AH value"], t.ah > 0 and ns.Money(t.ah) or "|cff777777-|r")
    Add("DE", L["Disenchant value"], t.de > 0 and ns.Money(t.de) or "|cff777777-|r")
    Add("Count", L["Items looted"], tostring(t.count))
    if Show("Best") then
        -- Icon and name on the left (cut off when long), the value on the right.
        local b = t.best
        rows[#rows + 1] = { b and format("|T%s:12:12:0:0:64:64:5:59:5:59|t %s", b.icon or 134400, b.link or b.name or "?")
            or L["Most valuable"], b and ns.Money(t.bestV) or "|cff777777-|r" }
    end
    return rows
end

local function ItemRows(s)
    local rows = {}
    for _, it in pairs(s and s.items or {}) do rows[#rows + 1] = { kind = "item", it = it } end
    sort(rows, function(a, b)
        local va, vb = ItemValue(a.it) * a.it.n, ItemValue(b.it) * b.it.n
        if va ~= vb then return va > vb end
        return (a.it.name or "") < (b.it.name or "")
    end)
    if #rows == 0 then rows[1] = { kind = "empty", text = s and L["Nothing looted yet"] or L["Press Start to begin a farm session."] } end
    return rows
end

local function HistRows()
    local rows = {}
    for i, h in ipairs(Data().history) do rows[#rows + 1] = { kind = "hist", h = h, index = i } end
    if #rows == 0 then rows[1] = { kind = "empty", text = L["No farm sessions yet"] } end
    return rows
end

local function Make(l)
    local row = CreateFrame("Button", nil, l)
    St.RowBackground(row)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.icon = St.Icon(row, 22)
    row.icon:SetPoint("LEFT", 6, 0)
    row.title = St.Text(row, 11)
    row.title:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    row.title:SetPoint("RIGHT", row, "RIGHT", -130, 0)
    row.value = St.Text(row, 11, "RIGHT")
    row.value:SetPoint("RIGHT", -8, 0)
    row.empty = St.Text(row, 11, "CENTER")
    row.empty:SetPoint("CENTER")
    row.empty:SetTextColor(1, 1, 1, 0.45)
    row:SetScript("OnClick", function(self, button)
        local item = self.item
        if not item then return end
        if item.kind == "item" and IsModifiedClick("CHATLINK") then
            HandleModifiedItemClick(item.it.link)
        elseif item.kind == "hist" and button == "RightButton" then
            St.ContextMenu({
                { L["Delete this session"], function()
                    table.remove(Data().history, item.index)
                    FM:Refresh()
                end, true },
                { CANCEL or "Cancel", function() end },
            })
        end
    end)
    row:SetScript("OnEnter", function(self)
        self:PaintState(false)
        local item = self.item
        if not item then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if item.kind == "item" then
            if not pcall(GameTooltip.SetHyperlink, GameTooltip, item.it.link) then GameTooltip:AddLine(item.it.name or "?") end
            GameTooltip:AddDoubleLine(L["Vendor value"], ns.Money(item.it.sell or 0), 1, 1, 1, 1, 1, 1)
            if (item.it.ah or 0) > 0 then GameTooltip:AddDoubleLine(L["AH value"], ns.Money(item.it.ah), 1, 1, 1, 1, 1, 1) end
            if (item.it.de or 0) > 0 then GameTooltip:AddDoubleLine(L["Disenchant value"], ns.Money(item.it.de), 1, 1, 1, 1, 1, 1) end
        elseif item.kind == "hist" then
            local h = item.h
            GameTooltip:AddLine(h.zone or "?")
            GameTooltip:AddDoubleLine(L["Time"], Clock(h.secs), 1, 1, 1, 1, 1, 1)
            GameTooltip:AddDoubleLine(L["Money looted"], ns.Money(h.money), 1, 1, 1, 1, 1, 1)
            GameTooltip:AddDoubleLine(L["Vendor value"], ns.Money(h.vendor), 1, 1, 1, 1, 1, 1)
            if (h.ah or 0) > 0 then GameTooltip:AddDoubleLine(L["AH value"], ns.Money(h.ah), 1, 1, 1, 1, 1, 1) end
            if (h.de or 0) > 0 then GameTooltip:AddDoubleLine(L["Disenchant value"], ns.Money(h.de), 1, 1, 1, 1, 1, 1) end
            GameTooltip:AddDoubleLine(L["Items looted"], h.count or 0, 1, 1, 1, 1, 1, 1)
            if h.best then GameTooltip:AddDoubleLine(L["Most valuable"], (h.best.link or "?") .. " " .. ns.Money(h.best.v), 1, 1, 1, 1, 1, 1) end
            GameTooltip:AddLine(L["Right-click: delete this session"], 0.6, 0.6, 0.6)
        end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self)
        self:PaintState(false)
        GameTooltip:Hide()
    end)
    return row
end

local function Fill(row, item)
    row:PaintState(false)
    local empty = item.kind == "empty"
    row.empty:SetShown(empty)
    row.icon:SetShown(not empty)
    row.title:SetShown(not empty)
    row.value:SetShown(not empty)
    if empty then
        row.empty:SetText(item.text)
        return
    end
    if item.kind == "item" then
        local it = item.it
        row.icon:SetItem(it.icon, it.q)
        row.title:SetText((it.name or "?") .. (it.n > 1 and ("  |cff9a9a9ax" .. it.n .. "|r") or ""))
        row.title:SetTextColor(ns.QualityColor(it.q))
        row.value:SetText(ns.Money(ItemValue(it) * it.n))
    else
        local h = item.h
        row.icon:SetItem(h.best and h.best.icon or 133784, h.best and h.best.q)
        row.title:SetText(format("%s  |cff9a9a9a%s %s · %s|r", h.zone or "?", ns.DayLabel(h.t), ns.Clock(h.t), Clock(h.secs)))
        row.title:SetTextColor(1, 1, 1, 0.9)
        local total = (h.money or 0) + (h.value or 0)
        local ph = (h.secs or 0) >= 60 and floor(total * 3600 / h.secs) or nil
        row.value:SetText(ph and (ns.Money(ph) .. " / h") or ns.Money(total))
    end
end

-- Compact by default (to keep open while farming): the per-hour figure, the session
-- line, the buttons and the chosen stats. "+" folds out the items / history list.
local LIST_H = 240   -- height of the folded-out list
local ROW_H = 16     -- one stats line

local function Layout(nRows)
    local statsH = 18 + nRows * ROW_H + 4
    stats:SetHeight(statsH)
    for i, line in ipairs(stats.lines) do
        line.left:SetShown(i <= nRows)
        line.right:SetShown(i <= nRows)
    end
    local open = Opts().farmDetails
    tabItems:SetShown(open or false)
    tabHist:SetShown(open or false)
    listBox:SetShown(open or false)
    detailBtn.text:SetText(open and "-" or "+")
    local h = 94 + statsH + 8
    if open then h = h + 26 + LIST_H + 8 end
    frame:SetHeight(h)
end

function FM:Refresh(keepOffset)
    if not (frame and frame:IsShown()) then return end
    local s = Session()
    local t = s and Totals(s)
    -- Gold per hour, big, and the session line.
    if t and t.perHour then
        rate:SetText(ns.Money(t.perHour) .. "  |cff9a9a9a/ h|r")
    else
        rate:SetText("|cff777777-  / h|r")
    end
    if s then
        sub:SetText(format("%s  ·  %s  ·  %s%s", Clock(t.secs), s.zone or "?", ns.Money(t.total),
            s.since and "" or ("  |cffff8040(" .. L["paused"] .. ")|r")))
    else
        sub:SetText(L["No farm session running"])
    end
    -- Basis of the per-hour figure.
    stats.basis:SetText(format(L["per hour counts coins + %s"], L[BASIS_LABEL[Opts().farmValue or "best"]]))
    -- Stats rows.
    local rows = t and StatRows(t) or {}
    for i, line in ipairs(stats.lines) do
        local r = rows[i]
        line.left:SetText(r and r[1] or "")
        line.right:SetText(r and r[2] or "")
    end
    Layout(#rows)
    -- Buttons.
    local running = s and s.since
    startBtn.text:SetText(running and L["Pause"] or (s and L["Resume"] or L["Start"]))
    stopBtn:SetEnabled(s ~= nil)
    resetBtn:SetEnabled(s ~= nil)
    if Opts().farmDetails then
        tabItems:SetActive(view == "items")
        tabHist:SetActive(view == "history")
        list:SetData(view == "items" and ItemRows(s) or HistRows(), keepOffset)
    end
end

local function Init()
    frame = St.Window("NibbelzLootFarmFrame", W, 200, L["Gold per hour"], "farm")
    frame:Place({ "CENTER", UIParent, "CENTER", 320, 40 })
    frame:SetScale(ns.db.opts.scale or 1)
    frame:SetFrameStrata("HIGH")
    frame:Hide()
    tinsert(UISpecialFrames, "NibbelzLootFarmFrame")

    local logo = frame.bar:CreateTexture(nil, "OVERLAY")
    logo:SetSize(16, 16)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture("Interface\\Icons\\INV_Misc_Bag_10_Blue")
    logo:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.title:ClearAllPoints()
    frame.title:SetPoint("LEFT", logo, "RIGHT", 6, 0)
    frame.title:SetPoint("RIGHT", frame.close, "LEFT", -4, 0)

    rate = St.Text(frame, 18)
    rate:SetPoint("TOPLEFT", 12, -36)
    sub = St.Text(frame, 10)
    sub:SetPoint("TOPLEFT", 12, -58)
    sub:SetPoint("RIGHT", frame, "RIGHT", -12, 0)
    sub:SetTextColor(1, 1, 1, St.DIM + 0.2)

    -- Buttons: start / pause, stop (save), reset, and "+" for the list.
    startBtn = St.Button(frame, L["Start"], 64, 20, function()
        if FM:IsRunning() then FM:Pause() else FM:Start() end
    end)
    startBtn:SetPoint("TOPLEFT", 10, -72)
    stopBtn = St.Button(frame, L["Stop & save"], 100, 20, function() FM:Stop() end)
    stopBtn:SetPoint("LEFT", startBtn, "RIGHT", 4, 0)
    resetBtn = St.Button(frame, L["Reset"], 74, 20, function()
        St.Confirm(L["Throw the running farm session away?"], function() FM:Reset() end)
    end)
    resetBtn:SetPoint("LEFT", stopBtn, "RIGHT", 4, 0)
    resetBtn.danger = true
    if resetBtn.Paint then resetBtn:Paint() end
    detailBtn = St.Button(frame, "+", 24, 20, function()
        Opts().farmDetails = not Opts().farmDetails or nil
        FM:Refresh()
    end)
    detailBtn:SetPoint("TOPRIGHT", -10, -72)
    detailBtn:SetScript("OnEnter", function(self)
        if self.Paint then self:Paint() end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L["Items and history"], 1, 1, 1)
        GameTooltip:Show()
    end)
    detailBtn:SetScript("OnLeave", function(self)
        if self.Paint then self:Paint() end
        GameTooltip:Hide()
    end)

    -- Stats: only the rows switched on in the options; the window fits them.
    stats = CreateFrame("Frame", nil, frame)
    stats:SetPoint("TOPLEFT", 8, -98)
    stats:SetPoint("TOPRIGHT", -8, -98)
    local sbg = St.Fill(stats, St.INSET)
    sbg:SetAllPoints()
    St.Border(stats, 0.06)
    stats.basis = St.Text(stats, 9)
    stats.basis:SetPoint("TOPLEFT", 6, -4)
    stats.basis:SetPoint("RIGHT", stats, "RIGHT", -6, 0)
    stats.basis:SetTextColor(1, 1, 1, 0.45)
    stats.lines = {}
    for i = 1, 6 do
        local right = St.Text(stats, 10, "RIGHT")
        right:SetPoint("TOPRIGHT", -6, -4 - (i - 1) * ROW_H - 16)
        local left = St.Text(stats, 10)
        left:SetPoint("TOPLEFT", 6, -4 - (i - 1) * ROW_H - 16)
        left:SetPoint("RIGHT", right, "LEFT", -6, 0)
        left:SetTextColor(1, 1, 1, 0.75)
        stats.lines[i] = { left = left, right = right }
    end

    -- Items / history (folded out with "+").
    tabItems = St.Button(frame, L["Items"], 80, 20, function() view = "items"; FM:Refresh() end)
    tabItems:SetPoint("TOPLEFT", stats, "BOTTOMLEFT", 0, -6)
    tabHist = St.Button(frame, L["History"], 80, 20, function() view = "history"; FM:Refresh() end)
    tabHist:SetPoint("LEFT", tabItems, "RIGHT", 4, 0)

    listBox = CreateFrame("Frame", nil, frame)
    listBox:SetPoint("TOPLEFT", tabItems, "BOTTOMLEFT", 0, -4)
    listBox:SetPoint("TOPRIGHT", stats, "BOTTOMRIGHT", 0, -30)
    listBox:SetHeight(LIST_H)
    local ibg = St.Fill(listBox, St.INSET)
    ibg:SetAllPoints()
    St.Border(listBox, 0.06)
    list = St.List(listBox, 28, Make, Fill)
    list:SetPoint("TOPLEFT", 4, -4)
    list:SetPoint("BOTTOMRIGHT", -4, 4)

    frame:SetScript("OnShow", function() FM:Refresh() end)
    -- The clock and the per-hour figure move once a second while the window is open.
    C_Timer.NewTicker(1, function() if frame:IsShown() and FM:IsRunning() then FM:Refresh(true) end end)
end

function FM:Toggle()
    if not ns.db then return end
    if not frame then Init() end
    frame:SetShown(not frame:IsShown())
    if frame:IsShown() then frame:Raise() end
end

function FM:ApplyScale()
    if frame then frame:SetScale(ns.db.opts.scale or 1) end
end

function FM:ClearHistory()
    wipe(Data().history)
    self:Refresh()
end

-------------------------------------------------------------------------------
--  Events
-------------------------------------------------------------------------------
local events = CreateFrame("Frame")
for _, e in ipairs({ "CHAT_MSG_LOOT", "CHAT_MSG_MONEY", "PLAYER_MONEY", "PLAYER_LOGIN", "PLAYER_LOGOUT" }) do
    events:RegisterEvent(e)
end
events:SetScript("OnEvent", function(_, event, text)
    if not ns.db then return end
    if event == "CHAT_MSG_LOOT" then
        local link, count = OwnLoot(text)   -- only what you loot yourself
        if not link then return end
        AutoStart()
        AddItem(link, count)
    elseif event == "CHAT_MSG_MONEY" then
        AutoStart()
        if not FM:IsRunning() then return end
        local copper = ns.Plain(text, "string") and ns.ParseCoins(text)
        if copper then AddMoney(copper) else pendingUntil = GetTime() + 2 end
    elseif event == "PLAYER_MONEY" then
        local now = GetMoney()
        local delta = lastMoney and (now - lastMoney) or 0
        lastMoney = now
        if delta > 0 and GetTime() < pendingUntil then
            pendingUntil = 0
            AddMoney(delta)
        end
    elseif event == "PLAYER_LOGIN" then
        lastMoney = GetMoney()
        -- A session that was running at logout goes on now (the time offline does not count).
        local s = Session()
        if s and s.wasRunning then
            s.since = time()
            s.wasRunning = nil
        end
    elseif event == "PLAYER_LOGOUT" then
        local s = Session()
        if s and s.since then
            s.elapsed = Elapsed(s)
            s.since = nil
            s.wasRunning = true
        end
    end
end)
