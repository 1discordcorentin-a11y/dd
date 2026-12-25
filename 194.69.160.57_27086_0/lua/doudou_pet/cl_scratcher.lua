-- oink.industries
-- lua source: lua/doudou_pet/cl_scratcher.lua
-- Doudou Pet + the scratching post: client side (sv_scratcher.lua is the server side).
--  * her jump up onto the platform + the hop back down: the real cat hides while a copy draws the jump. The same real
--    cat jump as onto a lap (DP.JumpKit from cl_carry.lua, the plans DP.CarInPlan / CarOutPlan from sh_config.lua,
--    worked out the same way on the server from the same numbers: NW2 DPPerch*)
--  * scratching: her claws' rasp on every stroke + a few sisal fibres coming off the rope, timed from her animation
local DP = DoudouPet
local G = DP.JUMP_G or 640
local HEAD_REST = Vector(10.8, 0, 15.0)
local JK

local function Smooth(t) t = math.Clamp(t, 0, 1) return t * t * t * (t * (t * 6 - 15) + 10) end
-- (the jump copy's clock. Tests can hold it at one moment: DP.PostFreezeT = a CurTime value, nil = live)
local function Now() return DP.PostFreezeT or CurTime() end
local function YawTo(a, b) return math.deg(math.atan2(b.y - a.y, b.x - a.x)) end

local function State(pet)
    local st = pet.DPPostSt
    if not st then
        st = { yaw = 0, pitch = 0, nextBlink = CurTime() + 2, blinkUntil = 0 }
        pet.DPPostSt = st
    end
    if not IsValid(st.mdl) or st.mdl:GetModel() ~= pet:GetModel() then
        if IsValid(st.mdl) then st.mdl:Remove() end
        st.mdl = ClientsideModel(pet:GetModel(), RENDERGROUP_OPAQUE)
        if not IsValid(st.mdl) then return nil end
        st.mdl:SetNoDraw(true)
        st.bones = nil
    end
    return st
end

local function BoneOf(st, name)
    st.bones = st.bones or {}
    local b = st.bones[name]
    if b == nil then
        b = st.mdl:LookupBone(name) or false
        st.bones[name] = b
    end
    return b or nil
end

-- (the idle sequence's own tail sway at its cycle c: gen.py idle, taken back out where a pose sets the tail)
local function IdleTail(c)
    local tau = math.pi * 2
    return 10 * math.sin(tau * (c + 0.1)), 12 * math.sin(tau * (c + 0.25)), 14 * math.sin(tau * (c + 0.4))
end

-- lying down (gen.py loaf at breath br): belly down, legs tucked under, tail wrapped round her right side
local function PoseLoaf(w, br, c)
    if w <= 0.001 then return end
    local A, P = JK.A, JK.P
    P("root", w, 0, 0, -4.4 + 0.12 * br)
    P("belly", w, 0, 0, 0.3 * br)
    P("head", w, -0.6, 0, -1.0)
    A("head", w, 2 - 1.5 * br, 0, 0)
    for _, n in ipairs({ "fl", "fr" }) do
        P("leg_" .. n, w, 0.5, 0, 0.9) A("leg_" .. n, w, -75, 0, 0)
        P("foot_" .. n, w, -0.5, 0, 0.6) A("foot_" .. n, w, 10, 0, 0)
    end
    for _, n in ipairs({ "bl", "br" }) do
        P("leg_" .. n, w, 0.5, 0, 1.2) A("leg_" .. n, w, -85, 0, 0)
        P("foot_" .. n, w, -0.3, 0, 0.6) A("foot_" .. n, w, 15, 0, 0)
    end
    local t1, t2, t3 = IdleTail(c)
    A("tail1", w, -53.74, 55.3 - t1, 0)
    A("tail2", w, -35.78, 69.8 - t2, 0)
    A("tail3", w, -112.79, 47.45 - t3, 0)
end

-- ============================================================
-- her legs stay on (2026-10-07). Each leg is one rigid tube whose rounded top is tucked into her body; turned far
-- (the jump: legs reaching out, tucked under) that top came out of her = a loose / "dislocated" looking leg. Here
-- each leg's joint slides in just as far as keeps every part of the leg that's hidden at rest inside her body (front
-- legs back + in + up, hind legs forward + in + up, like a shoulder blade / hip shifting), and the leg turns a little
-- so its paw stays where it was: the same as gen.py's IK does for her own animations (gen.py auto_slide). Used for
-- the copy that draws her jumps here + the real cat lying on top (leg_check.py checks both, strips_legs.lua in game)
-- ============================================================
local LEGFIX = { pts = {}, piv = {}, ank = {}, dir = {} }-- [legfix_data.py begin] (generated from gen.py: don't edit by hand)
LEGFIX.pts.f = { {6.602,2.432,10.300,0.750,0.250,0.000,-0.020},{6.541,2.738,10.300,0.750,0.250,0.000,-0.020},{5.800,2.432,10.750,0.750,0.250,0.000,-0.020},{6.367,2.998,10.300,0.750,0.250,0.000,-0.020},{6.107,3.171,10.300,0.750,0.250,0.000,-0.020},{5.800,3.232,10.300,0.750,0.250,0.000,-0.020},{5.493,3.171,10.300,0.750,0.250,0.000,-0.020},{5.233,2.998,10.300,0.750,0.250,0.000,-0.020},{5.059,2.738,10.300,0.750,0.250,0.000,-0.020},{4.998,2.432,10.300,0.750,0.250,0.000,-0.020},{5.059,2.126,10.300,0.750,0.250,0.000,-0.020},{5.233,1.866,10.300,0.750,0.250,0.000,-0.020},{5.493,1.693,10.300,0.750,0.250,0.000,-0.020},{5.800,1.632,10.300,0.750,0.250,0.000,-0.020},{6.107,1.693,10.300,0.750,0.250,0.000,-0.020},{6.367,1.866,10.300,0.750,0.250,0.000,-0.020},{6.541,2.126,10.300,0.750,0.250,0.000,-0.020},{7.230,2.888,9.800,0.655,0.345,0.000,-0.020},{7.121,3.405,9.800,0.655,0.345,0.000,-0.020},{6.811,3.843,9.800,0.655,0.345,0.000,-0.020},{6.347,4.135,9.800,0.655,0.345,0.000,-0.020},{5.800,4.238,9.800,0.655,0.345,0.000,-0.020},{5.253,4.135,9.800,0.655,0.345,0.000,-0.020},{4.789,3.843,9.800,0.655,0.345,0.000,-0.020},{4.479,3.405,9.800,0.655,0.345,0.000,-0.020},{4.370,2.888,9.800,0.655,0.345,0.000,-0.020},{4.479,2.371,9.800,0.655,0.345,0.000,-0.020},{4.789,1.933,9.800,0.655,0.345,0.000,-0.020},{5.253,1.641,9.800,0.655,0.345,0.000,-0.020},{5.800,1.538,9.800,0.655,0.345,0.000,-0.020},{6.347,1.641,9.800,0.655,0.345,0.000,-0.020},{6.811,1.933,9.800,0.655,0.345,0.000,-0.020},{7.121,2.371,9.800,0.655,0.345,0.000,-0.020},{7.809,3.344,9.100,0.252,0.748,0.000,-0.020},{7.656,4.014,9.100,0.252,0.748,0.000,-0.020},{7.220,4.581,9.100,0.252,0.748,0.000,0.082},{6.569,4.961,9.100,0.252,0.748,0.000,0.074},{5.800,5.094,9.100,0.252,0.748,0.000,-0.020},{5.031,4.961,9.100,0.252,0.748,0.000,-0.020},{4.380,4.581,9.100,0.252,0.748,0.000,-0.020},{3.944,4.014,9.100,0.252,0.748,0.000,-0.020},{3.791,3.344,9.100,0.252,0.748,0.000,-0.020},{3.944,2.674,9.100,0.252,0.748,0.000,-0.020},{4.380,2.107,9.100,0.252,0.748,0.000,-0.020},{5.031,1.727,9.100,0.252,0.748,0.000,-0.020},{5.800,1.594,9.100,0.252,0.748,0.000,-0.020},{6.569,1.727,9.100,0.252,0.748,0.000,-0.020},{7.220,2.107,9.100,0.252,0.748,0.000,-0.020},{7.656,2.674,9.100,0.252,0.748,0.000,-0.020},{7.928,3.496,8.300,0.000,1.000,0.000,-0.020},{4.986,5.205,8.300,0.000,1.000,0.000,-0.020},{4.296,4.804,8.300,0.000,1.000,0.000,-0.020},{3.834,4.204,8.300,0.000,1.000,0.000,-0.020},{3.672,3.496,8.300,0.000,1.000,0.000,-0.020},{3.834,2.788,8.300,0.000,1.000,0.000,-0.020},{4.296,2.188,8.300,0.000,1.000,0.000,-0.020},{4.986,1.787,8.300,0.000,1.000,0.000,-0.020},{5.800,1.646,8.300,0.000,1.000,0.000,-0.020},{6.614,1.787,8.300,0.000,1.000,0.000,-0.020},{7.304,2.188,8.300,0.000,1.000,0.000,-0.020},{7.766,2.788,8.300,0.000,1.000,0.000,-0.020},{4.349,5.032,7.400,0.000,1.000,0.000,-0.020},{3.891,4.432,7.400,0.000,1.000,0.000,-0.020},{3.730,3.724,7.400,0.000,1.000,0.000,-0.020},{3.891,3.016,7.400,0.000,1.000,0.000,-0.020},{4.349,2.416,7.400,0.000,1.000,0.000,-0.020},{5.034,2.015,7.400,0.000,1.000,0.000,-0.020},{5.842,1.874,7.400,0.000,1.000,0.000,-0.020},{6.650,2.015,7.400,0.000,1.000,0.000,-0.020},{7.336,2.416,7.400,0.000,1.000,0.000,-0.020},{4.215,4.470,6.600,0.000,1.000,0.000,-0.020},{4.078,3.800,6.600,0.000,1.000,0.000,-0.020},{4.215,3.130,6.600,0.000,1.000,0.000,-0.020},{4.605,2.563,6.600,0.000,1.000,0.000,-0.020},{5.190,2.183,6.600,0.000,1.000,0.000,-0.020},{5.880,2.050,6.600,0.000,1.000,0.000,-0.020},{6.569,2.183,6.600,0.000,1.000,0.000,-0.020},{7.154,2.563,6.600,0.000,1.000,0.000,-0.020},{4.444,3.188,5.700,0.000,1.000,0.000,-0.020},{4.791,2.669,5.700,0.000,1.000,0.000,-0.020},{5.310,2.322,5.700,0.000,1.000,0.000,-0.020},{5.922,2.200,5.700,0.000,1.000,0.000,-0.020} }
LEGFIX.piv.f = Vector(5.800, 3.800, 7.800)
LEGFIX.ank.f = Vector(5.800, 3.800, 2.600)
LEGFIX.dir.f = Vector(-0.600, -0.800, 1.000)
LEGFIX.pts.b = { {-5.350,2.520,10.400,0.750,0.250,0.000,-0.020},{-5.419,2.864,10.400,0.750,0.250,0.000,-0.020},{-6.250,2.520,10.850,0.750,0.250,0.000,-0.020},{-5.614,3.156,10.400,0.750,0.250,0.000,-0.020},{-5.906,3.351,10.400,0.750,0.250,0.000,-0.020},{-6.250,3.420,10.400,0.750,0.250,0.000,-0.020},{-6.594,3.351,10.400,0.750,0.250,0.000,-0.020},{-6.886,3.156,10.400,0.750,0.250,0.000,-0.020},{-7.081,2.864,10.400,0.750,0.250,0.000,-0.020},{-7.150,2.520,10.400,0.750,0.250,0.000,-0.020},{-7.081,2.176,10.400,0.750,0.250,0.000,-0.020},{-6.886,1.884,10.400,0.750,0.250,0.000,-0.020},{-6.594,1.689,10.400,0.750,0.250,0.000,-0.020},{-6.250,1.620,10.400,0.750,0.250,0.000,-0.020},{-5.906,1.689,10.400,0.750,0.250,0.000,-0.020},{-5.614,1.884,10.400,0.750,0.250,0.000,-0.020},{-5.419,2.176,10.400,0.750,0.250,0.000,-0.020},{-4.555,3.024,9.900,0.694,0.306,0.000,-0.020},{-4.684,3.617,9.900,0.694,0.306,0.000,-0.020},{-5.052,4.120,9.900,0.694,0.306,0.000,-0.020},{-5.602,4.456,9.900,0.694,0.306,0.000,-0.020},{-6.250,4.574,9.900,0.694,0.306,0.000,-0.020},{-6.898,4.456,9.900,0.694,0.306,0.000,-0.020},{-7.448,4.120,9.900,0.694,0.306,0.000,-0.020},{-7.816,3.617,9.900,0.694,0.306,0.000,-0.020},{-7.945,3.024,9.900,0.694,0.306,0.000,-0.020},{-7.816,2.431,9.900,0.694,0.306,0.000,-0.020},{-7.448,1.928,9.900,0.694,0.306,0.000,-0.020},{-6.898,1.592,9.900,0.694,0.306,0.000,-0.020},{-6.250,1.474,9.900,0.694,0.306,0.000,-0.020},{-5.602,1.592,9.900,0.694,0.306,0.000,-0.020},{-5.052,1.928,9.900,0.694,0.306,0.000,-0.020},{-4.684,2.431,9.900,0.694,0.306,0.000,-0.020},{-3.672,3.528,9.200,0.313,0.687,0.000,-0.020},{-3.865,4.274,9.200,0.313,0.687,0.000,-0.020},{-4.415,4.907,9.200,0.313,0.687,0.000,-0.020},{-5.239,5.330,9.200,0.313,0.687,0.000,-0.020},{-6.211,5.478,9.200,0.313,0.687,0.000,-0.020},{-7.183,5.330,9.200,0.313,0.687,0.000,0.310},{-8.007,4.907,9.200,0.313,0.687,0.000,0.471},{-8.557,4.274,9.200,0.313,0.687,0.000,0.350},{-8.750,3.528,9.200,0.313,0.687,0.000,-0.020},{-8.557,2.782,9.200,0.313,0.687,0.000,-0.020},{-8.007,2.149,9.200,0.313,0.687,0.000,-0.020},{-7.183,1.726,9.200,0.313,0.687,0.000,-0.020},{-6.211,1.578,9.200,0.313,0.687,0.000,-0.020},{-5.239,1.726,9.200,0.313,0.687,0.000,-0.020},{-4.415,2.149,9.200,0.313,0.687,0.000,-0.020},{-3.865,2.782,9.200,0.313,0.687,0.000,-0.020},{-3.383,3.864,8.300,0.000,1.000,0.000,-0.020},{-3.584,4.629,8.300,0.000,1.000,0.000,-0.020},{-4.156,5.278,8.300,0.000,1.000,0.000,-0.020},{-8.462,3.099,8.300,0.000,1.000,0.000,-0.020},{-7.890,2.450,8.300,0.000,1.000,0.000,-0.020},{-7.033,2.016,8.300,0.000,1.000,0.000,-0.020},{-6.023,1.864,8.300,0.000,1.000,0.000,-0.020},{-5.013,2.016,8.300,0.000,1.000,0.000,-0.020},{-4.156,2.450,8.300,0.000,1.000,0.000,-0.020},{-3.584,3.099,8.300,0.000,1.000,0.000,-0.020},{-3.554,4.116,7.400,0.000,1.000,0.000,-0.020},{-3.742,4.843,7.400,0.000,1.000,0.000,-0.020},{-7.778,2.772,7.400,0.000,1.000,0.000,-0.020},{-6.975,2.361,7.400,0.000,1.000,0.000,-0.020},{-6.028,2.216,7.400,0.000,1.000,0.000,-0.020},{-5.081,2.361,7.400,0.000,1.000,0.000,-0.020},{-4.279,2.772,7.400,0.000,1.000,0.000,-0.020},{-3.742,3.389,7.400,0.000,1.000,0.000,-0.020},{-4.192,4.200,6.600,0.000,1.000,0.000,-0.020},{-6.765,2.583,6.600,0.000,1.000,0.000,-0.020},{-6.053,2.450,6.600,0.000,1.000,0.000,-0.020},{-5.341,2.583,6.600,0.000,1.000,0.000,-0.020},{-4.737,2.963,6.600,0.000,1.000,0.000,-0.020},{-4.334,3.530,6.600,0.000,1.000,0.000,-0.020},{-5.469,2.722,5.700,0.000,1.000,0.000,-0.020},{-4.950,3.069,5.700,0.000,1.000,0.000,-0.020} }
LEGFIX.piv.b = Vector(-6.000, 4.200, 7.800)
LEGFIX.ank.b = Vector(-6.000, 4.200, 2.600)
LEGFIX.dir.b = Vector(0.600, -0.700, 1.000)
-- [legfix_data.py end]

local PAD_OFF = { f = Vector(0.9, 0, -2.6), b = Vector(0.4, 0, -2.6) }   -- (gen.py PAD_OFF)

-- her body's shape (gen.py body_sd): + = outside, in her rest frame
local function BodySD(x, y, z)
    x, y, z = x, y, z - 10.8
    local t = x / 10.5
    local tt = math.Clamp(t, -0.9999, 0.9999)
    local rho = math.sqrt(1 - tt * tt)
    local ryf = 6.8 * (1 + 0.10 * math.max(0, -tt) - 0.04 * math.max(0, tt))
    local zz = z - 0.35 * (1 - tt * tt) * 0.5
    local k = zz < 0 and 1.08 or 0.96
    local s = math.sqrt((y / ryf) ^ 2 + (zz / (6.5 * k)) ^ 2)
    local L = math.sqrt(y * y + zz * zz)
    local d = s > 1e-9 and L * (1 - rho / s) or -rho * 6.5
    if math.abs(t) >= 0.9999 then d = math.max(d, (math.abs(t) - 1) * 10.5) end
    return d
end

-- gen.py's rot_matrix (Rz(yaw) * Ry(pitch) * Rx(roll), the order her poses use) as 9 numbers, rows
local function Rot(p, y, r)
    local cx, sx = math.cos(math.rad(r)), math.sin(math.rad(r))
    local cy, sy = math.cos(math.rad(p)), math.sin(math.rad(p))
    local cz, sz = math.cos(math.rad(y)), math.sin(math.rad(y))
    local a11, a12, a13, a22, a23, a31, a32, a33 = cy, sy * sx, sy * cx, cx, -sx, -sy, cy * sx, cy * cx
    return cz * a11, cz * a12 - sz * a22, cz * a13 - sz * a23,
        sz * a11, sz * a12 + cz * a22, sz * a13 + cz * a23,
        a31, a32, a33
end
local function Mul(m, x, y, z)
    return m[1] * x + m[2] * y + m[3] * z, m[4] * x + m[5] * y + m[6] * z, m[7] * x + m[8] * y + m[9] * z
end
local function MM(a, b)
    return { a[1] * b[1] + a[2] * b[4] + a[3] * b[7], a[1] * b[2] + a[2] * b[5] + a[3] * b[8], a[1] * b[3] + a[2] * b[6] + a[3] * b[9],
        a[4] * b[1] + a[5] * b[4] + a[6] * b[7], a[4] * b[2] + a[5] * b[5] + a[6] * b[8], a[4] * b[3] + a[5] * b[6] + a[6] * b[9],
        a[7] * b[1] + a[8] * b[4] + a[9] * b[7], a[7] * b[2] + a[8] * b[5] + a[9] * b[8], a[7] * b[3] + a[8] * b[6] + a[9] * b[9] }
end

-- a leg in her body's own frame: leg = "fl" etc, la / lp = the leg bone's angles (pitch, yaw, roll) + offset, fa / fp
-- the foot bone's. Returns how far its parts that must stay in come out past what they may (the worst: <= 0 = fine) +
-- where its paw pad is
local function LegState(leg, la, lp, fa, fp)
    local tag, sy = leg:sub(1, 1), (leg:sub(2, 2) == "l") and 1 or -1
    local piv, ank = LEGFIX.piv[tag], LEGFIX.ank[tag]
    local px, py, pz = piv.x, piv.y * sy, piv.z
    local ax, ay, az = ank.x, ank.y * sy, ank.z
    local Rl = { Rot(la[1], la[2], la[3]) }
    local Rf = MM(Rl, { Rot(fa[1], fa[2], fa[3]) })
    local tlx, tly, tlz = px + lp[1], py + lp[2], pz + lp[3]
    local ox, oy, oz = Mul(Rl, ax - px + fp[1], ay - py + fp[2], az - pz + fp[3])
    local tfx, tfy, tfz = tlx + ox, tly + oy, tlz + oz
    local worst = -99
    for _, q in ipairs(LEGFIX.pts[tag]) do
        local x, y, z, wr, wl, wf = q[1], q[2] * sy, q[3], q[4], q[5], q[6]
        local X, Y, Z = wr * x, wr * y, wr * z
        if wl > 0 then
            local a, b, c = Mul(Rl, x - px, y - py, z - pz)
            X, Y, Z = X + wl * (a + tlx), Y + wl * (b + tly), Z + wl * (c + tlz)
        end
        if wf > 0 then
            local a, b, c = Mul(Rf, x - ax, y - ay, z - az)
            X, Y, Z = X + wf * (a + tfx), Y + wf * (b + tfy), Z + wf * (c + tfz)
        end
        local d = BodySD(X, Y, Z) - q[7]
        if d > worst then worst = d end
    end
    local po = PAD_OFF[tag]
    local a, b, c = Mul(Rf, po.x, po.y, po.z)
    return worst, Vector(tfx + a, tfy + b, tfz + c)
end

-- the leg kept on: the joint's slide (added to lp: the smallest along LEGFIX.dir that keeps the leg's hidden parts
-- inside her) + the leg's extra pitch + roll (added to la) + the foot's extra pitch (added to fa) so its paw stays
-- where it was: at its height exactly, front / back + sideways as near as a one-bone leg allows (a paw a little
-- further under her reads fine, a floating one doesn't). x0 = last frame's {pitch, roll, foot} (warm start), iters =
-- Gauss-Newton steps. Returns slide x, y, z, pitch, roll, foot
local function LegOn(leg, la, lp, fa, fp, x0, iters)
    local tag, sy = leg:sub(1, 1), (leg:sub(2, 2) == "l") and 1 or -1
    local d = LEGFIX.dir[tag]
    local dx, dy, dz = d.x, d.y * sy, d.z
    local w0, pad0 = LegState(leg, la, lp, fa, fp)
    if w0 <= 0 then return 0, 0, 0, 0, 0, 0 end
    local keep = 0
    local function Kmin(a, f)
        if LegState(leg, a, { lp[1] + dx * 2.2, lp[2] + dy * 2.2, lp[3] + dz * 2.2 }, f, fp) > keep then return 2.2 end
        local lo, hi = 0, 2.2
        for _ = 1, 9 do
            local mid = (lo + hi) * 0.5
            if LegState(leg, a, { lp[1] + dx * mid, lp[2] + dy * mid, lp[3] + dz * mid }, f, fp) > keep then lo = mid else hi = mid end
        end
        return hi
    end
    local function Err(p1, p2, p3)
        local a = { la[1] + p1, la[2], la[3] + p2 }
        local f = { fa[1] + p3, fa[2], fa[3] }
        local k = Kmin(a, f)
        local _, pad = LegState(leg, a, { lp[1] + dx * k, lp[2] + dy * k, lp[3] + dz * k }, f, fp)
        return pad.x - pad0.x, pad.y - pad0.y, (pad.z - pad0.z) * 10, k
    end
    local x = { x0 and x0[1] or 0, x0 and x0[2] or 0, x0 and x0[3] or 0 }
    local pre -- (the residual at x, already worked out)
    if x0 and w0 < 0.4 then
        -- (from last frame's answer, or from no re-aim at all when that keeps the paw clearly better: a leg that only
        -- just comes out needs almost no re-aim, and last frame's bigger one took a few frames to undo = the paw
        -- jittered while she trotted)
        local a1, a2, a3 = Err(x[1], x[2], x[3])
        local b1, b2, b3 = Err(0, 0, 0)
        if b1 * b1 + b2 * b2 + b3 * b3 < (a1 * a1 + a2 * a2 + a3 * a3) * 0.25 then
            x[1], x[2], x[3] = 0, 0, 0
            pre = { b1, b2, b3 }
        else
            pre = { a1, a2, a3 }
        end
    end
    for it = 1, iters or 10 do
        local r1, r2, r3
        if it == 1 and pre then r1, r2, r3 = pre[1], pre[2], pre[3] else r1, r2, r3 = Err(x[1], x[2], x[3]) end
        local J = {}
        for j = 1, 3 do
            local h = { 0, 0, 0 }
            h[j] = 0.5
            local e1, e2, e3 = Err(x[1] + h[1], x[2] + h[2], x[3] + h[3])
            J[j] = { (e1 - r1) / 0.5, (e2 - r2) / 0.5, (e3 - r3) / 0.5 }   -- (column j)
        end
        -- (J^T J + 0.01) step = -J^T r, 3 x 3 by Cramer's rule
        local A, g = {}, {}
        for i = 1, 3 do
            A[i] = {}
            for j = 1, 3 do A[i][j] = J[i][1] * J[j][1] + J[i][2] * J[j][2] + J[i][3] * J[j][3] + (i == j and 0.01 or 0) end
            g[i] = -(J[i][1] * r1 + J[i][2] * r2 + J[i][3] * r3)
        end
        local function Det(m) return m[1][1] * (m[2][2] * m[3][3] - m[2][3] * m[3][2]) - m[1][2] * (m[2][1] * m[3][3] - m[2][3] * m[3][1]) + m[1][3] * (m[2][1] * m[3][2] - m[2][2] * m[3][1]) end
        local D = Det(A)
        if math.abs(D) < 1e-12 then break end
        for i = 1, 3 do
            local M = { { A[1][1], A[1][2], A[1][3] }, { A[2][1], A[2][2], A[2][3] }, { A[3][1], A[3][2], A[3][3] } }
            M[1][i], M[2][i], M[3][i] = g[1], g[2], g[3]
            x[i] = x[i] + math.Clamp(Det(M) / D, -15, 15)
        end
    end
    local _, _, _, k = Err(x[1], x[2], x[3])
    return dx * k, dy * k, dz * k, x[1], x[2], x[3]
end

local LEGS = { "fl", "fr", "bl", "br" }
local SNAP = {}
for _, leg in ipairs(LEGS) do SNAP[#SNAP + 1] = "leg_" .. leg SNAP[#SNAP + 1] = "foot_" .. leg end
-- (the legs' summed pose numbers into a kept table: angles 1-3, offset 4-6 per bone)
local function Snap(K, into)
    for _, n in ipairs(SNAP) do
        local a, p = K.PA[n], K.PP[n]
        local s = into[n] or {}
        s[1], s[2], s[3], s[4], s[5], s[6] = a[1], a[2], a[3], p[1], p[2], p[3]
        into[n] = s
    end
end
-- (has a leg's pose moved since its last answer? c.q = the numbers it was worked out for)
local function Moved(c, la, lp, fa, fp)
    if not c then return true end
    local q, abs = c.q, math.abs
    return abs(q[1] - la[1]) > 1e-3 or abs(q[2] - la[2]) > 1e-3 or abs(q[3] - la[3]) > 1e-3
        or abs(q[4] - lp[1]) > 1e-4 or abs(q[5] - lp[2]) > 1e-4 or abs(q[6] - lp[3]) > 1e-4
        or abs(q[7] - fa[1]) > 1e-3 or abs(q[8] - fa[2]) > 1e-3 or abs(q[9] - fa[3]) > 1e-3
        or abs(q[10] - fp[1]) > 1e-4 or abs(q[11] - fp[2]) > 1e-4 or abs(q[12] - fp[3]) > 1e-4
end
-- one leg kept on (LegOn), its answer kept per copy: st = any table kept per copy, st.legx = each leg's last answer (a
-- warm start: 2 steps a frame are enough, the pose moves smoothly), st.legc = a leg that holds still keeps going the
-- same way (2 steps a frame, no jump when it stops) until its answer settles, then keeps it (held in your arms or
-- lying down that costs nothing). Returns slide x, y, z, pitch, roll, foot (as LegOn)
local function Solve(st, leg, la, lp, fa, fp)
    st.legx = st.legx or {}
    st.legc = st.legc or {}
    local x0 = st.legx[leg]
    local c = st.legc[leg]
    local sx, sy, sz, sp, sr, sf
    if Moved(c, la, lp, fa, fp) then
        sx, sy, sz, sp, sr, sf = LegOn(leg, la, lp, fa, fp, x0, x0 and 2 or 8)
        c = c or { q = {}, r = {} }
        local q = c.q
        q[1], q[2], q[3], q[4], q[5], q[6] = la[1], la[2], la[3], lp[1], lp[2], lp[3]
        q[7], q[8], q[9], q[10], q[11], q[12] = fa[1], fa[2], fa[3], fp[1], fp[2], fp[3]
        c.done, c.still = false, 0
        st.legc[leg] = c
    elseif not c.done then
        sx, sy, sz, sp, sr, sf = LegOn(leg, la, lp, fa, fp, x0, 2)
        local r, abs = c.r, math.abs
        c.still = (c.still or 0) + 1
        if (abs(sx - r[1]) + abs(sy - r[2]) + abs(sz - r[3]) < 2e-3 and abs(sp - r[4]) + abs(sr - r[5]) + abs(sf - r[6]) < 0.05)
            or c.still >= 60 then
            c.done = true
        end
    else
        local r = c.r
        sx, sy, sz, sp, sr, sf = r[1], r[2], r[3], r[4], r[5], r[6]
    end
    local r = c.r
    r[1], r[2], r[3], r[4], r[5], r[6] = sx, sy, sz, sp, sr, sf
    local x = x0 or {}
    x[1], x[2], x[3] = sp, sr, sf
    st.legx[leg] = x
    return sx, sy, sz, sp, sr, sf
end
-- ---- her legs' own animation, read back off the bones. Right after a copy changes animation (the lap / seat copy
-- taking over from the jump copy + back) the engine fades the last animation out over ~0.2 s, so for a few frames her
-- legs are part one animation, part the other: worked out from the pose numbers alone the fix missed those frames.
-- (her model's bind pose: the "ref" frame's bone matrices, inverted, per model; a model not ready yet: tried again later)
local READ_BONES = { "root", "leg_fl", "foot_fl", "leg_fr", "foot_fr", "leg_bl", "foot_bl", "leg_br", "foot_br" }
local BIND = {}
local function BindOf(model)
    local b = BIND[model]
    if b and not b.failT then return b end
    if b and RealTime() < b.failT then return nil end
    b = { failT = RealTime() + 5 }
    local r = ClientsideModel(model, RENDERGROUP_OPAQUE)
    if IsValid(r) then
        r:SetNoDraw(true)
        r:SetPos(vector_origin)
        r:SetAngles(angle_zero)
        local seq = r:LookupSequence("ref")
        if seq and seq >= 0 then
            r:ResetSequence(seq)
            r:SetCycle(0)
            r:SetPlaybackRate(0)
            r:InvalidateBoneCache()
            r:SetupBones()
            local inv = {}
            for _, n in ipairs(READ_BONES) do
                local id = r:LookupBone(n)
                local m = id and r:GetBoneMatrix(id)
                if not m then inv = nil break end
                inv[n] = m:GetInverse()
            end
            if inv then b = inv end
        end
        r:Remove()
    end
    BIND[model] = b
    return not b.failT and b or nil
end
-- her legs as set up on mdl just now (SetupBones done), in LegOn's numbers (her root bone's rest frame):
-- { [leg] = { leg angles, leg offset, foot angles, foot offset } }, or nil
local function ReadLegs(mdl)
    local B = BindOf(mdl:GetModel())
    if not B then return nil end
    local function A(n)
        local id = mdl:LookupBone(n)
        local m = id and mdl:GetBoneMatrix(id)
        return m and m * B[n]
    end
    local Ar = A("root")
    if not Ar then return nil end
    local Ari = Ar:GetInverse()
    local out = {}
    local Rl, Rf = Matrix(), Matrix()
    for _, leg in ipairs(LEGS) do
        local Al, Af = A("leg_" .. leg), A("foot_" .. leg)
        if not (Al and Af) then return nil end
        local tag, sy = leg:sub(1, 1), (leg:sub(2, 2) == "l") and 1 or -1
        local piv, ank = LEGFIX.piv[tag], LEGFIX.ank[tag]
        local P, Kp = Vector(piv.x, piv.y * sy, piv.z), Vector(ank.x, ank.y * sy, ank.z)
        local Sl, Sf = Ari * Al, Ari * Af
        local tl, tf = Sl * P, Sf * Kp
        local al = Sl:GetAngles()
        Rl:SetAngles(al)
        Rf:SetAngles(Sf:GetAngles())
        local RlT = Rl:GetInverseTR()
        local af = (RlT * Rf):GetAngles()
        local d = RlT * (tf - tl) - (Kp - P)
        out[leg] = { { al.p, al.y, al.r }, { tl.x - P.x, tl.y - P.y, tl.z - P.z }, { af.p, af.y, af.r }, { d.x, d.y, d.z } }
    end
    return out
end
-- the legs' animation alone on mdl right now (their manipulations set to nothing, set up, read back; they stay at
-- nothing, the caller puts its pose on after). boneOf(name) -> bone id or nil
local function AnimLegs(mdl, boneOf)
    for _, n in ipairs(SNAP) do
        local b = boneOf(n)
        if b then
            mdl:ManipulateBoneAngles(b, angle_zero)
            mdl:ManipulateBonePosition(b, vector_origin)
        end
    end
    mdl:InvalidateBoneCache()
    mdl:SetupBones()
    return ReadLegs(mdl)
end
local function Add3(a, b) return { a[1] + b[1], a[2] + b[2], a[3] + b[3] } end

-- every leg in the JumpKit's summed pose kept on (call it right before the pose goes on the model: JumpKit.Apply).
-- st = any table kept per copy (Solve). w (0..1, default 1) = how much of the fix: fade it out where another copy that
-- draws the plain pose takes over. anim = the legs' animation under the pose (AnimLegs) while it can be fading from
-- another one, else nil (her idle: the legs at rest). For tests: DP.LegFixOff = true leaves the pose as it is (and
-- drops the kept answers, so it starts fresh), st.legSnap = this frame's leg numbers before (raw) + after (fixed) it
local function CopyLegsOn(st, w, anim)
    local K = JK or DP.JumpKit
    w = w or 1
    local snap = st.legSnap or { raw = {}, fixed = {} }
    st.legSnap = snap
    Snap(K, snap.raw)
    snap.w = w
    if DP.LegFixOff or w <= 0.001 then
        st.legx, st.legc = nil, nil
        Snap(K, snap.fixed)
        return
    end
    for _, leg in ipairs(LEGS) do
        local la, lp = K.PA["leg_" .. leg], K.PP["leg_" .. leg]
        local fa, fp = K.PA["foot_" .. leg], K.PP["foot_" .. leg]
        local an = anim and anim[leg]
        local sx, sy, sz, sp, sr, sf
        if an then
            sx, sy, sz, sp, sr, sf = Solve(st, leg, Add3(la, an[1]), Add3(lp, an[2]), Add3(fa, an[3]), Add3(fp, an[4]))
        else
            sx, sy, sz, sp, sr, sf = Solve(st, leg, la, lp, fa, fp)
        end
        lp[1], lp[2], lp[3] = lp[1] + w * sx, lp[2] + w * sy, lp[3] + w * sz
        la[1], la[3] = la[1] + w * sp, la[3] + w * sr
        fa[1] = fa[1] + w * sf
    end
    Snap(K, snap.fixed)
end

-- her lying down on top (her own loaf / sleep: the legs don't move in them, gen.py loaf + sleep): the same, worked
-- out once per animation, put on the real cat while she lies up there (ON_TOP); also the copy on a lap / in a car seat
-- (SeqLegsOn below: loaf, sit). Per leg: leg angles, leg offset, foot angles, foot offset (as the animation has them)
local ON_TOP = { loaf = true, sleep = true }
local LIE = {
    loaf = { fl = { { -75, 0, 0 }, { 0.5, 0, 0.9 }, { 10, 0, 0 }, { -0.5, 0, 0.6 } }, bl = { { -85, 0, 0 }, { 0.5, 0, 1.2 }, { 15, 0, 0 }, { -0.3, 0, 0.6 } } },
    sleep = { fl = { { -78, 0, 0 }, { 0.5, 0, 0.9 }, { 12, 0, 0 }, { -0.5, 0, 0.6 } }, bl = { { -85, 0, 0 }, { 0.5, 0, 1.2 }, { 15, 0, 0 }, { -0.3, 0, 0.6 } } },
    sit = { fl = { { 26, 0, 0 }, { 0, 0, 0 }, { -4, 0, 0 }, { 0, 0, -1.1 } }, bl = { { -75, 0, 0 }, { 0.5, 0, 0.8 }, { 40, 0, 0 }, { 0.3, 0, 0.5 } } },
}
local LIEFIX = {}
local function LieFix(seq)
    local f = LIEFIX[seq]
    if f == nil and LIE[seq] then
        f = {}
        for _, leg in ipairs(LEGS) do
            local v = LIE[seq][leg:sub(1, 1) .. "l"]
            local sx, sy, sz, sp, sr, sf = LegOn(leg, v[1], v[2], v[3], v[4], nil, 14)
            f[leg] = { Vector(sx, sy, sz), Angle(sp, 0, sr), Angle(sf, 0, 0) }
        end
        LIEFIX[seq] = f
    end
    return f or false
end
-- a copy playing one of those animations (cl_car.lua: lying on a lap / in a car seat): each leg's answer for it, as
-- bone manipulations on top of the animation ({ slide, leg angles, foot angles } per leg), worked out with the same
-- per-copy answers as KeepOn (Solve): her jump copy that just lay down in the same pose hands over with the same legs.
-- anim = the legs' animation as really set up (AnimLegs) while it can still be fading from another one, else nil (the
-- animation's own numbers). false for other animations
local function SeqLegsOn(st, seq, anim)
    local L = LIE[seq]
    if not L then return false end
    local out = {}
    for _, leg in ipairs(LEGS) do
        local v = anim and anim[leg] or L[leg:sub(1, 1) .. "l"]
        local sx, sy, sz, sp, sr, sf = Solve(st, leg, v[1], v[2], v[3], v[4])
        out[leg] = { Vector(sx, sy, sz), Angle(sp, 0, sr), Angle(sf, 0, 0) }
    end
    return out
end
-- (KeepOn: for any other copy posed with DP.JumpKit: the lap / car jumps, her in your arms (cl_carry.lua); SeqOn: the
-- copy lying on a lap / in a car seat (cl_car.lua); AnimLegs: their legs' animation read back while one fades into
-- another; the rest for tests)
DP.LegFix = { KeepOn = CopyLegsOn, SeqOn = SeqLegsOn, AnimLegs = AnimLegs, ReadLegs = ReadLegs, BodySD = BodySD, Pts = LEGFIX,
    LegOn = LegOn, LegState = LegState, LieFix = LieFix }

local function HeadLook(st, o, a, look, k)
    if not look then return end
    local lp = WorldToLocal(look, angle_zero, o, a) - HEAD_REST
    local yaw = math.Clamp(math.deg(math.atan2(lp.y, lp.x)), -80, 80)
    local pitch = math.Clamp(-math.deg(math.atan2(lp.z, math.sqrt(lp.x * lp.x + lp.y * lp.y))), -50, 45)
    st.yaw = Lerp(k, st.yaw, yaw)
    st.pitch = Lerp(k, st.pitch, pitch)
end

local function DrawCopy(pet, st, o, a, cyc)
    local mdl = st.mdl
    local seq = mdl:LookupSequence("idle")
    if seq and seq >= 0 and mdl:GetSequence() ~= seq then mdl:ResetSequence(seq) end
    mdl:SetCycle(cyc)
    mdl:SetPos(o)
    mdl:SetAngles(a)
    local now = CurTime()
    if now > st.nextBlink then
        st.blinkUntil = now + 0.13
        st.nextBlink = now + math.Rand(2.2, 6)
    end
    DP.SetCoatSkin(mdl, DP.CoatOf(pet), now < st.blinkUntil)
    JK.A("head", 1, st.pitch, st.yaw, 0)
    CopyLegsOn(st)
    JK.Apply(mdl, function(n) return BoneOf(st, n) end)
    mdl:InvalidateBoneCache()
    mdl:SetupBones()
    mdl:DrawModel()
    local hat = DP.HatOf(pet)
    if hat > 1 and DP.DrawHat then DP.DrawHat(mdl, hat) end
end

-- the plans (the same as the server's, from the same networked numbers)
local function InPlan(pet, st)
    local jt = pet:GetNW2Float("DPPerchT", 0)
    if jt <= 0 then return nil end
    local jp = st and st.jp
    if jp and jp.key == jt then return jp end
    local p = DP.CarInPlan(pet:GetNW2Vector("DPPerchFrom"), pet:GetNW2Float("DPPerchYaw"), pet:GetNW2Vector("DPPerchLand"),
        pet:GetNW2Vector("DPPerchSeat"), pet:GetNW2Float("DPPerchSeatYaw"), false, pet:GetNW2Float("DPPerchTop"))
    if not p then return nil end
    p.key = jt
    p.launch = Angle(p.launchPitch, p.faceYaw, 0)
    p.cyc0 = (pet:GetSequenceName(pet:GetSequence()) == "idle") and pet:GetCycle() or 0
    p.cycT = Now()
    if st then
        st.jp = p
        st.yaw = (pet.lookYaw or 0) * (pet.lookW or 0)
        st.pitch = (pet.lookPitch or 0) * (pet.lookW or 0)
    end
    return p
end

local function OutPlan(pet, st)
    local ot = pet:GetNW2Float("DPPerchOutT", 0)
    if ot <= 0 then return nil end
    local op = st and st.op
    if op and op.key == ot then return op end
    local via = pet:GetNW2Vector("DPPerchOutVia")
    local p = DP.CarOutPlan(pet:GetNW2Vector("DPPerchOutFrom"), pet:GetNW2Float("DPPerchOutFromYaw"),
        via:LengthSqr() > 0.01 and via or nil, pet:GetNW2Vector("DPPerchOutTo"), pet:GetNW2Float("DPPerchOutYaw"), false, 2)
    if not p then return nil end
    p.key = ot
    p.cyc0, p.cycT = 0, Now()
    if st then st.op = p end
    return p
end

-- is a copy drawing her jump right now? (cl_init hides the real cat then)
-- (picked up: the copy in her carrier's arms is the only one of her, cl_carry.lua; never this one too)
local function Carried(pet) return pet.GetCarrier and IsValid(pet:GetCarrier()) end

function DP.PerchCopyShown(pet)
    if Carried(pet) then return false end
    local now = Now()
    local st = pet.DPPostSt
    local jt = pet:GetNW2Float("DPPerchT", 0)
    if jt > 0 then
        local p = InPlan(pet, st)
        if now < jt + (p and p.total or 2.2) then return true end
    end
    local ot = pet:GetNW2Float("DPPerchOutT", 0)
    if ot > 0 then
        local p = OutPlan(pet, st)
        if now < ot + (p and p.total or 1.4) then return true end
    end
    return false
end

-- the jump up: getting ready on the floor (turns to the post, crouches, the butt wiggle, holds still), the push + the
-- arc up onto the platform, the landing, a few steps to the middle, turns round, lies down (cl_car.lua JumpIn's way)
local function DrawIn(pet, st, now)
    local jp = InPlan(pet, st)
    if not jp then return false end
    -- (a hair before the start, the networked start time's rounding: drawn at the start, PerchCopyShown hides the real
    -- cat already. Skipping it drew no cat at all for a frame)
    local t = math.max(0, now - jp.key)
    if t >= jp.total then return false end
    local E = jp.E
    local F = jp.F
    local cyc = (jp.cyc0 + (now - jp.cycT) / 2.4) % 1
    JK.Clear()
    local o, a = jp.from, Angle(0, jp.yaw0, 0)
    local seatPos, seatYaw = jp.seat, jp.seatYaw
    local owner = pet:GetOwnerPlayer()
    local look = seatPos + Vector(0, 0, 4)
    local k = math.min(1, FrameTime() * 14)
    local br = math.sin(math.pi * 2 * ((now / 2) % 1))
    local PREP = DP.CAR_PREP
    if t < PREP then
        local yaw = jp.yaw0 + math.AngleDifference(jp.faceYaw, jp.yaw0) * Smooth(t / 0.18)
        a = Angle(0, yaw, 0)
        local s = 0
        if t > 0.14 and t < 0.38 then
            local x = (t - 0.14) / 0.24
            s = math.sin(x * math.pi * 3) * math.min(1, math.sin(x * math.pi) * 2.2)
        end
        JK.Crouch(Smooth(t / 0.16), s, Smooth((t - 0.4) / 0.12), now)
        look = jp.land + Vector(0, 0, 6)
    elseif t < PREP + F then
        local tf = t - PREP
        local com = DP.JumpArcAt(jp.S0, jp.v0, G, DP.CAR_PUSH_UP, tf)
        if tf < DP.CAR_PUSH_UP then
            a = JK.LerpAng(Smooth(tf / DP.CAR_PUSH_UP), Angle(0, jp.faceYaw, 0), jp.launch)
        else
            local u = (tf - DP.CAR_PUSH_UP) / (F - DP.CAR_PUSH_UP)
            a = Angle(jp.launch.p * (1 - Smooth(u / 0.75)), jp.faceYaw + math.AngleDifference(jp.landYaw, jp.faceYaw) * Smooth(u), 0)
        end
        local c = 1 - Smooth(tf / (DP.CAR_PUSH_UP * 1.4))
        JK.Crouch(c, 0, c, now)
        local fw = Smooth(tf / (DP.CAR_PUSH_UP * 1.6)) * (1 - Smooth((tf - F * 0.55) / (F * 0.4)))
        JK.Flight(fw, -35 * (1 - Smooth(tf / 0.22)), now, math.Clamp(-a.p, 0, 89))
        o = com - JK.ToWorldDir(JK.RootLocal(c), a)
        look = jp.land + Vector(0, 0, 6)
    else
        local tl = t - PREP - F
        local LAND, tW, tT = DP.CAR_LAND, jp.tWalk, jp.tTurn
        o = seatPos
        if tl < LAND then
            o = jp.land
            a = Angle(0, jp.landYaw, 0)
            JK.Crouch(math.sin(math.pi * tl / LAND) * 0.5, 0, 0, now)
        elseif tl < LAND + tW then
            local u = (tl - LAND) / tW
            local e = Smooth(u)
            o = LerpVector(e, jp.land, seatPos)
            local wy = YawTo(jp.land, seatPos)
            a = Angle(0, jp.landYaw + math.AngleDifference(wy, jp.landYaw) * Smooth(u / 0.35), 0)
            JK.Trot(0.6 * math.sin(math.pi * math.min(1, u * 1.15)), jp.walk * e / 24)
        elseif tl < LAND + tW + tT then
            local u = (tl - LAND - tW) / tT
            local from = jp.walk > 0 and YawTo(jp.land, seatPos) or jp.landYaw
            local d = math.AngleDifference(seatYaw, from)
            a = Angle(0, from + d * Smooth(u), 0)
            JK.Trot(math.sin(math.pi * u) * 0.55, u * (0.8 + math.abs(d) / 110))
        else
            local u = (tl - LAND - tW - tT) / DP.CAR_LIE
            a = Angle(0, seatYaw, 0)
            PoseLoaf(Smooth(u), br, cyc)
        end
        look = IsValid(owner) and owner:EyePos() or (seatPos + a:Forward() * 200)
    end
    HeadLook(st, o, a, look, k)
    DrawCopy(pet, st, o, a, cyc)
    return true
end

-- the hop down: up from lying, a few steps to the edge, turned + a little crouch, the hop, the landing (JumpOut's way)
local function DrawOut(pet, st, now)
    local op = OutPlan(pet, st)
    if not op or not op.v0 then return false end
    local t = math.max(0, now - op.key)   -- (see DrawIn)
    if t >= op.total then return false end
    local cyc = (op.cyc0 + (now - op.cycT) / 2.4) % 1
    local br = math.sin(math.pi * 2 * ((now / 2) % 1))
    JK.Clear()
    local o, a
    local k = math.min(1, FrameTime() * 14)
    local tS, tW, tT = op.stand, op.tWalk, op.tTurn
    local tHop = tS + tW + tT
    if t < tS then
        local u = Smooth(t / tS)
        o = op.from
        local target = op.walkYaw or op.hopYaw
        local dd = math.AngleDifference(target, op.fromYaw)
        a = Angle(0, op.fromYaw + dd * u, 0)
        PoseLoaf(1 - Smooth(t / (tS * 0.7)), br, cyc)
        if math.abs(dd) > 20 then JK.Trot(math.sin(math.pi * u) * 0.45, u * (0.6 + math.abs(dd) / 120)) end
        if not op.via then JK.Crouch(0.6 * Smooth((t - tS * 0.4) / (tS * 0.6)), 0, 0, now) end
    elseif t < tS + tW then
        local u = (t - tS) / tW
        o = LerpVector(Smooth(u), op.from, op.via)
        a = Angle(0, op.walkYaw, 0)
        JK.Trot(0.6 * math.sin(math.pi * math.min(1, u * 1.15)), op.walk * Smooth(u) / 24)
    elseif t < tHop then
        local u = (t - tS - tW) / tT
        o = op.via
        a = Angle(0, op.walkYaw + math.AngleDifference(op.hopYaw, op.walkYaw) * Smooth(u), 0)
        JK.Trot(math.sin(math.pi * u) * 0.4, u)
        JK.Crouch(0.6 * Smooth((u - 0.4) / 0.6), 0, 0, now)
    elseif t < tHop + op.F then
        local tf = t - tHop
        local com = DP.JumpArcAt(op.S0, op.v0, G, DP.CAR_PUSH_DOWN, tf)
        local u = tf / op.F
        a = Angle(-12 * math.sin(math.pi * u), op.hopYaw + math.AngleDifference(op.toYaw, op.hopYaw) * Smooth(u), 0)
        local c = 0.6 * (1 - Smooth(tf / (DP.CAR_PUSH_DOWN * 1.4)))
        JK.Crouch(c, 0, 0, now)
        JK.Flight(0.6 * math.sin(math.pi * math.min(1, u * 1.2)), 0, now, math.Clamp(-a.p, 0, 89))
        o = com - JK.ToWorldDir(JK.RootLocal(c), a)
    else
        local tl = t - tHop - op.F
        local u = Smooth(tl / (DP.CAR_OUT_LAND * 0.8))
        o = LerpVector(u, op.to, pet:GetPos())
        a = Angle(0, op.toYaw, 0)
        JK.Crouch(math.sin(math.pi * math.min(1, tl / (DP.CAR_OUT_LAND * 0.8))) * 0.5, 0, 0, now)
        if pet:GetSequenceName(pet:GetSequence()) == "idle" then cyc = pet:GetCycle() end
    end
    local owner = pet:GetOwnerPlayer()
    HeadLook(st, o, a, IsValid(owner) and owner:EyePos() or (op.to + Vector(0, 0, 12)), k)
    DrawCopy(pet, st, o, a, cyc)
    return true
end

-- ============================================================
-- scratching: the claws' rasp + fibres (from her animation: gen.py scratchpost = 2 strokes per paw per loop, the
-- left paw pulls at loop share 0 + .5, the right at .25 + .75, each pull ~.55 of a half loop)
-- ============================================================
local LOOP = 36 / 30
local SCRATCH = {}
for i = 1, 8 do
    local s = "doudou_pet/scratch" .. i .. ".wav"
    if file.Exists("sound/" .. s, "GAME") then SCRATCH[#SCRATCH + 1] = s end
end
local FIBRE = Material("doudou_pet/fibre")
local PAD = Vector(0.9, 0, -2.6) -- (foot bone -> the pad's middle, gen.py PAD_OFF)

local function PawPos(pet, bone)
    local id = pet:LookupBone(bone)
    local m = id and pet:GetBoneMatrix(id)
    if not m then return nil end
    return LocalToWorld(PAD, angle_zero, m:GetTranslation(), m:GetAngles())
end

local function Fibres(pet, pos, post)
    if EyePos():DistToSqr(pos) > 900 * 900 then return end
    pet.DPFibreEm = pet.DPFibreEm or ParticleEmitter(pos, false)
    local em = pet.DPFibreEm
    if not em then return end
    -- (off the rope where the claws dragged, round on the paw's own side of it, flicked out sideways: from her side
    -- of the rope they flew into her chest + showed as scribbles on her fur, 2026-10-07)
    local axis = post:LocalToWorld(Vector(0, 0, post:WorldToLocal(pos).z))
    local out = pet:GetPos() - axis -- (toward her)
    out.z = 0
    out:Normalize()
    local side = out:Cross(Vector(0, 0, 1))
    local sgn = (pos - axis):Dot(side) >= 0 and 1 or -1 -- (her left or right paw's side of the rope)
    local D = DP.PostDims or {}
    local a = math.rad(math.Rand(45, 65))
    local dir = out * math.cos(a) + side * (sgn * math.sin(a))
    local at = axis + dir * ((D.POLE_OUT or 3.46) + 0.15) - Vector(0, 0, 1.6)
    -- (straw coloured, lit by the light there but never darker than a pale tan: unlit in her shadow they went grey)
    local lc = render.GetLightColor(at)
    local k = math.Clamp((lc.x + lc.y + lc.z) / 3 * 1.5, 0.6, 1.0)
    for i = 1, math.random(1, 2) do
        local p = em:Add(FIBRE, at + Vector(0, 0, math.Rand(-0.6, 0.4)))
        if p then
            p:SetVelocity(side * (sgn * math.Rand(6, 12)) + dir * math.Rand(2, 5) + Vector(0, 0, math.Rand(-2, 3)))
            p:SetGravity(Vector(0, 0, -30))
            p:SetAirResistance(70)
            p:SetDieTime(math.Rand(1.8, 3.0))
            p:SetStartAlpha(230)
            p:SetEndAlpha(0)
            local s = math.Rand(0.35, 0.6)
            p:SetStartSize(s)
            p:SetEndSize(s)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-3, 3))
            p:SetColor(225 * k, 205 * k, 160 * k)
            p:SetLighting(false)
            p:SetCollide(true)
            p:SetBounce(0.05)
        end
    end
end

local function ScratchFX(pet, now)
    local seq = pet:GetSequenceName(pet:GetSequence()) or ""
    if seq ~= "scratchpost" then pet.DPScrT = nil return end
    local post = pet:GetNW2Entity("DPScratchPost")
    if not IsValid(post) then return end
    if not pet.DPScrT then
        pet.DPScrT = now
        pet.DPScrStroke = -1
    end
    local n = math.floor((now - pet.DPScrT) / LOOP * 4)
    if n == pet.DPScrStroke then return end
    pet.DPScrStroke = n
    local paw = (n % 2 == 0) and "foot_fl" or "foot_fr"
    pet:SetupBones()
    local pos = PawPos(pet, paw) or post:WorldSpaceCenter()
    if #SCRATCH > 0 then
        sound.Play(SCRATCH[math.random(#SCRATCH)], pos, 62, math.random(92, 108), 0.55)
    end
    -- (the fibres a moment later, as the claws drag)
    timer.Simple(0.12, function()
        if IsValid(pet) and IsValid(post) then
            local p2 = PawPos(pet, paw)
            if p2 then Fibres(pet, p2, post) end
        end
    end)
end

-- ============================================================
-- every frame
-- ============================================================
local list, nextScan = {}, 0
local function Cats()
    if CurTime() > nextScan then
        nextScan = CurTime() + 0.25
        list = ents.FindByClass("doudou_pet")
    end
    return list
end

hook.Add("PostDrawOpaqueRenderables", "DoudouPetPost", function(depth, sky, sky3d)
    if depth or sky or sky3d then return end
    JK = JK or DP.JumpKit
    if not JK then return end
    local now = Now()
    for _, pet in ipairs(Cats()) do
        if IsValid(pet) and pet.GetNW2Float and not Carried(pet) then
            local jt, ot = pet:GetNW2Float("DPPerchT", 0), pet:GetNW2Float("DPPerchOutT", 0)
            if (jt > 0 and now - jt < 6) or (ot > 0 and now - ot < 6) then
                local st = State(pet)
                if st then
                    if not DrawOut(pet, st, now) then DrawIn(pet, st, now) end
                end
            end
        end
    end
end)

-- her lying down on top: her legs kept on (LieFix) while the real cat shows up there (every frame: a full update drops
-- bone manipulations), back to her own animation's legs otherwise
local function LieLegs(pet)
    local seq = pet:GetSequenceName(pet:GetSequence()) or ""
    local on = IsValid(pet:GetNW2Entity("DPPerch")) and ON_TOP[seq] and not DP.PerchCopyShown(pet) and seq or false
    if not on and not pet.DPLieOn then return end
    pet.DPLieOn = on
    local f = on and LieFix(on)
    for _, leg in ipairs(LEGS) do
        local b, fb = pet:LookupBone("leg_" .. leg), pet:LookupBone("foot_" .. leg)
        if b then
            pet:ManipulateBonePosition(b, f and f[leg][1] or vector_origin)
            pet:ManipulateBoneAngles(b, f and f[leg][2] or angle_zero)
        end
        if fb then pet:ManipulateBoneAngles(fb, f and f[leg][3] or angle_zero) end
    end
end

hook.Add("Think", "DoudouPetPostFX", function()
    local now = CurTime()
    for _, pet in ipairs(Cats()) do
        if IsValid(pet) and pet.GetNW2Entity then
            ScratchFX(pet, now)
            LieLegs(pet)
        end
    end
end)

