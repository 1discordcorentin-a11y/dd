-- oink.industries
-- lua source: lua/doudou_pet/cl_car.lua
-- Doudou Pet: her riding along in the car (client). The real cat is hidden while she's in a vehicle (cl_init.lua);
-- a copy sits in her spot, drawn from the car's own draw-time position every frame (no jitter, like hat mode).
-- She jumps in like a real cat (gets ready on the floor, jumps, lands, lies down: JumpIn below), looks ahead at the
-- road, glances at her driver now and then, blinks, wears her coat + hat. Getting out: she jumps down to where the
-- real cat waits hidden (JumpOut), then the real one shows. (the old quick hop in / out is left for a car driving off)
local DP = DoudouPet
local ENTER_T, EXIT_T = 0.45, 0.4

-- two copies of her model: st.jm = the jump copy (always her idle animation + the summed pose), st.sm = the seat copy
-- (her loaf / sit animation). With one model switching animation at every swap Gmod blended the last animation out
-- over ~0.2 s: right after lying down she popped ~4 u up + lay down again (the "bobs up on the lap" bug) and as she got
-- up she sank into the lap. Each copy keeps its own animation now, so a swap is just drawing the other one.
-- st.mdl = the copy drawn now. (DP.CarOneModel = true, tests only: the old way, one model for both)
local function NewCopy(pet)
    local m = ClientsideModel(pet:GetModel(), RENDERGROUP_OPAQUE)
    if IsValid(m) then m:SetNoDraw(true) end
    return m
end
local function State(pet)
    local st = pet.DPCarSt
    if not st then
        st = { yaw = 0, pitch = 0, nextBlink = CurTime() + 2, blinkUntil = 0 }
        pet.DPCarSt = st
    end
    local name = pet:GetModel()
    if not IsValid(st.jm) or not IsValid(st.sm) or st.jm:GetModel() ~= name or st.sm:GetModel() ~= name then
        for _, m in ipairs({ st.jm, st.sm, st.mdl }) do
            if IsValid(m) then m:Remove() end
        end
        st.jm, st.sm = NewCopy(pet), NewCopy(pet)
        st.mdl = st.sm
        if not (IsValid(st.jm) and IsValid(st.sm)) then return nil end
        st.head, st.earL, st.earR, st.tail3, st.bones, st.jumpPosed, st.scale = nil, nil, nil, nil, nil, nil, nil
    end
    return st
end
local function SeatModel(st) return DP.CarOneModel and st.jm or st.sm end

local function Ease(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end

-- on a lap: her spot comes from her owner's own legs as drawn (thigh + knee bones), so she lies ON the thighs in any
-- seat or chair, not inside the legs or the chair. returns pos, ang or nil
DP.LapUp = DP.LapUp or 3.2 -- (top of a thigh above the bone line)
-- (getPos: optional bone -> world position reader; inside the player's own bone setup the matrices are read directly)
local function BonePos(ply, b)
    local m = ply:GetBoneMatrix(b)
    return m and m:GetTranslation() or ply:GetBonePosition(b)
end
-- the lap from the seat alone (no bones): the sitting player's origin is the seat spot, the lap is 10.5 ahead + 4.1
-- up of it (measured in game from the legs in every sandbox chair + seat; the pod stands you up, ~25 lower there)
local function SeatLap(ply, car)
    -- (HL2 vehicles + every sandbox chair / seat: the seat faces the vehicle's own +y)
    local fwd = car:LocalToWorld(Vector(0, 1, 0)) - car:GetPos()
    fwd.z = 0
    if fwd:LengthSqr() < 0.01 then fwd = car:GetForward() fwd.z = 0 end
    fwd:Normalize()
    local s = ply:GetModelScale() or 1
    return ply:GetPos() + fwd * (10.5 * s) + Vector(0, 0, 4.1 * s), Angle(0, fwd:Angle().y, 0)
end
DP.SeatLap = SeatLap

-- (the owner's bones are only built when their model is drawn: in your own first person view they never are, so
-- their matrices are old ones from wherever you last were drawn. Built here then, once a frame: the bone callback
-- below marks every real build)
local function FreshBones(ply)
    if ply.DPBonesFrame == FrameNumber() then return end
    ply.DPBonesFrame = FrameNumber()
    ply:InvalidateBoneCache()
    ply.DPFreshing = true -- (the petting arms aren't posed on this undrawn body: LapPlyBones)
    ply:SetupBones()
    ply.DPFreshing = nil
end

local function LapSpot(pet, car, getPos)
    local ply = pet:GetOwnerPlayer()
    if not IsValid(ply) or ply:GetVehicle() ~= car then return nil end
    local tL, tR = ply:LookupBone("ValveBiped.Bip01_L_Thigh"), ply:LookupBone("ValveBiped.Bip01_R_Thigh")
    local kL, kR = ply:LookupBone("ValveBiped.Bip01_L_Calf"), ply:LookupBone("ValveBiped.Bip01_R_Calf")
    if not (tL and tR and kL and kR) then return SeatLap(ply, car) end
    if not getPos then
        FreshBones(ply)
        getPos = function(b) return BonePos(ply, b) end
    end
    local hl, hr, nl, nr = getPos(tL), getPos(tR), getPos(kL), getPos(kR)
    if not (hl and hr and nl and nr) then return nil end
    local hip, knee = (hl + hr) * 0.5, (nl + nr) * 0.5
    local along = knee - hip
    along.z = 0
    if along:LengthSqr() < 4 then return nil end
    -- 55% of the way from the hips to the knees, on top of the thighs
    local p = LerpVector(0.55, hip, knee)
    local top = math.max(LerpVector(0.55, hl, nl).z, LerpVector(0.55, hr, nr).z) + DP.LapUp * (ply:GetModelScale() or 1)
    local spot = Vector(p.x, p.y, top)
    -- (still never right, e.g. bones that couldn't be built: far from the seat = the seat's own lap spot)
    local sp, sa = SeatLap(ply, car)
    if spot:DistToSqr(sp) > 40 * 40 then return sp, sa end
    return spot, Angle(0, along:Angle().y, 0)
end
DP.LapSpot = LapSpot

-- the seat right now (world), from the car's own drawn position (a lap: from her owner's legs)
local function Seat(pet, car)
    if pet:GetCarPose() == 1 then
        local p, a = LapSpot(pet, car)
        if p then return p, a end
    end
    local pos = car:LocalToWorld(pet:GetCarPos())
    local ang = car:LocalToWorldAngles(Angle(0, pet:GetCarYaw(), 0))
    return pos, ang
end

-- ============================================================
-- getting in + out like a real cat (2026-10-04). The server (init.lua Task_tocar / JoinCar / LeaveCar) walks her to
-- her spot and says when the jump starts (CarJumpT, from CarJumpFrom facing CarJumpYaw) / when the jump down starts
-- (CarOutT, to CarOutTo facing CarOutYaw); every client draws the same jump from those:
--  in:  she gets ready on the floor (turns to her spot, crouches, a short butt wiggle, holds still), pushes off with
--       her hind legs + flies on a gravity arc (the same jump as picking her up, cl_carry.lua), twisting round in the
--       air; a lap: lands across it, turns round to face ahead and lies down; a car: through its door opening (the
--       server checked the way against the car's drawn model: the Jeep's bars), twisting as far as there's room, maybe
--       a few steps inside to her spot, turns round to face ahead, lies down. The timeline + arcs: sh_config.lua
--       DP.CarInPlan / CarOutPlan, the same on the server. She jumps at her real size and only tucks in to her size
--       there (CarScale) as she lies down.
--  out: up from lying down + turned to her way out, maybe a few steps, a little push + a hop down to her landing spot,
--       the legs take the landing, then the real cat (hidden till then) shows right there. Off a lap she springs off
--       at once (the lap is gone as her owner stands up).
-- ============================================================
local JK -- (DP.JumpKit from cl_carry.lua: the pose pieces + the arc helpers)
local G = DP.JUMP_G or 640
local HEAD_REST = Vector(10.8, 0, 15.0)

local function Smooth(t) t = math.Clamp(t, 0, 1) return t * t * t * (t * (t * 6 - 15) + 10) end
local function YawTo(a, b) return math.deg(math.atan2(b.y - a.y, b.x - a.x)) end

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

-- sitting (gen.py sit): for car spots she sits in (pose 0)
local function PoseSit(w, c)
    if w <= 0.001 then return end
    local A, P = JK.A, JK.P
    P("root", w, -1.0, 0, -2.2) A("root", w, -26, 0, 0)
    P("head", w, 0.3, 0, 0.3) A("head", w, 24, 0, 0)
    for _, n in ipairs({ "fl", "fr" }) do
        A("leg_" .. n, w, 26, 0, 0)
        P("foot_" .. n, w, 0, 0, -1.1) A("foot_" .. n, w, -4, 0, 0)
    end
    for _, n in ipairs({ "bl", "br" }) do
        P("leg_" .. n, w, 0.5, 0, 0.8) A("leg_" .. n, w, -75, 0, 0)
        P("foot_" .. n, w, 0.3, 0, 0.5) A("foot_" .. n, w, 40, 0, 0)
    end
    local t1, t2, t3 = IdleTail(c)
    A("tail1", w, -15, 80 - t1, 0)
    A("tail2", w, -25, 64.76 - t2, 0)
    A("tail3", w, -40, 40 - t3, 0)
end

-- (the jump copy's pose pieces back to nothing: the seat copy only moves her head, ears, tail tip + legs)
local function ClearManips(st)
    if not st.jumpPosed then return end
    st.jumpPosed = nil
    for _, name in ipairs(JK.Bones) do
        local b = BoneOf(st, name)
        if b then
            st.jm:ManipulateBoneAngles(b, angle_zero)
            st.jm:ManipulateBonePosition(b, vector_origin)
        end
    end
end

-- her head toward `look` (smoothed fast: it stays on target while her body moves under it), into the pose sums
local function HeadLook(st, o, a, scale, look, k)
    if not look then return end
    local lp = WorldToLocal(look, angle_zero, o, a) / math.max(scale, 0.1) - HEAD_REST
    local yaw = math.Clamp(math.deg(math.atan2(lp.y, lp.x)), -80, 80)
    local pitch = math.Clamp(-math.deg(math.atan2(lp.z, math.sqrt(lp.x * lp.x + lp.y * lp.y))), -50, 45)
    st.yaw = Lerp(k, st.yaw, yaw)
    st.pitch = Lerp(k, st.pitch, pitch)
end

-- her legs' tops kept inside her body (DP.LegFix, cl_scratcher.lua) on the jump copy + the seat copy (the same per-copy
-- answers: the same legs where one hands over to the other). Right after a model changes animation the engine fades
-- the last one out (~0.2 s): then her legs are read back off the bones (LEGS_BLEND_T, mdl.dpSeqT = when it changed)
local LEGS_BLEND_T = 0.35
local function LegsBlending(mdl) return RealTime() - (mdl.dpSeqT or -99) < LEGS_BLEND_T end
-- (a copy's size, kept per model)
local function ScaleTo(mdl, scale)
    if math.abs((mdl.dpScale or 0) - scale) > 0.0005 then
        mdl.dpScale = scale
        mdl:SetModelScale(scale, 0)
    end
end

-- the jump copy drawn: idle sequence (her cycle carried on from the real cat's), the summed pose, her coat + hat
local function DrawJumpCopy(pet, st, o, a, scale, cyc)
    local mdl = st.jm
    st.mdl = mdl
    local seq = mdl:LookupSequence("idle")
    if seq and seq >= 0 and mdl:GetSequence() ~= seq then
        mdl:ResetSequence(seq)
        mdl.dpSeqT = RealTime()
    end
    mdl:SetCycle(cyc)
    ScaleTo(mdl, scale)
    mdl:SetPos(o)
    mdl:SetAngles(a)
    local now = CurTime()
    if now > st.nextBlink then
        st.blinkUntil = now + 0.13
        st.nextBlink = now + math.Rand(2.2, 6)
    end
    DP.SetCoatSkin(mdl, DP.CoatOf(pet), now < st.blinkUntil)
    JK.A("head", 1, st.pitch, st.yaw, 0)
    if DP.LegFix then
        local anim = DP.LegFix.AnimLegs and not DP.LegFixOff and LegsBlending(mdl)
            and DP.LegFix.AnimLegs(mdl, function(n) return BoneOf(st, n) end) or nil
        DP.LegFix.KeepOn(st, 1, anim)
    end
    JK.Apply(mdl, function(n) return BoneOf(st, n) end)
    st.jumpPosed = true
    mdl:InvalidateBoneCache()
    mdl:SetupBones()
    mdl:DrawModel()
    local hat = DP.HatOf(pet)
    if hat > 1 and DP.DrawHat then DP.DrawHat(mdl, hat) end
end

-- the jump in. returns the drawn spot, angles, size + the phase name, or nil once she's settled (the seat copy then)
local function JumpIn(pet, st, car, now, seatPos, seatAng, seatScale, pose)
    local jt = pet:GetCarJumpT()
    if jt <= 0 then return nil end
    local t = now - jt
    local lap = pose == 1
    local jp = st.jp
    if not jp or jp.key ~= jt then
        -- (the plan, the same as the server's: sh_config.lua DP.CarInPlan; where her feet land inside the car if not
        -- on her spot (she walks there), her facing as she lands + the way she turns round, both from the server)
        local inL = pet:GetCarJumpIn()
        local hasIn = not lap and inL:LengthSqr() > 0.01
        local p = DP.CarInPlan(pet:GetCarJumpFrom(), pet:GetCarJumpYaw(), hasIn and car:LocalToWorld(inL) or seatPos, seatPos, seatAng.y,
            lap, pet:GetCarJumpTop(), pet:GetCarJumpLandYaw(), pet:GetCarJumpTurn())
        if not p then return nil end
        jp = p
        jp.key, jp.cyc0, jp.cycT, jp.inL = jt, 0, now, hasIn and inL or nil
        -- (the copy takes over from the real cat right where she stands: her idle + her head look carry on)
        if pet:GetSequenceName(pet:GetSequence()) == "idle" then jp.cyc0 = pet:GetCycle() end
        st.yaw = (pet.lookYaw or 0) * (pet.lookW or 0)
        st.pitch = (pet.lookPitch or 0) * (pet.lookW or 0)
        jp.launch = Angle(p.launchPitch, p.faceYaw, 0)
        st.jp = jp
    end
    if t >= jp.total then return nil end
    -- (the car / her owner's legs can move under her: her spots now)
    local landNow = jp.inL and car:LocalToWorld(jp.inL) or seatPos
    local E = landNow + Vector(0, 0, DP.CAR_ROOT_Z)
    local seatYaw = seatAng.y
    local F = jp.F
    local cyc = (jp.cyc0 + (now - jp.cycT) / 2.4) % 1
    JK.Clear()
    local o, a, scale, phase = jp.from, Angle(0, jp.yaw0, 0), 1, "prep"
    local look = seatPos + Vector(0, 0, 4)
    local owner = pet:GetOwnerPlayer()
    local k = math.min(1, FrameTime() * 14)
    local lieW, br = 0, math.sin(math.pi * 2 * ((now / 2) % 1))
    local PREP = DP.CAR_PREP
    if t < PREP then
        -- getting ready: turns to her spot, crouches, a short butt wiggle, holds still with her weight back
        local yaw = jp.yaw0 + math.AngleDifference(jp.faceYaw, jp.yaw0) * Smooth(t / 0.18)
        a = Angle(0, yaw, 0)
        local s = 0
        if t > 0.14 and t < 0.38 then
            local x = (t - 0.14) / 0.24
            s = math.sin(x * math.pi * 3) * math.min(1, math.sin(x * math.pi) * 2.2)
        end
        JK.Crouch(Smooth(t / 0.16), s, Smooth((t - 0.4) / 0.12), now)
    elseif t < PREP + F then
        -- the jump: her body's middle on the arc (+ whatever her spot moved since), body along the way she flies,
        -- twisting round in the air as far as there's room, legs reaching then coming down to land
        phase = "flight"
        local tf = t - PREP
        local com = DP.JumpArcAt(jp.S0, jp.v0, G, DP.CAR_PUSH_UP, tf) + (E - jp.E) * Smooth(tf / F)
        if tf < DP.CAR_PUSH_UP then
            a = JK.LerpAng(Smooth(tf / DP.CAR_PUSH_UP), Angle(0, jp.faceYaw, 0), jp.launch)
        else
            local u = (tf - DP.CAR_PUSH_UP) / (F - DP.CAR_PUSH_UP)
            local pitch = jp.launch.p * (1 - Smooth(u / 0.75))
            local yaw = jp.faceYaw + math.AngleDifference(jp.landYaw, jp.faceYaw) * Smooth(u)
            a = Angle(pitch, yaw, 0)
        end
        local c = 1 - Smooth(tf / (DP.CAR_PUSH_UP * 1.4))
        JK.Crouch(c, 0, c, now)
        local fw = Smooth(tf / (DP.CAR_PUSH_UP * 1.6)) * (1 - Smooth((tf - F * 0.55) / (F * 0.4)))
        JK.Flight(fw, -35 * (1 - Smooth(tf / 0.22)), now, math.Clamp(-a.p, 0, 89))
        o = com - JK.ToWorldDir(JK.RootLocal(c), a)
        if owner then look = LerpVector(Smooth(tf / F), look, owner:EyePos()) end
    else
        local tl = t - PREP - F
        local LAND, tW, tT = DP.CAR_LAND, jp.tWalk, jp.tTurn
        o = seatPos
        if tl < LAND then
            -- landed: the legs take it
            phase = "land"
            o = landNow
            a = Angle(0, jp.landYaw, 0)
            JK.Crouch(math.sin(math.pi * tl / LAND) * 0.5, 0, 0, now)
        elseif tl < LAND + tW then
            -- (landed next to her spot inside the car) a few steps there
            phase = "walk"
            local u = (tl - LAND) / tW
            local e = Smooth(u)
            o = LerpVector(e, landNow, seatPos)
            local wy = YawTo(landNow, seatPos)
            a = Angle(0, jp.landYaw + math.AngleDifference(wy, jp.landYaw) * Smooth(u / 0.35), 0)
            JK.Trot(0.6 * math.sin(math.pi * math.min(1, u * 1.15)), jp.walk * e / 24)
        elseif tl < LAND + tW + tT then
            -- turning round on her spot to face ahead, small steps (a car: the way the server found room for)
            phase = "turn"
            local u = (tl - LAND - tW) / tT
            local from = jp.inL and YawTo(landNow, seatPos) or jp.landYaw
            local d = math.AngleDifference(seatYaw, from)
            if math.abs(jp.turn) > 150 and d * jp.turn < 0 then d = d + (jp.turn > 0 and 360 or -360) end
            a = Angle(0, from + d * Smooth(u), 0)
            JK.Trot(math.sin(math.pi * u) * 0.55, u * (0.8 + math.abs(d) / 110))
            -- (her neck stretches up a little as she comes round, looking up at her owner: in a tight footwell her
            -- head goes over things, not through them)
            local lift = math.sin(math.pi * u)
            JK.P("neck", lift, 0, 0, 2.4)
            JK.A("neck", lift, -12, 0, 0)
        else
            -- lying down: curls into her loaf, tucks in to her size there
            phase = "lie"
            local u = (tl - LAND - tW - tT) / DP.CAR_LIE
            a = seatAng
            lieW = Smooth(u)
            scale = Lerp(lieW, 1, seatScale)
            if pose == 0 then PoseSit(lieW, cyc) else PoseLoaf(lieW, br, cyc) end
        end
        if owner then look = owner:EyePos() end
        if phase == "lie" then look = LerpVector(lieW, look, seatPos + seatAng:Forward() * 200 + Vector(0, 0, 12 * seatScale)) end
    end
    HeadLook(st, o, a, scale, look, k)
    st.loafW = lieW
    DrawJumpCopy(pet, st, o, a, scale, cyc)
    return o, a, scale, phase
end

-- the jump down. returns the drawn spot, angles, size + phase, or nil once she's down (the real cat then)
local function JumpOut(pet, st, now)
    local ot = pet:GetCarOutT()
    if ot <= 0 then return nil end
    local t = now - ot
    local op = st.op
    if not op or op.key ~= ot then
        -- (from where her copy was last drawn: lying on the lap / in her seat, or mid jump in)
        local d = pet.DPCarDrawn
        local fresh = d and FrameNumber() - d.frame < 30
        local from = fresh and d.pos or pet:GetPos()
        local fromAng = fresh and d.ang or pet:GetAngles()
        local pose = IsValid(pet.DPLastCar) and pet:GetCarPose() or 1
        local via = pet:GetCarOutVia()
        -- (the plan, the same as the server's: sh_config.lua DP.CarOutPlan. A lap is gone the moment her owner stands
        -- up: she springs off at once, getting up as she goes. In a car her seat stays: she gets up + turns first)
        local p = DP.CarOutPlan(from, fromAng.y, via:LengthSqr() > 0.01 and via or nil, pet:GetCarOutTo(), pet:GetCarOutYaw(), pose == 1,
            pet:GetCarOutTop(), pet:GetCarOutTurn())
        op = p
        op.key, op.ang, op.pose = ot, fromAng, pose
        op.scale = fresh and d.scale or 1
        op.lie = fresh and (st.loafW or 1) or 0
        op.cyc0, op.cycT = 0, now
        st.op = op
    end
    if t >= op.total or not op.v0 then return nil end
    local to, toYaw = op.to, op.toYaw
    local cyc = (op.cyc0 + (now - op.cycT) / 2.4) % 1
    local br = math.sin(math.pi * 2 * ((now / 2) % 1))
    JK.Clear()
    local o, a, phase
    local scale = 1 -- (her real size once she's up: walking + turning inside the car too)
    local k = math.min(1, FrameTime() * 14)
    local tS, tW, tT = op.stand, op.tWalk, op.tTurn
    local tHop = tS + tW + tT
    if t < tS then
        -- (a car) up from lying down, turned to where she goes (the way the server found room for), back to her real
        -- size, crouched to push when she jumps from here
        phase = "out_stand"
        local u = Smooth(t / tS)
        o = op.from
        local target = op.walkYaw or op.hopYaw
        local dd = math.AngleDifference(target, op.ang.y)
        if math.abs(op.standTurn) > 150 and dd * op.standTurn < 0 then dd = dd + (op.standTurn > 0 and 360 or -360) end
        a = Angle(0, op.ang.y + dd * u, 0)
        scale = Lerp(u, op.scale, 1)
        local lw = op.lie * (1 - Smooth(t / (tS * 0.7)))
        if op.pose == 0 then PoseSit(lw, cyc) else PoseLoaf(lw, br, cyc) end
        if math.abs(dd) > 20 then JK.Trot(math.sin(math.pi * u) * 0.45 * (1 - lw), u * (0.6 + math.abs(dd) / 120)) end
        if not op.via then JK.Crouch(0.6 * Smooth((t - tS * 0.4) / (tS * 0.6)), 0, 0, now) end
    elseif t < tS + tW then
        -- a few steps inside the car to where she jumps out
        phase = "out_walk"
        local u = (t - tS) / tW
        local e = Smooth(u)
        o = LerpVector(e, op.from, op.via)
        a = Angle(0, op.walkYaw, 0)
        JK.Trot(0.6 * math.sin(math.pi * math.min(1, u * 1.15)), op.walk * e / 24)
    elseif t < tHop then
        -- there: turned to the jump, crouched to push
        phase = "out_turn"
        local u = (t - tS - tW) / tT
        o = op.via
        a = Angle(0, op.walkYaw + math.AngleDifference(op.hopYaw, op.walkYaw) * Smooth(u), 0)
        JK.Trot(math.sin(math.pi * u) * 0.4, u)
        JK.Crouch(0.6 * Smooth((u - 0.4) / 0.6), 0, 0, now)
    elseif t < tHop + op.F then
        -- the jump down: push, the arc, legs reaching down for the floor (off a lap: getting up on the way)
        phase = "out_flight"
        local tf = t - tHop
        local com = DP.JumpArcAt(op.S0, op.v0, G, DP.CAR_PUSH_DOWN, tf)
        local u = tf / op.F
        local yawFrom = op.lap and op.ang.y or op.hopYaw
        a = Angle(-12 * math.sin(math.pi * u), yawFrom + math.AngleDifference(toYaw, yawFrom) * Smooth(u), 0)
        local c = 0.6 * (1 - Smooth(tf / (DP.CAR_PUSH_DOWN * 1.4)))
        scale = 1
        if op.lap then
            local up = Smooth(tf / 0.14)
            c = c * up
            scale = Lerp(up, op.scale, 1)
            local lw = op.lie * (1 - up)
            if op.pose == 0 then PoseSit(lw, cyc) else PoseLoaf(lw, br, cyc) end
        end
        JK.Crouch(c, 0, 0, now)
        JK.Flight(0.6 * math.sin(math.pi * math.min(1, u * 1.2)), 0, now, math.Clamp(-a.p, 0, 89))
        o = com - JK.ToWorldDir(JK.RootLocal(c), a)
    else
        -- landed: the legs take it, then she stands there, right where the real cat is (it shows next)
        phase = "out_land"
        local tl = t - tHop - op.F
        local u = Smooth(tl / (DP.CAR_OUT_LAND * 0.8))
        o = LerpVector(u, to, pet:GetPos())
        a = Angle(0, toYaw, 0)
        scale = 1
        JK.Crouch(math.sin(math.pi * math.min(1, tl / (DP.CAR_OUT_LAND * 0.8))) * 0.5, 0, 0, now)
        -- (her idle cycle ends on the real cat's: no jump in her breathing / tail when it shows)
        if pet:GetSequenceName(pet:GetSequence()) == "idle" then cyc = pet:GetCycle() end
    end
    local owner = pet:GetOwnerPlayer()
    HeadLook(st, o, a, scale, owner and owner:EyePos() or (to + Vector(0, 0, 12)), k)
    st.loafW = 0
    DrawJumpCopy(pet, st, o, a, scale, cyc)
    return o, a, scale, phase
end

-- is the copy being shown for this cat right now? (cl_init hides the real one then)
function DP.CarCopyShown(pet)
    local car = pet.GetCar and pet:GetCar()
    if IsValid(car) then return true end
    local ot = pet.GetCarOutT and pet:GetCarOutT() or 0
    if ot > 0 then
        local op = pet.DPCarSt and pet.DPCarSt.op
        local len = (op and op.key == ot and op.total) or 0.9
        if CurTime() < ot + len then return true end
    end
    return (pet.DPCarExitUntil or 0) > CurTime()
end

-- watch every cat for getting in / out (the arcs start from where she was)
local list, nextScan = {}, 0
local function Cats()
    if CurTime() > nextScan then
        nextScan = CurTime() + 0.2
        list = ents.FindByClass("doudou_pet")
    end
    return list
end

local function Track(pet)
    local car = pet:GetCar()
    local inCar = IsValid(car)
    if inCar ~= (pet.DPWasInCar or false) then
        pet.DPWasInCar = inCar
        if inCar then
            pet.DPCarEnterT = CurTime()
            pet.DPCarEnterFrom = pet.DPLastDrawPos or pet:GetPos()
            pet.DPCarEnterAng = pet.DPLastDrawAng or pet:GetAngles()
            pet.DPLastCar = car
        else
            -- out: the real jump down (JumpOut), or the old quick hop from the seat to the real cat's new spot
            local ot = pet:GetCarOutT()
            if not (ot > 0 and CurTime() - ot < 1.5) then
                pet.DPCarExitUntil = CurTime() + EXIT_T
                pet.DPCarExitT = CurTime()
                pet.DPCarExitFrom = pet.DPCarSeatPos
                pet.DPCarExitAng = pet.DPCarSeatAng
            end
        end
    end
end

-- is her owner stroking her on their lap right now? (the owner's own key shows right away, others get it networked;
-- not while she's still jumping up + settling down)
local lapLocal = false
local function Settled(pet) return pet.DPCarSettled ~= false end
local function LapPetted(pet)
    if not Settled(pet) then return false end
    if pet:GetLapPet() then return true end
    return lapLocal and pet:GetOwnerPlayer() == LocalPlayer() and pet:GetCarPose() == 1
end
DP.LapPetted = LapPetted

-- the seat copy's legs: her loaf / sit's own legs with their tops kept inside her body (DP.LegFix, cl_scratcher.lua:
-- the same answers as the jump copy's that just lay down, so she lies down + gets up with no jump in her legs; right
-- after the seat copy changed animation (sit <-> loaf): from her legs as really set up). DP.LegFixOff (tests) = the
-- animation's own legs
local SEAT_LEGS = { "fl", "fr", "bl", "br" }
local function SeatLegs(st, seqName)
    local mdl = st.mdl
    local f = false
    if DP.LegFix and DP.LegFix.SeqOn and not DP.LegFixOff then
        local anim = DP.LegFix.AnimLegs and LegsBlending(mdl) and DP.LegFix.AnimLegs(mdl, function(n) return BoneOf(st, n) end) or nil
        f = DP.LegFix.SeqOn(st, seqName, anim)
    end
    for _, leg in ipairs(SEAT_LEGS) do
        local b, fb = BoneOf(st, "leg_" .. leg), BoneOf(st, "foot_" .. leg)
        if b then
            mdl:ManipulateBonePosition(b, f and f[leg][1] or vector_origin)
            mdl:ManipulateBoneAngles(b, f and f[leg][2] or angle_zero)
        end
        if fb then mdl:ManipulateBoneAngles(fb, f and f[leg][3] or angle_zero) end
    end
end

local function DrawCopy(pet, st, pos, ang, scale, pose, lookPos)
    local mdl = SeatModel(st)
    st.mdl = mdl
    local now = CurTime()
    local seqName = (pose == 1 or pose == 2) and "loaf" or "sit"
    local seq = mdl:LookupSequence(seqName)
    if seq and seq >= 0 and mdl:GetSequence() ~= seq then
        mdl:ResetSequence(seq)
        mdl.dpSeqT = RealTime()
    end
    mdl:SetCycle((now / 2) % 1)
    st.scale = scale -- (her size in her seat: the old quick hop out starts from it)
    ScaleTo(mdl, scale)
    mdl:SetPos(pos)
    mdl:SetAngles(ang)
    SeatLegs(st, seqName)
    if now > st.nextBlink then
        st.blinkUntil = now + 0.13
        st.nextBlink = now + math.Rand(2.2, 6)
    end
    -- being stroked: eyes shut (happy squint), head pushes up into the hand, ears ease back
    st.lapK = Lerp(math.min(1, FrameTime() * 5), st.lapK or 0, (pose == 1 and LapPetted(pet)) and 1 or 0)
    local lk = st.lapK
    DP.SetCoatSkin(mdl, DP.CoatOf(pet), now < st.blinkUntil or lk > 0.35)
    -- head: ahead at the road, now and then at her driver
    st.head = st.head or mdl:LookupBone("head") or false
    if st.head and lookPos then
        local lp = WorldToLocal(lookPos, angle_zero, pos, ang) / math.max(scale, 0.1) - Vector(10.8, 0, 13.5)
        local yaw = math.Clamp(math.deg(math.atan2(lp.y, lp.x)), -75, 75)
        local pitch = math.Clamp(-math.deg(math.atan2(lp.z, math.sqrt(lp.x * lp.x + lp.y * lp.y))), -40, 30)
        local k = math.min(1, FrameTime() * 5)
        st.yaw = Lerp(k, st.yaw, yaw * (1 - lk))
        st.pitch = Lerp(k, st.pitch, pitch * (1 - lk))
        local push = math.sin(now * 2.2) * 0.5 + 0.5
        mdl:ManipulateBoneAngles(st.head, Angle(st.pitch - lk * (10 + 8 * push), st.yaw, lk * 7 * math.sin(now * 1.1)))
        st.earL = st.earL or mdl:LookupBone("ear_l") or false
        st.earR = st.earR or mdl:LookupBone("ear_r") or false
        if st.earL then mdl:ManipulateBoneAngles(st.earL, Angle(0, 0, -16 * lk)) end
        if st.earR then mdl:ManipulateBoneAngles(st.earR, Angle(0, 0, 16 * lk)) end
        st.tail3 = st.tail3 or mdl:LookupBone("tail3") or false
        if st.tail3 then mdl:ManipulateBoneAngles(st.tail3, Angle(0, lk * 14 * math.sin(now * 1.4), 0)) end
    end
    mdl:InvalidateBoneCache()
    mdl:SetupBones()
    mdl:DrawModel()
    local hat = DP.HatOf(pet)
    if hat > 1 and DP.DrawHat then DP.DrawHat(mdl, hat) end
end

-- hearts + her bubble over the copy (right over her head: on a lap that's in front of her owner's chest; smaller
-- right in front of her owner's eyes)
local function CopyFX(pet, st, pos, ang, scale, owner)
    local top = pos + ang:Up() * (19 * scale)
    local hb = BoneOf(st, "head")
    local m = hb and st.mdl:GetBoneMatrix(hb)
    if m then top = m:GetTranslation() + ang:Up() * (4 * scale) + ang:Forward() * (2 * scale) end
    local fx = scale
    if owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer() then fx = scale * 0.45 end
    if pet.DrawHearts then pet:DrawHearts(top, fx) end
    if pet.DrawBubble then pet:DrawBubble(top, fx) end
end

hook.Add("PostDrawOpaqueRenderables", "DoudouPetCar", function(depth, sky, sky3d)
    if depth or sky or sky3d then return end
    JK = JK or DP.JumpKit
    local now = CurTime()
    for _, pet in ipairs(Cats()) do
        if IsValid(pet) and pet.GetCar then
            Track(pet)
            local car = pet:GetCar()
            if IsValid(car) then
                local st = State(pet)
                if st and not DP.CarDebugHide then
                    local pos, ang = Seat(pet, car)
                    pet.DPCarSeatPos, pet.DPCarSeatAng = pos, ang
                    local scale = pet:GetCarScale()
                    if scale <= 0 then scale = 0.85 end
                    local owner = pet:GetOwnerPlayer()
                    local jo, ja, js, phase
                    if JK then jo, ja, js, phase = JumpIn(pet, st, car, now, pos, ang, scale, pet:GetCarPose()) end
                    if jo then
                        -- jumping in (getting ready on the floor, in the air, settling down)
                        pet.DPCarSettled = false
                        pos, ang, scale = jo, ja, js
                    else
                        pet.DPCarSettled = true
                        if JK then ClearManips(st) end
                        phase = "seat"
                        -- (the old quick hop in: when she came along without the real jump, e.g. a car driving off)
                        local k = (now - (pet.DPCarEnterT or -10)) / ENTER_T
                        if pet:GetCarJumpT() <= 0 and k < 1 and pet.DPCarEnterFrom then
                            local e = Ease(k)
                            pos = LerpVector(e, pet.DPCarEnterFrom, pos) + Vector(0, 0, math.sin(k * math.pi) * 16)
                            ang = LerpAngle(e, pet.DPCarEnterAng or ang, ang)
                            scale = Lerp(e, 1, scale)
                            phase = "quick"
                        end
                        local look = pos + ang:Forward() * 200 + Vector(0, 0, 12 * scale)
                        if IsValid(owner) and (now * 0.12 + pet:EntIndex() * 0.31) % 1 < 0.22 then look = owner:EyePos() end
                        DrawCopy(pet, st, pos, ang, scale, pet:GetCarPose(), look)
                    end
                    pet.DPCarDrawn = { pos = pos, ang = ang, scale = scale, frame = FrameNumber(), phase = phase }
                    CopyFX(pet, st, pos, ang, scale, owner)
                end
            else
                local ot = pet:GetCarOutT()
                -- (picked up mid jump out: only the copy in someone's arms, cl_carry.lua)
                local carried = IsValid(pet:GetCarrier())
                if not carried and JK and ot > 0 and now < ot + 5 then
                    -- jumping down (off the lap / out of the car)
                    local st = State(pet)
                    if st then
                        local o, a, s, phase = JumpOut(pet, st, now)
                        if o then
                            pet.DPCarDrawn = { pos = o, ang = a, scale = s, frame = FrameNumber(), phase = phase }
                            CopyFX(pet, st, o, a, s, pet:GetOwnerPlayer())
                        end
                    end
                elseif not carried and (pet.DPCarExitUntil or 0) > now and pet.DPCarExitFrom then
                    -- hopping out the old quick way: from the seat down to the real cat's spot
                    local st = State(pet)
                    if st then
                        if JK then ClearManips(st) end
                        local k = (now - pet.DPCarExitT) / EXIT_T
                        local e = Ease(k)
                        local to = pet:GetPos()
                        local pos = LerpVector(e, pet.DPCarExitFrom, to) + Vector(0, 0, math.sin(k * math.pi) * 14)
                        local ang = LerpAngle(e, pet.DPCarExitAng or pet:GetAngles(), pet:GetAngles())
                        DrawCopy(pet, st, pos, ang, Lerp(e, st.scale or 0.85, 1), 0, nil)
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- petting her on your lap (redone 2026-10-06 after a Workshop comment "when you pat doudou your hand moves strange":
-- the old stroking hand stood up like a claw at the end of each stroke + scrubbed back, the other one was buried in her
-- side with a twisted wrist, both arms snapped on + off). Now like a real person stroking a cat lying on their lap:
-- the right hand's palm lies flat on her back + follows its curve from her shoulders to just past her middle, lifts off
-- + goes back over her in a slower arc, comes down again; the left hand rests on her side. Both arms ease in when you
-- start + back when you stop; the stroke starts at the press with the hand coming down onto her shoulders.
-- Third person = the player's own arms, posed by DoudouPet.Rig (R.Grip: a hinge elbow, the wrist never bent past
-- LT.maxBend, the fingers laid on her fur); first person = a pair of arms drawn in the seat with you (vehicles hide the
-- viewmodel), on your body's frame (not the view's) + sliding in from below the screen.
-- The elbow: each frame the spot on its circle (cl_rig R.ElbowCircle) that keeps the wrist straightest + the hand's
-- twist near the arm's own rest twist, clear of her, your belly + your thighs, moving smoothly (tuned offline:
-- _dev/doudou_pet/lapfix/sim.py, measured in game: _dev/doudou_pet/handcheck)
-- ============================================================
local R = DP.Rig
local Norm, Cross, Rot = R.Norm, R.Cross, R.Rot
local abs, sqrt, cos, sin, atan2 = math.abs, math.sqrt, math.cos, math.sin, math.atan2

DP.LapTune = DP.LapTune or {}
local LT = DP.LapTune
LT.cycle = LT.cycle or 2.1        -- seconds per stroke: down onto her, along her back, lift, back over her
LT.fadeIn = LT.fadeIn or 0.4      -- seconds for the arms to come in / go back
LT.fadeOut = LT.fadeOut or 0.42
-- the stroke on her back (her model space, unscaled: x along her toward her head, y her left): the palm's middle goes
-- from x0 (her shoulders, the fingers on the back of her head) to x1 (just past her middle: further back the forearm
-- would have to go through your belly), drifting a little to her right (y0 -> y1). Its fingers point toward her head,
-- turned toward her left (h0 -> h1 degrees): your arm comes from your right side, the hand lies across her back the way
-- it reaches (pointing straight ahead the wrist had to bend ~60 degrees)
LT.x0, LT.x1, LT.y0, LT.y1 = LT.x0 or 4.0, LT.x1 or -4.5, LT.y0 or -0.8, LT.y1 or -2.2
LT.h0, LT.h1 = LT.h0 or 36, LT.h1 or 55
LT.liftTop = LT.liftTop or 4.0    -- (world units: how high over her fur the hand goes back)
LT.press = LT.press or 0.12       -- (world units: the palm sinks into her fur this much while stroking)
-- the left hand resting on her left side: lx along her, la = how far up her side (degrees above level from her middle),
-- lpsi = its fingers' way (0 = straight ahead, - = turned up toward her back)
LT.lx, LT.la, LT.lpsi = LT.lx or -1.6, LT.la or 26, LT.lpsi or -20
LT.maxBend = LT.maxBend or 30
-- the hands (the meshes as for carrying her, cl_carry.lua T.fpPalm / T.tpPalm): palm skin under the hand bone,
-- knuckle pad, fingers laid on her fur joint by joint (contour), the thumb along the hand
LT.fpPalm = LT.fpPalm or { depth = 1.85, pad = 0.6, spread = 0.12, thumb = { 0.85, 0.4, 0.12 }, minCurl = 0.12, thumbRelax = 0.5,
    contour = { offs = { 0.45, 0.36, 0.3 }, lo = { -0.35, -0.1, 0 }, hi = { 0.9, 1.0, 0.9 } },
    thumbT = { up = 0.1, offs = { 0.3, 0.25 }, lo = { -0.3, 0 }, hi = { 1.0, 1.0 } } }
LT.tpPalm = LT.tpPalm or { depth = 1.3, pad = 0.3, spread = 0.08, thumb = { 0.75, 0.55, 0.15 }, minCurl = 0.2, thumbRelax = 0.5,
    contour = { offs = { 0.45, 0.36, 0.3 }, lo = { -0.35, -0.1, 0 }, hi = { 0.9, 1.0, 0.9 } },
    thumbT = { up = 0.1, offs = { 0.3, 0.25 }, lo = { -0.3, 0 }, hi = { 1.0, 1.0 } } }
DP.LapDbg = DP.LapDbg or {}

-- the arms' weight per player (0 = their own animation .. 1 = petting her): eased in at the press, out at the release
-- (posing on while it fades); the stroke clock starts at the press (not mid stroke). Once a frame
local function LapState(ply, on)
    local st = ply.DPLap
    local now = CurTime()
    if not st then
        st = { w = 0, we = 0, t0 = now, last = now, on = false }
        ply.DPLap = st
    end
    local fn = FrameNumber()
    if st.frame == fn then return st end
    st.frame = fn
    local dt = math.Clamp(now - st.last, 0, 0.25)
    st.last = now
    if on and not st.on and st.w < 0.05 then
        st.t0 = now
        st.tp, st.fp, st.fpA, st.fpNeed, st.fpBack = nil, nil, nil, nil, nil -- (elbows searched afresh, the first person frame from your view now)
    end
    st.on = on
    if on then st.w = math.min(1, st.w + dt / LT.fadeIn) else st.w = math.max(0, st.w - dt / LT.fadeOut) end
    st.we = st.w * st.w * (3 - 2 * st.w)
    return st
end

-- her (drawn) transform for a player sitting with her on the lap, while their arms pet her (or ease back): pet, her
-- spot, angles, size + the arms' state, or nil
local function LapCat(ply, getPos)
    local veh = ply:GetVehicle()
    if not IsValid(veh) then return nil end
    for _, pet in ipairs(Cats()) do
        if IsValid(pet) and pet.GetCar and pet:GetCar() == veh and pet:GetOwnerPlayer() == ply and pet:GetCarPose() == 1 then
            local st = LapState(ply, LapPetted(pet))
            if st.w <= 0.001 then return nil end
            local pos, ang = LapSpot(pet, veh, getPos)
            if not pos then pos, ang = Seat(pet, veh) end
            local s = pet:GetCarScale()
            if s <= 0 then s = 0.7 end
            return pet, pos, ang, s, st
        end
    end
end

-- ------------------------------------------------------------
-- her shape on the lap, in the world: cl_carry's body (DP.BodySDF, her model space standing) lowered with her root
-- bone (gen.py loaf: -4.4, breathing) + her head as drawn (an ellipsoid on its bone, as the carry's scritch uses)
-- ------------------------------------------------------------
local HEAD_C, HEAD_R = Vector(-0.57, -0.08, -0.16), Vector(5.14, 6.24, 4.47)
local function HerShape(pet, o, a, s, now)
    local F, Rt, U = a:Forward(), a:Right(), a:Up()
    local sh = { ox = o.x, oy = o.y, oz = o.z, fx = F.x, fy = F.y, fz = F.z, lx = -Rt.x, ly = -Rt.y, lz = -Rt.z,
        ux = U.x, uy = U.y, uz = U.z, s = s }
    -- (the loaf's breath: DrawCopy plays the loaf sequence at cycle (now / 2) % 1)
    sh.dz = -4.4 + 0.12 * sin(math.pi * 2 * ((now / 2) % 1))
    -- (her head as last drawn: the copy's head bone in her own frame, put on her frame now)
    local st = pet.DPCarSt
    local mdl = st and st.mdl
    if IsValid(mdl) then
        local hb = BoneOf(st, "head")
        local m = hb and mdl:GetBoneMatrix(hb)
        if m then
            local lp, la = WorldToLocal(m:GetTranslation(), m:GetAngles(), mdl:GetPos(), mdl:GetAngles())
            local hp, ha = LocalToWorld(lp, la, o, a)
            local hF, hR, hU = ha:Forward(), ha:Right(), ha:Up()
            sh.head = { hp.x, hp.y, hp.z, hF.x, hF.y, hF.z, -hR.x, -hR.y, -hR.z, hU.x, hU.y, hU.z }
        end
    end
    return sh
end
-- her model space (her units) -> world: a spot, a direction
local function HW(sh, x, y, z)
    local s = sh.s
    x, y, z = x * s, y * s, z * s
    return sh.ox + sh.fx * x + sh.lx * y + sh.ux * z, sh.oy + sh.fy * x + sh.ly * y + sh.uy * z, sh.oz + sh.fz * x + sh.lz * y + sh.uz * z
end
local function HD(sh, x, y, z)
    return sh.fx * x + sh.lx * y + sh.ux * z, sh.fy * x + sh.ly * y + sh.uy * z, sh.fz * x + sh.lz * y + sh.uz * z
end
-- signed distance to her fur from a world spot (world units, < 0 = inside her)
local function SDFOf(sh)
    local BodySDF = DP.BodySDF
    local s, inv, dz, hd = sh.s, 1 / sh.s, sh.dz, sh.head
    local hcx, hcy, hcz = HEAD_C.x * s, HEAD_C.y * s, HEAD_C.z * s
    local hrx, hry, hrz = HEAD_R.x * s, HEAD_R.y * s, HEAD_R.z * s
    local ox, oy, oz, fx, fy, fz, lx, ly, lz, ux, uy, uz = sh.ox, sh.oy, sh.oz, sh.fx, sh.fy, sh.fz, sh.lx, sh.ly, sh.lz, sh.ux, sh.uy, sh.uz
    return function(x, y, z)
        local dx, dy, dz2 = x - ox, y - oy, z - oz
        local d = BodySDF((dx * fx + dy * fy + dz2 * fz) * inv, (dx * lx + dy * ly + dz2 * lz) * inv, (dx * ux + dy * uy + dz2 * uz) * inv - dz) * s
        if hd then
            local ex, ey, ez = x - hd[1], y - hd[2], z - hd[3]
            local ax = (ex * hd[4] + ey * hd[5] + ez * hd[6] - hcx) / hrx
            local ay = (ex * hd[7] + ey * hd[8] + ez * hd[9] - hcy) / hry
            local az = (ex * hd[10] + ey * hd[11] + ez * hd[12] - hcz) / hrz
            local k0 = sqrt(ax * ax + ay * ay + az * az)
            local bx, by, bz = ax / hrx, ay / hry, az / hrz
            local k1 = sqrt(bx * bx + by * by + bz * bz)
            local dh = k1 > 1e-9 and k0 * (k0 - 1) / k1 or -hrz
            if dh < d then d = dh end
        end
        return d
    end
end
-- the outward normal of her fur at a spot
local function SNormal(sdf, x, y, z)
    local e = 0.04
    return Norm(sdf(x + e, y, z) - sdf(x - e, y, z), sdf(x, y + e, z) - sdf(x, y - e, z), sdf(x, y, z + e) - sdf(x, y, z - e))
end
-- the top of her fur over (x, y) of her model space (world spot)
local function TopAt(sh, sdf, x, y)
    local lo, hi = 0, 24
    for _ = 1, 18 do
        local m = (lo + hi) * 0.5
        if sdf(HW(sh, x, y, m)) > 0 then hi = m else lo = m end
    end
    return HW(sh, x, y, (lo + hi) * 0.5)
end
-- a spot on her left side: at x along her, a degrees up from level round her middle (world spot)
local function FlankAt(sh, sdf, x, adeg)
    local ca, sa = cos(math.rad(adeg)), sin(math.rad(adeg))
    local rz = 10.8 + sh.dz
    local lo, hi = 0, 14
    for _ = 1, 18 do
        local m = (lo + hi) * 0.5
        if sdf(HW(sh, x, ca * m, rz + sa * m)) > 0 then hi = m else lo = m end
    end
    local m = (lo + hi) * 0.5
    return HW(sh, x, ca * m, rz + sa * m)
end

-- the hand laid flat on her fur (cl_rig R.PalmOn: heel, knuckle pad + both edges of the palm on her)
local PalmOn = R.PalmOn

-- ------------------------------------------------------------
-- the stroke, t seconds after the press: the palm's spot along her back (x, y her units), its lift over her fur (world
-- units), the fingers' turn (h, degrees toward her left) + grab (1 = fingers lying on her .. 0 = relaxed in the air).
-- One cycle: down onto her shoulders, along her back (slow at both ends), lift off (still going back a bit), back over
-- her in an arc (slower than before + higher: no more scrubbing to + fro). Each stroke a little different
-- ------------------------------------------------------------
local PH_DOWN, PH_STROKE, PH_UP = 0.10, 0.52, 0.10 -- (the rest of the cycle: going back over her)
local START_PH = 0.9 -- (a press starts here: the hand in the air over her shoulders, coming down)
local AIR = 0.1 -- (grab in the air: fingers relaxed, not reaching for her fur: half way they curled down like a claw)
local function Stroke(t, seed, back)
    -- (back: the strokes start this much further back on her (her units): first person on a lap too far away to reach
    -- her shoulders, the PHX seat)
    back = back or 0
    local cyc = t / LT.cycle + START_PH
    local k = math.floor(cyc)
    local ph = cyc - k
    local r1 = (sin((k + seed) * 12.9898) * 43758.5453) % 1
    local r2 = (sin((k + seed) * 78.233) * 12543.123) % 1
    local x0, x1 = LT.x0 + (r1 - 0.5) * 0.8 - back, LT.x1 + (r2 - 0.5) * 1.0
    local y0, y1, h0, h1 = LT.y0 + (r2 - 0.5) * 0.5, LT.y1 + (r1 - 0.5) * 0.5, LT.h0, LT.h1
    local xb, xa = x1 - 0.7, x0 + 0.5 -- (where it lifts off / comes down from)
    if ph < PH_DOWN then
        local u = ph / PH_DOWN
        local e = Ease(u)
        return xa + (x0 - xa) * e, y0, 2.0 * (1 - u) * (1 - u) - LT.press * e, h0, AIR + (1 - AIR) * Ease(u * 1.4)
    end
    ph = ph - PH_DOWN
    if ph < PH_STROKE then
        local e = 0.5 - 0.5 * cos(math.pi * ph / PH_STROKE)
        return x0 + (x1 - x0) * e, y0 + (y1 - y0) * e, -LT.press, h0 + (h1 - h0) * e, 1
    end
    ph = ph - PH_STROKE
    if ph < PH_UP then
        local u = ph / PH_UP
        return x1 + (xb - x1) * Ease(u), y1, -LT.press + (1.6 + LT.press) * u * u, h1, 1 - (1 - AIR) * Ease(u)
    end
    local u = (ph - PH_UP) / (1 - PH_DOWN - PH_STROKE - PH_UP)
    local e = Smooth(u)
    -- (highest a bit before half way: up off her back, then gliding down toward her shoulders: toward where the NEXT
    -- stroke comes down (its own little difference), else the hand jumped a bit at every new stroke)
    local n1 = (sin((k + 1 + seed) * 12.9898) * 43758.5453) % 1
    local n2 = (sin((k + 1 + seed) * 78.233) * 12543.123) % 1
    local xn, yn = LT.x0 + (n1 - 0.5) * 0.8 + 0.5 - back, LT.y0 + (n2 - 0.5) * 0.5
    local arc = sin(math.pi * math.min(1, u ^ 0.8))
    return xb + (xn - xb) * e, y1 + (yn - y1) * e, 1.6 + 0.4 * e + (LT.liftTop - 1.8) * arc, h1 + (h0 - h1) * e, AIR
end

-- the front-most spot a stroke can come down on (the most its little difference gives), the wrist for it: the first
-- person arms come down enough for every stroke from the press on (they reached for each new farther one late)
local function FarWrist(sh, sdf, palm, back)
    local px, py, pz = TopAt(sh, sdf, LT.x0 + 0.4 - (back or 0), LT.y0)
    local ha = math.rad(LT.h0)
    local hx, hy, hz = HD(sh, cos(ha), sin(ha), 0)
    local wx, wy, wz = PalmOn(sdf, px, py, pz, hx, hy, hz, "R", palm.depth, palm.pad, -LT.press)
    return wx, wy, wz
end

-- ------------------------------------------------------------
-- the elbow: a spot on its circle (round the shoulder -> wrist line), picked by cost: the wrist's bend (the forearm vs
-- the fingers), the hand's twist vs the forearm away from the skin's own rest twist (all ValveBiped arms: R -90, L +90
-- degrees, cl_rig R.Helpers), going into her / your belly / your thighs, the elbow crossing in front of you or raised
-- up, + moving far from last frame's
-- ------------------------------------------------------------
local TW_BIND = { R = -89.8, L = 90.3 }
local tfA, tfB = { 0, 0, 0 }, { 0, 0, 0 }
-- the hand's twist vs the forearm about the hand's length (degrees; the measure of _dev handcheck analyze.py): forearm
-- along g, its z axis = R.Grip's hinge axis cross(g, u); hand along f, y = the back of the hand (-palm normal)
local function TwistOf(gx, gy, gz, ux, uy, uz, fx, fy, fz, nx, ny, nz)
    local zx, zy, zz = Cross(gx, gy, gz, ux, uy, uz)
    local k = zx * gx + zy * gy + zz * gz
    zx, zy, zz = Norm(zx - gx * k, zy - gy * k, zz - gz * k)
    local yx, yy, yz = Cross(zx, zy, zz, gx, gy, gz)
    local bx, by, bz = -nx, -ny, -nz
    k = bx * fx + by * fy + bz * fz
    bx, by, bz = Norm(bx - fx * k, by - fy * k, bz - fz * k)
    local cx, cy, cz = Cross(fx, fy, fz, bx, by, bz)
    tfA[4], tfA[5], tfA[6], tfA[7], tfA[8], tfA[9], tfA[10], tfA[11], tfA[12] = gx, gy, gz, yx, yy, yz, zx, zy, zz
    tfB[4], tfB[5], tfB[6], tfB[7], tfB[8], tfB[9], tfB[10], tfB[11], tfB[12] = fx, fy, fz, bx, by, bz, cx, cy, cz
    local qx, _, _, qw = R.RelQuat(tfA, tfB)
    local tw = 2 * math.deg(atan2(qx, qw))
    return (tw + 180) % 360 - 180
end

-- what an arm must stay out of: her, your belly + chest, your thighs (capsules { a, a -> b, radius }); returns
-- function(x, y, z, r) = the distance minus the arm's thickness r there
local function EnvOf(sdf, caps)
    return function(x, y, z, r)
        local d = sdf(x, y, z)
        for i = 1, #caps do
            local c = caps[i]
            local dx, dy, dz = c[4], c[5], c[6]
            local t = math.Clamp(((x - c[1]) * dx + (y - c[2]) * dy + (z - c[3]) * dz) / math.max(1e-6, dx * dx + dy * dy + dz * dz), 0, 1)
            local px, py, pz = c[1] + dx * t - x, c[2] + dy * t - y, c[3] + dz * t - z
            local dd = sqrt(px * px + py * py + pz * pz) - c[7]
            if dd < d then d = dd end
        end
        return d - r
    end
end
local function Cap(a, b, r) return { a.x, a.y, a.z, b.x - a.x, b.y - a.y, b.z - a.z, r } end
-- your body round her: torso (belly + chest) + thighs, from your own bones (pos(b) -> world spot of a bone or nil)
local function BodyCaps(ply, pos)
    local caps = {}
    local sc = ply:GetModelScale() or 1
    local function P(n) local b = ply:LookupBone("ValveBiped.Bip01_" .. n) return b and pos(b) end
    local sp, s4 = P("Spine"), P("Spine4")
    if sp and s4 then caps[#caps + 1] = Cap(sp, s4 + (sp - s4):GetNormalized() * (1.1 * sc), 4.75 * sc) end
    for _, sd in ipairs({ "L", "R" }) do
        local th, ca = P(sd .. "_Thigh"), P(sd .. "_Calf")
        if th and ca then caps[#caps + 1] = Cap(th, ca, 3.2 * sc) end
    end
    return caps
end

-- one arm's cost with the elbow at E
local function ArmCost(side, sx, sy, sz, wx, wy, wz, fx, fy, fz, nx, ny, nz, ex, ey, ez, env, sh, bw)
    local gx, gy, gz = Norm(wx - ex, wy - ey, wz - ez)
    local ux, uy, uz = Norm(ex - sx, ey - sy, ez - sz)
    local bend = math.deg(math.acos(math.Clamp(gx * fx + gy * fy + gz * fz, -1, 1)))
    local dtw = (TwistOf(gx, gy, gz, ux, uy, uz, fx, fy, fz, nx, ny, nz) - TW_BIND[side] + 180) % 360 - 180
    -- (bw: the wrist's weight, less with the hand in the air: there the elbow mustn't fly up to keep it straight)
    local cost = bw * math.max(0, bend - 12) ^ 2 + 0.5 * math.max(0, abs(dtw) - 25) ^ 2
    -- (the upper arm half way + the elbow, the forearm at a third + two thirds, each with its thickness)
    local wst = env(sx + (ex - sx) * 0.5, sy + (ey - sy) * 0.5, sz + (ez - sz) * 0.5, 1.9)
    wst = math.min(wst, env(ex, ey, ez, 1.8))
    wst = math.min(wst, env(ex + (wx - ex) * 0.33, ey + (wy - ey) * 0.33, ez + (wz - ez) * 0.33, 1.6))
    wst = math.min(wst, env(ex + (wx - ex) * 0.66, ey + (wy - ey) * 0.66, ez + (wz - ez) * 0.66, 1.45))
    cost = cost + 40 * math.max(0, 0.3 - wst) ^ 2
    -- (the elbow out on its own side of the shoulder, below it)
    local sgn = (side == "R") and -1 or 1
    local out = sgn * ((ex - sx) * sh.lx + (ey - sy) * sh.ly + (ez - sz) * sh.lz)
    cost = cost + 4 * math.max(0, -out - 0.85) ^ 2
    local up = (ex - sx) * sh.ux + (ey - sy) * sh.uy + (ez - sz) * sh.uz
    cost = cost + 2 * math.max(0, up + 5.1) ^ 2
    return cost, bend, dtw, wst
end

-- the elbow for a hand pose: returns the way it points from the shoulder -> wrist line (world unit vector) + the
-- chosen spot's numbers. prev = last frame's way (kept smooth: a full search now + then, small steps from last frame
-- in between, then at most LT.elbowRate radians a second)
LT.elbowRate = LT.elbowRate or 5
local function FindElbow(side, S, L1, L2, p, env, sh, prev, full)
    local cx, cy, cz, h, ax, ay, az, wx, wy, wz = R.ElbowCircle(S[1], S[2], S[3], L1, L2, p.wx, p.wy, p.wz)
    -- (round the line: b1 = her down made square to it, b2 = line x b1)
    local dx, dy, dz = -sh.ux, -sh.uy, -sh.uz
    local k = dx * ax + dy * ay + dz * az
    local b1x, b1y, b1z = Norm(dx - ax * k, dy - ay * k, dz - az * k)
    local b2x, b2y, b2z = Cross(ax, ay, az, b1x, b1y, b1z)
    local bw = 0.35 + 0.65 * (p.grab or 1)
    local function Cost(phi)
        local c, s = cos(phi), sin(phi)
        local ex, ey, ez = b1x * c + b2x * s, b1y * c + b2y * s, b1z * c + b2z * s
        local cost, bend, dtw, wst = ArmCost(side, S[1], S[2], S[3], wx, wy, wz, p.fx, p.fy, p.fz, p.nx, p.ny, p.nz,
            cx + ex * h, cy + ey * h, cz + ez * h, env, sh, bw)
        if prev then
            local dd = math.acos(math.Clamp(ex * prev[1] + ey * prev[2] + ez * prev[3], -1, 1))
            cost = cost + 30 * dd * dd
        end
        return cost, bend, dtw, wst
    end
    local best, bphi
    local pphi
    if prev then
        -- (last frame's way on this frame's circle)
        pphi = atan2(prev[1] * b2x + prev[2] * b2y + prev[3] * b2z, prev[1] * b1x + prev[2] * b1y + prev[3] * b1z)
        local step = 0.14
        local c0, cm, cp = Cost(pphi), Cost(pphi - step), Cost(pphi + step)
        best, bphi = c0, pphi
        if cm < best then best, bphi = cm, pphi - step end
        if cp < best then best, bphi = cp, pphi + step end
        local den = cm - 2 * c0 + cp
        if den > 1e-6 then
            local off = math.Clamp(0.5 * step * (cm - cp) / den, -step, step)
            local co = Cost(pphi + off)
            if co < best then best, bphi = co, pphi + off end
        end
    end
    if full or not prev then
        local N = 16
        for i = 0, N - 1 do
            local phi = math.pi * 2 * i / N
            local co = Cost(phi)
            if not best or co < best then best, bphi = co, phi end
        end
    end
    -- (at most LT.elbowRate radians a second from last frame's)
    if pphi then
        local d = (bphi - pphi + math.pi) % (math.pi * 2) - math.pi
        local lim = LT.elbowRate * math.max(FrameTime(), 0.005)
        bphi = pphi + math.Clamp(d, -lim, lim)
    end
    local _, bend, dtw, wst = Cost(bphi)
    local c, s = cos(bphi), sin(bphi)
    return { b1x * c + b2x * s, b1y * c + b2y * s, b1z * c + b2z * s }, bend, dtw, wst
end

-- arm lengths + the shoulder of one arm in a bone setup (nil if the arm isn't there)
local function ArmOf(c, a)
    if not (a and a.ok) then return nil end
    local S, E0, H0 = R.Get(c, a.up), R.Get(c, a.fore), R.Get(c, a.hand)
    if not (S and E0 and H0) then return nil end
    local _, _, _, L1 = Norm(E0[1] - S[1], E0[2] - S[2], E0[3] - S[3])
    local _, _, _, L2 = Norm(H0[1] - E0[1], H0[2] - E0[2], H0[3] - E0[3])
    return S, L1, L2
end

-- both hands' pose tables for R.Grip this frame (+ the elbows picked). c/info = the bone setup, sh/sdf/env = her shape,
-- st = the arms' state, palm = LT.fpPalm / tpPalm, off = a world shift of both wrists (first person: sliding in from
-- below), tag = "fp" / "tp" (state + test numbers kept apart)
local function LapPoses(c, info, pet, sh, sdf, env, st, palm, now, off, tag)
    local seed = pet:EntIndex() * 0.37
    local x, y, lift, hd, grab = Stroke(now - st.t0, seed, tag == "fp" and st.fpBack or 0)
    local px, py, pz = TopAt(sh, sdf, x, y)
    local ha = math.rad(hd)
    local hx, hy, hz = HD(sh, cos(ha), sin(ha), 0)
    local wx, wy, wz, fx, fy, fz, nx, ny, nz = PalmOn(sdf, px, py, pz, hx, hy, hz, "R", palm.depth, palm.pad, lift)
    if grab < 0.999 then
        -- (in the air the hand relaxes: the fingers droop a little from the wrist, the palm stays facing her)
        local zx, zy, zz = Cross(fx, fy, fz, -nx, -ny, -nz)
        local droop = -0.14 * (1 - grab)
        fx, fy, fz = Rot(fx, fy, fz, zx, zy, zz, droop)
        nx, ny, nz = Rot(nx, ny, nz, zx, zy, zz, droop)
    end
    local ox, oy, oz = off and off.x or 0, off and off.y or 0, off and off.z or 0
    local pR = { wx = wx + ox, wy = wy + oy, wz = wz + oz, fx = fx, fy = fy, fz = fz, nx = nx, ny = ny, nz = nz,
        hx = -sh.ux, hy = -sh.uy, hz = -sh.uz, maxBend = LT.maxBend, sdf = sdf, grab = grab, relax = 0.35,
        spread = palm.spread, thumb = palm.thumb, minCurl = palm.minCurl, contour = palm.contour, thumbT = palm.thumbT,
        thumbRelax = palm.thumbRelax, elbowW = 1, lift = lift }
    -- left hand: resting on her left side, drifting a hair along it now + then
    local lx = LT.lx + 0.25 * sin(now * 0.7 + seed * 3)
    local qx, qy, qz = FlankAt(sh, sdf, lx, LT.la)
    local o2x, o2y, o2z = SNormal(sdf, qx, qy, qz)
    local Fx, Fy, Fz = HD(sh, 1, 0, 0)
    local k = Fx * o2x + Fy * o2y + Fz * o2z
    local tx, ty, tz = Norm(Fx - o2x * k, Fy - o2y * k, Fz - o2z * k)
    local dx, dy, dz = Cross(tx, ty, tz, o2x, o2y, o2z)
    if dx * sh.ux + dy * sh.uy + dz * sh.uz > 0 then dx, dy, dz = -dx, -dy, -dz end
    local ps = math.rad(LT.lpsi)
    local lwx, lwy, lwz, lfx, lfy, lfz, lnx, lny, lnz = PalmOn(sdf, qx, qy, qz, tx * cos(ps) + dx * sin(ps), ty * cos(ps) + dy * sin(ps),
        tz * cos(ps) + dz * sin(ps), "L", palm.depth, palm.pad, -0.08)
    local pL = { wx = lwx + ox, wy = lwy + oy, wz = lwz + oz, fx = lfx, fy = lfy, fz = lfz, nx = lnx, ny = lny, nz = lnz,
        hx = -sh.ux, hy = -sh.uy, hz = -sh.uz, maxBend = LT.maxBend, sdf = sdf, grab = 1, relax = 0.35,
        spread = palm.spread, thumb = palm.thumb, minCurl = palm.minCurl, contour = palm.contour, thumbT = palm.thumbT,
        thumbRelax = palm.thumbRelax, elbowW = 1, lift = -0.08 }
    -- the elbows (a full search every 6th frame, staggered: small steps from last frame's in between)
    local fn = FrameNumber()
    local es = st[tag] or {}
    st[tag] = es
    local dbg = DP.LapDbg
    for _, sd in ipairs({ "R", "L" }) do
        local p = sd == "R" and pR or pL
        local S, L1, L2 = ArmOf(c, info.arm[sd])
        if S then
            local full = (fn + (sd == "R" and 0 or 3)) % 6 == 0
            local dir, bend, dtw, wst = FindElbow(sd, S, L1, L2, p, env, sh, es[sd], full)
            es[sd] = dir
            p.ex, p.ey, p.ez = dir[1], dir[2], dir[3]
            dbg[tag .. sd] = { bend = bend, dtw = dtw, clear = wst, frame = fn, grab = p.grab, lift = p.lift, we = st.we }
        else
            p.elbowW = 0
        end
    end
    return pR, pL
end

-- (tests + the recorder: how each hand lies on her as posed: wrist bend, the palm's middle + the finger tips vs her
-- fur, the elbow + forearm vs your belly)
local function LapMeasure(c, info, tag, sdf, palm, caps)
    local dbg = DP.LapDbg
    for _, sd in ipairs({ "R", "L" }) do
        local a = info.arm[sd]
        local d = dbg[tag .. sd]
        local bend, H, M = R.WristBend(c, sd)
        if d and bend and a then
            d.wrist = bend
            local B = R.Get(c, a.hand)
            local fx, fy, fz = Norm(M.x - H.x, M.y - H.y, M.z - H.z)
            d.palm = sdf(H.x + fx * 2.0 - B[7] * palm.depth, H.y + fy * 2.0 - B[8] * palm.depth, H.z + fz * 2.0 - B[9] * palm.depth)
            -- (every finger's + the thumb's tip, and its middle joint: the deepest into her)
            local tip, at = 99, nil
            for f = 0, 4 do
                local ch = a.fingers[f]
                local P = ch and ch[#ch] and R.Get(c, ch[#ch])
                if P then
                    local tx, ty, tz = Norm(P[4], P[5], P[6])
                    local dd = sdf(P[1] + tx * 0.9, P[2] + ty * 0.9, P[3] + tz * 0.9)
                    if dd < tip then tip, at = dd, f end
                    local Q = ch[2] and R.Get(c, ch[2])
                    if Q then
                        dd = sdf(Q[1], Q[2], Q[3])
                        if dd < tip then tip, at = dd, f + 10 end
                    end
                end
            end
            d.tip, d.tipAt = tip, at
            local E = R.Get(c, a.fore)
            if E and caps and caps[1] then
                local env = EnvOf(function() return 99 end, { caps[1] })
                d.belly = math.min(env(E[1], E[2], E[3], 0), env((E[1] + H.x) * 0.5, (E[2] + H.y) * 0.5, (E[3] + H.z) * 0.5, 0))
            end
        end
    end
end

-- third person: the player's own arms (everyone sees this)
local function LapPlyBones(ply, n)
    ply.DPBonesFrame = FrameNumber()
    -- (your own body in first person, built only for her lap spot (FreshBones), isn't drawn: the arms drawn in the
    -- seat with you are posed instead, below)
    if ply.DPFreshing then return end
    local info = R.Info(ply, true)
    if not info then return end
    local c = R.Begin(ply, info)
    -- (her lap spot from the legs as they are in THIS bone setup)
    local getPos = function(b) local t = R.Get(c, b) return t and Vector(t[1], t[2], t[3]) end
    local pet, o, a, s, st = LapCat(ply, getPos)
    if not pet then c.ent = nil return end
    local now = CurTime()
    local sh = HerShape(pet, o, a, s, now)
    local sdf = SDFOf(sh)
    local caps = BodyCaps(ply, getPos)
    local env = EnvOf(sdf, caps)
    local palm = LT.tpPalm
    local sc = ply:GetModelScale() or 1
    if sc ~= 1 then palm = { depth = palm.depth * sc, pad = palm.pad * sc, spread = palm.spread, thumb = palm.thumb, minCurl = palm.minCurl,
        contour = palm.contour, thumbT = palm.thumbT, thumbRelax = palm.thumbRelax } end
    local pR, pL = LapPoses(c, info, pet, sh, sdf, env, st, palm, now, nil, "tp")
    -- (the arms ease in from their own animation + back to it. Sitting, the animation's hands rest on the thighs with
    -- the fingers under her: blended straight to her back they swept up through her side (fingertips 5 u inside her
    -- for ~0.15 s). Like a real hand under a cat: it slides out from under her first (back along its fingers), then
    -- rises + comes over her; going back the same way. R.Grip blends the wrist spot straight (H0 + (T - H0) * w): the
    -- spot handed to it is picked so that blend lands on this path)
    local w = st.we
    local tR = Vector(pR.wx, pR.wy, pR.wz)
    if w < 0.999 then
        local out = Smooth(w / 0.35) * (1 - Smooth((w - 0.5) / 0.5))
        local rise = Smooth((w - 0.12) / 0.6)
        local lift = 2 * sin(math.pi * w)
        local iw = 1 / math.max(w, 0.02)
        for _, q in ipairs({ { pR, info.arm.R, LT.easeOutR or 5.5 }, { pL, info.arm.L, LT.easeOutL or 4 } }) do
            local p, arm, len = q[1], q[2], q[3]
            local H0 = arm and arm.hand and R.Get(c, arm.hand)
            local M0 = arm and arm.fingers and arm.fingers[2] and R.Get(c, arm.fingers[2][1])
            if H0 and M0 then
                -- (the animated hand's fingers, level: the way out from under her is back along them)
                local fx, fy, fz = Norm(M0[1] - H0[1], M0[2] - H0[2], M0[3] - H0[3])
                local k = fx * sh.ux + fy * sh.uy + fz * sh.uz
                fx, fy, fz = Norm(fx - sh.ux * k, fy - sh.uy * k, fz - sh.uz * k)
                local px = H0[1] + (p.wx - H0[1]) * rise - fx * len * out + sh.ux * lift
                local py = H0[2] + (p.wy - H0[2]) * rise - fy * len * out + sh.uy * lift
                local pz = H0[3] + (p.wz - H0[3]) * rise - fz * len * out + sh.uz * lift
                p.wx, p.wy, p.wz = H0[1] + (px - H0[1]) * iw, H0[2] + (py - H0[2]) * iw, H0[3] + (pz - H0[3]) * iw
            end
        end
        pR.elbowW, pL.elbowW = w, w
    end
    R.HelperCheck(c, "R")
    R.HelperCheck(c, "L")
    R.Grip(c, "R", pR, w)
    R.Grip(c, "L", pL, w)
    R.Helpers(c, "R")
    R.Helpers(c, "L")
    LapMeasure(c, info, "tp", sdf, palm, caps)
    -- (for the tests: where the right hand ended up vs where it should be)
    local hb = info.arm.R and info.arm.R.hand and R.Get(c, info.arm.R.hand)
    DP.CarryDbg = DP.CarryDbg or {}
    DP.CarryDbg.lapPly = (DP.CarryDbg.lapPly or 0) + 1
    if hb and w > 0.999 then DP.CarryDbg.lapErr = Vector(hb[1], hb[2], hb[3]):Distance(tR) end
    R.Commit(c)
end

-- first person: c_arms (bones) + your own hands model bonemerged on it, drawn with you in the seat
local fp = {}
-- your player colour on the copy (sleeves, gloves: Gmod's PlayerColor material proxy asks the drawn entity for
-- GetPlayerColor and falls back to its own blue-grey when it has none, a plain ClientsideModel has none: a Workshop
-- comment 2026-10-04). Answered like the game's own hands entity does (gmod_hands: its owner's colour)
local COLOR_DEFAULT = Vector(62 / 255, 88 / 255, 106 / 255) -- (the proxy's own fallback)
local function HandsColor()
    local ply = LocalPlayer()
    if not IsValid(ply) then return COLOR_DEFAULT end
    local he = ply:GetHands()
    if IsValid(he) and he.GetPlayerColor then
        local c = he:GetPlayerColor()
        if isvector(c) then return c end
    end
    local c = ply.GetPlayerColor and ply:GetPlayerColor()
    return isvector(c) and c or COLOR_DEFAULT
end

local function FPArms(ply)
    -- your own hands (the same model the game puts on your viewmodel, e.g. the Doudou playermodel's paws)
    local he = ply:GetHands()
    local hands
    if IsValid(he) and he:GetModel() and he:GetModel() ~= "" then
        local bg = {}
        for i = 0, math.min(he:GetNumBodyGroups() - 1, 8) do bg[#bg + 1] = tostring(he:GetBodygroup(i)) end
        hands = { model = he:GetModel(), skin = he:GetSkin(), body = table.concat(bg), ent = he }
    else
        hands = player_manager.TranslatePlayerHands(player_manager.TranslateToPlayerModelName(ply:GetModel()))
    end
    local hm = hands and hands.model or "models/weapons/c_arms_citizen.mdl"
    if not IsValid(fp.arms) then
        fp.arms = ClientsideModel("models/weapons/c_arms.mdl", RENDERGROUP_OPAQUE)
        if not IsValid(fp.arms) then return nil end
        fp.arms:SetNoDraw(true)
        local seq = fp.arms:LookupSequence("fists_idle_01")
        if seq and seq >= 0 then fp.arms:ResetSequence(seq) end
        fp.cb = nil
    end
    if not IsValid(fp.hands) or fp.handsModel ~= hm then
        if IsValid(fp.hands) then fp.hands:Remove() end
        fp.hands = ClientsideModel(hm, RENDERGROUP_OPAQUE)
        if not IsValid(fp.hands) then return nil end
        fp.hands:SetNoDraw(true)
        fp.hands:SetParent(fp.arms)
        fp.hands:AddEffects(EF_BONEMERGE)
        fp.hands.GetPlayerColor = HandsColor
        fp.handsModel = hm
    end
    if hands then
        fp.hands:SetSkin(hands.skin or 0)
        fp.hands:SetBodyGroups(hands.body or "0000000")
    end
    -- (a material set on the real hands, e.g. by a playermodel addon: the same on the copy)
    local he2 = hands and hands.ent
    if IsValid(he2) then
        local m = he2:GetMaterial() or ""
        if (fp.hands:GetMaterial() or "") ~= m then fp.hands:SetMaterial(m) end
        for i = 0, 15 do
            local sm = he2:GetSubMaterial(i) or ""
            if (fp.hands:GetSubMaterial(i) or "") ~= sm then fp.hands:SetSubMaterial(i, sm ~= "" and sm or nil) end
        end
    end
    return fp.arms, fp.hands
end

local function FPArmBones(arms, n)
    local ply = LocalPlayer()
    local pet, o, a, s, st = LapCat(ply)
    if not pet then return end
    local info = R.Info(arms, true)
    if not info or not info.arm.R or not info.arm.L then return end
    local c = R.Begin(arms, info)
    -- (the fists idle holds the shoulders unevenly: the left one goes to the right one's spot, mirrored, as carrying her)
    local base, bang = arms:GetPos(), arms:GetAngles()
    local aR, aL = info.arm.R, info.arm.L
    local clav = arms:LookupBone("ValveBiped.Bip01_L_Clavicle")
    local SR = aR.up and R.Get(c, aR.up)
    local CL = clav and R.Get(c, clav)
    if SR and CL and aL.up then
        local sv = WorldToLocal(Vector(SR[1], SR[2], SR[3]), angle_zero, base, bang)
        sv.y = -sv.y
        local t = LocalToWorld(sv, angle_zero, base, bang)
        R.Aim(c, clav, aL.up, t.x - CL[1], t.y - CL[2], t.z - CL[3], 1)
    end
    local now = CurTime()
    local sh = HerShape(pet, o, a, s, now)
    local sdf = SDFOf(sh)
    -- (your body round her: your own bones, built fresh this frame for her lap spot)
    local caps = BodyCaps(ply, function(b) local m = ply:GetBoneMatrix(b) return m and m:GetTranslation() end)
    local env = EnvOf(sdf, caps)
    -- the hands come in from below the screen + go back down there, rising over her on the way (straight up from
    -- there they went through her rump), the arms always fully posed: never the fists pose
    local we = st.we
    local off = (bang:Up() * -20 + bang:Forward() * -4) * (1 - we) + Vector(sh.ux, sh.uy, sh.uz) * (4 * sin(math.pi * we))
    local pR, pL = LapPoses(c, info, pet, sh, sdf, env, st, LT.fpPalm, now, off, "fp")
    local tR = Vector(pR.wx, pR.wy, pR.wz)
    -- (how far down the arms must come so both hands stay within 95% of their reach (stretched straight they looked
    -- like long boards): solved straight from these shoulders along the way the draw hook moves them (down + 0.4 x as
    -- much ahead toward her), for the hands' spots without the slide in (off), held at the most this petting needed:
    -- a stroke's far end comes round every cycle, the arms stay down for it (decaying, they caught up late each time
    -- = the PHX seat's hand missed her back by 3 u). Once a frame, from the press on)
    local fn = FrameNumber()
    if st.on and st.fpNeedFrame ~= fn then
        st.fpNeedFrame = fn
        local ah = Vector(o.x - base.x, o.y - base.y, 0)
        ah:Normalize()
        local dx, dy, dz = ah.x * 0.4, ah.y * 0.4, -1
        local dd = dx * dx + dy * dy + dz * dz
        local cur, need = st.fpPull or 0, 0
        local back = st.fpBack or 0
        local fx, fy, fz = FarWrist(sh, sdf, LT.fpPalm, back)
        for _, pp in ipairs({ { aR, pR.wx - off.x, pR.wy - off.y, pR.wz - off.z }, { aL, pL.wx - off.x, pL.wy - off.y, pL.wz - off.z }, { aR, fx, fy, fz } }) do
            local S, L1, L2 = ArmOf(c, pp[1])
            if S then
                local ax, ay, az = pp[2] - S[1], pp[3] - S[2], pp[4] - S[3]
                local r = (L1 + L2) * 0.95
                local ad, aa = ax * dx + ay * dy + az * dz, ax * ax + ay * ay + az * az
                local disc = ad * ad - dd * (aa - r * r)
                local t = disc >= 0 and (ad - sqrt(disc)) / dd or ad / dd
                need = math.max(need, cur + t)
            end
        end
        st.fpNeed = math.Clamp(math.max(need, st.fpNeed or 0), 0, 12)
        -- (still out of reach with the arms down as far as they go: the lap far AHEAD of you (the PHX seat, 32 u),
        -- lowering hardly brings it closer. Then the strokes start that much further back on her, where the hand
        -- reaches, instead of it stopping short in the air over her shoulders. Held like the arms' drop)
        local S, L1, L2 = ArmOf(c, aR)
        if S then
            local t = st.fpNeed - cur
            local gx, gy, gz = fx - (S[1] + dx * t), fy - (S[2] + dy * t), fz - (S[3] + dz * t)
            local short = sqrt(gx * gx + gy * gy + gz * gz) - (L1 + L2) * 0.95
            if short > 0 then st.fpBack = math.min(4, back + short / (0.85 * s) + 0.05) end
        end
    end
    R.Grip(c, "R", pR, 1)
    R.Grip(c, "L", pL, 1)
    LapMeasure(c, info, "fp", sdf, LT.fpPalm, caps)
    DP.CarryDbg = DP.CarryDbg or {}
    DP.CarryDbg.lapFP = (DP.CarryDbg.lapFP or 0) + 1
    -- (for the tests: the stroking hand vs its spot on her back)
    local hb = aR.hand and R.Get(c, aR.hand)
    if hb and we > 0.999 then DP.CarryDbg.lapFPErr = Vector(hb[1], hb[2], hb[3]):Distance(tR) end
    local S, L1, L2 = ArmOf(c, aR)
    if S and hb then
        DP.LapDbg.fpReach = { frame = FrameNumber(), t = now - st.t0, err = Vector(hb[1], hb[2], hb[3]):Distance(tR), dist = tR:Distance(Vector(S[1], S[2], S[3])),
            reach = L1 + L2, need = st.fpNeed or 0, pull = st.fpPull or 0, we = we }
    end
    R.Commit(c)
end

-- the first person arms' frame: your body's way (along her on your lap), pitched down like a view looking at her. It
-- follows your view lazily, never more than 25 degrees to the side or 15 up / down off it (the cut ends of the arms
-- at the shoulders stay below the screen): looking around moves the arms smoothly, the elbows don't whip round
local function FPFrame(st, bodyYaw)
    local ea = EyeAngles()
    local vp, vy = math.NormalizeAngle(ea.p), ea.y
    local ty = vy + math.Clamp(math.AngleDifference(bodyYaw, vy), -25, 25)
    local tp = math.Clamp(50, vp - 15, vp + 15)
    local f = st.fpA
    if not f then
        f = { p = tp, y = ty }
        st.fpA = f
    end
    local fn = FrameNumber()
    if f.frame ~= fn then
        f.frame = fn
        local k = math.min(1, FrameTime() * 8)
        f.y = f.y + math.AngleDifference(ty, f.y) * k
        f.p = f.p + (tp - f.p) * k
        f.y = vy + math.Clamp(math.AngleDifference(f.y, vy), -25, 25)
        f.p = math.Clamp(f.p, vp - 15, vp + 15)
    end
    return Angle(f.p, f.y, 0)
end

-- the hands drawn through the same hooks as the game's own first person hands (playermodel addons restyle them there,
-- e.g. the Doudou playermodel's furry arms + paws). Like the base gamemode: Post always runs. Other addons' hooks
-- expect the game's real hands + viewmodel; one that fails on this copy (no owner etc) must not take the frame down
-- with it: its error stays here (a test hook doing vm:GetOwner():GetViewModel() left the engine lighting off for
-- every model after it + skipped the rest of this hook event, her copy on the lap included: she vanished)
local function DrawFPHands(hands, arms, ply, wep)
    local okPre, skip = pcall(hook.Run, "PreDrawPlayerHands", hands, arms, ply, wep)
    if not okPre then DP.DrawError("lap hands (another addon's PreDrawPlayerHands)", skip) skip = false end
    if not skip then hands:DrawModel() end
    local okPost, err = pcall(hook.Run, "PostDrawPlayerHands", hands, arms, ply, wep)
    if not okPost then DP.DrawError("lap hands (another addon's PostDrawPlayerHands)", err) end
end

hook.Add("PostDrawOpaqueRenderables", "DoudouPetLapHands", function(depth, sky, sky3d)
    -- (not in water reflections / camera screens either: those views come first, mirrored, and the arms' frame is
    -- set once a frame from your view: it took the reflection's upside-down pitch, the arms hung from above)
    if depth or sky or sky3d or render.GetRenderTarget() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:ShouldDrawLocalPlayer() then return end
    local pet, lo, la, _, st = LapCat(ply)
    -- (nearly gone: the hands are below the screen by then, only the arms' cut ends could still peek in)
    if not pet or st.we < 0.04 then return end
    local arms, hands = FPArms(ply)
    if not arms then return end
    if not fp.cb then fp.cb = arms:AddCallback("BuildBonePositions", FPArmBones) end
    -- (a lap far below your eyes: the arms come down toward her while a hand would need its arm almost straight (the
    -- bone callback measured it last frame; every sandbox chair + HL2 seat is 23-25 u away, none needed; the PHX seat
    -- 32 u): down + half as much ahead toward her. Not along your view: that brought the cut ends of the arms at the
    -- shoulders into view. Eased, + held while the arms go back after petting: they don't jump up on the way out)
    local from = EyePos()
    if st.on then
        -- (eased per second toward what the bone callback found (st.fpNeed), not per frame: at a high frame rate a per
        -- frame step shot to the cap, the shoulders came into view)
        local dt = math.min(FrameTime(), 0.1)
        local cur = st.fpPull or 0
        st.fpPull = cur + math.Clamp((st.fpNeed or 0) - cur, -4 * dt, 20 * dt)
    end
    local pull = st.fpPull or 0
    if pull > 0.01 then
        local ah = lo - from
        ah.z = 0
        ah:Normalize()
        from = from + ah * (0.4 * pull) - Vector(0, 0, pull)
    end
    local fa = FPFrame(st, la.y)
    arms:SetPos(from)
    arms:SetAngles(fa)
    DP.LapDbg.fpView = { from = from, ang = fa, pull = st.fpPull, short = st.fpNeed, eye = EyePos(), eyeAng = EyeAngles(), len = (lo - EyePos()):Length(), frame = FrameNumber() }
    arms:SetCycle((CurTime() / 3) % 1)
    arms:InvalidateBoneCache()
    arms:SetupBones()
    hands:InvalidateBoneCache()
    hands:SetupBones()
    -- lit like the spot where she lies (drawn here the engine's own lighting came out black)
    local c = render.GetLightColor(lo)
    local r, g, b = math.Clamp(c.x * 1.3 + 0.06, 0.05, 1), math.Clamp(c.y * 1.3 + 0.06, 0.05, 1), math.Clamp(c.z * 1.3 + 0.06, 0.05, 1)
    local wep = ply:GetActiveWeapon()
    render.SuppressEngineLighting(true)
    render.ResetModelLighting(r * 0.55, g * 0.55, b * 0.55)
    render.SetModelLighting(BOX_TOP, r, g, b)
    render.SetModelLighting(BOX_FRONT, r * 0.8, g * 0.8, b * 0.8)
    local ok, err = pcall(DrawFPHands, hands, arms, ply, wep)
    render.SuppressEngineLighting(false) -- (always: left on, every model after this is drawn without the engine's light)
    if not ok then DP.DrawError("lap hands", err) end
end)

-- the key: hold it with her on your lap (plain chairs / seats also take left click: you can't shoot there)
local function PlainSeat(ply, veh)
    return veh:GetClass() == "prop_vehicle_prisoner_pod" and not IsValid(veh:GetParent()) and not ply:GetAllowWeaponsInVehicle()
end

local function MyLapCat(ply)
    local veh = ply:GetVehicle()
    if not IsValid(veh) then return nil end
    for _, pet in ipairs(Cats()) do
        if IsValid(pet) and pet.GetCar and pet:GetCar() == veh and pet:GetOwnerPlayer() == ply and pet:GetCarPose() == 1 and Settled(pet) then return pet, veh end
    end
end

local sent = false
hook.Add("Think", "DoudouPetLapKey", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local pet, veh = MyLapCat(ply)
    local down = false
    if pet then
        if DP.LapKeyForce then
            down = true -- (tests: no real key presses there)
        elseif system.HasFocus() and not vgui.CursorVisible() and not ply:IsTyping() and not gui.IsGameUIVisible() then
            local key = DP.cl.lapkey:GetInt()
            down = (key > 0 and input.IsButtonDown(key)) or (PlainSeat(ply, veh) and input.IsMouseDown(MOUSE_LEFT))
        end
    end
    lapLocal = down
    if down ~= sent then
        sent = down
        net.Start("doudou_pet_lapkey")
        net.WriteBool(down)
        net.SendToServer()
    end
    -- the third person arm callback on every player sitting somewhere (checked again now and then: a full update
    -- drops engine-side callbacks, a Lua flag alone would say it's still there)
    if RealTime() > (DP.nextLapCB or 0) then
        DP.nextLapCB = RealTime() + 0.5
        for _, p in ipairs(player.GetAll()) do
            if p:InVehicle() then
                local has = false
                for _, cb in pairs(p:GetCallbacks("BuildBonePositions") or {}) do
                    if cb == LapPlyBones or (istable(cb) and cb.Function == LapPlyBones) then has = true break end
                end
                if not has then p:AddCallback("BuildBonePositions", LapPlyBones) end
            end
        end
    end
end)

-- the small hint while she's on your lap
hook.Add("HUDPaint", "DoudouPetLapHint", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local pet, veh = MyLapCat(ply)
    if not pet or lapLocal then return end
    local key = DP.cl.lapkey:GetInt()
    local kn = key > 0 and string.lower(input.GetKeyName(key) or "?") or nil
    local text
    if PlainSeat(ply, veh) then
        text = "hold left click" .. (kn and (" or " .. kn) or "") .. " = pet " .. DP.PetName(pet)
    elseif kn then
        text = "hold " .. kn .. " = pet " .. DP.PetName(pet)
    else
        return
    end
    draw.SimpleTextOutlined(text, "DoudouPetHintSmall", ScrW() / 2, ScrH() - 170,
        Color(255, 235, 240, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 170))
end)
