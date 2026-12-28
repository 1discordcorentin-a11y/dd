-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/shared/sh_main.lua
local CFG = Aeris.Balloon.Config

local BALLOON_CLASS = "ent_aeris_balloon"
local KEPT_BUTTONS = bit.bor(IN_JUMP, IN_USE)
local SIGN_BACK, SIGN_SIDE = 40, 58
local CLOUD_HALF_HEIGHT = 130
local CLOUD_EYE = 60
local CLOUD_FADE, CLOUD_FULL = 2.4, 0.8

Aeris.Balloon.States = {IDLE = 0, BOARDING = 1, FLYING = 2}

local STATES = Aeris.Balloon.States

function Aeris.Balloon.GetMap()
	return CFG.Maps[game.GetMap()]
end

function Aeris.Balloon.GetDock(line, index)
	return Aeris.Balloon.GetMap().Lines[line][index]
end

function Aeris.Balloon.GetRide(ply)
	local balloon = ply:GetParent()

	return IsValid(balloon) and balloon:GetClass() == BALLOON_CLASS and balloon or nil
end

function Aeris.Balloon.IsAboard(ply)
	return Aeris.Balloon.GetRide(ply) ~= nil
end

function Aeris.Balloon.GetYaw(dock)
	return (dock.stand - dock.pos):Angle().y
end

function Aeris.Balloon.GetSignPlace(dock)
	local yaw = Aeris.Balloon.GetYaw(dock)
	local ang = Angle(0, yaw, 0)

	return dock.stand + ang:Forward() * SIGN_BACK + ang:Right() * SIGN_SIDE, ang
end

function Aeris.Balloon.GetDuration(line)
	local docks = Aeris.Balloon.GetMap().Lines[line]

	return docks[1].time + docks[2].time
end

function Aeris.Balloon.GetFlightTime(balloon)
	return (CurTime() - balloon:GetStamp()) * balloon:GetRate()
end

function Aeris.Balloon.GetTimeLeft(balloon)
	local left = Aeris.Balloon.GetDuration(balloon:GetLine()) - Aeris.Balloon.GetFlightTime(balloon)

	return math.max(left / balloon:GetRate(), 0)
end

local function getSkyPlace(dock, fraction)
	local eased = 1 - math.cos(fraction * math.pi / 2)
	local pos = dock.pos + dock.drift * eased ^ 2
	pos.z = Lerp(eased, dock.pos.z, dock.transferZ)

	return pos
end

local function getCraterPlace(dock, fraction)
	local path, time = CFG.CraterPath, fraction * dock.time
	local lift = path.Lift * math.ease.InOutQuad(math.Clamp(time / path.LiftTime, 0, 1))
	local slide = math.ease.InOutQuad(math.Clamp((time - path.SlideStart) / path.SlideTime, 0, 1))
	local dive = math.Clamp((time - path.DiveStart) / (dock.time - path.DiveStart), 0, 1)
	local depth = (dock.pos.z + path.Lift - dock.transferZ) * (1 - math.cos(dive * math.pi / 2))

	return dock.pos + dock.slide * slide + Vector(0, 0, lift - depth)
end

local function getPlace(dock, fraction)
	fraction = math.Clamp(fraction, 0, 1)

	return dock.slide and getCraterPlace(dock, fraction) or getSkyPlace(dock, fraction)
end

function Aeris.Balloon.GetTransferPos(dock)
	return getPlace(dock, 1)
end

function Aeris.Balloon.GetLeg(line, from, flightTime)
	local start = Aeris.Balloon.GetDock(line, from)
	if flightTime < start.time then return start, flightTime / start.time, start.time - flightTime end

	local goal = Aeris.Balloon.GetDock(line, 3 - from)
	local since = flightTime - start.time

	return goal, 1 - since / goal.time, since
end

function Aeris.Balloon.GetFlightPlace(line, from, flightTime)
	local dock, fraction = Aeris.Balloon.GetLeg(line, from, flightTime)

	return getPlace(dock, fraction), Aeris.Balloon.GetYaw(dock)
end

function Aeris.Balloon.GetCloud(balloon)
	if balloon:GetState() ~= STATES.FLYING then return 0, 0 end

	local dock, _, gap = Aeris.Balloon.GetLeg(
		balloon:GetLine(), balloon:GetDock(), Aeris.Balloon.GetFlightTime(balloon)
	)
	local near = math.Clamp((CLOUD_FADE - gap) / (CLOUD_FADE - CLOUD_FULL), 0, 1)
	if not dock.layerZ then return near, near end

	local depth = dock.layerZ + CLOUD_HALF_HEIGHT - balloon:GetPos().z - CLOUD_EYE

	return math.max(math.Clamp(depth / (CLOUD_HALF_HEIGHT * 2), 0, 1), near), near
end

function Aeris.Balloon.FindDock(ply)
	local map = Aeris.Balloon.GetMap()
	if not map then return end

	local pos = ply:GetPos()
	for line, docks in ipairs(map.Lines) do
		for index, dock in ipairs(docks) do
			local isHigh = math.abs(pos.z - dock.stand.z) > CFG.ReachHeight
			local isNear = pos:Distance2DSqr(dock.stand) < CFG.StandRange ^ 2
				or pos:Distance2DSqr(dock.pos) < CFG.BasketRange ^ 2
			if not isHigh and isNear then return line, index end
		end
	end
end

hook.Add("StartCommand", "aeris/balloon/hold-passengers", function(ply, cmd)
	local balloon = Aeris.Balloon.GetRide(ply)
	if not balloon then return end

	if SERVER then Aeris.Balloon:ReadButtons(ply, balloon, cmd:GetButtons()) end
	cmd:SetButtons(CLIENT and bit.band(cmd:GetButtons(), KEPT_BUTTONS) or 0)
	cmd:ClearMovement()
end)

hook.Add("CalcMainActivity", "aeris/balloon/standing-pose", function(ply)
	if ply.seqOverride or not Aeris.Balloon.IsAboard(ply) then return end

	return ACT_MP_STAND_IDLE, -1
end)

