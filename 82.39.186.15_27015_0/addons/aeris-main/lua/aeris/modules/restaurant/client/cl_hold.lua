-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/restaurant/client/cl_hold.lua
local CFG = Aeris.Restaurant.Config

local HEAD_BONE = "ValveBiped.Bip01_Head1"
local WAIST_BONE = "ValveBiped.Bip01_Spine"
local FINGER_BONE = "ValveBiped.Bip01_R_Finger"
local JOINTS = {"", "1", "2"}
local FINGERS = {
	[0] = {Vector(0.75, 0.45, 0.47), Vector(0.85, 0.05, 0.5), Vector(0.93, -0.1, 0.35)},
	[1] = {Vector(0.75, 0, 0.66), Vector(0.45, 0.1, 0.89), Vector(0, 0, 1)},
	[2] = {Vector(0.7, 0.1, 0.7), Vector(0.35, 0.25, 0.9), Vector(-0.1, 0.3, 0.95)},
	[3] = {Vector(0.4, 0.05, 0.9), Vector(-0.5, 0.1, 0.85), Vector(-0.95, 0.1, 0.1)},
	[4] = {Vector(0.3, 0.05, 0.95), Vector(-0.6, 0.1, 0.75), Vector(-1, 0.1, 0)}
}
local WEB = Vector(-0.2, 0.2, 0.18)
local PINCH = Vector(0.17, 0, 0.17)
local PINCH_TO_HEAD = 2.2
local HEAD_TO_TIP = 2.1

local MOUTH = Vector(0.8, -4, 0)
local PLATE_HEIGHT = 1.5
local PLATE = {direction = Vector(0.5, 0.2, -0.8), flat = Vector(0, 1, 0)}
local BITE = {direction = Vector(-0.85, 0.45, 0), flat = Vector(0, -0.5, 0.87)}

local LEAN = 10
local LEAN_MARGIN = 1.3
local LEAN_MAX = 25
local HEAD_TILT = 10
local RISE_START, RISE_TIME = 0.12, 0.33
local FALL_START, FALL_TIME = 0.62, 0.3
local BLEND_TIME = 0.35

local function getLift(ply)
	local phase = (CurTime() - ply:GetNWFloat("Aeris.Restaurant.Start")) / CFG.BiteTime % 1
	local rise = math.Clamp((phase - RISE_START) / RISE_TIME, 0, 1)
	local fall = math.Clamp((phase - FALL_START) / FALL_TIME, 0, 1)

	return math.ease.InOutSine(rise) * (1 - math.ease.InOutSine(fall)), phase > RISE_START and phase < CFG.BiteMoment
end

local function toMatrix(pos, ang)
	local matrix = Matrix()
	matrix:SetTranslation(pos)
	matrix:SetAngles(ang)

	return matrix
end

local function getForkMatrix(pos, direction, flat)
	return toMatrix(pos, flat:Cross(direction):AngleEx(direction))
end

local function getHandMatrix(ply)
	local fingers, palm, wrist = Aeris.Phone.Grip:GetHandAxes(ply)

	return fingers and toMatrix(wrist, fingers:AngleEx(palm))
end

local function toWorldDirection(matrix, offset)
	return matrix:GetForward() * offset.x + matrix:GetRight() * offset.y + matrix:GetUp() * offset.z
end

local function closeFingers(ply, hand)
	for finger, directions in pairs(FINGERS) do
		local current
		for i, joint in ipairs(JOINTS) do
			local bone = FINGER_BONE .. finger .. joint
			local pos = Aeris.Phone.Grip.GetBonePos(ply, bone)
			local nextPos = JOINTS[i + 1] and Aeris.Phone.Grip.GetBonePos(ply, FINGER_BONE .. finger .. JOINTS[i + 1])
			if not pos then break end

			local wanted = toWorldDirection(hand, directions[i])
			current = nextPos and nextPos - pos or current
			Aeris.Healer.IK.Aim(ply, bone, current, wanted)
			current = wanted
		end
	end
end

local function getFork(ply, hand)
	local thumb = Aeris.Phone.Grip.GetBonePos(ply, FINGER_BONE .. "02")
	local index = Aeris.Phone.Grip.GetBonePos(ply, FINGER_BONE .. "12")
	local knuckle = Aeris.Phone.Grip.GetBonePos(ply, FINGER_BONE .. "1")
	if not thumb or not index or not knuckle then return end

	local size = knuckle:Distance(hand:GetTranslation())
	local pinch = (thumb + index) / 2 + toWorldDirection(hand, PINCH) * size
	local direction = (pinch - knuckle - toWorldDirection(hand, WEB) * size):GetNormalized()

	return getForkMatrix(pinch + direction * PINCH_TO_HEAD, direction, hand:GetRight())
end

local function getGoal(ply, dish, ang, lift)
	local bone = ply:LookupBone(HEAD_BONE)
	local head = bone and ply:GetBoneMatrix(bone)
	if not head then return end

	local mouth = head * MOUTH
	local direction = LerpVector(lift, PLATE.direction, BITE.direction):GetNormalized()
	local flat = LerpVector(lift, PLATE.flat, BITE.flat)
	direction:Rotate(ang)
	flat:Rotate(ang)
	local tip = LerpVector(lift, dish:GetPos() + vector_up * PLATE_HEIGHT, mouth)

	return getForkMatrix(tip - direction * HEAD_TO_TIP, direction, flat)
end

local function leanTo(ply, pos, weight, ang)
	local waist = Aeris.Phone.Grip.GetBonePos(ply, WAIST_BONE)
	local shoulder = Aeris.Phone.Grip.GetBonePos(ply, "ValveBiped.Bip01_R_UpperArm")
	local elbow = Aeris.Phone.Grip.GetBonePos(ply, "ValveBiped.Bip01_R_Forearm")
	local wrist = Aeris.Phone.Grip.GetBonePos(ply, "ValveBiped.Bip01_R_Hand")
	if not waist or not shoulder or not elbow or not wrist then return end

	local missing = shoulder:Distance(pos) - shoulder:Distance(elbow) - elbow:Distance(wrist)
	local degrees = math.deg(math.atan(math.max(missing, 0) * LEAN_MARGIN / shoulder:Distance(waist)))
	Aeris.Healer.IK:Rotate(ply, WAIST_BONE, -ang:Right(), math.min(degrees, LEAN_MAX) * weight)
end

local function poseArm(ply)
	local dish = ply:GetNWEntity("Aeris.Restaurant.Dish")
	if not IsValid(dish) then return end

	local IK = Aeris.Healer.IK
	local weight = ply.tAerisMeal.weight
	local lift = getLift(ply)
	local ang = Angle(0, ply:GetRenderAngles().y, 0)
	IK:Rotate(ply, "ValveBiped.Bip01_Spine2", -ang:Right(), LEAN * weight)
	IK:Rotate(ply, HEAD_BONE, -ang:Right(), HEAD_TILT * (1 - lift) * weight)

	local hand = getHandMatrix(ply)
	if not hand then return end

	closeFingers(ply, hand)
	local fork, goal = getFork(ply, hand), getGoal(ply, dish, ang, lift)
	if not fork or not goal then return end

	local target = goal * (fork:GetInverseTR() * hand)
	leanTo(ply, target:GetTranslation(), weight, ang)
	IK:Reach(ply, "R", target:GetTranslation(), weight, ang:Right() - vector_up)

	local now = getHandMatrix(ply)
	IK:OrientHand(
		ply,
		"R",
		LerpVector(weight, now:GetForward(), target:GetForward()):GetNormalized(),
		LerpVector(weight, now:GetUp(), target:GetUp()):GetNormalized()
	)
end

hook.Add("PrePlayerDraw", "aeris/restaurant/hold-fork", function(ply)
	local dish = ply:GetNWEntity("Aeris.Restaurant.Dish")
	local isEating = IsValid(dish) and Aeris.Seats.IsSeated(ply) and Aeris.Phone.Grip:HasHand(ply)
	local model = isEating and ply:GetModel() or nil
	local meal = ply.tAerisMeal
	if (meal and meal.model) ~= model then
		if meal then ply:RemoveCallback("BuildBonePositions", meal.callback) end
		meal = model and {model = model, start = RealTime(), callback = ply:AddCallback("BuildBonePositions", poseArm)}
		ply.tAerisMeal = meal
	end
	if meal then meal.weight = math.min((RealTime() - meal.start) / BLEND_TIME, 1) end
end)

hook.Add("PostPlayerDraw", "aeris/restaurant/draw-fork", function(ply)
	local dish = ply:GetNWEntity("Aeris.Restaurant.Dish")
	if not ply.tAerisMeal or not IsValid(dish) then return end

	local hand = getHandMatrix(ply)
	local fork = hand and getFork(ply, hand)
	if not fork then return end

	local _, isLoaded = getLift(ply)
	Aeris.Restaurant:DrawFork(fork:GetTranslation(), fork:GetAngles(), dish:GetDish(), isLoaded)
end)

