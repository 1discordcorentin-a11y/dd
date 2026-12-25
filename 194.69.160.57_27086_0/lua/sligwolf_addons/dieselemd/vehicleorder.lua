-- oink.industries
-- lua source: lua/sligwolf_addons/dieselemd/vehicleorder.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBCoupling = SligWolf_Addons.Coupling
local LIBEntities = SligWolf_Addons.Entities
local LIBCamera = SligWolf_Addons.Camera
local LIBBones = SligWolf_Addons.Bones

local hornSnd = SLIGWOLF_ADDON:GetSoundScriptName("horn")

local chatMenu = "!sligwolf_dieselemd_menu"

SLIGWOLF_ADDON:RegisterKeySettings("cam_left", KEY_PAD_1, 0.25, "Extra Camera Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_left", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Left")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("cam_front", KEY_PAD_2, 0.25, "Extra Camera Front")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_front", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Front")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("cam_right", KEY_PAD_3, 0.25, "Extra Camera Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_right", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Right")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("cam_back", KEY_PAD_4, 0.25, "Extra Camera Back")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_back", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Back")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("look_out_left", KEY_A, 0.25, "Lean Out Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("look_out_left", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	LIBBones.SetAnim(veh, "left")

end, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	LIBBones.SetAnim(veh, "reset")
end)

SLIGWOLF_ADDON:RegisterKeySettings("look_out_right", KEY_D, 0.25, "Lean Out Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("look_out_right", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	LIBBones.SetAnim(veh, "right")

end, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	LIBBones.SetAnim(veh, "reset")
end)

SLIGWOLF_ADDON:RegisterKeySettings("horn", KEY_R, 3.5, "Horn")
SLIGWOLF_ADDON:RegisterVehicleOrder("horn", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	veh:EmitSound(hornSnd)
end)

SLIGWOLF_ADDON:RegisterKeySettings("light", KEY_F, 0.25, "Headlight")
SLIGWOLF_ADDON:RegisterVehicleOrder("light", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	local mainVehicle = LIBCoupling.GetTrailerMainVehicle(veh)
	if not IsValid(mainVehicle) then
		return
	end

	local trailerData = LIBCoupling.GetTrailerData(mainVehicle)
	trailerData.lightState = not trailerData.lightState

	veh:EmitSound(CONSTANTS.sndClick)
	self:LightsUpdateGlows(mainVehicle)
end)

SLIGWOLF_ADDON:RegisterKeySettings("switch_light_dir", KEY_G, 0.25, "LightDirection")
SLIGWOLF_ADDON:RegisterVehicleOrder("switch_light_dir", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	local vat = self:GetEntityTable(veh)
	self:SwitchCabin(veh, not vat.cabinState)
end)

SLIGWOLF_ADDON:RegisterKeySettings("autocouple", KEY_PAD_0, 0.25, "Hook Up Train Cars")
SLIGWOLF_ADDON:RegisterVehicleOrder("autocouple", function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end
	local vat = self:GetEntityTable(veh)

	local delay = vat.couplingDelay or 0
	local now = CurTime()

	if delay > now then return end
	vat.couplingDelay = now + 0.25

	LIBCoupling.AutoConnect(veh, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("menu", KEY_M, 0.25, "Change Train Number")
SLIGWOLF_ADDON:RegisterVehicleOrder("menu", nil, function(self, ply, veh)
	if not veh.sligwolf_is_dieselemd_train then return end

	ply:Say(chatMenu)
end)

return true


