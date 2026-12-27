-- oink.industries
-- lua source: lua/voice_studio/cl_studio_draw.lua
--------------------------------------------------------------------------------
-- Voice Studio: drawing the Icon Studio's icons (1.22.0)
-- An icon is a recipe of parts (sh_studio.lua): this file draws one anywhere, above heads (cl_hud.lua's HUDPaint), in
-- the pickers' tiles and in the Icon Studio's preview. The sizes come from the browser mockup the owner chose
-- (icon_studio_design_mockup.html): a part's unit S is the icon size times the part's size, so a "Studio bubble" frame
-- of size 1 is exactly as big as the built-in bubble.
-- Every part is turned, stretched and flipped here in Lua and drawn as polygons (surface.DrawPoly): DrawPoly draws
-- nothing for corners that go anticlockwise on the screen, and a flip makes them anticlockwise, so every polygon's
-- corners are put clockwise after the turn. Pictures are textured polygons, so they turn too. Only letters (text) and
-- the Steam picture (an AvatarImage panel) use a matrix; in a menu they need the panel's screen place (ox, oy).
--------------------------------------------------------------------------------
local VS = VoiceStudio
local ST = VS.Studio
VS.StudioDraw = VS.StudioDraw or {}
local SD = VS.StudioDraw
SD.WHEN_MODE = { whisper = 1, normal = 2, shout = 3 } -- a part's "Shows" (when): the voice mode it shows in (1.24.0: normal)

local sin, cos, abs, floor, min, max, sqrt, pi = math.sin, math.cos, math.abs, math.floor, math.min, math.max, math.sqrt, math.pi
local TAU = pi * 2

-- The part being drawn: its middle on the screen, its turn, its stretch with the flip, and its colouring. mono: every
-- colour becomes this one (the dark shadow copy, the glow), with alpha times monoA.
local T = { ox = 0, oy = 0, c = 1, s = 0, fx = 1, fy = 1, light = 1, alpha = 1, mono = nil, monoA = 1 }
local DARK_SHADOW = { 8, 10, 14 }

-- What a draw has pushed or turned off and not put back yet (1.22.0), so SD.Reset can put it back when a draw stops
-- half way (a Lua error): model matrices, texture filters, clipping (and how it was), the scissor, the alpha multiplier
-- (as it was). frame: the frame of the last push (what is left over from an earlier frame the game may have dropped
-- already). busy: a draw (SD.DrawSquare) is under way.
local DS = { mats = 0, mags = 0, mins = 0, clip = false, clipWas = false, scissor = false, am = nil, frame = -1, busy = false }
local function PushMatrix(m)
    cam.PushModelMatrix(m)
    DS.mats, DS.frame = DS.mats + 1, FrameNumber()
end
local function PopMatrix()
    cam.PopModelMatrix()
    DS.mats = DS.mats - 1
end
-- Text scaled down by a matrix: a smoother filter for its font page (else the letters look jagged and shimmer), and
-- clipping off (the game clips text at the place it is given, before the matrix moves it: around 0, 0). (1.22.0) The
-- painted panel's visible area (its own edges and its scroll lists') becomes the GPU scissor instead, which cuts after
-- the matrix: the letters are cut where the panel's other parts are, not drawn whole over the menu around a tile half
-- scrolled out of its list. Read before clipping goes off, with surface.GetScissorRect (as GMod's DModelPanel: no
-- table) or else GetPanelPaintState; neither there: no scissor. Clipping that was off already (the caller's choice)
-- gets none either. inPanel: only for a draw in a panel (it gives its screen place): over heads on the HUD there is no
-- list to be cut to, and nothing is read or set there in every frame.
local function TextOn(inPanel)
    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    DS.mags, DS.frame = DS.mags + 1, FrameNumber()
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
    DS.mins = DS.mins + 1
    local on, l, t, r, b = false, 0, 0, 0, 0
    if inPanel then
        if surface.GetScissorRect then
            on, l, t, r, b = surface.GetScissorRect()
        elseif surface.GetPanelPaintState then
            local ps = surface.GetPanelPaintState()
            if ps then on, l, t, r, b = ps.scissor_enabled, ps.scissor_left, ps.scissor_top, ps.scissor_right, ps.scissor_bottom end
        end
    end
    DS.clipWas = DisableClipping(true)
    DS.clip = true
    if on and not DS.clipWas then
        render.SetScissorRect(l, t, r, b, true)
        DS.scissor = true
    end
end
local function TextOff()
    DisableClipping(DS.clipWas)
    DS.clip = false
    if DS.scissor then
        render.SetScissorRect(0, 0, 0, 0, false)
        DS.scissor = false
    end
    render.PopFilterMin()
    DS.mins = DS.mins - 1
    render.PopFilterMag()
    DS.mags = DS.mags - 1
end

-- Reused corner tables for DrawPoly, one set per corner count
local POOL = {}
local function Buf(n)
    local b = POOL[n]
    if not b then
        b = {}
        for i = 1, n do b[i] = { x = 0, y = 0, u = 0, v = 0 } end
        POOL[n] = b
    end
    return b
end
local PX, PY, PU, PV = {}, {}, {}, {}

-- (1.26.0, the owner: "is it a bug in the 'fades'?") A part that fades with the voice (react "fades": see-through) was
-- drawn piece by piece, each piece see-through, so the pieces under others showed through: a thought cloud's inner
-- circles, a frame's edge under its inside, the dark shadow under the part. Now such a part's polygons are written
-- down first (REC_ON: Flush keeps them in REC with the colour Col set last, CR - CA) and drawn after, the top one
-- first, each screen pixel only once (the stencil: a pixel drawn is marked, a marked one is left): the part fades as
-- one piece, as if drawn whole and then made see-through.
local REC, REC_N, REC_ON = {}, 0, false
local CR, CG, CB, CA = 255, 255, 255, 255
local function Keep(b, n)
    if CA <= 0 then return end -- (an invisible piece hides nothing under it)
    REC_N = REC_N + 1
    local e = REC[REC_N]
    if not e then
        e = { n = 0 }
        REC[REC_N] = e
    end
    e.n, e.r, e.g, e.b, e.a = n, CR, CG, CB, CA
    for i = 1, n do
        local p = b[i]
        e[2 * i - 1], e[2 * i] = p.x, p.y
    end
end

-- (1.29.1) While TRACE is a list, nothing is drawn: every polygon only leaves its top edge there, the highest y at each of
-- the list's places across the icon (THE HAT'S PLACE below asks for it)
local TRACE
local function Trace(b, n)
    local x0, step = TRACE.x, TRACE.step
    for i = 1, n do
        local p, q = b[i], b[i % n + 1]
        if p.x > q.x then p, q = q, p end
        local dx = q.x - p.x
        for k = max(0, math.ceil((p.x - x0) / step)), min(TRACE.cols, floor((q.x - x0) / step)) do
            local y = (dx > 0) and (p.y + (q.y - p.y) * (x0 + k * step - p.x) / dx) or min(p.y, q.y)
            if not TRACE[k] or y < TRACE[k] then TRACE[k] = y end
        end
    end
end

-- Draws the n points in PX / PY (pixels around the part's middle) as one convex polygon (or a fan from point 1),
-- turned, stretched and moved; uv: PU / PV hold the texture places
local function Flush(n, uv)
    if n < 3 then return end
    local b = Buf(n)
    local ox, oy, c, s, fx, fy = T.ox, T.oy, T.c, T.s, T.fx, T.fy
    for i = 1, n do
        local x, y = PX[i] * fx, PY[i] * fy
        local p = b[i]
        p.x, p.y = ox + x * c - y * s, oy + x * s + y * c
        if uv then p.u, p.v = PU[i], PV[i] end
    end
    local area = 0
    for i = 1, n do
        local p, q = b[i], b[i % n + 1]
        area = area + p.x * q.y - q.x * p.y
    end
    if area < 0 then
        -- anticlockwise on the screen: the corners the other way round, the first one kept where it is (a fan's middle
        -- must stay first: the game draws a polygon as a fan from its first corner). Only the tables move.
        local i, j = 2, n
        while i < j do
            b[i], b[j] = b[j], b[i]
            i, j = i + 1, j - 1
        end
    end
    if TRACE then return Trace(b, n) end
    if REC_ON and not uv then return Keep(b, n) end -- (a fading part: drawn after, as one piece)
    surface.DrawPoly(b)
end

-- Draws the polygons kept since REC_ON (a fading part) as one piece: the last kept (the top one) first, and every
-- pixel only by the first polygon that reaches it (the stencil marks what is drawn)
local function OnePiece()
    REC_ON = false
    if REC_N == 0 then return end
    draw.NoTexture()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    for i = REC_N, 1, -1 do
        local e = REC[i]
        local n = e.n
        local b = Buf(n)
        for k = 1, n do
            local p = b[k]
            p.x, p.y = e[2 * k - 1], e[2 * k]
        end
        surface.SetDrawColor(e.r, e.g, e.b, e.a)
        surface.DrawPoly(b)
    end
    render.SetStencilEnable(false)
    REC_N = 0
end

local function Col(r, g, b, a)
    a = (a or 255) * T.alpha
    local m = T.mono
    if m then
        CR, CG, CB, CA = m[1], m[2], m[3], a * T.monoA
    else
        local l = T.light
        CR, CG, CB, CA = r * l, g * l, b * l, a
    end
    surface.SetDrawColor(CR, CG, CB, CA)
end

-- "#RRGGBB" -> { r, g, b }, remembered (the colour panel makes many while it is dragged, so the list starts over)
local HEX, HEX_N = {}, 0
local function Rgb(h)
    local c = HEX[h]
    if not c then
        if HEX_N > 400 then HEX, HEX_N = {}, 0 end
        c = { tonumber(string.sub(h, 2, 3), 16) or 255, tonumber(string.sub(h, 4, 5), 16) or 255, tonumber(string.sub(h, 6, 7), 16) or 255 }
        HEX[h] = c
        HEX_N = HEX_N + 1
    end
    return c
end

-- Shapes, in pixels around the part's middle -----------------------------------------------------------------
local function Tri(x1, y1, x2, y2, x3, y3)
    PX[1], PY[1], PX[2], PY[2], PX[3], PY[3] = x1, y1, x2, y2, x3, y3
    Flush(3)
end
local function Quad(x1, y1, x2, y2, x3, y3, x4, y4)
    PX[1], PY[1], PX[2], PY[2], PX[3], PY[3], PX[4], PY[4] = x1, y1, x2, y2, x3, y3, x4, y4
    Flush(4)
end
local function Rect(x, y, w, h) Quad(x, y, x + w, y, x + w, y + h, x, y + h) end
-- How many corners or pieces a round thing gets (1.22.0): from its radius on the screen (r, in pixels before the
-- stretch, times the stretch) times k, lo - hi. A small ring needs no 24 pieces, and every piece of an arc is a DrawPoly
-- call of its own. A filled round thing's glow and dark shadow copy (mono) get about half, at least 6: only their rim
-- shows beside it. keep: an outline (an arc, a ring): its copies show whole next to the thin line, so they keep every
-- piece (half made a ring's shadow a hexagon beside a rounder ring).
local function Steps(r, k, lo, hi, keep)
    local fx, fy = abs(T.fx), abs(T.fy)
    local n = math.Clamp(math.ceil(r * ((fx > fy) and fx or fy) * k), lo, hi)
    if n ~= n then n = lo end -- (not a number: a size that isn't one)
    if T.mono and not keep then n = max(6, math.ceil(n / 2)) end
    return n
end
-- segs: at most this many corners (28 when not given)
local function Circle(cx, cy, r, segs)
    segs = Steps(r, 1.2, 8, segs or 28)
    for i = 1, segs do
        local a = (i - 1) / segs * TAU
        PX[i], PY[i] = cx + cos(a) * r, cy + sin(a) * r
    end
    Flush(segs)
end
local function Ellipse(cx, cy, rx, ry, rot)
    local cr, sr = cos(rot), sin(rot)
    for i = 1, 18 do
        local a = (i - 1) / 18 * TAU
        local x, y = cos(a) * rx, sin(a) * ry
        PX[i], PY[i] = cx + x * cr - y * sr, cy + x * sr + y * cr
    end
    Flush(18)
end
-- A rounded box: x, y = its top left corner
local CORNER = { { 1, 0 }, { 1, 1 }, { 0, 1 }, { 0, 0 } }
local function RRect(x, y, w, h, r)
    r = max(0, min(r, w / 2, h / 2))
    local steps, n = (r > 6) and 5 or 3, 0
    for k = 1, 4 do
        local cx = (CORNER[k][1] == 1) and (x + w - r) or (x + r)
        local cy = (CORNER[k][2] == 1) and (y + h - r) or (y + r)
        local a0 = (k - 2) * pi / 2 -- -90, 0, 90, 180 degrees: the corners clockwise from the top right
        for j = 0, steps do
            local a = a0 + j / steps * (pi / 2)
            n = n + 1
            PX[n], PY[n] = cx + cos(a) * r, cy + sin(a) * r
        end
    end
    Flush(n)
end
-- A piece of a ring (radii r1 - r2, angles a1 - a2) in small convex pieces (steps: at most this many; lo: at least
-- this many, 6 when not given: a full ring needs more, or a small one is a hexagon)
local function Arc(cx, cy, r1, r2, a1, a2, steps, lo)
    steps = Steps(max(r1, r2), 0.75, lo or 6, steps or 8, true)
    for i = 0, steps - 1 do
        local a, b = a1 + (a2 - a1) * i / steps, a1 + (a2 - a1) * (i + 1) / steps
        local ca, sa, cb, sb = cos(a), sin(a), cos(b), sin(b)
        Quad(cx + ca * r1, cy + sa * r1, cx + ca * r2, cy + sa * r2, cx + cb * r2, cy + sb * r2, cx + cb * r1, cy + sb * r1)
    end
end
local function Seg(x1, y1, x2, y2, th)
    local dx, dy = x2 - x1, y2 - y1
    local len = sqrt(dx * dx + dy * dy)
    if len < 0.01 then return end
    local nx, ny = -dy / len * th / 2, dx / len * th / 2
    Quad(x1 + nx, y1 + ny, x2 + nx, y2 + ny, x2 - nx, y2 - ny, x1 - nx, y1 - ny)
end
-- A line through LX / LY [1..n], th thick (1.22.0: no small circle at every bend any more, half the DrawPoly calls).
-- Each piece is a quad. At a bend the two quads share their corners (a miter) when the miter is at most 2 x half the
-- thickness long (bends up to 120 degrees), so a sharp zigzag corner makes no spike. A sharper bend, or one between
-- pieces too short for their miters (the quad would not be convex: DrawPoly draws a polygon as a fan from its first
-- corner), gets square ends and a triangle that fills its outer corner (a bevel). Every quad is convex: both its ends
-- are the full thickness across, and they lean along it by less than its length.
local LX, LY = {}, {}
local DX, DY, DL, MX, MY = {}, {}, {}, {}, {} -- each piece's direction and length; each point's miter (MX false: square)
local function Line(n, th)
    local h = th / 2
    -- points closer than half the thickness to the one before are left out (they have no clear direction); the line's
    -- end takes the place of the point before it instead
    local k, near = 1, h * h
    for i = 2, n do
        local x, y = LX[i], LY[i]
        local dx, dy = x - LX[k], y - LY[k]
        if dx * dx + dy * dy >= near then
            k = k + 1
            LX[k], LY[k] = x, y
        elseif i == n and k > 1 then
            dx, dy = x - LX[k - 1], y - LY[k - 1]
            if dx * dx + dy * dy >= near then LX[k], LY[k] = x, y end
        end
    end
    if k < 2 then return end
    for i = 1, k - 1 do
        local dx, dy = LX[i + 1] - LX[i], LY[i + 1] - LY[i]
        local l = sqrt(dx * dx + dy * dy)
        DX[i], DY[i], DL[i] = dx / l, dy / l, l
    end
    MX[1], MX[k] = false, false
    for i = 2, k - 1 do
        local sx, sy = -DY[i - 1] - DY[i], DX[i - 1] + DX[i] -- both pieces' sides added: the bend's middle
        local sl = sx * sx + sy * sy -- (4 x the squared cosine of half the bend: at least 1 for a miter of at most 2 x h)
        if sl >= 1 then
            MX[i], MY[i] = sx * 2 * h / sl, sy * 2 * h / sl -- (h across each piece: h / cos(half the bend) long)
        else
            MX[i] = false
        end
    end
    -- a quad whose two ends lean along it by about its length or more would not be convex: square ends there
    local again = true
    while again do
        again = false
        for i = 1, k - 1 do
            local dx, dy = DX[i], DY[i]
            local a0 = MX[i] and (MX[i] * dx + MY[i] * dy) or 0
            local a1 = MX[i + 1] and (MX[i + 1] * dx + MY[i + 1] * dy) or 0
            if abs(a0 - a1) >= 0.9 * DL[i] then
                if MX[i] and (not MX[i + 1] or abs(a0) >= abs(a1)) then MX[i] = false else MX[i + 1] = false end
                again = true
            end
        end
    end
    for i = 1, k - 1 do
        local nx, ny = -DY[i] * h, DX[i] * h
        local ax, ay, bx, by = nx, ny, nx, ny
        if MX[i] then ax, ay = MX[i], MY[i] end
        if MX[i + 1] then bx, by = MX[i + 1], MY[i + 1] end
        local x0, y0, x1, y1 = LX[i], LY[i], LX[i + 1], LY[i + 1]
        Quad(x0 + ax, y0 + ay, x1 + bx, y1 + by, x1 - bx, y1 - by, x0 - ax, y0 - ay)
    end
    -- the bevels: the outer corner of a square bend, on the side it doesn't turn to
    for i = 2, k - 1 do
        if not MX[i] then
            local z = DX[i - 1] * DY[i] - DY[i - 1] * DX[i]
            if z ~= 0 then
                local s = (z > 0) and -h or h
                local x, y = LX[i], LY[i]
                Tri(x, y, x - DY[i - 1] * s, y + DX[i - 1] * s, x - DY[i] * s, y + DX[i] * s)
            end
        end
    end
end
-- A fan from (cx, cy) through FX / FY [1..n]: a shape that can be seen whole from its middle (a star, a heart)
local FX, FY = {}, {}
local function Fan(cx, cy, n)
    PX[1], PY[1] = cx, cy
    for i = 1, n do PX[i + 1], PY[i + 1] = FX[i], FY[i] end
    PX[n + 2], PY[n + 2] = FX[1], FY[1]
    Flush(n + 2)
end
local function Star(cx, cy, r1, r2, n, a0)
    for i = 1, n * 2 do
        local a = a0 + (i - 1) * pi / n
        local r = (i % 2 == 1) and r1 or r2
        FX[i], FY[i] = cx + cos(a) * r, cy + sin(a) * r
    end
    Fan(cx, cy, n * 2)
end
local function Ngon(cx, cy, r, n, a0)
    for i = 1, n do
        local a = a0 + (i - 1) * TAU / n
        PX[i], PY[i] = cx + cos(a) * r, cy + sin(a) * r
    end
    Flush(n)
end
local function Pts(list, k, ox, oy)
    for i, q in ipairs(list) do PX[i], PY[i] = (q[1] + ox) * k, (q[2] + oy) * k end
    Flush(#list)
end
local function TexQuad(x, y, w, h, u0, v0, u1, v1)
    PX[1], PY[1], PU[1], PV[1] = x, y, u0, v0
    PX[2], PY[2], PU[2], PV[2] = x + w, y, u1, v0
    PX[3], PY[3], PU[3], PV[3] = x + w, y + h, u1, v1
    PX[4], PY[4], PU[4], PV[4] = x, y + h, u0, v1
    Flush(4, true)
end
-- A cubic curve's points into FX / FY from index i (steps points, the start not included)
local function Bezier(i, x0, y0, x1, y1, x2, y2, x3, y3, steps)
    for k = 1, steps do
        local u = k / steps
        local a, b, c, d = (1 - u) ^ 3, 3 * u * (1 - u) ^ 2, 3 * u * u * (1 - u), u ^ 3
        FX[i], FY[i] = a * x0 + b * x1 + c * x2 + d * x3, a * y0 + b * y1 + c * y2 + d * y3
        i = i + 1
    end
    return i
end
local function Quadratic(i, x0, y0, x1, y1, x2, y2, steps)
    for k = 1, steps do
        local u = k / steps
        local a, b, c = (1 - u) ^ 2, 2 * u * (1 - u), u * u
        PX[i], PY[i] = a * x0 + b * x1 + c * x2, a * y0 + b * y1 + c * y2
        i = i + 1
    end
    return i
end

-- The parts ------------------------------------------------------------------------------------------------------
local SPK = { { { -0.16, -0.10 }, { 0, -0.10 }, { 0, 0.10 }, { -0.16, 0.10 } }, { { 0, -0.10 }, { 0.16, -0.25 }, { 0.16, 0.25 }, { 0, 0.10 } } }
local MEGA = { { { -0.36, -0.09 }, { -0.16, -0.09 }, { -0.16, 0.09 }, { -0.36, 0.09 } }, { { -0.16, -0.09 }, { 0.14, -0.27 }, { 0.14, 0.27 }, { -0.16, 0.09 } },
    { { 0.14, -0.29 }, { 0.18, -0.29 }, { 0.18, 0.29 }, { 0.14, 0.29 } }, { { -0.30, 0.09 }, { -0.22, 0.09 }, { -0.22, 0.25 }, { -0.30, 0.25 } } }
local PIXEL_SPEAKER = { { 0, 2 }, { 0, 3 }, { 0, 4 }, { 1, 2 }, { 1, 3 }, { 1, 4 }, { 2, 1 }, { 2, 2 }, { 2, 3 }, { 2, 4 }, { 2, 5 }, { 3, 0 }, { 3, 1 }, { 3, 2 }, { 3, 3 }, { 3, 4 }, { 3, 5 }, { 3, 6 } }
local PIXEL_WAVES = { { { 5, 2 }, { 5, 3 }, { 5, 4 } }, { { 6, 1 }, { 7, 2 }, { 7, 3 }, { 7, 4 }, { 6, 5 } }, { { 8, 0 }, { 9, 1 }, { 9, 2 }, { 9, 3 }, { 9, 4 }, { 9, 5 }, { 8, 6 } } }
local CLOUD = { { 0, -0.1, 0.4 }, { -0.38, 0.02, 0.28 }, { 0.38, 0.02, 0.28 }, { -0.17, 0.2, 0.28 }, { 0.19, 0.2, 0.28 } }
local KEYS = { 3, 7, 1, 9, 5, 11, 2, 8, 4, 10, 6, 0 }
local STRAIGHT = { { 0, -32, 32 }, { -12, 12, -36, 36 }, { 0, -20, 20, -40, 40 } }

local function Inside(p)
    local c = Rgb(p.color2)
    Col(c[1], c[2], c[3])
end

local function Frame(p, S, c)
    local k = p.kind
    local e = max(1.5, S / 14)
    if k == "cloud" then
        Col(c[1], c[2], c[3])
        for _, q in ipairs(CLOUD) do Circle(q[1] * S, q[2] * S, q[3] * S + e * 0.6) end
        Inside(p)
        for _, q in ipairs(CLOUD) do Circle(q[1] * S, q[2] * S, max(1, q[3] * S - e * 0.6)) end
        Col(c[1], c[2], c[3])
        Circle(-0.3 * S, 0.52 * S, 0.08 * S, 12)
        Circle(-0.42 * S, 0.68 * S, 0.05 * S, 10)
        return
    end
    if k == "bubble" or k == "chat" then
        -- like the built-in bubble (cl_hud.lua Bubble): the box and its tail in the edge colour, then the inside on top
        local w, h = 1.3 * S, 0.85 * S
        local r, tw, th = (k == "chat" and 0.5 or 0.32) * h, 0.3 * S, 0.22 * S
        local x, y = -w / 2, -0.11 * S - h / 2
        local bottom = y + h
        Col(c[1], c[2], c[3])
        RRect(x, y, w, h, r)
        Tri(-(tw + e * 2.4) / 2, bottom - e, (tw + e * 2.4) / 2, bottom - e, 0, bottom + th)
        Inside(p)
        RRect(x + e, y + e, w - e * 2, h - e * 2, max(0, r - e))
        Tri(-tw / 2, bottom - e - 1, tw / 2, bottom - e - 1, 0, bottom + th - e * 1.4)
        return
    end
    Col(c[1], c[2], c[3])
    if k == "badge" then
        Circle(0, 0, 0.45 * S)
        Inside(p)
        Circle(0, 0, max(1, 0.45 * S - e))
    elseif k == "pill" then
        RRect(-0.55 * S, -0.25 * S, 1.1 * S, 0.5 * S, 0.25 * S)
        Inside(p)
        RRect(-0.55 * S + e, -0.25 * S + e, 1.1 * S - e * 2, 0.5 * S - e * 2, 0.25 * S - e)
    elseif k == "square" then
        RRect(-0.55 * S, -0.55 * S, 1.1 * S, 1.1 * S, 0.22 * S)
        Inside(p)
        RRect(-0.55 * S + e, -0.55 * S + e, 1.1 * S - e * 2, 1.1 * S - e * 2, 0.22 * S - e)
    elseif k == "hex" then
        Ngon(0, 0, 0.62 * S, 6, pi / 6)
        Inside(p)
        Ngon(0, 0, 0.62 * S - e / cos(pi / 6), 6, pi / 6)
    elseif k == "diamond" then
        Ngon(0, 0, 0.7 * S, 4, 0)
        Inside(p)
        Ngon(0, 0, 0.7 * S - e * 1.42, 4, 0)
    elseif k == "burst" then
        Star(0, 0, 0.72 * S, 0.54 * S, 10, 0)
        Inside(p)
        Star(0, 0, 0.72 * S - e * 1.7, 0.54 * S - e * 1.2, 10, 0)
    elseif k == "shield" then
        for pass = 1, 2 do
            local d = (pass == 1) and 0 or e
            local sw, top = 0.56 * S - d, -0.6 * S + d
            PX[1], PY[1], PX[2], PY[2], PX[3], PY[3] = -sw, top, sw, top, sw, 0
            local i = Quadratic(4, sw, 0, sw, 0.42 * S - d, 0, 0.66 * S - d * 1.5, 6)
            i = Quadratic(i, 0, 0.66 * S - d * 1.5, -sw, 0.42 * S - d, -sw, 0, 6)
            Flush(i - 1)
            if pass == 1 then Inside(p) end
        end
    end
end

local function Shape(p, S, c)
    local k = p.kind
    Col(c[1], c[2], c[3])
    if k == "speaker" then
        Pts(SPK[1], S, 0, 0)
        Pts(SPK[2], S, 0, 0)
    elseif k == "classic" then
        -- the game's own speaker picture (like the "Classic GMod" style), as a textured polygon so it can turn
        local m = VS.ClassicTalkMat
        if m and not m:IsError() then
            if not T.mono then surface.SetDrawColor(255 * T.light, 255 * T.light, 255 * T.light, 255 * T.alpha) end
            surface.SetMaterial(m)
            TexQuad(-0.45 * S, -0.45 * S, 0.9 * S, 0.9 * S, 0, 0, 1, 1)
            draw.NoTexture()
        else
            Col(245, 158, 11)
            Pts(SPK[1], S, 0, 0)
            Pts(SPK[2], S, 0, 0)
        end
    elseif k == "pixel" then
        local u = S / 10.5
        for _, q in ipairs(PIXEL_SPEAKER) do Rect((q[1] - 2) * u, (q[2] - 3.5) * u, u + 0.4, u + 0.4) end
    elseif k == "mic" then
        local d = 0.9 * S
        RRect(-0.11 * d, -0.30 * d, 0.22 * d, 0.36 * d, 0.11 * d)
        Arc(0, -0.05 * d, 0.19 * d, 0.245 * d, math.rad(10), math.rad(170), 8)
        Rect(-0.025 * d, 0.19 * d, 0.05 * d, 0.1 * d)
        RRect(-0.12 * d, 0.28 * d, 0.24 * d, 0.05 * d, 0.025 * d)
    elseif k == "megaphone" then
        for _, q in ipairs(MEGA) do Pts(q, 0.9 * S, 0.09, 0) end
    elseif k == "headphones" then
        Arc(0, 0.02 * S, 0.28 * S, 0.36 * S, pi, TAU, 10)
        RRect(-0.4 * S, -0.02 * S, 0.16 * S, 0.3 * S, 0.06 * S)
        RRect(0.24 * S, -0.02 * S, 0.16 * S, 0.3 * S, 0.06 * S)
    elseif k == "radio" then
        RRect(-0.38 * S, -0.12 * S, 0.76 * S, 0.44 * S, 0.08 * S)
        Seg(0.2 * S, -0.12 * S, 0.34 * S, -0.42 * S, 0.05 * S)
        Col(20, 25, 34)
        Circle(-0.14 * S, 0.1 * S, 0.12 * S, 14)
        Rect(0.06 * S, 0.02 * S, 0.2 * S, 0.05 * S)
        Rect(0.06 * S, 0.12 * S, 0.2 * S, 0.05 * S)
    elseif k == "note" then
        Ellipse(-0.18 * S, 0.2 * S, 0.1 * S, 0.08 * S, -0.4)
        Ellipse(0.16 * S, 0.14 * S, 0.1 * S, 0.08 * S, -0.4)
        Rect(-0.12 * S, -0.32 * S, 0.04 * S, 0.52 * S)
        Rect(0.22 * S, -0.38 * S, 0.04 * S, 0.52 * S)
        Quad(-0.12 * S, -0.32 * S, 0.26 * S, -0.38 * S, 0.26 * S, -0.28 * S, -0.12 * S, -0.22 * S)
    elseif k == "heart" then
        FX[1], FY[1] = 0, 0.32 * S
        local i = Bezier(2, 0, 0.32 * S, -0.55 * S, -0.05 * S, -0.28 * S, -0.45 * S, 0, -0.18 * S, 10)
        i = Bezier(i, 0, -0.18 * S, 0.28 * S, -0.45 * S, 0.55 * S, -0.05 * S, 0, 0.32 * S, 9)
        Fan(0, 0.02 * S, i - 1)
    elseif k == "star" then
        Star(0, 0, 0.42 * S, 0.18 * S, 5, -pi / 2)
    end
end

-- Sound lines: n lines, each fading in at its own loudness (like the built-in ones: 0.06, 0.28, 0.52 for three)
local function LineSet(p)
    local n = (p.kind == "pixel") and 3 or min(5, max(3, p.n or 3))
    return n, min(0.23, 0.6 / (n - 1)), (0.22 + (n - 3) * 0.05) / (n - 1)
end
local function Lines(p, S, c, L)
    local k = p.kind
    local n, st, sp = LineSet(p)
    local th = min(0.055, sp * 0.6)
    for i = 0, n - 1 do
        local a = math.Clamp((L - (0.06 + i * st)) / 0.12, 0, 1)
        if a > 0 then
            Col(c[1], c[2], c[3], 255 * a)
            if k == "arcs" or k == "both" then
                local r = (k == "both" and 0.2 or 0.09) + i * sp
                Arc(k == "both" and 0 or -0.19 * S, 0, r * S, (r + th) * S, -0.8378, 0.8378, 6)
                if k == "both" then Arc(0, 0, r * S, (r + th) * S, pi - 0.8378, pi + 0.8378, 6) end
            elseif k == "straight" then
                local an = math.rad(STRAIGHT[n - 2][i + 1])
                local q, bx = 0.9 * S, -0.126 * S
                Seg(bx + cos(an) * 0.05 * q, sin(an) * 0.05 * q, bx + cos(an) * 0.23 * q, sin(an) * 0.23 * q, max(2, 0.065 * q * (n > 3 and 0.8 or 1)))
            elseif k == "pixel" then
                local u = S / 10.5
                for _, q in ipairs(PIXEL_WAVES[i + 1]) do Rect((q[1] - 7.5) * u, (q[2] - 3.5) * u, u + 0.4, u + 0.4) end
            elseif k == "rings" then
                local r = (0.18 + i * 0.09) * S
                Arc(0, 0, r - 0.0175 * S, r + 0.0175 * S, 0, TAU, 24, 10) -- (1.22.0: at least 10 pieces, round when small)
            elseif k == "rays" then
                local r0 = (0.3 + i * 0.07) * S
                for j = 0, 7 do
                    local aj = j * TAU / 8
                    Seg(cos(aj) * r0, sin(aj) * r0, cos(aj) * (r0 + 0.04 * S), sin(aj) * (r0 + 0.04 * S), 0.045 * S)
                end
            else -- dots
                Circle((-0.12 + 0.13 * i) * S, 0, S * (0.035 + 0.012 * i), 12)
            end
        end
    end
end

local function Bars(p, S, c, L, t)
    local k = p.kind
    Col(c[1], c[2], c[3])
    if k == "four" then
        local d = 0.9 * S
        local bw, gap = max(2, 0.1 * d), max(1, 0.06 * d)
        local total = 4 * bw + 3 * gap
        for i = 1, 4 do
            local wv = 0.55 + 0.45 * abs(sin(t * (5 + i * 1.7) + i * 1.3))
            local bh = max(bw, d * (0.12 + 0.42 * L * wv))
            RRect(-total / 2 + (i - 1) * (bw + gap), -bh / 2, bw, bh, bw / 2)
        end
        return
    end
    local n, sp, bw = (k == "six") and 6 or 4, (k == "six") and 0.1 or 0.15, (k == "six") and 0.055 or 0.09
    for j = 0, n - 1 do
        local wv = 0.55 + 0.45 * abs(sin(t * (5 + j * 1.7) + j))
        local x = (j - (n - 1) / 2) * S * sp
        if k == "bounce" then
            Circle(x, S * 0.08 - L * wv * S * 0.25, S * 0.06, 12)
        else
            local h = S * (0.08 + 0.4 * L * wv)
            RRect(x - S * bw / 2, -h / 2, S * bw, h, S * bw / 2)
        end
    end
end

local function Wave(p, S, c, L, t)
    local k = p.kind
    local w, amp = 0.936 * S, 0.221 * S * (0.12 + 0.88 * L)
    Col(c[1], c[2], c[3])
    local n = 0
    if k == "smooth" then
        for i = 0, 14 do
            local f = i / 14
            n = n + 1
            LX[n], LY[n] = -w / 2 + w * f, -amp * sin(f * pi) * sin(f * pi * 3 + t * 7)
        end
    elseif k == "zigzag" then
        for z = 0, 8 do
            n = n + 1
            local y = (z == 0 or z == 8) and 0 or ((z % 2 == 1) and -1 or 1) * amp * sin(z * pi / 8) * (0.7 + 0.3 * sin(t * 9 + z))
            LX[n], LY[n] = -w / 2 + w * z / 8, y
        end
    else -- a heartbeat
        local PULSE = { -0.5, 0, -0.15, 0, -0.07, -1, 0.01, 0.8, 0.09, -0.5, 0.16, 0, 0.5, 0 }
        for i = 1, #PULSE, 2 do
            n = n + 1
            LX[n], LY[n] = PULSE[i] * w * 1.07, PULSE[i + 1] * amp * 1.4
        end
    end
    Line(n, max(2, S / 16))
end

local function Typing(p, S, c, L, t, still)
    local k = p.kind
    if k == "dots" then
        -- light dots grow brighter as they rise, dark dots darker (the white chat bubble's)
        local lum = (0.3 * c[1] + 0.59 * c[2] + 0.11 * c[3]) / 255
        for i = -1, 1 do
            local wv = max(0, sin(t * 5 - (i + 1) * 0.9))
            local f = (lum > 0.5) and (0.65 + 0.35 * wv) or (1 - 0.64 * wv)
            Col(c[1] * f, c[2] * f, c[3] * f)
            Circle(i * 0.24 * S, -wv * S * 0.08, 0.07 * S, 12)
        end
    elseif k == "keyboard" then
        local w, h = 1.2 * S, 0.62 * S
        local e, rad = max(1.5, S / 16), max(2, 0.18 * h)
        Col(c[1], c[2], c[3])
        RRect(-w / 2, -h / 2, w, h, rad)
        Col(16, 19, 26)
        RRect(-w / 2 + e, -h / 2 + e, w - e * 2, h - e * 2, max(0, rad - e))
        local lit = KEYS[floor(t * 7) % 12 + 1]
        local pad, gap = e + 0.05 * w, 0.03 * w
        local kw, kh = (w - pad * 2 - gap * 4) / 5, (h - pad * 2 - gap * 2) / 3
        for q = 0, 11 do
            local kx, ky, kww
            if q < 10 then
                kx, ky, kww = -w / 2 + pad + (q % 5) * (kw + gap), -h / 2 + pad + floor(q / 5) * (kh + gap), kw
            elseif q == 11 then
                kx, ky, kww = -w / 2 + pad + kw + gap, -h / 2 + pad + 2 * (kh + gap), kw * 3 + gap * 2
            end
            if kx then
                if q == lit then Col(56, 189, 248) else Col(165, 173, 184) end
                RRect(kx, ky, kww, kh, min(2, kh / 3))
            end
        end
    else -- a pencil writing a wavy line (its own colours)
        local s = S
        local xl, xr, yb = -0.49 * s, 0.11 * s, 0.16 * s
        -- (1.22.2) still (the Icon Studio's Pause): its line written nearly to the end, so it fills its box (at the
        -- clock's 0 there was no line, the pencil alone at the left end)
        local f = still and 0.9 or (t * 0.7) % 1
        local tx, ty = xl + (xr - xl) * f, yb - sin(f * pi * 4) * s * 0.035
        Col(165, 173, 184)
        local n = 0
        for i = 0, floor(f * 12) do
            n = n + 1
            LX[n], LY[n] = xl + (xr - xl) * i / 12, yb - sin(i / 12 * pi * 4) * s * 0.035
        end
        n = n + 1
        LX[n], LY[n] = tx, ty
        Line(n, max(2, s / 18))
        local nx, ny = 0.643 * s * 0.075, 0.766 * s * 0.075
        local ax, ay = tx + 0.766 * s * 0.12, ty - 0.643 * s * 0.12
        local bx, by = tx + 0.766 * s * 0.42, ty - 0.643 * s * 0.42
        local ex, ey = tx + 0.766 * s * 0.5, ty - 0.643 * s * 0.5
        Col(245, 158, 11)
        Tri(tx, ty, ax + nx, ay + ny, ax - nx, ay - ny)
        Col(241, 243, 246)
        Quad(ax + nx, ay + ny, bx + nx, by + ny, bx - nx, by - ny, ax - nx, ay - ny)
        Col(244, 114, 182)
        Quad(bx + nx, by + ny, ex + nx, ey + ny, ex - nx, ey - ny, bx - nx, by - ny)
    end
end

-- The Steam picture: a ring in the part's colour, the player's own picture cut round inside (like the built-in Avatar)
local AV_MATRIX, AV_MOVE, AV_SCALE, AV_TURN, AV_BACK = Matrix(), Vector(0, 0, 0), Vector(1, 1, 1), Angle(0, 0, 0), Vector(0, 0, 0)
local AV_PX = 128
local function Avatar(p, S, c, ply, ox, oy)
    local d = 0.9 * S
    local e = max(2, S / 12)
    Col(c[1], c[2], c[3])
    Circle(0, 0, d / 2, 32)
    if T.mono then return end
    local r = d / 2 - e
    local av = IsValid(ply) and VS.AvatarOf and VS.AvatarOf(ply)
    if not av then -- no player (a tile, the editor): a stand-in face
        Col(46, 72, 98)
        Circle(0, 0, r, 28)
        Col(213, 222, 232)
        Circle(0, -r * 0.18, r * 0.36, 16)
        Ellipse(0, r * 0.62, r * 0.55, r * 0.32, 0)
        return
    end
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    surface.SetDrawColor(255, 255, 255, 255)
    Circle(0, 0, r, 32)
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    -- the panel: moved to the part's middle, turned and sized by a matrix (the flip is left out: a mirrored face)
    AV_MOVE.x, AV_MOVE.y = T.ox + (ox or 0), T.oy + (oy or 0)
    AV_TURN.y = math.deg(math.atan2(T.s, T.c))
    AV_SCALE.x, AV_SCALE.y = 2 * r / AV_PX * abs(T.fx), 2 * r / AV_PX * abs(T.fy)
    AV_BACK.x, AV_BACK.y = -AV_PX / 2, -AV_PX / 2
    AV_MATRIX:Identity()
    AV_MATRIX:Translate(AV_MOVE)
    AV_MATRIX:Rotate(AV_TURN)
    AV_MATRIX:Scale(AV_SCALE)
    AV_MATRIX:Translate(AV_BACK)
    -- the face fades with the part (react "fades") through the alpha multiplier, which the panel's painting uses
    -- (1.22.0; the HUD's own fade is in the multiplier already)
    local am = surface.GetAlphaMultiplier()
    DS.am, DS.frame = am, FrameNumber()
    surface.SetAlphaMultiplier(am * T.alpha)
    PushMatrix(AV_MATRIX)
    av:PaintManual()
    PopMatrix()
    surface.SetAlphaMultiplier(am)
    DS.am = nil
    draw.NoTexture() -- (the panel leaves its picture as the texture: the next shapes would wear it)
    if T.light < 1 then
        surface.SetDrawColor(0, 0, 0, 255 * (1 - T.light) * T.alpha)
        Circle(0, 0, r, 28)
    end
    render.SetStencilEnable(false)
end

-- Letters: text can't be a polygon, so a matrix turns and sizes it (one big font, scaled down)
local LETTER_PX = 64
surface.CreateFont("VS_StudioLetters", { font = "Roboto", size = LETTER_PX, weight = 800, extended = true, antialias = true })
local TX_MATRIX, TX_MOVE, TX_SCALE, TX_TURN, TX_BACK = Matrix(), Vector(0, 0, 0), Vector(1, 1, 1), Angle(0, 0, 0), Vector(0, 0, 0)
-- Each text's measured size, as half its width (plus a little room) and half its height in the part's unit S, for
-- SD.Ext (1.22.0: Ext runs in the middle of other drawing, so it can't set the font and measure there itself)
local LETTER_EXT, LETTER_N = {}, 0
local function Letters(p, S, c, ox, oy)
    local text = p.text or ""
    if text == "" then return end
    surface.SetFont("VS_StudioLetters")
    local tw, th = surface.GetTextSize(text)
    if tw > 0 and th > 0 then
        local e = LETTER_EXT[text]
        if not e then
            if LETTER_N > 200 then LETTER_EXT, LETTER_N = {}, 0 end
            e = {}
            LETTER_EXT[text], LETTER_N = e, LETTER_N + 1
        end
        e[1], e[2] = 0.5 * tw * 0.46 / LETTER_PX + 0.03, 0.5 * th * 0.46 / LETTER_PX
    end
    local k = 0.46 * S / LETTER_PX
    -- (1.22.0) The game adds the painting panel's screen place (ox, oy) to the text's place before the matrix: the
    -- matrix takes it off again first (TX_BACK), then sizes, turns and moves the text to the part's middle on the
    -- screen: M = move(T.ox + ox, T.oy + oy) x turn x size x move(-ox, -oy). (On the HUD ox, oy are 0.)
    local inPanel = ox ~= nil
    ox, oy = ox or 0, oy or 0
    TX_MOVE.x, TX_MOVE.y = T.ox + ox, T.oy + oy
    TX_TURN.y = math.deg(math.atan2(T.s, T.c))
    TX_SCALE.x, TX_SCALE.y = k * abs(T.fx), k * abs(T.fy)
    TX_BACK.x, TX_BACK.y = -ox, -oy
    TX_MATRIX:Identity()
    TX_MATRIX:Translate(TX_MOVE)
    TX_MATRIX:Rotate(TX_TURN)
    TX_MATRIX:Scale(TX_SCALE)
    TX_MATRIX:Translate(TX_BACK)
    local m, a, l = T.mono, 255 * T.alpha, T.light
    if m then surface.SetTextColor(m[1], m[2], m[3], a * T.monoA) else surface.SetTextColor(c[1] * l, c[2] * l, c[3] * l, a) end
    TextOn(inPanel)
    PushMatrix(TX_MATRIX)
    surface.SetTextPos(-tw / 2, -th / 2)
    surface.DrawText(text)
    PopMatrix()
    TextOff()
    draw.NoTexture() -- (text may leave its font page as the texture)
end

-- A picture or a GIF from a link (VS.StudioPics loads it): its longer side 0.95 S. "One color": the picture's shape
-- in the part's colour (a stencil: the picture's see-through pixels are left out by an alpha-test copy of it).
-- "Only while talking" GIFs keep a clock for each head (P.clocks [player] = { frame, ms }; a tile or the editor without
-- a player: NO_HEAD), so every head's GIF moves with its own voice (1.22.0: one clock for the picture moved every head
-- with the voice of the head drawn first).
local NO_HEAD, WEAK_KEYS = {}, { __mode = "k" }
local function Picture(p, S, c, L, t, ply, still)
    local P = VS.StudioPics and VS.StudioPics.Get(p.url)
    if not (P and P.mat) then return false end
    local w, h = P.fw or P.w or 1, P.fh or P.h or 1
    local d = 0.95 * S
    local dw, dh = d, d
    if w > h then dh = d * h / w else dw = d * w / h end
    local u0, v0, u1, v1 = 0, 0, 1, 1
    if P.count and P.count > 1 then
        local ms = t * 1000
        -- (1.22.2) still: the Icon Studio's Pause, the GIF at its clock t (its first frame), the voice clock not run
        if p.play == "voice" and not still then
            -- the head's clock runs while its voice is heard, at most once a frame (however often the head is drawn:
            -- its glow and dark shadow are drawn too)
            local clocks = P.clocks
            if not clocks then
                clocks = setmetatable({}, WEAK_KEYS)
                P.clocks = clocks
            end
            local key = ply or NO_HEAD
            local ck = clocks[key]
            if not ck then
                ck = { frame = -1, ms = 0 }
                clocks[key] = ck
            end
            local fn = FrameNumber()
            if ck.frame ~= fn then
                ck.frame = fn
                if L >= 0.08 then ck.ms = ck.ms + RealFrameTime() * 1000 end
            end
            ms = ck.ms
        end
        u0, v0, u1, v1 = VS.Gif.FrameUV(P, VS.Gif.FrameAt(P, ms))
    elseif P.count then
        -- (1.22.0) a GIF of one frame: its sheet has the 1 px border around the frame too, so 0 - 1 would draw the
        -- border (the picture smaller, its edge rows twice); a sheet cut before the border still gives 0 - 1
        u0, v0, u1, v1 = VS.Gif.FrameUV(P, 1)
    end
    local mask = (p.tint == "one") and not T.mono and VS.StudioPics.Mask(P)
    if mask then
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        render.OverrideColorWriteEnable(true, false)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mask)
        TexQuad(-dw / 2, -dh / 2, dw, dh, u0, v0, u1, v1)
        render.OverrideColorWriteEnable(false, false)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        draw.NoTexture()
        Col(c[1], c[2], c[3])
        Rect(-dw / 2, -dh / 2, dw, dh)
        render.SetStencilEnable(false)
        return true
    end
    if T.mono then
        Col(255, 255, 255)
    else
        local l = T.light
        surface.SetDrawColor(255 * l, 255 * l, 255 * l, 255 * T.alpha)
    end
    surface.SetMaterial(P.mat)
    TexQuad(-dw / 2, -dh / 2, dw, dh, u0, v0, u1, v1)
    draw.NoTexture()
    return true
end

local function Body(p, S, c, L, t, ply, ox, oy, still)
    local ty = p.type
    if ty == "frame" then Frame(p, S, c)
    elseif ty == "shape" then Shape(p, S, c)
    elseif ty == "lines" then Lines(p, S, c, L)
    elseif ty == "bars" then Bars(p, S, c, L, t)
    elseif ty == "wave" then Wave(p, S, c, L, t)
    elseif ty == "typing" then Typing(p, S, c, L, t, still)
    elseif ty == "avatar" then Avatar(p, S, c, ply, ox, oy)
    elseif ty == "letters" then Letters(p, S, c, ox, oy)
    elseif ty == "picture" then Picture(p, S, c, L, t, ply, still)
    end
end

-- Whisper / shout colours: pale while whispering, orange while shouting (shapes a softer orange, like the megaphone's)
local ONE_PIECE = { frame = true, shape = true, lines = true, bars = true, wave = true, typing = true }
local MODE_TO = { [1] = { 168, 184, 208, 0.7 }, [3] = { 245, 158, 11, 0.85 } }
local SOFT_TO = { [1] = { 200, 212, 230, 0.85 }, [3] = { 255, 200, 130, 0.85 } }
local BASE, USE = { 0, 0, 0 }, { 0, 0, 0 }

local function Hsv(h, s, v, out)
    local function f(n)
        local k = (n + h / 60) % 6
        return (v - v * s * max(0, min(k, 4 - k, 1))) * 255
    end
    out[1], out[2], out[3] = f(5), f(3), f(1)
    return out
end

-- One part. (X, Y): the middle of the icon's square on the screen; W: the square's side (2 x the icon size).
-- L: how loud the voice is (0 - 1; for a typing icon how busy the typing is); talk: a talking icon (whisper / shout
-- count); mode: 1 whisper, 2 normal, 3 shout. still: the Icon Studio's Pause (a GIF stays at the clock t).
local function DrawPart(p, X, Y, W, t, L, talk, mode, light, ply, ox, oy, still)
    if not p.on then return end
    if talk and p.when ~= "always" and SD.WHEN_MODE[p.when] ~= mode then return end -- (1.24.0: also "normal")
    local S = W * 0.5 * p.size
    local r = p.react
    local sc, rot, dx, dy, al = 1, 0, 0, 0, 1
    if r == "grows" then sc = 1 + 0.2 * L
    elseif r == "pulses" then sc = 1 + ((L > 0.05) and 0.13 * abs(sin(t * 6)) ^ 4 or 0)
    elseif r == "bounces" then dy = -S * 0.16 * L
    elseif r == "shakes" then dx, dy = sin(t * 37) * S * 0.04 * L, cos(t * 31) * S * 0.025 * L
    elseif r == "wobbles" then rot = sin(t * 9) * 0.3 * L
    elseif r == "spins" then rot = (t * 4) % TAU
    elseif r == "fades" then al = 0.2 + 0.8 * L
    end
    -- the colour
    local base
    if p.rainbow then
        base = Hsv((t * 90) % 360, 0.75, 1, BASE)
    else
        local c = Rgb(p.color)
        base = BASE
        base[1], base[2], base[3] = c[1], c[2], c[3]
        local to = talk and p.mc and ((p.type == "shape") and SOFT_TO or MODE_TO)[mode]
        if to then
            local k = to[4]
            base[1], base[2], base[3] = base[1] + (to[1] - base[1]) * k, base[2] + (to[2] - base[2]) * k, base[3] + (to[3] - base[3]) * k
        end
    end
    local c = USE
    local f = (r == "light" or r == "glows") and (0.62 + 0.38 * L) or 1
    c[1], c[2], c[3] = base[1] * f, base[2] * f, base[3] * f
    -- the turn, stretch and flip
    local turn = rot + (p.turn or 0) * pi / 180
    local fx, fy = (p.flip and -1 or 1) * (p.sx or 1) * sc, (p.sy or 1) * sc
    T.c, T.s, T.light, T.alpha = cos(turn), sin(turn), light, al
    local px, py = X + p.x * W + dx, Y + p.y * W + dy
    -- (1.26.0) a see-through part as one piece (OnePiece), with its dark shadow: shapes only (a picture, the Steam
    -- picture, letters and the Classic GMod speaker are textures or text, drawn as they are)
    local one = al < 0.999 and ONE_PIECE[p.type] and not (p.type == "shape" and p.kind == "classic")
    if one then REC_ON, REC_N = true, 0 end
    -- the glow: the part again behind it, a little bigger and see-through, all in its colour
    if r == "glows" and L > 0.03 then
        local g = 1.1 + 0.08 * L
        T.ox, T.oy, T.fx, T.fy = px, py, fx * g, fy * g
        T.mono, T.monoA = c, 0.35 * L
        Body(p, S, c, L, t, ply, ox, oy, still)
    end
    -- the dark shadow copy, a little down and right, so a white part shows on a bright sky
    if p.shadow then
        local o = max(1, S / 20)
        T.ox, T.oy, T.fx, T.fy = px + o, py + o, fx, fy
        T.mono, T.monoA = DARK_SHADOW, 0.75
        Body(p, S, c, L, t, ply, ox, oy, still)
    end
    T.ox, T.oy, T.fx, T.fy, T.mono, T.monoA = px, py, fx, fy, nil, 1
    Body(p, S, c, L, t, ply, ox, oy, still)
    if one then OnePiece() end
end

-- How far each part reaches from its middle (left, up, right, down) in its unit S (the mockup's ext)
local FRAME_EXT = { bubble = { .65, .535, .65, .535 }, chat = { .65, .535, .65, .535 }, badge = { .45, .45, .45, .45 }, pill = { .55, .25, .55, .25 },
    square = { .55, .55, .55, .55 }, hex = { .54, .62, .54, .62 }, diamond = { .7, .7, .7, .7 }, shield = { .56, .6, .56, .66 }, cloud = { .7, .5, .7, .73 },
    burst = { .72, .72, .72, .72 } }
local SHAPE_EXT = { speaker = { .16, .25, .16, .25 }, classic = { .45, .45, .45, .45 }, pixel = { .19, .33, .19, .33 }, mic = { .22, .27, .22, .3 },
    megaphone = { .25, .27, .25, .27 }, headphones = { .4, .32, .4, .28 }, radio = { .38, .42, .38, .32 }, note = { .28, .38, .28, .28 },
    heart = { .36, .4, .36, .32 }, star = { .42, .42, .42, .35 } }
-- (Ext's answer is this one table, filled again at every call: no new table a call, as it runs every frame)
local EXT_OUT = { 0, 0, 0, 0 }
local function Out(l, u, r, d)
    EXT_OUT[1], EXT_OUT[2], EXT_OUT[3], EXT_OUT[4] = l, u, r, d
    return EXT_OUT
end
function SD.Ext(p)
    local t, k = p.type, p.kind
    local e
    if t == "frame" then e = FRAME_EXT[k]
    elseif t == "shape" then e = SHAPE_EXT[k]
    elseif t == "lines" then
        local n, _, sp = LineSet(p)
        local R = ((k == "both") and 0.2 or 0.09) + sp * (n - 1) + 0.06
        if k == "arcs" then return Out(.13, R * .75, R - .19, R * .75)
        elseif k == "both" then return Out(R, R * .75, R, R * .75)
        elseif k == "straight" then return Out(.09, .14, .09, .14)
        elseif k == "pixel" then return Out(.24, .33, .24, .33)
        elseif k == "rings" then local q = 0.2 + (n - 1) * 0.09; return Out(q, q, q, q)
        elseif k == "rays" then local q = 0.35 + (n - 1) * 0.07; return Out(q, q, q, q)
        end
        return Out(.16, .08, .13 * (n - 1) - .04, .08)
    elseif t == "bars" then
        if k == "four" then return Out(.27, .25, .27, .25) end
        return Out(.3, .3, .3, .3)
    elseif t == "wave" then return Out(.47, .25, .47, .25)
    elseif t == "typing" then
        if k == "keyboard" then return Out(.6, .31, .6, .31) end
        if k == "pencil" then return Out(.5, .25, .55, .23) end
        return Out(.31, .16, .31, .08)
    elseif t == "letters" then
        -- (1.22.0) the text's own size as Letters measured it; before it was ever drawn about 0.17 a letter (a wide
        -- letter's half) and 0.25 high; no text: the old box, so the editor still has something to catch
        local text = p.text or ""
        if text == "" then return Out(.45, .25, .45, .25) end
        local m = LETTER_EXT[text]
        if m then return Out(m[1], m[2], m[1], m[2]) end
        local hw = 0.17 * select(2, string.gsub(text, "[^\128-\191]", "")) + 0.05 -- (the letters: bytes that start one)
        return Out(hw, .25, hw, .25)
    elseif t == "picture" then
        -- its longer side 0.95 S, in its own shape once the picture is known (asked here only: no loading starts)
        local P = VS.StudioPics and VS.StudioPics.List[p.url]
        local w, h = P and (P.fw or P.w), P and (P.fh or P.h)
        local a, b = 0.475, 0.475
        if w and h and w > 0 and h > 0 then
            if w > h then b = 0.475 * h / w else a = 0.475 * w / h end
        end
        return Out(a, b, a, b)
    end
    if not e then return Out(.45, .45, .45, .45) end
    return Out(e[1], e[2], e[3], e[4])
end

-- The box a part takes, turned, flipped and stretched: its 4 corners, in parts of the icon's square (0 - 1): (-l, -tp),
-- (r, -tp), (r, b), (-l, b) turned around the part's middle (1.22.0: worked out one by one, no new tables a call)
function SD.Corners(p, out)
    local e = SD.Ext(p)
    local s = 0.5 * p.size
    local sx, sy = (p.sx or 1) * s, (p.sy or 1) * s
    local l, r = (p.flip and e[3] or e[1]) * sx, (p.flip and e[1] or e[3]) * sx
    local tp, b = e[2] * sy, e[4] * sy
    local a = (p.turn or 0) * pi / 180
    local c, sn = cos(a), sin(a)
    local cx, cy = 0.5 + p.x, 0.5 + p.y
    out = out or {}
    out[1], out[2] = cx - l * c + tp * sn, cy - l * sn - tp * c
    out[3], out[4] = cx + r * c + tp * sn, cy + r * sn - tp * c
    out[5], out[6] = cx + r * c - b * sn, cy + r * sn + b * c
    out[7], out[8] = cx - l * c - b * sn, cy - l * sn + b * c
    return out
end

-- (1.24.0) Does this part show in this voice mode (as DrawPart decides for a talking icon)? mode nil: when it is on.
function SD.Shows(p, mode)
    return p.on and (mode == nil or p.when == "always" or SD.WHEN_MODE[p.when] == mode)
end

-- The icon's box (left, top, right, bottom) in parts of its square, from its parts that show (nil: none). A part's dark
-- shadow counts too (its copy S / 20 lower and to the right), so an icon with one sits on the tip with its shadow.
-- (1.24.0) mode (1 whisper, 2 normal, 3 shout): only the parts that show in that voice mode; nil: every part that is on.
local CORN = {}
function SD.Bounds(icon, mode)
    local b1, b2, b3, b4
    for _, p in ipairs(icon.parts or {}) do
        if SD.Shows(p, mode) then
            local q = SD.Corners(p, CORN)
            local o = p.shadow and 0.025 * p.size or 0
            for i = 1, 7, 2 do
                local x, y = q[i], q[i + 1]
                if not b1 then
                    b1, b2, b3, b4 = x, y, x + o, y + o
                else
                    b1, b2, b3, b4 = min(b1, x), min(b2, y), max(b3, x + o), max(b4, y + o)
                end
            end
        end
    end
    if not b1 then return nil end
    return b1, b2, b3, b4
end

-- (1.24.0) The box an icon is placed by: only the parts that show in this voice mode, so each voice's own version sits
-- on the tip (the review: a whisper version smaller than the shout one floated above the head). (1.26.1, the owner:
-- whisper moved to the right, and normal / shout could no longer be put back over the head) Across too: each voice's
-- version is centred over the head by its own parts (1.24.0 took every part across, so moving one voice's parts moved
-- the other voices in game). mode nil: every part. nil: nothing shows in that mode.
function SD.Place(icon, mode)
    return SD.Bounds(icon, mode)
end

-- (1.24.0) The voice mode an icon's parts show in when it is drawn so: talking, the voice's mode (normal when not
-- given); typing, none (every part shows), but a "Talking + typing" icon types as at normal voice
function SD.DrawMode(icon, mode, typing)
    if not typing then return mode or 2 end
    if icon.kind == "both" then return 2 end
    return nil
end

-- (1.26.2, the owner: "I want to be able to move pieces over players heads") Where the look drawn in voice mode m (as
-- SD.DrawMode gives it: 1 - 3, nil for a typing icon's one look) was placed over the head (sh_studio.lua ST.CleanAt):
-- x to the right in parts of the icon's square, y down in the game's units; 0, 0 when it wasn't moved. A "Talking +
-- typing" icon types with its normal look, and so with that look's place.
local AT_KEY = { "w", "n", "s" }
function SD.AtKey(m) return AT_KEY[m] or "t" end
function SD.At(icon, m)
    local a = type(icon.at) == "table" and icon.at[SD.AtKey(m)]
    if type(a) ~= "table" then return 0, 0 end
    local x, y, M, MY = tonumber(a.x) or 0, tonumber(a.y) or 0, ST.AT_MAX or 1, ST.AT_MAX_Y or 16
    if x ~= x or y ~= y then return 0, 0 end
    return min(M, max(-M, x)), min(MY, max(-MY, y))
end
-- (1.26.2) Pixels per game unit for each pixel of icon size, as at a player about 2 m away with the default icon size
-- (1080p: about 9 px per unit there, the icon 88 px): the Icon Studio's "In game, above the head" draws its head so
SD.AT_PPU = 0.1

-- Puts back what a draw that stopped half way (a Lua error) may have left behind (1.22.0): cl_hud.lua pcalls
-- SD.DrawIcon and calls this when it fails, and SD.DrawSquare calls it when the draw before never finished. The model
-- matrices and texture filters this file pushed are popped, and the alpha multiplier put back, only in the frame they
-- were pushed in (from an earlier frame the game may have dropped them, and a pop would take someone else's); clipping
-- goes back to how it was; the letters' scissor, the stencil and the colour writing are turned off, and no texture is
-- left set.
function SD.Reset()
    if DS.frame == FrameNumber() then
        for _ = 1, DS.mats do pcall(cam.PopModelMatrix) end
        for _ = 1, DS.mins do pcall(render.PopFilterMin) end
        for _ = 1, DS.mags do pcall(render.PopFilterMag) end
        if DS.am then surface.SetAlphaMultiplier(DS.am) end
    end
    if DS.clip then DisableClipping(DS.clipWas) end
    if DS.scissor then render.SetScissorRect(0, 0, 0, 0, false) end
    DS.mats, DS.mins, DS.mags, DS.am, DS.clip, DS.scissor, DS.busy = 0, 0, 0, nil, false, false, false
    REC_ON, REC_N = false, 0 -- (1.26.0: a fading part stopped half way: the next draws are drawn, not kept)
    render.SetStencilEnable(false)
    render.OverrideColorWriteEnable(false, false)
    draw.NoTexture()
end

-- Draws an icon with its square's middle at (X, Y), W wide: the Icon Studio's preview. t: its clock (RealTime() when
-- not given); still: (1.22.2) the Icon Studio's Pause: nothing runs on its own clock (a GIF that plays with the voice)
function SD.DrawSquare(icon, X, Y, W, loud, light, mode, ply, ox, oy, typing, t, still)
    if DS.busy then SD.Reset() end -- (the draw before stopped half way, and nothing put things back)
    DS.busy = true
    draw.NoTexture()
    local parts = icon.parts or {}
    local tt = t or RealTime()
    local L = typing and (0.55 + 0.45 * abs(sin(tt * 5))) or (loud or 0)
    -- (1.24.0, the review) a "Talking + typing" icon types as at normal voice: its whisper and shout versions stayed on
    -- top of the normal one while the player typed. A typing icon shows every part.
    local m = SD.DrawMode(icon, mode, typing)
    for i = #parts, 1, -1 do -- the first part is in front: drawn last
        DrawPart(parts[i], X, Y, W, tt, L, m ~= nil, m, light or 1, ply, ox, oy, still)
    end
    DS.busy = false
end

-- Has this icon a picture still on its way? (an icon of pictures only shows the Studio bubble until one is there)
-- (1.24.0) mode: only the parts that show in that voice mode count (a whisper version of pictures only waits for its
-- own pictures); nil: every part that is on.
function SD.Waiting(icon, mode)
    local any = false
    for _, p in ipairs(icon.parts or {}) do
        if SD.Shows(p, mode) then
            if p.type ~= "picture" then return false end
            any = true
            local P = VS.StudioPics and VS.StudioPics.Get(p.url)
            if P and P.mat then return false end
        end
    end
    return any
end

-- Draws an icon the way every style is drawn (cl_hud.lua): its bottom at tipY, its middle over cx; size: the icon size
-- in pixels. typing: a typing icon (no whisper / shout; the parts move as if typing). t, still: as SD.DrawSquare (the
-- Icon Studio's Pause; the icons above heads in game never pass them). place: (1.26.2) above a head (cl_hud.lua, and
-- the Icon Studio's "In game, above the head"): the look goes where it was placed over the head (SD.At); the tiles and
-- the pickers leave it out, so their looks stay centred. ppu: pixels per game unit at that head (cl_hud.lua: how tall
-- a player looks there / 72), for the place up or down; without it (a caller that doesn't know the head's scale: Ghost
-- World, whose ghosts have their name right under the tip, the review) the look keeps its height and moves only across.
-- (The Studio bubble that stands in for pictures on their way keeps its own place.)
function SD.DrawIcon(icon, cx, tipY, size, loud, light, mode, ply, ox, oy, typing, t, still, place, ppu)
    local m = SD.DrawMode(icon, mode, typing) -- (1.24.0: the parts that show in this voice mode place it)
    if SD.Waiting(icon, m) then
        -- (1.22.2: the typing stand-in on the Icon Studio's clock too, so it stands still with Pause)
        if typing then VS.DrawTypingIcon(cx, tipY, size, light, t) else VS.DrawTalkIcon(cx, tipY, size, loud or 0, light, mode) end
        return
    end
    local b1, _, b3, b4 = SD.Place(icon, m)
    if not b1 then return end
    local W = 2 * size
    local ax, dy = 0, 0
    if place then
        local ay
        ax, ay = SD.At(icon, m)
        local k = tonumber(ppu)
        if k and k == k and k > 0 and k < math.huge then dy = ay * k end
    end
    SD.DrawSquare(icon, cx - ((b1 + b3) / 2 - 0.5 - ax) * W, tipY - (b4 - 0.5) * W + dy, W, loud, light, mode, ply, ox, oy, typing, t, still)
end

-- (1.24.0) How wide and high an icon is drawn in this voice mode, in parts of its square (nil: nothing shows in that
-- mode; mode nil: every part): that voice's own parts, so a wider version of another voice doesn't make this one small
-- (the second review: the tiles fitted every version's width). (1.26.1) Across as SD.Place: that version's own box.
function SD.Fit(icon, mode)
    local b1, b2, b3, b4 = SD.Bounds(icon, mode)
    if not b1 then return nil end
    return b3 - b1, b4 - b2
end

-- (1.29.1) THE HAT'S PLACE on an icon in this voice mode (the Christmas look, cl_hud.lua VS.Xmas.Hat). On the corner of the
-- icon's box, as in 1.29.0, it hung in the air beside round ones: a thought cloud, a burst, an icon with letters sticking
-- out. Now it rests on what is there: the parts that show are drawn once into a list of heights (TRACE), which is the
-- icon's top edge from its left to its right, and the hat, tilted as it is, comes down on that edge near the left. Where
-- the first thing it touches is too far under its right end (a pointed icon), it moves to the right until that is well
-- under it. Worked out once for each icon and voice mode, and again when the icon's box changes (letters are measured when
-- they are first drawn, a picture has a size once it is there).
-- Gives, in parts of the icon's square: how far right of its box's middle, how far under its box's bottom (so below 0), and
-- the hat's unit. nil: nothing shows in that voice mode.
do
    local COLS, SIDE = 40, 200 -- (places across the icon; the square's side in pixels while it is measured)
    local TILT, REACH, SINK = math.tan(math.rad(14)), 16, 2.2 -- (cl_hud.lua's hat: its tilt, half its band's length in its unit; how deep it is pulled on)
    local WHITE = { 255, 255, 255 }
    local KEPT = setmetatable({}, { __mode = "k" }) -- [icon] = { [voice mode] = { its box's 4 sides, x =, y =, u = } }
    local function Lay(icon, mode)
        for _, p in ipairs(icon.parts or {}) do
            if SD.Shows(p, mode) then
                local S, turn = SIDE * 0.5 * p.size, (p.turn or 0) * pi / 180
                T.ox, T.oy, T.c, T.s = (0.5 + p.x) * SIDE, (0.5 + p.y) * SIDE, cos(turn), sin(turn)
                T.fx, T.fy = (p.flip and -1 or 1) * (p.sx or 1), p.sy or 1
                T.light, T.alpha = 1, 1
                local e = SD.Ext(p)
                if p.type == "letters" then
                    Rect(-e[1] * S, -0.64 * e[2] * S, (e[1] + e[3]) * S, 1.28 * e[2] * S) -- (text has air over its capitals)
                elseif p.type == "picture" then
                    RRect(-e[1] * S, -e[2] * S, (e[1] + e[3]) * S, (e[2] + e[4]) * S, 0.5 * min(e[1], e[2]) * S) -- (its corners are often empty)
                elseif p.type == "shape" and p.kind == "classic" then
                    Circle(0, 0, 0.45 * S)
                else
                    Body(p, S, WHITE, 0, 0, nil, nil, nil, true) -- (no player given: no Steam picture is painted for this)
                end
            end
        end
    end
    function SD.HatAt(icon, mode)
        local b1, b2, b3, b4 = SD.Bounds(icon, mode)
        if not b1 then return nil end
        local all = KEPT[icon]
        if not all then
            all = {}
            KEPT[icon] = all
        end
        local h = all[mode or 0]
        if h and h[1] == b1 and h[2] == b2 and h[3] == b3 and h[4] == b4 then return h.x, h.y, h.u end
        local w = (b3 - b1) * SIDE
        local u = min(0.33 * SIDE, 0.62 * w) / 33
        local at, y = 0.177 * w, b2 * SIDE -- (as on the built-in bubble's corner, if nothing better is found)
        if w > 0 then
            local top = { x = b1 * SIDE, step = w / COLS, cols = COLS }
            TRACE = top
            local ok = pcall(Lay, icon, mode)
            TRACE = nil -- (whatever happened: the next draw goes to the screen again)
            for k = floor(0.177 * COLS), ok and floor(0.85 * COLS) or 0 do
                local x, low, under = k * top.step, nil, 0
                for i = 0, COLS do
                    local far = i * top.step - x
                    if top[i] and abs(far) <= REACH * u then
                        local v = top[i] + TILT * far
                        if not low or v < low then low, under = v, far end
                    end
                end
                if low then at, y = x, low end
                if low and under <= 0.7 * REACH * u then break end
            end
        end
        h = { b1, b2, b3, b4, x = at / SIDE - (b3 - b1) / 2, y = (y + SINK * u) / SIDE - b4, u = u / SIDE }
        all[mode or 0] = h
        return h.x, h.y, h.u
    end
end

-- How high and wide an icon is for this size (the pickers' tiles use it like IconStyleHeight / Width). (1.24.0) mode:
-- as SD.Fit (the tiles show an icon at normal voice; nil: every part)
function SD.Size(icon, size, mode)
    local w, h = SD.Fit(icon, mode)
    if not w then return size, size end
    return w * 2 * size, h * 2 * size
end

-- How many sound lines of the icon's first lines part that shows in this voice mode (1 whisper, 2 normal, 3 shout;
-- 1.24.0: a part only for that mode counts too) are there at this loudness, and of how many (the microphone test in
-- !voice says it); nil: no such part. A line counts once it is half there, like VS.SoundLines.
function SD.LinesShown(icon, loud, mode)
    mode = mode or 2
    for _, p in ipairs(icon.parts or {}) do
        if p.on and p.type == "lines" and (p.when == "always" or SD.WHEN_MODE[p.when] == mode) then
            local n, st = LineSet(p)
            local shown = 0
            for i = 0, n - 1 do
                if loud >= 0.06 + i * st + 0.06 then shown = i + 1 end
            end
            return shown, n
        end
    end
    return nil
end

-- THE READY ICONS: the built-in styles as recipes (the Icon Studio shows them and can copy them). The built-in styles
-- themselves keep their own drawing code in cl_hud.lua; only copies are drawn from these parts. The first part is in
-- front. Sizes match the built-in drawing (the mockup checked them side by side).
local function R(t, o)
    o = o or {}
    o.type = t
    return ST.CleanPart(o)
end
SD.READY = {
    { style = "bubble", kind = "talk", name = "Studio bubble", parts = { R("lines", { x = 0.077, y = -0.055, size = 0.89 }), R("shape", { x = -0.079, y = -0.055, size = 0.89 }), R("frame", { react = "light", mc = true }) } },
    { style = "speaker", kind = "talk", name = "Speaker only", parts = { R("lines", { x = 0.081, size = 0.95, mc = true, shadow = true }), R("shape", { x = -0.085, size = 0.95, shadow = true }) } },
    { style = "mic", kind = "talk", name = "Microphone", parts = { R("shape", { kind = "mic" }), R("frame", { kind = "badge", react = "light", mc = true }) } },
    { style = "bars", kind = "talk", name = "Sound bars", parts = { R("bars"), R("frame", { kind = "badge", react = "light", mc = true }) } },
    { style = "classic", kind = "talk", name = "Classic GMod", parts = { R("shape", { kind = "classic" }) } },
    { style = "megaphone", kind = "talk", name = "Megaphone", parts = { R("lines", { kind = "straight", x = 0.144, mc = true, shadow = true }), R("shape", { kind = "megaphone", x = -0.063, mc = true, shadow = true }) } },
    { style = "wave", kind = "talk", name = "Sound wave", parts = { R("wave", { y = -0.055 }), R("frame", { react = "light", mc = true }) } },
    { style = "avatar", kind = "talk", name = "Avatar (Steam picture)", parts = { R("avatar", { react = "light", mc = true }) } },
    { style = "pixel", kind = "talk", name = "Pixel speaker", parts = { R("lines", { kind = "pixel", x = 0.119, mc = true, shadow = true }), R("shape", { kind = "pixel", x = -0.143, shadow = true }) } },
    { style = "bubble", kind = "type", name = "Studio bubble", parts = { R("typing", { y = -0.055 }), R("frame", { color = "#D6DEEC" }) } },
    { style = "dots", kind = "type", name = "Dots only", parts = { R("typing", { size = 1.2, shadow = true }) } },
    { style = "white", kind = "type", name = "White chat bubble", parts = { R("typing", { y = -0.055, color = "#46505C" }), R("frame", { kind = "chat", color = "#F1F3F6", color2 = "#F1F3F6" }) } },
    { style = "keyboard", kind = "type", name = "Keyboard", parts = { R("typing", { kind = "keyboard", color = "#D6DEEC" }) } },
    { style = "pencil", kind = "type", name = "Pencil", parts = { R("typing", { kind = "pencil", shadow = true }) } },
    { style = "pill", kind = "type", name = "Dark pill", parts = { R("typing", { size = 1.07 }), R("frame", { kind = "pill", color = "#2B3240", color2 = "#2B3240" }) } },
    { style = "badge", kind = "type", name = "Round badge", parts = { R("typing", { size = 0.9 }), R("frame", { kind = "badge", color = "#D6DEEC" }) } },
    -- (1.26.1, the owner: "some kind of funny example ... so they can have some ideas from it and possibilities")
    -- examples: a look for each voice, every part named; shown under the ready icons, locked (Make a copy); not a style,
    -- so players never pick them. The first is the owner's own (its whisper version moved to the middle as a whole);
    -- the second shows the talking player's own Steam picture. Both laid out with a render of this file's real drawing.
    -- (1.26.3, the owner after trying 1.26.2: "edit the examples so the 'whisper' ... sit nicely on the head so the
    -- cloud can fit better") at: their whisper look placed over the head (SD.At): the thought cloud's last small circle
    -- right over the head's middle, resting on its top in the Icon Studio's "In game" view (a render of that view with
    -- this file's real drawing worked the numbers out) and on TTT's default models, whose head tops are about 9.5 units
    -- over the head bone as that view has it (the review: HL2 citizens' and Kleiner's about 7.4, so there it ends about
    -- 2 units above the hair). Their normal and shout looks stay centred on the tip, as the ready icons; a copy keeps
    -- the places (Make a copy), and a ready icon has none.
    { kind = "talk", name = "Example W/N/S", example = true, at = { w = { x = 0.189, y = 5.84 } }, parts = {
        R("lines", { name = "Whisper: sound lines", kind = "arcs", when = "whisper", x = 0.057, y = -0.049, size = 0.89, react = "fades", color = "#FACC15", mc = true }),
        R("shape", { name = "Whisper: speaker", kind = "speaker", when = "whisper", x = -0.073, y = -0.049, size = 0.58, react = "fades" }),
        R("frame", { name = "Whisper: thought cloud", kind = "cloud", when = "whisper", y = -0.049, size = 0.85, react = "light", color = "#FACC15", mc = true, shadow = true }),
        R("shape", { name = "Shout: megaphone", kind = "megaphone", when = "shout", x = -0.088, size = 0.89, react = "shakes", color = "#FACC15" }),
        R("lines", { name = "Shout: sound lines", kind = "arcs", when = "shout", x = 0.107, size = 0.96, react = "shakes", color = "#FACC15", mc = true }),
        R("frame", { name = "Shout: comic burst", kind = "burst", when = "shout", react = "wobbles", color = "#FACC15", mc = true, shadow = true }),
        R("bars", { name = "Normal: bouncing dots", kind = "bounce", when = "normal", x = 0.003, y = -0.202, size = 0.72, sx = 1.47 }),
        R("lines", { name = "Normal: rays", kind = "rays", when = "normal", x = 0.003, y = -0.065, size = 0.92, color = "#F59E0B" }),
        R("lines", { name = "Normal: dots left", kind = "dots", when = "normal", x = -0.047, y = 0.083, size = 0.4, turn = -45 }),
        R("lines", { name = "Normal: dots right", kind = "dots", when = "normal", x = 0.049, y = 0.082, size = 0.4, turn = -135 }),
        R("letters", { name = "Normal: NICE", text = "NICE", when = "normal", x = 0.003, y = -0.069, size = 0.64, react = "shakes", rainbow = true }),
        R("shape", { name = "Normal: speaker right", kind = "pixel", when = "normal", x = 0.11, y = 0.135, size = 0.4, turn = -135 }),
        R("shape", { name = "Normal: speaker left", kind = "pixel", when = "normal", x = -0.104, y = 0.138, size = 0.4, turn = -45 }),
        R("frame", { name = "Normal: shield", kind = "shield", when = "normal", y = -0.015, react = "grows", shadow = true }) } },
    { kind = "talk", name = "Your face W/N/S", example = true, at = { w = { x = 0.294, y = 5.96 } }, parts = {
        R("letters", { name = "Whisper: shh", text = "shh", when = "whisper", x = 0.26, y = -0.289, size = 0.95, turn = -12, react = "fades", color = "#FFFFFF", shadow = true }),
        R("avatar", { name = "Whisper: face", when = "whisper", x = -0.04, y = 0.023, size = 0.74, color = "#A78BFA" }),
        R("frame", { name = "Whisper: thought cloud", kind = "cloud", when = "whisper", x = -0.04, y = 0.011, size = 1.15, react = "fades", color = "#A78BFA", color2 = "#EDE9FE", shadow = true }),
        R("lines", { name = "Normal: lines right", kind = "arcs", when = "normal", x = 0.233, y = -0.063, size = 0.75, react = "light" }),
        R("lines", { name = "Normal: lines left", kind = "arcs", when = "normal", x = -0.233, y = -0.063, size = 0.75, flip = true, react = "light" }),
        R("avatar", { name = "Normal: face", when = "normal", y = -0.063, size = 0.72, react = "light" }),
        R("frame", { name = "Normal: Studio bubble", kind = "bubble", when = "normal", size = 1.15, react = "light" }),
        R("letters", { name = "Shout: HEY!", text = "HEY!", when = "shout", y = -0.215, size = 0.74, turn = -8, react = "shakes", color = "#FFFFFF", shadow = true }),
        R("avatar", { name = "Shout: face", when = "shout", size = 0.56, react = "shakes", color = "#FFFFFF" }),
        R("lines", { name = "Shout: rays", kind = "rays", when = "shout", size = 0.95, react = "pulses", color = "#FDE047" }),
        R("frame", { name = "Shout: comic burst", kind = "burst", when = "shout", size = 1.05, react = "wobbles", color = "#EF4444", color2 = "#F97316", shadow = true }) } },
}

