-- Minimap.lua: a round minimap button with a gold coin. Left-click: options,
-- Shift + left-click: roll history, right-click: loot roll window, drag: move it.
-- Named like other addon buttons so EllesmereUI's minimap button bar can collect it.
local _, ns = ...
local L = ns.L

local format, max, min, sqrt, rad, deg, cos, sin = string.format, math.max, math.min, math.sqrt, math.rad, math.deg, math.cos, math.sin
local atan2 = math.atan2 or atan2

local MM = {}
ns.Minimap = MM

local ICON = "Interface\\Icons\\INV_Misc_Coin_01"
local button

-- Which quadrants of the minimap are round (LibDBIcon's table), for square minimaps.
local SHAPES = {
    ["ROUND"] = { true, true, true, true },
    ["SQUARE"] = { false, false, false, false },
    ["CORNER-TOPLEFT"] = { false, false, false, true },
    ["CORNER-TOPRIGHT"] = { false, false, true, false },
    ["CORNER-BOTTOMLEFT"] = { false, true, false, false },
    ["CORNER-BOTTOMRIGHT"] = { true, false, false, false },
    ["SIDE-LEFT"] = { false, true, false, true },
    ["SIDE-RIGHT"] = { true, false, true, false },
    ["SIDE-TOP"] = { false, false, true, true },
    ["SIDE-BOTTOM"] = { true, true, false, false },
    ["TRICORNER-TOPLEFT"] = { false, true, true, true },
    ["TRICORNER-TOPRIGHT"] = { true, false, true, true },
    ["TRICORNER-BOTTOMLEFT"] = { true, true, false, true },
    ["TRICORNER-BOTTOMRIGHT"] = { true, true, true, false },
}

local function Place(angle)
    local a = rad(angle or 200)
    local x, y, q = cos(a), sin(a), 1
    if x < 0 then q = q + 1 end
    if y > 0 then q = q + 2 end
    local shape = (GetMinimapShape and GetMinimapShape()) or "ROUND"
    local quad = SHAPES[shape] or SHAPES.ROUND
    local w = Minimap:GetWidth() / 2 + 5
    local h = Minimap:GetHeight() / 2 + 5
    if quad[q] then
        x, y = x * w, y * h
    else
        local dw, dh = sqrt(2 * w * w) - 10, sqrt(2 * h * h) - 10
        x = max(-w, min(x * dw, w))
        y = max(-h, min(y * dh, h))
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function OnDragUpdate()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    px, py = px / scale, py / scale
    ns.db.opts.minimapAngle = deg(atan2(py - my, px - mx)) % 360
    Place(ns.db.opts.minimapAngle)
end

-------------------------------------------------------------------------------
--  Tooltip (also used by the addon compartment entry)
-------------------------------------------------------------------------------
-- What the tooltip shows is chosen in Options > General (opts.tip*, all on
-- by default). The shortcuts come in two columns so the tooltip stays compact.
local function TipOn(key)
    local o = ns.db and ns.db.opts
    return not (o and o[key] == false)
end

-- The sums over the whole history, kept until something changes (ns.dataVersion),
-- the day turns or another run starts: hovering the button costs nothing then.
local sums = {}
local function Sums(db)
    local v = ns.CurrentVisit()
    local todayStart = ns.TodayStart()
    local vid = v and v.id or 0
    if sums.version == ns.dataVersion and sums.day == todayStart and sums.vid == vid and sums.n == #db.rolls then
        return sums, v
    end
    local s = { version = ns.dataVersion, day = todayStart, vid = vid, n = #db.rolls,
        runWon = 0, runGold = 0, runAH = 0, dayGold = 0, dayAH = 0, allGold = 0, allAH = 0 }
    for _, rec in ipairs(db.rolls) do
        if rec.mw then
            local sell, ah = rec.sell or 0, ns.AH(rec) or 0
            s.allGold, s.allAH = s.allGold + sell, s.allAH + ah
            if rec.t >= todayStart then s.dayGold, s.dayAH = s.dayGold + sell, s.dayAH + ah end
            if rec.v == vid then
                s.runWon = s.runWon + 1
                s.runGold, s.runAH = s.runGold + sell, s.runAH + ah
            end
        end
    end
    sums = s
    return s, v
end

function ns.FillTooltip(tip)
    tip:AddLine("|cffffd100Nibbelz|r Loot")
    local db = ns.db
    if db and (TipOn("tipRun") or TipOn("tipToday") or TipOn("tipTotal")) then
        local s, v = Sums(db)
        local runWon, runGold, runAH = s.runWon, s.runGold, s.runAH
        local dayGold, dayAH, allGold, allAH = s.dayGold, s.dayAH, s.allGold, s.allAH
        local function Value(gold, ah)
            if ah > 0 then return ns.Money(gold) .. "  |cff9a9a9aAH|r " .. ns.Money(ah) end
            return ns.Money(gold)
        end
        tip:AddLine(" ")
        if v and TipOn("tipRun") then
            tip:AddDoubleLine(format("%s: %s", L["This run"], v.place), Value(runGold, runAH), 1, 1, 1, 1, 1, 1)
            tip:AddLine("|cff9a9a9a" .. format(L["won %d"], runWon) .. "|r")
        end
        if TipOn("tipToday") then
            tip:AddDoubleLine(L["Gold won"] .. " (" .. L["Today"] .. ")", Value(dayGold, dayAH), 1, 1, 1, 1, 1, 1)
        end
        if TipOn("tipTotal") then
            tip:AddDoubleLine(L["Gold won"] .. " (" .. L["Total"] .. ")", Value(allGold, allAH), 1, 1, 1, 1, 1, 1)
        end
    end
    -- Gold per hour and the instance limit: from Nibbelz Instance Farm, when loaded.
    local nif = ns.InstanceFarm()
    if db and nif and TipOn("tipFarm") and nif.Farm:Enabled() then
        local lines = nif.Farm:TooltipLines()
        if #lines > 0 then
            tip:AddLine(" ")
            for _, l in ipairs(lines) do tip:AddDoubleLine(l[1], l[2], 1, 1, 1, 1, 1, 1) end
        end
    end
    -- Instance limit: dungeons this hour (5 per hour) and the wait when it is full.
    if db and nif and TipOn("tipInst") and nif.Instances:Enabled() then
        tip:AddDoubleLine(L["Instances"], nif.Instances:LockoutText(), 1, 1, 1, 1, 1, 1)
    end
    -- Undermine Reals today.
    if db and TipOn("tipReals") and ns.Reals and ns.Reals.TodaySummary then
        local got, bosses = ns.Reals:TodaySummary()
        if got > 0 then
            tip:AddDoubleLine(L["Undermine Reals"] .. " (" .. L["Today"] .. ")",
                format(L["+%d from %d bosses"], got, bosses), 1, 1, 1, 1, 0.82, 0)
        end
    end
    if TipOn("tipKeys") then
        tip:AddLine(" ")
        local keys = {
            { L["Left-click: options"], L["Shift + left-click: roll history"] },
            { L["Right-click: loot roll window"], L["Ctrl-click: player stats"] },
            { L["Alt-click: Undermine Reals"], L["Middle-click: fair share"] },
            { L["Drag: move the button"], nif and L["Shift + right-click: gold per hour"] or "" },
        }
        for _, k in ipairs(keys) do tip:AddDoubleLine(k[1], k[2], 0.8, 0.8, 0.8, 0.8, 0.8, 0.8) end
    end
end

-------------------------------------------------------------------------------
--  Button
-------------------------------------------------------------------------------
local function Build()
    button = CreateFrame("Button", "NibbelzLootMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetPoint("TOPLEFT", 7, -5)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17)
    icon:SetPoint("TOPLEFT", 7, -6)
    icon:SetTexture(ICON)
    icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    button.icon = icon

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    button:SetScript("OnClick", function(_, which)
        if IsControlKeyDown() then
            ns.GroupStats:Toggle()
        elseif IsAltKeyDown() then
            ns.Reals:Toggle()     -- Alt-click: Undermine Reals
        elseif which == "MiddleButton" then
            ns.Share:Toggle()
        elseif which == "RightButton" and IsShiftKeyDown() and ns.InstanceFarm() then
            ns.InstanceFarm().Farm:Toggle()   -- Shift + right-click: gold per hour (Nibbelz Instance Farm)
        elseif which == "RightButton" then
            ns.Live:Toggle()
        elseif IsShiftKeyDown() then
            ns.History:Toggle()   -- Shift + left-click: roll history
        else
            ns.Options:Toggle()   -- left-click: options
        end
    end)
    button:SetScript("OnMouseDown", function() icon:SetTexCoord(0.1, 0.9, 0.1, 0.9) end)
    button:SetScript("OnMouseUp", function() icon:SetTexCoord(0.05, 0.95, 0.05, 0.95) end)
    button:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", OnDragUpdate)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        ns.FillTooltip(GameTooltip)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

function MM:Init()
    if not Minimap then return end
    Build()
    Place(ns.db.opts.minimapAngle)
    button:SetShown(not ns.db.opts.minimapHide)
end

function MM:SetShown(show)
    ns.db.opts.minimapHide = not show
    if button then button:SetShown(show) end
end

function MM:Toggle()
    self:SetShown(ns.db.opts.minimapHide)
    ns.Print(format(L["Minimap button: %s"], ns.db.opts.minimapHide and L["off"] or L["on"]))
end
