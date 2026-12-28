-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/combat/sh_epreuve.lua
local CONFIG = {
	MAP = AerisArenes.MAP,
	PUNCH_TIME = 0.2,
	HOLD_TIME = 0.3,
	RETRACT_TIME = 0.6,
	COOLDOWN = 1,
	TRIGGER_DIST = 400,
	REACH = 300,
	HAND_OUT = 20,
	PUSH_SPEED = 1400,
	ROOT_ZONE = 150,
	REPUSH_INTERVAL = 0.3,
	GLOVE_HEIGHT = 30,
	PLAYER_RADIUS = 16,
	CUP_RADIUS = 70,
	FALL_MARGIN = 200,
	FINISH_HEIGHT = 150,
	BARREL_POS = Vector(-12609.5, -13637.3, -13522.3),
	BARREL_SPEED = 60,
	CUP_ANGLES = Angle(0, 180, 0),
	STAGE_END_DELAY = 1.5,
	TRANSITION_TIME = 2.75,
	TRANSITION_REVEAL = 2.35,
	SCENE = {NONE = 0, WALK_IN = 1, WALK_OUT = 2, HOLD = 3},
	SPAWN = Vector(-156.36, -13644.34, -11124.92),
	SPAWN_ANGLES = Angle(0, 180, 0),
	PATH_IN = {
		Vector(-735.7, -13635.7, -11491),
		Vector(-1235.7, -13635.7, -11622),
		Vector(-1585.7, -13635.7, -11622),
	},
	PATH_OUT = {
		Vector(-11286.3, -13635.7, -14047),
		Vector(-11736.3, -13635.7, -13968),
		Vector(-12036.3, -13635.7, -13822),
	},
	WALK_SPEED = 110,
	TURN_RATE = 240,
	STAGES = {
		{cup = Vector(-1764.9, -13648.7, -11589.1), finish = Vector(-3857.01, -13634.99, -12228.85)},
		{cup = Vector(-4706, -13636, -12272), finish = Vector(-6756.08, -13634.02, -12906.55)},
		{cup = Vector(-7660.03, -13642.46, -12974.27), finish = Vector(-10856.19, -13635.56, -13951.44)},
	},
	GLOVES = {
		{wall = Vector(-5743, -13951, -12665), far = Vector(-5141, -13951, -12481), width = 210},
		{wall = Vector(-6797, -14240, -12987), far = Vector(-6195, -14240, -12803), width = 210},
		{wall = Vector(-5793, -13006, -12681), far = Vector(-5191, -13006, -12496), width = 210},
		{wall = Vector(-6797, -13269, -12987), far = Vector(-6195, -13269, -12803), width = 210},
		{wall = Vector(-6195, -13636, -12803), far = Vector(-5592, -13636, -12619), width = 210},
		{wall = Vector(-8082, -13531, -13172), far = Vector(-8684, -13531, -13356), width = 210},
		{wall = Vector(-8835, -14266, -13402), far = Vector(-8233, -14266, -13218), width = 210},
		{wall = Vector(-9538, -13269, -13617), far = Vector(-8935, -13269, -13433), width = 210},
		{wall = Vector(-10090, -13006, -13786), far = Vector(-9488, -13006, -13601), width = 210},
		{wall = Vector(-9990, -14161, -13755), far = Vector(-9990, -13688, -13755), width = 210},
		{wall = Vector(-9387, -13636, -13571), far = Vector(-9839, -13636, -13709), width = 210},
		{wall = Vector(-10241, -13400, -13832), far = Vector(-9889, -13400, -13724), width = 158},
		{wall = Vector(-9664, -13164, -13655), far = Vector(-9664, -13531, -13655), width = 158},
		{wall = Vector(-9387, -13872, -13571), far = Vector(-9739, -13872, -13678), width = 158},
		{wall = Vector(-9613, -14371, -13640), far = Vector(-9613, -14003, -13640), width = 157},
	},
}

CONFIG.PHASE = {IDLE = 0, PUNCH = 1, HOLD = 2, RETRACT = 3}

for _, glove in ipairs(CONFIG.GLOVES) do
	glove.dir = (glove.far - glove.wall):GetNormalized()
	glove.side = glove.dir:Cross(Vector(0, 0, 1)):GetNormalized()
	glove.length = glove.wall:Distance(glove.far)
	glove.reach = math.min(glove.length, CONFIG.REACH)
end

return CONFIG

