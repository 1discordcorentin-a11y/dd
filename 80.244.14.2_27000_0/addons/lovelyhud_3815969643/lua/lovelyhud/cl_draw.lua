-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_draw.lua
--[[
    lovelyHud – Drawing helpers shared by the HUD and the editor
]]

local D = {}
LovelyHud.Draw = D

-- Roboto metrics as a fraction of the font height: top of the digits and baseline
D.CAP_TOP  = 0.2
D.BASELINE = 0.79

-- Inner padding of the boxes (pixels at 1080p), normal and minimal style
D.PAD = 16
D.PAD_MINIMAL = 10

-- Font for the current style: e.g. "LovelyHud_Title", or its smaller "LovelyHud_TitleM"
function D.Font(name, minimal)
    return minimal and name .. "M" or name
end

D.Mat = {
    Heart   = Material("lovelyhud/heart.png", "smooth mips"),
    Shield  = Material("lovelyhud/shield.png", "smooth mips"),
    License = Material("lovelyhud/license.png", "smooth mips"),
    Speaker = Material("lovelyhud/speaker.png", "smooth mips"),
    Muted   = Material("lovelyhud/muted.png", "smooth mips"),
    Clock   = Material("lovelyhud/clock.png", "smooth mips"),
    Gauge   = Material("lovelyhud/gauge.png", "smooth mips"),
    Signal  = Material("lovelyhud/signal.png", "smooth mips"),
    Food    = Material("lovelyhud/food.png", "smooth mips"),
    Star    = Material("lovelyhud/star.png", "smooth mips"),
    Lock    = Material("lovelyhud/lock.png", "smooth mips"),
    Cuffs   = Material("lovelyhud/cuffs.png", "smooth mips"),
    Agenda  = Material("lovelyhud/agenda.png", "smooth mips"),
    Pin     = Material("lovelyhud/pin.png", "smooth mips"),
}

-- The menus' icons by file name (materials/lovelyhud/<name>.png), loaded when first used
D.Icons = setmetatable({}, {
    __index = function(icons, name)
        local mat = Material("lovelyhud/" .. name .. ".png", "smooth mips")
        icons[name] = mat
        return mat
    end,
})

------------------------------------------------------------------------
-- Scaling & fonts
------------------------------------------------------------------------

local scale = 1
local fontScale
local fontHeights = {}

-- Converts pixels at 1080p into actual screen pixels
function D.S(px)
    return math.Round(px * scale)
end

function D.GetScale()
    return scale
end

local function CreateFonts()
    fontScale = LovelyHud.Config.Scale
    scale = math.max(ScrH() / 1080, 0.5) * fontScale
    fontHeights = {}

    local S = D.S
    surface.CreateFont("LovelyHud_Title",   { font = "Roboto", size = S(21), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_Small",   { font = "Roboto", size = S(16), weight = 400, extended = true })
    surface.CreateFont("LovelyHud_Value",   { font = "Roboto", size = S(17), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_Ammo",    { font = "Roboto", size = S(46), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_Reserve", { font = "Roboto", size = S(22), weight = 400, extended = true })
    surface.CreateFont("LovelyHud_Editor",  { font = "Roboto", size = S(16), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_Big",     { font = "Roboto", size = S(26), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_BigM",    { font = "Roboto", size = S(21), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_Caption", { font = "Roboto", size = S(13), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_Close",   { font = "Roboto", size = S(32), weight = 400, extended = true })
    surface.CreateFont("LovelyHud_Chat",    { font = "Roboto", size = S(18), weight = 400, extended = true })
    surface.CreateFont("LovelyHud_Place",   { font = "Roboto", size = S(40), weight = 700, extended = true })

    -- smaller versions for the minimal style
    surface.CreateFont("LovelyHud_TitleM",   { font = "Roboto", size = S(16), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_SmallM",   { font = "Roboto", size = S(13), weight = 400, extended = true })
    surface.CreateFont("LovelyHud_ValueM",   { font = "Roboto", size = S(14), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_AmmoM",    { font = "Roboto", size = S(30), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_ReserveM", { font = "Roboto", size = S(16), weight = 400, extended = true })
end

-- Recreates the fonts when the scale setting changed (e.g. after editing the config)
function D.UpdateFonts()
    if LovelyHud.Config.Scale ~= fontScale then CreateFonts() end
end

CreateFonts()
hook.Add("OnScreenSizeChanged", "LovelyHud_Fonts", CreateFonts)

-- Measured here because draw.GetFontHeight keeps stale values after a resolution change
function D.FontHeight(font)
    if not fontHeights[font] then
        surface.SetFont(font)
        local _, h = surface.GetTextSize("W")
        fontHeights[font] = h
    end

    return fontHeights[font]
end

------------------------------------------------------------------------
-- Text
------------------------------------------------------------------------

function D.Text(str, font, x, y, color, alignX, alignY)
    return draw.SimpleText(str, font, x, y, color, alignX or TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_TOP)
end

function D.TextWidth(str, font)
    surface.SetFont(font)
    return (surface.GetTextSize(str))
end

-- string.upper only knows A to Z: this also makes capitals of ä, é, ø and the like (ß becomes SS)
function D.Upper(str)
    return (string.gsub(string.upper(str), "\195([\159-\190])", function(c)
        local byte = string.byte(c)
        if byte == 159 then return "SS" end
        if byte >= 160 and byte ~= 183 then return "\195" .. string.char(byte - 32) end -- (183 is ÷)
    end))
end

-- Shortens text with "…" until it fits into maxW pixels
function D.FitText(str, font, maxW)
    if D.TextWidth(str, font) <= maxW then return str end

    while #str > 0 do
        str = string.sub(str, 1, (utf8.offset(str, -1) or #str) - 1)
        if D.TextWidth(str .. "…", font) <= maxW then break end
    end

    return str .. "…"
end

-- Lines that fit into maxW: words wrap, "\n" starts a new line. With maxLines, the rest is cut
-- and the last line ends with "…".
function D.Wrap(text, font, maxW, maxLines)
    local lines = {}
    for paragraph in string.gmatch(text .. "\n", "(.-)\n") do
        local line = ""
        for word in string.gmatch(paragraph, "%S+") do
            local try = line == "" and word or line .. " " .. word
            if line ~= "" and D.TextWidth(try, font) > maxW then
                lines[#lines + 1] = line
                line = word
            else
                line = try
            end
        end
        lines[#lines + 1] = line
    end
    while #lines > 1 and lines[#lines] == "" do lines[#lines] = nil end

    local cut = maxLines and #lines > maxLines
    if cut then
        for i = #lines, maxLines + 1, -1 do lines[i] = nil end
    end
    for i, line in ipairs(lines) do lines[i] = D.FitText(line, font, maxW) end -- words longer than a line
    if cut and not string.find(lines[maxLines], "…", 1, true) then
        lines[maxLines] = D.FitText(lines[maxLines] .. "…", font, maxW)
    end
    return lines
end

------------------------------------------------------------------------
-- Shapes
------------------------------------------------------------------------

-- draw.RoundedBox draws its corners from tiny 8 and 16 pixel textures, which turns small
-- corners into 45° bevels. This one uses a large, smoothed quarter circle for every size.
local corner = Material("lovelyhud/corner.png", "smooth mips")

function D.RoundedBox(radius, x, y, w, h, color)
    if corner:IsError() then return draw.RoundedBox(radius, x, y, w, h, color) end -- not downloaded

    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local r = math.max(math.min(math.Round(radius), math.floor(w / 2), math.floor(h / 2)), 0)

    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    if r == 0 then
        surface.DrawRect(x, y, w, h)
        return
    end

    surface.DrawRect(x + r, y, w - r * 2, h)
    surface.DrawRect(x, y + r, r, h - r * 2)
    surface.DrawRect(x + w - r, y + r, r, h - r * 2)

    -- the same corner four times, mirrored
    surface.SetMaterial(corner)
    surface.DrawTexturedRectUV(x, y, r, r, 0, 0, 1, 1)
    surface.DrawTexturedRectUV(x + w - r, y, r, r, 1, 0, 0, 1)
    surface.DrawTexturedRectUV(x, y + h - r, r, r, 0, 1, 1, 0)
    surface.DrawTexturedRectUV(x + w - r, y + h - r, r, r, 1, 1, 0, 0)
end

-- Rounded bar that still looks clean when it's very narrow
function D.Pill(x, y, w, h, color)
    if w <= 0 then return end
    D.RoundedBox(math.floor(math.min(w, h) / 2), x, y, w, h, color)
end

local shadow = Color(0, 0, 0, 90)

-- Box with a soft shadow
function D.Box(x, y, w, h, radius, color)
    D.RoundedBox(radius, x, y + D.S(3), w, h, shadow)
    D.RoundedBox(radius, x, y, w, h, color)
end

------------------------------------------------------------------------
-- Shapes for the styles (cl_styles.lua): cut corners, slanted boxes, smooth diagonal lines
------------------------------------------------------------------------

-- Half a square, smooth along its diagonal. Like corner.png the bottom right is solid.
local chamfer = Material("lovelyhud/chamfer.png", "smooth mips")
-- A soft line across the middle third, turned for smooth diagonal lines
local lineMat = Material("lovelyhud/line.png", "smooth mips")

-- Box with corners cut off at 45°. tl, tr, br, bl: which corners get cut.
function D.CutBox(x, y, w, h, cut, color, tl, tr, br, bl)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local c = math.max(math.min(math.Round(cut), math.floor(w / 2), math.floor(h / 2)), 0)

    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    if c == 0 or chamfer:IsError() then
        surface.DrawRect(x, y, w, h)
        return
    end

    surface.DrawRect(x, y + c, w, h - c * 2)
    surface.DrawRect(x + c, y, w - c * 2, c)
    surface.DrawRect(x + c, y + h - c, w - c * 2, c)

    -- every corner: a square, or the same half square mirrored where it's cut
    surface.SetMaterial(chamfer)
    local function Corner(cx, cy, cutHere, u0, v0, u1, v1)
        if cutHere then
            surface.DrawTexturedRectUV(cx, cy, c, c, u0, v0, u1, v1)
        else
            surface.DrawRect(cx, cy, c, c)
        end
    end
    Corner(x, y, tl, 0, 0, 1, 1)
    Corner(x + w - c, y, tr, 1, 0, 0, 1)
    Corner(x, y + h - c, bl, 0, 1, 1, 0)
    Corner(x + w - c, y + h - c, br, 1, 1, 0, 0)
end

-- Straight or diagonal line, smooth at any angle
function D.Line(x1, y1, x2, y2, thickness, color)
    local dx, dy = x2 - x1, y2 - y1
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 0.5 then return end

    surface.SetMaterial(lineMat)
    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    surface.DrawTexturedRectRotated((x1 + x2) / 2, (y1 + y2) / 2, length, thickness * 3, -math.deg(math.atan2(dy, dx)))
end

-- The outline of D.CutBox
function D.CutOutline(x, y, w, h, cut, color, tl, tr, br, bl)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local c = math.max(math.min(math.Round(cut), math.floor(w / 2), math.floor(h / 2)), 0)
    local ctl, ctr, cbr, cbl = tl and c or 0, tr and c or 0, br and c or 0, bl and c or 0

    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    surface.DrawRect(x + ctl, y, w - ctl - ctr, 1)
    surface.DrawRect(x + cbl, y + h - 1, w - cbl - cbr, 1)
    surface.DrawRect(x, y + ctl, 1, h - ctl - cbl)
    surface.DrawRect(x + w - 1, y + ctr, 1, h - ctr - cbr)

    if tl and c > 0 then D.Line(x + 0.5, y + c, x + c, y + 0.5, 1, color) end
    if tr and c > 0 then D.Line(x + w - c, y + 0.5, x + w - 0.5, y + c, 1, color) end
    if br and c > 0 then D.Line(x + w - 0.5, y + h - c, x + w - c, y + h - 0.5, 1, color) end
    if bl and c > 0 then D.Line(x + c, y + h - 0.5, x + 0.5, y + h - c, 1, color) end
end

-- Parallelogram leaning to the right: its top edge sits k pixels further right than its bottom
function D.SkewBox(x, y, w, h, k, color)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    k = math.Round(math.min(k, w / 2))

    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    if k <= 0 or chamfer:IsError() then
        surface.DrawRect(x, y, w, h)
        return
    end

    surface.DrawRect(x + k, y, w - k * 2, h)
    surface.SetMaterial(chamfer)
    surface.DrawTexturedRectUV(x, y, k, h, 0, 0, 1, 1)         -- left end, solid towards the bottom right
    surface.DrawTexturedRectUV(x + w - k, y, k, h, 1, 1, 0, 0) -- right end, solid towards the top left
end

function D.Icon(mat, cx, cy, size, color, alpha)
    if mat:IsError() then return end -- icon missing (e.g. not downloaded)

    surface.SetMaterial(mat)
    surface.SetDrawColor(color.r, color.g, color.b, alpha or color.a)
    surface.DrawTexturedRectRotated(cx, cy, size, size, 0)
end

function D.Approach(current, target, speed, dt)
    return Lerp(math.min(dt * speed, 1), current, target)
end

------------------------------------------------------------------------
-- Rounded clipping (avatars and player models with rounded corners)
------------------------------------------------------------------------

local polys = {}

-- A rounded box as a polygon, clockwise like surface.DrawPoly wants it
local function RoundedPoly(w, h, r)
    local key = w .. "x" .. h .. "/" .. r
    if polys[key] then return polys[key] end

    local poly = {}
    local centers = { { w - r, r }, { w - r, h - r }, { r, h - r }, { r, r } }
    for corner, center in ipairs(centers) do
        for step = 0, 6 do
            local angle = math.rad(-90 + (corner - 1) * 90 + step * 15)
            poly[#poly + 1] = { x = center[1] + math.cos(angle) * r, y = center[2] + math.sin(angle) * r }
        end
    end
    polys[key] = poly
    return poly
end

-- Calls paint(...) and lets it show only inside a rounded box (w × h at the panel's top left).
-- Works for 2D and for 3D models: the shape goes into the stencil buffer first.
function D.ClipRounded(w, h, r, paint, ...)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)

    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(RoundedPoly(w, h, r))

    -- KEEP everywhere: a model hiding parts of itself mustn't punch holes into the mask
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    paint(...)

    render.SetStencilEnable(false)
    render.ClearStencil()
end

