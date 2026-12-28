-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/client/cl_climb.lua
local tConfig = Aeris.Montures.Config

local UP = Vector(0, 0, 1)
local CROUCH = Vector(3, 5, -8)
local SWING_PELVIS = Vector(-1, -8, 13)
local LEG_BEHIND = Vector(-15, -13, -4)
local LEG_ABOVE = Vector(-15, -1, 10)
local LEG_OVER = Vector(-5, 6, 4)
local LEAP_OUT = 0.9
local LEAP_HEIGHT = 0.7
local GRIP_TIME = 0.22
local SETTLE_START = 0.7
local BOUNCE = 0.7
local RUN_LEAN = 7
local LEAN_SWING = 3
local FOOT_SWING = 2.6
local FOOT_BACK = 1.2
local FOOT_LIFT = 1
local SIDE_DELAY = 0.5

local function Track(flTime, tKeys)
	local iKey = 1
	while iKey < #tKeys - 1 and flTime > tKeys[iKey + 1][1] do
		iKey = iKey + 1
	end

	local tFrom, tTo = tKeys[iKey], tKeys[iKey + 1]
	local tBefore, tAfter = tKeys[iKey - 1], tKeys[iKey + 2]
	local flSpan = tTo[1] - tFrom[1]
	local flPart = math.Clamp((flTime - tFrom[1]) / flSpan, 0, 1)
	local flSquare, flCube = flPart ^ 2, flPart ^ 3

	local value = tFrom[2] * (2 * flCube - 3 * flSquare + 1) + tTo[2] * (3 * flSquare - 2 * flCube)
	if tBefore then
		local flRatio = flSpan / (tTo[1] - tBefore[1])
		value = value + (tTo[2] - tBefore[2]) * (flRatio * (flCube - 2 * flSquare + flPart))
	end
	if tAfter then
		local flRatio = flSpan / (tAfter[1] - tFrom[1])
		value = value + (tAfter[2] - tFrom[2]) * (flRatio * (flCube - flSquare))
	end

	return value
end

local function Mirror(vec)
	return Vector(vec.x, -vec.y, vec.z)
end

function Aeris.Montures:GetSeatedPose(tMount)
	return {
		pelvis = UP * tConfig.PelvisHeight,
		yaw = 0,
		lean = tMount.lean,
		grip = 1,
		settle = 1,
		feet = {L = Mirror(tMount.foot), R = tMount.foot}
	}
end

function Aeris.Montures:GetRidePose(eMount, tMount)
	local tPose = self:GetSeatedPose(tMount)
	local flGait = eMount.AerisMountGait or 0
	local flPhase = eMount:GetCycle() * math.pi * 2
	local flSwing, flBounce = math.sin(flPhase), math.cos(flPhase)

	tPose.pelvis = tPose.pelvis + UP * (BOUNCE * flGait * flBounce)
	tPose.lean = tPose.lean + flGait * (RUN_LEAN + LEAN_SWING * flSwing)
	for sSide, vFoot in pairs(tPose.feet) do
		local flSide = math.sin(flPhase + (sSide == "L" and SIDE_DELAY or 0))
		tPose.feet[sSide] = vFoot + Vector(FOOT_SWING * flSide - FOOT_BACK, 0, FOOT_LIFT * flBounce) * flGait
	end

	return tPose
end

function Aeris.Montures:GetClimbPose(tMount, flClimb, vStand, tFeet)
	local tSeated = self:GetSeatedPose(tMount)
	local vFootL, vFootR = vStand + tFeet.L, vStand + tFeet.R
	local vCrouch = vStand + CROUCH
	local vSwing = tSeated.pelvis + SWING_PELVIS
	local vLeap = Vector(vSwing.x, vStand.y * LEAP_OUT, Lerp(LEAP_HEIGHT, vStand.z, vSwing.z))

	return {
		pelvis = Track(flClimb, {
			{0, vStand},
			{0.25, vCrouch},
			{0.45, vLeap},
			{0.65, vSwing},
			{1, tSeated.pelvis}
		}),
		yaw = Track(flClimb, {{0, 0}, {0.25, 65}, {0.55, 55}, {0.8, 15}, {1, 0}}),
		lean = Track(flClimb, {{0, 0}, {0.25, 22}, {0.6, 30}, {1, tMount.lean}}),
		grip = math.min(flClimb / GRIP_TIME, 1),
		settle = math.Clamp((flClimb - SETTLE_START) / (1 - SETTLE_START), 0, 1),
		feet = {
			L = Track(flClimb, {{0, vFootL}, {0.3, vFootL}, {0.6, tSeated.feet.L}, {1, tSeated.feet.L}}),
			R = Track(flClimb, {
				{0, vFootR},
				{0.3, vFootR},
				{0.5, LEG_BEHIND},
				{0.68, LEG_ABOVE},
				{0.84, LEG_OVER},
				{1, tSeated.feet.R}
			})
		}
	}
end

