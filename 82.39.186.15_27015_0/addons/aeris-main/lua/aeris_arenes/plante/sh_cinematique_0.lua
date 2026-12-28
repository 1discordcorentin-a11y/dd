-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/plante/sh_cinematique.lua
local CONFIG = {
	TRANSITION_TIME = 2.75,
	TRANSITION_COVERED = 0.45,
	TRANSITION_REVEAL = 2.35,
	SCENE = {NONE = 0, HOLD = 1, INTRO = 2, OUTRO = 3},
	WALK_SPEED = 200,
	TURN_RATE = 360,
	MAX_WALK_ANGLE = 60,
	WAYPOINT_RADIUS = 30,
	STUCK_TIME = 6,
	EPREUVE_MIN = Vector(-16376, -5974, -13100),
	EPREUVE_MAX = Vector(312, -1358, -9320),
	INTRO_START = Vector(-1982, -3666, -12374),
	INTRO_ANGLES = Angle(0, 180, 0),
	OUTRO_GATHER = Vector(-11732, -3666, -12704),
	OUTRO_GATHER_RADIUS = 800,
}

local DOOR_IN = {fixed = Vector(-3032, -3746, -12284)}
local FENCE = {fixed = Vector(-11382, -3816, -12464)}
local BEHIND = {follow = Vector(220, 0, 110)}
local DOOR_OUT = {fixed = Vector(-13032, -3746, -12244)}

CONFIG.STEPS = {
	[CONFIG.SCENE.INTRO] = {
		{walk = Vector(-2432, -3666, -12374), cam = DOOR_IN},
		{walk = Vector(-2932, -3666, -12664), cam = DOOR_IN},
		{walk = "entry", cam = BEHIND},
		{
			time = 3.5,
			from = Vector(-4832, -4666, -12194),
			to = Vector(-8532, -4666, -12194),
			lookFrom = Vector(-5332, -3666, -12715),
			lookTo = Vector(-9032, -3666, -12715),
		},
		{
			time = 2.5,
			from = Vector(-11332, -3116, -12294),
			to = Vector(-11732, -3116, -12344),
			lookFrom = Vector(-13810, -3666, -12319),
			lookTo = Vector(-13810, -3666, -12319),
		},
	},
	[CONFIG.SCENE.OUTRO] = {
		{
			time = 3,
			from = Vector(-11382, -3816, -12464),
			to = Vector(-11532, -3766, -12494),
			lookFrom = Vector(-12156, -3666, -12674),
			lookTo = Vector(-12156, -3666, -12674),
		},
		{walk = Vector(-12482, -3666, -12704), cam = FENCE},
		{walk = Vector(-13182, -3666, -12664), cam = BEHIND},
		{walk = Vector(-13682, -3666, -12374), cam = BEHIND},
		{walk = Vector(-14082, -3666, -12374), cam = DOOR_OUT},
	},
}

hook.Add("StartCommand", "aeris/arenes/plante/cinematique", function(ply, cmd)
	if ply:GetNWInt("AerisArenePlante", CONFIG.SCENE.NONE) == CONFIG.SCENE.NONE then return end

	cmd:ClearButtons()
	cmd:ClearMovement()
	if not ply:GetNWBool("AerisArenePlanteWalk") then return end

	local offset = ply:GetNWVector("AerisArenePlanteTarget") - ply:GetPos()
	offset.z = 0
	local wantedYaw = offset:Angle().y
	local yaw = math.ApproachAngle(ply:EyeAngles().y, wantedYaw, CONFIG.TURN_RATE * engine.TickInterval())
	cmd:SetViewAngles(Angle(0, yaw, 0))
	if math.abs(math.AngleDifference(yaw, wantedYaw)) <= CONFIG.MAX_WALK_ANGLE then
		cmd:SetForwardMove(CONFIG.WALK_SPEED)
	end
end)

return CONFIG

