-- oink.industries
-- lua source: lua/doudou_pet/cl_looks.lua
-- Doudou Pet: her looks on the client. Coats = model skins (cl_init picks the skin), hats = real models
-- (_dev/doudou_pet/hats.py builds the crown, the witch hat and the bow; the top hat is Gmod's own player item)
-- drawn on her head bone, so they turn with her head look and every animation.
-- Used on the real cat, the hat-mode copy on her owner's head, the cat in someone's arms, cars and the Q menu preview.
-- Hat space = her head bone: x forward (nose), y left, z up, origin = the middle of her head (gen.py HEAD_C).
-- The top of her head is at z ~4.3, the ear bases at y +-2.3..4.9 (so hats sit between them, small).
local DP = DoudouPet

-- per hat: its model, where its base sits on her head (head space), its tilt (p = top leans toward her nose,
-- r = top leans to her right, yw = turn), its size, and the colour for models with Gmod's PlayerColor proxy.
-- hats.py works the tilt + height out from her head's shape under each hat (no floating, sunk a hair into her fur).
-- (live-tweakable: change DoudouPet.HatPlace.crown.z etc, then DoudouPet.BuildHats())
-- [hats.py place begin] (written by _dev/doudou_pet/hats.py: the tilt + height follow her head's shape)
DP.HatPlace = {
    bow    = { mdl = "models/doudou_pet/hat_bow.mdl", x = 1.20, y = 0.00, z = 4.494, p = -14, yw = 0, r = 0, s = 1.600 },
    crown  = { mdl = "models/doudou_pet/hat_crown.mdl", x = 0.80, y = 0.00, z = 3.623, p = 14, yw = 0, r = 0, s = 1.250 },
    witch  = { mdl = "models/doudou_pet/hat_witch.mdl", x = 0.40, y = 0.00, z = 4.045, p = 7, yw = 0, r = 0, s = 1.550 },
    tophat = { mdl = "models/player/items/humans/top_hat.mdl", x = 0.70, y = 0.00, z = 2.754, p = 15, yw = 0, r = 0, s = 0.320, col = Vector(0.090, 0.085, 0.095), myaw = 90 },
}
-- [hats.py place end]

-- ============================================================
-- build: one hidden model per hat (shared by every cat), its place on her head, a few of its points for the
-- floor check (belly up)
-- ============================================================
local hatModels = {}

-- ============================================================
-- other addons' hats sit on her head by themselves (2026-10-07, DoudouPet.AddHat; _dev/doudou_pet/hat_autoseat.py is
-- the same thing offline). Like hats.py / hat_fit.py fit the built-in hats: the hat's base = the lowest slice of its
-- model that goes all the way round its middle and is wide (a tassel, a strap, a brim's dipping tips below it don't
-- count); that base gets SEAT_R wide (x the maker's scale), its middle goes on her middle line SEAT_X toward her
-- nose (+ the maker's nudge), tilted so it follows her head best, lowered until no point of it floats (sunk SEAT_SINK
-- into her fur, no point deeper than SEAT_MAXSINK: the hand-fitted crown sinks 0.53). Her head = the same surface the built-in hats were fitted to
-- (gen.py / hat_fit.py top_z; within 0.012 u of her real mesh). The built-in hats keep their own places above.
-- ============================================================
local SEAT_R, SEAT_X, SEAT_SINK, SEAT_MAXSINK = 1.75, 0.6, 0.08, 0.6
-- (her head must never poke up through the hat: columns of POKE_CELL, the outline's FOOT_CELLS may sink into her fur)
local POKE_CELL, POKE_TOL, FOOT_CELLS = 0.1, 0.03, 2
-- her head outline (head space y, z; gen.py outline_r) at 0, 2, 4 ... 180 degrees
local HEAD_R = {
    6.0713, 6.0092, 5.9443, 5.8795, 5.8163, 5.7552, 5.6960, 5.6392, 5.5849, 5.5344,
    5.4890, 5.4497, 5.4166, 5.3893, 5.3668, 5.3475, 5.3313, 5.3176, 5.3011, 5.2835,
    5.2627, 5.2357, 5.1997, 5.1533, 5.0968, 5.0277, 4.9635, 4.9046, 4.8471, 4.7937,
    4.7452, 4.7022, 4.6643, 4.6309, 4.5981, 4.5710, 4.5474, 4.5208, 4.4897, 4.4551,
    4.4216, 4.3911, 4.3643, 4.3411, 4.3247, 4.3175, 4.3196, 4.3300, 4.3474, 4.3725,
    4.4054, 4.4435, 4.4836, 4.5244, 4.5645, 4.6051, 4.6491, 4.6976, 4.7531, 4.8157,
    4.8848, 4.9594, 5.0379, 5.1193, 5.2021, 5.2852, 5.3673, 5.4472, 5.5238, 5.5963,
    5.6648, 5.7288, 5.7844, 5.8296, 5.8682, 5.9049, 5.9411, 5.9774, 6.0136, 6.0491,
    6.0824, 6.1104, 6.1322, 6.1539, 6.1810, 6.2123, 6.2442, 6.2751, 6.3061, 6.3365,
    6.3592,
}
local HY, HZ = {}, {}
for k = 0, 90 do
    local a = math.rad(k * 2)
    HY[k], HZ[k] = HEAD_R[k + 1] * math.cos(a), HEAD_R[k + 1] * math.sin(a)
end
-- the top of her head at (x, y) in head space (x toward her nose, y her left, 0 0 0 = HEAD_C), nil = off her head
function DP.HeadTopZ(x, y)
    local rm
    if x >= 0 then rm = math.max(0, 1 - (x / 3.6) ^ 2) ^ (1 / 3) else rm = math.sqrt(math.max(0, 1 - (x / 5.8) ^ 2)) end
    if rm <= 0 then return nil end
    local yy = y / rm
    if yy > HY[0] or yy < HY[90] then return nil end
    local lo, hi = 0, 90
    while hi - lo > 1 do
        local mid = math.floor((lo + hi) / 2)
        if HY[mid] >= yy then lo = mid else hi = mid end
    end
    local d = HY[lo] - HY[hi]
    local t = d > 0 and (HY[lo] - yy) / d or 0
    return (HZ[lo] + (HZ[hi] - HZ[lo]) * t) * rm
end

local function BoxMid(list)
    local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
    for _, p in ipairs(list) do
        if p.x < x0 then x0 = p.x end
        if p.x > x1 then x1 = p.x end
        if p.y < y0 then y0 = p.y end
        if p.y > y1 then y1 = p.y end
    end
    return (x0 + x1) / 2, (y0 + y1) / 2
end
-- the biggest empty angle (degrees) of the points around (cx, cy): small = they go all the way round
local function MaxGap(list, cx, cy)
    local a = {}
    for i, p in ipairs(list) do a[i] = math.deg(math.atan2(p.y - cy, p.x - cx)) end
    table.sort(a)
    local gap = a[1] + 360 - a[#a]
    for i = 2, #a do gap = math.max(gap, a[i] - a[i - 1]) end
    return gap
end
local function Median(t)
    local c = {}
    for i, v in ipairs(t) do c[i] = v end
    table.sort(c)
    return c[math.max(1, math.floor((#c + 1) / 2))] or 0
end
local function Dists(list, cx, cy)
    local r = {}
    for i, p in ipairs(list) do r[i] = math.sqrt((p.x - cx) ^ 2 + (p.y - cy) ^ 2) end
    return r
end

-- points over the hat model's surface (model space, turned by orient): spread by area + along every edge (a hat's rim
-- is an edge) + every corner
local function HatPoints(mdl, orient)
    util.PrecacheModel(mdl)
    local ok, meshes = pcall(util.GetModelMeshes, mdl, 0, 0)
    if not ok or not istable(meshes) then return nil end
    local tris, total = {}, 0
    local mn, mx = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
    for _, m in ipairs(meshes) do
        local tr = m.triangles or {}
        for i = 1, #tr - 2, 3 do
            local a, b, c = tr[i].pos, tr[i + 1].pos, tr[i + 2].pos
            if a and b and c then
                local area = (b - a):Cross(c - a):Length() * 0.5
                tris[#tris + 1] = { a, b, c, area }
                total = total + area
                for _, v in ipairs({ a, b, c }) do
                    mn.x, mn.y, mn.z = math.min(mn.x, v.x), math.min(mn.y, v.y), math.min(mn.z, v.z)
                    mx.x, mx.y, mx.z = math.max(mx.x, v.x), math.max(mx.y, v.y), math.max(mx.z, v.z)
                end
            end
        end
    end
    if #tris == 0 or total <= 0 then return nil end
    local size = math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)
    local step = size / 60
    local pts, N, CAP = {}, 3000, 60000
    for _, t in ipairs(tris) do
        if #pts > CAP then break end
        local a, b, c = t[1], t[2], t[3]
        pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = Vector(a), Vector(b), Vector(c)
        local k = math.floor(t[4] / total * N + 0.5)
        if k > 0 then
            local g = math.ceil(math.sqrt(2 * k))
            local ab, ac = b - a, c - a
            for u = 0, g do
                for v = 0, g - u do pts[#pts + 1] = a + ab * (u / g) + ac * (v / g) end
            end
        end
        for _, e in ipairs({ { a, b }, { b, c }, { c, a } }) do
            local d = e[2] - e[1]
            local n = math.floor(d:Length() / step)
            for j = 1, n - 1 do pts[#pts + 1] = e[1] + d * (j / n) end
        end
    end
    if orient and (orient.p ~= 0 or orient.y ~= 0 or orient.r ~= 0) then
        for _, p in ipairs(pts) do p:Rotate(orient) end
        for _, t in ipairs(tris) do
            t[1], t[2], t[3] = Vector(t[1]), Vector(t[2]), Vector(t[3])
            t[1]:Rotate(orient) t[2]:Rotate(orient) t[3]:Rotate(orient)
        end
    end
    return pts, tris
end

-- the hat's base: its points (the bottom edge all the way round, + the underside near the middle when it's as low:
-- a filled bottom) + their middle
local function BaseRing(pts)
    table.sort(pts, function(p, q) return p.z < q.z end)
    local z0, z1 = pts[1].z, pts[#pts].z
    local H = math.max(z1 - z0, 0.001)
    local cx, cy = BoxMid(pts)
    local rmax = 0
    for _, r in ipairs(Dists(pts, cx, cy)) do rmax = math.max(rmax, r) end
    -- the first slice from the bottom that goes all the way round the hat's middle and is wide (a tassel, a strap
    -- or a brim's dipping tips below it don't): gives the base's middle + its radius
    local th, z, first = H / 30, z0, 1
    local c3x, c3y, med
    while z < z1 do
        while first <= #pts and pts[first].z < z do first = first + 1 end
        local Q = {}
        for i = first, #pts do
            local p = pts[i]
            if p.z > z + th then break end
            Q[#Q + 1] = p
        end
        if #Q >= 8 and MaxGap(Q, cx, cy) <= 100 and Median(Dists(Q, cx, cy)) >= 0.3 * rmax then
            local c2x, c2y = BoxMid(Q)
            local r2 = Dists(Q, c2x, c2y)
            med = Median(r2)
            local Q2 = {}
            for i, p in ipairs(Q) do if r2[i] <= 1.35 * med then Q2[#Q2 + 1] = p end end
            c3x, c3y = c2x, c2y
            if #Q2 >= 8 then
                c3x, c3y = BoxMid(Q2)
                if MaxGap(Q2, c3x, c3y) > 100 then c3x, c3y = cx, cy end
            end
            break
        end
        z = z + H / 100
    end
    if not med then
        -- (nothing goes all the way round: the bottom slice)
        local Q = {}
        for _, p in ipairs(pts) do if p.z <= z0 + th then Q[#Q + 1] = p end end
        return Q, cx, cy, rmax
    end
    -- the lowest point of each of 24 sectors around the middle (any radius up to 1.35x the base's: a band cut at a
    -- slant has its back edge way up; tassels farther out are left out), + the lowest point near the middle of each
    local rim, inner, rimZ, innerZ = {}, {}, {}, {}
    local lim = 1.35 * med
    for _, p in ipairs(pts) do
        local dx, dy = p.x - c3x, p.y - c3y
        local r = math.sqrt(dx * dx + dy * dy)
        if r <= lim then
            local s = math.floor((math.atan2(dy, dx) + math.pi) / (2 * math.pi) * 24) % 24
            if not rimZ[s] or p.z < rimZ[s] then rim[s], rimZ[s] = p, p.z end
            if r < 0.5 * med and (not innerZ[s] or p.z < innerZ[s]) then inner[s], innerZ[s] = p, p.z end
        end
    end
    local zmin = math.huge
    for _, v in pairs(rimZ) do zmin = math.min(zmin, v) end
    local out, zs = {}, {}
    for _, p in pairs(rim) do
        if p.z <= zmin + 0.35 * H then out[#out + 1] = p zs[#zs + 1] = p.z end -- (way higher = no rim there)
    end
    table.sort(zs)
    local rimTop = zs[math.max(1, math.ceil(#zs * 0.75))] or zmin
    for s, p in pairs(inner) do
        if p.z <= rimTop + 0.1 * H and p ~= rim[s] then out[#out + 1] = p end
    end
    return out, c3x, c3y, med
end

-- the hat's triangles put on her head (base middle c, size s, tilt ang, spot sx sy) and rasterized into columns of
-- POKE_CELL (head space): per column its highest + lowest point. Triangles whose middle is farther than rlim (model
-- units) from the base's middle are left out (tassels). Walls seen edge-on: their edges walked in half-cell steps
local function Raster(tris, c, s, ang, sx, sy, rlim)
    local hi, lo = {}, {}
    local cell = POKE_CELL
    local function put(i, j, z)
        local k = i * 100003 + j
        if not hi[k] or z > hi[k] then hi[k] = z end
        if not lo[k] or z < lo[k] then lo[k] = z end
    end
    local w = { Vector(), Vector(), Vector() }
    for _, t in ipairs(tris) do
        local mx, my = (t[1].x + t[2].x + t[3].x) / 3, (t[1].y + t[2].y + t[3].y) / 3
        if math.sqrt((mx - c.x) ^ 2 + (my - c.y) ^ 2) <= rlim then
            for n = 1, 3 do
                local v = (t[n] - c) * s
                v:Rotate(ang)
                v.x, v.y = v.x + sx, v.y + sy
                w[n] = v
            end
            local x0, y0, z0, x1, y1, z1, x2, y2, z2 = w[1].x, w[1].y, w[1].z, w[2].x, w[2].y, w[2].z, w[3].x, w[3].y, w[3].z
            local d = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2)
            if math.abs(d) > 1e-9 then
                local i0, i1 = math.floor(math.min(x0, x1, x2) / cell), math.floor(math.max(x0, x1, x2) / cell)
                local j0, j1 = math.floor(math.min(y0, y1, y2) / cell), math.floor(math.max(y0, y1, y2) / cell)
                for i = i0, i1 do
                    local px = (i + 0.5) * cell
                    for j = j0, j1 do
                        local py = (j + 0.5) * cell
                        local l0 = ((y1 - y2) * (px - x2) + (x2 - x1) * (py - y2)) / d
                        local l1 = ((y2 - y0) * (px - x2) + (x0 - x2) * (py - y2)) / d
                        local l2 = 1 - l0 - l1
                        if l0 >= -1e-6 and l1 >= -1e-6 and l2 >= -1e-6 then put(i, j, l0 * z0 + l1 * z1 + l2 * z2) end
                    end
                end
            end
            for n = 1, 3 do
                local a, b = w[n], w[n % 3 + 1]
                local steps = math.max(1, math.ceil(math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2) / (cell * 0.5)))
                for k = 0, steps do
                    local f = k / steps
                    local qx, qy = a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f
                    put(math.floor(qx / cell), math.floor(qy / cell), a.z + (b.z - a.z) * f)
                end
            end
        end
    end
    return hi, lo
end

-- her head poking up through the hat: seen from above, her fur may only cover the hat near its outline (the foot of
-- its wall sinking in, like the base is meant to). Returns the height the hat needs so that every column more than
-- FOOT_CELLS inside its outline has the hat's top above her fur, + the lowest point over her head vs her fur
local function PokeNeed(hi, lo)
    local cell = POKE_CELL
    local dist, front = {}, {}
    local function key(i, j) return i * 100003 + j end
    local function ij(k)
        local i = math.floor((k + 50001) / 100003)
        return i, k - i * 100003
    end
    for k in pairs(hi) do
        local i, j = ij(k)
        if not hi[key(i + 1, j)] or not hi[key(i - 1, j)] or not hi[key(i, j + 1)] or not hi[key(i, j - 1)] then
            dist[k] = 1
            front[#front + 1] = k
        end
    end
    while #front > 0 do
        local nxt = {}
        for _, k in ipairs(front) do
            local i, j = ij(k)
            for _, n in ipairs({ key(i + 1, j), key(i - 1, j), key(i, j + 1), key(i, j - 1) }) do
                if hi[n] and not dist[n] then
                    dist[n] = dist[k] + 1
                    nxt[#nxt + 1] = n
                end
            end
        end
        front = nxt
    end
    local need, touch = -math.huge, math.huge
    for k, top in pairs(hi) do
        local i, j = ij(k)
        local hz = DP.HeadTopZ((i + 0.5) * cell, (j + 0.5) * cell)
        if hz then
            touch = math.min(touch, lo[k] - hz)
            if (dist[k] or 99) > FOOT_CELLS then need = math.max(need, hz - top - POKE_TOL) end
        end
    end
    return need, touch
end

-- the gaps between the base points (already sized, around their middle) and her head, tilted by ang, at the spot
local function Gaps(q, ang, sx, sy)
    local gmin, gmax, n = math.huge, -math.huge, 0
    for _, v in ipairs(q) do
        local w = Vector(v)
        w:Rotate(ang)
        local hz = DP.HeadTopZ(w.x + sx, w.y + sy)
        if hz then
            local g = w.z - hz
            if g < gmin then gmin = g end
            if g > gmax then gmax = g end
            n = n + 1
        end
    end
    return gmin, gmax, n
end

-- seat another addon's hat (its AddHat settings: a = { nudge, ang, scale, orient }). returns a place like the built-in
-- ones (+ orient, off = the base's middle in model space) or nil
function DP.SeatHat(mdl, a)
    local orient = a.orient or angle_zero
    local pts, tris
    if mdl and file.Exists(mdl, "GAME") then pts, tris = HatPoints(mdl, orient) end
    if not pts or #pts < 8 then return nil end
    local ring, cx, cy, med = BaseRing(pts)
    if #ring < 3 then return nil end
    local cz = math.huge
    for _, p in ipairs(ring) do cz = math.min(cz, p.z) end
    local rr = 0
    for _, r in ipairs(Dists(ring, cx, cy)) do rr = math.max(rr, r) end
    local s = SEAT_R / math.max(rr, 0.001) * (a.scale or 1)
    local q = {}
    for _, p in ipairs(ring) do q[#q + 1] = Vector((p.x - cx) * s, (p.y - cy) * s, (p.z - cz) * s) end
    local nudge = a.nudge or vector_origin
    local sx, sy = SEAT_X + nudge.x, nudge.y
    -- the tilt where the base follows her head best (smallest spread of its gaps): 4 degree steps (a band may be
    -- tilted in its model), then 1 degree around the best. rolled only when it helps (her head is the same both sides)
    local bestP, bestR, bestScore = 0, 0, math.huge
    local function Try(p, r)
        local gmin, gmax, n = Gaps(q, Angle(p, 0, r), sx, sy)
        if n >= 3 then
            local score = gmax - gmin + 0.002 * math.abs(r)
            if score < bestScore - 1e-9 then bestP, bestR, bestScore = p, r, score end
        end
    end
    for p = -36, 40, 4 do
        for r = -36, 36, 4 do Try(p, r) end
    end
    local p0, r0 = bestP, bestR
    for p = p0 - 3, p0 + 3 do
        for r = r0 - 3, r0 + 3 do Try(p, r) end
    end
    if bestScore == math.huge then return nil end
    -- the maker's extra tilt on top, then lowered with it
    local tilt = Angle(bestP + (a.ang and a.ang.p or 0), a.ang and a.ang.y or 0, bestR + (a.ang and a.ang.r or 0))
    local gmin, gmax = Gaps(q, tilt, sx, sy)
    -- lowered until no base point floats (sunk SEAT_SINK), but no base point deeper than SEAT_MAXSINK and her head
    -- never poking up through the hat (a flat brim then rests on her head, its edge floating over her sides)
    local hi, lo = Raster(tris, Vector(cx, cy, cz), s, tilt, sx, sy, 1.35 * (med or rr))
    local zPoke, touch = PokeNeed(hi, lo)
    local z = math.max(-gmax - SEAT_SINK, -gmin - SEAT_MAXSINK, zPoke) + nudge.z
    -- the base's middle in model space (before orient)
    local off = WorldToLocal(Vector(cx, cy, cz), angle_zero, vector_origin, orient)
    -- (its base points in model space: the tests check them through the drawn matrix)
    local base = {}
    for _, p in ipairs(ring) do base[#base + 1] = WorldToLocal(p, angle_zero, vector_origin, orient) end
    return { mdl = mdl, x = sx, y = sy, z = z, p = tilt.p, yw = tilt.y, r = tilt.r, s = s, orient = orient, off = off,
        seated = true, deepest = -(gmin + z - nudge.z), floats = math.max(0, gmax + z - nudge.z), baseR = rr * s,
        base = base, touch = touch + z - nudge.z, footR = 1.35 * (med or rr) }
end

-- a hat's place: the built-in ones above, other addons' hats from DoudouPet.AddHat (sh_api.lua): seated on her head
-- (worked out once here, on this pc), or exactly where the maker put it (seat = false)
local function Place(id)
    local pl = DP.HatPlace[id]
    if pl then return pl end
    local d = DP.CustomHats and DP.CustomHats.defs[id]
    if not d then return nil end
    if not d.auto then return d.place end
    if d.seated == nil then
        local ok, res = pcall(DP.SeatHat, d.place.mdl, d.auto)
        if not ok then DP.DrawError("seating hat " .. id, res) end
        d.seated = ok and res or false
        if d.seated then
            d.seated.col, d.seated.skin, d.seated.bodygroups = d.place.col, d.place.skin, d.place.bodygroups
        end
    end
    return d.seated or d.place
end
DP.HatPlaceOf = Place

local function HatModel(id)
    local cm = hatModels[id]
    if cm ~= nil then
        if cm == false or IsValid(cm) then return cm or nil end
    end
    local pl = Place(id)
    -- (util.IsValidModel is false on the client for models nobody precached yet. a model this pc doesn't have =
    -- no hat, no error)
    if pl and pl.mdl and file.Exists(pl.mdl, "GAME") then util.PrecacheModel(pl.mdl) else pl = nil end
    cm = pl and ClientsideModel(pl.mdl, RENDERGROUP_OPAQUE)
    if not IsValid(cm) then hatModels[id] = false return nil end
    cm:SetNoDraw(true)
    cm:DrawShadow(false)
    local col = pl.col or Vector(1, 1, 1)
    cm.GetPlayerColor = function() return col end -- (Gmod's player item hats tint by PlayerColor)
    if pl.skin then cm:SetSkin(pl.skin) end
    if pl.bodygroups then cm:SetBodyGroups(pl.bodygroups) end
    hatModels[id] = cm
    return cm
end
DP.HatModel = HatModel

function DP.BuildHats()
    for _, cm in pairs(hatModels) do if IsValid(cm) then cm:Remove() end end
    hatModels = {}
    DP.HatsReady = true
    -- per hat index: its one fixed place in head space (the hat is glued to her head bone, every pose)
    DP.HatLocal = {}
    for i, h in ipairs(DP.Hats) do
        local pl = Place(h.id)
        local cm = pl and HatModel(h.id)
        if cm then
            local m = Matrix()
            m:Translate(Vector(pl.x or 0, pl.y or 0, pl.z or 4))
            m:Rotate(Angle(pl.p or 0, pl.yw or 0, pl.r or 0))
            if pl.orient then
                m:Rotate(pl.orient) -- (another addon's hat: its model's own turn)
            elseif pl.myaw then
                m:Rotate(Angle(0, pl.myaw, 0)) -- (the model's own front: player items face -y)
            end
            m:Scale(Vector(pl.s or 1, pl.s or 1, pl.s or 1))
            if pl.off then m:Translate(-pl.off) end -- (another addon's hat seated by its base's middle)
            DP.HatLocal[i] = m
        end
    end
end
-- (models can only be made once the client is in the game)
hook.Add("InitPostEntity", "DoudouPetHats", function() DP.BuildHats() end)
if IsValid(LocalPlayer()) then DP.BuildHats() end -- (lua refresh)

-- ============================================================
-- draw
-- ============================================================
local hm = Matrix()
local vScale = Vector(1, 1, 1)

-- her hat on a cat model (the real cat, a copy, a preview). call after its DrawModel (bones are set up then).
-- The hat = her head bone as drawn this frame x its one fixed place: glued on, it turns + tilts with her head in
-- every pose (on her back it may touch the floor a bit, that's fine). (light: old argument, hats are lit as models)
local E = Matrix()
function DP.DrawHat(ent, hat, light)
    local h = DP.Hats[hat]
    local loc = h and DP.HatLocal and DP.HatLocal[hat]
    if not loc then return end
    local cm = HatModel(h.id)
    if not cm then return end
    local b = ent:LookupBone("head")
    local bm = b and ent:GetBoneMatrix(b)
    if not bm then return end
    local f, r, u = bm:GetForward(), bm:GetRight(), bm:GetUp()
    f:Normalize() r:Normalize() u:Normalize()
    hm:Identity()
    hm:SetTranslation(bm:GetTranslation())
    hm:SetForward(f)
    hm:SetRight(r)
    hm:SetUp(u)
    local s = ent:GetModelScale() or 1
    if s ~= 1 then
        vScale.x, vScale.y, vScale.z = s, s, s
        hm:Scale(vScale)
    end
    local M = hm * loc
    -- the model sits at the hat's base with the hat's turn; its size + squash go in its render matrix
    local pos, ang = M:GetTranslation(), M:GetAngles()
    E:Identity()
    E:SetTranslation(pos)
    E:SetAngles(ang)
    cm:SetPos(pos)
    cm:SetAngles(ang)
    cm:EnableMatrix("RenderMultiply", E:GetInverseTR() * M)
    cm:InvalidateBoneCache()
    cm:SetupBones()
    cm:DrawModel()
    if DP.HatTrace then DP.HatTrace(ent, bm, cm:GetBoneMatrix(0)) end -- (tests: the hat vs her head, as drawn)
end

-- ============================================================
-- a Lua error in the middle of a paired render call (halo's stencil pass, a cam / lighting change) leaves the
-- screen or the lighting broken until it's undone: the pet's own draws in such spots run through pcall and report
-- here (once in a while, not every frame)
-- ============================================================
local lastErr = {}
function DP.DrawError(where, err)
    local now = RealTime()
    if (lastErr[where] or -100) + 10 > now then return end
    lastErr[where] = now
    ErrorNoHalt("[Doudou Pet] " .. tostring(where) .. ": " .. tostring(err) .. "\n")
end

-- ============================================================
-- outlines (the C menu hover = properties.lua's halo.Add, sandbox's physgun glow, any other addon's halo on her):
-- nothing to do here. halo draws its list with ent:DrawModel(), and on her that runs her own ENT:Draw (cl_init.lua,
-- seen in a traceback 2026-10-04): her hat goes into the outline's stencil too, and a hidden real cat (carried, in a
-- car, on a head) draws nothing. Until 2026-10-04 a halo.Add wrapper here swapped her for a Lua table "stand-in";
-- halo draws its list between clearing the screen to black and putting the picture back, so one Lua error from that
-- table (or from another addon's halo code calling GetPos etc on it, a plain table has none) = a black screen for
-- as long as the outline is up (probe_blackscreen.lua: 0.3 of 255 brightness). Never put fake entities in halo lists.
-- ============================================================

-- ============================================================
-- other addons' coats (DoudouPet.AddCoat, sh_api.lua). Her model keeps her own skin family (doudou: skin 0, skin 1 =
-- eyes shut) and while such a coat is picked its 4 materials are swapped on this pc with SetSubMaterial (the model's
-- materials 0-3 = her doudou atlas, face, head back, closed face). Set on every draw: a cl_fullupdate clears
-- client-side sub materials on the real cat, and GetSubMaterial can't see them to check (probed 2026-10-06).
-- The built-in coats never touch sub materials: they look exactly as before.
-- ============================================================
local PARTS = { atlas = "doudou_atlas", face = "doudou_face", headback = "doudou_headback", face_closed = "doudou_face_closed" }
local slotCache = {}
-- the model's material slot of each part (cached per model; nil = can't use sub materials on it)
local function Slots(ent)
    local mdl = ent:GetModel()
    if not mdl then return nil end
    local s = slotCache[mdl]
    if s ~= nil then return s or nil end
    local mats = ent:GetMaterials()
    if not mats or #mats == 0 then return nil end -- (not loaded yet: ask again next time)
    s = {}
    for i, m in ipairs(mats) do
        local name = string.match(string.lower(m), "([^/\\]+)$")
        for part, want in pairs(PARTS) do
            if name == want and i <= 32 then s[part] = i - 1 end -- (SetSubMaterial takes 0-31)
        end
    end
    if not (s.atlas and s.face and s.headback and s.face_closed) then s = false end
    slotCache[mdl] = s
    return s or nil
end

local function MatOk(path)
    local m = Material(path)
    if not m or m:IsError() then return false end
    local t = m:GetTexture("$basetexture")
    return t ~= nil and not t:IsError()
end

-- what another addon's coat really shows on this pc (cached; sh_config RebuildLooks clears it):
-- mats = part -> material path (nil = its textures aren't on this pc: show its base coat), base = a built-in coat,
-- icon = its menu face (nil = its base coat's)
DP.CustomLookCache = DP.CustomLookCache or {}
function DP.CustomLook(coat)
    local c = DP.Coats[coat]
    if not c or not c.custom then return nil end
    local look = DP.CustomLookCache[c.id]
    if look then return look end
    local d, base = c.def or {}, c.base or 1
    local bid = DP.Coats[base] and DP.Coats[base].id or "doudou"
    local mats, ok = {}, true
    for part, native in pairs(PARTS) do
        if d[part] then
            if not MatOk(d[part]) then ok = false end
            mats[part] = d[part]
        else
            mats[part] = "models/doudou_pet/" .. native .. (bid == "doudou" and "" or "_" .. bid)
        end
    end
    if not ok then
        mats = nil
        MsgN("[Doudou Pet] coat \"" .. c.id .. "\": its textures aren't on this pc, she shows the " .. bid .. " coat instead")
    end
    local icon = mats and d.icon and file.Exists("materials/" .. d.icon, "GAME") and d.icon or nil
    look = { mats = mats, base = base, icon = icon }
    DP.CustomLookCache[c.id] = look
    return look
end

-- the menu / HUD face of a coat (a png under materials/): built-in ones = doudou_pet/coat_<id>.png (her own coat
-- keeps the old hud face), other addons' = their icon (or their base coat's)
function DP.CoatIcon(coat)
    local c = DP.Coats[coat] or DP.Coats[1]
    if c.custom then
        local look = DP.CustomLook(coat)
        if look and look.icon then return look.icon end
        c = DP.Coats[look and look.base or 1] or DP.Coats[1]
    end
    return c.id == "doudou" and "doudou_pet/hud_face.png" or ("doudou_pet/coat_" .. c.id .. ".png")
end

-- the HUD / menu face of a coat (128 px, round, pink ring) as a material
local faceMats = {}
function DP.CoatFace(coat)
    local p = DP.CoatIcon(DP.Coats[coat] and coat or 1)
    if not faceMats[p] then faceMats[p] = Material(p, "smooth mips") end
    return faceMats[p]
end

-- draw extras (her hat, the cat in someone's arms) only in a real colour pass, not into shadow / depth textures
-- (same rules as Catify's MainPass: players also get a PostPlayerDraw with flags 0 every frame = not a real draw,
-- two-pass things get a 2nd call with STUDIO_TRANSPARENCY)
local NO_EXTRAS = bit.bor(STUDIO_SHADOWDEPTHTEXTURE or 0x40000000, STUDIO_SSAODEPTHTEXTURE or 0x08000000)
local ST_TRANS, ST_TWOPASS = STUDIO_TRANSPARENCY or 0x80000000, STUDIO_TWOPASS or 8
function DP.ColourPass(flags)
    if not flags then return true end
    if bit.band(flags, STUDIO_RENDER or 1) == 0 or bit.band(flags, NO_EXTRAS) ~= 0 then return false end
    return bit.band(flags, ST_TRANS) == 0 or bit.band(flags, ST_TWOPASS) == 0
end

-- blinking eyes etc: the skin for a coat with eyes open / closed, set only when it changes. Used for the real cat and
-- every copy (hat mode, arms, car, lap, the Q menu preview). Another addon's coat: her own skin family + its
-- materials over it (see above); its textures missing on this pc = its base coat
function DP.SetCoatSkin(ent, coat, closed)
    local c = DP.Coats[coat]
    if c and c.custom then
        local look = DP.CustomLook(coat)
        local s = look and look.mats and Slots(ent)
        if s then
            for part, path in pairs(look.mats) do ent:SetSubMaterial(s[part], path) end
            ent.DPSubOn = s
            local sk = closed and 1 or 0
            if ent:GetSkin() ~= sk then ent:SetSkin(sk) end
            return
        end
        coat = look and look.base or 1
    end
    if ent.DPSubOn then
        -- (back from another addon's coat: her own materials again)
        for _, i in pairs(ent.DPSubOn) do ent:SetSubMaterial(i, nil) end
        ent.DPSubOn = nil
    end
    local sk = DP.CoatSkin(coat, closed)
    if ent:GetSkin() ~= sk then ent:SetSkin(sk) end
end

