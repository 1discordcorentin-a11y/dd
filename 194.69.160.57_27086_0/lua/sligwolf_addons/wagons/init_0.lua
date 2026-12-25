-- oink.industries
-- lua source: lua/sligwolf_addons/wagons/init.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

local SLIGWOLF_BASECHECK = include("sligwolf_addons/basecheck.lua")

if not SLIGWOLF_BASECHECK then
	return
end

SLIGWOLF_BASECHECK.Addonname = "wagons"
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
local LIBVelocity = SligWolf_Addons.Velocity
local LIBCoupling = SligWolf_Addons.Coupling
local LIBPhysics = SligWolf_Addons.Physics
local LIBRail = SligWolf_Addons.Rail

SLIGWOLF_ADDON.Author = "SligWolf"
SLIGWOLF_ADDON.NiceName = "Train Cars"
SLIGWOLF_ADDON.Version = "2.1.0"

SLIGWOLF_ADDON:LuaInclude("sound.lua")
SLIGWOLF_ADDON:LuaInclude("theme.lua")

local components = SLIGWOLF_ADDON:LuaIncludeSimple("vehicleparts.lua")

local lightTableFront = {
	lights = {
		"^Glow_",
	},
	allowMidLights = false,
}

local lightTableBack = {
	lights = {
		"^Glow_",
	},
	allowMidLights = false,
}

function SLIGWOLF_ADDON:TurnTubDown(mainvehicle, numDown)
	local tub = LIBEntities.GetChild(mainvehicle, "Prop_Tub")
	if not IsValid(tub) then return end

	local vat = self:GetEntityTable(mainvehicle)
	if vat.tubDown then return end
	if vat.buttonsBlocked then return end

	vat.buttonsBlocked = true
	vat.tubDown = true
	vat.turn = numDown

	local weld = tub.weldObject
	if IsValid(weld) then
		weld:Remove()
	end

	mainvehicle:EmitSound(CONSTANTS.sndVehicleFreeze)

	self:EntityTimerOnce(mainvehicle, "StopTurn", 3.25, function(f_ent)
		if not IsValid(f_ent) then return end
		if not IsValid(tub) then return end

		self:EntityTimerRemove(f_ent, "StopTurn")

		local fVat = self:GetEntityTable(f_ent)
		fVat.buttonsBlocked = nil
		fVat.turn = 0

		tub.weldObject = LIBConstraints.Weld(tub, f_ent)

		LIBEntities.SetBodygroupMeshId(tub, 1, 0)

		f_ent:EmitSound(CONSTANTS.sndVehicleFreeze)
	end)
end

function SLIGWOLF_ADDON:TurnTubUp(mainvehicle, numUp)
	local tub = LIBEntities.GetChild(mainvehicle, "Prop_Tub")
	if not IsValid(tub) then return end

	local vat = self:GetEntityTable(mainvehicle)
	if not vat.tubDown then return end
	if vat.buttonsBlocked then return end

	LIBEntities.ForEachFilteredChild(mainvehicle, "^Button_", function(f_ent, index, k, v)
		if not IsValid(v) then return end
		v:SetCollisionGroup(COLLISION_GROUP_WORLD)
	end)

	vat.buttonsBlocked = true
	vat.turn = numUp

	local weld = tub.weldObject
	if IsValid(weld) then
		weld:Remove()
	end

	mainvehicle:EmitSound(CONSTANTS.sndVehicleFreeze)

	self:EntityTimerOnce(mainvehicle, "SetTurningOff", 1.5, function(f_ent)
		if not IsValid(f_ent) then return end
		if not IsValid(tub) then return end

		self:EntityTimerRemove(f_ent, "SetTurningOff")

		local fVat = self:GetEntityTable(f_ent)
		fVat.turn = 0
	end)

	self:EntityTimerOnce(mainvehicle, "LockInPlace", 2.5, function(f_ent)
		if not IsValid(f_ent) then return end
		if not IsValid(tub) then return end

		self:EntityTimerRemove(f_ent, "LockInPlace")

		tub.weldObject = LIBConstraints.Weld(tub, f_ent)

		local fVat = self:GetEntityTable(f_ent)
		fVat.buttonsBlocked = nil
		fVat.tubDown = nil

		f_ent:EmitSound(CONSTANTS.sndVehicleUnfreeze)
	end)
end

function SLIGWOLF_ADDON:TurnTubLeft(button, ply)
	if not IsValid(button) then return end

	local mainvehicle = LIBEntities.GetSuperParent(button)
	if not IsValid(mainvehicle) then return end

	LIBEntities.ForEachFilteredChild(mainvehicle, "^Button_Right", function(f_ent, index, k, v)
		if not IsValid(v) then return end
		v:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	end)

	self:TurnTubDown(mainvehicle, 50)
	self:TurnTubUp(mainvehicle, -50)
end

function SLIGWOLF_ADDON:TurnTubRight(button, ply)
	if not IsValid(button) then return end

	local mainvehicle = LIBEntities.GetSuperParent(button)
	if not IsValid(mainvehicle) then return end

	LIBEntities.ForEachFilteredChild(mainvehicle, "^Button_Left", function(f_ent, index, k, v)
		if not IsValid(v) then return end
		v:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	end)

	self:TurnTubDown(mainvehicle, -50)
	self:TurnTubUp(mainvehicle, 50)
end

function SLIGWOLF_ADDON:SetupWagon(vehicle, vat, customProperties)
	LIBCoupling.MarkAsTrailer(vehicle)

	local vehicleTable = vehicle:SligWolf_GetTable()
	vehicleTable.vehicleLights = lightTableFront
	vehicleTable.vehicleLightsFront = lightTableFront
	vehicleTable.vehicleLightsBack = lightTableBack

	vat.turn = 0
	vat.sndDrive = BASE_ADDON:SoundCreate(vehicle, "wagon.drive")

	self:SoundEdit(vat.sndDrive, 4, 0, 0, 0.5, 0)

	LIBEntities.CallOnRemove(vehicle, "Stop_Wagon_Drive", function()
		self:SoundEdit(vat.sndDrive, 0)

		vat.sndDrive = nil
	end)
end

local function SetTubProperties(vehicle)
	if not IsValid(vehicle) then return end

	local ent = LIBEntities.GetChild(vehicle, "Prop_Tub")
	if not IsValid(ent) then return end

	local WD = LIBConstraints.Weld(ent, vehicle)
	ent.weldObject = WD
end

function SLIGWOLF_ADDON:PostSetupWagon(vehicle, vat)
	local bogie01 = LIBEntities.GetChild(vehicle, "Bogie01")
	local bogie02 = LIBEntities.GetChild(vehicle, "Bogie02")

	vat.partWheel01 = LIBEntities.GetChild(bogie01, "AnimatedWheel")
	vat.partWheel02 = LIBEntities.GetChild(bogie02, "AnimatedWheel")

	self:SetupVehicleLights(vehicle)
	SetTubProperties(vehicle)
end

function SLIGWOLF_ADDON:SetupBogie(vehicle, vat)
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

	if vehicle.sligwolf_is_wagons_wagon then
		self:SetupWagon(vehicle, vat, customProperties)
	elseif vehicle.sligwolf_is_wagons_bogie then
		self:SetupBogie(vehicle, vat)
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

	if vehicle.sligwolf_is_wagons_wagon then
		self:PostSetupWagon(vehicle, vat)
	end

	if vehicle.sligwolf_is_wagons_bogie then
		self:PostSetupBogie(vehicle, vat)
	end
end

function SLIGWOLF_ADDON:SetupVehicleLights(vehicle)
	local connectorFront = LIBEntities.GetChildFromPath(vehicle, "Bogie01/Connector_Front")

	LIBEntities.ForEachFilteredChild(vehicle, "^Glow_F", function(f_ent, index, k, v)
		v.sligwolf_linkedConnector = connectorFront
	end)

	local connectorBack = LIBEntities.GetChildFromPath(vehicle, "Bogie02/Connector_Back")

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

local function TurnTub(ent, vat)
	if not IsValid(ent) then return end
	if vat.turn == 0 then return end

	local tub = LIBEntities.GetChild(ent, "Prop_Tub")
	if not IsValid(tub) then return end

	local phys = tub:GetPhysicsObject()
	if not LIBPhysics.IsValidPhysObject(phys) then return end

	phys:SetAngleVelocity(Vector(0, vat.turn, 0))
end

function SLIGWOLF_ADDON:WagonBehavior(ent, vat)
	TurnTub(ent, vat)

	local delay = vat.thinkDelay or 0
	local now = CurTime()

	if delay > now then return end
	vat.thinkDelay = now + 0.2

	local onRail = LIBRail.IsWagonOnRail(ent, LIBRail.ENUM_RAIL_CHECK_MODE_ANY)
	local speed = math.abs(LIBVelocity.GetForwardVelocity(ent))
	local pitch = math.Clamp(speed * 0.125, 0, 175)

	if not onRail then
		pitch = 0
	end

	self:SoundEdit(vat.sndDrive, 2, pitch, 0)

	vat.partWheel01:TurnOn(onRail)
	vat.partWheel02:TurnOn(onRail)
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


