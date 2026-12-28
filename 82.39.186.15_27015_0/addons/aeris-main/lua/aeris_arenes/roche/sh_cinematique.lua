-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/roche/sh_cinematique.lua
local CONFIG = include("aeris_arenes/roche/sh_epreuve.lua")

local SCENE = CONFIG.SCENE
local PATHS = {
	[SCENE.WALK_IN] = CONFIG.PATH_IN,
	[SCENE.WALK_OUT] = CONFIG.PATH_OUT,
}
local MAX_WALK_ANGLE = 60

hook.Add("StartCommand", "aeris/arenes/roche/cinematic-control", function(ply, cmd)
	local scene = ply:GetNWInt("AerisAreneRocheScene", SCENE.NONE)
	if scene == SCENE.NONE or scene == SCENE.PLAY then return end

	cmd:ClearButtons()
	cmd:ClearMovement()
	local path = PATHS[scene]
	if not path then
		return
	end

	local target = path[ply:GetNWInt("AerisAreneRocheWaypoint", 1)]
	if not target then return end

	local offset = target - ply:GetPos()
	offset.z = 0
	local wantedYaw = offset:Angle().y
	local currentYaw = ply:EyeAngles().y
	local yaw = math.ApproachAngle(currentYaw, wantedYaw, CONFIG.TURN_RATE * engine.TickInterval())
	cmd:SetViewAngles(Angle(0, yaw, 0))
	if math.abs(math.AngleDifference(yaw, wantedYaw)) <= MAX_WALK_ANGLE then cmd:SetForwardMove(CONFIG.WALK_SPEED) end
end)

