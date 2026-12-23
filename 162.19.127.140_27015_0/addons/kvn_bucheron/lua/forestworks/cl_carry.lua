-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_carry.lua







local FW = ForestWorks
local V, P = FW.Visual, FW.CarryPose

FW.Carry = FW.Carry or {}
local C = FW.Carry

local FAR = 1500 * 1500
local DEFAULT_HANDS = "models/weapons/c_arms_citizen.mdl"




local function vec(v) return { v.x, v.y, v.z } end
local function toVector(v) return Vector(v[1], v[2], v[3]) end

local function fromGame(matrix)
	local t = matrix:ToTable()

	return {
		X = { t[1][1], t[2][1], t[3][1] }, Y = { t[1][2], t[2][2], t[3][2] },
		Z = { t[1][3], t[2][3], t[3][3] }, P = { t[1][4], t[2][4], t[3][4] },
	}
end

local function toGame(m)
	return Matrix({
		{ m.X[1], m.Y[1], m.Z[1], m.P[1] }, { m.X[2], m.Y[2], m.Z[2], m.P[2] },
		{ m.X[3], m.Y[3], m.Z[3], m.P[3] }, { 0, 0, 0, 1 },
	})
end

local function fromAngles(pos, angles)
	return { X = vec(angles:Forward()), Y = vec(angles:Right() * -1), Z = vec(angles:Up()), P = vec(pos) }
end

local function toAngles(m)
	return Angle(
		math.deg(math.atan2(-m.X[3], math.sqrt(m.X[1] ^ 2 + m.X[2] ^ 2))),
		math.deg(math.atan2(m.X[2], m.X[1])),
		math.deg(math.atan2(m.Y[3], m.Z[3]))
	)
end

C.ToVector, C.ToAngles, C.FromAngles, C.ToGame, C.FromGame = toVector, toAngles, fromAngles, toGame, fromGame

local VISUALS = { l = "Log", r = "PlankRefined", b = "PlankBundle" }


local function itemOf(kind) return kind == "l" and P.Items.log or P.Items.bundle end

local function drawItem(s, m, size)
	local pos, angles = toVector(P.mad(m.P, m.Z, -itemOf(s.kind).half * size[3])), toAngles(m)
	local mul = Vector(size[1], size[2], size[3])

	V.Draw(V.Shared(VISUALS[s.kind] or "Log"), pos, angles, { mul = mul, species = s.species })

	if s.kind == "r" then V.BundleStraps(pos, angles, s.species, s.quality or 0, mul) end
end








function C.State(ply)
	local s = ply.FWCarryState

	if not s then
		s = { at = ply:GetNWFloat("FW.CarryAt", 0), finish = ply:GetNWFloat("FW.CarryEnd", 0) }
		s.begin = s.at
		s.ended = s.finish
		ply.FWCarryState = s
	end

	local now = CurTime()
	local at, finish = ply:GetNWFloat("FW.CarryAt", 0), ply:GetNWFloat("FW.CarryEnd", 0)

	if at ~= s.at then
		s.at, s.start, s.lag = at, nil, nil
		s.begin = now - at < 3 and now or at
	end

	if finish ~= s.finish then
		s.finish, s.target = finish, nil
		s.ended = now - finish < 3 and now or finish
	end

	local species = ply:GetNWString("FW.Carry", "")

	s.carrying = species ~= "" and ply:Alive()

	if s.carrying then
		s.species, s.kind = species, ply:GetNWString("FW.CarryKind", "l")
		s.quality = ply:GetNWInt("FW.CarryQuality", 0)
	end

	s.kind = VISUALS[s.kind] and s.kind or "l"

	s.t = now - (s.begin or 0)
	s.weight = ply:GetNWInt("FW.CarryWeight", 30)
	s.release = nil

	if not s.carrying and s.ended and s.ended > 0 and now - s.ended < P.ReleaseTime and ply:Alive() and ply:GetNWInt("FW.CarryEndKind", 1) > 0 then
		s.release = { t = now - s.ended, push = ply:GetNWInt("FW.CarryEndKind", 1) == 2, place = s.target }
	end


	if s.carrying and s.start == nil then
		local from = ply:GetNWVector("FW.CarryFrom", vector_origin)

		if from ~= vector_origin and from:DistToSqr(ply:GetPos()) < 250 * 250 then
			local m = fromAngles(from, ply:GetNWAngle("FW.CarryAng", angle_zero))
			m.P = P.mad(m.P, m.Z, itemOf(s.kind).half)

			local left = Angle(0, ply:EyeAngles().y, 0):Right() * -1

			if P.dot(m.X, vec(left)) < 0 then m.X, m.Y = P.mul(m.X, -1), P.mul(m.Y, -1) end

			s.start = m
		else
			s.start = false
		end
	end

	return s
end







function C.Placing(ply, when, base, angles, mul, name)
	if not IsValid(ply) or not ply:IsPlayer() or not when or when <= 0 or CurTime() - when > 3 then return false, false end

	local s = C.State(ply)
	if not s.release or math.abs(when - s.finish) > 0.15 then return false, false end
	if (name == "log") ~= (s.kind == "l") then return false, false end


	local mine = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()
	local wep = mine and ply:GetActiveWeapon()
	local shown = mine and IsValid(wep) and wep:GetClass() == "fw_carry" or not mine and s.body and RealTime() - s.body.at < 0.25

	if not shown then return false, false end

	local size = mul and { mul.x, mul.y, mul.z } or { 1, 1, 1 }
	local m = fromAngles(base, angles)
	local left = Angle(0, ply:EyeAngles().y, 0):Right() * -1

	m.P = P.mad(m.P, m.Z, itemOf(s.kind).half * size[3])
	if P.dot(m.X, vec(left)) < 0 then m.X, m.Y = P.mul(m.X, -1), P.mul(m.Y, -1) end

	s.target = { m = m, size = size }

	return s.release.t < P.Place.Move, true
end

local function lifting(s) return s.carrying and s.start and s.t < P.Times.Grab * P.Slow(s.weight) end












local function boneHooks(ply)
	local hooks = ply.FWBoneHooks

	if not hooks then
		hooks = {}
		ply.FWBoneHooks = hooks
	end

	return hooks
end


function C.BoneHook(ply, key, fn)
	local h = boneHooks(ply)[key]

	if not h then
		h = { ran = 0, miss = 0 }
		h.run = function(ent, count) h.ran = FrameNumber() return h.fn(ent, count) end
		ply.FWBoneHooks[key] = h
	end

	h.fn = fn

	if not h.id then
		h.id = ply:AddCallback("BuildBonePositions", h.run)
		h.ran, h.miss = FrameNumber(), 0
	end
end


function C.BoneCheck(ply, key)
	local h = ply.FWBoneHooks and ply.FWBoneHooks[key]
	if not h or not h.id then return end

	if h.ran == FrameNumber() then
		h.miss = 0

		return
	end

	h.miss = h.miss + 1

	if h.miss >= 3 then
		ply:RemoveCallback("BuildBonePositions", h.id)
		h.id = nil
	end
end

function C.BoneUnhook(ply, key)
	local h = ply.FWBoneHooks and ply.FWBoneHooks[key]

	if h and h.id then
		ply:RemoveCallback("BuildBonePositions", h.id)
		h.id = nil
	end
end


function C.SetupBonesOnce(ply)
	local frame = FrameNumber()
	if ply.FWBonesFrame == frame then return false end

	ply.FWBonesFrame = frame
	ply:InvalidateBoneCache()
	ply:SetupBones()

	return true
end

local function skeleton(ent)
	local model = ent:GetModel()
	local s = ent.FWSkeleton

	if s and s.model == model then return s.ok and s end

	s = { model = model, count = ent:GetBoneCount() or 0, parents = {}, index = {}, names = {} }
	ent.FWSkeleton = s

	for i = 1, s.count do
		local name = ent:GetBoneName(i - 1)
		local parent = ent:GetBoneParent(i - 1)

		s.names[i] = name
		if name then s.index[name] = i end
		s.parents[i] = parent and parent >= 0 and parent + 1 or nil
	end

	s.ok = true

	for _, side in ipairs({ "L", "R" }) do
		for _, name in ipairs({ "UpperArm", "Forearm", "Hand" }) do
			if not s.index[P.BoneName(side, name)] then s.ok = false end
		end
	end

	return s.ok and s
end


local function worldsOf(ent, s)
	local worlds = {}

	for i = 1, s.count do
		local matrix = ent:GetBoneMatrix(i - 1)
		if matrix then worlds[i] = fromGame(matrix) end
	end

	local hand = worlds[s.index[P.BoneName("L", "Hand")]]
	if not hand or math.abs(P.len(hand.X) - 1) > 0.04 then return end


	if not s.offsets then
		s.offsets = {}

		for i = 1, s.count do
			local name, parent = s.names[i], s.parents[i]

			if name and string.find(name, "Finger", 1, true) and parent and worlds[i] and worlds[parent] then
				s.offsets[name] = P.mulM(P.invM(worlds[parent]), worlds[i]).P
			end
		end
	end

	return worlds
end

local function applyBones(ent, changed)
	for i, m in pairs(changed) do ent:SetBoneMatrix(i - 1, toGame(m)) end
end

C.Skeleton, C.WorldsOf, C.ApplyBones = skeleton, worldsOf, applyBones




local function handsOf(ply)
	local hands = ply.GetHands and ply:GetHands()
	if IsValid(hands) and hands:GetModel() and hands:GetModel() ~= "" then return hands:GetModel(), hands end

	local info = player_manager and player_manager.TranslatePlayerHands and player_manager.TranslatePlayerHands(player_manager.TranslateToPlayerModelName(ply:GetModel()))
	if info and info.model then return info.model, nil, info end

	return DEFAULT_HANDS
end


local function poseHands(ent)
	local pose = ent.FWPose
	if not pose then return end

	local s = skeleton(ent)
	if not s then return end

	local worlds = worldsOf(ent, s)
	if not worlds then return end

	local set = {}

	for name, m in pairs(pose) do
		local i = s.index[name]
		if i then set[i] = m end
	end

	applyBones(ent, P.Propagate(s.count, s.parents, worlds, set))
end

function C.Arms(ply)
	local model, hands, info = handsOf(ply)
	local arms = C.ArmsEnt

	if IsValid(arms) and arms.FWModel ~= model then
		arms:Remove()
		arms = nil
	end

	if not IsValid(arms) then
		arms = ClientsideModel(model, RENDERGROUP_OTHER)
		if not IsValid(arms) then return end

		arms.FWModel = model
		arms:SetNoDraw(true)
		arms:AddCallback("BuildBonePositions", poseHands)
		arms.GetPlayerColor = function() return IsValid(LocalPlayer()) and LocalPlayer():GetPlayerColor() or Vector(1, 1, 1) end
		C.ArmsEnt = arms
	end


	if (arms.FWCopyAt or 0) > RealTime() then return arms end
	arms.FWCopyAt = RealTime() + 0.5

	if hands then
		arms:SetSkin(hands:GetSkin() or 0)

		for i = 0, (hands:GetNumBodyGroups() or 1) - 1 do arms:SetBodygroup(i, hands:GetBodygroup(i)) end
		for i = 0, #(hands:GetMaterials() or {}) - 1 do arms:SetSubMaterial(i, hands:GetSubMaterial(i)) end

		arms:SetMaterial(hands:GetMaterial())
	elseif info then
		arms:SetSkin(tonumber(info.skin) or 0)
		arms:SetBodyGroups(info.body or "")
	end

	return arms
end


local function sway(s, ply, eye, center)
	local dt = math.Clamp(FrameTime(), 0.001, 0.05)
	local last = s.lag or { p = eye.p, y = eye.y, vp = 0, vy = 0, step = 0, fall = 0, speed = 0 }
	s.lag = last

	if s.lagFrame ~= FrameNumber() then
		s.lagFrame = FrameNumber()

		local dy = math.AngleDifference(eye.y, last.y) / dt
		local dp = math.AngleDifference(eye.p, last.p) / dt

		last.p, last.y = eye.p, eye.y
		last.vy = Lerp(1 - math.exp(-dt * 9), last.vy, math.Clamp(dy, -260, 260))
		last.vp = Lerp(1 - math.exp(-dt * 9), last.vp, math.Clamp(dp, -200, 200))

		local velocity = ply:GetVelocity()
		local speed = ply:IsOnGround() and math.min(1, velocity:Length2D() / 180) or 0

		last.speed = Lerp(1 - math.exp(-dt * 7), last.speed, speed)
		last.step = last.step + dt * (5.5 + 4 * last.speed)
		last.fall = Lerp(1 - math.exp(-dt * 8), last.fall, math.Clamp(velocity.z * -0.006, -2, 2))
	end

	local breath = math.sin(CurTime() * 1.7) * 0.16
	local y = math.Clamp(last.vy * 0.010, -2.4, 2.4) + math.sin(last.step) * 0.55 * last.speed
	local z = math.Clamp(last.vp * 0.008, -1.6, 1.6) + last.fall + breath - math.abs(math.cos(last.step)) * 0.65 * last.speed
	local roll = math.rad(math.Clamp(last.vy * 0.016, -3.5, 3.5) + math.sin(last.step) * 1.1 * last.speed)


	local c = center or itemOf(s.kind).First.Center
	local m = P.spin(P.identity({ 0, 0, 0 }), { 1, 0, 0 }, roll)
	m.P = P.add({ c[1], c[2] + y, c[3] + z }, P.mul(P.turn(m, c), -1))

	return m
end

C.Sway = sway


function C.DrawArms(ply, solve, eye, angles)
	local arms = C.Arms(ply)
	local offsets = IsValid(arms) and arms.FWSkeleton and arms.FWSkeleton.offsets
	local bones = solve(offsets and function(name) return offsets[name] end or nil)

	if not IsValid(arms) then return end

	local pose = {}
	for name, m in pairs(bones) do pose[name] = P.mulM(eye, m) end

	arms.FWPose = pose
	arms:SetPos(EyePos())
	arms:SetAngles(angles)
	arms:SetRenderOrigin(EyePos())
	arms:SetRenderAngles(angles)
	arms:InvalidateBoneCache()
	arms:SetupBones()
	arms:DrawModel()
end


local function fovScale(ply, wep)
	local weaponFov = IsValid(wep) and wep.ViewModelFOV or 62

	return math.tan(math.rad(weaponFov / 2)) / math.tan(math.rad(math.Clamp(ply:GetFOV(), 20, 150) / 2))
end


local function startInEye(s, eye, k)
	if not s.start then return end

	local m = P.mulM(P.invM(eye), s.start)

	m.P = { m.P[1], m.P[2] * k, m.P[3] * k }
	if m.P[1] < 6 then m.P[1] = 6 end

	return m
end


function C.DrawFirst(ply, wep)
	local s = C.State(ply)
	if not s.carrying and not s.release then return end

	local angles = EyeAngles()
	local eye = fromAngles(EyePos(), angles)
	local k = fovScale(ply, wep)
	local start = not s.release and startInEye(s, eye, k) or nil
	local release = s.release


	if release and release.place then
		local m = P.mulM(P.invM(eye), release.place.m)
		local size = release.place.size

		m.P = { math.max(8, m.P[1]), m.P[2] * k, m.P[3] * k }
		release = { t = release.t, push = release.push, target = m, size = { size[1] * k, size[2] * k, size[3] * k } }
	end

	local log, size, held

	C.DrawArms(ply, function(offsets)
		local bones

		bones, log, size, held = P.SolveFirst(s.release and 9 or s.t, s.weight, start, sway(s, ply, angles), release, offsets, k, itemOf(s.kind))

		return bones
	end, eye, angles)


	if held and (s.carrying or release and release.target) then drawItem(s, P.mulM(eye, log), size) end
end


function C.HandStart(ply)
	local c, eye = P.Items.log.First.Center, EyeAngles()
	local k = fovScale(ply, ply:GetActiveWeapon())
	local pos = EyePos() + eye:Forward() * c[1] - eye:Right() * (c[2] / k) + eye:Up() * (c[3] / k - P.Items.log.half)

	return pos, Angle(0, eye.y + 90, 0)
end


function C.View(ply, pos, angles, fov)
	local s = C.State(ply)

	if s.carrying and s.start then
		local t = s.t / P.Slow(s.weight)
		if t > P.Times.Settle then return pos, angles, fov end

		local to = toVector(s.start.P) - pos
		local distance = to:Length()
		local lean = P.Lean(t, distance)

		if lean > 0.1 then
			local target = pos + to:GetNormalized() * lean
			local tr = util.TraceHull({ start = pos, endpos = target, mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), filter = ply, mask = MASK_SOLID_BRUSHONLY })

			pos = tr.StartSolid and pos or tr.HitPos
		end


		local tug = math.max(0, 1 - math.abs(t - P.Times.Grab) / 0.1)
		local drop = math.max(0, t - P.Times.Lift + 0.08)

		angles = Angle(angles.p + tug * 0.8 + math.exp(-drop * 7) * math.sin(drop * 14) * (drop > 0 and 1.1 or 0), angles.y, angles.r + tug * 0.6)
	elseif s.release and s.release.place then

		local to = toVector(s.release.place.m.P) - pos
		local lean = P.PlaceLean(s.release.t, to:Length())

		if lean > 0.1 then
			local tr = util.TraceHull({ start = pos, endpos = pos + to:GetNormalized() * lean, mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), filter = ply, mask = MASK_SOLID_BRUSHONLY })

			pos = tr.StartSolid and pos or tr.HitPos
		end
	elseif s.release and not s.release.push then
		pos = pos - Vector(0, 0, 5 * P.ReleaseBend(s.release.t, 1))
	end

	return pos, angles, fov
end




local function poseBody(ply)
	local s = ply.FWCarryState
	if not s or not ply:Alive() then return end

	s.body = nil
	if not s.carrying and not s.release then return end
	if EyePos():DistToSqr(ply:GetPos()) > FAR then return end
	if ply:InVehicle() then return end

	local body = skeleton(ply)
	local worlds = body and worldsOf(ply, body)
	if not worlds then return end

	local offsets = body.offsets
	local front = Angle(0, ply:EyeAngles().y, 0):Forward()
	local release = s.release

	if release and release.place then release = { t = release.t, push = release.push, target = release.place.m, size = release.place.size } end

	local changed, log, size, held = P.PoseBody(body, worlds, { front.x, front.y, 0 },
		{ t = release and 9 or s.t, weight = s.weight, item = itemOf(s.kind), start = not release and s.start or nil, release = release },
		function(name) return offsets[name] end)

	if not changed then return end

	applyBones(ply, changed)
	s.body = { log = log, size = size, held = held and (s.carrying or release and release.target ~= nil), at = RealTime() }
end


local function idle(ply)
	local s = ply.FWCarryState

	return s ~= nil and not s.carrying and not s.release and ply:GetNWString("FW.Carry", "") == "" and ply:GetNWFloat("FW.CarryEnd", 0) == s.finish
end

hook.Add("PrePlayerDraw", "ForestWorks.CarryPose", function(ply)
	if ply:GetNWFloat("FW.CarryAt", 0) <= 0 or idle(ply) then return end

	local s = C.State(ply)

	if not s.carrying and not s.release or EyePos():DistToSqr(ply:GetPos()) > FAR or not skeleton(ply) then
		C.BoneUnhook(ply, "carry")

		return
	end

	C.BoneHook(ply, "carry", poseBody)
	if C.SetupBonesOnce(ply) then C.BoneCheck(ply, "carry") end
end)


local SHOULDER = "ValveBiped.Bip01_R_Clavicle"
local CARRY_MUL = Vector(0.85, 0.8, 0.8)

hook.Add("PostPlayerDraw", "ForestWorks.Carry", function(ply)
	if ply:GetNWFloat("FW.CarryAt", 0) <= 0 or idle(ply) or not ply:Alive() then return end
	if EyePos():DistToSqr(ply:GetPos()) > FAR then return end

	local s = C.State(ply)
	if not s.carrying and not s.release then return end

	if s.body and RealTime() - s.body.at < 0.25 then
		if s.body.held then drawItem(s, s.body.log, s.body.size) end

		return
	end

	if not s.carrying then return end

	local bone = ply:LookupBone(SHOULDER)
	local matrix = bone and ply:GetBoneMatrix(bone)
	local base = matrix and matrix:GetTranslation() or ply:GetPos() + Vector(0, 0, 58)
	local yaw = Angle(0, ply:EyeAngles().y, 0)

	V.Draw(V.Shared(VISUALS[s.kind]), base + yaw:Right() * 7 + Vector(0, 0, 3), yaw, { mul = CARRY_MUL, species = s.species })
end)


hook.Add("PostDrawOpaqueRenderables", "ForestWorks.CarryFirstPerson", function(depth, skybox)
	if depth or skybox then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or ply:ShouldDrawLocalPlayer() or not FW.IsCarrying(ply) or not ply:Alive() then return end

	local wep = ply:GetActiveWeapon()
	if IsValid(wep) and wep:GetClass() == "fw_carry" then return end

	local s = C.State(ply)
	if lifting(s) then

		s.begin = CurTime()
		drawItem(s, s.start, { 1, 1, 1 })

		return
	end

	local yaw = Angle(0, EyeAngles().y, 0)

	V.Draw(V.Shared(VISUALS[s.kind]), EyePos() + yaw:Forward() * 16 + yaw:Right() * 17 - Vector(0, 0, 20), yaw, { mul = CARRY_MUL, species = s.species })
end)

