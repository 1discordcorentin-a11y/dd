-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cafe/client/cl_hold.lua
local CFG = Aeris.Cafe.Config

local HEAD_BONE = "ValveBiped.Bip01_Head1"
local REST = Vector(11, -3, -13)
local MOUTH = Vector(7.5, -0.5, 0)
local HANDLE = CFG.CupHandle
local WRIST_BACK, WRIST_SIDE = 2.7, 0.9 + HANDLE
local TILT_START, TILT_END = 12, 62
local HEAD_TILT = 14
local FINGER_CURL = 95
local RAISE_TIME = 0.3

local function getHandFrame(ply)
	local vFingers, vPalm, vWrist = Aeris.Phone.Grip:GetHandAxes(ply)
	if not vFingers then return end

	return vWrist + vFingers * WRIST_BACK + vPalm * WRIST_SIDE, vFingers, vPalm
end

function Aeris.Cafe:GetHandCup(ply)
	local vCup, vFingers, vPalm = getHandFrame(ply)
	if not vCup then return end

	return vCup, (-vFingers):AngleEx(vFingers:Cross(vPalm))
end

function Aeris.Cafe:GetTilt(flLift, flLevel)
	return flLift * Lerp(1 - flLevel, TILT_START, TILT_END)
end

local function poseArm(ply)
	local eDrink = ply:GetActiveWeapon()
	if not IsValid(eDrink) or eDrink:GetClass() ~= CFG.Weapon then return end

	local flLift, flLevel = eDrink:GetDrinkState()
	local aAim = Angle(0, ply:GetRenderAngles().y, 0)
	local IK = Aeris.Healer.IK
	IK:Rotate(ply, HEAD_BONE, aAim:Right(), HEAD_TILT * flLift * (1 - flLevel))

	local vHead = Aeris.Phone.Grip.GetBonePos(ply, HEAD_BONE)
	if not vHead then return end

	local vCup = LocalToWorld(LerpVector(flLift, REST, MOUTH), angle_zero, vHead, aAim)
	local aCup = Angle(aAim)
	aCup:RotateAroundAxis(aAim:Right(), Aeris.Cafe:GetTilt(flLift, flLevel))
	local vFingers, vPalm = aCup:Forward(), -aCup:Right()
	local vWrist = vCup - vFingers * WRIST_BACK - vPalm * WRIST_SIDE
	local flWeight = math.ease.OutSine(math.Clamp((RealTime() - ply.tAerisCafeHold.time) / RAISE_TIME, 0, 1))

	IK:Reach(ply, "R", vWrist, flWeight, aAim:Right() * 0.8 - vector_up - aAim:Forward() * 0.3)
	if flWeight == 1 then IK:OrientHand(ply, "R", vFingers, vPalm) end
	IK:Curl(ply, "R", FINGER_CURL)
end

hook.Add("PrePlayerDraw", "aeris/cafe/hold-cup", function(ply)
	local eDrink = ply:GetActiveWeapon()
	local bHolding = IsValid(eDrink) and eDrink:GetClass() == CFG.Weapon and Aeris.Phone.Grip:HasHand(ply)
	local sModel = bHolding and ply:GetModel() or nil
	local tHold = ply.tAerisCafeHold
	if (tHold and tHold.model) == sModel then return end

	if tHold then ply:RemoveCallback("BuildBonePositions", tHold.callback) end
	ply.tAerisCafeHold = sModel and {
		model = sModel,
		time = RealTime(),
		callback = ply:AddCallback("BuildBonePositions", poseArm)
	}
end)

hook.Add("PreDrawPlayerHands", "aeris/cafe/toon-hands", function(eHands, _, ply, eWeapon)
	if eWeapon:GetClass() == CFG.Weapon then Aeris.PoliceStun.PaintHands(eHands, ply) end
end)

hook.Add("PostDrawPlayerHands", "aeris/cafe/toon-hands", function(eHands, _, _, eWeapon)
	if eWeapon:GetClass() == CFG.Weapon then eHands:SetSubMaterial() end
end)

