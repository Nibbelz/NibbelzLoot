-- Style.lua: the window styles and the widgets every window is built from.
--
-- Styles (chosen in the options, applied at the next UI reload):
--   turquoise, nbzmidnight, frost, arcane, graphite, gold
--              the new Nibbelz design: neutral panels, white text, the accent on
--              edges, tints and the filled main button; corners round / soft / square
--              (opts.corners) and a title bar with a line or filled (opts.header)
--   nibbelz    the Nibbelz style: flat and square, darkened title bar, turquoise line
--   classic    Blizzard: dialog frame, gold titles, the red panel buttons
--   ellesmere  EllesmereUI: warm near-black panels, 1px white-alpha lines, its accent colour
--   naowh      NaowhForever: graphite panels, blue accent
--   midnight   NaowhForever's midnight: deep blue panels, soft blue accent
--   dark       ElvUI-like: flat black, black 1px borders, outlined font, class colour accent
local ADDON, ns = ...
local St = {}
ns.St = St

local floor, max, min, format = math.floor, math.max, math.min, string.format

local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\media\\"
local CORNER, RING, SHADOW = MEDIA .. "corner", MEDIA .. "ring", MEDIA .. "shadow"
local WHITE = "Interface\\Buttons\\WHITE8X8"

-- The six colour sets of the new design (see _design/nibbelz-design.html).
local function New(key, label, panel, inset, bar, acc, acc2, line)
    return { key = key, label = label, new = true, titleBar = true, closeX = true,
        button = "filled", check = "toggle", font = "expressway",
        panel = { panel[1], panel[2], panel[3], 0.97 }, inset = { inset[1], inset[2], inset[3], 0.9 },
        btn = { 1, 1, 1, 0.06 }, bar = bar, line = { line[1], line[2], line[3] }, lineMul = line[4] * 10,
        accent = acc, accentText = acc2, section = { acc2[1], acc2[2], acc2[3], 1 } }
end

St.THEMES = {
    New("turquoise", "Turquoise", { 0.071, 0.071, 0.071 }, { 0.110, 0.110, 0.110 }, { 0.039, 0.039, 0.039 },
        { 0.047, 0.824, 0.624 }, { 0.047, 0.824, 0.624 }, { 1, 1, 1, 0.14 }),
    New("nbzmidnight", "Midnight", { 0.043, 0.063, 0.125 }, { 0.078, 0.110, 0.196 }, { 0.024, 0.039, 0.078 },
        { 0.310, 0.553, 1 }, { 0.553, 0.706, 1 }, { 0.749, 0.820, 1, 0.16 }),
    New("frost", "Frost", { 0.055, 0.075, 0.086 }, { 0.090, 0.125, 0.149 }, { 0.031, 0.043, 0.051 },
        { 0.373, 0.831, 1 }, { 0.561, 0.890, 1 }, { 0.702, 0.902, 1, 0.15 }),
    New("arcane", "Arcane", { 0.071, 0.059, 0.094 }, { 0.110, 0.090, 0.149 }, { 0.039, 0.031, 0.055 },
        { 0.690, 0.486, 1 }, { 0.788, 0.643, 1 }, { 0.851, 0.749, 1, 0.15 }),
    New("graphite", "Graphite", { 0.094, 0.094, 0.102 }, { 0.137, 0.137, 0.149 }, { 0.059, 0.059, 0.063 },
        { 0.902, 0.902, 0.902 }, { 1, 1, 1 }, { 1, 1, 1, 0.16 }),
    New("gold", "Gold", { 0.071, 0.067, 0.063 }, { 0.114, 0.106, 0.094 }, { 0.039, 0.035, 0.031 },
        { 0.910, 0.722, 0.290 }, { 0.949, 0.800, 0.451 }, { 1, 0.949, 0.851, 0.15 }),
    -- The look of Nibbelz Debuff Gradiant: neutral #111 panels, a darkened title bar
    -- with a thin turquoise line, "NIBBELZ" + title, flat buttons with a turquoise
    -- hover edge, switches instead of boxes, Expressway font.
    { key = "nibbelz", label = "Nibbelz style", titleBar = true, closeX = true, button = "flat", check = "toggle",
      panel = { 0.067, 0.067, 0.067, 0.97 }, inset = { 0, 0, 0, 0.3 }, btn = { 1, 1, 1, 0.06 },
      line = { 1, 1, 1 }, lineMul = 1, accent = { 0.047, 0.824, 0.624 }, font = "expressway",
      section = { 0.047, 0.824, 0.624, 1 } },
    -- The WoW Forever UI: the game menu's dialog frame (dark, metal corners), the red
    -- buttons with gold text, gold headers with a bronze line, Blizzard check boxes.
    { key = "classic", label = "Classic", frame = "blizzard", button = "blizzard", check = "blizzard",
      panel = { 0.03, 0.025, 0.02, 0.94 }, inset = { 0, 0, 0, 0.4 }, btn = { 0.2, 0.04, 0.02, 0.9 },
      line = { 0.72, 0.56, 0.3 }, lineMul = 3, accent = { 1, 0.82, 0 }, title = { 1, 0.82, 0 },
      section = { 1, 0.82, 0, 1 } },
    -- Older styles, still selectable.
    { key = "ellesmere", label = "EllesmereUI", old = true,
      panel = { 0.069, 0.058, 0.047, 0.97 }, inset = { 0.103, 0.095, 0.088, 0.55 }, btn = { 0.089, 0.080, 0.072, 0.60 },
      line = { 1, 1, 1 }, lineMul = 1, accent = "eui", font = "eui" },
    { key = "naowh", label = "Naowh", old = true,
      panel = { 0.098, 0.106, 0.114, 0.97 }, inset = { 0.118, 0.125, 0.133, 0.9 }, btn = { 0.15, 0.16, 0.17, 0.9 },
      line = { 1, 1, 1 }, lineMul = 0.9, accent = { 0, 0.569, 0.929 } },
    { key = "midnight", label = "Naowh Midnight", old = true,
      panel = { 0.043, 0.063, 0.125, 0.97 }, inset = { 0.082, 0.11, 0.188, 0.9 }, btn = { 0.1, 0.13, 0.22, 0.9 },
      line = { 0.6, 0.7, 1 }, lineMul = 1.2, accent = { 0.357, 0.549, 1 } },
    { key = "dark", label = "Dark", old = true,
      panel = { 0.04, 0.04, 0.04, 0.93 }, inset = { 0.08, 0.08, 0.08, 0.85 }, btn = { 0.1, 0.1, 0.1, 0.95 },
      line = { 0, 0, 0 }, lineMul = 10, accent = "class", outline = "OUTLINE" },
}
local THEME_BY_KEY = {}
for _, t in ipairs(St.THEMES) do THEME_BY_KEY[t.key] = t end
St.THEME_BY_KEY = THEME_BY_KEY

-- Corner shapes and title bars of the new design (opts.corners, opts.header).
St.CORNERS = { { key = "round", label = "Round", k = 1 }, { key = "soft", label = "Soft", k = 0.5 }, { key = "square", label = "Square", k = 0 } }
St.HEADERS = { { key = "line", label = "Line" }, { key = "filled", label = "Filled" } }

local theme = THEME_BY_KEY.nibbelz
St.theme = theme
St.radius = 0          -- corner factor: 1 round, 0.5 soft, 0 square (new styles only)
St.filled = false      -- title bar filled with the accent (new styles only)
St.PANEL, St.INSET, St.BTN = theme.panel, theme.inset, theme.btn
St.BORDER_A = 0.10
St.DIM = 0.53
St.SECTION = 0.41

-- Accent colour and font, worked out once (not on every repaint).
local accent = { 0.05, 0.82, 0.62 }
local fontPath = STANDARD_TEXT_FONT

function St.RefreshAccent()
    local a = theme.accent
    if a == "eui" then
        local eui = _G.EllesmereUI
        if eui and eui.GetAccentColor then
            local ok, r, g, b = pcall(eui.GetAccentColor)
            if ok and type(r) == "number" then accent = { r, g, b } return end
        end
        accent = { 0.05, 0.82, 0.62 }
    elseif a == "class" then
        local _, class = UnitClass("player")
        local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        accent = c and { c.r, c.g, c.b } or { 0.9, 0.9, 0.9 }
    else
        accent = a
    end
end

-- corners / header only count for the new styles (opts.corners, opts.header).
function St.ApplyTheme(key, corners, header)
    theme = THEME_BY_KEY[key] or THEME_BY_KEY.nibbelz
    St.theme = theme
    St.PANEL, St.INSET, St.BTN = theme.panel, theme.inset, theme.btn
    St.radius, St.filled = 0, false
    if theme.new then
        St.radius = 1
        for _, c in ipairs(St.CORNERS) do
            if c.key == corners then St.radius = c.k end
        end
        St.filled = header == "filled"
    end
    fontPath = STANDARD_TEXT_FONT
    if theme.font == "eui" then
        local eui = _G.EllesmereUI
        if eui and eui.GetFontPath then
            local ok, path = pcall(eui.GetFontPath)
            if ok and type(path) == "string" and path ~= "" then fontPath = path end
        end
    elseif theme.font == "expressway" then
        -- EllesmereUI's Expressway; St.Text falls back to the game font if it's missing.
        local eui = _G.EllesmereUI
        fontPath = (eui and eui.EXPRESSWAY) or "Interface\\AddOns\\EllesmereUI\\media\\fonts\\Expressway.TTF"
    end
    St.RefreshAccent()
end

function St.AccentHex()
    return format("|cff%02x%02x%02x", floor(accent[1] * 255 + 0.5), floor(accent[2] * 255 + 0.5), floor(accent[3] * 255 + 0.5))
end

function St.Accent()
    return accent[1], accent[2], accent[3]
end

-- Accent for text (a lighter shade in some of the new styles, easier to read).
function St.AccentText()
    local c = theme.accentText or accent
    return c[1], c[2], c[3]
end

function St.AccentTextHex()
    local r, g, b = St.AccentText()
    return format("|cff%02x%02x%02x", floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5))
end

-- Near-black text on the accent (filled buttons, filled title bar).
St.DARK = { 0.04, 0.04, 0.05 }

-- Text colour for things on the title bar: dark on a filled bar, else white.
function St.OnBar(a)
    if St.filled then return St.DARK[1], St.DARK[2], St.DARK[3], min(1, (a or 1) + 0.3) end
    return 1, 1, 1, a or 1
end

-- "Nibbelz <Addon>  <sub>" for the options / what's new title bars
-- (the addon name from its folder: NibbelzInstanceFarm -> "Instance Farm").
local BRAND = ADDON:gsub("^Nibbelz", ""):gsub("(%l)(%u)", "%1 %2")
function St.BrandTitle(sub)
    if St.filled then return "Nibbelz " .. BRAND .. "  " .. sub end
    return "|cffffd100Nibbelz|r " .. BRAND .. "  |cff9a9a9a" .. sub .. "|r"
end

function St.FontPath()
    return fontPath
end

-- The style's line colour at a given strength (white-alpha, gold, black...).
function St.Line(a)
    local c = theme.line
    return c[1], c[2], c[3], min(1, (a or St.BORDER_A) * theme.lineMul)
end

function St.SectionColor()
    local c = theme.section
    if c then return c[1], c[2], c[3], c[4] end
    return 1, 1, 1, St.SECTION
end

local function Pixel(region, w, h)
    if PixelUtil then
        if w then PixelUtil.SetWidth(region, w) end
        if h then PixelUtil.SetHeight(region, h) end
    else
        if w then region:SetWidth(w) end
        if h then region:SetHeight(h) end
    end
end

-------------------------------------------------------------------------------
--  Rounded shapes (new styles). One white quarter-circle image (media\corner.tga)
--  or quarter ring (ring.tga), flipped into the four corners by texcoords, plus
--  white strips; all tinted with :SetColor(r, g, b, a). The radius is scaled by
--  the corner option (St.radius); at 0 they are plain rectangles.
-------------------------------------------------------------------------------
local FLIP = { { "TOPLEFT", 0, 1, 0, 1 }, { "TOPRIGHT", 1, 0, 0, 1 }, { "BOTTOMLEFT", 0, 1, 1, 0 }, { "BOTTOMRIGHT", 1, 0, 1, 0 } }

local function Shape(f, layer, sub)
    local o = { tex = {} }
    function o.T(file)
        local t = f:CreateTexture(nil, layer, nil, sub)
        t:SetTexture(file)
        if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false); t:SetTexelSnappingBias(0) end
        o.tex[#o.tex + 1] = t
        return t
    end
    function o:SetColor(r, g, b, a)
        for _, t in ipairs(self.tex) do t:SetVertexColor(r, g, b, a or 1) end
    end
    function o:SetShown(on)
        for _, t in ipairs(self.tex) do t:SetShown(on) end
    end
    return o
end

-- A radius never more than half the frame's height or width (sizes are set first).
local function Clamp(f, r)
    local w, h = f:GetWidth(), f:GetHeight()
    if h and h > 0 then r = min(r, floor(h / 2)) end
    if w and w > 0 then r = min(r, floor(w / 2)) end
    return r
end

-- Rounded fill over the whole frame. squareBottom: only the top corners round
-- (a filled title bar).
function St.RoundFill(f, r, layer, sub, squareBottom)
    r = floor(r * St.radius + 0.5)
    r = Clamp(f, r)
    local o = Shape(f, layer or "BACKGROUND", sub or 0)
    if r <= 0 then
        o.T(WHITE):SetAllPoints()
        return o
    end
    for _, c in ipairs(FLIP) do
        local square = squareBottom and c[1]:find("BOTTOM")
        local t = o.T(square and WHITE or CORNER)
        t:SetSize(r, r)
        t:SetPoint(c[1])
        if not square then t:SetTexCoord(c[2], c[3], c[4], c[5]) end
    end
    local mid = o.T(WHITE); mid:SetPoint("TOPLEFT", r, 0); mid:SetPoint("BOTTOMRIGHT", -r, 0)
    local l = o.T(WHITE); l:SetPoint("TOPLEFT", 0, -r); l:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", r, r)
    local rt = o.T(WHITE); rt:SetPoint("TOPRIGHT", 0, -r); rt:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", -r, r)
    return o
end

-- Rounded 1px edge around the whole frame.
function St.RoundEdge(f, r)
    r = floor(r * St.radius + 0.5)
    r = Clamp(f, r)
    local o = Shape(f, "BORDER", 7)
    for _, c in ipairs(FLIP) do
        if r > 0 then
            local t = o.T(RING)
            t:SetSize(r, r)
            t:SetPoint(c[1])
            t:SetTexCoord(c[2], c[3], c[4], c[5])
        end
    end
    local top = o.T(WHITE); top:SetPoint("TOPLEFT", r, 0); top:SetPoint("TOPRIGHT", -r, 0); Pixel(top, nil, 1)
    local bot = o.T(WHITE); bot:SetPoint("BOTTOMLEFT", r, 0); bot:SetPoint("BOTTOMRIGHT", -r, 0); Pixel(bot, nil, 1)
    local lft = o.T(WHITE); lft:SetPoint("TOPLEFT", 0, -r); lft:SetPoint("BOTTOMLEFT", 0, r); Pixel(lft, 1, nil)
    local rgt = o.T(WHITE); rgt:SetPoint("TOPRIGHT", 0, -r); rgt:SetPoint("BOTTOMRIGHT", 0, r); Pixel(rgt, 1, nil)
    return o
end

-- Soft shadow around a frame (drawn outside it), so windows stand off bright spells.
function St.Shadow(f, size, a)
    local inset = 6
    local o = Shape(f, "BACKGROUND", -8)
    local c = {}
    for i, fl in ipairs(FLIP) do
        local t = o.T(SHADOW)
        t:SetSize(size, size)
        local sx = (fl[1]:find("LEFT") and 1 or -1) * inset
        local sy = (fl[1]:find("TOP") and -1 or 1) * inset
        local opposite = (fl[1]:find("TOP") and "BOTTOM" or "TOP") .. (fl[1]:find("LEFT") and "RIGHT" or "LEFT")
        t:SetPoint(opposite, f, fl[1], sx, sy)
        t:SetTexCoord(fl[2], fl[3], fl[4], fl[5])
        c[i] = t
    end
    local e = 63 / 64
    local top = o.T(SHADOW); top:SetPoint("TOPLEFT", c[1], "TOPRIGHT"); top:SetPoint("BOTTOMRIGHT", c[2], "BOTTOMLEFT"); top:SetTexCoord(e, 1, 0, 1)
    local bot = o.T(SHADOW); bot:SetPoint("TOPLEFT", c[3], "TOPRIGHT"); bot:SetPoint("BOTTOMRIGHT", c[4], "BOTTOMLEFT"); bot:SetTexCoord(e, 1, 1, 0)
    local lft = o.T(SHADOW); lft:SetPoint("TOPLEFT", c[1], "BOTTOMLEFT"); lft:SetPoint("BOTTOMRIGHT", c[3], "TOPRIGHT"); lft:SetTexCoord(0, 1, e, 1)
    local rgt = o.T(SHADOW); rgt:SetPoint("TOPLEFT", c[2], "BOTTOMLEFT"); rgt:SetPoint("BOTTOMRIGHT", c[4], "TOPRIGHT"); rgt:SetTexCoord(1, 0, e, 1)
    o:SetColor(0, 0, 0, a or 0.6)
    return o
end

-- Horizontal gradient on a texture (old and new SetGradient).
local function Grad(t, r, g, b, a1, a2)
    t:SetTexture(WHITE)
    t:SetVertexColor(1, 1, 1, 1)
    if CreateColor and pcall(t.SetGradient, t, "HORIZONTAL", CreateColor(r, g, b, a1), CreateColor(r, g, b, a2)) then return end
    if t.SetGradientAlpha then
        t:SetGradientAlpha("HORIZONTAL", r, g, b, a1, r, g, b, a2)
    else
        t:SetColorTexture(r, g, b, a1)
    end
end

-- A panel background for small frames (prompts, menus): rounded in the new
-- styles, else a flat fill with a 1px border. Sets frame:SetBorderColor.
function St.Panel(frame, a, edgeA)
    local p = St.PANEL
    if theme.new then
        local fill = St.RoundFill(frame, 8)
        fill:SetColor(p[1], p[2], p[3], a or p[4])
        local edge = St.RoundEdge(frame, 8)
        edge:SetColor(St.Line(0.1))
        frame.SetBorderColor = function(_, r, g, b, al) edge:SetColor(r, g, b, al) end
        return fill
    end
    local bg = St.Fill(frame, { p[1], p[2], p[3], a or p[4] })
    bg:SetAllPoints()
    St.Border(frame, edgeA or 0.25)
    return bg
end

function St.Text(parent, size, justify, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    local flags = theme.outline or ""
    if not fs:SetFont(fontPath, size or 11, flags) then
        fs:SetFont(STANDARD_TEXT_FONT, size or 11, flags)
    end
    fs:SetShadowColor(0, 0, 0, theme.outline and 0 or 0.9)
    fs:SetShadowOffset(1, -1)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetJustifyV("MIDDLE")
    fs:SetWordWrap(false)
    fs:SetTextColor(1, 1, 1, 1)
    return fs
end

function St.Fill(parent, color, layer, sub)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
    t:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    return t
end

-- 1px border made of four textures; :SetBorderColor(r, g, b, a) recolours it.
function St.Border(frame, a, r, g, b)
    local edges = {}
    local lr, lg, lb, la = St.Line(a)
    if r then lr, lg, lb, la = r, g, b, a or St.BORDER_A end
    local function Edge()
        local t = frame:CreateTexture(nil, "BORDER", nil, 7)
        t:SetColorTexture(lr, lg, lb, la)
        if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false); t:SetTexelSnappingBias(0) end
        edges[#edges + 1] = t
        return t
    end
    local top, bottom, left, right = Edge(), Edge(), Edge(), Edge()
    top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); Pixel(top, nil, 1)
    bottom:SetPoint("BOTTOMLEFT"); bottom:SetPoint("BOTTOMRIGHT"); Pixel(bottom, nil, 1)
    left:SetPoint("TOPLEFT"); left:SetPoint("BOTTOMLEFT"); Pixel(left, 1, nil)
    right:SetPoint("TOPRIGHT"); right:SetPoint("BOTTOMRIGHT"); Pixel(right, 1, nil)
    frame.SetBorderColor = function(_, nr, ng, nb, na)
        for _, t in ipairs(edges) do t:SetColorTexture(nr, ng, nb, na) end
    end
    return edges
end

local BLIZZ_EDGE = 9   -- how far the Classic style's dialog edge reaches outside a window

-- Window titles: "<character>  <window>". First name only, or with the surname
-- when opts.titleSurname is on (Options > General).
St.windows = {}
function St.TitleText(title)
    local who = UnitName("player") or ""
    if ns.db and ns.db.opts.titleSurname then who = (ns.MyName and ns.MyName()) or who end
    if St.filled then return who .. "  " .. title end   -- dark text on the accent bar
    if theme.new then return who .. "  " .. St.AccentTextHex() .. title .. "|r" end
    if theme.titleBar then return who .. "  " .. St.AccentHex() .. title .. "|r" end
    if who ~= "" then return who .. "  |cffffffff" .. title .. "|r" end
    return title
end

-- After switching the option: new titles for every window that still shows its own.
function St.RefreshTitles()
    for _, f in ipairs(St.windows) do
        if f.title and f.title:GetText() == f.genTitle then
            f.genTitle = St.TitleText(f.baseTitle)
            f.title:SetText(f.genTitle)
        end
    end
end

-- A movable top-level window with title bar and close button.
function St.Window(name, w, h, title, posKey)
    local blizz = theme.frame == "blizzard"
    local classic = blizz and BackdropTemplateMixin
    local f = CreateFrame("Frame", name, UIParent, classic and "BackdropTemplate" or nil)
    f:SetSize(w, h)
    f:SetFrameStrata("MEDIUM")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    -- WoW Forever: the game menu's dialog frame (dark background, metal edge and corners).
    local dialog
    if blizz then
        local ok, border = pcall(CreateFrame, "Frame", nil, f, "DialogBorderDarkTemplate")
        if not ok or not border then ok, border = pcall(CreateFrame, "Frame", nil, f, "DialogBorderTemplate") end
        if ok and border then
            dialog = border
            -- The metal edge sits OUTSIDE the window, so title bar, buttons, search
            -- boxes and lists keep their places and never run into it.
            border:ClearAllPoints()
            border:SetPoint("TOPLEFT", f, "TOPLEFT", -BLIZZ_EDGE, BLIZZ_EDGE)
            border:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", BLIZZ_EDGE, -BLIZZ_EDGE)
            border:SetFrameLevel(max(0, f:GetFrameLevel() - 1))
            classic = false
            f.bg = St.Fill(f, St.PANEL)
            f.bg:SetAllPoints()
        end
    end
    if classic then
        -- Blizzard's own frame: tooltip border, dark parchment-less background.
        f:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        f:SetBackdropColor(St.PANEL[1], St.PANEL[2], St.PANEL[3], St.PANEL[4])
        f:SetBackdropBorderColor(0.8, 0.65, 0.3, 1)
    elseif theme.new then
        -- New design: rounded panel with a 1px edge in the style's line colour.
        f.bg = St.RoundFill(f, 8)
        f.bg:SetColor(St.PANEL[1], St.PANEL[2], St.PANEL[3], St.PANEL[4])
        f.edge = St.RoundEdge(f, 8)
        f.edge:SetColor(St.Line(0.1))
        f.SetBorderColor = function(_, r, g, b, a) f.edge:SetColor(r, g, b, a) end
    elseif not dialog then
        f.bg = St.Fill(f, St.PANEL)
        f.bg:SetAllPoints()
        St.Border(f, 0.12)
    end

    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT"); bar:SetPoint("TOPRIGHT"); bar:SetHeight(28)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function() f:StartMoving() end)
    bar:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        local point, _, relPoint, x, y = f:GetPoint()
        ns.db.pos[posKey] = { point, relPoint, x, y }
    end)
    f.bar = bar
    bar.isBar = true   -- widgets on it use dark colours when it is filled
    if theme.new and St.filled then
        -- Title bar filled with the accent (rounded top corners), dark text on it.
        local fill = St.RoundFill(bar, 8, "BACKGROUND", 2, true)
        fill:SetColor(St.Accent())
    elseif theme.new then
        -- A thin accent line under the title that fades out to the right.
        local line = bar:CreateTexture(nil, "ARTWORK")
        line:SetPoint("BOTTOMLEFT", 10, 0); line:SetPoint("BOTTOMRIGHT", -10, 0); Pixel(line, nil, 1)
        local r, g, b = St.Accent()
        Grad(line, r, g, b, 1, 0)
    elseif theme.titleBar then
        -- Darkened title bar with a thin accent line underneath (Nibbelz style).
        local shade = St.Fill(bar, { 0, 0, 0, 0.35 })
        shade:SetAllPoints()
        local r, g, b = St.Accent()
        local line = St.Fill(bar, { r, g, b, 0.9 }, "ARTWORK")
        line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT"); Pixel(line, nil, 1)
    elseif blizz then
        -- Gold title over a bronze line, like the quest tracker's headers.
        local lr, lg, lb = St.Line(0.2)
        local line = St.Fill(bar, { lr, lg, lb, 0.7 }, "BORDER")
        line:SetPoint("BOTTOMLEFT", 8, 0); line:SetPoint("BOTTOMRIGHT", -8, 0); Pixel(line, nil, 1)
    else
        local lr, lg, lb, la = St.Line(0.06)
        local line = St.Fill(bar, { lr, lg, lb, la }, "BORDER")
        line:SetPoint("BOTTOMLEFT", 1, 0); line:SetPoint("BOTTOMRIGHT", -1, 0); Pixel(line, nil, 1)
    end

    f.title = St.Text(bar, theme.titleBar and 14 or 13)
    f.title:SetPoint("LEFT", 10, 0)
    -- The window title carries the current character's name ("Nibbelz  Loot Rolls";
    -- with opts.titleSurname "Nibbelz Starcaller  Loot Rolls"); the addon's name
    -- stays on the options, the minimap button and so on.
    f.baseTitle = title
    f.genTitle = St.TitleText(title)
    f.title:SetText(f.genTitle)
    St.windows[#St.windows + 1] = f
    if theme.title then f.title:SetTextColor(theme.title[1], theme.title[2], theme.title[3]) end
    if St.filled then
        f.title:SetTextColor(St.OnBar())
        f.title:SetShadowOffset(0, 0)
    end
    -- The title never runs under the buttons and texts on the right of the title
    -- bar: it ends 8px before the leftmost of them (cut off with "...").
    local function FitTitle()
        local tl = f.title:GetLeft()
        local limit = bar:GetRight()
        if not tl or not limit then return end
        for _, c in ipairs({ bar:GetChildren() }) do
            local l = c:IsShown() and c:GetLeft()
            if l and l > tl and l < limit then limit = l end
        end
        for _, r in ipairs({ bar:GetRegions() }) do
            if r ~= f.title and r:GetObjectType() == "FontString" and r:IsShown() and (r:GetText() or "") ~= "" then
                local l = r:GetLeft()
                if l and l > tl and l < limit then limit = l end
            end
        end
        f.title:SetWordWrap(false)
        f.title:SetWidth(max(40, limit - tl - 8))
    end
    f:HookScript("OnShow", function() C_Timer.After(0, FitTitle) end)
    f:HookScript("OnSizeChanged", function() C_Timer.After(0, FitTitle) end)

    if blizz and UIPanelCloseButton then
        f.close = CreateFrame("Button", nil, bar, "UIPanelCloseButton")
        f.close:SetSize(24, 24)
        f.close:SetPoint("RIGHT", -4, -1)
    elseif theme.closeX then
        -- A plain "x" that turns red on hover.
        f.close = CreateFrame("Button", nil, bar)
        f.close:SetSize(28, 28)
        f.close:SetPoint("RIGHT")
        local x = St.Text(f.close, 16, "CENTER")
        x:SetPoint("CENTER")
        x:SetText("x")
        if St.filled then
            -- On the accent bar: dark x, full black on hover.
            x:SetShadowOffset(0, 0)
            x:SetTextColor(St.OnBar(0.45))
            f.close:SetScript("OnEnter", function() x:SetTextColor(0, 0, 0, 1) end)
            f.close:SetScript("OnLeave", function() x:SetTextColor(St.OnBar(0.45)) end)
        else
            x:SetTextColor(1, 1, 1, 0.6)
            f.close:SetScript("OnEnter", function() x:SetTextColor(1, 0.3, 0.3, 1) end)
            f.close:SetScript("OnLeave", function() x:SetTextColor(1, 1, 1, 0.6) end)
        end
    else
        f.close = St.CloseButton(bar)
        f.close:SetPoint("RIGHT", -6, 0)
    end
    f.close:SetScript("OnClick", function() f:Hide() end)

    f.Place = function(self, default)
        local p = ns.db.pos[posKey]
        self:ClearAllPoints()
        if type(p) == "table" and p[1] then
            self:SetPoint(p[1], UIParent, p[2], p[3], p[4])
        else
            self:SetPoint(unpack(default))
        end
    end
    f.posKey, f.defaultW, f.defaultH = posKey, w, h
    return f
end

-- Makes a St.Window resizable by dragging its bottom right corner. The size is saved
-- (ns.db.pos[posKey .. "Size"]); a double-click on the grip returns to the default
-- size. onDone(reset) runs when a drag ends or the size was reset. While dragging,
-- f.sizing is true (windows that set their own height leave it alone then).
function St.Resizable(f, minW, minH, maxW, maxH, onDone)
    local key = f.posKey .. "Size"
    f:SetResizable(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(minW, minH, maxW, maxH)
    elseif f.SetMinResize then
        f:SetMinResize(minW, minH)
        f:SetMaxResize(maxW, maxH)
    end
    local saved = ns.db.pos[key]
    if type(saved) == "table" and saved[1] then
        f:SetSize(max(minW, min(maxW, saved[1])), max(minH, min(maxH, saved[2])))
    end
    function f:UserHeight()
        local s = ns.db.pos[key]
        return type(s) == "table" and s[2] or nil
    end

    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -2, 2)
    grip:SetFrameLevel(f:GetFrameLevel() + 20)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    -- Children are created later and may sit above the grip: keep it on top.
    f:HookScript("OnShow", function() grip:SetFrameLevel(f:GetFrameLevel() + 20) end)
    grip:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" then return end
        f.sizing = true
        f:StartSizing("BOTTOMRIGHT")
    end)
    grip:SetScript("OnMouseUp", function()
        if not f.sizing then return end
        f:StopMovingOrSizing()
        f.sizing = false
        ns.db.pos[key] = { floor(f:GetWidth() + 0.5), floor(f:GetHeight() + 0.5) }
        local point, _, relPoint, x, y = f:GetPoint()
        ns.db.pos[f.posKey] = { point, relPoint, x, y }
        if onDone then onDone(false) end
    end)
    grip:SetScript("OnDoubleClick", function()
        ns.db.pos[key] = nil
        f:SetSize(f.defaultW, f.defaultH)
        if onDone then onDone(true) end
    end)
    grip:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(ns.L["Drag to resize"])
        GameTooltip:AddLine(ns.L["Double-click: default size"], 1, 1, 1)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.grip = grip
    return grip
end

function St.CloseButton(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(18, 18)
    local lines = {}
    for i = 1, 2 do
        local l = b:CreateLine(nil, "OVERLAY")
        l:SetThickness(1.5)
        l:SetColorTexture(1, 1, 1, 0.5)
        lines[i] = l
    end
    lines[1]:SetStartPoint("TOPLEFT", b, 5, -5); lines[1]:SetEndPoint("BOTTOMRIGHT", b, -5, 5)
    lines[2]:SetStartPoint("TOPRIGHT", b, -5, -5); lines[2]:SetEndPoint("BOTTOMLEFT", b, 5, 5)
    b:SetScript("OnEnter", function()
        local r, g, bb = St.Accent()
        for _, l in ipairs(lines) do l:SetColorTexture(r, g, bb, 1) end
    end)
    b:SetScript("OnLeave", function()
        for _, l in ipairs(lines) do l:SetColorTexture(1, 1, 1, 0.5) end
    end)
    return b
end

-- EllesmereUI button: dark fill, white-alpha border and text; active = accent fill, dark text.
-- Blizzard's red panel button (Classic style): up / down art, gold text, white on hover.
local function BlizzardButton(b)
    local coords = { 0, 0.625, 0, 0.6875 }
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.bg:SetTexture("Interface\\Buttons\\UI-Panel-Button-Up")
    b.bg:SetTexCoord(unpack(coords))
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetTexture("Interface\\Buttons\\UI-Panel-Button-Highlight")
    hl:SetTexCoord(unpack(coords))
    hl:SetBlendMode("ADD")
    b.SetBorderColor = function() end
    function b:Paint()
        local hover = self:IsMouseOver()
        if self.active then
            self.bg:SetTexture("Interface\\Buttons\\UI-Panel-Button-Down")
            self.text:SetTextColor(1, 1, 1, 1)
        else
            self.bg:SetTexture("Interface\\Buttons\\UI-Panel-Button-Up")
            if self.danger then
                self.text:SetTextColor(1, 0.4, 0.35, 1)
            elseif hover then
                self.text:SetTextColor(1, 1, 1, 1)
            else
                self.text:SetTextColor(1, 0.82, 0, 1)
            end
        end
        self.bg:SetTexCoord(unpack(coords))
    end
end

-- WoW Forever's own red button (UIPanelButtonTemplate: red with a bronze edge, gold
-- text, white on hover), like "Enter World" and the game menu. nil if the client has none.
-- Font objects for those buttons (normal gold, hover white, disabled grey), per
-- justification: a button keeps its font only through font objects.
local buttonFonts = {}
function St.ButtonFonts(b, justify)
    justify = justify or "CENTER"
    local set = buttonFonts[justify]
    if not set then
        set = {}
        for key, c in pairs({ n = { 1, 0.82, 0 }, h = { 1, 1, 1 }, d = { 0.5, 0.5, 0.5 } }) do
            local fo = CreateFont("NibbelzLootButtonFont" .. key .. justify)
            fo:SetFont(fontPath, 11, "")
            fo:SetTextColor(c[1], c[2], c[3])
            fo:SetShadowColor(0, 0, 0, 1)
            fo:SetShadowOffset(1, -1)
            fo:SetJustifyH(justify)
            set[key] = fo
        end
        buttonFonts[justify] = set
    end
    b:SetNormalFontObject(set.n)
    b:SetHighlightFontObject(set.h)
    b:SetDisabledFontObject(set.d)
end

local function ForeverButton(parent, label, w, h, onClick)
    local ok, b = pcall(CreateFrame, "Button", nil, parent, "UIPanelButtonTemplate")
    if not ok or not b then return nil end
    b:SetSize(w, h or 20)
    St.ButtonFonts(b)
    b:SetText(label)
    b.text = b:GetFontString()
    if not b.text then return nil end
    b.text:ClearAllPoints()
    b.text:SetPoint("CENTER", 0, 0)
    b.forever = true
    b.SetBorderColor = function() end
    b.active = false
    function b:Paint()
        -- Selected = pressed look; the template colours the text itself (gold / white).
        self:SetButtonState(self.active and "PUSHED" or "NORMAL", self.active)
        if self.danger then self.text:SetTextColor(1, 0.4, 0.35, 1) end
    end
    function b:SetActive(on)
        self.active = on and true or false
        self:Paint()
    end
    b:HookScript("OnEnter", function(self) if self.danger then self.text:SetTextColor(1, 0.55, 0.5, 1) end end)
    b:HookScript("OnLeave", function(self) self:Paint() end)
    if onClick then b:SetScript("OnClick", onClick) end
    b:Paint()
    return b
end

-- A button label never runs past the button's edge: a label that is too wide gets a
-- smaller font (down to 8), and below that it is cut off with "...". Runs again when
-- the text or the button's width changes. Dropdowns (b.noFit) size their text
-- themselves; the Blizzard buttons (Classic) keep their font and are only cut off.
local function FitLabel(b)
    local fs = b.text
    if not fs or b.noFit or b.fitting then return end
    local w = b:GetWidth()
    if not w or w <= 0 then return end
    b.fitting = true
    local avail = max(10, w - 10)
    fs:SetWordWrap(false)
    if not b.forever then
        local size = 11
        local _, _, flags = fs:GetFont()
        flags = flags or ""
        local function Set(s)
            if not fs:SetFont(fontPath, s, flags) then fs:SetFont(STANDARD_TEXT_FONT, s, flags) end
        end
        Set(size)
        fs:SetWidth(0)
        while size > 8 and (fs:GetStringWidth() or 0) > avail do
            size = size - 1
            Set(size)
        end
    end
    fs:SetWidth(avail)
    b.fitting = false
end

function St.Button(parent, label, w, h, onClick, template)
    if theme.button == "blizzard" and not template then
        local fb = ForeverButton(parent, label, w, h, onClick)
        if fb then
            fb:HookScript("OnSizeChanged", FitLabel)
            hooksecurefunc(fb, "SetText", function() FitLabel(fb) end)
            FitLabel(fb)
            return fb
        end
    end
    local b = CreateFrame("Button", nil, parent, template)
    b:SetSize(w, h or 20)
    b.text = St.Text(b, 11, "CENTER")
    b.text:SetPoint("CENTER", 0, 0)
    b.text:SetText(label)
    b:HookScript("OnSizeChanged", FitLabel)
    hooksecurefunc(b.text, "SetText", function() FitLabel(b) end)
    FitLabel(b)
    b.active = false
    function b:SetActive(on)
        self.active = on and true or false
        self:Paint()
    end
    if theme.button == "blizzard" then
        BlizzardButton(b)
        b:SetScript("OnEnter", b.Paint)
        b:SetScript("OnLeave", b.Paint)
        if onClick then b:SetScript("OnClick", onClick) end
        b:Paint()
        return b
    end
    if theme.button == "filled" then
        -- New design: rounded; faint white fill with a thin edge that turns accent on
        -- hover. The selected / main button is filled with the accent, dark text.
        local rad = floor(min(h or 20, 26) / 2 * 0.45 + 0.5)
        local onBar = St.filled and parent.isBar
        b.fill = St.RoundFill(b, rad)
        b.edge = St.RoundEdge(b, rad)
        b.SetBorderColor = function(_, r, g, bl, a) b.edge:SetColor(r, g, bl, a) end
        function b:Paint()
            local r, g, bl = St.Accent()
            local hover = self:IsMouseOver()
            if onBar then
                -- On a filled title bar: dark tint, dark edge and text; selected =
                -- filled dark with accent text.
                local d = St.DARK
                self.text:SetShadowOffset(0, 0)
                if self.active then
                    self.fill:SetColor(d[1], d[2], d[3], hover and 0.75 or 0.9)
                    self.edge:SetColor(d[1], d[2], d[3], 1)
                    self.text:SetTextColor(r, g, bl, 1)
                else
                    self.fill:SetColor(d[1], d[2], d[3], hover and 0.3 or 0.15)
                    self.edge:SetColor(d[1], d[2], d[3], hover and 0.8 or 0.4)
                    self.text:SetTextColor(d[1], d[2], d[3], 1)
                end
                return
            end
            if self.active then
                self.fill:SetColor(r, g, bl, hover and 0.85 or 1)
                self.edge:SetColor(r, g, bl, 1)
                self.text:SetTextColor(St.DARK[1], St.DARK[2], St.DARK[3], 1)
                self.text:SetShadowOffset(0, 0)
            else
                self.fill:SetColor(1, 1, 1, hover and 0.11 or 0.06)
                self.text:SetShadowOffset(1, -1)
                if self.danger then
                    self.edge:SetColor(0.95, 0.3, 0.28, hover and 0.8 or 0.45)
                    self.text:SetTextColor(1, 0.45, 0.42, 1)
                elseif hover then
                    self.edge:SetColor(r, g, bl, 0.9)
                    self.text:SetTextColor(1, 1, 1, 1)
                else
                    self.edge:SetColor(St.Line(0.1))
                    self.text:SetTextColor(1, 1, 1, 1)
                end
            end
        end
        b:SetScript("OnEnter", b.Paint)
        b:SetScript("OnLeave", b.Paint)
        if onClick then b:SetScript("OnClick", onClick) end
        b:Paint()
        return b
    end
    if theme.button == "flat" then
        -- Nibbelz style: faint white fill, thin white edge that turns accent on hover;
        -- the selected one gets an accent tint and a 2px accent underline (like its tabs).
        b.bg = St.Fill(b, St.BTN)
        b.bg:SetAllPoints()
        St.Border(b, 0.15)
        b.under = St.Fill(b, { 0, 0, 0, 0 }, "ARTWORK")
        b.under:SetPoint("BOTTOMLEFT"); b.under:SetPoint("BOTTOMRIGHT"); b.under:SetHeight(2)
        function b:Paint()
            local r, g, bl = St.Accent()
            local hover = self:IsMouseOver()
            if self.active then
                self.bg:SetColorTexture(r, g, bl, 0.16)
                self:SetBorderColor(r, g, bl, 0.8)
                self.under:SetColorTexture(r, g, bl, 1)
                self.text:SetTextColor(1, 1, 1, 1)
            else
                self.bg:SetColorTexture(1, 1, 1, hover and 0.09 or 0.06)
                self.under:SetColorTexture(0, 0, 0, 0)
                if self.danger then
                    self:SetBorderColor(0.95, 0.3, 0.28, hover and 0.8 or 0.4)
                    self.text:SetTextColor(1, 0.4, 0.35, 1)
                elseif hover then
                    self:SetBorderColor(r, g, bl, 0.8)
                    self.text:SetTextColor(1, 1, 1, 1)
                else
                    self:SetBorderColor(1, 1, 1, 0.15)
                    self.text:SetTextColor(1, 1, 1, 0.9)
                end
            end
        end
        b:SetScript("OnEnter", b.Paint)
        b:SetScript("OnLeave", b.Paint)
        if onClick then b:SetScript("OnClick", onClick) end
        b:Paint()
        return b
    end
    b.bg = St.Fill(b, St.BTN)
    b.bg:SetAllPoints()
    St.Border(b, 0.3)
    function b:Paint()
        local r, g, bl = St.Accent()
        if self.active then
            self.bg:SetColorTexture(r, g, bl, 0.9)
            self:SetBorderColor(r, g, bl, 1)
            self.text:SetTextColor(0.06, 0.05, 0.04, 1)
            self.text:SetShadowOffset(0, 0)
        else
            local hover = self:IsMouseOver()
            self.bg:SetColorTexture(St.BTN[1], St.BTN[2], St.BTN[3], hover and 0.65 or 0.6)
            if self.danger then
                self:SetBorderColor(0.95, 0.3, 0.28, hover and 0.6 or 0.35)
                self.text:SetTextColor(0.95, 0.35, 0.3, hover and 1 or 0.8)
            else
                self:SetBorderColor(St.Line(hover and 0.45 or 0.3))
                self.text:SetTextColor(1, 1, 1, hover and 0.85 or 0.6)
            end
            self.text:SetShadowOffset(1, -1)
        end
    end
    function b:SetActive(on)
        self.active = on and true or false
        self:Paint()
    end
    b:SetScript("OnEnter", b.Paint)
    b:SetScript("OnLeave", b.Paint)
    if onClick then b:SetScript("OnClick", onClick) end
    b:Paint()
    return b
end

-- Item icon with a 1px quality-coloured border.
function St.Icon(parent, size)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(size, size)
    local bg = St.Fill(f, { 0, 0, 0, 0.6 })
    bg:SetAllPoints()
    f.tex = f:CreateTexture(nil, "ARTWORK")
    f.tex:SetPoint("TOPLEFT", 1, -1)
    f.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    f.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    St.Border(f, 0.8)
    function f:SetItem(icon, quality)
        self.tex:SetTexture(icon or 134400)
        local r, g, b = ns.QualityColor(quality)
        self:SetBorderColor(r, g, b, 0.9)
    end
    return f
end

-- The roll-state icon (dice, coin, cross) on a texture.
local atlasOK = {}
function St.SetStateIcon(tex, state)
    local info = ns.StateInfo(state)
    if not info.atlas then
        tex:Hide()
        return
    end
    tex:Show()
    local ok = atlasOK[info.atlas]
    if ok == nil then
        ok = (C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(info.atlas)) and true or false
        atlasOK[info.atlas] = ok
    end
    if ok then
        tex:SetAtlas(info.atlas)
        tex:SetVertexColor(1, 1, 1)
    else
        tex:SetTexture(info.file)
        tex:SetTexCoord(0, 1, 0, 1)
    end
end

-- Inline icon markup for text.
function St.StateMarkup(state, size)
    local info = ns.StateInfo(state)
    size = size or 12
    if info.atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(info.atlas) and CreateAtlasMarkup then
        return CreateAtlasMarkup(info.atlas, size, size)
    end
    if info.file then return "|T" .. info.file .. ":" .. size .. ":" .. size .. "|t" end
    return ""
end

-- State pill: tinted background, coloured label (Need / Greed / Pass / waiting).
function St.Pill(parent, w, h)
    local p = CreateFrame("Frame", nil, parent)
    p:SetSize(w or 58, h or 16)
    if theme.new then
        -- New design: a fully rounded pill, tinted in the state's colour.
        local rad = (h or 16) / 2
        p.fill = St.RoundFill(p, rad, "ARTWORK")
        p.edge = St.RoundEdge(p, rad)
        p.text = St.Text(p, 10, "CENTER")
        p.text:SetPoint("CENTER", 0, 0)
        function p:SetState(state)
            local info = ns.StateInfo(state)
            local c = info.color
            self.fill:SetColor(c[1], c[2], c[3], info.key == "wait" and 0.08 or 0.18)
            self.edge:SetColor(c[1], c[2], c[3], info.key == "wait" and 0.15 or 0.4)
            self.text:SetText(info.label)
            self.text:SetTextColor(c[1], c[2], c[3], 1)
        end
        return p
    end
    p.bg = St.Fill(p, { 1, 1, 1, 0.1 }, "ARTWORK")
    p.bg:SetAllPoints()
    St.Border(p, 0.3)
    p.text = St.Text(p, 10, "CENTER")
    p.text:SetPoint("CENTER", 0, 0)
    if theme.check == "blizzard" then
        -- Classic: like the game's loot roll frame: the roll icon (dice, coin, cross)
        -- and the word in its colour, no coloured box.
        p.bg:Hide()
        p:SetBorderColor(0, 0, 0, 0)
        p.icon = p:CreateTexture(nil, "OVERLAY")
        p.icon:SetSize(14, 14)
        p.icon:SetPoint("LEFT", 2, 0)
        p.text:ClearAllPoints()
        p.text:SetPoint("LEFT", p.icon, "RIGHT", 3, 0)
        p.text:SetJustifyH("LEFT")
        p.text:SetFont(fontPath, 11, "")
        function p:SetState(state)
            local info = ns.StateInfo(state)
            local c = info.color
            St.SetStateIcon(self.icon, state)   -- hides itself while waiting
            self.text:ClearAllPoints()
            if self.icon:IsShown() then
                self.text:SetPoint("LEFT", self.icon, "RIGHT", 3, 0)
            else
                self.text:SetPoint("LEFT", 19, 0)
            end
            self.text:SetText(info.label)
            self.text:SetTextColor(c[1], c[2], c[3], info.key == "wait" and 0.6 or 1)
        end
        return p
    end
    function p:SetState(state)
        local info = ns.StateInfo(state)
        local c = info.color
        self.bg:SetColorTexture(c[1], c[2], c[3], info.key == "wait" and 0.08 or 0.16)
        self:SetBorderColor(c[1], c[2], c[3], info.key == "wait" and 0.15 or 0.35)
        self.text:SetText(info.label)
        self.text:SetTextColor(c[1], c[2], c[3], 1)
    end
    return p
end

-- Search box.
function St.Search(parent, w, h, placeholder, onChange)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetSize(w, h or 20)
    e:SetAutoFocus(false)
    e:SetFont(St.FontPath(), 11, "")
    e:SetTextInsets(6, 6, 0, 0)
    e:SetTextColor(1, 1, 1, 0.9)
    local bg = St.Fill(e, { 0, 0, 0, 0.35 })
    bg:SetAllPoints()
    St.Border(e, 0.15)
    local hint = St.Text(e, 11)
    hint:SetPoint("LEFT", 7, 0)
    hint:SetText(placeholder)
    hint:SetTextColor(1, 1, 1, 0.3)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEditFocusGained", function(self) self:SetBorderColor(St.Accent()); end)
    e:SetScript("OnEditFocusLost", function(self) self:SetBorderColor(St.Line(0.15)) end)
    e:SetScript("OnTextChanged", function(self)
        local text = self:GetText() or ""
        hint:SetShown(text == "")
        if onChange then onChange(text) end
    end)
    return e
end

-------------------------------------------------------------------------------
--  Virtual list: a few row frames, data scrolled through them.
--  Each data item may carry its own height (item.h).
-------------------------------------------------------------------------------
function St.List(parent, rowH, make, fill)
    local l = CreateFrame("Frame", nil, parent)
    l.rows, l.data, l.offset = {}, {}, 0
    l:EnableMouseWheel(true)

    local track = St.Fill(l, { 1, 1, 1, 0.04 }, "ARTWORK")
    track:SetPoint("TOPRIGHT"); track:SetPoint("BOTTOMRIGHT"); track:SetWidth(3)
    local thumb = l:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    l.track, l.thumb = track, thumb

    local function H(item) return item.h or rowH end

    function l:MaxOffset()
        local height, y = self:GetHeight(), 0
        for i = #self.data, 1, -1 do
            y = y + H(self.data[i])
            if y > height then return i end
        end
        return 0
    end

    function l:Scroll(delta)
        self.offset = max(0, min(self:MaxOffset(), self.offset + delta))
        self:Refresh()
    end

    function l:SetData(data, keepOffset)
        self.data = data
        if not keepOffset then self.offset = 0 end
        self:Scroll(0)
    end

    function l:Refresh()
        local height = self:GetHeight()
        if height <= 0 then return end
        local maxOffset = self:MaxOffset()
        local scrollable = maxOffset > 0
        local right = scrollable and -7 or 0
        local y, used = 0, 0
        local idx = self.offset + 1
        while self.data[idx] and y < height - 1 do
            used = used + 1
            local row = self.rows[used]
            if not row then
                row = make(self)
                self.rows[used] = row
            end
            local item = self.data[idx]
            local h = H(item)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", 0, -y)
            row:SetPoint("TOPRIGHT", right, -y)
            row:SetHeight(h)
            row.item, row.index = item, idx
            fill(row, item, idx)
            row:Show()
            y = y + h
            idx = idx + 1
        end
        for i = used + 1, #self.rows do
            self.rows[i]:Hide()
            self.rows[i].item = nil
        end
        if scrollable then
            local r, g, b = St.Accent()
            thumb:SetColorTexture(r, g, b, (self.grab or self.bar:IsMouseOver()) and 1 or 0.7)
            local total = #self.data
            local th = max(18, height * (total - maxOffset) / total)
            thumb:SetHeight(th)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOPRIGHT", 0, -(height - th) * self.offset / maxOffset)
            self.thumbH = th
            track:Show(); thumb:Show(); self.bar:Show()
        else
            track:Hide(); thumb:Hide(); self.bar:Hide()
        end
    end

    -- The scrollbar can be dragged with the mouse: hold the thumb and pull, or click
    -- the bar to jump there. A wider invisible strip makes it easy to hit.
    local bar = CreateFrame("Button", nil, l)
    bar:SetPoint("TOPRIGHT", 2, 0)
    bar:SetPoint("BOTTOMRIGHT", 2, 0)
    bar:SetWidth(10)
    bar:SetFrameLevel(l:GetFrameLevel() + 10)
    bar:Hide()
    l.bar = bar
    -- The cursor's distance from the top of the list, in the list's own units.
    local function CursorFromTop()
        local _, cy = GetCursorPosition()
        return (l:GetTop() or 0) - cy / l:GetEffectiveScale()
    end
    local function DragTo(fromTop)
        local maxOffset = l:MaxOffset()
        local free = l:GetHeight() - (l.thumbH or 18)
        if maxOffset <= 0 or free <= 0 then return end
        local frac = max(0, min(1, (fromTop - (l.grab or 0)) / free))
        local offset = floor(frac * maxOffset + 0.5)
        if offset ~= l.offset then
            l.offset = offset
            l:Refresh()
        end
    end
    bar:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        local y = CursorFromTop()
        local thumbTop = (l:GetTop() or 0) - (thumb:GetTop() or 0)
        local th = l.thumbH or 18
        if y >= thumbTop and y <= thumbTop + th then
            l.grab = y - thumbTop          -- hold the thumb where it was caught
        else
            l.grab = th / 2                -- clicked beside it: centre it on the cursor
            DragTo(y)
        end
        self:SetScript("OnUpdate", function() DragTo(CursorFromTop()) end)
        l:Refresh()
    end)
    bar:SetScript("OnMouseUp", function(self)
        self:SetScript("OnUpdate", nil)
        l.grab = nil
        l:Refresh()
    end)
    bar:SetScript("OnEnter", function() l:Refresh() end)
    bar:SetScript("OnLeave", function() if not l.grab then l:Refresh() end end)
    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel", function(_, delta) l:Scroll(-delta * 3) end)

    l:SetScript("OnMouseWheel", function(self, delta) self:Scroll(-delta * 3) end)
    l:SetScript("OnSizeChanged", function(self) self:Scroll(0) end)
    return l
end

-- A hover/selection background for list rows.
function St.RowBackground(row)
    row.hl = St.Fill(row, { 1, 1, 1, 0 }, "BACKGROUND", 1)
    row.hl:SetAllPoints()
    row.bar = St.Fill(row, { 1, 1, 1, 0 }, "ARTWORK", 1)
    row.bar:SetPoint("TOPLEFT"); row.bar:SetPoint("BOTTOMLEFT"); row.bar:SetWidth(2)
    function row:PaintState(selected)
        local r, g, b = St.Accent()
        if selected then
            self.hl:SetColorTexture(r, g, b, 0.14)
            self.bar:SetColorTexture(r, g, b, 1)
        elseif self:IsMouseOver() then
            self.hl:SetColorTexture(1, 1, 1, 0.05)
            self.bar:SetColorTexture(0, 0, 0, 0)
        else
            self.hl:SetColorTexture(0, 0, 0, 0)
            self.bar:SetColorTexture(0, 0, 0, 0)
        end
    end
end

-- Small icon button (gear etc.): dim white, accent on hover.
function St.IconButton(parent, texture, size, tooltip, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints()
    b.tex:SetTexture(texture)
    b.tex:SetDesaturated(true)
    -- On a filled title bar the icon is dark (black on hover).
    local onBar = St.filled and parent.isBar
    local nr, ng, nb, na = 1, 1, 1, 0.6
    if onBar then nr, ng, nb, na = 0, 0, 0, 0.6 end
    b.tex:SetVertexColor(nr, ng, nb, na)
    b:SetScript("OnEnter", function(self)
        local r, g, bl = St.Accent()
        if onBar then r, g, bl = 0, 0, 0 end
        self.tex:SetVertexColor(r, g, bl, 1)
        if tooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(tooltip, 1, 1, 1)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function(self)
        self.tex:SetVertexColor(nr, ng, nb, na)
        GameTooltip:Hide()
    end)
    if onClick then b:SetScript("OnClick", onClick) end
    return b
end

-- Checkbox: dark box with white-alpha border, accent square when on; the label clicks too.
function St.Checkbox(parent, label, onChange)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(22)
    b.box = CreateFrame("Frame", nil, b)
    b.box:SetSize(16, 16)
    b.box:SetPoint("LEFT", 0, 0)
    local bg = St.Fill(b.box, { 0, 0, 0, 0.35 })
    bg:SetAllPoints()
    St.Border(b.box, 0.3)
    b.mark = b.box:CreateTexture(nil, "ARTWORK")
    b.mark:SetPoint("TOPLEFT", 3, -3)
    b.mark:SetPoint("BOTTOMRIGHT", -3, 3)
    b.text = St.Text(b, 11)
    b.text:SetPoint("LEFT", b.box, "RIGHT", 8, 0)
    b.text:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    b.text:SetText(label)
    if theme.check == "blizzard" then
        -- The game's own check box (WoW Forever options): box art, gold tick.
        b.box:SetSize(22, 22)
        bg:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
        bg:SetVertexColor(1, 1, 1, 1)
        b.box:SetBorderColor(0, 0, 0, 0)
        b.mark:ClearAllPoints()
        b.mark:SetAllPoints(b.box)
        b.mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        local glow = b.box:CreateTexture(nil, "OVERLAY")
        glow:SetAllPoints()
        glow:SetTexture("Interface\\Buttons\\UI-CheckBox-Highlight")
        glow:SetBlendMode("ADD")
        b.text:ClearAllPoints()
        b.text:SetPoint("LEFT", b.box, "RIGHT", 4, 0)
        b.text:SetPoint("RIGHT", b, "RIGHT", 0, 0)
        function b:Paint()
            local hover = self:IsMouseOver()
            self.mark:SetShown(self.checked)
            glow:SetShown(hover)
            self.text:SetTextColor(1, 1, 1, hover and 1 or 0.9)
        end
    elseif theme.check == "toggle" and theme.new then
        -- New design: a rounded switch (pill track, round knob).
        b.box:SetSize(30, 16)
        b.box:SetBorderColor(0, 0, 0, 0)
        bg:Hide()
        b.mark:Hide()
        local track = St.RoundFill(b.box, 8)
        local knob = CreateFrame("Frame", nil, b.box)
        knob:SetSize(12, 12)
        local dot = St.RoundFill(knob, 6, "ARTWORK")
        dot:SetColor(1, 1, 1, 1)
        function b:Paint()
            local r, g, bl = St.Accent()
            local hover = self:IsMouseOver()
            if self.checked then
                track:SetColor(r, g, bl, 1)
            else
                track:SetColor(1, 1, 1, hover and 0.22 or 0.15)
            end
            knob:ClearAllPoints()
            knob:SetPoint(self.checked and "RIGHT" or "LEFT", self.checked and -2 or 2, 0)
            self.text:SetTextColor(1, 1, 1, hover and 1 or 0.9)
        end
    elseif theme.check == "toggle" then
        -- A switch: track turns accent when on, the knob slides right (Nibbelz style).
        b.box:SetSize(30, 16)
        b.box:SetBorderColor(0, 0, 0, 0)
        b.mark:ClearAllPoints()
        b.mark:SetSize(12, 12)
        function b:Paint()
            local r, g, bl = St.Accent()
            local hover = self:IsMouseOver()
            if self.checked then
                bg:SetColorTexture(r, g, bl, 0.9)
            else
                bg:SetColorTexture(1, 1, 1, hover and 0.22 or 0.15)
            end
            self.mark:SetColorTexture(1, 1, 1, 1)
            self.mark:Show()
            self.mark:ClearAllPoints()
            self.mark:SetPoint(self.checked and "RIGHT" or "LEFT", self.checked and -2 or 2, 0)
            self.text:SetTextColor(1, 1, 1, hover and 1 or 0.85)
        end
    else
        function b:Paint()
            local r, g, bl = St.Accent()
            local hover = self:IsMouseOver()
            self.mark:SetColorTexture(r, g, bl, 1)
            self.mark:SetShown(self.checked)
            if self.checked then
                self.box:SetBorderColor(r, g, bl, 0.9)
            else
                self.box:SetBorderColor(St.Line(hover and 0.5 or 0.3))
            end
            self.text:SetTextColor(1, 1, 1, hover and 1 or 0.8)
        end
    end
    function b:SetChecked(on)
        self.checked = on and true or false
        self:Paint()
    end
    b:SetScript("OnClick", function(self)
        self:SetChecked(not self.checked)
        if onChange then onChange(self.checked) end
    end)
    b:SetScript("OnEnter", b.Paint)
    b:SetScript("OnLeave", b.Paint)
    b.checked = false
    b:Paint()
    return b
end

-- Slider: label left, value right, thin track with accent fill and thumb.
function St.Slider(parent, label, minV, maxV, step, fmt, onChange)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(38)
    f.label = St.Text(f, 11)
    f.label:SetPoint("TOPLEFT", 0, 0)
    f.label:SetText(label)
    f.label:SetTextColor(1, 1, 1, 0.8)
    f.value = St.Text(f, 11, "RIGHT")
    f.value:SetPoint("TOPRIGHT", 0, 0)

    local s = CreateFrame("Slider", nil, f)
    s:SetOrientation("HORIZONTAL")
    s:SetPoint("TOPLEFT", 0, -18)
    s:SetPoint("TOPRIGHT", 0, -18)
    s:SetHeight(16)
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(step)
    if s.SetObeyStepDuringDrag then s:SetObeyStepDuringDrag(true) end
    s:EnableMouseWheel(false)
    local track = St.Fill(s, { 1, 1, 1, 0.1 })
    track:SetPoint("LEFT"); track:SetPoint("RIGHT"); track:SetHeight(4)
    local fill = s:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("LEFT")
    fill:SetHeight(4)
    local thumb = s:CreateTexture(nil, "OVERLAY")
    local blizz = theme.check == "blizzard"
    if blizz then
        -- WoW Forever: the game's slider knob on a bronze track.
        thumb:SetTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        thumb:SetSize(32, 32)
        track:SetColorTexture(0.72, 0.56, 0.3, 0.35)
        f.label:SetTextColor(1, 0.82, 0, 1)
    else
        thumb:SetSize(8, 16)
        thumb:SetColorTexture(1, 1, 1, 1)
    end
    s:SetThumbTexture(thumb)
    f.slider = s

    function f:Update(v)
        self.value:SetText(fmt(v))
        local r, g, b = St.Accent()
        fill:SetColorTexture(r, g, b, 0.8)
        if not blizz then thumb:SetColorTexture(r, g, b, 1) end
        -- The thumb's centre moves from half a thumb in to half a thumb before the
        -- end: the coloured bar ends exactly there.
        local w, tw = s:GetWidth(), thumb:GetWidth()
        if w > 0 then fill:SetWidth(max(1, tw / 2 + (w - tw) * (v - minV) / (maxV - minV))) end
    end
    function f:SetValue(v)
        s:SetValue(v)
        self:Update(v)
    end
    s:SetScript("OnValueChanged", function(_, v, userInput)
        v = floor(v / step + 0.5) * step
        f:Update(v)
        if userInput and onChange then onChange(v) end
    end)
    s:SetScript("OnSizeChanged", function() f:Update(s:GetValue()) end)
    return f
end

-- A yes / no question in the addon's own style (Blizzard's popups get reskinned
-- or taken over by other addons). St.Confirm(text, onYes)
local confirm
function St.Confirm(text, onYes)
    if not confirm then
        confirm = CreateFrame("Frame", "NibbelzLootConfirm", UIParent)
        confirm:SetSize(360, 130)
        confirm:SetPoint("CENTER", 0, 120)
        confirm:SetFrameStrata("FULLSCREEN_DIALOG")
        confirm:EnableMouse(true)
        confirm:SetToplevel(true)
        St.Panel(confirm, nil, 0.25)
        confirm.text = St.Text(confirm, 12, "CENTER")
        confirm.text:SetPoint("TOPLEFT", 16, -18)
        confirm.text:SetPoint("TOPRIGHT", -16, -18)
        confirm.text:SetWordWrap(true)
        confirm.yes = St.Button(confirm, YES or "Yes", 140, 26, function()
            confirm:Hide()
            if confirm.onYes then confirm.onYes() end
        end)
        confirm.yes.danger = true
        confirm.yes:Paint()
        confirm.yes:SetPoint("BOTTOMLEFT", 16, 14)
        confirm.no = St.Button(confirm, NO or "No", 140, 26, function() confirm:Hide() end)
        confirm.no:SetPoint("BOTTOMRIGHT", -16, 14)
        confirm:Hide()
        tinsert(UISpecialFrames, "NibbelzLootConfirm")
    end
    confirm.text:SetText(text)
    confirm.onYes = onYes
    confirm:Show()
    confirm:Raise()
end

-- "Reload now?" -- ReloadUI() is protected for addons, so the button is a secure
-- action button running /reload: it reloads on the player's own click.
local reloadPrompt
function St.ReloadPrompt(text)
    if InCombatLockdown() then
        ns.Print(ns.L["Type /reload after combat to use the new style."])
        return
    end
    if not reloadPrompt then
        reloadPrompt = CreateFrame("Frame", "NibbelzLootReloadPrompt", UIParent)
        reloadPrompt:SetSize(380, 130)
        reloadPrompt:SetPoint("CENTER", 0, 120)
        reloadPrompt:SetFrameStrata("FULLSCREEN_DIALOG")
        reloadPrompt:EnableMouse(true)
        reloadPrompt:SetToplevel(true)
        St.Panel(reloadPrompt, nil, 0.25)
        reloadPrompt.text = St.Text(reloadPrompt, 12, "CENTER")
        reloadPrompt.text:SetPoint("TOPLEFT", 16, -18)
        reloadPrompt.text:SetPoint("TOPRIGHT", -16, -18)
        reloadPrompt.text:SetWordWrap(true)
        -- No OnClick of our own: that would replace the secure click handler.
        local yes = St.Button(reloadPrompt, ns.L["Reload now"], 160, 26, nil, "SecureActionButtonTemplate")
        yes:RegisterForClicks("AnyUp", "AnyDown")
        yes:SetAttribute("type", "macro")
        yes:SetAttribute("macrotext", "/reload")
        yes:SetActive(true)
        yes:SetPoint("BOTTOMLEFT", 16, 14)
        local later = St.Button(reloadPrompt, ns.L["Later"], 160, 26, function() reloadPrompt:Hide() end)
        later:SetPoint("BOTTOMRIGHT", -16, 14)
        reloadPrompt:Hide()
        tinsert(UISpecialFrames, "NibbelzLootReloadPrompt")
    end
    reloadPrompt.text:SetText(text)
    reloadPrompt:Show()
    reloadPrompt:Raise()
end

-- A small right-click menu at the cursor. items = { { text, func, danger }, ... }
local menu, menuBlocker
-- items = { { text, func, danger, selected }, ... }; anchor = drop below this frame
-- (a dropdown), else at the cursor (a right-click menu).
function St.ContextMenu(items, anchor)
    if not menu then
        menuBlocker = CreateFrame("Button", nil, UIParent)
        menuBlocker:SetAllPoints(UIParent)
        menuBlocker:SetFrameStrata("FULLSCREEN")
        menuBlocker:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        menuBlocker:SetScript("OnClick", function() menu:Hide(); menuBlocker:Hide() end)
        menu = CreateFrame("Frame", nil, UIParent)
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        St.Panel(menu, 0.98, 0.2)
        menu.buttons = {}
    end
    for i, item in ipairs(items) do
        local b = menu.buttons[i]
        if not b then
            b = CreateFrame("Button", nil, menu)
            b:SetHeight(20)
            b.hl = St.Fill(b, { 1, 1, 1, 0 })
            b.hl:SetAllPoints()
            b.text = St.Text(b, 11)
            b.text:SetPoint("LEFT", 10, 0)
            b:SetScript("OnEnter", function(self) self.hl:SetColorTexture(1, 1, 1, 0.08) end)
            b:SetScript("OnLeave", function(self) self.hl:SetColorTexture(1, 1, 1, 0) end)
            menu.buttons[i] = b
        end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", 2, -2 - (i - 1) * 20)
        b:SetPoint("TOPRIGHT", -2, -2 - (i - 1) * 20)
        b.text:SetText(item[1])
        if item[3] then
            b.text:SetTextColor(0.95, 0.35, 0.3)
        elseif item[4] then
            b.text:SetTextColor(St.Accent())   -- the current choice
        else
            b.text:SetTextColor(1, 1, 1)
        end
        b:SetScript("OnClick", function()
            menu:Hide()
            menuBlocker:Hide()
            item[2]()
        end)
        b:Show()
    end
    for i = #items + 1, #menu.buttons do menu.buttons[i]:Hide() end
    menu:ClearAllPoints()
    if anchor then
        menu:SetScale(anchor:GetEffectiveScale() / UIParent:GetEffectiveScale())
        menu:SetSize(max(180, anchor:GetWidth()), #items * 20 + 4)
        menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    else
        menu:SetScale(1)
        menu:SetSize(180, #items * 20 + 4)
        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end
    menuBlocker:Show()
    menu:Show()
end

-- A dropdown: a button showing the current choice and a "v"; a click opens the list.
-- getText() = the button's text, getItems() = the St.ContextMenu items.
function St.Dropdown(parent, w, h, getText, getItems)
    local b
    b = St.Button(parent, "", w, h, function() St.ContextMenu(getItems(), b) end)
    b.noFit = true   -- the text below is held between both edges (cut off with "...")
    if b.forever then St.ButtonFonts(b, "LEFT") end   -- keeps left-aligned on hover
    b.text:SetWidth(0)
    b.text:ClearAllPoints()
    b.text:SetPoint("LEFT", 8, 0)
    b.text:SetPoint("RIGHT", -18, 0)
    b.text:SetJustifyH("LEFT")
    local arrow = St.Text(b, 11, "RIGHT")
    arrow:SetPoint("RIGHT", -7, 0)
    arrow:SetText("v")
    arrow:SetTextColor(1, 1, 1, 0.5)
    function b:Update()
        self.text:SetText(getText())
    end
    b:Update()
    return b
end

-- Section title (EllesmereUI: small, uppercase-ish, dim).
function St.Section(parent, text)
    local fs = St.Text(parent, 10)
    fs:SetText(text)
    fs:SetTextColor(St.SectionColor())
    return fs
end
