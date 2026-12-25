-- oink.industries
-- lua source: lua/sligwolf_addons/cranetruck/init.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

local SLIGWOLF_BASECHECK = include("sligwolf_addons/basecheck.lua")

if not SLIGWOLF_BASECHECK then
	return
end

SLIGWOLF_BASECHECK.Addonname = "cranetruck"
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

local LIBConstraints = SligWolf_Addons.Constraints
local LIBEntities = SligWolf_Addons.Entities
local LIBPosition = SligWolf_Addons.Position
local LIBPhysics = SligWolf_Addons.Physics
local LIBTrace = SligWolf_Addons.Trace
local LIBBones = SligWolf_Addons.Bones
local LIBDebug = SligWolf_Addons.Debug

SLIGWOLF_ADDON.Author = "SligWolf"
SLIGWOLF_ADDON.NiceName = "Cranetruck"
SLIGWOLF_ADDON.Version = "1.1.1"

SLIGWOLF_ADDON:LuaInclude("vehicleorder.lua")
SLIGWOLF_ADDON:LuaInclude("sound.lua")
SLIGWOLF_ADDON:LuaInclude("theme.lua")

local components = SLIGWOLF_ADDON:LuaIncludeSimple("vehicleparts.lua")

local lightTable = {
	lights = {
		"^Light_",
		"^Glow_F",
		"^Glow_B",
	},
	indicators = {
		R = {
			"^Glow_IndicatorR",
		},
		L = {
			"^Glow_IndicatorL",
		},
	},
}

function SLIGWOLF_ADDON:SetupTruck(vehicle, vat, customProperties)
	local vehicleTable = vehicle:SligWolf_GetTable()
	vehicleTable.vehicleLights = lightTable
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
	vat.ropeLength = 0
	vat.ropeSpeed = 0.05
	vat.turning	= 0
	vat.turnSpeed = 15
	vat.turnHook = 180
	vat.armUpDown = 0
	vat.armInOut = 0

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

	LIBEntities.CallOnRemove(vehicle, "Stop_Cranetruck_Drive_Idle", function()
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

	if vehicle.sligwolf_is_cranetruck_truck then
		self:SetupTruck(vehicle, vat, customProperties)
	elseif vehicle.sligwolf_is_cranetruck_crane then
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

	if vehicle.sligwolf_is_cranetruck_crane then
		self:PostSetupCrane(vehicle, vat)
	end
end

function SLIGWOLF_ADDON:DockCraneToTruck(button, ply)
	if not IsValid(button) then return end

	local mainvehicle = LIBEntities.GetSuperParent(button)
	if not IsValid(mainvehicle) then return end

	local tr = LIBTrace.TraceAttachment(mainvehicle, "crane_dock_pos", 5)
	if not tr then return end

	local crane = tr.Entity

	if not IsValid(crane) then return end
	if not crane.sligwolf_is_cranetruck_crane then return end

	local mainVat = self:GetEntityTable(mainvehicle)
	local craneVat = self:GetEntityTable(crane)

	if craneVat.isObjOnHook then return end

	if not mainVat.stateStalks then
		LIBEntities.EnableMotion(mainvehicle, false)

		self:EntityTimerNextFrame(mainvehicle, "Unfreeze_Truck_Again", function(f_ent)
			LIBEntities.EnableMotion(mainvehicle, true)
		end)
	end

	local localang = mainvehicle:GetAngles()
	local pos = tr.StartPos

	if not mainVat.dockedCrane then
		crane:SetPos(pos)
		crane:SetAngles(localang)

		craneVat.turning = 0
		craneVat.armUpDown = 1
		craneVat.armInOut = 0.3
		craneVat.ropeLength = 0.005

		LIBBones.ChangePoseParameter(crane, "crane_turning", craneVat.turning)
		LIBBones.ChangePoseParameter(crane, "crane_up_down", craneVat.armUpDown)
		LIBBones.ChangePoseParameter(crane, "crane_in_out", craneVat.armInOut)
		LIBBones.ChangePoseParameter(crane, "hook_up_down", craneVat.ropeLength)

		local constraintEnt = LIBConstraints.Weld(crane, mainvehicle)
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

local function CraneBehavior(ent, vat)
	local ply = ent:GetDriver()
	if not IsValid(ply) then return end

	ent:FrameAdvance()

	local craneHook = vat.partHookEnt

	local phys = craneHook:GetPhysicsObject()
	if not LIBPhysics.IsValidPhysObject(phys) then return end

	phys:EnableMotion(true)
	phys:Wake()

	local pos = LIBPosition.GetAttachmentPosAng(ent, "hook1")

	craneHook:SetPos(pos)
	craneHook:SetAngles(ent:GetAngles() + Angle(0, 0 - vat.turnHook, 0))

	local isDebug = LIBDebug.IsDeveloper()
	if not isDebug then return end

	LIBDebug.Box(craneHook:GetPos(), 128, craneHook:GetAngles(), Color(255, 255, 255, 255))
end

if SERVER then
	function SLIGWOLF_ADDON:Think()
		self:ForEachInEntList("vehicles_truck", function(addon, index, ent)
			self:LightsUpdateIndicators(ent)
		end)

		self:ForEachInEntList("vehicles_crane", function(addon, index, ent)
			local vat = self:GetEntityTable(ent)
			CraneBehavior(ent, vat)
		end)
	end
end

function SLIGWOLF_ADDON:EnterVehicle(ply, vehicle, vat)
	if CLIENT then return end

	if not vehicle.sligwolf_is_cranetruck_crane then return end

	ToggleCraneHookWeld(vehicle, vat, false)

	self:SoundEdit(vat.sndIdle, 1)
end

function SLIGWOLF_ADDON:LeaveVehicle(ply, vehicle, vat)
	if CLIENT then return end

	if not vehicle.sligwolf_is_cranetruck_crane then return end

	ToggleCraneHookWeld(vehicle, vat, true)

	self:SoundEdit(vat.sndIdle, 0)
	self:SoundEdit(vat.sndRotate, 0)
	self:SoundEdit(vat.sndMechanic, 0)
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


