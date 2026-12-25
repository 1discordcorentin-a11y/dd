-- oink.industries
-- lua source: lua/sligwolf_addons/cranetrain/init.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

local SLIGWOLF_BASECHECK = include("sligwolf_addons/basecheck.lua")

if not SLIGWOLF_BASECHECK then
	return
end

SLIGWOLF_BASECHECK.Addonname = "cranetrain"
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
local LIBConstraints = SligWolf_Addons.Constraints
local LIBEntities = SligWolf_Addons.Entities
local LIBPosition = SligWolf_Addons.Position
local LIBVelocity = SligWolf_Addons.Velocity
local LIBCoupling = SligWolf_Addons.Coupling
local LIBPhysics = SligWolf_Addons.Physics
local LIBVehicle = SligWolf_Addons.Vehicle
local LIBTrace = SligWolf_Addons.Trace
local LIBBones = SligWolf_Addons.Bones
local LIBDebug = SligWolf_Addons.Debug
local LIBRail = SligWolf_Addons.Rail

SLIGWOLF_ADDON.Author = "SligWolf"
SLIGWOLF_ADDON.NiceName = "Cranetrain"
SLIGWOLF_ADDON.Version = "1.2.1"

local speedThresholdForward = LIBVelocity.GetUPSSpeed(90)
local speedThresholdBackward = LIBVelocity.GetUPSSpeed(60)

SLIGWOLF_ADDON:LuaInclude("vehicleorder.lua")
SLIGWOLF_ADDON:LuaInclude("sound.lua")
SLIGWOLF_ADDON:LuaInclude("theme.lua")

local components = SLIGWOLF_ADDON:LuaIncludeSimple("vehicleparts.lua")

local lightTableFront = {
	lights = {
		"^Light_",
		"^Glow_F",
		"^Glow_B",
	},
	allowMidLights = false,
}

local lightTableBack = {
	lights = {
		"^Light_",
		"^Glow_F",
		"^Glow_B",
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

	vat.sndIdle = self:SoundCreate(vehicle, "idle")
	vat.sndDrive = self:SoundCreate(vehicle, "drive")

	self:SoundEdit(vat.sndIdle, 0)
	self:SoundEdit(vat.sndDrive, 1)

	LIBEntities.CallOnRemove(vehicle, "Stop_Cranetrain_Drive_Idle", function()
		self:SoundEdit(vat.sndIdle, 0)
		self:SoundEdit(vat.sndDrive, 0)

		vat.sndIdle = nil
		vat.sndDrive = nil
	end)
end

function SLIGWOLF_ADDON:PostSetupTrain(vehicle, vat)
	vat.partWheel = LIBEntities.GetChild(vehicle, "AnimatedWheel")

	self:SetupVehicleLights(vehicle)
end

local function ToggleCraneHookWeld(vehicle, vat, change)
	change = tobool(change)

	local craneHook = vat.partHookEnt
	if not IsValid(craneHook) then return end

	if change then
		local constraintEnt = LIBConstraints.Weld(craneHook, vehicle)
		if not IsValid(constraintEnt) then
			vehicle:Remove()

			return
		end

		vat.weldHookToVeh = constraintEnt
	else
		if not IsValid(vat.weldHookToVeh) then return end

		vat.weldHookToVeh:Remove()
		vat.weldHookToVeh = nil
	end
end

function SLIGWOLF_ADDON:SetupCrane(vehicle, vat, customProperties)
	vat.ropeSpeed = 0.05
	vat.ropeLength = 0
	vat.turning	= 0
	vat.turnSpeed = 15
	vat.turnHook = 180
	vat.armInOut = 0
	vat.armUpDown = 0

	vat.sndIdle = BASE_ADDON:SoundCreate(vehicle, "crane.engineStart")
	vat.sndRotate = BASE_ADDON:SoundCreate(vehicle, "crane.turn")
	vat.sndMechanic = BASE_ADDON:SoundCreate(vehicle, "crane.moveArm")

	self:SoundEdit(vat.sndIdle, 0)
	self:SoundEdit(vat.sndRotate, 0)
	self:SoundEdit(vat.sndMechanic, 0)

	local vehicleTable = vehicle:SligWolf_GetTable()
	if not vehicleTable.themeHasAppliedBodygroups then
		LIBEntities.SetBodygroupMeshIds(vehicle, customProperties.bodygroups)
	end

	vehicle:SetCameraDistance(-0.9)

	LIBEntities.CallOnRemove(vehicle, "Stop_Cranetrain_Crane_Drive_Idle", function()
		self:SoundEdit(vat.sndIdle, 0)
		self:SoundEdit(vat.sndRotate, 0)
		self:SoundEdit(vat.sndMechanic, 0)

		vat.sndIdle = nil
		vat.sndRotate = nil
		vat.sndMechanic = nil
	end)
end

function SLIGWOLF_ADDON:PostSetupCrane(vehicle, vat)
	vat.partHookEnt = LIBEntities.GetChild(vehicle, "Prop_Hook")

	ToggleCraneHookWeld(vehicle, vat, true)
end

function SLIGWOLF_ADDON:SpawnVehicle(ply, vehicle, vat, customProperties)
	if CLIENT then return end

	local componentListName = customProperties.componentListName
	local denyToolReload = vehicle.sligwolf_denyToolReload

	if vehicle.sligwolf_is_cranetrain_train then
		self:SetupTrain(vehicle, vat, customProperties)
	elseif vehicle.sligwolf_is_cranetrain_crane then
		self:SetupCrane(vehicle, vat, customProperties)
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

	if vehicle.sligwolf_is_cranetrain_train then
		self:PostSetupTrain(vehicle, vat)
	end

	if vehicle.sligwolf_is_cranetrain_crane then
		self:PostSetupCrane(vehicle, vat)
	end
end

function SLIGWOLF_ADDON:EngineState(vehicle, vat, engineState)
	if not vehicle.sligwolf_is_cranetrain_train then return end

	if engineState == vat.engineOld then
		return
	end

	vat.engineOld = engineState

	if engineState then
		self:SoundEdit(vat.sndIdle, 1)
	else
		vat.speed = 0

		self:SoundEdit(vat.sndIdle, 0)
	end
end

function SLIGWOLF_ADDON:SetupVehicleLights(vehicle)
	local lightFront = LIBEntities.GetChild(vehicle, "Light_Front")
	local connectorFront = LIBEntities.GetChild(vehicle, "Connector_Front")

	if IsValid(lightFront) then
		lightFront.sligwolf_linkedConnector = connectorFront
	end

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_F", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connectorFront
	end)

	local connectorBack = LIBEntities.GetChild(vehicle, "Connector_Back")

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_B", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connectorBack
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

function SLIGWOLF_ADDON:DockCraneToTrain(button, ply)
	if not IsValid(button) then return end

	local mainvehicle = LIBEntities.GetSuperParent(button)
	if not IsValid(mainvehicle) then return end

	local tr = LIBTrace.TraceAttachment(mainvehicle, "crane_dock_pos", 5)
	if not tr then return end

	local crane = tr.Entity

	if not IsValid(crane) then return end
	if not crane.sligwolf_is_cranetrain_crane then return end

	local mainVat = self:GetEntityTable(mainvehicle)
	local craneVat = self:GetEntityTable(crane)

	if craneVat.isObjOnHook then return end

	LIBEntities.EnableMotion(mainvehicle, false)

	if not mainVat.stateStalks then
		LIBEntities.EnableMotion(mainvehicle, false)

		self:EntityTimerNextFrame(mainvehicle, "Unfreeze_Train_Again", function(f_ent)
			LIBEntities.EnableMotion(mainvehicle, true)
		end)
	end

	local localang = mainvehicle:GetAngles()
	local pos = tr.StartPos

	if not mainVat.dockedCrane then
		crane:SetPos(pos)
		crane:SetAngles(localang)

		craneVat.turning = 0
		craneVat.armUpDown = 0.8
		craneVat.ropeLength = 0

		LIBBones.ChangePoseParameter(crane, "crane_turning", craneVat.turning)
		LIBBones.ChangePoseParameter(crane, "crane_up_down", craneVat.armUpDown)
		LIBBones.ChangePoseParameter(crane, "hook_up_down", craneVat.ropeLength)

		local constraintEnt = LIBConstraints.Weld(crane, mainvehicle, {deleteEntOnBreak = true})
		if not IsValid(constraintEnt) then return end

		mainVat.dockingWeld = constraintEnt
		mainVat.dockedCrane = true

		mainvehicle:EmitSound(CONSTANTS.sndMagnetToggle)

		return
	else
		if not IsValid(mainVat.dockingWeld) then return end
		mainvehicle:EmitSound(CONSTANTS.sndMagnetRelease)

		mainVat.dockingWeld:Remove()
		mainVat.dockedCrane = nil

		return
	end
end

local function WarnLightBlink(ent, vat)
	local delay = vat.indicatorDelay or 0
	local now = CurTime()

	if delay > now then return end
	vat.indicatorDelay = now + CONSTANTS.numBlinkInterval2

	if vat.sirenBlink then
		LIBEntities.ForEachFilteredChild(ent, "^Glow_H", function(f_ent, index, k, v)
			v:Toggle()
		end)
	end
end

function SLIGWOLF_ADDON:TrainBehavior(ent, vat)
	WarnLightBlink(ent, vat)

	local onRail = LIBRail.IsWagonOnRail(ent, LIBRail.ENUM_RAIL_CHECK_MODE_ALL)
	local speed = math.abs(LIBVelocity.GetForwardVelocity(ent))
	local pitch = math.Clamp(speed * 0.125, 0, 175)

	if not onRail then
		pitch = 0
	end

	vat.partWheel:TurnOn(onRail)

	self:SoundEdit(vat.sndDrive, 2, pitch, 0)
	self:SoundEdit(vat.sndIdle, 2, 100 + pitch / 2, 0)

	local frameTime = FrameTime()
	local autobrake = frameTime * CONSTANTS.numAutoBrake
	local acceleration = frameTime * CONSTANTS.numAcceleration
	local emergencyBrake = frameTime * CONSTANTS.numEmergencyBrake

	vat.speed = math.Clamp(vat.speed, -speedThresholdBackward, speedThresholdForward)

	if vat.stateStalks then return end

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

		local phys = ent:GetPhysicsObject()
		if not LIBPhysics.IsValidPhysObject(phys) then return end

		local pressure = math.abs(math.Approach(vat.speed, speedThresholdForward, frameTime))
		phys:SetVelocity(ent:GetForward() * vat.speed - ent:GetUp() * (pressure / 60))
	end
end

local function CraneBehavior(ent, vat)
	local ply = ent:GetDriver()
	if not IsValid(ply) then return end

	ent:FrameAdvance()

	local craneHook = vat.partHookEnt

	local phys = craneHook:GetPhysicsObject()
	if not LIBPhysics.IsValidPhysObject(phys) then return end

	phys:EnableMotion(true)
	phys:Wake()

	local pos = LIBPosition.GetAttachmentPosAng(ent, "hook")

	craneHook:SetPos(pos)
	craneHook:SetAngles(ent:GetAngles() + Angle(0, 0 - vat.turnHook, 0))

	local isDebug = LIBDebug.IsDeveloper()
	if not isDebug then return end

	LIBDebug.Box(craneHook:GetPos(), 128, craneHook:GetAngles(), Color(255, 255, 255, 255))
end

if SERVER then
	function SLIGWOLF_ADDON:Think()
		self:ForEachInEntList("vehicles_train", function(addon, index, ent)
			if not LIBEntities.IsSpawnSystemFinished(ent) then return end

			local vat = self:GetEntityTable(ent)
			self:TrainBehavior(ent, vat)
		end)

		self:ForEachInEntList("vehicles_crane", function(addon, index, ent)
			local vat = self:GetEntityTable(ent)
			CraneBehavior(ent, vat)
		end)
	end
end

function SLIGWOLF_ADDON:EnterVehicle(ply, vehicle, vat)
	if CLIENT then return end

	if vehicle.sligwolf_is_cranetrain_train then
		LIBVehicle.VehicleSetEngineState(vehicle, true)
	end

	if not vehicle.sligwolf_is_cranetrain_crane then return end

	ToggleCraneHookWeld(vehicle, vat, false)

	self:SoundEdit(vat.sndIdle, 1)
end

function SLIGWOLF_ADDON:LeaveVehicle(ply, vehicle, vat)
	if CLIENT then return end

	if vehicle.sligwolf_is_cranetrain_train then
		LIBVehicle.VehicleSetEngineState(vehicle, false)
	end

	if not vehicle.sligwolf_is_cranetrain_crane then return end

	ToggleCraneHookWeld(vehicle, vat, true)

	self:SoundEdit(vat.sndIdle, 0)
	self:SoundEdit(vat.sndRotate, 5, 0, 0, 0, 0)
	self:SoundEdit(vat.sndMechanic, 5, 0, 0, 0, 0)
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


