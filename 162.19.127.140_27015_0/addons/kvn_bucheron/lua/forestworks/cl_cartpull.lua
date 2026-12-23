-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_cartpull.lua






local FW = ForestWorks
local P, Q, C = FW.CarryPose, FW.PullPose, FW.Carry

FW.CartPullView = FW.CartPullView or {}
local X = FW.CartPullView

local FAR = 1500 * 1500

function X.Cart(ply)
	local cart = ply:GetNWEntity("FW.Pulling", NULL)

	return IsValid(cart) and cart:GetClass() == "fw_log_cart" and cart or nil
end


local function poseOf(cart)
	if cart.ViewPose then return cart:ViewPose() end

	return cart:GetPos(), cart:GetAngles()
end

local function barOf(cart)
	local frame = C.FromAngles(poseOf(cart))

	return Q.Bar(frame.P, frame)
end


local function motion(ply, cart)
	local s = ply.FWPullState or { speed = 0 }
	ply.FWPullState = s

	if s.frame ~= FrameNumber() then
		s.frame = FrameNumber()

		local dt = math.Clamp(FrameTime(), 0.001, 0.1)
		local speed = ply:IsOnGround() and math.Clamp(ply:GetVelocity():Length2D() / 120, 0, 1) or 0

		s.speed = Lerp(1 - math.exp(-dt * 6), s.speed, speed)
	end

	local front = Angle(0, ply:EyeAngles().y, 0):Forward()
	local toCart = poseOf(cart) - ply:GetPos()
	toCart.z = 0
	toCart:Normalize()

	return s.speed, math.Clamp(-front:Dot(toCart), 0, 1), front
end




local function posePull(ply)
	local cart = X.Cart(ply)
	if not cart or not ply:Alive() or ply:InVehicle() then return end
	if FW.IsCarrying(ply) then return end
	if EyePos():DistToSqr(ply:GetPos()) > FAR then return end

	local body = C.Skeleton(ply)
	local worlds = body and C.WorldsOf(ply, body)
	if not worlds then return end

	local speed, _, front = motion(ply, cart)

	local away = 0.6
	local offsets = body.offsets
	local bar = barOf(cart)
	local f = { front.x, front.y, 0 }


	local s = ply.FWPullState
	local want = Q.HandWeights(Q.BarAngle(bar, C.FromAngles(ply:GetPos() + Vector(0, 0, 56), angle_zero).P, f))

	s.hands = s.hands or { L = want.L, R = want.R }
	if s.handFrame ~= FrameNumber() then
		s.handFrame = FrameNumber()

		local dt = math.Clamp(FrameTime(), 0.001, 0.1)
		for side, w in pairs(want) do s.hands[side] = math.Approach(s.hands[side], w, dt * 3.5) end
	end

	local changed = Q.PoseBody(body, worlds, f, { bar = bar, speed = speed, away = away, hands = s.hands }, function(name) return offsets[name] end)

	if changed then C.ApplyBones(ply, changed) end
end

X.PoseBody = posePull

hook.Add("PrePlayerDraw", "ForestWorks.PullPose", function(ply)

	if not X.Cart(ply) or EyePos():DistToSqr(ply:GetPos()) > FAR then
		C.BoneUnhook(ply, "pull")

		return
	end

	C.BoneHook(ply, "pull", posePull)
	if C.SetupBonesOnce(ply) then C.BoneCheck(ply, "pull") end
end)






local function fovScale(ply, wep)
	local weaponFov = IsValid(wep) and wep.ViewModelFOV or 62

	return math.tan(math.rad(weaponFov / 2)) / math.tan(math.rad(math.Clamp(ply:GetFOV(), 20, 150) / 2))
end

function X.DrawFirst(ply, wep)
	local cart = X.Cart(ply)
	if not cart then return end

	local angles = EyeAngles()
	local eye = C.FromAngles(EyePos(), angles)
	local bar = P.mulM(P.invM(eye), barOf(cart))


	if bar.P[1] < 6 then return end



	local s = ply.FWPullFirst or { k = 0 }
	ply.FWPullFirst = s

	local ahead = bar.P[1] / math.max(1, math.sqrt(bar.P[1] ^ 2 + bar.P[2] ^ 2))

	local want = bar.P[1] > 6 and ahead > 0.35 and 1 or 0
	local dt = math.Clamp(FrameTime(), 0.001, 0.1)

	s.k = math.Approach(s.k, want, dt * 4.5)
	if s.k <= 0.001 then return end

	local k = fovScale(ply, wep)
	bar.P = { bar.P[1], bar.P[2] * k, bar.P[3] * k }
	bar.k = k

	C.DrawArms(ply, function(offsets) return (Q.SolveFirst(bar, offsets, s.k)) end, eye, angles)
end

