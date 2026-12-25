-- oink.industries
-- lua source: lua/doudou_pet/cl_rig.lua
-- Doudou Pet: arm rig for carrying her (a copy of Doudou Zombies' cl_rig.lua, own table so the two mods never fight).
-- poses arms by directions, inside a BuildBonePositions callback (after the animation made the
-- bones). Used for the first person hands (the c_arms viewmodel, the real hands are bonemerged to it) and for the
-- caster's arms in third person. No local bone axes needed: a bone is turned so the line to its child points where
-- we want (smallest turn, whole subtree turns with it), 2-bone IK puts the wrist on a target, and the hand is turned
-- so its fingers + palm face where we want (palm side read from where the index and pinky bones are).
DoudouPet = DoudouPet or {}
local R = {}
DoudouPet.Rig = R

local sqrt, abs, cos, sin = math.sqrt, math.abs, math.cos, math.sin

-- ============================================================
-- per model: bone ids + each bone's subtree (itself + all children)
-- ============================================================
-- every bone the rig uses, found by NAME with LookupBone. (the old map went through GetBoneName(i), which returns
-- "__INVALIDBONE__" for bones like the fingers inside a BuildBonePositions callback on some models (kleiner, eli,
-- gman_high, breen) and on a fresh model: their arms never posed)
local NEED = { "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Spine2" }
for _, s in ipairs({ "R", "L" }) do
    -- (Clavicle + the arm's helper bones some models have: Wrist, Ulna, Elbow, Bicep, Shoulder, Trapezius, R.Helpers)
    for _, b in ipairs({ "UpperArm", "Forearm", "Hand", "Clavicle", "Wrist", "Ulna", "Elbow", "Bicep", "Shoulder", "Trapezius" }) do
        NEED[#NEED + 1] = "ValveBiped.Bip01_" .. s .. "_" .. b
    end
    for f = 0, 4 do
        for _, k in ipairs({ "", "1", "2" }) do NEED[#NEED + 1] = "ValveBiped.Bip01_" .. s .. "_Finger" .. f .. k end
    end
end
-- (a few bones to check a cached map against: right after a model change the name can already be the new one while
-- the bones are still the old model's)
local CHECK = { "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Finger1" }

local infos = {}
-- inCB = called from inside a BuildBonePositions callback: a map whose tree looked wrong is kept there, and only
-- built again from outside (the Think below), in case the engine answers differently inside a bone setup
function R.Info(ent, inCB)
    local mdl = ent:GetModel()
    if not mdl then return end
    local n = ent:GetBoneCount() or 0
    if n <= 0 then return end
    local info = infos[mdl]
    if info and info.n == n and (info.good or inCB or RealTime() < info.builtT + 0.25) then
        local same = true
        for k = 1, #CHECK do
            if (ent:LookupBone(CHECK[k]) or -1) ~= (info.ids[CHECK[k]] or -1) then same = false break end
        end
        if same then return info end
    end
    info = { ids = {}, kids = {}, n = n, builtT = RealTime() }
    for _, name in ipairs(NEED) do
        local id = ent:LookupBone(name)
        if id and id >= 0 and id < n then info.ids[name] = id end
    end
    local parent = {}
    for i = 0, n - 1 do parent[i] = ent:GetBoneParent(i) end
    for i = 0, n - 1 do info.kids[i] = { i } end
    for j = 0, n - 1 do
        local p = parent[j]
        local guard = 0
        while p and p >= 0 and guard < 64 do
            local k = info.kids[p]
            if not k then break end
            k[#k + 1] = j
            p = parent[p]
            guard = guard + 1
        end
    end
    -- is bone c somewhere under bone a in the tree?
    local function Under(c, a)
        local p, guard = parent[c], 0
        while p and p >= 0 and guard < 64 do
            if p == a then return true end
            p = parent[p]
            guard = guard + 1
        end
        return false
    end
    local function B(s, name) return info.ids["ValveBiped.Bip01_" .. s .. "_" .. name] end
    info.arm = {}
    local good = true
    for _, s in ipairs({ "R", "L" }) do
        local a = { up = B(s, "UpperArm"), fore = B(s, "Forearm"), hand = B(s, "Hand"), fingers = {} }
        -- the tree must be the arm we think it is (a bone turns its whole subtree): else not posed, built again soon
        local chain = a.up and a.fore and a.hand and Under(a.fore, a.up) and Under(a.hand, a.fore)
        if a.up and a.fore and a.hand and not chain then good = false end
        for f = 0, 4 do
            local ch = { B(s, "Finger" .. f), B(s, "Finger" .. f .. "1"), B(s, "Finger" .. f .. "2") }
            -- (a finger that doesn't hang under the hand in the game is left out: male_07, monk, police, odessa,
            -- female_04 + the Doudou playermodel give the pinky (Finger4) no parent at all, checked in game)
            if not (ch[1] and a.hand and Under(ch[1], a.hand)) then ch = {}
            elseif not (ch[2] and Under(ch[2], ch[1])) then ch = { ch[1] }
            elseif not (ch[3] and Under(ch[3], ch[2])) then ch = { ch[1], ch[2] } end
            a.fingers[f] = ch
        end
        -- (some playermodels have fewer fingers, the Doudou playermodel has 3: the palm side comes from the index and the
        -- outermost finger there is)
        a.pinky = a.fingers[4][1] or a.fingers[3][1] or a.fingers[2][1]
        -- (the helper bones, each only where it hangs: R.Helpers)
        a.clav = B(s, "Clavicle")
        a.helpers = {}
        for _, hn in ipairs({ "Wrist", "Ulna", "Elbow", "Bicep", "Shoulder", "Trapezius" }) do
            local id = B(s, hn)
            local par = (hn == "Wrist" or hn == "Ulna") and a.fore or (hn == "Trapezius" and a.clav or a.up)
            if id and par and parent[id] == par then a.helpers[hn] = id end
        end
        a.ok = chain and a.fingers[1][1] and a.fingers[2][1] and true or false
        -- (index + middle finger there by name but not under the hand: the tree looks wrong, build it again soon)
        if chain and not a.ok and B(s, "Finger1") and B(s, "Finger2") then good = false end
        info.arm[s] = a
    end
    info.spine = info.ids["ValveBiped.Bip01_Spine4"] or info.ids["ValveBiped.Bip01_Spine2"]
    info.good = good
    infos[mdl] = info
    return info
end

-- ============================================================
-- a working copy of the bone matrices as plain numbers: { px,py,pz, fx,fy,fz, lx,ly,lz, ux,uy,uz }
-- (forward = x axis, left = y axis, up = z axis of the bone)
-- ============================================================
local ctx = { ent = nil, b = {}, dirty = {}, info = nil }
function R.Begin(ent, info)
    ctx.ent, ctx.info = ent, info
    ctx.b = {}
    ctx.dirty = {}
    ctx.live = {}
    return ctx
end

local function Get(c, i)
    if not i then return nil end -- (a model missing that bone, e.g. no middle finger: GetBoneMatrix(nil) errors)
    local t = c.b[i]
    if t then return t end
    local m = c.ent:GetBoneMatrix(i)
    if not m then return nil end
    local p, f, r, u = m:GetTranslation(), m:GetForward(), m:GetRight(), m:GetUp()
    t = { p.x, p.y, p.z, f.x, f.y, f.z, -r.x, -r.y, -r.z, u.x, u.y, u.z }
    c.b[i] = t
    return t
end
R.Get = Get

function R.Pos(c, i)
    local t = Get(c, i)
    if not t then return nil end
    return t[1], t[2], t[3]
end

-- turn bone i's whole subtree by the 3x3 rotation (rows) around a pivot
local function RotSub(c, i, px, py, pz, r11, r12, r13, r21, r22, r23, r31, r32, r33)
    local kids = c.info.kids[i]
    if not kids then return end
    for k = 1, #kids do
        local j = kids[k]
        local t = Get(c, j)
        if t then
            local x, y, z = t[1] - px, t[2] - py, t[3] - pz
            t[1] = px + r11 * x + r12 * y + r13 * z
            t[2] = py + r21 * x + r22 * y + r23 * z
            t[3] = pz + r31 * x + r32 * y + r33 * z
            for o = 4, 10, 3 do
                local a, b2, d = t[o], t[o + 1], t[o + 2]
                t[o] = r11 * a + r12 * b2 + r13 * d
                t[o + 1] = r21 * a + r22 * b2 + r23 * d
                t[o + 2] = r31 * a + r32 * b2 + r33 * d
            end
            c.dirty[j] = true
        end
    end
end

local function Norm(x, y, z)
    local l = sqrt(x * x + y * y + z * z)
    if l < 1e-9 then return 0, 0, 1, 0 end
    return x / l, y / l, z / l, l
end
R.Norm = Norm

-- rotation (rows) around a unit axis by an angle (radians)
local function AxisRot(kx, ky, kz, a)
    local c, s = cos(a), sin(a)
    local t = 1 - c
    return t * kx * kx + c, t * kx * ky - s * kz, t * kx * kz + s * ky,
        t * kx * ky + s * kz, t * ky * ky + c, t * ky * kz - s * kx,
        t * kx * kz - s * ky, t * ky * kz + s * kx, t * kz * kz + c
end

-- smallest rotation taking unit a to unit b
local function FromTo(ax, ay, az, bx, by, bz)
    local vx, vy, vz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
    local c = ax * bx + ay * by + az * bz
    local s = sqrt(vx * vx + vy * vy + vz * vz)
    if s < 1e-7 then
        if c > 0 then return 1, 0, 0, 0, 1, 0, 0, 0, 1 end
        -- opposite: half turn around any axis at a right angle
        local px, py, pz = Norm(ay * 1 - az * 0, az * 0 - ax * 1, 0)
        if abs(ax) > 0.9 then px, py, pz = Norm(0, az, -ay) end
        return AxisRot(px, py, pz, math.pi)
    end
    return AxisRot(vx / s, vy / s, vz / s, math.atan2(s, c))
end

-- turn bone i (around its own spot) so the line to bone ch points along (dx,dy,dz), blended by w (0..1)
function R.Aim(c, i, ch, dx, dy, dz, w)
    local a, b = Get(c, i), Get(c, ch)
    if not a or not b then return end
    local cx, cy, cz, len = Norm(b[1] - a[1], b[2] - a[2], b[3] - a[3])
    if len < 1e-4 then return end
    dx, dy, dz = Norm(dx, dy, dz)
    if w < 1 then dx, dy, dz = Norm(cx + (dx - cx) * w, cy + (dy - cy) * w, cz + (dz - cz) * w) end
    RotSub(c, i, a[1], a[2], a[3], FromTo(cx, cy, cz, dx, dy, dz))
end

-- turn bone i around the axis (unit, through the bone) so vector cur (made perpendicular to the axis) lines up with des
function R.Roll(c, i, kx, ky, kz, curx, cury, curz, desx, desy, desz, w)
    local a = Get(c, i)
    if not a then return end
    local d1 = curx * kx + cury * ky + curz * kz
    curx, cury, curz = curx - kx * d1, cury - ky * d1, curz - kz * d1
    local d2 = desx * kx + desy * ky + desz * kz
    desx, desy, desz = desx - kx * d2, desy - ky * d2, desz - kz * d2
    local cx, cy, cz = cury * desz - curz * desy, curz * desx - curx * desz, curx * desy - cury * desx
    local sn = cx * kx + cy * ky + cz * kz
    local cs = curx * desx + cury * desy + curz * desz
    local ang = math.atan2(sn, cs) * w
    if abs(ang) < 1e-5 then return end
    RotSub(c, i, a[1], a[2], a[3], AxisRot(kx, ky, kz, ang))
end

-- write the changed bones back
local wm = Matrix()
local wv, wf, wr, wu = Vector(), Vector(), Vector(), Vector()
local function SetV(v, x, y, z) v.x = x v.y = y v.z = z end
function R.Commit(c)
    local ent = c.ent
    for j in pairs(c.dirty) do
        local t = c.b[j]
        local m = ent:GetBoneMatrix(j)
        if m and t then
            SetV(wv, t[1], t[2], t[3])
            SetV(wf, t[4], t[5], t[6])
            SetV(wr, -t[7], -t[8], -t[9])
            SetV(wu, t[10], t[11], t[12])
            m:SetTranslation(wv)
            m:SetForward(wf)
            m:SetRight(wr)
            m:SetUp(wu)
            ent:SetBoneMatrix(j, m)
        end
    end
    c.ent = nil
end

-- ============================================================
-- one arm. pose = { wx,wy,wz (wrist target, world), fx,fy,fz (finger direction), nx,ny,nz (palm faces),
--   ex,ey,ez (where the elbow points), spread (0..1), curl (radians per finger joint), thumb (0..1 out), point (bool) }
-- side = "R" or "L". w = blend from the animation (0) to this pose (1)
-- ============================================================
-- are the finger bones really built in this bone setup? (a lower LOD of some models, like the HL2 characters, leaves
-- them out: then their matrices are old ones, maybe from somewhere else entirely, and the hand must not be turned by
-- them). Live knuckles sit closer to the hand than the elbow does.
function R.FingersLive(c, a)
    local H, E = Get(c, a.hand), Get(c, a.fore)
    local I, M, P = Get(c, a.fingers[1][1]), Get(c, a.fingers[2][1]), Get(c, a.pinky)
    if not (H and E and I and M and P) then return false end
    local hx, hy, hz = H[1], H[2], H[3]
    local lim = (E[1] - hx) ^ 2 + (E[2] - hy) ^ 2 + (E[3] - hz) ^ 2
    return (I[1] - hx) ^ 2 + (I[2] - hy) ^ 2 + (I[3] - hz) ^ 2 < lim
        and (M[1] - hx) ^ 2 + (M[2] - hy) ^ 2 + (M[3] - hz) ^ 2 < lim
        and (P[1] - hx) ^ 2 + (P[2] - hy) ^ 2 + (P[3] - hz) ^ 2 < lim
end

local SPREAD = { [1] = 0.2, [2] = 0.0, [3] = -0.17, [4] = -0.36 } -- radians at spread 1 (+ = toward the thumb)
function R.Arm(c, side, p, w)
    local info = c.info
    local a = info.arm[side]
    if not a or not a.ok or w <= 0.001 then return end
    local S = Get(c, a.up)
    local E0 = Get(c, a.fore)
    local H0 = Get(c, a.hand)
    if not (S and E0 and H0) then return end
    local live = R.FingersLive(c, a)
    c.live[side] = live
    local sx, sy, sz = S[1], S[2], S[3]
    local _, _, _, L1 = Norm(E0[1] - sx, E0[2] - sy, E0[3] - sz)
    local _, _, _, L2 = Norm(H0[1] - E0[1], H0[2] - E0[2], H0[3] - E0[3])
    -- (an arm that this bone setup didn't build has an old hand spot: the forearm then comes out the wrong length)
    if L2 < L1 * 0.45 or L2 > L1 * 2.2 then return end
    -- blended wrist target
    local tx, ty, tz = H0[1] + (p.wx - H0[1]) * w, H0[2] + (p.wy - H0[2]) * w, H0[3] + (p.wz - H0[3]) * w
    local dx, dy, dz, d = Norm(tx - sx, ty - sy, tz - sz)
    d = math.Clamp(d, abs(L1 - L2) + 0.05, L1 + L2 - 0.05)
    tx, ty, tz = sx + dx * d, sy + dy * d, sz + dz * d
    local along = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
    local h = sqrt(math.max(0, L1 * L1 - along * along))
    -- elbow direction, made perpendicular to the shoulder -> wrist line
    local ex, ey, ez = p.ex, p.ey, p.ez
    local k = ex * dx + ey * dy + ez * dz
    ex, ey, ez = Norm(ex - dx * k, ey - dy * k, ez - dz * k)
    local elx, ely, elz = sx + dx * along + ex * h, sy + dy * along + ey * h, sz + dz * along + ez * h
    R.Aim(c, a.up, a.fore, elx - sx, ely - sy, elz - sz, 1)
    local E = Get(c, a.fore)
    R.Aim(c, a.fore, a.hand, tx - E[1], ty - E[2], tz - E[3], 1)
    -- (fingers not built in this setup: the arm is posed, the hand keeps its turn from the animation)
    if not live then return end

    -- the hand: fingers along f, palm facing n
    local fx, fy, fz = Norm(p.fx, p.fy, p.fz)
    local nx, ny, nz = p.nx, p.ny, p.nz
    local kk = nx * fx + ny * fy + nz * fz
    nx, ny, nz = Norm(nx - fx * kk, ny - fy * kk, nz - fz * kk)
    local sgn = (side == "R") and 1 or -1
    -- index -> pinky direction for that palm
    local ax, ay, az = (ny * fz - nz * fy) * sgn, (nz * fx - nx * fz) * sgn, (nx * fy - ny * fx) * sgn
    local mid = a.fingers[2][1]
    local H = Get(c, a.hand)
    local M = Get(c, mid)
    R.Aim(c, a.hand, mid, fx, fy, fz, w)
    H, M = Get(c, a.hand), Get(c, mid)
    local I, P = Get(c, a.fingers[1][1]), Get(c, a.pinky)
    if not (H and M and I and P) then return end
    local hx, hy, hz = Norm(M[1] - H[1], M[2] - H[2], M[3] - H[3])
    R.Roll(c, a.hand, hx, hy, hz, P[1] - I[1], P[2] - I[2], P[3] - I[3], ax, ay, az, w)

    -- fingers: fanned out by spread, each joint curled toward the palm side
    local spread, curl = p.spread or 0, p.curl or 0.3
    for f = 1, 4 do
        local ch = a.fingers[f]
        if ch[1] and ch[2] and ch[3] then
            local ang = SPREAD[f] * spread
            local bx, by, bz = Norm(fx * cos(ang) - ax * sin(ang), fy * cos(ang) - ay * sin(ang), fz * cos(ang) - az * sin(ang))
            local cu = curl
            if p.point and f == 1 then cu = 0.05 end
            if p.point and f > 1 then cu = 1.25 end
            for s = 1, 2 do
                local cc = cu * s * (s == 1 and 0.8 or 1)
                local sx2, sy2, sz2 = Norm(bx * cos(cc) + nx * sin(cc), by * cos(cc) + ny * sin(cc), bz * cos(cc) + nz * sin(cc))
                R.Aim(c, ch[s], ch[s + 1], sx2, sy2, sz2, w)
            end
        end
    end
    -- thumb: out to the side, a bit forward, a bit toward the palm side
    local th = a.fingers[0]
    if th[1] and th[2] and th[3] then
        local out = p.thumb or 0.6
        local bx, by, bz = Norm(fx * (1 - out * 0.5) - ax * out + nx * 0.35, fy * (1 - out * 0.5) - ay * out + ny * 0.35, fz * (1 - out * 0.5) - az * out + nz * 0.35)
        R.Aim(c, th[1], th[2], bx, by, bz, w)
        local cu = (p.point and 0.7 or curl * 0.6)
        local sx2, sy2, sz2 = Norm(bx * cos(cu) + nx * sin(cu) + fx * 0.3, by * cos(cu) + ny * sin(cu) + fy * 0.3, bz * cos(cu) + nz * sin(cu) + fz * 0.3)
        R.Aim(c, th[2], th[3], sx2, sy2, sz2, w)
    end
end

-- ============================================================
-- holding something round with the whole hand (2026-10-03: carrying her under the armpits). The hand comes as a
-- full frame: wrist spot W, fingers f (hand bone -> middle knuckle), palm normal n (into what it holds). The elbow
-- goes where the forearm lines up with that hand (the arm aims, the wrist never takes up the slack), both arm bones
-- turn about their own length so the elbow bends like a hinge, and the fingers + thumb curl until they lie on the
-- held body (sdf = its distance field).
-- ============================================================
local function Cross(ax, ay, az, bx, by, bz) return ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx end
R.Cross = Cross

-- v turned about the unit axis k by ang (radians, right handed)
local function Rot(vx, vy, vz, kx, ky, kz, ang)
    local c, s = cos(ang), sin(ang)
    local d = (kx * vx + ky * vy + kz * vz) * (1 - c)
    local cx, cy, cz = Cross(kx, ky, kz, vx, vy, vz)
    return vx * c + cx * s + kx * d, vy * c + cy * s + ky * d, vz * c + cz * s + kz * d
end
R.Rot = Rot

-- the forearm's way for a wrist at W: on the cone this arm allows (|W - g * L2 - S| = L1), as close to f as it gets
-- (h: the side to take when f lies right on the shoulder -> wrist line). returns g, the bend left between g and f
-- (degrees) and the wrist spot (pulled into reach)
function R.ConeDir(sx, sy, sz, L1, L2, wx, wy, wz, fx, fy, fz, hx, hy, hz)
    local ax, ay, az, d = Norm(wx - sx, wy - sy, wz - sz)
    d = math.Clamp(d, abs(L1 - L2) + 0.05, L1 + L2 - 0.05)
    wx, wy, wz = sx + ax * d, sy + ay * d, sz + az * d
    local c0 = math.Clamp((d * d + L2 * L2 - L1 * L1) / (2 * d * L2), -1, 1)
    local s0 = sqrt(1 - c0 * c0)
    local k = fx * ax + fy * ay + fz * az
    local bx, by, bz, bl = Norm(fx - ax * k, fy - ay * k, fz - az * k)
    if bl < 1e-4 then
        local kh = hx * ax + hy * ay + hz * az
        bx, by, bz = Norm(hx - ax * kh, hy - ay * kh, hz - az * kh)
    end
    local gx, gy, gz = ax * c0 + bx * s0, ay * c0 + by * s0, az * c0 + bz * s0
    return gx, gy, gz, math.deg(math.acos(math.Clamp(gx * fx + gy * fy + gz * fz, -1, 1))), wx, wy, wz
end

-- every spot the elbow can be at for a wrist at W: a circle round the shoulder -> wrist line. returns its middle,
-- radius, the line's way (unit) and the wrist spot (pulled into reach, as R.ConeDir does)
function R.ElbowCircle(sx, sy, sz, L1, L2, wx, wy, wz)
    local ax, ay, az, d = Norm(wx - sx, wy - sy, wz - sz)
    d = math.Clamp(d, abs(L1 - L2) + 0.05, L1 + L2 - 0.05)
    local along = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
    local h = sqrt(math.max(0, L1 * L1 - along * along))
    return sx + ax * along, sy + ay * along, sz + az * along, h, ax, ay, az, sx + ax * d, sy + ay * d, sz + az * d
end

-- turn bone i (around its own spot) so its own x axis points along d (bones without a child: finger tips)
function R.AimX(c, i, dx, dy, dz, w)
    local a = Get(c, i)
    if not a then return end
    local cx, cy, cz = Norm(a[4], a[5], a[6])
    dx, dy, dz = Norm(dx, dy, dz)
    if w < 1 then dx, dy, dz = Norm(cx + (dx - cx) * w, cy + (dy - cy) * w, cz + (dz - cz) * w) end
    RotSub(c, i, a[1], a[2], a[3], FromTo(cx, cy, cz, dx, dy, dz))
end

-- one finger (bones ids, tip = how far its tip is past the last joint) curled in the plane (b, toward q): one total
-- curl split over the joints by share, the smallest that puts the tip off above the held surface (bisection). A
-- finger that can't reach it, or no surface: relax. grab blends relax (0) -> wrapped (1). returns the tip's distance
local TIP = { [0] = 1.0, [1] = 0.95, [2] = 1.0, [3] = 0.95, [4] = 0.8 }
local SHARE = { 0.38, 0.36, 0.26 }
local THUMB_SHARE = { 0.2, 0.45, 0.35 }
local THUMB = { 0.55, 0.63, 0.55 } -- (the thumb's own rest direction in the hand: it lands on what the palm holds)
local THUMB_SHARE2 = { 0.55, 0.45 } -- (the thumb's last two bones, when they lie along her: R.Grip thumbT)
local thumbRest = {}
local lens = {}
local function Wrap(c, ids, bx, by, bz, qx, qy, qz, tip, sdf, off, share, minTot, maxTot, relax, grab, w, minCurl)
    local n = #ids
    local A = Get(c, ids[1])
    if not A then return end
    for k = 1, n do
        if k < n then
            local P, Q = Get(c, ids[k]), Get(c, ids[k + 1])
            if not (P and Q) then return end
            local _, _, _, l = Norm(Q[1] - P[1], Q[2] - P[2], Q[3] - P[3])
            lens[k] = l
        else
            lens[k] = tip
        end
    end
    local sx, sy, sz = A[1], A[2], A[3]
    local function TipAt(total)
        local px, py, pz, cum = sx, sy, sz, 0
        for k = 1, n do
            cum = cum + total * share[k]
            local cc, ss = cos(cum), sin(cum)
            px, py, pz = px + (bx * cc + qx * ss) * lens[k], py + (by * cc + qy * ss) * lens[k], pz + (bz * cc + qz * ss) * lens[k]
        end
        return px, py, pz
    end
    local total = relax
    if sdf and grab > 0.001 then
        local lo, hi = minTot, maxTot
        if sdf(TipAt(lo)) <= off then
            total = lo
        elseif sdf(TipAt(hi)) < off then
            for _ = 1, 16 do
                local m = (lo + hi) * 0.5
                if sdf(TipAt(m)) > off then lo = m else hi = m end
            end
            total = (lo + hi) * 0.5
        end
        -- (short fingers already lying on her would stay stiff and straight: a holding hand always curls a little)
        if minCurl and total < minCurl then total = minCurl end
        total = relax + (total - relax) * grab
    end
    local cum = 0
    for k = 1, n do
        cum = cum + total * share[k]
        local cc, ss = cos(cum), sin(cum)
        local dx, dy, dz = bx * cc + qx * ss, by * cc + qy * ss, bz * cc + qz * ss
        if k < n then R.Aim(c, ids[k], ids[k + 1], dx, dy, dz, w) else R.AimX(c, ids[k], dx, dy, dz, w) end
    end
    if sdf then return sdf(TipAt(total)) end
end

-- one finger laid onto what it holds joint by joint (2026-10-03, the carry's "only the finger tips touch her"): each
-- joint in turn curls (in the plane b -> q) just enough that its bone's end sits cfg.offs[k] above the surface
-- (bisection per joint, the joint's limits cfg.lo[k] .. cfg.hi[k] past the joint before it), so the pads lie on her
-- along the whole finger and it curls round her as far as she curves away. grab blends from an even relaxed curl
-- (relax, split by share) to that. returns the tip's distance to the surface
local angs = {}
local function SegEnd(px, py, pz, bx, by, bz, qx, qy, qz, l, ak)
    local cc, ss = cos(ak), sin(ak)
    return px + (bx * cc + qx * ss) * l, py + (by * cc + qy * ss) * l, pz + (bz * cc + qz * ss) * l
end
local function WrapContour(c, ids, bx, by, bz, qx, qy, qz, tip, sdf, cfg, relax, grab, share, w)
    local n = #ids
    local A = Get(c, ids[1])
    if not A or n < 1 then return end
    for k = 1, n do
        if k < n then
            local P, Q = Get(c, ids[k]), Get(c, ids[k + 1])
            if not (P and Q) then return end
            local _, _, _, l = Norm(Q[1] - P[1], Q[2] - P[2], Q[3] - P[3])
            lens[k] = l
        else
            lens[k] = tip
        end
    end
    local offs, los, his = cfg.offs, cfg.lo, cfg.hi
    local px, py, pz, a = A[1], A[2], A[3], 0
    for k = 1, n do
        local l = lens[k]
        local off = offs[k] or offs[#offs]
        local lo, hi = a + (los[k] or 0), a + (his[k] or 1.2)
        local ak
        if not sdf or grab <= 0.001 then
            ak = a
        elseif sdf(SegEnd(px, py, pz, bx, by, bz, qx, qy, qz, l, lo)) <= off then
            ak = lo
        elseif sdf(SegEnd(px, py, pz, bx, by, bz, qx, qy, qz, l, hi)) > off then
            ak = hi
        else
            for _ = 1, 14 do
                local m = (lo + hi) * 0.5
                if sdf(SegEnd(px, py, pz, bx, by, bz, qx, qy, qz, l, m)) > off then lo = m else hi = m end
            end
            ak = (lo + hi) * 0.5
        end
        angs[k] = ak
        px, py, pz = SegEnd(px, py, pz, bx, by, bz, qx, qy, qz, l, ak)
        a = ak
    end
    local cum = 0
    local tx, ty, tz = A[1], A[2], A[3]
    for k = 1, n do
        cum = cum + relax * (share[k] or 0)
        local ak = cum + (angs[k] - cum) * grab
        local cc, ss = cos(ak), sin(ak)
        local dx, dy, dz = bx * cc + qx * ss, by * cc + qy * ss, bz * cc + qz * ss
        if k < n then R.Aim(c, ids[k], ids[k + 1], dx, dy, dz, w) else R.AimX(c, ids[k], dx, dy, dz, w) end
        tx, ty, tz = tx + dx * lens[k], ty + dy * lens[k], tz + dz * lens[k]
    end
    if sdf then return sdf(tx, ty, tz) end
end

-- (does the thumb as posed now go into something to avoid: its last two bones' spots, half way along them, the tip)
local function ThumbHits(c, th, avoid)
    local hit = false
    for k = 2, #th do
        local P = Get(c, th[k])
        if P then
            local Q = th[k + 1] and Get(c, th[k + 1])
            local qx, qy, qz
            if Q then
                qx, qy, qz = Q[1], Q[2], Q[3]
            else
                local fx, fy, fz = Norm(P[4], P[5], P[6])
                qx, qy, qz = P[1] + fx * TIP[0], P[2] + fy * TIP[0], P[3] + fz * TIP[0]
            end
            if avoid(P[1], P[2], P[3]) > -0.15 or avoid((P[1] + qx) * 0.5, (P[2] + qy) * 0.5, (P[3] + qz) * 0.5) > -0.15
                or (not Q and avoid(qx, qy, qz) > -0.15) then
                hit = true
            end
        end
    end
    return hit
end

-- the outward normal of the surface at a spot (from its distance field)
local function SDFNormal(sdf, x, y, z)
    local e = 0.05
    return Norm(sdf(x + e, y, z) - sdf(x - e, y, z), sdf(x, y + e, z) - sdf(x, y - e, z), sdf(x, y, z + e) - sdf(x, y, z - e))
end

-- p: wx,wy,wz (wrist spot), fx,fy,fz (fingers' way), nx,ny,nz (palm normal), hx,hy,hz (elbow side if ever needed),
--   maxBend (degrees: the wrist never bends more), sdf (function(x, y, z) -> distance to the held body, or nil), off
--   (finger bones' height over it), grab (0 = open, relaxed .. 1 = holding), relax (curl when not holding, radians),
--   spread, thumb = { along the hand, out to its side, toward the palm }, thumbRelax, follow (0..1: the hand turns to
--   carry on along the forearm instead, for an empty hand), minCurl (fingers holding on curl at least this much),
--   contour = { offs, lo, hi } (fingers laid onto the surface joint by joint, WrapContour, instead of one curl that
--   only puts the tip on it), thumbT = { up, offs, lo, hi } (the thumb's last two bones laid along the surface too),
--   avoid (function(x, y, z) -> how deep a spot is inside something the thumb must stay out of, e.g. her legs)
-- w: from the animation (0) to this (1). returns the wrist's bend (degrees, forearm vs hand) as posed
function R.Grip(c, side, p, w)
    local info = c.info
    local a = info.arm[side]
    if not a or not a.ok or w <= 0.001 then return end
    local S, E0, H0 = Get(c, a.up), Get(c, a.fore), Get(c, a.hand)
    if not (S and E0 and H0) then return end
    local live = R.FingersLive(c, a)
    c.live[side] = live
    local sx, sy, sz = S[1], S[2], S[3]
    local _, _, _, L1 = Norm(E0[1] - sx, E0[2] - sy, E0[3] - sz)
    local _, _, _, L2 = Norm(H0[1] - E0[1], H0[2] - E0[2], H0[3] - E0[3])
    -- (an arm that this bone setup didn't build has an old hand spot: the forearm then comes out the wrong length)
    if L2 < L1 * 0.45 or L2 > L1 * 2.2 then return end
    local fx, fy, fz = Norm(p.fx, p.fy, p.fz)
    local nx, ny, nz = p.nx, p.ny, p.nz
    local tx, ty, tz = p.wx, p.wy, p.wz
    if w < 1 then
        -- (easing in from the animation: wrist spot, fingers' way and palm from the animated hand)
        local M0 = Get(c, a.fingers[2][1])
        local hfx, hfy, hfz = fx, fy, fz
        if M0 and live then hfx, hfy, hfz = Norm(M0[1] - H0[1], M0[2] - H0[2], M0[3] - H0[3]) end
        tx, ty, tz = H0[1] + (tx - H0[1]) * w, H0[2] + (ty - H0[2]) * w, H0[3] + (tz - H0[3]) * w
        fx, fy, fz = Norm(hfx + (fx - hfx) * w, hfy + (fy - hfy) * w, hfz + (fz - hfz) * w)
        nx, ny, nz = -H0[7] + (nx + H0[7]) * w, -H0[8] + (ny + H0[8]) * w, -H0[9] + (nz + H0[9]) * w
    end
    local kk = nx * fx + ny * fy + nz * fz
    nx, ny, nz = Norm(nx - fx * kk, ny - fy * kk, nz - fz * kk)
    -- the arm: the forearm along the hand as far as this arm allows
    local gx, gy, gz, _, wx, wy, wz = R.ConeDir(sx, sy, sz, L1, L2, tx, ty, tz, fx, fy, fz, p.hx or 0, p.hy or 0, p.hz or -1)
    local follow = p.follow or 0
    if follow > 0.001 then
        -- (not holding anything: the hand simply carries on along the forearm)
        fx, fy, fz = Norm(fx + (gx - fx) * follow, fy + (gy - fy) * follow, fz + (gz - fz) * follow)
        kk = nx * fx + ny * fy + nz * fz
        nx, ny, nz = Norm(nx - fx * kk, ny - fy * kk, nz - fz * kk)
        gx, gy, gz, _, wx, wy, wz = R.ConeDir(sx, sy, sz, L1, L2, tx, ty, tz, fx, fy, fz, p.hx or 0, p.hy or 0, p.hz or -1)
    end
    -- (an elbow hint, 2026-10-06: ex,ey,ez = the way the elbow should point from the shoulder -> wrist line, elbowW =
    -- how much it wins over "the forearm along the hand". The elbow turns round its circle toward it: near a straight
    -- hand -> shoulder line that choice flips sides from one frame to the next (the carry scritch's elbow flip), and
    -- petting her picks the elbow by its own costs, cl_car.lua)
    local ew = p.elbowW or 0
    if ew > 0.001 and p.ex then
        local cx, cy, cz, h, ax, ay, az = R.ElbowCircle(sx, sy, sz, L1, L2, wx, wy, wz)
        local e1x, e1y, e1z, l1 = Norm(wx - gx * L2 - cx, wy - gy * L2 - cy, wz - gz * L2 - cz)
        local k = p.ex * ax + p.ey * ay + p.ez * az
        local e2x, e2y, e2z, l2 = Norm(p.ex - ax * k, p.ey - ay * k, p.ez - az * k)
        if l2 > 1e-4 and h > 1e-3 then
            if l1 < 1e-4 then e1x, e1y, e1z = e2x, e2y, e2z end
            local crx, cry, crz = Cross(e1x, e1y, e1z, e2x, e2y, e2z)
            local ang = math.atan2(crx * ax + cry * ay + crz * az, e1x * e2x + e1y * e2y + e1z * e2z) * math.min(1, ew)
            local rx2, ry2, rz2 = Rot(e1x, e1y, e1z, ax, ay, az, ang)
            gx, gy, gz = Norm(wx - (cx + rx2 * h), wy - (cy + ry2 * h), wz - (cz + rz2 * h))
        end
    end
    local ex, ey, ez = wx - gx * L2, wy - gy * L2, wz - gz * L2
    R.Aim(c, a.up, a.fore, ex - sx, ey - sy, ez - sz, 1)
    local ux, uy, uz = Norm(ex - sx, ey - sy, ez - sz)
    local hix, hiy, hiz, hl = Norm(Cross(ux, uy, uz, gx, gy, gz))
    -- (the elbow's hinge, -z of both arm bones, across the bend; faded out on a nearly straight arm)
    local hw = math.Clamp((hl - 0.03) / 0.12, 0, 1)
    if hw > 0 then
        local U = Get(c, a.up)
        R.Roll(c, a.up, ux, uy, uz, U[10], U[11], U[12], -hix, -hiy, -hiz, hw)
    end
    local E = Get(c, a.fore)
    R.Aim(c, a.fore, a.hand, wx - E[1], wy - E[2], wz - E[3], 1)
    E = Get(c, a.fore)
    local qx, qy, qz = Norm(wx - E[1], wy - E[2], wz - E[3])
    if hw > 0 then R.Roll(c, a.fore, qx, qy, qz, E[10], E[11], E[12], -hix, -hiy, -hiz, hw) end
    -- (fingers not built in this setup: the arm is posed, the hand keeps its turn from the animation)
    if not live then return end
    -- the hand: never bent further than maxBend from the forearm
    local maxb = math.rad(p.maxBend or 28)
    local cd = math.Clamp(qx * fx + qy * fy + qz * fz, -1, 1)
    if math.acos(cd) > maxb then
        local rx, ry, rz, rl = Norm(fx - qx * cd, fy - qy * cd, fz - qz * cd)
        if rl < 1e-4 then rx, ry, rz = nx, ny, nz end
        fx, fy, fz = Norm(qx * cos(maxb) + rx * sin(maxb), qy * cos(maxb) + ry * sin(maxb), qz * cos(maxb) + rz * sin(maxb))
        kk = nx * fx + ny * fy + nz * fz
        nx, ny, nz = Norm(nx - fx * kk, ny - fy * kk, nz - fz * kk)
    end
    local sgn = (side == "R") and 1 or -1
    -- index -> little finger for that palm
    local ax, ay, az = (ny * fz - nz * fy) * sgn, (nz * fx - nx * fz) * sgn, (nx * fy - ny * fx) * sgn
    local mid = a.fingers[2][1]
    R.Aim(c, a.hand, mid, fx, fy, fz, 1)
    local H, M = Get(c, a.hand), Get(c, mid)
    local I, P = Get(c, a.fingers[1][1]), Get(c, a.pinky)
    if not (H and M and I and P) then return end
    local hx, hy, hz = Norm(M[1] - H[1], M[2] - H[2], M[3] - H[3])
    R.Roll(c, a.hand, hx, hy, hz, P[1] - I[1], P[2] - I[2], P[3] - I[3], ax, ay, az, 1)
    -- fingers, from the hand as posed now: along the hand, fanned by spread, curled toward the palm onto her
    H, M = Get(c, a.hand), Get(c, mid)
    hx, hy, hz = Norm(M[1] - H[1], M[2] - H[2], M[3] - H[3])
    local px, py, pz = -H[7], -H[8], -H[9]
    kk = px * hx + py * hy + pz * hz
    px, py, pz = Norm(px - hx * kk, py - hy * kk, pz - hz * kk)
    local rx, ry, rz = Norm((py * hz - pz * hy) * sgn, (pz * hx - px * hz) * sgn, (px * hy - py * hx) * sgn)
    local sdf, off, grab, relax = p.sdf, p.off or 0.45, p.grab or 1, p.relax or 0.7
    local spread = p.spread or 0.1
    for f = 1, 4 do
        local ch = a.fingers[f]
        if ch[1] and ch[2] then
            local ang = SPREAD[f] * spread
            local bx, by, bz = Norm(hx * cos(ang) - rx * sin(ang), hy * cos(ang) - ry * sin(ang), hz * cos(ang) - rz * sin(ang))
            if p.contour and sdf then
                WrapContour(c, ch, bx, by, bz, px, py, pz, TIP[f], sdf, p.contour, relax, grab, SHARE, 1)
            else
                Wrap(c, ch, bx, by, bz, px, py, pz, TIP[f], sdf, off, SHARE, -0.15, 3.0, relax, grab, 1, p.minCurl or 0.4)
            end
        end
    end
    -- thumb: its first bone out from the hand (along it, out to its side, toward the palm), curled toward her too
    local th = a.fingers[0]
    if th[1] and th[2] and p.thumbT and sdf then
        -- (holding her: the thumb's first bone set out from the hand by thumb, its other two lie along her fur from
        -- its knuckle on: a bit lifted off her at first (up), then curled back onto her joint by joint. grab 0 = the
        -- same two bones simply carry on from the first, gently curled toward the palm)
        local tt = p.thumbT
        -- (avoid: something the thumb must stay out of, e.g. her front legs: it tucks in along the hand, a bit more
        -- each try, until it's clear)
        local tries = p.avoid and 4 or 1
        for try = 1, tries do
            local tb = p.thumb or THUMB
            if try > 1 then
                local u = (try - 1) / (tries - 1)
                tb = { tb[1] + (1 - tb[1]) * u, tb[2] + (0.02 - tb[2]) * u, tb[3] + (0.12 - tb[3]) * u }
            end
            local bx, by, bz = Norm(hx * tb[1] - rx * tb[2] + px * tb[3], hy * tb[1] - ry * tb[2] + py * tb[3], hz * tb[1] - rz * tb[2] + pz * tb[3])
            R.Aim(c, th[1], th[2], bx, by, bz, 1)
            local K = Get(c, th[2])
			if not K then break end
            local gx2, gy2, gz2 = SDFNormal(sdf, K[1], K[2], K[3])
            kk = bx * gx2 + by * gy2 + bz * gz2
            local dx, dy, dz = Norm(bx - gx2 * kk, by - gy2 * kk, bz - gz2 * kk)
            local up = tt.up or 0.1
            dx, dy, dz = Norm(dx * cos(up) + gx2 * sin(up), dy * cos(up) + gy2 * sin(up), dz * cos(up) + gz2 * sin(up))
            kk = -(gx2 * dx + gy2 * dy + gz2 * dz)
            local qx2, qy2, qz2 = Norm(-gx2 - dx * kk, -gy2 - dy * kk, -gz2 - dz * kk)
            if grab < 0.999 then
                -- (from the first bone's own way + curl toward the palm side, to along her fur)
                local ox, oy, oz = Norm(px - bx * (px * bx + py * by + pz * bz), py - by * (px * bx + py * by + pz * bz), pz - bz * (px * bx + py * by + pz * bz))
                dx, dy, dz = Norm(bx + (dx - bx) * grab, by + (dy - by) * grab, bz + (dz - bz) * grab)
                qx2, qy2, qz2 = ox + (qx2 - ox) * grab, oy + (qy2 - oy) * grab, oz + (qz2 - oz) * grab
                kk = qx2 * dx + qy2 * dy + qz2 * dz
                qx2, qy2, qz2 = Norm(qx2 - dx * kk, qy2 - dy * kk, qz2 - dz * kk)
            end
            thumbRest[1], thumbRest[2] = th[2], th[3]
            WrapContour(c, thumbRest, dx, dy, dz, qx2, qy2, qz2, TIP[0], sdf, tt, p.thumbRelax or 0.35, grab, THUMB_SHARE2, 1)
            if try == tries or not ThumbHits(c, th, p.avoid) then break end
        end
    elseif th[1] and th[2] then
        local tb = p.thumb or THUMB
        local bx, by, bz = Norm(hx * tb[1] - rx * tb[2] + px * tb[3], hy * tb[1] - ry * tb[2] + py * tb[3], hz * tb[1] - rz * tb[2] + pz * tb[3])
        local cx2, cy2, cz2 = px, py, pz
        if sdf and grab > 0.001 then
            local T0 = Get(c, th[1])
            local e = 0.05
            local gx2 = sdf(T0[1] + e, T0[2], T0[3]) - sdf(T0[1] - e, T0[2], T0[3])
            local gy2 = sdf(T0[1], T0[2] + e, T0[3]) - sdf(T0[1], T0[2] - e, T0[3])
            local gz2 = sdf(T0[1], T0[2], T0[3] + e) - sdf(T0[1], T0[2], T0[3] - e)
            local ix, iy, iz = Norm(-gx2, -gy2, -gz2)
            cx2, cy2, cz2 = px + (ix - px) * grab, py + (iy - py) * grab, pz + (iz - pz) * grab
        end
        kk = cx2 * bx + cy2 * by + cz2 * bz
        cx2, cy2, cz2 = Norm(cx2 - bx * kk, cy2 - by * kk, cz2 - bz * kk)
        Wrap(c, th, bx, by, bz, cx2, cy2, cz2, TIP[0], sdf, off, THUMB_SHARE, -0.6, 1.6, p.thumbRelax or 0.35, grab, 1)
    end
    return math.deg(math.acos(math.Clamp(qx * hx + qy * hy + qz * hz, -1, 1)))
end

-- the wrist's bend as posed right now (degrees): forearm (elbow -> wrist) vs hand (wrist -> middle knuckle)
function R.WristBend(c, side)
    local a = c.info and c.info.arm[side]
    if not a or not a.ok then return nil end
    local E, H, M = Get(c, a.fore), Get(c, a.hand), Get(c, a.fingers[2][1])
    if not (E and H and M) then return nil end
    local ux, uy, uz = Norm(H[1] - E[1], H[2] - E[2], H[3] - E[3])
    local hx, hy, hz = Norm(M[1] - H[1], M[2] - H[2], M[3] - H[3])
    return math.deg(math.acos(math.Clamp(ux * hx + uy * hy + uz * hz, -1, 1))), Vector(H[1], H[2], H[3]), Vector(M[1], M[2], M[3])
end

-- ============================================================
-- the arm's helper bones (2026-10-06). The HL2 citizens, the Doudou playermodel and the c_arms hands have helper
-- bones the engine turns with the arm ("quaternion interpolation" procedural bones): Wrist + Ulna under the forearm
-- follow the hand's twist (all of it / half), so the skin twists along the whole forearm; Elbow takes half the
-- elbow's bend; Bicep, Shoulder + Trapezius follow the upper arm. The engine sets them BEFORE a BuildBonePositions
-- callback: an arm posed here keeps the animation's helpers (measured: the player's never moved with the posed hand)
-- and the skin creases, the wrist twists into a stump. R.Helpers does what the engine would (bone_setup
-- DoQuatInterpBone) with the posed arm, from the standard ValveBiped triggers (read from male_07.mdl: female_04 + the
-- Doudou playermodel have exactly the same, c_arms_citizen the same Wrist + Ulna). Each helper of each model is
-- checked once against the engine's own result in the animation (R.HelperCheck): one that doesn't match (kleiner's
-- Shoulder + Trapezius) is left alone.
-- ============================================================
-- per helper: { parent, control, the control's parent (arm keys), triggers = { inv tolerance, trigger quaternion
-- (x, y, z, w: the control's turn vs its parent), the helper's quaternion (vs its parent) } }
local HELP = {
    R = {
        Wrist = { "fore", "hand", "fore", {
            { 0.6366, -0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, -0.5, 0.5, 0.5, 0.5, 0, 0, 0, 1 },
            { 0.6366, -0.5, -0.5, -0.5, 0.5, 0, 0, 0, 1 }, { 0.6366, 0, 0, -0.7071, 0.7071, 0.7071, 0, 0, 0.7071 },
            { 0.6366, 0, 0, 0.7071, 0.7071, 0.7071, 0, 0, 0.7071 }, { 0.6366, 0, 0, 0, 1, 0.7071, 0, 0, 0.7071 },
            { 0.6366, 1, 0, 0, 0, -0.7071, 0, 0, 0.7071 } } },
        Ulna = { "fore", "hand", "fore", {
            { 0.6366, -0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, -0.5, 0.5, 0.5, 0.5, 0, 0, 0, 1 },
            { 0.6366, -0.5, -0.5, -0.5, 0.5, 0, 0, 0, 1 }, { 0.6366, 0, 0, -0.7071, 0.7071, 0.3827, 0, 0, 0.9239 },
            { 0.6366, 0, 0, 0.7071, 0.7071, 0.3827, 0, 0, 0.9239 }, { 0.6366, 0, 0, 0, 1, 0.3827, 0, 0, 0.9239 },
            { 0.6366, 1, 0, 0, 0, -0.3827, 0, 0, 0.9239 } } },
        Elbow = { "up", "fore", "up", {
            { 0.6366, 0, 0, 0, 1, 0, 0, 0, 1 }, { 0.6366, 0, 0, -0.7071, 0.7071, 0, 0, -0.3827, 0.9239 } } },
        Bicep = { "up", "up", "clav", {
            { 0.6366, 0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, 1, 0, 0, 0, -0.3827, 0, 0, 0.9239 },
            { 0.6366, 0, 0, 0, 1, 0.3827, 0, 0, 0.9239 }, { 0.6366, -0.7071, 0, 0.7071, 0, 0, 0, 0, 1 } } },
        Shoulder = { "up", "up", "clav", {
            { 0.6366, 0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, 1, 0, 0, 0, -0.7071, 0, 0, 0.7071 },
            { 0.6366, 0, 0, 0, 1, 0.7071, 0, 0, 0.7071 }, { 0.6366, -0.7071, 0, 0.7071, 0, 0, 0, 0, 1 },
            { 0.6366, 0, 0, -0.3827, 0.9239, 0.7071, 0, 0, 0.7071 } } },
        Trapezius = { "clav", "up", "clav", {
            { 0.6366, 0, 0, 0, 1, 0, 0, 0, 1 }, { 0.6366, 0.7071, 0, 0, 0.7071, 0, 0, 0, 1 },
            { 0.6366, -0.7071, 0, 0.7071, 0, 0, 0.3007, 0, 0.9537 }, { 1.2732, 0.7499, -0.2075, 0.5641, -0.2764, 0, -0.2588, 0, 0.9659 } } },
    },
    L = {
        Wrist = { "fore", "hand", "fore", {
            { 0.6366, 0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, 0.5, -0.5, 0.5, 0.5, 0, 0, 0, 1 },
            { 0.6366, 0.5, 0.5, -0.5, 0.5, 0, 0, 0, 1 }, { 0.6366, 0, 0, -0.7071, 0.7071, -0.7071, 0, 0, 0.7071 },
            { 0.6366, 0, 0, 0.7071, 0.7071, -0.7071, 0, 0, 0.7071 }, { 0.6366, 0, 0, 0, 1, -0.7071, 0, 0, 0.7071 },
            { 0.6366, 1, 0, 0, 0, 0.7071, 0, 0, 0.7071 } } },
        Ulna = { "fore", "hand", "fore", {
            { 0.6366, 0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, 0.5, -0.5, 0.5, 0.5, 0, 0, 0, 1 },
            { 0.6366, 0.5, 0.5, -0.5, 0.5, 0, 0, 0, 1 }, { 0.6366, 0, 0, -0.7071, 0.7071, -0.3827, 0, 0, 0.9239 },
            { 0.6366, 0, 0, 0.7071, 0.7071, -0.3827, 0, 0, 0.9239 }, { 0.6366, 0, 0, 0, 1, -0.3827, 0, 0, 0.9239 },
            { 0.6366, 1, 0, 0, 0, 0.3827, 0, 0, 0.9239 } } },
        Elbow = { "up", "fore", "up", {
            { 0.6366, 0, 0, 0, 1, 0, 0, 0, 1 }, { 0.6366, 0, 0, -0.7071, 0.7071, 0, 0, -0.3827, 0.9239 } } },
        Bicep = { "up", "up", "clav", {
            { 0.6366, -0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, 1, 0, 0, 0, 0.2588, 0, 0, 0.9659 },
            { 0.6366, 0, 0, 0, 1, -0.2588, 0, 0, 0.9659 }, { 0.6366, 0.7071, 0, 0.7071, 0, 0.1305, 0, 0, 0.9914 } } },
        Shoulder = { "up", "up", "clav", {
            { 0.6366, -0.7071, 0, 0, 0.7071, 0, 0, 0, 1 }, { 0.6366, 1, 0, 0, 0, 0.7071, 0, 0, 0.7071 },
            { 0.6366, 0, 0, 0, 1, -0.7071, 0, 0, 0.7071 }, { 0.6366, 0.7071, 0, 0.7071, 0, 0, 0, 0, 1 },
            { 0.6366, 0, 0, -0.3827, 0.9239, -0.7071, 0, 0, 0.7071 }, { 0.6366, -0.5, 0.5, -0.5, 0.5, 0, 0, 0, 1 } } },
        Trapezius = { "clav", "up", "clav", {
            { 0.6366, 0, 0, 0, 1, 0, 0, 0, 1 }, { 0.6366, -0.7071, 0, 0, 0.7071, 0, 0, 0, 1 },
            { 0.6366, 0.7071, 0, 0.7071, 0, 0, -0.3007, 0, 0.9537 }, { 1.2732, 0.7499, 0.2075, -0.5641, -0.2764, 0, 0.2588, 0, 0.9659 } } },
    },
}
local HNAMES = { "Wrist", "Ulna", "Elbow", "Bicep", "Shoulder", "Trapezius" }

-- bone C's turn relative to bone P as a quaternion (x, y, z, w), from two working-copy frames (scale safe)
local function RelQuat(P, C)
    local k = 1 / math.max(1e-9, sqrt(P[4] * P[4] + P[5] * P[5] + P[6] * P[6]) * sqrt(C[4] * C[4] + C[5] * C[5] + C[6] * C[6]))
    local m00 = (P[4] * C[4] + P[5] * C[5] + P[6] * C[6]) * k
    local m01 = (P[4] * C[7] + P[5] * C[8] + P[6] * C[9]) * k
    local m02 = (P[4] * C[10] + P[5] * C[11] + P[6] * C[12]) * k
    local m10 = (P[7] * C[4] + P[8] * C[5] + P[9] * C[6]) * k
    local m11 = (P[7] * C[7] + P[8] * C[8] + P[9] * C[9]) * k
    local m12 = (P[7] * C[10] + P[8] * C[11] + P[9] * C[12]) * k
    local m20 = (P[10] * C[4] + P[11] * C[5] + P[12] * C[6]) * k
    local m21 = (P[10] * C[7] + P[11] * C[8] + P[12] * C[9]) * k
    local m22 = (P[10] * C[10] + P[11] * C[11] + P[12] * C[12]) * k
    local tr = m00 + m11 + m22
    if tr > 0 then
        local s = sqrt(tr + 1) * 2
        return (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s, 0.25 * s
    elseif m00 > m11 and m00 > m22 then
        local s = sqrt(math.max(1e-12, 1 + m00 - m11 - m22)) * 2
        return 0.25 * s, (m01 + m10) / s, (m02 + m20) / s, (m21 - m12) / s
    elseif m11 > m22 then
        local s = sqrt(math.max(1e-12, 1 + m11 - m00 - m22)) * 2
        return (m01 + m10) / s, 0.25 * s, (m12 + m21) / s, (m02 - m20) / s
    end
    local s = sqrt(math.max(1e-12, 1 + m22 - m00 - m11)) * 2
    return (m02 + m20) / s, (m12 + m21) / s, 0.25 * s, (m10 - m01) / s
end
R.RelQuat = RelQuat

-- the helper's turn vs its parent for the control turned q vs its own parent (the engine's DoQuatInterpBone: each
-- trigger weighs 1 - 2 x its angle to q x its inverse tolerance, the helpers' turns blended by that; none near = the
-- first trigger's)
local hw = {}
local function Interp(trig, qx, qy, qz, qw)
    local sum, n = 0, #trig
    for i = 1, n do
        local t = trig[i]
        local w = 1 - 2 * math.acos(math.min(1, abs(t[2] * qx + t[3] * qy + t[4] * qz + t[5] * qw))) * t[1]
        if w < 0 then w = 0 end
        hw[i] = w
        sum = sum + w
    end
    if sum <= 0.001 then
        local t = trig[1]
        return t[6], t[7], t[8], t[9]
    end
    local ax, ay, az, aw = 0, 0, 0, 0
    for i = 1, n do
        if hw[i] > 0 then
            local t, s = trig[i], hw[i] / sum
            if ax * t[6] + ay * t[7] + az * t[8] + aw * t[9] < 0 then ax, ay, az, aw = -ax, -ay, -az, -aw end
            ax, ay, az, aw = ax + s * t[6], ay + s * t[7], az + s * t[8], aw + s * t[9]
        end
    end
    local l = sqrt(ax * ax + ay * ay + az * az + aw * aw)
    if l < 1e-9 then return 0, 0, 0, 1 end
    return ax / l, ay / l, az / l, aw / l
end

-- what one helper's turn vs its parent should be now (nil if a bone is missing)
local function HelperWant(c, a, def)
    local CP, C = a[def[3]] and Get(c, a[def[3]]), a[def[2]] and Get(c, a[def[2]])
    if not (CP and C) then return nil end
    return Interp(def[4], RelQuat(CP, C))
end

-- (once per model + side, before posing: for each helper the model has, does the engine's own result in the
-- animation match the triggers'? within ~6 degrees)
function R.HelperCheck(c, side)
    local info = c.info
    local a = info and info.arm[side]
    if not a or not a.helpers or not next(a.helpers) then return end
    info.helperOK = info.helperOK or {}
    if info.helperOK[side] then return end
    local ok = {}
    for _, name in ipairs(HNAMES) do
        local id, def = a.helpers[name], HELP[side][name]
        local P = id and a[def[1]] and Get(c, a[def[1]])
        local H = id and Get(c, id)
        if P and H then
            local wx, wy, wz, ww = HelperWant(c, a, def)
            if wx then
                local hx, hy, hz, hw2 = RelQuat(P, H)
                ok[name] = abs(wx * hx + wy * hy + wz * hz + ww * hw2) >= 0.9985
            end
        end
    end
    info.helperOK[side] = ok
end

-- after posing an arm: its helpers as the engine would turn them for this pose (the ones that passed the check);
-- each keeps its spot on its parent. w (default 1): only part way there from the engine's own (the animation's)
function R.Helpers(c, side, w)
    w = w or 1
    if w <= 0.001 then return end
    local info = c.info
    local a = info and info.arm[side]
    local ok = info and info.helperOK and info.helperOK[side]
    if not a or not a.helpers or not ok then return end
    for _, name in ipairs(HNAMES) do
        local id, def = a.helpers[name], HELP[side][name]
        local P = ok[name] and id and a[def[1]] and Get(c, a[def[1]])
        local T = P and Get(c, id)
        if T then
            local qx, qy, qz, qw = HelperWant(c, a, def)
            if qx and w < 0.999 then
                local cx, cy, cz, cw = RelQuat(P, T)
                if cx * qx + cy * qy + cz * qz + cw * qw < 0 then qx, qy, qz, qw = -qx, -qy, -qz, -qw end
                qx, qy, qz, qw = cx + (qx - cx) * w, cy + (qy - cy) * w, cz + (qz - cz) * w, cw + (qw - cw) * w
                local l = sqrt(qx * qx + qy * qy + qz * qz + qw * qw)
                if l < 1e-9 then qx, qy, qz, qw = cx, cy, cz, cw else qx, qy, qz, qw = qx / l, qy / l, qz / l, qw / l end
            end
            if qx then
                -- (the helper's axes = its parent's turned by q: column j of q's matrix in the parent's frame)
                local m00, m01, m02 = 1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy - qw * qz), 2 * (qx * qz + qw * qy)
                local m10, m11, m12 = 2 * (qx * qy + qw * qz), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz - qw * qx)
                local m20, m21, m22 = 2 * (qx * qz - qw * qy), 2 * (qy * qz + qw * qx), 1 - 2 * (qx * qx + qy * qy)
                T[4], T[5], T[6] = m00 * P[4] + m10 * P[7] + m20 * P[10], m00 * P[5] + m10 * P[8] + m20 * P[11], m00 * P[6] + m10 * P[9] + m20 * P[12]
                T[7], T[8], T[9] = m01 * P[4] + m11 * P[7] + m21 * P[10], m01 * P[5] + m11 * P[8] + m21 * P[11], m01 * P[6] + m11 * P[9] + m21 * P[12]
                T[10], T[11], T[12] = m02 * P[4] + m12 * P[7] + m22 * P[10], m02 * P[5] + m12 * P[8] + m22 * P[11], m02 * P[6] + m12 * P[9] + m22 * P[12]
                c.dirty[id] = true
            end
        end
    end
end

-- the outward normal of a surface at a spot (from its distance field, world units)
local function SNormal(sdf, x, y, z)
    local e = 0.04
    return Norm(sdf(x + e, y, z) - sdf(x - e, y, z), sdf(x, y + e, z) - sdf(x, y - e, z), sdf(x, y, z + e) - sdf(x, y, z - e))
end
R.SNormal = SNormal

-- a hand laid flat on a surface (2026-10-06, petting her on the lap / scratching her head): at the spot P on it, the
-- fingers along h (made to lie along the surface), heel, knuckle pad + both edges of the palm on it (like cl_carry
-- PalmFit, on any distance field). depth / pad = the hand mesh (palm skin under the hand bone, knuckle pad), lift = the
-- palm's middle above the surface. returns the hand bone's spot, the fingers' way + the palm normal (into the surface)
function R.PalmOn(sdf, px, py, pz, hx, hy, hz, side, depth, pad, lift)
    local ox, oy, oz = SNormal(sdf, px, py, pz)
    local k = hx * ox + hy * oy + hz * oz
    local fx, fy, fz = Norm(hx - ox * k, hy - oy * k, hz - oz * k)
    local nx, ny, nz = -ox, -oy, -oz
    local rad = (side == "L") and 1 or -1
    local l12 = sqrt(2.4 * 2.4 + (pad - 0.1) ^ 2)
    local hb, eb, pb = 0.1 - depth, 0.15 - depth, pad - depth
    for _ = 1, 10 do
        local yx, yy, yz = -nx, -ny, -nz
        local zx, zy, zz = Cross(fx, fy, fz, yx, yy, yz)
        local wx = px - fx * 2.0 + yx * depth + ox * lift
        local wy = py - fy * 2.0 + yy * depth + oy * lift
        local wz = pz - fz * 2.0 + yz * depth + oz * lift
        -- (heel, knuckle pad, thumb edge, little finger edge)
        local s1 = sdf(wx + fx * 0.9 + yx * hb, wy + fy * 0.9 + yy * hb, wz + fz * 0.9 + yz * hb)
        local s2 = sdf(wx + fx * 3.3 + yx * pb, wy + fy * 3.3 + yy * pb, wz + fz * 3.3 + yz * pb)
        local e3 = 1.3 * rad
        local s3 = sdf(wx + fx * 2 + yx * eb + zx * e3, wy + fy * 2 + yy * eb + zy * e3, wz + fz * 2 + yz * eb + zz * e3)
        local s4 = sdf(wx + fx * 2 + yx * eb - zx * e3, wy + fy * 2 + yy * eb - zy * e3, wz + fz * 2 + yz * eb - zz * e3)
        local t1 = -math.atan2(s2 - s1, l12) * 0.8
        fx, fy, fz = Rot(fx, fy, fz, zx, zy, zz, t1)
        nx, ny, nz = Rot(nx, ny, nz, zx, zy, zz, t1)
        nx, ny, nz = Rot(nx, ny, nz, fx, fy, fz, math.atan2(s3 - s4, 2.6) * 0.8 * rad)
        k = nx * fx + ny * fy + nz * fz
        nx, ny, nz = Norm(nx - fx * k, ny - fy * k, nz - fz * k)
        local m = ((s1 + s2 + s3 + s4) * 0.25 - lift) * 0.8
        px, py, pz = px - ox * m, py - oy * m, pz - oz * m
    end
    return px - fx * 2.0 - nx * depth + ox * lift, py - fy * 2.0 - ny * depth + oy * lift, pz - fz * 2.0 - nz * depth + oz * lift, fx, fy, fz, nx, ny, nz
end

-- where a bone is right now in the working copy (world)
function R.BonePos(c, i)
    local t = Get(c, i)
    if t then return Vector(t[1], t[2], t[3]) end
end

-- view/body space -> world: origin + fwd * x + left * y + up * z
function R.ToWorld(o, F, L, U, x, y, z)
    return o.x + F.x * x + L.x * y + U.x * z, o.y + F.y * x + L.y * y + U.y * z, o.z + F.z * x + L.z * y + U.z * z
end
function R.DirWorld(F, L, U, x, y, z)
    return F.x * x + L.x * y + U.x * z, F.y * x + L.y * y + U.y * z, F.z * x + L.z * y + U.z * z
end

