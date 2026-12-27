-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/classes/cl_classes_tools.lua
-- Tools held by the characters of the class menu (cl_classes.lua). No model of them exists
-- in the game, so they are small meshes built here. Drawn by the 3D stage (!lib/cl_stage.lua, held.draw).
-- Coordinates of a tool: x = right, y = up, z = toward the viewer when the character faces him.
-- It is then placed in the world of the pose (rot, off from the palm) and stored relative to the right hand.
local sin, cos, rad, sqrt, pi = math.sin, math.cos, math.rad, math.sqrt, math.pi

local STEEL, DARK, RED, TAPE = { 200, 210, 218 }, { 36, 42, 48 }, { 190, 38, 30 }, { 24, 27, 30 }
local WOOD, OLIVE, SAND, BLUE = { 168, 118, 66 }, { 84, 94, 58 }, { 206, 194, 150 }, { 46, 104, 196 }
local WHITE, GREEN, SCREEN, DIGIT = { 232, 235, 233 }, { 31, 143, 78 }, { 30, 4, 4 }, { 255, 74, 56 }

---------------------------------------------------------------------------
-- Shapes: they fill `tris`, a list of { p1, p2, p3, normal, color, glow }
---------------------------------------------------------------------------
local tris

local function Sub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function Cross(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end
local function Unit(v)
    local l = sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3])
    if l < 1e-9 then return { 0, 0, 1 } end
    return { v[1] / l, v[2] / l, v[3] / l }
end

-- mid: a point inside the shape, so the normal always looks outwards
local function Face(points, color, mid, glow)
    local n = Unit(Cross(Sub(points[2], points[1]), Sub(points[3], points[1])))
    local out = Sub(points[1], mid)
    if n[1] * out[1] + n[2] * out[2] + n[3] * out[3] < 0 then n = { -n[1], -n[2], -n[3] } end
    for i = 2, #points - 1 do tris[#tris + 1] = { points[1], points[i], points[i + 1], n, color, glow } end
end

-- Flat outline (list of { x, y }) given a thickness from z0 to z1
local function Prism(outline, z0, z1, color)
    local front, back, cx, cy = {}, {}, 0, 0
    for i, p in ipairs(outline) do
        front[i], back[i] = { p[1], p[2], z1 }, { p[1], p[2], z0 }
        cx, cy = cx + p[1] / #outline, cy + p[2] / #outline
    end
    local mid = { cx, cy, (z0 + z1) / 2 }
    Face(front, color, mid)
    Face(back, color, mid)
    for i = 1, #outline do
        local j = i % #outline + 1
        Face({ front[i], front[j], back[j], back[i] }, color, mid)
    end
end

local function Box(x, y, z, sx, sy, sz, color, glow)
    local a, b, c = sx / 2, sy / 2, sz / 2
    local mid = { x, y, z }
    local function V(i, j, k) return { x + i * a, y + j * b, z + k * c } end
    for _, s in ipairs({ -1, 1 }) do
        Face({ V(s, -1, -1), V(s, 1, -1), V(s, 1, 1), V(s, -1, 1) }, color, mid, glow)
        Face({ V(-1, s, -1), V(1, s, -1), V(1, s, 1), V(-1, s, 1) }, color, mid, glow)
        Face({ V(-1, -1, s), V(1, -1, s), V(1, 1, s), V(-1, 1, s) }, color, mid, glow)
    end
end

-- Rod from a to b
local function Rod(a, b, radius, sides, color)
    local dir = Unit(Sub(b, a))
    local u = Unit(Cross(dir, math.abs(dir[1]) < .9 and { 1, 0, 0 } or { 0, 1, 0 }))
    local v = Cross(dir, u)
    local ra, rb = {}, {}
    for i = 1, sides do
        local t = i / sides * 2 * pi
        local c, s = cos(t) * radius, sin(t) * radius
        local o = { u[1] * c + v[1] * s, u[2] * c + v[2] * s, u[3] * c + v[3] * s }
        ra[i] = { a[1] + o[1], a[2] + o[2], a[3] + o[3] }
        rb[i] = { b[1] + o[1], b[2] + o[2], b[3] + o[3] }
    end
    local mid = { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }
    Face(ra, color, mid)
    Face(rb, color, mid)
    for i = 1, sides do
        local j = i % sides + 1
        Face({ ra[i], ra[j], rb[j], rb[i] }, color, mid)
    end
end

local function Path(points, radius, sides, color)
    for i = 1, #points - 1 do Rod(points[i], points[i + 1], radius, sides, color) end
end

local function Arc(x, y, z, radius, from, to, steps)
    local out = {}
    for i = 0, steps do
        local t = rad(from + (to - from) * i / steps)
        out[#out + 1] = { x + cos(t) * radius, y + sin(t) * radius, z }
    end
    return out
end

---------------------------------------------------------------------------
-- The tools
---------------------------------------------------------------------------
local SHAPES = {}

function SHAPES.lockpicks()
    for i, deg in ipairs({ -18, 0, 18 }) do
        local s, c = sin(rad(deg)), cos(rad(deg))
        local function P(along, side) return { s * along + c * (side or 0), c * along - s * (side or 0), (i - 2) * .12 } end
        Rod(P(-1.9), P(1.1), .3, 8, DARK)
        Rod(P(1), P(6.6), .14, 8, STEEL)
        Rod(P(6.5), P(6.8, .8), .13, 8, STEEL) -- hooked tip
    end
    Path(Arc(0, -2.4, 0, .75, 0, 360, 16), .1, 6, STEEL)
end

-- Seven segments of a digit: top, top right, bottom right, bottom, bottom left, top left, middle
local DIGITS = { [0] = "1111110", [5] = "1011011" }
local function Digit(n, x, y, z)
    local w, h, t = .5, .95, .1
    local spots = { { 0, h / 2, w, t }, { w / 2, h / 4, t, h / 2 }, { w / 2, -h / 4, t, h / 2 }, { 0, -h / 2, w, t },
        { -w / 2, -h / 4, t, h / 2 }, { -w / 2, h / 4, t, h / 2 }, { 0, 0, w, t } }
    for i, s in ipairs(spots) do
        if string.sub(DIGITS[n], i, i) == "1" then Box(x + s[1], y + s[2], z, s[3], s[4], .06, DIGIT, true) end
    end
end

function SHAPES.bomb()
    for i = -1, 1 do
        for j = 0, 1 do Rod({ i * 2.1, -4.5, j * 2.1 }, { i * 2.1, 4.5, j * 2.1 }, 1.05, 14, RED) end
    end
    for _, y in ipairs({ -2.7, 2.7 }) do Box(0, y, 1.05, 6.6, 1, 4.5, TAPE) end
    Box(0, 0, 3.9, 4.6, 3.2, 1.3, DARK)
    Box(0, .4, 4.57, 3.4, 1.5, .06, SCREEN)
    Digit(0, -.95, .4, 4.62)
    Box(-.32, .62, 4.62, .12, .12, .06, DIGIT, true)
    Box(-.32, .18, 4.62, .12, .12, .06, DIGIT, true)
    Digit(0, .3, .4, 4.62)
    Digit(5, 1.15, .4, 4.62)
    for _, wire in ipairs({ { -1.6, { 216, 52, 42 } }, { 1.6, { 60, 123, 224 } } }) do
        local x = wire[1]
        Path({ { x, 1.2, 4.4 }, { x * 1.2, 2.6, 5 }, { x * 1.3, 3.8, 4.9 }, { x * 1.3, 4.9, 3.6 }, { x * 1.1, 5, 2.2 }, { x * .8, 4.4, 1 } }, .14, 6, wire[2])
    end
end

function SHAPES.medkit()
    local outline = {}
    for _, c in ipairs({ { 4.4, 2.6, 0 }, { -4.4, 2.6, 90 }, { -4.4, -2.6, 180 }, { 4.4, -2.6, 270 } }) do
        for i = 0, 4 do
            local t = rad(c[3] + i * 22.5)
            outline[#outline + 1] = { c[1] + cos(t), c[2] + sin(t) }
        end
    end
    Prism(outline, -2, 2, WHITE)
    Box(0, 1.6, 0, 10.9, .14, 4.08, DARK) -- lid
    Box(0, -.4, 2.02, 3.4, 1.1, .1, GREEN)
    Box(0, -.4, 2.02, 1.1, 3.4, .1, GREEN)
    Path(Arc(0, 3.6, 0, 1.7, 0, 180, 10), .32, 8, DARK)
end

-- Claw hammer: wooden handle, steel head
function SHAPES.hammer()
    Rod({ 0, -4, 0 }, { 0, 8, 0 }, .5, 10, WOOD)
    Rod({ 0, -4.2, 0 }, { 0, .8, 0 }, .62, 10, DARK)
    Box(0, 8.4, 0, 1.7, 1.7, 1.5, STEEL)
    Rod({ .8, 8.4, 0 }, { 3.2, 8.4, 0 }, .75, 12, STEEL)
    Rod({ 3.1, 8.4, 0 }, { 3.8, 8.4, 0 }, 1.05, 12, STEEL)
    for _, z in ipairs({ -.42, .42 }) do
        Path({ { -.7, 8.5, z }, { -2, 8.7, z * 1.2 }, { -3.1, 8.2, z * 1.6 }, { -3.8, 7.2, z * 1.9 } }, .34, 6, STEEL)
    end
end

-- Open wrench
function SHAPES.wrench()
    Prism({ { -.65, -4.5 }, { .65, -4.5 }, { .8, 8 }, { -.8, 8 } }, -.3, .3, STEEL)
    for _, end_ in ipairs({ { -5, -1, .8 }, { 9, 1, 1.15 } }) do
        local y, up, k = end_[1], end_[2], end_[3]
        Prism({ { -1.1 * k, y - up * k }, { 1.1 * k, y - up * k }, { 1.9 * k, y + up * .2 * k }, { -1.9 * k, y + up * .2 * k } }, -.42, .42, STEEL)
        for _, x in ipairs({ -1, 1 }) do
            Prism({ { x * .8 * k, y + up * .2 * k }, { x * 1.9 * k, y + up * .2 * k }, { x * 1.75 * k, y + up * 1.9 * k }, { x * .8 * k, y + up * 2.1 * k } }, -.42, .42, STEEL)
        end
    end
end

-- One cuff in the hand, the other hanging from the chain
function SHAPES.handcuffs()
    Path(Arc(0, 1.2, 0, 1.9, 0, 360, 18), .27, 6, STEEL)
    Box(0, -.9, 0, 1.5, 1.1, .7, STEEL)
    for i = 0, 2 do
        if i % 2 == 0 then Path(Arc(0, -1.8 - i * .75, 0, .42, 0, 360, 8), .13, 5, STEEL)
        else Rod({ 0, -1.35 - i * .75, 0 }, { 0, -2.25 - i * .75, 0 }, .2, 6, STEEL) end
    end
    Box(0, -4.5, 0, 1.5, 1.1, .7, STEEL)
    Path(Arc(0, -6.6, 0, 1.9, 0, 360, 18), .27, 6, STEEL)
end

-- Riot shield: clear window at eye level, handle behind
function SHAPES.shield()
    Prism({ { -7, -13 }, { 7, -13 }, { 8.5, -11 }, { 8.5, 11 }, { 7, 13 }, { -7, 13 }, { -8.5, 11 }, { -8.5, -11 } }, -.3, .3, DARK)
    Box(0, 7, .34, 12.5, 6, .1, STEEL)
    Box(0, 7, .4, 11.3, 4.8, .1, { 96, 124, 146 })
    Box(0, -1.2, .4, 12.5, 2.6, .12, WHITE)
    Box(0, -1.2, .47, 11.5, .5, .1, BLUE)
    for _, x in ipairs({ -7.6, 7.6 }) do Box(x, 0, .3, .7, 21, .5, STEEL) end
end

-- Hand-held metal detector: grip, then the flat paddle
function SHAPES.detector()
    Rod({ 0, -4.5, 0 }, { 0, 1.2, 0 }, .75, 12, DARK)
    Box(0, 1.9, 0, 2, 1.8, 1.3, DARK)
    Box(0, 2, .7, 1, .4, .1, DIGIT, true)
    Prism({ { -1.1, 2.6 }, { 1.1, 2.6 }, { 1.7, 4 }, { 1.7, 11.2 }, { 1.1, 12.2 }, { -1.1, 12.2 }, { -1.7, 11.2 }, { -1.7, 4 } }, -.45, .45, { 226, 170, 40 })
    Prism({ { -1, 4.6 }, { 1, 4.6 }, { 1, 11 }, { -1, 11 } }, -.55, .55, DARK)
end

-- Battering ram: steel tube with two handles
function SHAPES.ram()
    Rod({ -9, 0, 0 }, { 8, 0, 0 }, 1.7, 16, DARK)
    Rod({ 8, 0, 0 }, { 9.6, 0, 0 }, 2.3, 16, STEEL)
    Rod({ -9.5, 0, 0 }, { -8.8, 0, 0 }, 1.9, 16, STEEL)
    for _, x in ipairs({ -3.4, 3.4 }) do Rod({ x, 0, 0 }, { x + .5, 0, 0 }, 1.85, 16, { 226, 170, 40 }) end
    for _, x in ipairs({ -5.5, 2.5 }) do Path({ { x - 1.5, 1.4, 0 }, { x - 1.5, 3.4, 0 }, { x + 1.5, 3.4, 0 }, { x + 1.5, 1.4, 0 } }, .32, 8, STEEL) end
end

-- Rifle magazine, slightly curved, two rounds on top
function SHAPES.magazine()
    local BRASS, last = { 206, 160, 70 }, nil
    for i = 0, 5 do
        local y, x = 3 - i * 1.55, (i * i) * -.09
        if last then Prism({ { last[1] - 1.5, last[2] }, { last[1] + 1.5, last[2] }, { x + 1.5, y }, { x - 1.5, y } }, -.6, .6, i % 2 == 0 and DARK or { 52, 60, 68 }) end
        last = { x, y }
    end
    Box(last[1], last[2] - .2, 0, 3.5, .5, 1.5, STEEL)
    for i = 0, 1 do
        Rod({ -1.3, 3.3 + i * .5, i * .2 }, { .6, 3.3 + i * .5, i * .2 }, .3, 8, BRASS)
        Rod({ .6, 3.3 + i * .5, i * .2 }, { 1.5, 3.3 + i * .5, i * .2 }, .2, 8, { 184, 110, 72 })
    end
end

-- Wooden crate, as on the shelves of the warehouse
function SHAPES.crate()
    local PALE = { 196, 148, 92 }
    Box(0, 0, 0, 9, 7.4, 7.4, WOOD)
    for _, y in ipairs({ -3.2, 0, 3.2 }) do Box(0, y, 0, 9.3, 1.5, 7.7, PALE) end
    for _, x in ipairs({ -4, 4 }) do Box(x, 0, 0, 1.2, 7.8, 8, PALE) end
    Prism({ { -3.4, -2.3 }, { -2.6, -2.9 }, { 3.4, 2.3 }, { 2.6, 2.9 } }, 3.8, 4.1, PALE)
end

-- Megaphone: the wide end up
function SHAPES.megaphone()
    Rod({ 0, -3.6, 0 }, { 0, 0, 0 }, .62, 10, DARK)
    Rod({ 0, .4, -2.4 }, { 0, .4, -1.2 }, 1.1, 14, DARK)
    for i = 0, 5 do Rod({ 0, .4, -1.2 + i * 1.1 }, { 0, .4, -.1 + i * 1.1 }, 1 + i * .42, 16, i % 2 == 0 and WHITE or { 214, 220, 222 }) end
    Rod({ 0, .4, 5.3 }, { 0, .4, 5.9 }, 3.4, 18, { 214, 92, 34 })
    Rod({ 0, .4, 5.9 }, { 0, .4, 5.95 }, 2.9, 18, DARK)
end

-- Guard keycard (same colors as materials/jailbreak/keycard.png)
function SHAPES.keycard()
    Box(0, 0, 0, 4.5, 2.84, .12, WHITE)
    Box(0, 1, .08, 4.5, .84, .04, BLUE)
    Box(-1.4, -.45, .08, 1.1, 1.3, .04, DARK)
    for i = 0, 2 do Box(.85, -.05 - i * .42, .08, 2.1 - i * .4, .16, .04, STEEL) end
end

-- Weapon kit: olive case with a rifle painted on the front
function SHAPES.guncase()
    Box(0, 0, 0, 14, 6.4, 3.4, OLIVE)
    Box(0, 1.5, 0, 14.15, .16, 3.55, DARK)
    for _, x in ipairs({ -4.6, 4.6 }) do Box(x, 1.4, 1.8, 1.1, 1.3, .3, STEEL) end
    for _, x in ipairs({ -6.6, 6.6 }) do Box(x, 0, 0, .9, 6.6, 3.6, DARK) end
    local function Paint(points) Prism(points, 1.72, 1.8, SAND) end
    Paint({ { -4.8, -.4 }, { -4.8, -1.9 }, { -2.4, -1 }, { -2.4, -.2 } })
    Paint({ { -2.4, -.1 }, { -2.4, -1.1 }, { 1.6, -1.1 }, { 1.6, -.1 } })
    Paint({ { 1.6, -.4 }, { 1.6, -.8 }, { 5, -.8 }, { 5, -.4 } })
    Paint({ { -1.6, -1.1 }, { -2, -2.3 }, { -1.2, -2.3 }, { -.9, -1.1 } })
    Paint({ { -.2, -1.1 }, { .3, -2.6 }, { 1.2, -2.4 }, { .8, -1.1 } })
    Path(Arc(0, 3.2, 0, 1.5, 0, 180, 8), .3, 6, DARK)
end

---------------------------------------------------------------------------
-- From a shape to a mesh placed in the right hand
---------------------------------------------------------------------------
local PALM = { 2.676, -1.712, 0 } -- middle of the palm, from the right hand bone (same on every ValveBiped model)
local KEY = Unit({ -.45, -.72, .55 }) -- light, in the world of the pose (x- = his right, y- = forward, z = up)

local function QRot(q, v)
    local x, y, z, w = q[1], q[2], q[3], q[4]
    local tx, ty, tz = 2 * (y * v[3] - z * v[2]), 2 * (z * v[1] - x * v[3]), 2 * (x * v[2] - y * v[1])
    return { v[1] + w * tx + y * tz - z * ty, v[2] + w * ty + z * tx - x * tz, v[3] + w * tz + x * ty - y * tx }
end

-- Turns by rot (degrees: x, then y, then z)
local function Turn(v, rot)
    local x, y, z = v[1], v[2], v[3]
    local c, s = cos(rad(rot[1])), sin(rad(rot[1]))
    y, z = y * c - z * s, y * s + z * c
    c, s = cos(rad(rot[2])), sin(rad(rot[2]))
    x, z = x * c + z * s, -x * s + z * c
    c, s = cos(rad(rot[3])), sin(rad(rot[3]))
    return { x * c - y * s, x * s + y * c, z }
end

-- Triangles relative to the right hand bone, light already in the colors. tool = { shape, rot, off, scale }, pose = its pose.
function JailBreak:ClassToolTriangles(tool, pose)
    tris = {}
    SHAPES[tool.shape]()
    local list = tris
    tris = nil

    local hand = self.Stage.Solve(pose).world.R_Hand
    local inv = { -hand.q[1], -hand.q[2], -hand.q[3], hand.q[4] }
    local rot, off, scale = tool.rot or { 0, 0, 0 }, tool.off or { 0, 0, 0 }, tool.scale or 1
    local palm = QRot(hand.q, PALM)
    local function ToHand(p)
        local v = Turn({ p[1] * scale, p[2] * scale, p[3] * scale }, rot)
        return QRot(inv, { v[1] + palm[1] + off[1], v[2] + palm[2] + off[2], v[3] + palm[3] + off[3] })
    end

    local out = {}
    for _, t in ipairs(list) do
        local n, c = Turn(t[4], rot), t[5]
        local light = t[6] and 1 or .42 + .58 * math.max(0, n[1] * KEY[1] + n[2] * KEY[2] + n[3] * KEY[3])
        for i = 1, 3 do out[#out + 1] = { ToHand(t[i]), c[1] * light, c[2] * light, c[3] * light } end
    end
    return out
end

-- Returns the function given to the stage: draw(matrix of the right hand, light of the character)
local material
function JailBreak:ClassToolDraw(tool, pose)
    material = material or CreateMaterial("jb_class_tool", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$nocull"] = 1 })
    local verts = {}
    for i, v in ipairs(self:ClassToolTriangles(tool, pose)) do
        verts[i] = { pos = Vector(v[1][1], v[1][2], v[1][3]), color = Color(v[2], v[3], v[4]), u = 0, v = 0 }
    end
    local shape = Mesh(material)
    shape:BuildFromTriangles(verts)

    local function Draw(matrix, light)
        local k = math.Clamp(.3 + light * .6, 0, 1)
        material:SetVector("$color", Vector(k, k, k))
        render.SetMaterial(material)
        cam.PushModelMatrix(matrix)
        shape:Draw()
        cam.PopModelMatrix()
    end
    return Draw, function() shape:Destroy() end
end

