-- oink.industries
-- lua source: lua/sligwolf_addons/westernloco/init.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

local SLIGWOLF_BASECHECK = include("sligwolf_addons/basecheck.lua")

if not SLIGWOLF_BASECHECK then
	return
end

SLIGWOLF_BASECHECK.Addonname = "westernloco"
SLIGWOLF_BASECHECK.RequiredBaseApiVersion = "2.0.6"

if not SLIGWOLF_BASECHECK.CheckBaseAddonExist() then
	return
end

if not SLIGWOLF_ADDON then
	if not SligWolf_Addons.AutoLoadAddon then
		SLIGWOLF_BASECHECK.CheckBaseAddonVersion()
		return SligWolf_Addons.ERROR_BAD_VERSION
	end

	SligWolf_Addons.AutoLoadAddon()
	return
end

local SLIGWOLF_ERROR = SLIGWOLF_BASECHECK.DoRuntimeChecks()
if SLIGWOLF_ERROR then
	return SLIGWOLF_ERROR
end

local CONSTANTS = SligWolf_Addons.Constants
local BASE_ADDON = SligWolf_Addons.BASE_ADDON

local LIBVehicleControl = SligWolf_Addons.VehicleControl
local LIBEntities = SligWolf_Addons.Entities
local LIBVelocity = SligWolf_Addons.Velocity
local LIBCoupling = SligWolf_Addons.Coupling
local LIBPhysics = SligWolf_Addons.Physics
local LIBVehicle = SligWolf_Addons.Vehicle
local LIBRail = SligWolf_Addons.Rail

SLIGWOLF_ADDON.Author = "SligWolf"
SLIGWOLF_ADDON.NiceName = "Western Loco"
SLIGWOLF_ADDON.Version = "2.1.0"

SLIGWOLF_ADDON:LuaInclude("vehicleorder.lua")
SLIGWOLF_ADDON:LuaInclude("sound.lua")
SLIGWOLF_ADDON:LuaInclude("theme.lua")

local components = SLIGWOLF_ADDON:LuaIncludeSimple("vehicleparts.lua")

local steamOffThreshold = LIBVelocity.GetUPSSpeed(20)
local steamOnThreshold = LIBVelocity.GetUPSSpeed(19)

local steamSnd = SLIGWOLF_ADDON:GetSoundScriptName("steam")

local lightTableFront = {
	lights = {
		"^Light_",
		"^Glow_",
	},
	allowMidLights = false,
}

local lightTableBack = {
	lights = {
		"^Light_",
		"^Glow_",
	},
	allowMidLights = false,
}

function SLIGWOLF_ADDON:SetupTrain(vehicle, vat, customProperties)
	local vehicleTable = vehicle:SligWolf_GetTable()
	vehicleTable.vehicleLights = lightTableFront
	vehicleTable.vehicleLightsFront = lightTableFront
	vehicleTable.vehicleLightsBack = lightTableBack

	LIBCoupling.MarkAsTrailerMain(vehicle)

	vat.engine = false
	vat.speed = 0

	vat.sndDrive = self:SoundCreate(vehicle, "drive")
	vat.sndIdle = self:SoundCreate(vehicle, "idle")

	self:SoundEdit(vat.sndDrive, 1)
	self:SoundEdit(vat.sndIdle, 0)

	LIBEntities.CallOnRemove(vehicle, "Stop_Western_Drive_Idle", function()
		self:SoundEdit(vat.sndDrive, 0)
		self:SoundEdit(vat.sndIdle, 0)

		vat.sndDrive = nil
		vat.sndIdle = nil
	end)
end

function SLIGWOLF_ADDON:PostSetupTrain(vehicle, vat)
	vat.partWheelLocoFront = LIBEntities.GetChildFromPath(vehicle, "Bogie_Front/AnimatedWheel")
	vat.partWheelLocoMainSmall = LIBEntities.GetChild(vehicle, "AnimatedWheel_Small")
	vat.partWheelLocoMainBig = LIBEntities.GetChild(vehicle, "AnimatedWheel_Big")
	vat.partWheelTenderFront = LIBEntities.GetChildFromPath(vehicle, "Prop_Tender/AnimatedWheel_Front")
	vat.partWheelTenderBack = LIBEntities.GetChildFromPath(vehicle, "Prop_Tender/AnimatedWheel_Back")

	vat.partBrake = LIBEntities.GetChild(vehicle, "Animatable_Brake")
	vat.partSmokeChimney = LIBEntities.GetChild(vehicle, "Smoke_Chimney")
	vat.partSteam01 = LIBEntities.GetChild(vehicle, "Smoke_Steam01")
	vat.partSteam02 = LIBEntities.GetChild(vehicle, "Smoke_Steam02")

	local ent = LIBEntities.GetChild(vehicle, "Animatable_Bell")
	if IsValid(ent) then
		ent:ActivateAnimation()
	end

	self:SetupVehicleLights(vehicle)
end

function SLIGWOLF_ADDON:SetupWagon(vehicle, vat, customProperties)
	LIBCoupling.MarkAsTrailer(vehicle)

	vat.sndDrive = BASE_ADDON:SoundCreate(vehicle, "wagon.drive")

	self:SoundEdit(vat.sndDrive, 4, 0, 0, 0.7, 0)

	LIBEntities.CallOnRemove(vehicle, "Stop_Western_Wagon_Drive", function(f_ent)
		self:SoundEdit(vat.sndDrive, 0)

		vat.sndDrive = nil
	end)
end

function SLIGWOLF_ADDON:PostSetupWagon(vehicle, vat)
	vat.partWheelBogie01 = LIBEntities.GetChildFromPath(vehicle, "Bogie01/AnimatedWheel")
	vat.partWheelBogie02 = LIBEntities.GetChildFromPath(vehicle, "Bogie02/AnimatedWheel")

	vat.partWheel = LIBEntities.GetChild(vehicle, "AnimatedWheel")
end

function SLIGWOLF_ADDON:SetupBogie(vehicle, vat, customProperties)
	vat.sndDrive = BASE_ADDON:SoundCreate(vehicle, "wagon.drive")

	self:SoundEdit(vat.sndDrive, 4, 0, 0, 0.5, 0)

	LIBEntities.CallOnRemove(vehicle, "Stop_Wagon_Bogie_Drive", function()
		self:SoundEdit(vat.sndDrive, 0)

		vat.sndDrive = nil
	end)
end

function SLIGWOLF_ADDON:PostSetupBogie(vehicle, vat)
	vat.partWheel = LIBEntities.GetChild(vehicle, "AnimatedWheel")
end

function SLIGWOLF_ADDON:SpawnVehicle(ply, vehicle, vat, customProperties)
	if CLIENT then return end

	local componentListName = customProperties.componentListName
	local denyToolReload = vehicle.sligwolf_denyToolReload

	if vehicle.sligwolf_is_westernloco_train then
		self:SetupTrain(vehicle, vat, customProperties)
	elseif vehicle.sligwolf_is_westernloco_wagon then
		self:SetupWagon(vehicle, vat, customProperties)
	elseif vehicle.sligwolf_is_westernloco_bogie then
		self:SetupBogie(vehicle, vat, customProperties)
	end

	self:SetUpVehicleParts(
		vehicle,
		components[componentListName],
		denyToolReload,
		ply
	)
end

function SLIGWOLF_ADDON:SpawnVehicleFinished(vehicle, vat, ply)
	if CLIENT then return end

	if vehicle.sligwolf_is_westernloco_train then
		self:PostSetupTrain(vehicle, vat)
	end

	if vehicle.sligwolf_is_westernloco_wagon then
		self:PostSetupWagon(vehicle, vat)
	end

	if vehicle.sligwolf_is_westernloco_bogie then
		self:PostSetupBogie(vehicle, vat)
	end
end

function SLIGWOLF_ADDON:EngineState(vehicle, vat, engineState)
	if not vehicle.sligwolf_is_westernloco_train then return end

	if engineState == vat.engineOld then
		return
	end

	vat.engineOld = engineState

	if engineState then
		self:SoundEdit(vat.sndIdle, 1)

		vat.partSteam01:TurnOn(true)
		vat.partSteam02:TurnOn(true)

		local smokeChimney = vat.partSmokeChimney
		smokeChimney:TurnOn(true)
		smokeChimney:SetParticleStartAlpha(80)
		smokeChimney:SetParticleEndAlpha(5)
	else
		vat.speed = 0
		self:SoundEdit(vat.sndIdle, 0)

		vat.partSteam01:TurnOn(false)
		vat.partSteam02:TurnOn(false)
		vat.partSmokeChimney:TurnOn(false)
	end
end

function SLIGWOLF_ADDON:SetupVehicleLights(vehicle)
	local lightFront = LIBEntities.GetChild(vehicle, "Light_Front")
	local connector = LIBEntities.GetChild(vehicle, "Connector_Front")

	if IsValid(lightFront) then
		lightFront.sligwolf_linkedConnector = connector
	end

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connector
	end)

	self:LightsUpdateGlows(vehicle)
end

function SLIGWOLF_ADDON:OnPostDisconnectTrailer(VehicleA, VehicleB, Dir)
	local trailerMainA = LIBCoupling.GetTrailerMainVehicle(VehicleA, true)
	local trailerMainB = LIBCoupling.GetTrailerMainVehicle(VehicleB, true)

	self:LightsUpdateGlows(trailerMainA)
	self:LightsUpdateGlows(trailerMainB)
end

function SLIGWOLF_ADDON:OnConnectTrailer(VehicleA, VehicleB, Dir)
	local trailerMainA = LIBCoupling.GetTrailerMainVehicle(VehicleA)
	if not IsValid(trailerMainA) then return end

	self:LightsUpdateGlows(trailerMainA)
end

local function setChimneySmoke(emitter, startAlpha, endAlpha)
	if IsValid(emitter) then
		emitter:SetParticleStartAlpha(startAlpha)
		emitter:SetParticleEndAlpha(endAlpha)
	end
end

function SLIGWOLF_ADDON:TrainSteam(ent, vat)
	local steamOff = LIBVelocity.IsMoving(ent, steamOffThreshold)
	local steamOn = not LIBVelocity.IsMoving(ent, steamOnThreshold)

	local steamActive = vat.steamActive or false

	if steamOff and steamActive then
		steamActive = false
	end

	if steamOn and not steamActive then
		steamActive = true
	end

	local change = vat.steamActive ~= steamActive
	vat.steamActive = steamActive

	if not change then
		return
	end

	vat.partSteam01:TurnOn(steamActive)
	vat.partSteam02:TurnOn(steamActive)

	local smokeChimney = vat.partSmokeChimney

	if steamActive then
		self:SoundEdit(vat.sndIdle, 1)
		ent:EmitSound(steamSnd)

		setChimneySmoke(smokeChimney, 250, 10)
	else
		self:SoundEdit(vat.sndIdle, 0)
		ent:EmitSound(steamSnd)

		setChimneySmoke(smokeChimney, 80, 5)
	end
end

local function AnimBrakeLevler(ent, vat, ply)
	if not IsValid(ply) then return end

	local brake = vat.partBrake
	if not IsValid(brake) then return end

	if ply:KeyDown(IN_JUMP) and not vat.on then
		vat.on = true
		brake:SetAnim("on")
	end

	if not ply:KeyDown(IN_JUMP) and vat.on then
		vat.on = false
		brake:SetAnim("off")
	end
end

function SLIGWOLF_ADDON:TrainBehavior(ent, vat)
	local onRail = LIBRail.IsSystemOnRail(ent, LIBRail.ENUM_RAIL_CHECK_MODE_ALL)
	local speed = math.abs(LIBVelocity.GetForwardVelocity(ent))
	local pitch = math.Clamp(speed * 0.125, 0, 175)

	if not onRail then
		pitch = 0
	end

	vat.partWheelLocoMainBig:TurnOn(onRail)

	if vat.partWheelLocoMainSmall then
		-- wl13 only
		vat.partWheelLocoMainSmall:TurnOn(onRail)
	end

	if vat.partWheelLocoFront then
		-- wl26 only	
		vat.partWheelLocoFront:TurnOn(onRail)
		vat.partWheelTenderFront:TurnOn(onRail)
		vat.partWheelTenderBack:TurnOn(onRail)
	end

	local finalPitch = math.Clamp(pitch * 1.5, 0, 200)

	self:SoundEdit(vat.sndDrive, 2, finalPitch, 0)
	self:SoundEdit(vat.sndIdle, 2, 100 + pitch / 2, 0)

	local frameTime = FrameTime()
	local autobrake = frameTime * CONSTANTS.numAutoBrake
	local acceleration = frameTime * CONSTANTS.numAcceleration
	local emergencyBrake = frameTime * CONSTANTS.numEmergencyBrake

	local ups_f = LIBVelocity.GetUPSSpeed(90)
	local ups_b = LIBVelocity.GetUPSSpeed(60)

	vat.speed = math.Clamp(vat.speed, -ups_b, ups_f)

	if not onRail then
		if vat.speed >= 2 then
			vat.speed = vat.speed - autobrake
		end
		if vat.speed <= -2 then
			vat.speed = vat.speed + autobrake
		end
	else
		if not vat.engine then return end

		local ply = ent:GetDriver()
		if IsValid(ply) then
			LIBVehicleControl.TrainSpeedOrder(ent, vat, ply, acceleration, emergencyBrake)
		end

		AnimBrakeLevler(ent, vat, ply)

		local phys = ent:GetPhysicsObject()
		if not LIBPhysics.IsValidPhysObject(phys) then return end

		local pressure = math.abs(math.Approach(vat.speed, ups_f, frameTime))
		phys:SetVelocity(ent:GetForward() * vat.speed - ent:GetUp() * (pressure / 30))

		self:TrainSteam(ent, vat)
	end
end

function SLIGWOLF_ADDON:WagonBehavior(ent, vat)
	local delay = vat.thinkDelay or 0
	local now = CurTime()

	if delay > now then return end
	vat.thinkDelay = now + 0.2

	local onRail = LIBRail.IsWagonOnRail(ent, LIBRail.ENUM_RAIL_CHECK_MODE_ALL)
	local speed = math.abs(LIBVelocity.GetForwardVelocity(ent))
	local pitch = math.Clamp(speed * 0.125, 0, 175)

	if not onRail then
		pitch = 0
	end

	self:SoundEdit(vat.sndDrive, 2, pitch, 0)

	if vat.partWheel then
		-- wl13 only
		vat.partWheel:TurnOn(onRail)
	end

	if vat.partWheelBogie01 then
		-- wl26 only
		vat.partWheelBogie01:TurnOn(onRail)
		vat.partWheelBogie02:TurnOn(onRail)
	end
end

function SLIGWOLF_ADDON:BogieBehavior(ent, vat)
	local delay = vat.thinkDelay or 0
	local now = CurTime()

	if delay > now then return end
	vat.thinkDelay = now + 0.2

	local onRail = LIBRail.IsBogieOnRail(ent)
	local speed = math.abs(LIBVelocity.GetForwardVelocity(ent))
	local pitch = math.Clamp(speed * 0.125, 0, 175)

	if not onRail then
		pitch = 0
	end

	self:SoundEdit(vat.sndDrive, 2, pitch, 0)

	vat.partWheel:TurnOn(onRail)
end

if SERVER then
	function SLIGWOLF_ADDON:Think()
		self:ForEachInEntList("vehicles_train", function(addon, index, ent)
			if not LIBEntities.IsSpawnSystemFinished(ent) then return end

			local vat = self:GetEntityTable(ent)
			self:TrainBehavior(ent, vat)
		end)

		self:ForEachInEntList("vehicles_wagon", function(addon, index, ent)
			if not LIBEntities.IsSpawnSystemFinished(ent) then return end

			local vat = self:GetEntityTable(ent)
			self:WagonBehavior(ent, vat)
		end)

		self:ForEachInEntList("vehicles_bogie", function(addon, index, ent)
			if not LIBEntities.IsSpawnSystemFinished(ent) then return end

			local vat = self:GetEntityTable(ent)
			self:BogieBehavior(ent, vat)
		end)
	end
end

function SLIGWOLF_ADDON:EnterVehicle(ply, vehicle)
	if CLIENT then return end
	if not vehicle.sligwolf_is_westernloco_train then return end

	LIBVehicle.VehicleSetEngineState(vehicle, true)
end

function SLIGWOLF_ADDON:LeaveVehicle(ply, vehicle)
	if CLIENT then return end
	if not vehicle.sligwolf_is_westernloco_train then return end

	LIBVehicle.VehicleSetEngineState(vehicle, false)
end

function SLIGWOLF_ADDON:KeyPress(ply, key)
	if not IsValid(ply) then return end
	local vehicle = ply:GetVehicle()

	if not IsValid(vehicle) then
		if key == IN_USE then
			self:PressButton(ply)
		end
	end
end

return true


