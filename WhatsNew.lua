-- WhatsNew.lua: after an update, a small window at login with the latest changes,
-- short: what is new or changed and how to use it. Shown once per new version
-- (ns.db.seenVersion); /rolls news opens it again any time.
-- A fresh install shows nothing (there is nothing "new" yet).
local ADDON_NAME, ns = ...
local St, L = ns.St, ns.L

local format, max, min = string.format, math.max, math.min

local WN = {}
ns.WhatsNew = WN

local SHOW_MAX = 4   -- versions shown at most (the newest first)

-- Newest first. Keep each line short: what changed, and where / how to use it.
local NOTES = {
    { "1.6.14",
        en = {
            "Player stats: new columns Avg roll, Need wins, Greed wins and Win rate, from all your saved rolls. Click a column title to sort.",
            "Roll History: \"Your roll\" no longer covers the pick icon after a pass.",
            "Player stats: the Columns menu picks which columns are shown.",
            "Player stats: tick players and click Delete ticked to remove them from the history.",
            "\"Tooltip: compare\" works again: the hovered item is compared with what you wear.",
            "Roll history and loot history of a player: Ctrl + right-click on an item shows it in the preview window.",
        },
        de = {
            "Spielerstatistik: neue Spalten Ø Wurf, Bedarf-Siege, Gier-Siege und Gewinnquote, aus allen gespeicherten Würfen. Klick auf einen Spaltentitel sortiert.",
            "Würfel-Verlauf: \"Dein Wurf\" liegt nach einem Passen nicht mehr über dem Symbol.",
            "Spielerstatistik: im Menü Spalten wählst du, welche Spalten zu sehen sind.",
            "Spielerstatistik: Spieler anhaken und \"Angehakte löschen\" entfernt sie aus dem Verlauf.",
            "\"Tooltip: Vergleich\" geht wieder: das Item unter der Maus wird mit dem angelegten verglichen.",
            "Würfel-Verlauf und Loot-Verlauf eines Spielers: Strg + Rechtsklick auf ein Item zeigt es in der Vorschau.",
        } },
    { "1.6.13",
        en = {
            "Loot roll window: Ctrl + right-click on an item shows it in the preview window (dressing room).",
            "Fixed a chat error after shift-clicking items in the addon's windows: whispers and slash commands failed afterwards. With the chat closed, the link now appears in the chat window to shift-click there.",
        },
        de = {
            "Würfe-Fenster: Strg + Rechtsklick auf ein Item zeigt es in der Vorschau (Anprobe).",
            "Chat-Fehler nach Shift-Klick auf Items in den Addon-Fenstern behoben: danach schlugen Flüstern und Slash-Befehle fehl. Ist der Chat zu, erscheint der Link jetzt im Chatfenster zum Shift-Klicken.",
        } },
    { "1.6.12",
        en = {
            "Works without other addons: without EllesmereUI, buttons and edit boxes showed no text. Expressway is now used only when an addon has it, else the game font.",
            "Undermine Reals no longer need NaowhForever: boss names are learned in game when you kill the boss.",
        },
        de = {
            "Läuft ohne andere Addons: ohne EllesmereUI zeigten Buttons und Eingabefelder keinen Text. Expressway wird nur noch genutzt, wenn ein Addon es hat, sonst die Spielschrift.",
            "Undermine Reals brauchen NaowhForever nicht mehr: Boss-Namen werden im Spiel gelernt, wenn du den Boss tötest.",
        } },
    { "1.6.11",
        en = { "The older styles EllesmereUI, Naowh, Naowh Midnight and Dark are removed. Naowh Midnight becomes the new Midnight, the others the Nibbelz style." },
        de = { "Die älteren Stile EllesmereUI, Naowh, Naowh Midnight und Dunkel sind entfernt. Aus Naowh Midnight wird das neue Midnight, aus den anderen der Nibbelz-Stil." } },
    { "1.6.10",
        en = { "The quest loot feature (tooltip line and quest item icon) is removed. Options > Loot icons now only has the Undermine Real icon." },
        de = { "Die Quest-Beute-Funktion (Tooltip-Zeile und Quest-Item-Symbol) ist entfernt. Optionen > Loot-Symbole hat jetzt nur noch das Undermine-Real-Symbol." } },
    { "1.6.9",
        en = {
            "Six new window styles (Turquoise, Midnight, Frost, Arcane, Graphite, Gold) with round, soft or square corners and a lined or filled title bar: Options > General.",
            "Gold per hour is no longer opened from Nibbelz Loot (Shift + right-click, tooltip). Use /gph from Nibbelz Instance Farm.",
        },
        de = {
            "Sechs neue Fenster-Stile (Türkis, Midnight, Frost, Arkan, Graphit, Gold) mit runden, weichen oder eckigen Ecken und einer Kopfleiste mit Linie oder farbig: Optionen > Allgemein.",
            "Gold pro Stunde wird nicht mehr aus Nibbelz Loot geöffnet (Shift + Rechtsklick, Tooltip). Nutze /gph aus Nibbelz Instance Farm.",
        } },
    { "1.6.8",
        en = {
            "New: value alert. A sound and a small banner when something valuable drops or you loot it (AH value above a threshold, or epic). Set it up in Options > Value alert.",
        },
        de = {
            "Neu: Wert-Alarm. Ein Sound und ein kleines Banner, wenn etwas Wertvolles droppt oder du es lootest (AH-Wert über einer Grenze oder episch). Einstellen unter Optionen > Wert-Alarm.",
        } },
    { "1.6.7",
        en = {
            "Gold per hour has moved into its own addon, Nibbelz Instance Farm (with a new instance tracker). Install it to keep using it: on its first start it takes over your farm sessions and settings.",
        },
        de = {
            "Gold pro Stunde ist in ein eigenes Addon umgezogen: Nibbelz Instance Farm (mit neuem Instanz-Tracker). Installier es, um es weiter zu nutzen: beim ersten Start übernimmt es deine Farm-Sessions und Einstellungen.",
        } },
    { "1.6.6",
        en = {
            "The loot battle is removed. Alt-click on the minimap button now opens the Undermine Reals window.",
            "Options > Loot icons: no more sound option for finished quest items; bigger headings for Quest loot and Undermine Reals.",
            "Roll History: search an item to see how often you won it; your own roll in the list is marked \"Your roll\".",
        },
        de = {
            "Das Loot-Battle ist entfernt. Alt-Klick auf den Minimap-Button öffnet jetzt das Undermine-Reals-Fenster.",
            "Optionen > Loot-Symbole: keine Sound-Option mehr für fertige Quest-Items; größere Überschriften für Quest-Beute und Undermine-Reals.",
            "Roll History: Such ein Item, um zu sehen, wie oft du es gewonnen hast; dein eigener Wurf in der Liste ist mit \"Dein Wurf\" markiert.",
        } },
    { "1.6.5",
        en = { "Loot Rolls window: the second line shows your own roll (empty when you won), long item names no longer run into the winner." },
        de = { "Loot-Rolls-Fenster: Die zweite Zeile zeigt deinen eigenen Wurf (leer, wenn du gewonnen hast), lange Item-Namen laufen nicht mehr in den Gewinner." } },
    { "1.6.4",
        en = {
            "New: gold per hour (/goldhour or Shift + right-click on the minimap button). Start a session; it counts your loot and coins and shows vendor, AH and disenchant value, the most valuable item and a history of past sessions.",
            "Windows now show your character's first name in the title (surname: Options > General). Group stats is now called Player stats.",
            "Minimap tooltip: shortcuts in two columns; choose what it shows in Options > General.",
        },
        de = {
            "Neu: Gold pro Stunde (/goldhour oder Shift + Rechtsklick auf den Minimap-Button). Session starten: zählt Loot und Münzen, zeigt Händler-, AH- und Entzauberungswert, das wertvollste Item und einen Verlauf.",
            "Fenster zeigen jetzt den Vornamen deines Charakters im Titel (Nachname: Optionen > Allgemein). Group Stats heißt jetzt Player Stats.",
            "Minimap-Tooltip: Kürzel in zwei Spalten; was er zeigt, unter Optionen > Allgemein.",
        } },
    { "1.6.2",
        en = { "Options > General: Gold per dungeon sits next to the style, AH prices have their own row." },
        de = { "Optionen > Allgemein: Gold pro Dungeon steht neben dem Stil, AH-Preise haben eine eigene Zeile." } },
    { "1.6.1",
        en = { "Options: the category Others is gone. AH prices, window style and Gold per dungeon are now under General." },
        de = { "Optionen: Die Kategorie Sonstiges ist weg. AH-Preise, Fensterstil und Gold pro Dungeon stehen jetzt unter Allgemein." } },
    { "1.6.0",
        en = {
            "Classic style reworked to match the WoW Forever interface: game menu frame, red buttons with gold text, Blizzard check boxes and sliders. Pick it in Options > General > Style.",
            "New installs: on the first start you choose between the Nibbelz and the Classic style.",
            "New: loot battle history. Button in the loot battle window or Options > Loot battle. Click a battle for its result, right-click to delete it.",
            "Options: new category General on top. Roll history buttons (demo, delete) are now in the Roll History window; AH prices, style and Gold per dungeon are under General.",
            "Quest loot: when the last item of a quest is looted, a short hint shows (sound optional). No more icon for quests that are already done. Options > Loot icons.",
        },
        de = {
            "Neu: Loot-Battle-Verlauf. Button im Loot-Battle-Fenster oder unter Optionen > Loot Battle. Klick auf ein Battle zeigt das Ergebnis, Rechtsklick löscht es.",
            "Optionen: neue Kategorie Allgemein ganz oben. Die Roll-History-Buttons (Demo, Löschen) sind jetzt im Roll-History-Fenster, AH-Preise, Stil und Gold pro Dungeon unter Allgemein.",
            "Quest-Beute: Ist das letzte Item einer Quest gelootet, erscheint ein kurzer Hinweis (Sound optional). Für erledigte Quests kommt kein Symbol mehr. Optionen > Loot-Symbole.",
            "Classic-Stil an die WoW-Forever-Oberfläche angepasst: Spielmenü-Rahmen, rote Buttons mit goldener Schrift, Blizzard-Checkboxen und -Schieberegler. Auswahl unter Optionen > Allgemein > Stil.",
            "Neuinstallation: Beim ersten Start wählst du zwischen Nibbelz- und Classic-Stil.",
        } },
    { "1.5.1",
        en = { "Quest item icon: only for quests in your own quest log (no longer your group members' quests), and without the green background." },
        de = { "Quest-Item-Symbol: nur noch für Quests in deinem eigenen Questlog (nicht mehr die der Gruppenmitglieder) und ohne grünen Hintergrund." } },
    { "1.5.0",
        en = {
            "New: this window. After an update it shows what changed. Open it again with /rolls news.",
            "Don't want it? Tick \"Don't show the changelog any more\" below.",
        },
        de = {
            "Neu: dieses Fenster. Nach einem Update zeigt es, was sich geändert hat. Wieder öffnen mit /rolls news.",
            "Nicht gewünscht? Unten \"Changelog nicht mehr anzeigen\" ankreuzen.",
        } },
    { "1.4.9",
        en = { "Uses less CPU: quest enemies are checked only once, events are only listened to while needed." },
        de = { "Braucht weniger CPU: Quest-Gegner werden nur einmal geprüft, Events nur abgehört, solange nötig." } },
    { "1.4.8",
        en = { "The quest item icon and the Undermine Real reminder now look the same." },
        de = { "Das Quest-Item-Symbol und die Undermine-Real-Erinnerung sehen jetzt gleich aus." } },
    { "1.4.7",
        en = { "Real reminder also for Blackmaw Hold and Shaper's Terrace. Bosses that give you a Real are learned automatically." },
        de = { "Real-Erinnerung auch für Blackmaw Hold und Shaper's Terrace. Bosse, die dir einen Real geben, lernt das Addon automatisch." } },
    { "1.4.6",
        en = {
            "Options: Quest loot and Undermine Reals are now one category, \"Loot icons\". The version is shown top right.",
            "/reals test shows the Real reminder, /reals debug prints boss kills in chat.",
        },
        de = {
            "Optionen: Quest-Beute und Undermine-Reals sind jetzt eine Kategorie, \"Loot-Symbole\". Oben rechts steht die Version.",
            "/reals test zeigt die Real-Erinnerung, /reals debug schreibt Bosskills in den Chat.",
        } },
    { "1.4.5",
        en = { "New: Undermine Real reminder. After the day's first kill of a Real boss, a blinking Real shows until you loot it. Right-click hides it. Settings: Options > Loot icons." },
        de = { "Neu: Undermine-Real-Erinnerung. Nach dem ersten Kill eines Real-Bosses am Tag blinkt ein Real, bis du lootest. Rechtsklick blendet ihn aus. Einstellungen: Optionen > Loot-Symbole." } },
    { "1.4.4",
        en = { "Undermine Reals window: the dungeon you are in opens by itself." },
        de = { "Undermine-Reals-Fenster: Der Dungeon, in dem du bist, klappt von selbst auf." } },
    { "1.4.3",
        en = { "\"Gold per dungeon in chat\" is a dropdown: all dungeons with the total, or one dungeon. Options > Roll history." },
        de = { "\"Gold pro Dungeon im Chat\" ist ein Dropdown: alle Dungeons mit Gesamt oder ein Dungeon. Optionen > Roll History." } },
    { "1.4.2",
        en = { "Undermine Reals window: search for a dungeon or boss, dungeons fold. Options: categories fold with a click, new category \"Windows\"." },
        de = { "Undermine-Reals-Fenster: Suche nach Dungeon oder Boss, Dungeons klappen zu. Optionen: Kategorien per Klick einklappbar, neue Kategorie \"Fenster\"." } },
    { "1.4.1",
        en = { "Quest item icon: after you kill an enemy that drops a quest item you need, its icon pops up. Options > Loot icons." },
        de = { "Quest-Item-Symbol: Nach dem Kill eines Gegners mit einem benötigten Quest-Item erscheint dessen Symbol. Optionen > Loot-Symbole." } },
    { "1.4.0",
        en = {
            "Enemies that drop an item your quest needs get a line in their tooltip.",
            "New window /reals: which bosses already gave you today's Tarnished Undermine Reals.",
        },
        de = {
            "Gegner, die ein Item für deine Quest droppen, bekommen eine Zeile im Tooltip.",
            "Neues Fenster /reals: welche Bosse dir heute schon Tarnished Undermine Reals gegeben haben.",
        } },
}

-------------------------------------------------------------------------------
--  Versions
-------------------------------------------------------------------------------
local function Parts(v)
    local a, b, c = tostring(v or ""):match("^(%d+)%.?(%d*)%.?(%d*)")
    return tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0
end

-- true when version a is newer than b.
local function Newer(a, b)
    local a1, a2, a3 = Parts(a)
    local b1, b2, b3 = Parts(b)
    if a1 ~= b1 then return a1 > b1 end
    if a2 ~= b2 then return a2 > b2 end
    return a3 > b3
end

local function Current()
    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    return getMeta and getMeta(ADDON_NAME, "Version") or NOTES[1][1]
end

-- The notes since version `since` (all when nil), newest first, at most SHOW_MAX.
local function Since(since)
    local list = {}
    for _, n in ipairs(NOTES) do
        if not since or Newer(n[1], since) then list[#list + 1] = n end
        if #list >= SHOW_MAX then break end
    end
    return list
end

-------------------------------------------------------------------------------
--  Window
-------------------------------------------------------------------------------
local frame, scroll, content, text

local function Build()
    frame = St.Window("NibbelzLootWhatsNewFrame", 440, 360, L["What's new"], "whatsnew")
    frame:Place({ "CENTER", UIParent, "CENTER", 0, 80 })
    frame:SetFrameStrata("DIALOG")
    frame:Hide()
    tinsert(UISpecialFrames, "NibbelzLootWhatsNewFrame")

    local logo = frame.bar:CreateTexture(nil, "OVERLAY")
    logo:SetSize(16, 16)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture("Interface\\Icons\\INV_Misc_Coin_01")
    logo:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    frame.title:ClearAllPoints()
    frame.title:SetPoint("LEFT", logo, "RIGHT", 6, 0)

    -- The notes scroll (mouse wheel) when they are longer than the window.
    scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", 14, -38)
    scroll:SetPoint("BOTTOMRIGHT", -14, 72)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(412, 10)
    scroll:SetScrollChild(content)
    text = St.Text(content, 12)
    text:SetPoint("TOPLEFT")
    text:SetWidth(408)
    text:SetJustifyH("LEFT")
    text:SetJustifyV("TOP")
    text:SetWordWrap(true)
    text:SetSpacing(3)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange()
        self:SetVerticalScroll(max(0, min(range, self:GetVerticalScroll() - delta * 30)))
    end)

    local ok = St.Button(frame, L["Got it"], 110, 24, function() frame:Hide() end)
    ok:SetPoint("BOTTOMRIGHT", -12, 12)
    local opts = St.Button(frame, L["Options"], 110, 24, function()
        frame:Hide()
        ns.Options:Open()
    end)
    opts:SetPoint("RIGHT", ok, "LEFT", -8, 0)
    -- Switch the popup off for good (it can still be opened with /rolls news).
    frame.off = St.Checkbox(frame, L["Don't show the changelog any more"], function(on)
        ns.db.opts.whatsNewOff = on or nil
    end)
    frame.off:SetPoint("BOTTOMLEFT", 12, 42)
    frame.off:SetWidth(300)
    local hint = St.Text(frame, 10)
    hint:SetPoint("BOTTOMLEFT", 14, 19)
    hint:SetText(L["Again any time: /rolls news"])
    hint:SetTextColor(1, 1, 1, 0.4)
end

-- all: show the latest notes even without an update (/rolls news).
function WN:Show(all)
    local notes = Since((not all) and ns.db.seenVersion or nil)
    if #notes == 0 then notes = Since(nil) end
    if not frame then Build() end
    local r, g, b = St.Accent()
    local accent = format("|cff%02x%02x%02x", r * 255, g * 255, b * 255)
    local lines = {}
    for i, n in ipairs(notes) do
        if i > 1 then lines[#lines + 1] = " " end
        lines[#lines + 1] = accent .. "v" .. n[1] .. "|r"
        for _, line in ipairs(ns.IS_DE and n.de or n.en) do
            lines[#lines + 1] = "|cffd0d0d0-|r " .. line
        end
    end
    text:SetText(table.concat(lines, "\n"))
    content:SetHeight(text:GetStringHeight() + 6)
    scroll:SetVerticalScroll(0)
    frame.off:SetChecked(ns.db.opts.whatsNewOff == true)
    frame.title:SetText(St.BrandTitle(format(L["What's new in v%s"], Current())))
    frame:Show()
    frame:Raise()
end

-------------------------------------------------------------------------------
--  At login: once per new version
-------------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
    if not ns.db then return end
    local db, cur = ns.db, Current()
    local seen = db.seenVersion
    -- Switched off in the popup: just note the version, show nothing.
    if db.opts.whatsNewOff then
        db.seenVersion = cur
        return
    end
    if not seen then
        -- No version noted yet: an update from before this window existed if there
        -- is already data, else a fresh install (nothing to show).
        local used = (#(db.rolls or {}) > 0) or (#(db.visits or {}) > 0)
        db.seenVersion = cur
        if used then
            C_Timer.After(4, function() WN:Show(true) end)
        end
        return
    end
    if Newer(cur, seen) then
        C_Timer.After(4, function()
            WN:Show()
            db.seenVersion = cur
        end)
    end
end)
