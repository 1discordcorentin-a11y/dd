-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/client/cl_carrier.lua
local CFG = Aeris.Balloon.Config.Carrier
local STATES = Aeris.Balloon.States

local HOVER_SEQUENCE = "Idle"
local GRIP_CYCLE = 0.367
local FLAP_CYCLE = 0.2
local FLAP_LEVEL, FLAP_PITCH = 70, 70
local RATE_CHANGE = 0.4
local MOTION_STEP = 0.05
local LEAN_CHANGE = 6
local FEET = {
	{side = "L", grip = Vector(0.94, 1.38, -9.49)},
	{side = "R", grip = Vector(0.87, -1.17, -9.84)}
}

local function getHeading(balloon)
	local index, state = balloon:GetDock(), balloon:GetState()
	local dock = Aeris.Balloon.GetDock(balloon:GetLine(), index)
	if state == STATES.FLYING then
		local leg = Aeris.Balloon.GetLeg(balloon:GetLine(), index, Aeris.Balloon.GetFlightTime(balloon))
		local path = leg.slide or leg.drift
		if leg == dock then return path:Angle().y, leg end
		if Aeris.Balloon.GetTimeLeft(balloon) > CFG.TurnTime then return (-path):Angle().y, leg end

		return Aeris.Balloon.GetYaw(leg), leg
	end

	local isLeaving = state == STATES.BOARDING and balloon:GetStamp() - CurTime() < CFG.TurnTime
	if isLeaving then return (dock.slide or dock.drift):Angle().y, dock end

	return Aeris.Balloon.GetYaw(dock), dock
end

local function getMotion(balloon)
	if balloon:GetState() ~= STATES.FLYING then return CFG.Rates.dock, 0 end

	local line, from, time = balloon:GetLine(), balloon:GetDock(), Aeris.Balloon.GetFlightTime(balloon)
	local step = Aeris.Balloon.GetFlightPlace(line, from, time + MOTION_STEP)
		- Aeris.Balloon.GetFlightPlace(line, from, time)
	local speed = step:Length2D() / MOTION_STEP

	return step.z > 0 and CFG.Rates.rise or CFG.Rates.sink, math.min(speed / CFG.FullSpeed, 1) * CFG.Lean
end

local function turn(carrier, heading, leg)
	if carrier.leg ~= leg and carrier.leg ~= nil and carrier.isFlying or not carrier.yaw then
		carrier.yaw, carrier.spin = heading, 0
	end

	local time = math.min(FrameTime(), MOTION_STEP)
	local gap = math.AngleDifference(heading, carrier.yaw)
	carrier.leg = leg
	carrier.spin = carrier.spin + (gap * CFG.TurnSpeed ^ 2 - carrier.spin * CFG.TurnSpeed * 2) * time
	carrier.yaw = carrier.yaw + carrier.spin * time
end

local function flap(balloon, carrier)
	if balloon:GetPos():DistToSqr(EyePos()) > CFG.SoundRange ^ 2 then return end

	local volume = carrier.isFlying and CFG.FlapVolume or CFG.DockVolume
	balloon:EmitSound(Aeris.Footsteps.ResolveFlyPath(), FLAP_LEVEL, FLAP_PITCH, volume, CHAN_BODY)
end

function Aeris.Balloon.UpdateCarrier(balloon)
	local carrier = balloon.carrier
	carrier.isFlying = balloon:GetState() == STATES.FLYING
	turn(carrier, getHeading(balloon))

	local rate, lean = getMotion(balloon)
	carrier.rate = math.Approach(carrier.rate, rate, FrameTime() * RATE_CHANGE)
	carrier.lean = math.Approach(carrier.lean, lean, FrameTime() * LEAN_CHANGE)

	local cycle = carrier.cycle + FrameTime() * carrier.rate / CFG.FlapTime
	if carrier.cycle < FLAP_CYCLE and cycle >= FLAP_CYCLE then flap(balloon, carrier) end
	carrier.cycle = cycle % 1
end

local function readFeet(bird)
	bird:SetPos(vector_origin)
	bird:SetAngles(angle_zero)
	bird:SetCycle(GRIP_CYCLE)
	bird:SetupBones()

	local feet = {}
	for _, foot in ipairs(FEET) do
		local bone = bird:LookupBone(foot.side .. "Foot")
		if not bone then continue end

		local inverse, toes = bird:GetBoneMatrix(bone):GetInverse(), {}
		for toe = 0, bird:GetBoneCount() - 1 do
			if bird:GetBoneName(toe):StartsWith(foot.side .. "Toe") then
				toes[#toes + 1] = {bone = toe, place = inverse * bird:GetBoneMatrix(toe)}
			end
		end
		feet[#feet + 1] = {bone = bone, grip = foot.grip, toes = toes}
	end

	return feet
end

local function closeTalons(bird, feet)
	for _, foot in ipairs(feet) do
		local base = bird:GetBoneMatrix(foot.bone)
		if not base then continue end

		for _, toe in ipairs(foot.toes) do bird:SetBoneMatrix(toe.bone, base * toe.place) end
	end
end

local function makeModel(path)
	local model = ClientsideModel(path, RENDERGROUP_OTHER)
	model:SetNoDraw(true)

	return model
end

local function prepare(carrier)
	if IsValid(carrier.bird) then return end

	local bird = makeModel(CFG.Model)
	bird:SetModelScale(CFG.Scale)
	bird:ResetSequence(HOVER_SEQUENCE)
	carrier.bird, carrier.feet = bird, readFeet(bird)
	carrier.perch = makeModel(CFG.PerchModel)
	bird:AddCallback("BuildBonePositions", function() closeTalons(bird, carrier.feet) end)
end

local function hangFrom(bird, feet, spot)
	bird:SetPos(spot)
	bird:SetupBones()

	local grip = bird:GetBoneMatrix(feet[1].bone) * feet[1].grip + bird:GetBoneMatrix(feet[2].bone) * feet[2].grip
	bird:SetPos(spot * 2 - grip / 2)
	bird:InvalidateBoneCache()
	bird:SetupBones()
end

function Aeris.Balloon.DrawCarrier(balloon, ang)
	local carrier = balloon.carrier
	if not carrier.yaw then return end

	prepare(carrier)
	local bird, perch = carrier.bird, carrier.perch
	if #carrier.feet < #FEET then return end

	local up = ang:Up()
	local spot = balloon:GetPos() + up * CFG.PerchHeight
	local facing = Angle(ang)
	facing:RotateAroundAxis(up, carrier.yaw - ang.y)
	perch:SetPos(spot)
	perch:SetAngles(facing)
	perch:DrawModel()

	facing:RotateAroundAxis(facing:Right(), -carrier.lean)
	bird:SetAngles(facing)
	bird:SetCycle(carrier.cycle)
	hangFrom(bird, carrier.feet, spot)
	bird:DrawModel()
end

function Aeris.Balloon.RemoveCarrier(balloon)
	SafeRemoveEntity(balloon.carrier.bird)
	SafeRemoveEntity(balloon.carrier.perch)
end

