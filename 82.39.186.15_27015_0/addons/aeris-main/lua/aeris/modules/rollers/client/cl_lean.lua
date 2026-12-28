-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/client/cl_lean.lua
local tConfig = Aeris.Rollers.Config

local MIN_FRAME_TIME = 0.0001
local DEG_TO_RAD = math.pi / 180
local ZERO_ANGLE = Angle(0, 0, 0)

local tState = setmetatable({}, {__mode = "k"})

local function getBones(ply, tData)
	local sModel = ply:GetModel()
	if tData.model == sModel then return tData.bones end

	tData.model = sModel
	tData.bones = {}
	for _, tBone in ipairs(tConfig.LeanBones) do
		local iBone = ply:LookupBone(tBone.name)
		if iBone then
			tData.bones[#tData.bones + 1] = {iBone, tBone.share}
		end
	end

	return tData.bones
end

local function applyRoll(ply, tData, flRoll)
	local tBones = getBones(ply, tData)
	for _, tBone in ipairs(tBones) do
		local ang = Angle(0, 0, 0)
		ang[tConfig.LeanAxis] = flRoll * tBone[2]
		ply:ManipulateBoneAngles(tBone[1], ang)
	end

	tData.applied = true
end

local function reset(ply, tData)
	if tData.applied and IsValid(ply) then
		for _, tBone in ipairs(getBones(ply, tData)) do
			ply:ManipulateBoneAngles(tBone[1], ZERO_ANGLE)
		end
	end

	tData.applied = false
	tData.roll = 0
	tData.rate = 0
	tData.yaw = nil
end

local function canLean(ply)
	if ply:IsDormant() or ply:Alive() == false or ply:InVehicle() then return false end
	if Aeris.Rollers:IsActive(ply) == false or ply:IsOnGround() == false then return false end

	return ply:GetTable().AerisRollersRate ~= nil
end

hook.Add("Think", "Aeris.Rollers:Lean", function()
	local flDelta = math.max(FrameTime(), MIN_FRAME_TIME)

	for _, ply in player.Iterator() do
		local tData = tState[ply]
		if not tData then
			tData = {roll = 0, rate = 0}
			tState[ply] = tData
		end

		if canLean(ply) == false then
			if tData.applied or tData.yaw then
				reset(ply, tData)
			end

			continue
		end

		local vVel = ply:GetVelocity()
		local flSpeed = vVel:Length2D()
		local flTarget = 0

		if flSpeed >= tConfig.LeanMinSpeed then
			local flHeading = math.deg(math.atan2(vVel.y, vVel.x))
			if tData.yaw then
				local flRate = math.AngleDifference(flHeading, tData.yaw) / flDelta
				tData.rate = Lerp(1 - math.exp(-tConfig.LeanSmooth * flDelta), tData.rate, flRate)
			end

			tData.yaw = flHeading

			local flAccel = flSpeed * tData.rate * DEG_TO_RAD
			flTarget = math.Clamp(flAccel * tConfig.LeanScale * tConfig.LeanSign, -tConfig.LeanMax, tConfig.LeanMax)
		else
			tData.yaw = nil
			tData.rate = 0
		end

		tData.roll = Lerp(1 - math.exp(-tConfig.LeanSmooth * flDelta), tData.roll, flTarget)

		if tData.applied or math.abs(tData.roll) > 0.01 then
			applyRoll(ply, tData, tData.roll)
		end
	end
end)

hook.Add("EntityRemoved", "Aeris.Rollers:Lean", function(ent)
	tState[ent] = nil
end)

hook.Add("PlayerDeath", "Aeris.Rollers:Lean", function(ply)
	local tData = tState[ply]
	if tData then
		reset(ply, tData)
	end
end)

