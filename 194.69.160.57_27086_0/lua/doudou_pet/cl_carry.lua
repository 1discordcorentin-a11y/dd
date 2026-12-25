-- oink.industries
-- lua source: lua/doudou_pet/cl_carry.lua
-- Doudou Pet: her in someone's arms (client). The real cat is hidden while she's carried (cl_init.lua); a copy of
-- her model is drawn in the carrier's arms:
--  first person: in the viewmodel pass (weapon_doudou_carry's PostDrawViewModel), the c_arms hands (your real
--   hands are bonemerged to them) posed round her by DoudouPet.Rig (cl_rig.lua, IK).
--  third person (everyone else, or you in a third person camera): your arms posed the same way on your player
--   model, her copy drawn in front of your chest (PostPlayerDraw).
-- She faces you, held up in front of your chest, breathes, blinks, looks at you, sways her tail; LMB scritches:
-- one hand goes to the top of her head and scratches (the other keeps holding), she leans into it with her eyes
-- shut; when she wants down she wriggles (body twists, paws push, legs kick, ears back) until you scritch her calm
-- or she jumps.
local DP = DoudouPet
local R = DP.Rig
local CLASS = DP.CARRY_CLASS

-- tuning (live-tweakable: DoudouPet.CarryTune)
DP.CarryTune = DP.CarryTune or {}
local T = DP.CarryTune
-- She faces you, held up in front of your chest like when you pick a cat up to look at her: nose toward you, her
-- body tipped up (pitch), front legs hanging in front of her chest over your hands, back legs + tail hanging down.
-- first person: her model origin (= the floor under her in her standing pose) in view space (x ahead, y left, z up)
-- (the view model is nudged 5 forward + 3 down while holding her, weapon_doudou_carry GetViewModelPosition: the
-- shoulders stay well below the screen so no cut end of the arms ever shows, and both hands stay inside a natural
-- reach: the c_arms arm is 23.2 long (upper arm 11.7, forearm 11.5), both shoulders at view (1, -+6.2, -9) (the left
-- one turned there by its collarbone, VMBones), the hands ~15 away, elbows bent, below the screen)
T.vmPos = T.vmPos or Vector(14, 0, -13)
T.vmYaw = T.vmYaw or 180   -- (0 = away from you, 180 = facing you)
T.vmPitch = T.vmPitch or -57 -- (negative = nose up: her body upright-ish, leaning a little toward you: she hangs
-- from your hands under her arms; -62 looked like she leaned back, chest puffed up)
-- third person: in the chest frame (Spine4 bone, the body's yaw): facing her carrier, chest to chest
T.tpPos = T.tpPos or Vector(2.5, 0, -18.5)
T.tpYaw = T.tpYaw or 180
T.tpPitch = T.tpPitch or -57
-- Your hands: both round her ribcage from the sides, under her armpits (behind + below the front legs), like holding
-- a big bottle round its middle: palm flat on her side, fingers round toward her back, thumb along the front of her
-- side under the armpit (her front legs fill her armpits right up to her chest: a thumb reaching onto her chest
-- went through them, so it stays tucked in along the hand); wrists straight, the forearms come up along her sides.
-- She faces you, so your left hand is on her right side. (_dev/doudou_pet/handlab: clip.py = the fingers vs her
-- legs.) Placed on HER body (gen.py's body, her model space: x her nose, y her left, z up): x = along her (+ = toward
-- her head), th = round her (0 belly .. pi/2 her side .. pi her back), psi = the hand turned on her side (0 = fingers
-- straight round toward her back, + = more toward her head). Each frame the arm takes the turn near psi that keeps
-- ITS wrist straightest (cl_rig R.Grip: the forearm lines up with the hand, the elbow goes where that needs), the
-- palm is fitted onto her (heel, knuckle pad, both edges on her fur) and the fingers curl till they lie on her.
-- (first person + third person differ: other shoulders, another hand mesh)
-- (lift < 0: the palms press into her fur a little, she's squeezed, not touched)
T.grip = T.grip or { x = 2.75, th = 1.25, psi = 30, lift = -0.4 }
T.tpGrip = T.tpGrip or { x = 4.5, th = 1.6, psi = -20, lift = -0.3 }
-- the hand meshes: palm skin under the hand bone (c_arms: 1.85, the playermodels: 1.3), knuckle pad that much higher;
-- fingers fanned by spread, the thumb's first bone (along the hand, out to its side, toward the palm: see R.Grip),
-- minCurl = the least the fingers curl round her (the Doudou playermodel's short paw fingers lie on her already).
-- contour: each finger joint curls just enough that its bone's end lies offs above her fur (the finger's half
-- thickness is ~0.42: a bit less = the pads press into her), lo / hi = each joint's limits (radians, past the joint
-- before); thumbT: the thumb's first bone set by thumb, its last two laid along her fur the same way (cl_rig R.Grip);
-- thumbRelax: how curled in the thumb is while the hand is open (she hops in: it never sticks out into her legs)
T.fpPalm = T.fpPalm or { depth = 1.85, pad = 0.6, spread = 0.08, thumb = { 0.95, 0.25, 0.1 }, minCurl = 0.4, thumbRelax = 0.9,
    contour = { offs = { 0.45, 0.34, 0.26 }, lo = { -0.25, 0, 0 }, hi = { 1.3, 1.5, 1.1 } },
    thumbT = { up = 0.1, offs = { 0.3, 0.25 }, lo = { -0.3, 0 }, hi = { 1.2, 1.2 } } }
T.tpPalm = T.tpPalm or { depth = 1.3, pad = 0.3, spread = 0.03, thumb = { 0.6, 0.72, 0.18 }, minCurl = 0.8, thumbRelax = 0.6,
    contour = { offs = { 0.45, 0.34, 0.26 }, lo = { -0.25, 0, 0 }, hi = { 1.3, 1.5, 1.1 } },
    thumbT = { up = 0.1, offs = { 0.3, 0.25 }, lo = { -0.3, 0 }, hi = { 1.2, 1.2 } } }
T.maxBend = T.maxBend or 28 -- (degrees: the wrist never bends further than this from the forearm)
T.legsIn = T.legsIn or 20   -- (her front legs hang in toward her middle, a bit forward: your hands show beside them)
T.legsFwd = T.legsFwd or 10
-- (in your arms her neck bows forward this much (degrees: head lower + nearer you, neck relaxed), and she never
-- looks up more than lookUp from there)
T.neckBow = T.neckBow or 35
T.lookUp = T.lookUp or 8
-- picking her up / putting her down: your hands never go further than they reach. They come up from below to the
-- "catch" spot (lower + closer than the hold, frame space: x ahead, y left, z up), she hops up into them there and
-- you lift her the rest of the way (and the other way round: lowered to the catch spot, she hops down)
T.vmCatch = T.vmCatch or Vector(-1, 0, -2.5)
T.tpCatch = T.tpCatch or Vector(1, 0, -7)
T.vmBelow = T.vmBelow or Vector(-4, 0, -16) -- (where the hands slide in from: below the screen)
T.openW = T.openW or 2.5 -- (open hands wait this far off her sides, cl_carry OpenOut)
DP.CarryDbg = DP.CarryDbg or { vm = 0, vmPosed = 0, ply = 0 }
-- scritching (LMB): one hand lets go of her side and scratches the top of her head, between + behind her ears
-- (first person your left hand, third person your right one: the one nearer the camera's side of her), the other
-- keeps holding. She leans her head into it (head tilted toward that hand by roll, bowed by pitch, degrees), eyes
-- shut. In her HEAD bone's frame (x her face's way, y her left, z up; as drawn, so the hand rides along when she
-- rubs into it): w = wrist, f = fingers' way, n = palm normal; the fingertips curl down onto her head (its own
-- distance field, HEAD_C / HEAD_R) and scratch: in + out (off) while the hand rocks along the fingers. bow = how the
-- path bends out on the way up (her model space: out to her side + a bit behind, so the hand goes up beside her head,
-- never across her face). Found for a straight wrist with their arm (_dev/doudou_pet/handlab: headscr.py, tpscr.py,
-- scrpath.py)
T.fpScritch = T.fpScritch or { w = Vector(3.46, -4.01, 5.01), f = Vector(-0.725, 0.548, 0.418), n = Vector(-0.323, 0.266, -0.909),
    roll = 15, pitch = 8, curl = 1.0, thumb = { 0.6, 0.6, 0.3 }, bow = Vector(-1, -5, 2.5) }
-- (third person, 2026-10-06: the old pose had the fingers pointing straight away from you over her head, so the
-- forearm came from above + behind: the elbow went 8 u up over the shoulder, whipped out sideways on the way up + the
-- paw dangled beside her head. Now the hand scratches behind her near ear: the palm laid flat on her head (cl_rig
-- R.PalmOn) where the line from her head's middle along at (her head's frame) comes out, fingers up across the back
-- of her head (f); the elbow held low + out to the side the whole time (elbowW: how much, out / down: its way, her
-- left = your right + the world's down, elbowHold: on her head too); the path bows out less. (On top of her head the
-- hand sat right under your chin: it looked like you touched your own face)
-- (on the way up + back the hand turns from its grip to its scratch smoothly (followMax): following the forearm, which
-- now points up with the elbow low, it stood up beside her head like a wave, the frame the user flagged)
T.scritch = T.scritch or { at = Vector(-0.8, 0.7, 0.7), f = Vector(-0.2, -0.5, 0.85), depth = 1.3, pad = 0.3, lift = 0.1,
    w = Vector(2.65, 2.27, 5.28), n = Vector(-0.168, -0.24, -0.956),
    roll = -15, pitch = 8, curl = 1.0, thumb = { 0.6, 0.6, 0.3 }, bow = Vector(-0.4, 1.8, 2.2),
    elbowW = 0.9, elbowOut = 0.6, elbowDown = 0.8, elbowHold = true, followMax = 0.2 }
-- her head as an ellipsoid in the head bone's frame (fit to the mesh: within ~0.2 on top)
local HEAD_C = Vector(-0.57, -0.08, -0.16)
local HEAD_R = Vector(5.14, 6.24, 4.47)

local HEAD_LOCAL = Vector(10.8, 0, 15.0) -- her head's middle in her standing pose (model space)
local NECK_LOCAL = Vector(7.5, 0, 13.0)  -- her neck bone (gen.py)
local HEAD_OFF = HEAD_LOCAL - NECK_LOCAL
-- a scritch: the hand travels up to her head (SCRITCH_IN), scratches, travels back to her side (SCRITCH_OUT)
local SCRITCH_LEN, SCRITCH_IN, SCRITCH_OUT = 1.15, 0.28, 0.3

-- ============================================================
-- state of the copy per cat
-- ============================================================
-- noCreate: inside a bone callback (no new entities there; the Think below makes the copy first)
local function Held(pet, noCreate)
    local h = pet.DPHeld
    if not h then
        if noCreate then return nil end
        h = { yaw = 0, pitch = 0, nextBlink = CurTime() + math.Rand(1.5, 4), blinkUntil = 0, squirm = 0, scr = 0 }
        pet.DPHeld = h
    end
    if not IsValid(h.mdl) or h.mdl:GetModel() ~= pet:GetModel() then
        if noCreate then return nil end
        if IsValid(h.mdl) then h.mdl:Remove() end
        h.mdl = ClientsideModel(pet:GetModel(), RENDERGROUP_OPAQUE)
        if not IsValid(h.mdl) then return nil end
        h.mdl:SetNoDraw(true)
        h.bones = nil
    end
    return h
end
DP.HeldState = Held

local function Ease(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end

-- how far into a scritch we are (0..1 shape: up, scratching, back down). the local player's own click shows
-- right away (predicted), everyone else's comes from the cat's ScritchAt. A new click while the last one's hand is
-- still on its way back carries on from where that hand is (the bigger of the two: never a jump back to her side)
local function ScritchShape(s)
    if s < 0 or s > SCRITCH_LEN then return 0 end
    if s < SCRITCH_IN then return Ease(s / SCRITCH_IN) end
    if s > SCRITCH_LEN - SCRITCH_OUT then return Ease((SCRITCH_LEN - s) / SCRITCH_OUT) end
    return 1
end
local function ScritchK(pet, wep)
    local t0 = pet:GetScritchAt()
    if IsValid(wep) and wep.DPLocalScritch and wep.DPLocalScritch > t0 then t0 = wep.DPLocalScritch end
    -- (the last few starts: the server's copy of a click lands a tick after the predicted one, and a new click can
    -- come while the last hand is still on its way back)
    local hist = pet.DPScrHist
    if not hist then hist = {} pet.DPScrHist = hist end
    if hist[1] ~= t0 then table.insert(hist, 1, t0) hist[4] = nil end
    local now = CurTime()
    local k = 0
    for i = 1, #hist do k = math.max(k, ScritchShape(now - hist[i])) end
    return k, now - t0
end

-- ============================================================
-- her transform + her pose for this frame
-- ============================================================
-- base = frame origin, bang = frame angles. returns her origin + angles (with the wriggle on top)
local function CatTransform(pet, h, base, bang, pos, yaw, pitch)
    local F, Rt, U = bang:Forward(), bang:Right(), bang:Up()
    local o = base + F * pos.x - Rt * pos.y + U * pos.z
    local a = Angle(bang.p, bang.y, bang.r)
    a:RotateAroundAxis(a:Up(), yaw)
    a:RotateAroundAxis(a:Right(), -pitch)
    -- wriggling: twisting + bucking (smoothly in / out)
    local sq = h.squirm
    if sq > 0.01 then
        local t = RealTime()
        a:RotateAroundAxis(a:Forward(), sq * (7 * math.sin(t * 15) + 3 * math.sin(t * 23)))
        a:RotateAroundAxis(a:Up(), sq * 5 * math.sin(t * 11 + 1))
        o = o + a:Up() * (sq * 0.8 * math.abs(math.sin(t * 9)))
    end
    return o, a
end

-- ============================================================
-- the lift + the put-down (times: DP.LIFT_* / DP.PUT_* in sh_config.lua, set by the server on the cat)
-- ============================================================
local function Smoother(t) t = math.Clamp(t, 0, 1) return t * t * t * (t * (t * 6 - 15) + 10) end
local function Bez(a, b, c, t) local u = 1 - t return a * (u * u) + b * (2 * u * t) + c * (t * t) end
-- (turning between two angles the shortest way: quaternion slerp. Lerping pitch/yaw/roll one by one rolled her
-- over sideways halfway through)
local function AngQ(a)
    local f, l, u = a:Forward(), -a:Right(), a:Up()
    local m00, m01, m02, m10, m11, m12, m20, m21, m22 = f.x, l.x, u.x, f.y, l.y, u.y, f.z, l.z, u.z
    local tr = m00 + m11 + m22
    local w, x, y, z
    if tr > 0 then
        local s = math.sqrt(tr + 1) * 2
        w, x, y, z = 0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s
    elseif m00 > m11 and m00 > m22 then
        local s = math.sqrt(1 + m00 - m11 - m22) * 2
        w, x, y, z = (m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s
    elseif m11 > m22 then
        local s = math.sqrt(1 + m11 - m00 - m22) * 2
        w, x, y, z = (m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s
    else
        local s = math.sqrt(1 + m22 - m00 - m11) * 2
        w, x, y, z = (m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s
    end
    return w, x, y, z
end
local qm = Matrix()
local function LerpAng(t, a, b)
    local aw, ax, ay, az = AngQ(a)
    local bw, bx, by, bz = AngQ(b)
    local d = aw * bw + ax * bx + ay * by + az * bz
    if d < 0 then bw, bx, by, bz, d = -bw, -bx, -by, -bz, -d end
    local ka, kb
    if d > 0.9995 then
        ka, kb = 1 - t, t
    else
        local th = math.acos(d)
        local sn = math.sin(th)
        ka, kb = math.sin((1 - t) * th) / sn, math.sin(t * th) / sn
    end
    local w, x, y, z = aw * ka + bw * kb, ax * ka + bx * kb, ay * ka + by * kb, az * ka + bz * kb
    local n = math.sqrt(w * w + x * x + y * y + z * z)
    w, x, y, z = w / n, x / n, y / n, z / n
    qm:Identity()
    qm:SetForward(Vector(1 - 2 * (y * y + z * z), 2 * (x * y + w * z), 2 * (x * z - w * y)))
    qm:SetRight(-Vector(2 * (x * y - w * z), 1 - 2 * (x * x + z * z), 2 * (y * z + w * x)))
    qm:SetUp(Vector(2 * (x * z + w * y), 2 * (y * z - w * x), 1 - 2 * (x * x + y * y)))
    return qm:GetAngles()
end
-- ============================================================
-- picking her up = a real cat jump (2026-10-03, the user: the hop "looks weird, not a real jump"). Times after LiftT
-- (sh_config.lua DP.LIFT_*, the server sets the whole length):
--  [trot]  far away: she trots closer first, to DP.LIFT_JUMP_FROM from you (a straight, clear, flat way)
--  prep    she turns to your hands, crouches low, does the butt wiggle (her back end shakes side to side while her
--          head stays on your hands), then holds still a moment, weight back on her hind legs
--  flight  her hind legs push off (she rears up), then a gravity arc (slowing at the top, speeding up coming down)
--          up into your open hands: front legs reaching, hind legs + tail streaming behind; your hands close on her
--  post    caught: your hands give a little with her, she settles into the hold
-- J = what her bones do (PoseCopy): c crouch, s butt wiggle (-1..1), load (sinking back), f flight stretch, tl tail
-- lag, r trot + ph its stride, l the catch swing, look = what she looks at
-- ============================================================
local PUSH = 0.09        -- (the push off: hind feet still on the floor, speeding up)
local LAUNCH_PITCH = 0.9  -- (springing up her body leans along the way she flies: this share of its angle, 45..68
-- degrees nose up, and stays upright like that: levelled out she looked like a dive at you, seen from your eyes)
local APEX = 4           -- (the arc tops out this much above where your hands catch her: she comes down into them)
local LOW_PITCH = 30     -- (a short hop across to hands about as high as her (off the scratching post): less nose up)
local STRIDE = 56        -- (one trot stride: the walk anim covers 85 u in its 0.67 s loop)
local ROOT_REST = Vector(0, 0, 10.8)       -- her body's middle (root bone, gen.py BODY_C)
local CROUCH_ROOT = Vector(-0.6, 0, -3.0)  -- (the crouch lowers it, gen.py wiggle_base)
local LOAD_ROOT = Vector(-0.4, 0, -0.7)    -- (holding still before the jump: a bit lower + back)

local function YawTo(from, to) return math.deg(math.atan2(to.y - from.y, to.x - from.x)) end

-- (per lift, on this client: where she takes off from. She trots straight toward you, the server checked the way
-- and moves the hidden real cat the same way: sh_config.lua DP.LiftJumpFrom / DP.LiftTrotShare)
local function LiftPlan(pet, h, carrier, trotT)
    local liftT = pet:GetLiftT()
    local p = h and h.plan
    if p and p.liftT == liftT and p.trotT == trotT then return p end
    p = { liftT = liftT, trotT = trotT }
    if h then h.plan = p end
    local gO = pet:GetGroundPos()
    p.gO, p.yaw0 = gO, pet:GetGroundYaw()
    p.pt, p.trotYaw = gO, p.yaw0
    if trotT > 0 and IsValid(carrier) then
        p.pt = DP.LiftJumpFrom(gO, carrier:GetPos())
        if p.pt:DistToSqr(gO) > 1 then p.trotYaw = YawTo(gO, p.pt) end
    end
    return p
end

-- the gravity the arc needs so its top is APEX above the catch (S0 -> E, dz up: Tp speeding up from rest, then Tb
-- free flight)
local function ArcGravity(dz, Tp, Tb)
    local lo, hi = 400, 5000
    for _ = 1, 24 do
        local g = (lo + hi) * 0.5
        local vz = (dz + 0.5 * g * Tb * Tb) / (0.5 * Tp + Tb)
        local top = dz
        if vz > 0 and vz / g < Tb then top = 0.5 * vz * Tp + vz * vz / (2 * g) end
        if top > dz + APEX then hi = g else lo = g end
    end
    return (lo + hi) * 0.5
end

local function ToWorldDir(v, an) return an:Forward() * v.x - an:Right() * v.y + an:Up() * v.z end
local function RootLocal(cw) return ROOT_REST + CROUCH_ROOT * cw + LOAD_ROOT * cw end

-- her transform this frame (o, a), from where she'd be in your arms (oH, aH) and the catch spot (oC). Lift: the
-- real cat on the floor until LiftT, then the copy: the jump above. Put down: lowered to the catch spot -> she hops
-- down to her spot. Also returns legK (0 = standing on the floor .. 1 = hanging in your arms), the spot + angles
-- your hands hold (hO, hA: hers, or the catch spot while she comes), slide (0 = hands at her .. 1 = hands down below
-- the screen / back at your sides), grab (0 = hands open, ready for her .. 1 = holding her) and J (her bones, or nil)
local function Motion(pet, oH, aH, oC, carrier)
    local now = CurTime()
    local gO, gA = pet:GetGroundPos(), Angle(0, pet:GetGroundYaw(), 0)
    local function Hop(from, to, e, high)
        local top = math.max(from.z, to.z) + high
        local mid = from + (to - from) * 0.45
        mid.z = top
        return Bez(from, mid, to, e)
    end
    local putT = pet:GetPutT()
    if putT > 0 then
        local len = math.max(0.1, pet:GetPutLen())
        local t = math.Clamp((now - putT) / len, 0, 1)
        local jump = len < DP.PUT_LEN - 0.05
        local split = jump and 0.18 or 0.32
        if t < split then
            -- lowered to the catch spot, hands with her
            local o = LerpVector(Smoother(t / split), oH, oC)
            return o, aH, 1, o, aH, 0, 1
        end
        -- she hops down from your hands; they let go + go back down
        local e = Smoother((t - split) / (1 - split))
        local o = Hop(oC, gO, e, jump and 6 or 0)
        local slide = Smoother((t - split - 0.12) / 0.45)
        return o, LerpAng(math.min(1, e * 1.25), aH, gA), 1 - Smoother((t - split) / (0.85 - split)), oC, aH, slide, 1 - Smoother((t - split) / 0.12)
    end
    local liftT = pet:GetLiftT()
    local len = math.max(0.1, pet:GetLiftLen())
    if now >= liftT + len then return oH, aH, 1, oH, aH, 0, 1 end
    local PREP, FLIGHT, POST = DP.LIFT_PREP, DP.LIFT_FLIGHT, DP.LIFT_POST
    local trotT = len - PREP - FLIGHT - POST
    if trotT < 0.05 then trotT = 0 end
    -- (a lift shorter than the jump (an old server): everything a bit quicker)
    local k = math.min(1, len / (PREP + FLIGHT + POST))
    PREP, FLIGHT, POST = PREP * k, FLIGHT * k, POST * k
    -- your hands come up from below while she gets ready: up + open before she jumps
    local slide = 1 - Smoother((now - (liftT - DP.LIFT_DELAY)) / (DP.LIFT_DELAY + trotT + 0.3 * k))
    local tr = now - liftT
    if tr <= 0 then return gO, gA, 0, oC, aH, slide, 0 end -- (she's still the real cat on the floor)
    local h = pet.DPHeld
    local J = h and h.J or {}
    if h then h.J = J end
    J.c, J.s, J.load, J.f, J.tl, J.r, J.ph, J.l, J.lookW, J.bp = 0, 0, 0, 0, 0, 0, 0, 0, 1, 0
    -- (she looks at your hands: their middle, in front of her chest once she's in them)
    J.look = oC + ToWorldDir(ROOT_REST, aH) + aH:Forward() * 3
    local p = LiftPlan(pet, h, carrier, trotT)
    if tr < trotT then
        -- trotting closer: speeding up, steady, slowing down; turned toward you first
        local e = DP.LiftTrotShare(tr / trotT)
        local pos = LerpVector(e, p.gO, p.pt)
        local yaw = p.yaw0 + math.AngleDifference(p.trotYaw, p.yaw0) * Smoother(tr / 0.2)
        J.r = math.Clamp(math.min(tr / 0.1, (trotT - tr) / 0.12), 0, 1)
        J.ph = p.gO:Distance(p.pt) * e / STRIDE
        return pos, Angle(0, yaw, 0), 0, oC, aH, slide, 0, J
    end
    local yawStart = trotT > 0 and p.trotYaw or p.yaw0
    local fd = oC - p.pt
    local faceYaw = (fd.x * fd.x + fd.y * fd.y > 16) and YawTo(p.pt, oC) or yawStart
    local tp = tr - trotT
    if tp < PREP then
        -- turns to your hands (a few steps when it's a big turn), crouches, the butt wiggle, holds still
        local turn = math.AngleDifference(faceYaw, yawStart)
        local ty = Smoother(tp / (0.2 * k))
        local yaw = yawStart + turn * ty
        if math.abs(turn) > 20 then
            J.r = math.sin(math.pi * math.min(1, tp / (0.22 * k))) * math.min(1, math.abs(turn) / 70) * 0.8
            J.ph = math.abs(turn) * ty / 120
        end
        J.c = Smoother(tp / (0.16 * k))
        local w0, w1 = 0.14 * k, 0.48 * k
        if tp > w0 and tp < w1 then
            local x = (tp - w0) / (w1 - w0)
            J.s = math.sin(x * math.pi * 4) * math.min(1, math.sin(x * math.pi) * 2.2)
        end
        J.load = Smoother((tp - 0.44 * k) / (0.12 * k))
        return p.pt, Angle(0, yaw, 0), 0, oC, aH, slide, 0, J
    end
    -- the jump: the body's middle (root bone) on the arc, the rest of her around it
    local t = tp - PREP
    local Tp, Tb = PUSH * k, FLIGHT - PUSH * k
    local a0 = Angle(0, faceYaw, 0)
    local S0 = p.pt + ToWorldDir(RootLocal(1), a0)
    local E = oC + ToWorldDir(ROOT_REST, aH)
    local g = ArcGravity(E.z - S0.z, Tp, Tb)
    -- (2026-10-07) your hands about as high as where she jumps from (picked up off the scratching post's top, or you
    -- crouch): the timed arc tops out only APEX over your hands = g ~400 + nose up 45 = she floated straight up. Then
    -- she holds her crouch a moment longer and makes a short quick hop with real gravity, leaning the way she flies, into
    -- your hands at the same moment (the catch / hug sound don't move). Decided once a lift (p.wait)
    if p.wait == nil then
        p.wait, p.low = 0, false
        if g < DP.JUMP_G * 0.9 then
            local flat = math.sqrt((E.x - S0.x) ^ 2 + (E.y - S0.y) ^ 2)
            local _, TbN = DP.JumpArc(S0, E, DP.JUMP_G, Tp, math.max(S0.z, E.z) + math.max(APEX, flat * 0.12))
            if TbN and TbN < Tb then p.wait, p.low = math.min(Tb - TbN, Tb * 0.6), true end
        end
    end
    local FL = FLIGHT
    if p.wait > 0 then
        g, Tb, t = DP.JUMP_G, Tb - p.wait, t - p.wait
        FL = Tp + Tb
        if t < 0 then
            -- (still crouched, weight back, eyes on your hands)
            J.c, J.load = 1, 1
            return p.pt, a0, 0, oC, aH, 0, 0, J
        end
    end
    local c = 1 - Smoother(t / (Tp * 1.4))
    J.c, J.load = c, c
    local v0 = (E - S0 + Vector(0, 0, 0.5 * g * Tb * Tb)) / (0.5 * Tp + Tb)
    local launch = Angle(-math.Clamp(math.deg(math.atan2(v0.z, v0:Length2D())) * LAUNCH_PITCH, p.low and LOW_PITCH or 45, 68), faceYaw, 0)
    local L = Smoother((t - (FL - 0.1 * k)) / (0.24 * k))
    -- (from the push on she looks at you, not down at your hands)
    J.lookW = 1 - Smoother(t / (Tp * 2))
    J.tl = -35 * (1 - Smoother(t / (0.22 * k)))
    if t < FL then
        local com, ang
        if t < Tp then
            com = S0 + v0 * (0.5 * t * t / Tp)
            ang = LerpAng(Smoother(t / Tp), a0, launch)
        else
            -- (sprung up, she turns into the way your hands hold her on the way)
            local tau = t - Tp
            com = S0 + v0 * (0.5 * Tp + tau) - Vector(0, 0, 0.5 * g * tau * tau)
            ang = LerpAng(Smoother((tau / Tb - 0.4) / 0.6), launch, aH)
        end
        J.f = Smoother(t / (Tp * 1.6)) * (1 - L)
        -- (how far her body leans up: her legs reach for you + hang down from that)
        J.bp = math.Clamp(-ang.p, 0, 89)
        local o = com - ToWorldDir(RootLocal(c), ang)
        return o, ang, L, oC, aH, 0, Smoother((t - (FL - 0.07 * k)) / (0.11 * k)), J
    end
    -- caught: your hands give with her (as fast as she was coming), she settles, you lift her the rest of the way
    local tc = t - FL
    J.f = 1 - L
    J.lookW = 0
    J.bp = math.Clamp(-aH.p, 0, 89)
    local vEnd = v0 - Vector(0, 0, g * Tb)
    local T1 = 0.16 * k
    local dip = vector_origin
    if tc < T1 then
        local amp = math.min(3, vEnd:Length() * T1 / math.pi)
        dip = vEnd:GetNormalized() * (amp * math.sin(math.pi * tc / T1))
    end
    J.l = math.sin(math.pi * math.min(1, tc / (0.28 * k)))
    local o = LerpVector(Smoother((tc - 0.05 * k) / math.max(0.01, POST - 0.05 * k)), oC, oH) + dip
    return o, aH, L, o, aH, 0, 1, J
end
DP.CarryMotion = Motion

local function Bone(h, name)
    h.bones = h.bones or {}
    local b = h.bones[name]
    if b == nil then
        b = h.mdl:LookupBone(name) or false
        h.bones[name] = b
    end
    return b or nil
end

-- her bones this frame: offsets from her rest pose, summed from the poses below by their weights, then put on the
-- copy (angles = pitch, yaw, roll like Angle; gen.py writes its poses as (roll, pitch, yaw))
local POSE_BONES = { "root", "belly", "neck", "head", "ear_l", "ear_r", "leg_fl", "foot_fl", "leg_fr", "foot_fr",
    "leg_bl", "foot_bl", "leg_br", "foot_br", "tail1", "tail2", "tail3" }
local PA, PP = {}, {}
for _, b in ipairs(POSE_BONES) do PA[b] = { 0, 0, 0 } PP[b] = { 0, 0, 0 } end
local function PoseClear()
    for _, b in ipairs(POSE_BONES) do
        local a, p = PA[b], PP[b]
        a[1], a[2], a[3], p[1], p[2], p[3] = 0, 0, 0, 0, 0, 0
    end
end
local function PoseA(b, w, p, y, r) local t = PA[b] t[1], t[2], t[3] = t[1] + w * p, t[2] + w * y, t[3] + w * r end
local function PoseP(b, w, x, y, z) local t = PP[b] t[1], t[2], t[3] = t[1] + w * x, t[2] + w * y, t[3] + w * z end
local TAU = math.pi * 2

-- crouched for the jump (gen.py wiggle_base): body low + a bit nose down, front legs folded, hind legs gathered.
-- s = the butt wiggle: her back end swings side to side round her shoulders (the front stays put), the hips rock,
-- the hind feet tread, the tail tip twitches. ld = holding still before the jump: sunk back a little more
local function PoseCrouch(w, s, ld, now)
    if w <= 0.001 then return end
    local yw = 14 * s
    PoseP("root", w, -0.6, -6 * math.sin(math.rad(yw)), -3.0)
    PoseA("root", w, 11, yw, 7 * s)
    PoseP("root", ld, LOAD_ROOT.x, 0, LOAD_ROOT.z)
    PoseA("root", ld, 2, 0, 0)
    PoseP("belly", w, 0, 0, 0.3)
    PoseA("neck", w, 4, -10 * s, -3 * s)
    PoseP("head", w, 0.6, 0, -0.6)
    PoseA("tail1", w, -22, 16 * s, 0)
    PoseA("tail2", w, -48, 0, 0)
    PoseA("tail3", w, -60, 40 * math.sin(now * 25), 0)
    PoseA("ear_l", w, 0, 0, 6)
    PoseA("ear_r", w, 0, 0, -6)
    for _, n in ipairs({ "fl", "fr" }) do
        PoseP("leg_" .. n, w, 0.4, 0, -0.2)
        PoseA("leg_" .. n, w, -46, 0, 0)
        PoseA("foot_" .. n, w, 40, 0, 0)
    end
    local lb, lr = math.max(0, s), math.max(0, -s)
    PoseP("leg_bl", w, 0, 0, 0.7 * lb)
    PoseA("leg_bl", w, -34 + 10 * lb, 0, 0)
    PoseA("foot_bl", w, 30 + 20 * lb, 0, 0)
    PoseP("leg_br", w, 0, 0, 0.7 * lr)
    PoseA("leg_br", w, -34 + 10 * lr, 0, 0)
    PoseA("foot_br", w, 30 + 20 * lr, 0, 0)
end

-- in the air (gen.py pounce flight; her body's own lean is the copy's, bp degrees nose up): front legs reach out
-- toward you, a bit up + apart (for your chest), hind legs stretch down + back from the push, tail streaming
-- behind (tl: it swings down as she launches, then follows). (a leg turned by q from hanging straight down points
-- level toward you at q = bp - 90, straight down at q = bp)
local function PoseFlight(w, tl, now, bp)
    if w <= 0.001 then return end
    PoseA("neck", w, 6, 0, 0)
    PoseP("head", w, 0.4, 0, 0)
    local fq, hq = bp - 112, bp + 18
    PoseP("leg_fl", w, 0.6, 0, 0.8) PoseA("leg_fl", w, fq, 0, 14) PoseA("foot_fl", w, 12, 0, 0)
    PoseP("leg_fr", w, 0.6, 0, 0.8) PoseA("leg_fr", w, fq + 4, 0, -14) PoseA("foot_fr", w, 12, 0, 0)
    PoseP("leg_bl", w, -0.3, 0, 0.5) PoseA("leg_bl", w, hq, 0, 0) PoseA("foot_bl", w, 25, 0, 0)
    PoseP("leg_br", w, -0.3, 0, 0.5) PoseA("leg_br", w, hq + 3, 0, 0) PoseA("foot_br", w, 25, 0, 0)
    PoseA("tail1", w, 8 + tl, 0, 0)
    PoseA("tail2", w, -6, 6 * math.sin(now * 9), 0)
    PoseA("tail3", w, -8, 10 * math.sin(now * 9 + 1), 0)
    PoseA("ear_l", w, 0, 0, -6)
    PoseA("ear_r", w, 0, 0, 6)
end

-- trotting (gen.py walk, her waddle): ph = how many strides
local TROT_LEGS = { { "fl", 0 }, { "br", 0 }, { "fr", 0.5 }, { "bl", 0.5 } }
local function PoseTrot(w, ph)
    if w <= 0.001 then return end
    local s, s2 = math.sin(TAU * ph), math.sin(TAU * 2 * ph)
    PoseP("root", w, 0, 0.9 * s, 0.35 * math.abs(s2) - 0.1)
    PoseA("root", w, -2 * s2, 4 * s, 7 * s)
    PoseP("belly", w, 0, 0.6 * math.sin(TAU * (ph - 0.12)), 0.7 * math.sin(TAU * (2 * ph - 0.2)))
    PoseA("tail1", w, 70, 20 * math.sin(TAU * (ph + 0.1)), 0)
    PoseA("tail2", w, -15, 25 * math.sin(TAU * (2 * ph + 0.3)), 0)
    PoseA("tail3", w, -25, 25 * math.sin(TAU * (2 * ph + 0.5)), 0)
    PoseA("ear_l", w, 0, 0, 8 * s2)
    PoseA("ear_r", w, 0, 0, -8 * s2)
    for _, lg in ipairs(TROT_LEGS) do
        local sw = math.sin(TAU * (ph + lg[2]))
        local lift = math.max(0, math.sin(TAU * (ph + lg[2] + 0.25)))
        PoseP("leg_" .. lg[1], w, 0.3 * lift, 0, 0.6 * lift)
        PoseA("leg_" .. lg[1], w, -24 * sw, 0, 0)
        PoseA("foot_" .. lg[1], w, 14 * lift, 0, 0)
    end
end

-- caught: her legs + tail swing on with the stop
local function PoseCatch(w)
    if w <= 0.001 then return end
    PoseA("leg_bl", w, -24, 0, 0) PoseA("leg_br", w, -22, 0, 0)
    PoseA("foot_bl", w, 10, 0, 0) PoseA("foot_br", w, 10, 0, 0)
    PoseA("leg_fl", w, -10, 0, 0) PoseA("leg_fr", w, -10, 0, 0)
    PoseA("tail1", w, -18, 0, 0)
end

-- (the same real cat jump for getting onto a lap / into a car: cl_car.lua uses these)
DP.JumpKit = {
    Clear = PoseClear, A = PoseA, P = PoseP, Crouch = PoseCrouch, Flight = PoseFlight, Trot = PoseTrot, Catch = PoseCatch,
    Bones = POSE_BONES, PA = PA, PP = PP, Smoother = Smoother, LerpAng = LerpAng, ToWorldDir = ToWorldDir,
    RootLocal = RootLocal, YawTo = YawTo, ROOT_REST = ROOT_REST, PUSH = PUSH,
    -- the summed pose onto a model (boneOf(name) -> bone id or nil)
    Apply = function(mdl, boneOf)
        for _, name in ipairs(POSE_BONES) do
            local b = boneOf(name)
            if b then
                local ag, ps = PA[name], PP[name]
                mdl:ManipulateBoneAngles(b, Angle(ag[1], ag[2], ag[3]))
                mdl:ManipulateBonePosition(b, Vector(ps[1], ps[2], ps[3]))
            end
        end
    end,
}

local ROOT_BONE_REST, NECK_REST, HEAD_REST = Vector(0, 0, 10.8), Vector(7.5, 0, 13.0), Vector(10.8, 0, 15.0)

-- (the summed pose onto the copy)
local function PutPose(h)
    local mdl = h.mdl
    for _, name in ipairs(POSE_BONES) do
        local b = Bone(h, name)
        if b then
            local ag, ps = PA[name], PP[name]
            mdl:ManipulateBoneAngles(b, Angle(ag[1], ag[2], ag[3]))
            mdl:ManipulateBonePosition(b, Vector(ps[1], ps[2], ps[3]))
        end
    end
end

-- her front legs as set up now, in her own frame (leg + foot bone spots): the thumbs keep out of them (cl_rig R.Grip
-- avoid). Fills `into` and returns it
local function ReadLegRel(h, into)
    local mdl = h.mdl
    for _, n in ipairs({ "fl", "fr" }) do
        local b0, b1 = Bone(h, "leg_" .. n), Bone(h, "foot_" .. n)
        local m0, m1 = b0 and mdl:GetBoneMatrix(b0), b1 and mdl:GetBoneMatrix(b1)
        if m0 and m1 then
            into[n] = { WorldToLocal(m0:GetTranslation(), angle_zero, mdl:GetPos(), mdl:GetAngles()),
                WorldToLocal(m1:GetTranslation(), angle_zero, mdl:GetPos(), mdl:GetAngles()) }
        end
    end
    return into
end

-- sequence, skin, head look, ears, paws, tail of the copy (fp: drawn in first person: which hand scritches; J: the
-- jump into your arms, Motion). Once a frame: a second draw in the same frame (the C menu's hover outline redraws the
-- player, water reflections) shows exactly the same pose (posed again it was a hair off: white blotches on her head)
local function PoseCopy(pet, h, o, a, lookPos, wep, legK, fp, J)
    local mdl = h.mdl
    local fn = FrameNumber()
    if h.poseFrame == fn and h.poseFP == fp then return end
    h.poseFrame, h.poseFP = fn, fp
    local now, dt = CurTime(), FrameTime()
    legK = legK or 1
    -- (the copy takes over from the real cat: her head where hers was)
    if h.liftSeen ~= pet:GetLiftT() then
        h.liftSeen = pet:GetLiftT()
        h.yaw = (pet.lookYaw or 0) * (pet.lookW or 0)
        h.pitch = (pet.lookPitch or 0) * (pet.lookW or 0)
    end
    local squirming = pet:GetAct() == DP.ACT.SQUIRM
    h.squirm = Lerp(math.min(1, dt * 6), h.squirm, squirming and 1 or 0)
    local sk = ScritchK(pet, wep)
    h.scr = sk

    local seq = mdl:LookupSequence("idle")
    if seq and seq >= 0 and mdl:GetSequence() ~= seq then mdl:ResetSequence(seq) end
    -- (the hidden real cat idles too: same frame of it, so she looks the same at the swaps)
    if pet:GetSequenceName(pet:GetSequence()) == "idle" then mdl:SetCycle(pet:GetCycle()) else mdl:SetCycle((now / 2) % 1) end
    mdl:SetPos(o)
    mdl:SetAngles(a)

    -- eyes: blinks, shut while scritched (happy squint)
    if now > h.nextBlink then
        h.blinkUntil = now + 0.13
        h.nextBlink = now + math.Rand(2.2, 6)
    end
    local closed = now < h.blinkUntil or sk > 0.3
    DP.SetCoatSkin(mdl, DP.CoatOf(pet), closed)

    PoseClear()
    local L = legK
    -- the jump into your arms
    if J then
        PoseTrot(J.r, J.ph)
        PoseCrouch(J.c, J.s, J.load, now)
        PoseFlight(J.f, J.tl, now, J.bp)
        PoseCatch(J.l)
    end
    -- held up (L): legs hang toward the floor, the front paws a bit forward + in toward her middle (your hands show
    -- beside them), they push + kick when she wants down; tail hangs, slow happy sway, fast lashing when she's
    -- annoyed; her neck bows forward a bit (head lower + nearer you, she looks up at you from there)
    local sq = h.squirm
    local paw = sq * 28 * math.sin(now * 10)
    local kick = sq * 18 * math.sin(now * 8 + 1)
    local lf = 8 - (T.legsFwd or 0)
    PoseA("leg_fl", L, lf + paw, 0, -T.legsIn)
    PoseA("leg_fr", L, lf - paw, 0, T.legsIn)
    PoseA("foot_fl", L, 58, 0, 0)
    PoseA("foot_fr", L, 58, 0, 0)
    PoseA("leg_bl", L, 46 + kick, 0, 0)
    PoseA("leg_br", L, 46 - kick, 0, 0)
    PoseA("foot_bl", L, 8, 0, 0)
    PoseA("foot_br", L, 8, 0, 0)
    local tw = (1 - sq) * 10 * math.sin(now * 1.3) + sq * 30 * math.sin(now * 7)
    PoseA("tail1", L, 38, 0, 0)
    PoseA("tail2", L, -10, tw * 0.5, 0)
    PoseA("tail3", L, -20, tw, 0)
    PoseA("neck", L, T.neckBow or 0, 0, 0)
    -- ears back when wriggling / a bit back + down when scritched
    local ear = 40 * sq + 18 * sk
    PoseA("ear_l", 1, -14 * sq, 0, -ear)
    PoseA("ear_r", 1, -14 * sq, 0, ear)

    -- head: looks at you (on the way up: at your hands; wriggling: away, down at the floor she wants), leans into
    -- the scritching hand. Worked out in her neck's frame as posed this frame (crouch, wiggle, bow): the head stays
    -- on its target while the body moves under it; held, she never looks up more than T.lookUp from her bowed neck
    local tgt = lookPos
    if J and J.look then tgt = lookPos and LerpVector(1 - (J.lookW or 1) * (1 - L), J.look, lookPos) or J.look end
    local yaw, pitch = 0, 0
    if tgt then
        local ra, rp, na, hp = PA.root, PP.root, PA.neck, PP.head
        local rootP, rootA = LocalToWorld(ROOT_BONE_REST + Vector(rp[1], rp[2], rp[3]), Angle(ra[1], ra[2], ra[3]), o, a)
        local neckP, neckA = LocalToWorld(NECK_REST - ROOT_BONE_REST, Angle(na[1], na[2], na[3]), rootP, rootA)
        local headP = LocalToWorld(HEAD_REST - NECK_REST + Vector(hp[1], hp[2], hp[3]), angle_zero, neckP, neckA)
        local d = WorldToLocal(tgt, angle_zero, headP, neckA)
        yaw = math.Clamp(math.deg(math.atan2(d.y, d.x)), -80, 80)
        pitch = math.Clamp(-math.deg(math.atan2(d.z, math.sqrt(d.x * d.x + d.y * d.y))), -60 + (60 - (T.lookUp or 45)) * L, 62)
    end
    yaw = yaw * (1 - sq) + sq * (-35 + 15 * math.sin(now * 3))
    pitch = pitch * (1 - sq) + sq * 25
    -- (getting ready + jumping: quick, the head stays on your hands while her body wiggles under it)
    local k = math.min(1, dt * ((J and L < 1) and 30 or 7))
    h.yaw = Lerp(k, h.yaw, yaw)
    h.pitch = Lerp(k, h.pitch, pitch)
    -- (scritched: tilted toward the hand on her head + bowed into it, rubbing a little)
    local sc = fp and T.fpScritch or T.scritch
    local wob = math.sin(now * 6) * 3 * sk
    PoseA("head", 1, h.pitch + (sc.pitch or 0) * sk, h.yaw, wob + (sc.roll or 0) * sk)
    -- (and the real cat's head starts from the copy's when she's back on the floor)
    pet.lookYaw, pet.lookPitch, pet.lookW = h.yaw, h.pitch, 1

    -- her legs' tops kept inside her body (DP.LegFix, cl_scratcher.lua): jumping into your arms, held (scritched,
    -- wriggling), put down (her legs back at rest = nothing to fix where the real cat takes over). Your hands read her
    -- front legs as set up (the thumbs keep out of them: DrawCopy legRel): they get her legs as they'd be without this
    -- (the plain pose set up first), so the hands move exactly as before
    local fixW = DP.LegFix and 1 or 0
    if fixW > 0.001 and not DP.LegFixOff then
        PutPose(h)
        mdl:InvalidateBoneCache()
        mdl:SetupBones()
        h.rawLegs = ReadLegRel(h, {})
        h.rawLegsFrame = fn
    end
    if DP.LegFix then DP.LegFix.KeepOn(h, fixW) end
    PutPose(h)
    mdl:InvalidateBoneCache()
end

local function DrawCopy(pet, h)
    local mdl = h.mdl
    mdl:SetupBones()
    -- (her head as drawn, in her own frame: the scritching hand finds her head from it next frame)
    local hb = Bone(h, "head")
    local m = hb and mdl:GetBoneMatrix(hb)
    if m then
        local p, an = WorldToLocal(m:GetTranslation(), m:GetAngles(), mdl:GetPos(), mdl:GetAngles())
        h.headRel = h.headRel or {}
        h.headRel.p, h.headRel.a = p, an
    end
    -- (her front legs as drawn, in her own frame: the thumbs keep out of them, cl_rig R.Grip avoid. While PoseCopy
    -- keeps her legs on: her legs as they'd be without that, so the hands do exactly what they did)
    h.legRel = h.legRel or {}
    if h.rawLegsFrame == FrameNumber() and h.rawLegs then
        for n, v in pairs(h.rawLegs) do h.legRel[n] = v end
    else
        ReadLegRel(h, h.legRel)
    end
    mdl:DrawModel()
    local hat = DP.HatOf(pet)
    if hat > 1 then DP.DrawHat(mdl, hat) end
end

-- hearts + her speech bubble over the copy's head (first person: smaller, they're right in front of your eyes)
local function DrawFX(pet, h, fp)
    local att = h.mdl:LookupAttachment("hearts")
    local top
    if att and att > 0 then
        local at = h.mdl:GetAttachment(att)
        if at then top = at.Pos end
    end
    top = top or (h.mdl:GetPos() + Vector(0, 0, 16))
    if pet.DrawHearts then pet:DrawHearts(top, fp and 0.45 or 1) end
    if pet.DrawBubble then pet:DrawBubble(top, fp and 0.55 or 1) end
end

-- who she looks at in someone's arms (third person): mostly her carrier's face, now and then whoever is watching
local function TPLook(pet, ply, wep)
    local eye = EyePos()
    -- (being scritched: she stays with her carrier, head still under the hand)
    if ScritchK(pet, wep) > 0 then return ply:EyePos() end
    if eye:DistToSqr(ply:EyePos()) > 30 * 30 and eye:DistToSqr(ply:GetPos()) < 500 * 500
        and (CurTime() * 0.2 + pet:EntIndex() * 0.37) % 1 < 0.55 then
        -- (she faces her carrier: only someone off to the side, not behind her back)
        local fwd = -ply:GetAimVector()
        fwd.z = 0
        local d = eye - ply:EyePos()
        d.z = 0
        if fwd:GetNormalized():Dot(d:GetNormalized()) > -0.2 then return eye end
    end
    return ply:EyePos()
end

-- ============================================================
-- arms: both hands round her ribcage (T.grip), fitted onto her body
-- ============================================================
local abs, sqrt, cos, sin = math.abs, math.sqrt, math.cos, math.sin
local Norm, Cross, Rot = R.Norm, R.Cross, R.Rot

-- her body (gen.py body_surface), her model space (x nose, y left, z up, origin on the floor under her)
local BRX, BRY, BRZ, BZ = 10.5, 6.8, 6.5, 10.8
-- signed distance to her fur (< 0 = inside): an ellipsoid with her shape (wider rump, saggy belly, flatter back)
local function BodySDF(x, y, z)
    local t = math.Clamp(x / BRX, -1, 1)
    z = z - BZ - 0.175 * (1 - t * t)
    local ry = BRY * (1 + 0.10 * math.max(0, -t) - 0.04 * math.max(0, t))
    local rz = BRZ * (z < 0 and 1.08 or 0.96)
    local ax, ay, az = x / BRX, y / ry, z / rz
    local k0 = sqrt(ax * ax + ay * ay + az * az)
    local bx, by, bz = ax / BRX, ay / ry, az / rz
    local k1 = sqrt(bx * bx + by * by + bz * bz)
    if k1 < 1e-9 then return -BRZ end
    return k0 * (k0 - 1) / k1
end
DP.BodySDF = BodySDF

-- a point on her fur: phi 0 (nose end) .. pi (tail end) along her, th round her (0 belly, pi/2 her left side)
local function BodyPoint(phi, th)
    local x = BRX * cos(phi)
    local rho = sin(phi)
    local t = x / BRX
    local ry = BRY * (1 + 0.10 * math.max(0, -t) - 0.04 * math.max(0, t))
    local z = -rho * BRZ * cos(th)
    z = z * (z < 0 and 1.08 or 0.96) + 0.175 * (1 - t * t)
    return x, rho * ry * sin(th), BZ + z
end

-- one hand (a rigid bone) fitted onto her round side, her model space. side "R" = your right hand, on her left side.
-- g = { x, th, lift } (T.grip), psi = the hand's turn there, palm = { depth, pad } (T.fpPalm / T.tpPalm). The heel,
-- knuckle pad and both edges of the palm go onto her fur (the hand tips + rolls to sit flat, the palm middle lift
-- above her). returns the hand bone's spot, the fingers' way (hand bone -> middle knuckle), the palm normal (into her)
local function PalmFit(side, g, psi, palm)
    local depth, pad, lift = palm.depth, palm.pad, g.lift or 0.15
    local phi = math.acos(math.Clamp(g.x / BRX, -1, 1))
    local th, e = g.th, 1e-3
    local px, py, pz = BodyPoint(phi, th)
    local a1, a2, a3 = BodyPoint(phi, th + e)
    local b1, b2, b3 = BodyPoint(phi, th - e)
    local ttx, tty, ttz = Norm(a1 - b1, a2 - b2, a3 - b3)          -- round her, toward her back
    a1, a2, a3 = BodyPoint(phi - e, th)
    b1, b2, b3 = BodyPoint(phi + e, th)
    local txx, txy, txz = Norm(a1 - b1, a2 - b2, a3 - b3)          -- along her, toward her head
    local ox, oy, oz = Norm(Cross(txx, txy, txz, ttx, tty, ttz))   -- out of her
    if ox * px + oy * py + oz * (pz - BZ) < 0 then ox, oy, oz = -ox, -oy, -oz end
    if side == "L" then py, tty, txy, oy = -py, -tty, -txy, -oy end -- (her right side: mirrored)
    local ps = math.rad(psi)
    local fx, fy, fz = Norm(cos(ps) * ttx + sin(ps) * txx, cos(ps) * tty + sin(ps) * txy, cos(ps) * ttz + sin(ps) * txz)
    local nx, ny, nz = -ox, -oy, -oz
    local rad = (side == "L") and 1 or -1 -- (hand bone z toward the thumb: + on a left hand, - on a right one)
    -- samples (hand space: x to the knuckles, -y palm side, z): heel, knuckle pad, thumb edge, little finger edge
    local S = { { 0.9, -depth + 0.1, 0 }, { 3.3, -depth + pad, 0 }, { 2.0, -depth + 0.15, 1.3 * rad }, { 2.0, -depth + 0.15, -1.3 * rad } }
    local l12 = sqrt(2.4 * 2.4 + (pad - 0.1) ^ 2)
    local wx, wy, wz
    local sd = {}
    for _ = 1, 12 do
        local yx, yy, yz = -nx, -ny, -nz
        local zx, zy, zz = Cross(fx, fy, fz, yx, yy, yz)
        wx = px - fx * 2.0 + yx * depth + ox * lift
        wy = py - fy * 2.0 + yy * depth + oy * lift
        wz = pz - fz * 2.0 + yz * depth + oz * lift
        local mean = 0
        for i = 1, 4 do
            local s = S[i]
            sd[i] = BodySDF(wx + fx * s[1] + yx * s[2] + zx * s[3], wy + fy * s[1] + yy * s[2] + zy * s[3], wz + fz * s[1] + yz * s[2] + zz * s[3])
            mean = mean + sd[i] * 0.25
        end
        -- knuckle pad down onto her (about z), the higher palm edge down (about the fingers' way)
        local t1 = -math.atan2(sd[2] - sd[1], l12) * 0.8
        fx, fy, fz = Rot(fx, fy, fz, zx, zy, zz, t1)
        nx, ny, nz = Rot(nx, ny, nz, zx, zy, zz, t1)
        nx, ny, nz = Rot(nx, ny, nz, fx, fy, fz, math.atan2(sd[3] - sd[4], 2.6) * 0.8 * rad)
        local k = nx * fx + ny * fy + nz * fz
        nx, ny, nz = Norm(nx - fx * k, ny - fy * k, nz - fz * k)
        local m = (mean - lift) * 0.8
        px, py, pz = px - ox * m, py - oy * m, pz - oz * m
    end
    local yx, yy, yz = -nx, -ny, -nz
    wx, wy, wz = px - fx * 2.0 + yx * depth + ox * lift, py - fy * 2.0 + yy * depth + oy * lift, pz - fz * 2.0 + yz * depth + oz * lift
    return wx, wy, wz, fx, fy, fz, nx, ny, nz
end

-- (fits on a 2.5 degree grid of psi, per grip: the search below tries many every frame)
local fits, nfits = {}, 0
local function FitsFor(side, g, palm)
    local key = side .. g.x .. ":" .. g.th .. ":" .. (g.lift or 0.15) .. ":" .. palm.depth .. ":" .. palm.pad
    local t = fits[key]
    if not t then
        nfits = nfits + 1
        if nfits > 40 then fits, nfits = {}, 1 end -- (live tweaking makes new keys: never grows for good)
        t = {}
        fits[key] = t
    end
    return t
end
local function FitAt(t, side, g, palm, j)
    local r = t[j]
    if not r then
        r = { PalmFit(side, g, j * 2.5, palm) }
        t[j] = r
    end
    return r
end

-- her frame as plain numbers: origin, nose, left, up
local function Frame(o, a)
    local F, Rt, U = a:Forward(), a:Right(), a:Up()
    return { o.x, o.y, o.z, F.x, F.y, F.z, -Rt.x, -Rt.y, -Rt.z, U.x, U.y, U.z }
end
local function FW(fr, x, y, z)
    return fr[1] + fr[4] * x + fr[7] * y + fr[10] * z, fr[2] + fr[5] * x + fr[8] * y + fr[11] * z, fr[3] + fr[6] * x + fr[9] * y + fr[12] * z
end
local function FD(fr, x, y, z)
    return fr[4] * x + fr[7] * y + fr[10] * z, fr[5] * x + fr[8] * y + fr[11] * z, fr[6] * x + fr[9] * y + fr[12] * z
end
-- distance to her fur from a world spot (the fingers wrap onto this)
local function SDFOf(fr)
    return function(x, y, z)
        local dx, dy, dz = x - fr[1], y - fr[2], z - fr[3]
        return BodySDF(dx * fr[4] + dy * fr[5] + dz * fr[6], dx * fr[7] + dy * fr[8] + dz * fr[9], dx * fr[10] + dy * fr[11] + dz * fr[12])
    end
end

-- the grip for one hand this frame (a pose table for R.Grip). fr = her frame, g = T.grip / T.tpGrip, off = a world
-- shift of the wrist (hands sliding in from below the screen). The hand turns on her side (psi near g.psi) so this
-- arm's wrist stays straightest: the search tries the grid, a parabola finds the bottom, a little smoothing keeps it
-- steady frame to frame
local costs = {}
local function GripPose(c, arm, side, fr, g, palm, ox, oy, oz, st)
    local S, E0, H0 = R.Get(c, arm.up), R.Get(c, arm.fore), R.Get(c, arm.hand)
    if not (S and E0 and H0) then return end
    local _, _, _, L1 = Norm(E0[1] - S[1], E0[2] - S[2], E0[3] - S[3])
    local _, _, _, L2 = Norm(H0[1] - E0[1], H0[2] - E0[2], H0[3] - E0[3])
    local hx, hy, hz = FD(fr, 0, 0, -1)
    local j0 = math.floor((g.psi - 25) / 2.5 + 0.5)
    local best, bi
    local t = FitsFor(side, g, palm)
    for i = 0, 24 do
        local r = FitAt(t, side, g, palm, j0 + i)
        local wx, wy, wz = FW(fr, r[1], r[2], r[3])
        local fx, fy, fz = FD(fr, r[4], r[5], r[6])
        local _, _, _, bend = R.ConeDir(S[1], S[2], S[3], L1, L2, wx + ox, wy + oy, wz + oz, fx, fy, fz, hx, hy, hz)
        local cost = bend + 0.15 * abs((j0 + i) * 2.5 - g.psi)
        costs[i] = cost
        if not best or cost < best then best, bi = cost, i end
    end
    local psi = (j0 + bi) * 2.5
    if bi > 0 and bi < 24 then
        local den = costs[bi - 1] - 2 * costs[bi] + costs[bi + 1]
        if den > 1e-6 then psi = psi + 1.25 * (costs[bi - 1] - costs[bi + 1]) / den end
    end
    if st then
        -- (smoothed per hand, once a frame)
        local fn = FrameNumber()
        if st.psi and st.frame ~= fn then
            psi = st.psi + (psi - st.psi) * math.min(1, FrameTime() * 14)
        elseif st.psi then
            psi = st.psiOut
        end
        st.psi, st.psiOut, st.frame = psi, psi, fn
    end
    local wx, wy, wz, fx, fy, fz, nx, ny, nz = PalmFit(side, g, psi, palm)
    wx, wy, wz = FW(fr, wx, wy, wz)
    fx, fy, fz = FD(fr, fx, fy, fz)
    nx, ny, nz = FD(fr, nx, ny, nz)
    return { wx = wx + ox, wy = wy + oy, wz = wz + oz, fx = fx, fy = fy, fz = fz, nx = nx, ny = ny, nz = nz,
        hx = hx, hy = hy, hz = hz, maxBend = T.maxBend, psi = psi, spread = palm.spread or 0.08, thumb = palm.thumb, relax = 0.7,
        minCurl = palm.minCurl, contour = palm.contour, thumbT = palm.thumbT, thumbRelax = palm.thumbRelax }
end

-- (an open hand waits a little off her side, back along its palm normal, and closes in as it takes hold: she hops
-- into open hands, her legs never sweep through them)
local function OpenOut(p, grab)
    local k = (1 - (grab or 1)) * (T.openW or 0)
    if p and k > 0.001 then
        p.wx, p.wy, p.wz = p.wx - p.nx * k, p.wy - p.ny * k, p.wz - p.nz * k
    end
end

-- her head's frame this frame: her head as drawn last frame (DrawCopy, in her own frame) put on her frame now
local function HeadFrame(h, o, a)
    local hr = h.headRel
    if not (hr and hr.p) then return nil end
    local p, an = LocalToWorld(hr.p, hr.a, o, a)
    return Frame(p, an)
end
-- distance to her head from a world spot (the scritching fingers curl onto this)
local function HeadSDFOf(hf)
    local cx, cy, cz, rx, ry, rz = HEAD_C.x, HEAD_C.y, HEAD_C.z, HEAD_R.x, HEAD_R.y, HEAD_R.z
    return function(x, y, z)
        local dx, dy, dz = x - hf[1], y - hf[2], z - hf[3]
        local ax = (dx * hf[4] + dy * hf[5] + dz * hf[6] - cx) / rx
        local ay = (dx * hf[7] + dy * hf[8] + dz * hf[9] - cy) / ry
        local az = (dx * hf[10] + dy * hf[11] + dz * hf[12] - cz) / rz
        local k0 = sqrt(ax * ax + ay * ay + az * az)
        local bx, by, bz = ax / rx, ay / ry, az / rz
        local k1 = sqrt(bx * bx + by * by + bz * bz)
        if k1 < 1e-9 then return -rz end
        return k0 * (k0 - 1) / k1
    end
end

-- the scritching hand: from its grip on her side (k = 0) to the top of her head (k = 1, sc in her head's frame hf),
-- on a path that bows out round her shoulder + ear. The fingers let go of her side on the way up (open at half
-- way), then curl down onto her head; there they scratch: the hand rocks along the fingers while the tips dig in
-- and lift
local function ScritchPose(p, fr, hf, sc, k, now, side)
    if k <= 0.001 or not hf then return p end
    local bow = sc.bow or vector_origin
    local wx, wy, wz, fx, fy, fz, nx, ny, nz
    if sc.top or sc.at then
        -- (2026-10-06, third person: the palm laid flat on top of her head (cl_rig R.PalmOn on her head's distance
        -- field) at sc.top (x, y of her head's frame), the fingers across it along sc.f: the hand comes from the side
        -- with the elbow low, instead of reaching over her head from above + behind)
        local hs = HeadSDFOf(hf)
        -- (the spot: from her head's middle out along sc.at (her head's frame), or straight down onto x, y of sc.top)
        local px, py, pz
        local lo, hi = 0, 10
        if sc.at then
            local ax, ay, az = Norm(sc.at.x, sc.at.y, sc.at.z)
            local cx, cy, cz = HEAD_C.x, HEAD_C.y, HEAD_C.z
            for _ = 1, 16 do
                local m = (lo + hi) * 0.5
                if hs(FW(hf, cx + ax * m, cy + ay * m, cz + az * m)) > 0 then hi = m else lo = m end
            end
            local m = (lo + hi) * 0.5
            px, py, pz = FW(hf, cx + ax * m, cy + ay * m, cz + az * m)
        else
            local tx, ty = sc.top.x, sc.top.y
            for _ = 1, 16 do
                local m = (lo + hi) * 0.5
                if hs(FW(hf, tx, ty, m)) > 0 then hi = m else lo = m end
            end
            px, py, pz = FW(hf, tx, ty, (lo + hi) * 0.5)
        end
        local hx, hy, hz = FD(hf, sc.f.x, sc.f.y, sc.f.z)
        wx, wy, wz, fx, fy, fz, nx, ny, nz = R.PalmOn(hs, px, py, pz, hx, hy, hz, side or "R", sc.depth or 1.3, sc.pad or 0.3, sc.lift or 0)
    else
        local w = sc.w
        wx, wy, wz = FW(hf, w.x, w.y, w.z)
        fx, fy, fz = FD(hf, sc.f.x, sc.f.y, sc.f.z)
        nx, ny, nz = FD(hf, sc.n.x, sc.n.y, sc.n.z)
    end
    local bx, by, bz = FD(fr, bow.x, bow.y, bow.z)
    local b = sin(math.pi * k)
    local s = sin(now * 22)
    local wig = s * k * k
    local q = {}
    for key, v in pairs(p) do q[key] = v end
    q.wx = p.wx + (wx - p.wx) * k + bx * b + fx * wig * 0.35
    q.wy = p.wy + (wy - p.wy) * k + by * b + fy * wig * 0.35
    q.wz = p.wz + (wz - p.wz) * k + bz * b + fz * wig * 0.35
    q.fx, q.fy, q.fz = Norm(p.fx + (fx - p.fx) * k, p.fy + (fy - p.fy) * k, p.fz + (fz - p.fz) * k)
    q.nx, q.ny, q.nz = p.nx + (nx - p.nx) * k, p.ny + (ny - p.ny) * k, p.nz + (nz - p.nz) * k
    q.relax = p.relax + (sc.curl - p.relax) * k
    -- (on the way the hand simply carries on along the forearm: a straight wrist while it travels)
    q.follow = math.max(p.follow or 0, (sc.followMax or 0.9) * math.min(1, 2.5 * b))
    -- (+ the elbow held low + out to the side: cl_rig R.Grip's elbow hint, from nothing at her side to elbowW; held on
    -- her head too with elbowHold, else none there either)
    if sc.elbowW then
        local ex, ey, ez = Norm(fr[7] * sc.elbowOut, fr[8] * sc.elbowOut, fr[9] * sc.elbowOut - sc.elbowDown)
        q.ex, q.ey, q.ez = ex, ey, ez
        q.elbowW = sc.elbowW * (sc.elbowHold and Ease(math.min(1, k * 1.6)) or b ^ 0.6)
    end
    local tb, ts = p.thumb, sc.thumb
    if tb and ts then q.thumb = { tb[1] + (ts[1] - tb[1]) * k, tb[2] + (ts[2] - tb[2]) * k, tb[3] + (ts[3] - tb[3]) * k } end
    if k < 0.5 then
        q.grab = (p.grab or 1) * (1 - 2 * k)
    else
        -- (on her head: the tips on her fur, scratching in + out)
        q.grab = 2 * k - 1
        q.sdf = HeadSDFOf(hf)
        q.contour = nil
        q.off = 0.12 + 0.22 * s
        q.minCurl = 0.6
    end
    return q
end

-- (tests: the wrists as posed this frame + how far each palm is from her fur: the palm skin's middle, about 0 = on her)
-- + how much of each hand lies on her: spots on the palm skin (3 across, 4 along) and on every finger bone's pad side
-- (3 along each), the share of them at her fur or a little into it (distance <= 0.25) and the share too deep (< -1.2)
local function Contact(c, a, sdf, depth)
    local n, on, deep = 0, 0, 0
    local B = R.Get(c, a.hand)
    if not B then return end
    local function S(x, y, z)
        local d = sdf(x, y, z)
        n = n + 1
        if d <= 0.25 then on = on + 1 end
        if d < -1.2 then deep = deep + 1 end
    end
    for _, ax in ipairs({ 1.0, 1.6, 2.2, 2.8 }) do
        for _, az in ipairs({ -1.0, 0, 1.0 }) do
            S(B[1] + B[4] * ax - B[7] * depth + B[10] * az, B[2] + B[5] * ax - B[8] * depth + B[11] * az, B[3] + B[6] * ax - B[9] * depth + B[12] * az)
        end
    end
    for f = 0, 4 do
        local ch = a.fingers[f]
        -- (the thumb's first bone is inside the ball of the thumb: its last two only)
        for k = (f == 0 and 2 or 1), #ch do
            local P = R.Get(c, ch[k])
            local Q = ch[k + 1] and R.Get(c, ch[k + 1])
            if P then
                local l = Q and sqrt((Q[1] - P[1]) ^ 2 + (Q[2] - P[2]) ^ 2 + (Q[3] - P[3]) ^ 2) or 0.9
                local fx, fy, fz = Norm(P[4], P[5], P[6])
                for _, t in ipairs({ 0.2, 0.55, 0.9 }) do
                    S(P[1] + fx * l * t - P[7] * 0.42, P[2] + fy * l * t - P[8] * 0.42, P[3] + fz * l * t - P[9] * 0.42)
                end
            end
        end
    end
    if n == 0 then return end
    return on / n, deep / n
end
-- + how far that hand's finger + thumb bones go into her front legs (each leg ~ two capsules round its bone: 2.15
-- thick at the shoulder, 1.7 lower down, measured on the mesh): bone spots, half way along each bone, the tips
local LEG_CAPS = { { -1.5, 1.5, 2.15 }, { 1.5, 5.2, 1.7 } }
-- her front legs as capsules in the world (lf = her frame as drawn this frame)
local function LegCaps(h, lf)
    if not (h.legRel and lf) then return nil end
    local caps = {}
    for _, n in ipairs({ "fl", "fr" }) do
        local L = h.legRel[n]
        if L then
            local ax, ay, az = FW(lf, L[1].x, L[1].y, L[1].z)
            local bx, by, bz = FW(lf, L[2].x, L[2].y, L[2].z)
            local ux, uy, uz = Norm(bx - ax, by - ay, bz - az)
            for _, cp in ipairs(LEG_CAPS) do
                caps[#caps + 1] = { ax + ux * cp[1], ay + uy * cp[1], az + uz * cp[1], ux * (cp[2] - cp[1]), uy * (cp[2] - cp[1]), uz * (cp[2] - cp[1]), cp[3] }
            end
        end
    end
    return caps
end
-- how deep a spot is inside her front legs (< 0 = outside), grown by grow
local function CapsDepth(caps, x, y, z, grow)
    local worst = -99
    for i = 1, #caps do
        local cp = caps[i]
        local dx, dy, dz = cp[4], cp[5], cp[6]
        local t = math.Clamp(((x - cp[1]) * dx + (y - cp[2]) * dy + (z - cp[3]) * dz) / (dx * dx + dy * dy + dz * dz), 0, 1)
        local px, py, pz = cp[1] + dx * t - x, cp[2] + dy * t - y, cp[3] + dz * t - z
        local pen = cp[7] + (grow or 0) - sqrt(px * px + py * py + pz * pz)
        if pen > worst then worst = pen end
    end
    return worst
end
local function LegAvoid(h, lf)
    local caps = LegCaps(h, lf)
    if not caps or #caps == 0 then return nil end
    -- (the thumb is ~0.4 thick round its bones: grown by a bit less, the legs' capsules are already their widest)
    return function(x, y, z) return CapsDepth(caps, x, y, z, 0.25) end
end
local function LegClip(c, a, h, lf)
    if not a then return nil end
    local caps = LegCaps(h, lf)
    if not caps then return nil end
    local worst, where = 0, nil
    local function Pt(x, y, z, name)
        local pen = CapsDepth(caps, x, y, z, 0)
        if pen > worst then worst, where = pen, name end
    end
    for f = 0, 4 do
        local ch = a.fingers[f]
        for k = (f == 0 and 2 or 1), #ch do
            local P = R.Get(c, ch[k])
            local Q = ch[k + 1] and R.Get(c, ch[k + 1])
            if P then
                local qx, qy, qz
                if Q then
                    qx, qy, qz = Q[1], Q[2], Q[3]
                else
                    local fx, fy, fz = Norm(P[4], P[5], P[6])
                    qx, qy, qz = P[1] + fx * 0.9, P[2] + fy * 0.9, P[3] + fz * 0.9
                end
                Pt(P[1], P[2], P[3], "finger" .. f .. " bone" .. k)
                Pt((P[1] + qx) * 0.5, (P[2] + qy) * 0.5, (P[3] + qz) * 0.5, "finger" .. f .. " bone" .. k .. " mid")
                if not Q then Pt(qx, qy, qz, "finger" .. f .. " tip") end
            end
        end
    end
    return worst, where
end
local function TraceWrists(c, fr, palm, tag, holding, slide, grab, scrSide, hf, h, lf)
    if not DP.CarryWristLog then return end
    local sdf = SDFOf(fr)
    -- (scritching: how far the index + middle finger tips of that hand are from her head, the nearest of the two)
    local headTip
    if scrSide and hf then
        local hs = HeadSDFOf(hf)
        local a = c.info.arm[scrSide]
        for f = 1, 2 do
            local ch = a and a.fingers[f]
            local P = ch and ch[#ch] and R.Get(c, ch[#ch])
            if P then
                local fx, fy, fz = Norm(P[4], P[5], P[6])
                local d = hs(P[1] + fx * 0.9, P[2] + fy * 0.9, P[3] + fz * 0.9)
                if not headTip or abs(d) < abs(headTip) then headTip = d end
            end
        end
    end
    for _, sd in ipairs({ "L", "R" }) do
        local bend, H, M = R.WristBend(c, sd)
        if bend then
            local a = c.info.arm[sd]
            local B = R.Get(c, a.hand)
            local fx, fy, fz = Norm(M.x - H.x, M.y - H.y, M.z - H.z)
            -- (palm skin middle: 2 along the hand, depth toward the palm side = -y of the hand bone)
            local px, py, pz = H.x + fx * 2.0 - B[7] * palm.depth, H.y + fy * 2.0 - B[8] * palm.depth, H.z + fz * 2.0 - B[9] * palm.depth
            local on, deep
            if holding then on, deep = Contact(c, a, sdf, palm.depth) end
            local clip, clipAt
            if h then clip, clipAt = LegClip(c, a, h, lf) end
            DP.CarryWristLog(tag, sd, bend, holding and sdf(px, py, pz) or nil, slide, grab, c.live and c.live[sd], on, deep,
                sd == scrSide and headTip or nil, clip, clipAt)
        end
    end
end

-- ============================================================
-- first person
-- ============================================================
local function VMFrame(vm)
    return vm:GetPos(), vm:GetAngles()
end

local function HeldOf(wep)
    if not IsValid(wep) or not wep.HeldPet then return nil end
    return wep:HeldPet()
end

function DP.DrawHeldFirstPerson(vm, wep)
    local pet = HeldOf(wep)
    if not pet then return end
    if CurTime() < pet:GetLiftT() then return end -- (still the real cat on the floor)
    local h = Held(pet)
    if not h then return end
    local base, bang = VMFrame(vm)
    local o, a = CatTransform(pet, h, base, bang, T.vmPos, T.vmYaw, T.vmPitch)
    local legK, J, _
    o, a, legK, _, _, _, _, J = Motion(pet, o, a, LocalToWorld(T.vmPos + T.vmCatch, angle_zero, base, bang), LocalPlayer())
    PoseCopy(pet, h, o, a, EyePos(), wep, legK, true, J)
    DrawCopy(pet, h)
    DrawFX(pet, h, true)
    h.fpFrame = FrameNumber()
end

local function VMBones(vm, n)
    DP.CarryDbg.vm = DP.CarryDbg.vm + 1
    local ply = LocalPlayer()
    if not IsValid(ply) or vm ~= ply:GetViewModel(0) then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= CLASS then return end
    local pet = HeldOf(wep)
    if not pet then return end
    local h = Held(pet, true)
    if not h then return end
    local info = R.Info(vm, true)
    if not info or not info.arm.R or not info.arm.L then return end
    local base, bang = VMFrame(vm)
    local o, a = CatTransform(pet, h, base, bang, T.vmPos, T.vmYaw, T.vmPitch)
    local cO, cA, _, hO, hA, slide, grab = Motion(pet, o, a, LocalToWorld(T.vmPos + T.vmCatch, angle_zero, base, bang), ply)
    -- (the arms hold the spot her hands hold: hers, or the catch spot while she hops)
    local fr = Frame(hO, hA)
    -- (the hands slide in from below the screen / back down there, the arms always fully posed: never the fists pose)
    local below = LocalToWorld(T.vmBelow * slide, angle_zero, vector_origin, bang)
    local c = R.Begin(vm, info)
    -- the fists idle holds the shoulders unevenly: your left shoulder goes to the right one's spot, mirrored (turning
    -- the collarbone: both arms reach her the same way, mirror images)
    local aR, aL = info.arm.R, info.arm.L
    local clav = vm:LookupBone("ValveBiped.Bip01_L_Clavicle")
    local SR = aR.up and R.Get(c, aR.up)
    local CL = clav and R.Get(c, clav)
    if SR and CL and aL.up then
        local sv = WorldToLocal(Vector(SR[1], SR[2], SR[3]), angle_zero, base, bang)
        sv.y = -sv.y
        local t = LocalToWorld(sv, angle_zero, base, bang)
        R.Aim(c, clav, aL.up, t.x - CL[1], t.y - CL[2], t.z - CL[3], 1)
    end
    -- (for the tests: shoulders + arm length in view space)
    for _, sd in ipairs({ "R", "L" }) do
        local ar = info.arm[sd]
        local S, E, H = ar and R.Get(c, ar.up), ar and R.Get(c, ar.fore), ar and R.Get(c, ar.hand)
        if S and E and H then
            local sv, ev, hv = Vector(S[1], S[2], S[3]), Vector(E[1], E[2], E[3]), Vector(H[1], H[2], H[3])
            DP.CarryDbg["sh" .. sd] = WorldToLocal(sv, angle_zero, base, bang)
            DP.CarryDbg["len" .. sd] = sv:Distance(ev) + ev:Distance(hv)
        end
    end
    h.fpPsi = h.fpPsi or { R = {}, L = {} }
    local sdf = SDFOf(fr)
    local pR = GripPose(c, aR, "R", fr, T.grip, T.fpPalm, below.x, below.y, below.z, h.fpPsi.R)
    local pL = GripPose(c, aL, "L", fr, T.grip, T.fpPalm, below.x, below.y, below.z, h.fpPsi.L)
    OpenOut(pR, grab)
    OpenOut(pL, grab)
    if not (pR and pL) then R.Commit(c) return end
    pR.sdf, pR.grab, pL.sdf, pL.grab = sdf, grab, sdf, grab
    local avoid = LegAvoid(h, Frame(cO, cA))
    pR.avoid, pL.avoid = avoid, avoid
    -- (hands not round her yet / any more: they simply carry on along the forearms)
    local fol = math.max(slide, 1 - grab)
    pR.follow, pL.follow = fol, fol
    -- (first person: your left hand scritches the top of her head, the right one holds on)
    local hf = h.scr > 0.001 and HeadFrame(h, hO, hA) or nil
    pL = ScritchPose(pL, fr, hf, T.fpScritch, h.scr, CurTime())
    DP.CarryDbg.tR = WorldToLocal(Vector(pR.wx, pR.wy, pR.wz), angle_zero, base, bang)
    DP.CarryDbg.tL = WorldToLocal(Vector(pL.wx, pL.wy, pL.wz), angle_zero, base, bang)
    DP.CarryDbg.psiR, DP.CarryDbg.psiL = pR.psi, pL.psi
    R.Grip(c, "R", pR, 1)
    R.Grip(c, "L", pL, 1)
    TraceWrists(c, fr, T.fpPalm, "fp", slide < 0.001 and grab > 0.999 and h.scr < 0.001 and not DP.CarryBusy(pet), slide, grab,
        h.scr > 0.97 and hf and "L", hf, h, DP.CarryWristLog and Frame(cO, cA))
    -- (for the tests: where the hands ended up, in view space)
    local ra, la = info.arm.R, info.arm.L
    local hr, hl = ra and ra.hand and R.Get(c, ra.hand), la and la.hand and R.Get(c, la.hand)
    if hr and hl then
        DP.CarryDbg.vmPosed = DP.CarryDbg.vmPosed + 1
        DP.CarryDbg.handR = WorldToLocal(Vector(hr[1], hr[2], hr[3]), angle_zero, base, bang)
        DP.CarryDbg.handL = WorldToLocal(Vector(hl[1], hl[2], hl[3]), angle_zero, base, bang)
    end
    R.Commit(c)
end

-- ============================================================
-- third person
-- ============================================================
local function TPFrame(ply, c, info)
    local yaw = ply:GetRenderAngles().y
    local bang = Angle(0, yaw, 0)
    local sp = c and info and info.spine and R.Get(c, info.spine)
    local base
    if sp then
        base = Vector(sp[1], sp[2], sp[3])
    else
        local b = ply:LookupBone("ValveBiped.Bip01_Spine4")
        base = b and ply:GetBonePosition(b) or (ply:GetPos() + Vector(0, 0, 52))
    end
    return base, bang
end

local function PlyBones(ply, n)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= CLASS then return end
    local pet = HeldOf(wep)
    if not pet then return end
    local h = Held(pet, true)
    if not h then return end
    local info = R.Info(ply, true)
    if not info or not info.spine or not info.arm.R or not info.arm.L then return end
    local c = R.Begin(ply, info)
    local base, bang = TPFrame(ply, c, info)
    local s = ply:GetModelScale() or 1
    local o, a = CatTransform(pet, h, base, bang, T.tpPos * s, T.tpYaw, T.tpPitch)
    local legK, hO, hA, slide, grab
    local oC = LocalToWorld(T.tpPos * s + T.tpCatch * s, angle_zero, base, bang)
    local J
    o, a, legK, hO, hA, slide, grab, J = Motion(pet, o, a, oC, ply)
    h.tp = { o = o, a = a, legK = legK, J = J, frame = FrameNumber() }
    -- (third person: the arms ease in from their normal hanging pose + back to it)
    local fr = Frame(hO, hA)
    h.tpPsi = h.tpPsi or {}
    local st = h.tpPsi[ply] or { R = {}, L = {} }
    h.tpPsi[ply] = st
    -- (a scaled player has scaled hands; her body is her own size)
    local palm = T.tpPalm
    if s ~= 1 then palm = { depth = palm.depth * s, pad = palm.pad * s, spread = palm.spread, thumb = palm.thumb, minCurl = palm.minCurl, contour = palm.contour, thumbT = palm.thumbT, thumbRelax = palm.thumbRelax } end
    local pR = GripPose(c, info.arm.R, "R", fr, T.tpGrip, palm, 0, 0, 0, st.R)
    local pL = GripPose(c, info.arm.L, "L", fr, T.tpGrip, palm, 0, 0, 0, st.L)
    OpenOut(pR, grab)
    OpenOut(pL, grab)
    if pR and pL then
        local sdf = SDFOf(fr)
        pR.sdf, pR.grab, pL.sdf, pL.grab = sdf, grab, sdf, grab
        local avoid = LegAvoid(h, Frame(o, a))
        pR.avoid, pL.avoid = avoid, avoid
        local fol = math.max(slide, 1 - grab)
        pR.follow, pL.follow = fol, fol
        -- (third person: your right hand scritches the top of her head)
        local hf = h.scr > 0.001 and HeadFrame(h, hO, hA) or nil
        pR = ScritchPose(pR, fr, hf, T.scritch, h.scr, CurTime(), "R")
        -- (never fully off: even the first frame keeps the wrists from the animation's bend)
        R.HelperCheck(c, "R")
        R.Grip(c, "R", pR, math.max(1 - slide, 0.01))
        R.Grip(c, "L", pL, math.max(1 - slide, 0.01))
        -- (the scratching arm's helper bones (wrist, elbow, shoulder skin) as the engine would turn them for its pose,
        -- faded in + out with the scritch: cl_rig. Picking her up, holding her + putting her down stay exactly as they
        -- were: no helper changes there)
        if h.scr > 0.001 then R.Helpers(c, "R", math.min(1, h.scr)) end
        TraceWrists(c, fr, palm, "tp", slide < 0.001 and grab > 0.999 and h.scr < 0.001 and not DP.CarryBusy(pet), slide, grab,
            h.scr > 0.97 and hf and "R", hf, h, DP.CarryWristLog and Frame(o, a))
    end
    DP.CarryDbg.ply = DP.CarryDbg.ply + 1
    R.Commit(c)
end

-- (each view of the world: water reflections + the main view get their own number, so the copy is drawn in each)
local viewSerial = 0
hook.Add("PreDrawOpaqueRenderables", "DoudouPetHeldView", function(depth, sky)
    if not depth and not sky then viewSerial = viewSerial + 1 end
end)

-- her copy in the arms of a player seen from outside (third person)
local function DrawHeldTP(ply, pet, wep, h)
    local o, a, legK, J, _
    if h.tp and FrameNumber() - h.tp.frame <= 1 then
        o, a, legK, J = h.tp.o, h.tp.a, h.tp.legK, h.tp.J
    else
        local base, bang = TPFrame(ply)
        local s = ply:GetModelScale() or 1
        o, a = CatTransform(pet, h, base, bang, T.tpPos * s, T.tpYaw, T.tpPitch)
        o, a, legK, _, _, _, _, J = Motion(pet, o, a, LocalToWorld(T.tpPos * s + T.tpCatch * s, angle_zero, base, bang), ply)
    end
    PoseCopy(pet, h, o, a, TPLook(pet, ply, wep), wep, legK, false, J)
    DrawCopy(pet, h)
    DrawFX(pet, h)
    h.tpView = viewSerial
end

hook.Add("PostPlayerDraw", "DoudouPetHeld", function(ply, flags)
    if not DP.ColourPass(flags) then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= CLASS then return end
    local pet = HeldOf(wep)
    if not pet or CurTime() < pet:GetLiftT() then return end -- (still the real cat on the floor)
    local h = Held(pet)
    if not h then return end
    -- (the C menu's hover outline draws the player again: only the copy again, as she is, no hearts)
    if halo.RenderedEntity() == ply then
        if IsValid(h.mdl) then DrawCopy(pet, h) end
        return
    end
    DrawHeldTP(ply, pet, wep, h)
end)

-- (while she trots, gets ready + jumps she's away from her carrier: drawn even when they aren't, e.g. behind you.
-- And when the carry weapon goes away (switched, the pick up cut short) the real cat is hidden until the server's put
-- down arrives: her copy stays as it was till then, never a frame without her)
hook.Add("PostDrawTranslucentRenderables", "DoudouPetHeldAway", function(depth, sky)
    if depth or sky or render.GetRenderTarget() then return end
    local lp = LocalPlayer()
    for _, pet in ipairs(ents.FindByClass("doudou_pet")) do
        local ply = pet.GetCarrier and pet:GetCarrier()
        local h = pet.DPHeld
        -- (the hand-over frame with her carrier not drawn (off screen): nothing had made the copy yet (the Think below
        -- only looks every 0.3 s) while the real cat already hides = a frame without her (2026-10-07, picked up off
        -- the post, seen from the side). Made here then)
        if not h and IsValid(ply) and CurTime() >= pet:GetLiftT() then
            local w = ply:GetActiveWeapon()
            if IsValid(w) and w:GetClass() == CLASS and HeldOf(w) == pet then
                h = Held(pet)
                DP.CarryDbg.madeAway = (DP.CarryDbg.madeAway or 0) + 1
            end
        end
        if IsValid(ply) and h and h.tpView ~= viewSerial and CurTime() >= pet:GetLiftT() and IsValid(h.mdl) then
            local wep = ply:GetActiveWeapon()
            if IsValid(wep) and wep:GetClass() == CLASS and HeldOf(wep) == pet then
                if not (ply == lp and not lp:ShouldDrawLocalPlayer()) then DrawHeldTP(ply, pet, wep, h) end
            elseif h.fpFrame ~= FrameNumber() and h.poseFrame and FrameNumber() - h.poseFrame < 30 then
                DrawCopy(pet, h)
                h.holdFrame = FrameNumber()
            end
        end
    end
end)

-- ============================================================
-- install the bone callbacks (again after a full update: those are engine side and get lost, a Lua flag isn't enough)
-- ============================================================
local function HasCB(ent, fn)
    local cbs = ent.GetCallbacks and ent:GetCallbacks("BuildBonePositions")
    if not cbs then return ent.DPCarryCB ~= nil end
    for _, cb in pairs(cbs) do
        if cb == fn or (istable(cb) and cb.Function == fn) then return true end
    end
    return false
end

-- (called by weapon_doudou_carry's PreDrawViewModel every frame: the arms are posed from the very first frame, a
-- frame of the plain fists pose showed right after picking her up when this waited for the Think below)
function DP.CarryVMReady(vm)
    if not IsValid(vm) then return end
    if not HasCB(vm, VMBones) then vm.DPCarryCB = vm:AddCallback("BuildBonePositions", VMBones) end
    R.Info(vm)
    local wep = LocalPlayer():GetActiveWeapon()
    local pet = HeldOf(wep)
    if pet then Held(pet) end
end

local nextInstall = 0
hook.Add("Think", "DoudouPetCarryRig", function()
    local rt = RealTime()
    if rt < nextInstall then return end
    nextInstall = rt + 0.3
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local vm = lp:GetViewModel(0)
    local wep = lp:GetActiveWeapon()
    if IsValid(vm) and IsValid(wep) and wep:GetClass() == CLASS then
        if not HasCB(vm, VMBones) then vm.DPCarryCB = vm:AddCallback("BuildBonePositions", VMBones) end
        R.Info(vm)
    end
    for _, ply in ipairs(player.GetAll()) do
        local w = ply:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == CLASS then
            if not HasCB(ply, PlyBones) then ply.DPCarryCB = ply:AddCallback("BuildBonePositions", PlyBones) end
            R.Info(ply)
            local pet = HeldOf(w)
            if pet then Held(pet) end -- (makes the copy out here, not inside a bone setup)
        end
    end
end)

