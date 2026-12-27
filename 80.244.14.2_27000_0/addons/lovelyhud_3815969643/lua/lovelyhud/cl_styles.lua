-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_styles.lua
--[[
    lovelyHud – Styles

    A theme has colors and a style. The style is the shape of things: rounded and soft, or neon
    lines with cut corners like in Cyberpunk, sharp like a military shooter, or slanted like a hero
    shooter. Everything on the HUD draws its boxes, bars, badges and dots through the style:
      Panel(x, y, w, h, radius, fill, line, flat)   a box; line: accent color or nil; flat: no shadow
      Meter(x, y, w, h, frac, ghost, color, ghostColor, track)   a bar filled to frac (and ghost)
      Badge(x, y, w, h, color, radius)              a small label background
      Dot(x, y, size, color)                        a status dot
    upper: labels in capital letters. corners: what the theme's corner setting does (nil = nothing).
]]

local D = LovelyHud.Draw
local S = D.S

local Styles = {}
LovelyHud.Styles = Styles
LovelyHud.StyleOrder = { "soft", "cyberpunk", "tactical", "hero" }

local shadow = Color(0, 0, 0, 90)
local hardShadow = Color(0, 0, 0, 120)
local tick = Color(255, 255, 255, 210)

local tint = Color(0, 0, 0)
local function Tint(color, alpha)
    tint.r, tint.g, tint.b, tint.a = color.r, color.g, color.b, alpha
    return tint
end

local function Rect(x, y, w, h, color)
    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    surface.DrawRect(x, y, w, h)
end

-- A bar in n blocks with gaps between them, filled from the left (the last block partly).
-- block(x, y, w, h, color) draws one block.
local function Blocks(x, y, w, h, n, gap, frac, ghost, color, ghostColor, track, block)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    local size = (w - gap * (n - 1)) / n
    for i = 0, n - 1 do
        local bx = math.Round(x + i * (size + gap))
        local bw = math.Round(x + i * (size + gap) + size) - bx
        block(bx, y, bw, h, track)

        local ghostPart = math.Clamp(ghost * n - i, 0, 1)
        if ghostPart > 0 then block(bx, y, math.Round(bw * ghostPart), h, ghostColor) end
        local part = math.Clamp(frac * n - i, 0, 1)
        if part > 0 then block(bx, y, math.Round(bw * part), h, color) end
    end
end

------------------------------------------------------------------------
-- Soft: lovelyHud's own look
------------------------------------------------------------------------

Styles.soft = {
    label = "Soft",
    description = "Rounded and calm",
    corners = "Roundness",

    Panel = function(x, y, w, h, radius, fill, line, flat)
        if not flat then D.RoundedBox(radius, x, y + S(3), w, h, shadow) end
        D.RoundedBox(radius, x, y, w, h, fill)
    end,

    Meter = function(x, y, w, h, frac, ghost, color, ghostColor, track)
        D.Pill(x, y, w, h, track)
        D.Pill(x, y, math.Round(w * ghost), h, ghostColor)
        D.Pill(x, y, math.Round(w * frac), h, color)
    end,

    Badge = function(x, y, w, h, color, radius)
        D.RoundedBox(radius or math.floor(math.min(w, h) / 2), x, y, w, h, color)
    end,

    Dot = function(x, y, size, color)
        D.RoundedBox(size / 2, x, y, size, size, color)
    end,
}

------------------------------------------------------------------------
-- Cyberpunk: neon frames with cut corners, thin flat bars with a bright tip
------------------------------------------------------------------------

Styles.cyberpunk = {
    label = "Cyberpunk",
    description = "Neon frames and cut corners",
    corners = "Corner cut",
    upper = true,

    Panel = function(x, y, w, h, radius, fill, line, flat)
        local cut = math.min(radius, math.floor(h / 3))
        D.CutBox(x, y, w, h, cut, fill, false, true, false, true)
        if not line then return end

        D.CutOutline(x, y, w, h, cut, Tint(line, 140), false, true, false, true)
        -- brighter brackets on the two corners that aren't cut
        local arm, thick = math.min(S(16), math.floor(w / 4), math.floor(h / 2)), S(2)
        Rect(x, y, arm, thick, line)
        Rect(x, y, thick, arm, line)
        Rect(x + w - arm, y + h - thick, arm, thick, line)
        Rect(x + w - thick, y + h - arm, thick, arm, line)
    end,

    Meter = function(x, y, w, h, frac, ghost, color, ghostColor, track)
        x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
        Rect(x, y, w, h, track)
        local ghostW, fillW = math.Round(w * ghost), math.Round(w * frac)
        if ghostW > 0 then Rect(x, y, ghostW, h, ghostColor) end
        if fillW > 0 then
            Rect(x, y, fillW, h, color)
            Rect(x + fillW - S(2), y - S(2), S(2), h + S(4), tick) -- the bright tip
        end
    end,

    Badge = function(x, y, w, h, color)
        D.CutBox(x, y, w, h, math.floor(h / 3), color, false, true, false, true)
    end,

    Dot = function(x, y, size, color)
        Rect(math.Round(x), math.Round(y), math.Round(size), math.Round(size), color)
    end,
}

------------------------------------------------------------------------
-- Tactical: sharp boxes with a colored edge, bars in blocks (military shooters)
------------------------------------------------------------------------

local frame = Color(255, 255, 255, 16)

Styles.tactical = {
    label = "Tactical",
    description = "Sharp edges, bars in blocks",
    upper = true,

    Panel = function(x, y, w, h, radius, fill, line, flat)
        x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
        Rect(x, y, w, h, fill)
        Rect(x, y, w, 1, frame)
        Rect(x, y + h - 1, w, 1, frame)
        Rect(x + w - 1, y + 1, 1, h - 2, frame)
        if line then Rect(x, y, S(3), h, line) else Rect(x, y + 1, 1, h - 2, frame) end
    end,

    Meter = function(x, y, w, h, frac, ghost, color, ghostColor, track)
        local n = math.Clamp(math.Round(w / S(18)), 4, 14)
        Blocks(x, y, w, h, n, S(2), frac, ghost, color, ghostColor, track, Rect)
    end,

    Badge = function(x, y, w, h, color)
        Rect(math.Round(x), math.Round(y), math.Round(w), math.Round(h), color)
    end,

    Dot = function(x, y, size, color)
        Rect(math.Round(x), math.Round(y), math.Round(size), math.Round(size), color)
    end,
}

------------------------------------------------------------------------
-- Hero: slanted boxes with a hard shadow, bars in slanted blocks (hero shooters)
------------------------------------------------------------------------

local function Slant(h) return math.min(S(10), math.floor(h * 0.2)) end

Styles.hero = {
    label = "Hero",
    description = "Slanted and bold",
    upper = true,

    Panel = function(x, y, w, h, radius, fill, line, flat)
        local k = Slant(h)
        if not flat then D.SkewBox(x + S(4), y + S(4), w, h, k, hardShadow) end
        D.SkewBox(x, y, w, h, k, fill)
        if line then
            -- an accent edge along the bottom, slanted like the box
            local t = S(3)
            D.SkewBox(x, y + h - t, w - k + math.Round(k * t / h), t, math.Round(k * t / h), line)
        end
    end,

    Meter = function(x, y, w, h, frac, ghost, color, ghostColor, track)
        local n = math.Clamp(math.Round(w / S(22)), 4, 12)
        Blocks(x, y, w, h, n, S(3), frac, ghost, color, ghostColor, track, function(bx, by, bw, bh, c)
            D.SkewBox(bx, by, bw, bh, math.min(math.floor(bh * 0.5), math.floor(bw / 2)), c)
        end)
    end,

    Badge = function(x, y, w, h, color)
        D.SkewBox(x, y, w, h, math.floor(h * 0.3), color)
    end,

    Dot = function(x, y, size, color)
        D.SkewBox(x, y, size, size, math.floor(size * 0.3), color)
    end,
}

------------------------------------------------------------------------
-- The style in use
------------------------------------------------------------------------

function LovelyHud.StyleOf(theme)
    return Styles[theme and theme.Style or "soft"] or Styles.soft
end

-- From the theme of the settings in use (the editor's while it's open)
function LovelyHud.CurrentStyle()
    return LovelyHud.StyleOf(LovelyHud.GetTheme(LovelyHud.GetSettings()))
end

function D.Panel(x, y, w, h, radius, fill, line, flat)
    LovelyHud.CurrentStyle().Panel(x, y, w, h, radius, fill, line, flat)
end

function D.Meter(x, y, w, h, frac, ghost, color, ghostColor, track)
    LovelyHud.CurrentStyle().Meter(x, y, w, h, math.Clamp(frac, 0, 1), math.Clamp(ghost, 0, 1), color, ghostColor, track)
end

function D.Badge(x, y, w, h, color, radius)
    LovelyHud.CurrentStyle().Badge(x, y, w, h, color, radius)
end

function D.Dot(x, y, size, color)
    LovelyHud.CurrentStyle().Dot(x, y, size, color)
end

-- Labels (job, weapon, …) in capital letters where the style wants them
function D.Case(text)
    return LovelyHud.CurrentStyle().upper and D.Upper(text) or text
end

