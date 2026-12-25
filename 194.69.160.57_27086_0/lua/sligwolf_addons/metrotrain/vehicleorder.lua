-- oink.industries
-- lua source: lua/sligwolf_addons/metrotrain/vehicleorder.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBEntities = SligWolf_Addons.Entities
local LIBCoupling = SligWolf_Addons.Coupling
local LIBCamera = SligWolf_Addons.Camera
local LIBBones = SligWolf_Addons.Bones

local hornSnd = SLIGWOLF_ADDON:GetSoundScriptName("horn")

local chatMenu = "!sligwolf_metrotrain_menu"

local function ToggleDoors(door, state)
	if not IsValid(door) then return end

	if state then
		door:SetDoorAutoClose(false)
		door:DoorOpen()

		return
	else
		door:SetDoorAutoClose(true)
		door:DoorClose()

		return
	end
end

function SLIGWOLF_ADDON:OpenDoorSet(veh, state, setName)
	LIBEntities.ForEachFilteredChild(veh, "^Door_Double" .. setName, function(f_ent, index, k, v)
		ToggleDoors(v, state)
	end)

	LIBCoupling.ForEachTrailerVehicles(veh, function(k, trailer)
		LIBEntities.ForEachFilteredChild(trailer, "^Door_Double" .. setName, function(f_ent, index, k, v)
			ToggleDoors(v, state)
		end)
	end)
end

SLIGWOLF_ADDON:RegisterKeySettings("cam_front", KEY_PAD_2, 0.25, "Extra Camera Front")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_front", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Front")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("cam_int_front", KEY_PAD_1, 0.25, "Extra Camera Interior Front")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_int_front", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_InteriorFront")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("look_out_left", KEY_A, 0.25, "Lean Out Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("look_out_left", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	LIBBones.SetAnim(veh, "left")
end, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	LIBBones.SetAnim(veh, "idle")
end)

SLIGWOLF_ADDON:RegisterKeySettings("look_out_right", KEY_D, 0.25, "Lean Out Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("look_out_right", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	LIBBones.SetAnim(veh, "right")
end, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	LIBBones.SetAnim(veh, "idle")
end)

SLIGWOLF_ADDON:RegisterKeySettings("horn", KEY_R, 2.5, "Horn")
SLIGWOLF_ADDON:RegisterVehicleOrder("horn", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local vat = self:GetEntityTable(veh)
	if not vat.activeTrain then return end

	veh:EmitSound(hornSnd)
end)

SLIGWOLF_ADDON:RegisterKeySettings("light", KEY_F, 0.25, "Headlight")
SLIGWOLF_ADDON:RegisterVehicleOrder("light", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local vat = self:GetEntityTable(veh)
	if not vat.activeTrain then return end

	local trailerData = LIBCoupling.GetTrailerData(veh)
	trailerData.lightState = not trailerData.lightState

	veh:EmitSound(CONSTANTS.sndClick)
	self:LightsUpdateGlows(veh)
end)

SLIGWOLF_ADDON:RegisterKeySettings("switch_cabin", KEY_3, 0.5, "Activate Other Cabin")
SLIGWOLF_ADDON:RegisterVehicleOrder("switch_cabin", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local vat = self:GetEntityTable(veh)
	if not vat.activeTrain then return end

	local driver = veh:GetDriver()
	if not IsValid(driver) then	return end
	if vat.speed ~= 0 then return end

	local changeActiveCabin = false

	LIBCoupling.ForEachTrailerVehicles(veh, function(k, trailer)
		if veh == trailer then return end

		changeActiveCabin = IsValid(trailer)
	end)

	if not changeActiveCabin then return end

	ply:EmitSound(CONSTANTS.sndIndicatorOff)
	self:SwitchCabin(veh, not vat.cabinState)
end)

SLIGWOLF_ADDON:RegisterKeySettings("doors_right", KEY_1, 1, "Toggle Right Doors")
SLIGWOLF_ADDON:RegisterVehicleOrder("doors_right", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local vat = self:GetEntityTable(veh)
	if not vat.activeTrain then return end

	if vat.cabinState then
		vat.door_set_2 = not vat.door_set_2

		self:OpenDoorSet(veh, vat.door_set_2, "Right")
	else
		vat.door_set_1 = not vat.door_set_1

		self:OpenDoorSet(veh, vat.door_set_1, "Left")
	end
end)

SLIGWOLF_ADDON:RegisterKeySettings("doors_left", KEY_2, 1, "Toggle Left Doors")
SLIGWOLF_ADDON:RegisterVehicleOrder("doors_left", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local vat = self:GetEntityTable(veh)
	if not vat.activeTrain then return end

	if vat.cabinState then
		vat.door_set_1 = not vat.door_set_1

		self:OpenDoorSet(veh, vat.door_set_1, "Left")
	else
		vat.door_set_2 = not vat.door_set_2

		self:OpenDoorSet(veh, vat.door_set_2, "Right")
	end
end)

SLIGWOLF_ADDON:RegisterKeySettings("assemble", KEY_PAD_0, 0.25, "Assemble The Train")
SLIGWOLF_ADDON:RegisterVehicleOrder("assemble", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local vat = self:GetEntityTable(veh)
	if vat.speed ~= 0 then return end

	self:AssembleTrain(veh)
end)

SLIGWOLF_ADDON:RegisterKeySettings("menu", KEY_M, 0.25, "Number and Destination")
SLIGWOLF_ADDON:RegisterVehicleOrder("menu", nil, function(self, ply, veh)
	if not veh.sligwolf_is_metrotrain_train then return end

	local vat = self:GetEntityTable(veh)
	if not vat.activeTrain then return end

	local driver = veh:GetDriver()
	if not IsValid(driver) then	return end

	ply:Say(chatMenu)
end)

return true


