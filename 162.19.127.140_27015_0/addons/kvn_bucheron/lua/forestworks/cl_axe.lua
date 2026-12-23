-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_axe.lua







local FW = ForestWorks
local V, P, C = FW.Visual, FW.CarryPose, FW.Carry

FW.Axe = FW.Axe or {}
local X = FW.Axe

local T = P.Axe
local FAR = 3000 * 3000
local CLASS = "fw_axe"

local function vec(v) return { v.x, v.y, v.z } end





local HULL_MINS, HULL_MAXS = Vector(-6, -6, -6), Vector(6, 6, 6)

local function aimed(ply)
	local start = ply:GetShootPos()
	local stop = start + ply:GetAimVector() * FW.Config.Harvest.HitRange
	local filter = FW.CutFilter(ply)
	local tr = util.TraceLine({ start = start, endpos = stop, filter = filter, mask = MASK_SHOT_HULL })

	if not IsValid(tr.Entity) then
		local wide = util.TraceHull({ start = start, endpos = stop, filter = filter, mins = HULL_MINS, maxs = HULL_MAXS, mask = MASK_SHOT_HULL })
		if IsValid(wide.Entity) or not tr.Hit then tr = wide end
	end

	local ent = tr.Entity
	local class = IsValid(ent) and ent:GetClass()

	return tr.Hit and tr.HitPos or nil, class == "fw_tree" or class == "fw_fallen_tree", ent
end




function X.State(wep)
	local s = wep.FWAxeState
	local now = CurTime()
	local at = wep:GetSwingAt()

	if not s then
		s = { at = at, begin = now - 60, kind = 1, rate = 1, t = 60, run = 0 }
		wep.FWAxeState = s
	end

	local owner = wep:GetOwner()

	if at > s.at + 0.02 then

		s.from = { first = X.Pose(s, "first"), body = X.Pose(s, "body") }
		s.at, s.begin = at, now - at < 2 and now or at
		s.kind = math.Clamp(wep:GetSwingKind(), 1, 4)
		s.rate = math.Clamp(wep:GetSwingDelay(), 0.2, 2) / T.Cycle
		s.hit, s.wood, s.aim, s.landed, s.pulled, s.eye, s.run = nil, nil, nil, nil, nil, nil, 0
		s.target, s.whoosh = nil, nil
	end

	s.t = (now - s.begin) / s.rate


	if owner == LocalPlayer() and not s.whoosh and s.t >= T.Hit * 0.42 and s.t < T.Hit and FW.LocalChop() then
		s.whoosh = true
		FW.SwingSound(owner)
	end

	if IsValid(owner) and owner:IsPlayer() and s.t < T.Done and not s.landed then
		s.aim, s.wood, s.target = aimed(owner)

		if s.t >= T.Hit then
			s.landed, s.hit = true, s.aim ~= nil

			if owner == LocalPlayer() then
				s.eye = EyeAngles()


				if s.wood and IsValid(s.target) and FW.LocalChop() and s.begin > CurTime() - 2 then
					local max = FW.Config.Chopping.Rhythm.Max
					local crisp = (wep:GetStreak() or 1) >= max - 1 and wep:GetResultTime() > CurTime() - wep:AttackDelay() - FW.Config.Chopping.Rhythm.Window
					local tree = s.target:GetClass() == "fw_tree"



					local species = isfunction(s.target.GetSpecies) and s.target:GetSpecies() or ""

					FW.ChopSound(s.target, crisp, species, tree and FW.FellProgress(s.target) or 0)
				end
			end
		end
	end


	if s.landed and s.hit and s.wood and not s.pulled and s.t >= T.Stick then
		s.pulled = true
		if s.t < T.Done then FW.Emit(wep, "ChopPull", 58, math.random(112, 128), 0.16) end
	end

	return s
end

local function runWeight(s, ply)
	local frame = FrameNumber()

	if s.runFrame ~= frame then
		s.runFrame = frame

		local fast = s.t >= T.Done and IsValid(ply) and ply:IsOnGround() and ply:GetVelocity():Length2D() > (ply.GetWalkSpeed and ply:GetWalkSpeed() or 200) * 1.15

		s.run = math.Approach(s.run or 0, fast and 1 or 0, FrameTime() * 4.5)
	end

	return P.ease(s.run or 0)
end


function X.Pose(s, set)
	local pose = P.AxeFrame(set, s.kind, s.t, s.hit, s.from and s.from[set])
	local run = s.t >= T.Done and P.ease(s.run or 0) or 0

	return run > 0 and P.AxeMix(pose, P.AxeSets[set].run, run) or pose
end






function X.Draw(wep, m, sunk)
	local visual = V.Shared(wep:TierDef().model)
	local piece = visual and visual.pieces[1]
	if not piece then return end

	local at = P.add(P.mad(P.mad(m.P, m.X, piece.pivot.x), m.Y, piece.pivot.y), P.mul(m.Z, piece.pivot.z - piece.anchor.z))

	local clip = sunk and sunk > 0.05

	if clip then
		local normal = C.ToVector(P.mul(m.X, -1))
		local edge = C.ToVector(P.add(m.P, P.add(P.mul(m.X, 6.1 - sunk), P.mul(m.Z, T.Head))))

		clip = { old = render.EnableClipping(true) }
		render.PushCustomClipPlane(normal, normal:Dot(edge))
	end

	V.Draw(visual, C.ToVector(at), C.ToAngles(m))

	if clip then
		render.PopCustomClipPlane()
		render.EnableClipping(clip.old)
	end
end


local TRAIL = 7

local function drawTrail(s, eye, shift)
	if s.t < T.Wind + 0.045 or s.t > T.Hit + 0.035 then return end

	local last

	for k = 0, TRAIL do
		local t = s.t - k * 0.0065
		if t < T.Wind + 0.02 then break end

		local pose = P.AxeFrame("first", s.kind, math.min(t, T.Hit), true, s.from and s.from.first)
		local m = P.AxeOrigin(pose.m)
		if shift then m = P.mulM(shift, m) end
		m = P.mulM(eye, m)

		local top = C.ToVector(P.add(m.P, P.add(P.mul(m.X, 5.6), P.mul(m.Z, 31))))
		local low = C.ToVector(P.add(m.P, P.add(P.mul(m.X, 5.4), P.mul(m.Z, 23))))

		if last then
			local alpha = 26 * (1 - k / TRAIL)

			render.SetColorMaterial()
			render.DrawQuad(last.top, top, low, last.low, Color(235, 240, 245, alpha))
			render.DrawQuad(last.low, low, top, last.top, Color(235, 240, 245, alpha))
		end

		last = { top = top, low = low }
	end
end




local CENTER = { 26, -6, -2 }

function X.DrawFirst(ply, wep)
	local s = X.State(wep)
	local now = RealTime()

	runWeight(s, ply)


	if not s.seen or now - s.seen > 0.3 then s.deploy = now end
	s.seen = now

	local angles = EyeAngles()
	local eye = C.FromAngles(EyePos(), angles)
	local pose = X.Pose(s, "first")
	local rise = P.span(now - s.deploy, 0, 0.45)

	if rise < 1 then pose = P.AxeMix(P.AxeSets.first.down, pose, rise) end


	local busy = s.t < T.Done and P.span(s.t, 0, T.Wind) * (1 - P.span(s.t, T.Stick, T.Done)) or 0
	local shift = P.blend(C.Sway(s, ply, angles, CENTER), P.identity({ 0, 0, 0 }), busy * 0.85)


	if s.hit and s.eye and s.t > T.Hit and s.t < T.Pull then
		local k = 1 - P.span(s.t, T.Stick - 0.02, T.Pull)
		local yaw = math.rad(math.Clamp(math.AngleDifference(angles.y, s.eye.y), -7, 7)) * k
		local pitch = math.rad(math.Clamp(math.AngleDifference(angles.p, s.eye.p), -6, 6)) * k
		local lock = P.spin(P.spin(P.identity({ 0, 0, 0 }), { 0, 0, 1 }, -yaw), { 0, 1, 0 }, -pitch)

		shift = P.mulM(lock, shift)
	end

	pose = { m = P.mulM(shift, pose.m), s = pose.s }

	C.DrawArms(ply, function(offsets) return P.SolveAxe(pose, offsets) end, eye, angles)

	local sunk = s.hit and s.wood and s.t >= T.Hit and 2.6 * (1 - P.span(s.t, T.Stick, T.Stick + 0.07)) or 0

	X.Draw(wep, P.mulM(eye, P.AxeOrigin(pose.m)), sunk)
	drawTrail(s, eye, shift)
end


function X.View(wep, pos, angles, fov)
	local s = X.State(wep)
	if s.t >= T.Done + 0.2 then return pos, angles, fov end

	local p, y, r, forward = P.AxeView(s.kind, s.t, s.hit)
	local dir = angles:Forward()

	if forward > 0 then

		local tr = util.TraceHull({ start = pos, endpos = pos + dir * forward, mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), filter = LocalPlayer(), mask = MASK_SOLID })

		pos = tr.StartSolid and pos or tr.HitPos
	else
		pos = pos + dir * forward
	end

	return pos, Angle(angles.p + p, angles.y + y, angles.r + r), fov
end




local function axeOf(ply)
	local wep = ply:GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == CLASS and wep.GetSwingKind and wep or nil
end

local function carrying(ply)
	local s = ply.FWCarryState

	return FW.IsCarrying(ply) or s and (s.carrying or s.release) and true or false
end

local function poseBody(ply)
	local wep = ply:Alive() and axeOf(ply)
	local s = wep and wep.FWAxeState
	if not s then return end

	s.body = nil

	if carrying(ply) or ply:InVehicle() or EyePos():DistToSqr(ply:GetPos()) > FAR then return end

	local body = C.Skeleton(ply)
	local worlds = body and C.WorldsOf(ply, body)
	if not worlds then return end

	local offsets = body.offsets
	local front = Angle(0, ply:EyeAngles().y, 0):Forward()
	local changed, axe = P.PoseAxeBody(body, worlds, { front.x, front.y, 0 },
		{ pose = X.Pose(s, "body"), kind = s.kind, t = s.t, hit = s.hit, busy = s.t < T.Done, aim = s.aim and vec(s.aim) or nil },
		function(name) return offsets[name] end)

	if not changed then return end

	C.ApplyBones(ply, changed)
	s.body, s.bodyAt = axe, RealTime()
end

hook.Add("PrePlayerDraw", "ForestWorks.AxePose", function(ply)
	local wep = axeOf(ply)


	if not wep or not ply:Alive() or carrying(ply) or EyePos():DistToSqr(ply:GetPos()) > FAR then
		C.BoneUnhook(ply, "axe")

		return
	end

	local s = X.State(wep)
	runWeight(s, ply)

	if not C.Skeleton(ply) then

		if s.gesture ~= s.at then
			if s.gesture and s.t < 0.3 then ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, true) end
			s.gesture = s.at
		end

		C.BoneUnhook(ply, "axe")

		return
	end

	C.BoneHook(ply, "axe", poseBody)
	if C.SetupBonesOnce(ply) then C.BoneCheck(ply, "axe") end
end)

hook.Add("PostPlayerDraw", "ForestWorks.Axe", function(ply)
	local wep = axeOf(ply)
	local s = wep and ply:Alive() and not carrying(ply) and wep.FWAxeState

	if s and s.body and RealTime() - s.bodyAt < 0.25 then X.Draw(wep, s.body) end
end)


function X.Held(wep)
	local s = wep.FWAxeState

	return s and s.body and RealTime() - (s.bodyAt or 0) < 0.25 or false
end

