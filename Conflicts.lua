-- Conflicts.lua: other installed addons that do the same as one of ours, so you do
-- not get things twice. Checked at login (a chat note once per overlap) and shown
-- in Options > Loot icons.
--   NaowhForever: its own Undermine Real Reminder (two blinking Reals).
--   Questie: quest objectives in enemy tooltips (two quest lines in the tooltip).
local _, ns = ...
local L = ns.L

local CF = {}
ns.Conflicts = CF

local function Loaded(name)
    local f = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
    return f and f(name) and true or false
end

-- Each check: key, does it overlap now, the message.
local CHECKS = {
    {
        key = "naowhReal",
        test = function(o)
            if o.realIcon == false then return false end
            local n = _G.NaowhForever
            local ur = n and n.UndermineReal
            if not (ur and type(ur.Enabled) == "function") then return false end
            local ok, on = pcall(ur.Enabled)
            return ok and on == true
        end,
        text = "NaowhForever's Undermine Real Reminder is on too: you get two blinking Reals. Switch one of them off.",
    },
    {
        key = "questie",
        test = function(o)
            if o.questLootDungeon == false and o.questLootWorld == false then return false end
            return Loaded("Questie")
        end,
        text = "Questie also shows quest objectives in enemy tooltips; the line \"Loot it for your quest\" adds to it.",
    },
}

-- The overlaps right now: list of { key, text }.
function CF:Find()
    local o, found = ns.db and ns.db.opts or {}, {}
    for _, c in ipairs(CHECKS) do
        local ok, hit = pcall(c.test, o)
        if ok and hit then found[#found + 1] = { key = c.key, text = L[c.text] } end
    end
    return found
end

-- For the options: one line per overlap, or nothing.
function CF:Text()
    local lines = {}
    for _, f in ipairs(self:Find()) do lines[#lines + 1] = "! " .. f.text end
    return table.concat(lines, "\n")
end

-- At login: a note in chat once per overlap (again only if it went away and came back).
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
    C_Timer.After(6, function()
        if not ns.db then return end
        local seen = ns.db.conflictsSeen or {}
        ns.db.conflictsSeen = seen
        local now = {}
        for _, f in ipairs(CF:Find()) do
            now[f.key] = true
            if not seen[f.key] then
                ns.Print(f.text .. " |cff9a9a9a(" .. L["Options > Loot icons"] .. ")|r")
            end
        end
        for key in pairs(seen) do if not now[key] then seen[key] = nil end end
        for key in pairs(now) do seen[key] = true end
    end)
end)
