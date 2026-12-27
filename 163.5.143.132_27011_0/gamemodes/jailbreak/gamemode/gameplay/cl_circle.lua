-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/cl_circle.lua
-- Smooth circles for what is drawn in Lua (squad markers, pings). draw.RoundedBox gives jagged edges on
-- small sizes; these use an antialiased circle texture (content/materials/jailbreak/circle.png, ring.png)
-- with mipmaps, so they stay clean at any size. Falls back to a polygon if the texture is missing.
local CIRCLE = Material("jailbreak/circle.png", "smooth mips")
local RING = Material("jailbreak/ring.png", "smooth mips")
local polys = {}

local function Poly(x, y, r)
    local seg = math.Clamp(math.floor(r * 1.5), 16, 64)
    local key = seg
    local unit = polys[key]
    if not unit then
        unit = {}
        for i = 0, seg - 1 do
            local a = math.rad(i / seg * -360)
            unit[#unit + 1] = { math.sin(a), math.cos(a) }
        end
        polys[key] = unit
    end
    local pts = {}
    for i, p in ipairs(unit) do pts[i] = { x = x + p[1] * r, y = y + p[2] * r } end
    draw.NoTexture()
    surface.DrawPoly(pts)
end

-- Textured rects are placed on whole pixels: with an even size around a whole-pixel center, circles of any
-- size drawn on the same x, y are exactly concentric (an odd size put the inner dot half a pixel off).
local function Square(x, y, r)
    local half = math.max(1, math.Round(r))
    return math.Round(x) - half, math.Round(y) - half, half * 2
end

-- Filled circle centered on x, y
function JailBreak:DrawCircle(x, y, r, col)
    surface.SetDrawColor(col)
    if CIRCLE:IsError() then return Poly(x, y, r) end
    local sx, sy, size = Square(x, y, r)
    surface.SetMaterial(CIRCLE)
    surface.DrawTexturedRect(sx, sy, size, size)
end

-- Ring (outline) centered on x, y; its thickness is about 10 % of the radius
function JailBreak:DrawRing(x, y, r, col)
    if RING:IsError() then return end
    surface.SetDrawColor(col)
    local sx, sy, size = Square(x, y, r)
    surface.SetMaterial(RING)
    surface.DrawTexturedRect(sx, sy, size, size)
end

