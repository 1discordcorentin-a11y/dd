-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/rules/sh_rules_poster.lua
-- Prison rules poster: the text, the sizes and the drawing.
-- Drawn in Lua (no image), so players have nothing to download. Placed with !jbedit, type "poster".
-- To change a rule, edit Rows below: every poster on the map follows.
JailBreak.RulesPoster = JailBreak.RulesPoster or {}
local RP = JailBreak.RulesPoster

RP.Title = { "RÈGLEMENT", "DE LA PRISON" }
-- icon: line, cross, gun, taser. color: key of !lib/sh_theme.lua. text: one string per line.
RP.Rows = {
    { icon = "line",  color = "guard",    name = "LIGNE BLEUE",       verdict = "3 SOMMATIONS",
      text = { "Le prisonnier doit faire demi-tour.", "S'il refuse, tir autorisé." } },
    { icon = "cross", color = "escaped",  name = "LIGNE ROUGE",       verdict = "TIR À VUE",
      text = { "Aucune sommation." } },
    { icon = "gun",   color = "prisoner", name = "ARME",              verdict = "TIR À VUE",
      text = { "Prisonnier vu avec une arme en main." } },
    { icon = "taser", color = "warning",  name = "TASER ET MENOTTES", verdict = "FLAGRANT DÉLIT SEULEMENT",
      text = { "Jamais sans raison." } },
}

-- Width in game units; the height follows. A player is 72 units tall.
RP.Sizes = { small = 44, medium = 64, large = 88 }
RP.DefaultSize = "medium"
RP.DrawDistance = 3500

-- The poster is drawn on a sheet of W x H, then scaled to its size in the world
RP.W, RP.H = 1000, 1420

function RP:Width(size) return self.Sizes[size or ""] or self.Sizes[self.DefaultSize] end

if SERVER then return end

local function Font(name, family, size, weight)
    surface.CreateFont(name, { font = family, size = size, weight = weight, extended = true, antialias = true })
end
Font("JB.Poster.Title",    "Barlow Condensed", 250, 700)
Font("JB.Poster.Subtitle", "Barlow Condensed", 118, 700)
Font("JB.Poster.Verdict",  "Barlow Condensed", 118, 700)
Font("JB.Poster.VerdictS", "Barlow Condensed", 76, 700) -- long verdicts
Font("JB.Poster.Name",     "Barlow Condensed", 58, 600)
Font("JB.Poster.Text",     "Barlow", 44, 500)

---------------------------------------------------------------------------
-- Pictograms, after the user's own drawing. Each one is a list of { color, points } built once per row.
-- surface.DrawPoly only takes convex shapes, points in clockwise order: Shape cuts any outline into such pieces.
---------------------------------------------------------------------------
local STEEL = Color(184, 188, 196)

local function Cross(a, b, c) return (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x) end

local function Convex(poly)
    local n = #poly
    for i = 1, n do
        if Cross(poly[i], poly[i % n + 1], poly[(i + 1) % n + 1]) < 0 then return false end
    end
    return true
end

-- Glues two convex pieces that share an edge, when the result is still convex
local function Glue(p, q)
    for i = 1, #p do
        local a, b = p[i], p[i % #p + 1]
        for j = 1, #q do
            if q[j] == b and q[j % #q + 1] == a then
                local out = {}
                for k = 1, #p do out[k] = p[(i + k - 1) % #p + 1] end               -- b ... a
                for k = 1, #q - 2 do out[#out + 1] = q[(j + k) % #q + 1] end         -- what follows a in q
                return Convex(out) and out or nil
            end
        end
    end
end

local function Pieces(points)
    local left, area = {}, 0
    for i, p in ipairs(points) do
        local q = points[i % #points + 1]
        area = area + p.x * q.y - q.x * p.y
    end
    for i = 1, #points do left[i] = points[area > 0 and i or #points + 1 - i] end
    if Convex(left) then return { left } end
    local out = {}
    while #left > 3 do -- ear clipping
        local cut
        for i = 1, #left do
            local a, b, c = left[(i - 2) % #left + 1], left[i], left[i % #left + 1]
            if Cross(a, b, c) > 0 then
                cut = i
                for _, p in ipairs(left) do
                    if p ~= a and p ~= b and p ~= c and Cross(a, b, p) >= 0 and Cross(b, c, p) >= 0 and Cross(c, a, p) >= 0 then cut = nil break end
                end
                if cut then out[#out + 1] = { a, b, c } break end
            end
        end
        table.remove(left, cut or 1)
    end
    out[#out + 1] = left
    local i = 1
    while i <= #out do
        local glued
        for j = i + 1, #out do
            glued = Glue(out[i], out[j])
            if glued then out[i] = glued table.remove(out, j) break end
        end
        if not glued then i = i + 1 end
    end
    return out
end

-- Pen drawing into list. x, y = corner of the tile; scale = tile units per drawing unit; mirror = flips around that x
local function Pen(list, x, y, scale, mirror)
    local pen = {}
    local function P(px, py) return { x = x + (mirror and 2 * mirror - px or px) * scale, y = y + py * scale } end
    function pen.Shape(color, v)
        local points = {}
        for i = 1, #v, 2 do points[#points + 1] = P(v[i], v[i + 1]) end
        for _, piece in ipairs(Pieces(points)) do list[#list + 1] = { color, piece } end
    end
    -- Part of a ring, from angle a to angle b in degrees (0 = right, 90 = down)
    function pen.Arc(color, cx, cy, outer, inner, a, b)
        local n = math.ceil((b - a) / 14)
        for i = 0, n - 1 do
            local s, t = math.rad(a + (b - a) * i / n), math.rad(a + (b - a) * (i + 1) / n)
            pen.Shape(color, { cx + math.cos(s) * outer, cy + math.sin(s) * outer, cx + math.cos(t) * outer, cy + math.sin(t) * outer,
                cx + math.cos(t) * inner, cy + math.sin(t) * inner, cx + math.cos(s) * inner, cy + math.sin(s) * inner })
        end
    end
    -- Thick line with round ends; a dot when both ends are the same
    function pen.Limb(color, x1, y1, x2, y2, w)
        local v, dir = {}, math.atan2(y2 - y1, x2 - x1)
        for i = 0, 10 do
            local a = dir - math.pi / 2 + i / 10 * math.pi
            v[#v + 1] = x2 + math.cos(a) * w / 2
            v[#v + 1] = y2 + math.sin(a) * w / 2
        end
        for i = (x1 == x2 and y1 == y2) and 1 or 0, (x1 == x2 and y1 == y2) and 9 or 10 do
            local a = dir + math.pi / 2 + i / 10 * math.pi
            v[#v + 1] = x1 + math.cos(a) * w / 2
            v[#v + 1] = y1 + math.sin(a) * w / 2
        end
        pen.Shape(color, v)
    end
    function pen.Dot(color, cx, cy, r) pen.Limb(color, cx, cy, cx, cy, r * 2) end
    return pen
end

-- A person walking to the right, drawn on a 620 x 620 square
local function Walker(list, x, y, ink)
    local pen = Pen(list, x, y, 230 / 620)
    pen.Dot(ink, 253, 110, 49)
    pen.Dot(ink, 238, 216, 45)
    pen.Shape(ink, { 193, 212, 281, 200, 273, 268, 259, 358, 240, 400, 218, 402, 208, 466, 158, 452, 190, 242 })
    pen.Limb(ink, 226, 194, 146, 248, 42)
    pen.Limb(ink, 146, 248, 127, 327, 41)
    pen.Limb(ink, 260, 206, 303, 284, 42)
    pen.Limb(ink, 303, 284, 359, 319, 38)
    pen.Limb(ink, 183, 458, 121, 555, 53)
    pen.Limb(ink, 234, 372, 298, 450, 50)
    pen.Limb(ink, 298, 450, 316, 556, 51)
end

-- Tiles of 230 x 230. c = color of the rule, ink = light color, bg = color of the tile
local Icons = {}
function Icons.line(list, x, y, c, ink) -- in front of the line
    Pen(list, x, y, 1).Shape(c, { 158, 0, 198, 0, 198, 230, 158, 230 })
    Walker(list, x, y, ink)
end
function Icons.cross(list, x, y, c, ink) -- past the line, in the sights (kept off the head)
    local pen = Pen(list, x, y, 1)
    pen.Shape(c, { 22, 0, 62, 0, 62, 230, 22, 230 })
    Walker(list, x + 58, y, ink)
    pen.Arc(c, 144, 116, 48, 39, 0, 360)
    pen.Shape(c, { 140, 63, 148, 63, 148, 88, 140, 88 })
    pen.Shape(c, { 140, 144, 148, 144, 148, 174, 140, 174 })
    pen.Shape(c, { 86, 112, 116, 112, 116, 120, 86, 120 })
    pen.Shape(c, { 172, 112, 202, 112, 202, 120, 172, 120 })
end
function Icons.gun(list, x, y, c, ink, bg) -- on a 1150 x 1150 square
    local pen = Pen(list, x, y - 11, 0.2)
    pen.Shape(c, { 113, 343, 138, 343, 138, 418, 113, 418 })
    pen.Shape(c, { 150, 335, 168, 320, 180, 301, 209, 297, 226, 318, 865, 318, 872, 297, 887, 290, 902, 298, 908, 320, 930, 322, 955, 342,
        978, 330, 998, 335, 1000, 352, 975, 392, 988, 438, 243, 438, 243, 504, 165, 504, 150, 490 })
    pen.Shape(c, { 257, 455, 995, 455, 1030, 470, 1036, 485, 1025, 498, 985, 505, 955, 525, 940, 555, 940, 600, 960, 650, 1005, 740,
        1030, 805, 1038, 860, 1030, 885, 1010, 892, 800, 912, 795, 895, 797, 860, 735, 672, 715, 660, 690, 662, 650, 675, 530, 675,
        495, 655, 475, 625, 475, 575, 460, 545, 430, 526, 257, 526 })
    pen.Shape(c, { 800, 930, 815, 924, 990, 906, 1000, 915, 1000, 940, 815, 964, 800, 955 })
    pen.Shape(bg, { 525, 535, 680, 535, 700, 560, 708, 595, 698, 625, 675, 645, 640, 650, 540, 650, 512, 635, 500, 610, 500, 565, 510, 543 })
    pen.Shape(c, { 612, 530, 662, 530, 650, 575, 625, 612, 598, 628, 583, 625, 605, 600, 616, 565 })
    for i = 0, 4 do
        local sx = 728 + i * 38
        pen.Shape(bg, { sx, 350, sx + 14, 350, sx + 40, 439, sx + 25, 439 })
    end
end
function Icons.taser(list, x, y, c, ink, bg) -- on a 1150 x 1150 square
    local pen = Pen(list, x, y + 4, 0.2)
    pen.Shape(c, { 685, 82, 628, 316, 763, 316, 640, 484, 525, 660, 587, 405, 457, 405 })
    pen.Limb(bg, 556, 510, 597, 510, 96) -- the chain passes in front of the bolt
    for _, mirror in ipairs({ false, 576.5 }) do
        local side = Pen(list, x, y + 4, 0.2, mirror or nil)
        side.Limb(STEEL, 412, 622, 446, 580, 16)
        side.Limb(STEEL, 490, 536, 540, 514, 16)
        side.Limb(STEEL, 448, 576, 487, 534, 62)
        side.Limb(bg, 450, 574, 485, 536, 28)
        side.Arc(STEEL, 292, 832, 191, 137, -13, 105)
        side.Dot(bg, 210, 977, 50)
        side.Arc(ink, 292, 832, 191, 137, 122, 290)
        side.Dot(ink, 210, 977, 39)
        side.Dot(bg, 210, 977, 14)
        side.Shape(ink, { 262, 645, 285, 626, 322, 581, 345, 573, 368, 580, 480, 638, 498, 654, 503, 680, 472, 763, 452, 780, 430, 772,
            385, 725, 345, 703, 315, 696, 262, 700 })
        side.Dot(bg, 398, 652, 15)
        side.Limb(bg, 396, 656, 384, 680, 15)
    end
    pen.Limb(STEEL, 558, 510, 595, 510, 70)
    pen.Limb(bg, 558, 510, 595, 510, 36)
end

local built = {}
local function DrawIcon(row, i, x, y, ...)
    if not built[i] then
        built[i] = {}
        Icons[row.icon](built[i], x, y, ...)
    end
    draw.NoTexture()
    for _, part in ipairs(built[i]) do
        surface.SetDrawColor(part[1])
        surface.DrawPoly(part[2])
    end
end

local function Text(text, font, x, y, color, align)
    draw.SimpleText(text, font, x, y, color, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local HEAD, ROW, PAD, TILE = 336, 258, 34, 230

-- The sheet itself, in 2D: 0,0 to W,H
function RP:Paint()
    local W, H = self.W, self.H
    local bg, tile = JailBreak:ThemeColor("bg-900"), JailBreak:ThemeColor("bg-700")
    local ink, line = JailBreak:ThemeColor("ink"), JailBreak:ThemeColor("line")

    surface.SetDrawColor(bg)
    surface.DrawRect(0, 0, W, H)
    surface.SetDrawColor(JailBreak:ThemeColor("prisoner"))
    surface.DrawRect(0, 0, W, HEAD)
    Text(self.Title[1], "JB.Poster.Title", W / 2, 0, bg, TEXT_ALIGN_CENTER)
    Text(self.Title[2], "JB.Poster.Subtitle", W / 2, 204, bg, TEXT_ALIGN_CENTER)

    for i, row in ipairs(self.Rows) do
        local y = HEAD + PAD + (i - 1) * ROW
        local color = JailBreak:ThemeColor(row.color)
        surface.SetDrawColor(tile)
        surface.DrawRect(PAD, y, TILE, TILE)
        DrawIcon(row, i, PAD, y, color, ink, tile)

        local x = PAD + TILE + 36
        local room = W - PAD - x
        local font, vh = "JB.Poster.Verdict", 118
        surface.SetFont(font)
        if surface.GetTextSize(row.verdict) > room then font, vh = "JB.Poster.VerdictS", 76 end
        local top = y + (TILE - (48 + vh + #row.text * 44)) / 2 -- the block is centered on its tile
        Text(row.name, "JB.Poster.Name", x, top, ink)
        Text(row.verdict, font, x, top + 48, color)
        for n, str in ipairs(row.text) do Text(str, "JB.Poster.Text", x, top + 48 + vh + (n - 1) * 44, ink) end
    end

    surface.SetDrawColor(line)
    surface.DrawOutlinedRect(0, 0, W, H, 6)
end

-- In the world: pos = center of the poster on the wall, ang.y = direction it faces
function RP:Draw3D(pos, yaw, size)
    local width = self:Width(size)
    local scale = width / self.W
    local height = self.H * scale
    local face = Angle(0, yaw, 0)
    local out = face:Forward()
    if (EyePos() - pos):Dot(out) <= 0 then return end -- seen from behind the wall

    render.SetColorMaterial()
    render.DrawBox(pos, face, Vector(-1, -width / 2, -height / 2), Vector(1, width / 2, height / 2), JailBreak:ThemeColor("bg-800"))

    local ang = Angle(0, yaw + 90, 90)
    -- on the sheet, right = ang:Forward() and down = ang:Right()
    local corner = pos + out * 1.6 - ang:Forward() * (width / 2) - ang:Right() * (height / 2)
    cam.Start3D2D(corner, ang, scale)
        self:Paint()
    cam.End3D2D()
end

