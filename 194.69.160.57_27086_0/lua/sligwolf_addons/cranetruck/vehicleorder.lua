-- oink.industries
-- lua source: lua/sligwolf_addons/cranetruck/vehicleorder.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local CONSTANTS = SligWolf_Addons.Constants

local LIBConstraints = SligWolf_Addons.Constraints
local LIBEntities = SligWolf_Addons.Entities
local LIBVelocity = SligWolf_Addons.Velocity
local LIBCoupling = SligWolf_Addons.Coupling
local LIBCamera = SligWolf_Addons.Camera
local LIBTrace = SligWolf_Addons.Trace
local LIBBones = SligWolf_Addons.Bones

local hornSnd = SLIGWOLF_ADDON:GetSoundScriptName("horn")

SLIGWOLF_ADDON:RegisterKeySettings("truck_cam_left", KEY_PAD_1, 0.25, "Truck: Extra Camera Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_cam_left", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Left")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_cam_front", KEY_PAD_2, 0.25, "Truck: Extra Camera Front")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_cam_front", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Front")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_cam_right", KEY_PAD_3, 0.25, "Truck: Extra Camera Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_cam_right", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Right")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_cam_back", KEY_PAD_4, 0.25, "Truck: Extra Camera Back")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_cam_back", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Back")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_horn", KEY_R, 2.5, "Truck: Horn")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_horn", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	veh:EmitSound(hornSnd)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_light", KEY_F, 0.25, "Truck: Headlight")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_light", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	local trailerData = LIBCoupling.GetTrailerData(veh)
	trailerData.lightState = not trailerData.lightState

	veh:EmitSound(CONSTANTS.sndClick)
	self:LightsUpdateGlows(veh)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_indic_left", KEY_2, 0.25, "Truck: Indicator Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_indic_left", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	local trailerData = LIBCoupling.GetTrailerData(veh)
	if trailerData.indicatorHazzard then return end

	trailerData.indicatorDelay = 0
	trailerData.indicatorR = false
	trailerData.indicatorL = not trailerData.indicatorL
	trailerData.indicatorState = trailerData.indicatorL

	self:LightsUpdateGlows(veh)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_indic_right", KEY_3, 0.25, "Truck: Indicator Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_indic_right", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end

	local trailerData = LIBCoupling.GetTrailerData(veh)
	if trailerData.indicatorHazzard then return end

	trailerData.indicatorDelay = 0
	trailerData.indicatorR = not trailerData.indicatorR
	trailerData.indicatorL = false
	trailerData.indicatorState = trailerData.indicatorR

	self:LightsUpdateGlows(veh)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_indic_warn", KEY_1, 0.25, "Truck: Warning Indicator")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_indic_warn", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end
	local trailerData = LIBCoupling.GetTrailerData(veh)

	trailerData.indicatorDelay = 0
	trailerData.indicatorHazzard = not trailerData.indicatorHazzard
	trailerData.indicatorState = trailerData.indicatorHazzard
	trailerData.indicatorL = trailerData.indicatorHazzard
	trailerData.indicatorR = trailerData.indicatorHazzard

	if trailerData.indicatorHazzard then
		trailerData.indicatorL = true
		trailerData.indicatorR = true
	end

	self:LightsUpdateGlows(veh)
end)

SLIGWOLF_ADDON:RegisterKeySettings("truck_stalks", KEY_LSHIFT, 2.2, "Truck: Toggle Stalks")
SLIGWOLF_ADDON:RegisterVehicleOrder("truck_stalks", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_truck then return end
	local vat = self:GetEntityTable(veh)

	local Speed = math.abs(LIBVelocity.GetForwardVelocity(veh))
	if Speed > 40 then return end

	vat.stateStalks = not vat.stateStalks

	local ent = LIBEntities.GetChild(veh, "Animatable_Stalk")
	if not IsValid(ent) then return end

	if vat.stateStalks then
		ent:SetAnim("out")
		LIBEntities.EnableMotion(veh, false)

		return
	end

	ent:SetAnim("in")
	LIBEntities.EnableMotion(veh, true)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_cam_hook", KEY_PAD_1, 0.25, "Crane: Extra Camera Hook")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_cam_hook", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end

	local ent = LIBEntities.GetChild(veh, "Camera_Hook")
	LIBCamera.ToggleCamera(ent, ply)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_hook_down", KEY_SPACE, 0, "Crane: Hook Down")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_hook_down", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.ropeLength > 1 then return end

	vat.ropeLength = vat.ropeLength + FrameTime() * vat.ropeSpeed
	LIBBones.ChangePoseParameter(veh, "hook_up_down", vat.ropeLength)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_hook_up", KEY_R, 0, "Crane: Hook Up")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_hook_up", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.ropeLength < 0 then return end

	vat.ropeLength = vat.ropeLength - FrameTime() * vat.ropeSpeed
	LIBBones.ChangePoseParameter(veh, "hook_up_down", vat.ropeLength)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_arm_out", KEY_LSHIFT, 0, "Crane: Arm Out")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_arm_out", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.armInOut > 0.79 then return end

	local TR = LIBTrace.TraceAttachmentToAttachment(veh, "h1", "h2")
	if TR and TR.Hit then return end

	vat.armInOut = vat.armInOut + FrameTime() * 0.1
	LIBBones.ChangePoseParameter(veh, "crane_in_out", vat.armInOut)

	self:SoundEdit(vat.sndMechanic, 4, 100, 0, 1, 0)

end, nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	self:SoundEdit(vat.sndMechanic, 5, 0, 0, 0, 0)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_arm_in", KEY_LALT, 0, "Crane: Arm In")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_arm_in", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.armInOut < 0 then return end

	vat.armInOut = vat.armInOut - FrameTime() * 0.1
	LIBBones.ChangePoseParameter(veh, "crane_in_out", vat.armInOut)

	self:SoundEdit(vat.sndMechanic, 4, 100, 0, 1, 0)

end, nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	self:SoundEdit(vat.sndMechanic, 5, 0, 0, 0, 0)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_arm_down", KEY_S, 0, "Crane: Arm Down")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_arm_down", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.armUpDown > 1 then return end

	local TR1 = LIBTrace.TraceAttachmentToAttachment(veh, "d1", "u1")
	if TR1 and TR1.Hit then return end

	local TR2 = LIBTrace.TraceAttachmentToAttachment(veh, "d4", "u4")
	if TR2 and TR2.Hit then return end

	vat.armUpDown = vat.armUpDown + FrameTime() * 0.1
	LIBBones.ChangePoseParameter(veh, "crane_up_down", vat.armUpDown)

	self:SoundEdit(vat.sndMechanic, 4, 100, 0, 1, 0)

end, nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	self:SoundEdit(vat.sndMechanic, 5, 0, 0, 0, 0)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_arm_up", KEY_W, 0, "Crane: Arm Up")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_arm_up", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.armUpDown < 0 then return end

	local TR1 = LIBTrace.TraceAttachmentToAttachment(veh, "d2", "u2")
	if TR1 and TR1.Hit then return end

	local TR2 = LIBTrace.TraceAttachmentToAttachment(veh, "d3", "u3")
	if TR2 and TR2.Hit then return end

	vat.armUpDown = vat.armUpDown - FrameTime() * 0.1
	LIBBones.ChangePoseParameter(veh, "crane_up_down", vat.armUpDown)

	self:SoundEdit(vat.sndMechanic, 4, 100, 0, 1, 0)

end, nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	self:SoundEdit(vat.sndMechanic, 5, 0, 0, 0, 0)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_hook_left", KEY_2, 0, "Crane: Turn Hook Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_hook_left", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	vat.turnHook = vat.turnHook - FrameTime() * 30
	LIBBones.ChangePoseParameter(veh, "hook_turning", 180 - vat.turnHook)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_hook_right", KEY_3, 0, "Crane: Turn Hook Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_hook_right", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	vat.turnHook = vat.turnHook + FrameTime() * 30
	LIBBones.ChangePoseParameter(veh, "hook_turning", 180 - vat.turnHook)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_turnspeed_up", KEY_PAD_PLUS, 0, "Crane: Turn Speed Increase")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_turnspeed_up", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.turnSpeed == 15 then return end

	vat.turnSpeed = vat.turnSpeed + 5
	veh:EmitSound(CONSTANTS.sndClick)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_turnspeed_down", KEY_PAD_MINUS, 0, "Crane: Turn Speed Decrease")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_turnspeed_down", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	if vat.turnSpeed == 5 then return end

	vat.turnSpeed = vat.turnSpeed - 5
	veh:EmitSound(CONSTANTS.sndClick)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_turn_left", KEY_A, 0, "Crane: Turn Left")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_turn_left", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	local TR1 = LIBTrace.TraceAttachmentToAttachment(veh, "d1", "u1")
	if TR1 and TR1.Hit then return end

	local TR2 = LIBTrace.TraceAttachmentToAttachment(veh, "d2", "u2")
	if TR2 and TR2.Hit then return end

	vat.turning = vat.turning + FrameTime() * vat.turnSpeed
	LIBBones.ChangePoseParameter(veh, "crane_turning", vat.turning)

	self:SoundEdit(vat.sndRotate, 4, 100, 0, 1, 0)

end, nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	self:SoundEdit(vat.sndRotate, 5, 0, 0, 0, 0)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_turn_right", KEY_D, 0, "Crane: Turn Right")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_turn_right", function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	local TR1 = LIBTrace.TraceAttachmentToAttachment(veh, "d3", "u3")
	if TR1 and TR1.Hit then return end

	local TR2 = LIBTrace.TraceAttachmentToAttachment(veh, "d4", "u4")
	if TR2 and TR2.Hit then return end

	vat.turning = vat.turning - FrameTime() * vat.turnSpeed
	LIBBones.ChangePoseParameter(veh, "crane_turning", vat.turning)

	self:SoundEdit(vat.sndRotate, 4, 100, 0, 1, 0)

end, nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	self:SoundEdit(vat.sndRotate, 5, 0, 0, 0, 0)
end)

SLIGWOLF_ADDON:RegisterKeySettings("crane_ropespeed", KEY_1, 0.25, "Crane: Hook Speed")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_ropespeed", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	local ViewEnt = ply:GetViewEntity()
	if not IsValid(ViewEnt) then return end

	if ViewEnt == ply then
		ViewEnt = veh
	end

	if vat.ropeSpeed == 0.025 then
		vat.ropeSpeed = 0.05
		ViewEnt:EmitSound(CONSTANTS.sndClick)

		return
	else
		vat.ropeSpeed = 0.025
		ViewEnt:EmitSound(CONSTANTS.sndClick)

		return
	end
end)

local pos1Offset = Vector(0, 0, 10)
local pos2Offset = Vector(0, 0, -10)

SLIGWOLF_ADDON:RegisterKeySettings("crane_grab_release", KEY_F, 0.5, "Crane: Grab / Release Object")
SLIGWOLF_ADDON:RegisterVehicleOrder("crane_grab_release", nil, function(self, ply, veh)
	if not veh.sligwolf_is_cranetruck_crane then return end
	local vat = self:GetEntityTable(veh)

	local craneHook = vat.partHookEnt
	if not IsValid(craneHook) then return end

	local BG = LIBEntities.GetBodygroupMeshId(veh, 1)

	if vat.isObjOnHook then
		vat.isObjOnHook = false

		if BG == 0 then
			craneHook:EmitSound(CONSTANTS.sndCrowbarHitWorld)
		else
			craneHook:EmitSound(CONSTANTS.sndMagnetRelease)
		end

		if not IsValid(vat.hookConstraintEnt) then return end
		vat.hookConstraintEnt:Remove()

		return
	end

	local pos = craneHook:GetPos()

	LIBTrace.SetFilter(LIBTrace.GetSolidPropFilter)
	local tr = LIBTrace.TraceSimple(craneHook, pos + pos1Offset, pos + pos2Offset)
	LIBTrace.ResetFilter()

	local ent = tr.Entity

	if not IsValid(ent) then return end
	if ent:IsWorld() then return end

	if ent:GetSolid() ~= SOLID_VPHYSICS then return end
	if ent:GetMoveType() ~= MOVETYPE_VPHYSICS then return end
	if ent.sligwolf_blockedprop then return end

	local Allow = LIBEntities.ConstraintIsAllowed(ent, ply)
	if not Allow then return end

	local Check = LIBConstraints.GetAllSolidlyConstrainedEntities(veh)

	for k, v in pairs(Check) do
		if not IsValid(v) then continue end
		if v == ent then return end
	end

	local constraintEnt = LIBConstraints.Weld(craneHook, ent)
	if not IsValid(constraintEnt) then
		veh:Remove()

		return
	end

	vat.hookConstraintEnt = constraintEnt
	vat.isObjOnHook = true

	if BG == 0 then
		craneHook:EmitSound(CONSTANTS.sndCrowbarHitWorld)
	else
		craneHook:EmitSound(CONSTANTS.sndMagnetToggle)
	end
end)

return true


