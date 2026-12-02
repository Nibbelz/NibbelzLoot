-- ValueAlert.lua: the value alert. When something valuable drops (a group roll) or
-- you loot it yourself, a sound plays and a small banner shows the item and what
-- it is worth for a few seconds. "Valuable" = its AH value (else vendor value)
-- reaches the threshold set in the options, or (optionally) it is epic or better.
-- Options > Value alert: on / off, threshold, epics always, group rolls, sound, move.
local _, ns = ...
local St, L = ns.St, ns.L

local max, min = math.max, math.min

local VA = {}
ns.ValueAlert = VA

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant

local SHOW_TIME = 5      -- seconds on screen (then it fades out)
local SAME_ITEM = 60     -- the same item alerts once in this many seconds (drop, then looted)

local function Opts() return ns.db.opts end

-- Value alert on unless switched off (opts.valueAlert).
function VA:Enabled() return ns.db and Opts().valueAlert ~= false end

-------------------------------------------------------------------------------
--  The banner
-------------------------------------------------------------------------------
local frame, moving
local queue = {}   -- alerts waiting while one is shown

local function SavePos(f)
    local point, _, relPoint, x, y = f:GetPoint()
    ns.db.pos.valueAlert = { point, relPoint, x, y }
end

local function Build()
    frame = CreateFrame("Button", "NibbelzLootValueAlert", UIParent)
    frame:SetSize(320, 52)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    local bg = St.Fill(frame, { 0, 0, 0, 0.75 })
    bg:SetAllPoints()
    St.Border(frame, 0.15)
    -- A thin line in the item's quality colour on the left.
    frame.edge = frame:CreateTexture(nil, "ARTWORK")
    frame.edge:SetPoint("TOPLEFT")
    frame.edge:SetPoint("BOTTOMLEFT")
    frame.edge:SetWidth(3)
    frame.icon = St.Icon(frame, 36)
    frame.icon:SetPoint("LEFT", 10, 0)
    frame.head = St.Text(frame, 10)
    frame.head:SetPoint("TOPLEFT", frame.icon, "TOPRIGHT", 10, -1)
    frame.head:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
    frame.name = St.Text(frame, 13)
    frame.name:SetPoint("TOPLEFT", frame.head, "BOTTOMLEFT", 0, -3)
    frame.name:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
    frame.name:SetWordWrap(false)
    frame.value = St.Text(frame, 11)
    frame.value:SetPoint("TOPLEFT", frame.name, "BOTTOMLEFT", 0, -3)

    local p = ns.db.pos.valueAlert
    if type(p) == "table" and p[1] then
        frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        frame:SetPoint("TOP", UIParent, "TOP", 0, -170)
    end
    frame:SetScale(Opts().valueAlertScale or 1)
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePos(self)
    end)
    frame:SetScript("OnEnter", function(self)
        self.hover = true
        self:SetAlpha(1)
        if self.link then
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            pcall(GameTooltip.SetHyperlink, GameTooltip, self.link)
            GameTooltip:Show()
        end
    end)
    frame:SetScript("OnLeave", function(self)
        self.hover = false
        GameTooltip:Hide()
    end)
    frame:SetScript("OnClick", function(self)
        if self.link and IsModifiedClick("CHATLINK") then HandleModifiedItemClick(self.link) end
    end)
    -- Shown SHOW_TIME seconds, then fades over one second; held while the mouse is on it.
    frame:SetScript("OnUpdate", function(self, elapsed)
        if moving then return end
        if self.hover then self.left = max(self.left, 1); return end
        self.left = self.left - elapsed
        if self.left <= 0 then
            self:Hide()
            local nxt = table.remove(queue, 1)
            if nxt then VA:Show(nxt) end
        elseif self.left < 1 then
            self:SetAlpha(self.left)
        end
    end)
    frame:Hide()
end

local function PlayAlert()
    if Opts().valueAlertSound == false or not (PlaySound and SOUNDKIT) then return end
    local kit = SOUNDKIT.UI_EPICLOOT_TOAST or SOUNDKIT.RAID_WARNING
    if kit then pcall(PlaySound, kit, "Master") end
end

-- a = { link, icon, q, value, ah, count, source = "roll" | "loot" }
function VA:Show(a)
    if not frame then Build() end
    if frame:IsShown() and not moving and a ~= frame.current then
        queue[#queue + 1] = a
        return
    end
    frame.current, frame.link = a, a.link
    frame.icon:SetItem(a.icon or 134400, a.q)
    local r, g, b = ns.QualityColor(a.q)
    frame.edge:SetColorTexture(r, g, b, 1)
    frame.head:SetText(St.AccentHex() .. L["Valuable!"] .. "|r  |cff9a9a9a"
        .. (a.source == "roll" and L["in a group roll"] or L["looted"]) .. "|r")
    frame.name:SetText((a.name or (a.link and a.link:match("%[(.-)%]")) or "?") .. (a.count and a.count > 1 and ("  |cff9a9a9ax" .. a.count .. "|r") or ""))
    frame.name:SetTextColor(r, g, b)
    if (a.value or 0) > 0 then
        frame.value:SetText((a.ah and a.ah > 0 and (L["AH value"] .. " ") or (L["Vendor value"] .. " ")) .. ns.Money(a.value))
    else
        frame.value:SetText("|cff9a9a9a" .. L["no price known"] .. "|r")
    end
    frame:SetWidth(max(260, min(460, frame.name:GetStringWidth() + 80)))
    frame.left = SHOW_TIME
    frame:SetAlpha(1)
    frame:Show()
    if not moving then PlayAlert() end
end

-------------------------------------------------------------------------------
--  Is it valuable?
-------------------------------------------------------------------------------
local recent = {}   -- itemID -> time of the last alert

local function Check(link, count, source)
    if moving or not (VA:Enabled() and link) then return end   -- while moving: only the sample
    if source == "roll" and Opts().valueAlertRolls == false then return end
    local id = GetItemInfoInstant(link)
    if not id then return end
    local now = GetTime()
    if recent[id] and now - recent[id] < SAME_ITEM then return end
    local function Apply()
        local _, _, q, _, _, _, _, _, _, icon, sell = GetItemInfo(link)
        count = count or 1
        local ah = ns.AHLookup(id, link) or 0
        local unit = ah > 0 and ah or (sell or 0)
        local value = unit * count
        local limit = (Opts().valueAlertGold or 50) * 10000
        local epic = Opts().valueAlertEpic ~= false and q and q >= 4
        if not (epic or (value > 0 and value >= limit)) then return end
        recent[id] = GetTime()
        VA:Show({ link = link, icon = icon, q = q, value = value, ah = ah * count, count = count, source = source })
    end
    if GetItemInfo(link) or not (Item and Item.CreateFromItemLink) then
        Apply()
    else
        local ok, item = pcall(Item.CreateFromItemLink, Item, link)
        if ok and item and not item:IsItemEmpty() then item:ContinueOnItemLoad(Apply) else Apply() end
    end
end

-- A new item in a group roll (Core.lua, OnDrop).
function VA:OnRollDrop(link) Check(link, 1, "roll") end

-- Your own loot lines ("You receive loot: [item]x2."), alone or in a group.
local patterns = {}
local function AddPattern(global, hasCount)
    local text = _G[global]
    if type(text) ~= "string" then return end
    local p = text:gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0"):gsub("%%%d*%%?%$?s", "(.+)"):gsub("%%%d*%%?%$?d", "(%%d+)")
    patterns[#patterns + 1] = { "^" .. p .. "$", hasCount }
end
AddPattern("LOOT_ITEM_SELF_MULTIPLE", true)
AddPattern("LOOT_ITEM_SELF", false)

local events = CreateFrame("Frame")
function VA:SetEnabled(on)
    Opts().valueAlert = on and true or false
    if on then events:RegisterEvent("CHAT_MSG_LOOT") else events:UnregisterEvent("CHAT_MSG_LOOT") end
    if not on and frame and not moving then frame:Hide(); wipe(queue) end
end
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, text)
    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        if VA:Enabled() then self:RegisterEvent("CHAT_MSG_LOOT") end
        return
    end
    text = ns.Plain(text, "string")
    if not text then return end
    for _, p in ipairs(patterns) do
        local link, count = text:match(p[1])
        if link and link:find("|Hitem:", 1, true) then
            Check(link, p[2] and tonumber(count) or 1, "loot")
            return
        end
    end
end)

-------------------------------------------------------------------------------
--  Options: move and preview, size
-------------------------------------------------------------------------------
-- Moving: the banner stays on screen with a sample item until "Done".
function VA:SetMoving(on)
    moving = on or nil
    if on then
        wipe(queue)
        self:Show({ name = L["Sample item"], icon = select(5, GetItemInfoInstant(19019)) or 134400, q = 4,
            value = 12345678, ah = 12345678, count = 1, source = "loot" })
        frame:EnableMouse(true)
    elseif frame then
        frame:Hide()
    end
end
function VA:IsMoving() return moving == true end

-- A sample alert, with sound, as it will look.
function VA:Test()
    local v = 2 * 10000 * (Opts().valueAlertGold or 50)
    self:Show({ name = L["Sample item"], icon = select(5, GetItemInfoInstant(19019)) or 134400, q = 3,
        value = v, ah = v, count = 1, source = "roll" })
end

function VA:ApplyScale()
    if frame then frame:SetScale(Opts().valueAlertScale or 1) end
end
