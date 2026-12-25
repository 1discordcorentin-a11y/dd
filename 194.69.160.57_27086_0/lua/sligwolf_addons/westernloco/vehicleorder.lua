-- oink.industries
-- lua source: lua/sligwolf_addons/westernloco/vehicleorder.lua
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

local bellSnd = SLIGWOLF_ADDON:GetSoundScriptName("bell")
local whistleSnd = SLIGWOLF_ADDON:GetSoundScriptName("whistle")

SLIGWOLF_ADDON:RegisterKeySettings("cam_front", KEY_PAD_2, 0.25, "Extra Camera Front")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_front", nil, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Front")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("cam_back", KEY_PAD_4, 0.25, "Extra Camera Back")
SLIGWOLF_ADDON:RegisterVehicleOrder("cam_back", nil, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Back")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("look_out_left", KEY_A, 0.25, "Lean Out Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("look_out_left", nil, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	LIBBones.SetAnim(veh, "left")
end, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	LIBBones.SetAnim(veh, "idle")
end)

SLIGWOLF_ADDON:RegisterKeySettings("look_out_right", KEY_D, 0.25, "Lean Out Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("look_out_right", nil, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	LIBBones.SetAnim(veh, "right")
end, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	LIBBones.SetAnim(veh, "idle")
end)

SLIGWOLF_ADDON:RegisterKeySettings("bell", KEY_R, 1.4, "Bell")
SLIGWOLF_ADDON:RegisterVehicleOrder("bell", nil, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	local ent = LIBEntities.GetChild(veh, "Animatable_Bell")
	if not IsValid(ent) then return end

	ent:SetAnim("bell0", 0, 0.6)
	veh:EmitSound(bellSnd)
end)

SLIGWOLF_ADDON:RegisterKeySettings("whistle", KEY_V, 3, "Whistle")
SLIGWOLF_ADDON:RegisterVehicleOrder("whistle", nil, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	local whistle = LIBEntities.GetChild(veh, "Smoke_Whistle")
	if not IsValid(whistle) then return end

	whistle:TurnOn(true)
	whistle:EmitSound(whistleSnd)

	self:EntityTimerOnce(veh, "SLIGWOLF_Western_Stop_HornSteam", 2.0, function(f_ent)
		if not IsValid(whistle) then return end

		whistle:TurnOn(false)
	end)

	local ent = LIBEntities.GetChild(veh, "Animatable_WhistleModel")
	if not IsValid(ent) then return end

	ent:SetAnim("whistle", 0, 0.6)
end)

SLIGWOLF_ADDON:RegisterKeySettings("light", KEY_F, 0.25, "Headlight")
SLIGWOLF_ADDON:RegisterVehicleOrder("light", nil, function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end

	local trailerData = LIBCoupling.GetTrailerData(veh)
	trailerData.lightState = not trailerData.lightState

	veh:EmitSound(CONSTANTS.sndClick)
	self:LightsUpdateGlows(veh)
end)

SLIGWOLF_ADDON:RegisterKeySettings("autocouple", KEY_PAD_0, 0.25, "Hook Up Train Cars")
SLIGWOLF_ADDON:RegisterVehicleOrder("autocouple", function(self, ply, veh)
	if not veh.sligwolf_is_westernloco_train then return end
	local vat = self:GetEntityTable(veh)

	local delay = vat.couplingDelay or 0
	local now = CurTime()

	if delay > now then return end
	vat.couplingDelay = now + 0.25

	LIBCoupling.AutoConnect(veh, ply)
end)

return true


