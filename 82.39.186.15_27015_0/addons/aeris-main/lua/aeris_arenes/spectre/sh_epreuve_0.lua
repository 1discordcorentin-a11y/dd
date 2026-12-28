-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/spectre/sh_epreuve.lua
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
	BARREL_POS = Vector(-12609.5, 1262.7, -13522.3),
	BARREL_SPEED = 60,
	CUP_ANGLES = Angle(0, 180, 0),
	STAGE_END_DELAY = 1.5,
	TRANSITION_TIME = 2.75,
	TRANSITION_REVEAL = 2.35,
	SCENE = {NONE = 0, WALK_IN = 1, WALK_OUT = 2, HOLD = 3},
	SPAWN = Vector(-156.36, 1255.66, -11124.92),
	SPAWN_ANGLES = Angle(0, 180, 0),
	PATH_IN = {
		Vector(-735.7, 1264.3, -11491),
		Vector(-1235.7, 1264.3, -11622),
		Vector(-1585.7, 1264.3, -11622),
	},
	PATH_OUT = {
		Vector(-11286.3, 1264.3, -14047),
		Vector(-11736.3, 1264.3, -13968),
		Vector(-12036.3, 1264.3, -13822),
	},
	WALK_SPEED = 110,
	TURN_RATE = 240,
	STAGES = {
		{cup = Vector(-1764.9, 1251.3, -11589.1), finish = Vector(-3857.01, 1265.01, -12228.85)},
		{cup = Vector(-4706, 1264, -12272), finish = Vector(-6756.08, 1265.98, -12906.55)},
		{cup = Vector(-7660.03, 1257.54, -12974.27), finish = Vector(-10856.19, 1264.44, -13951.44)},
	},
	GLOVES = {
		{wall = Vector(-5743, 949, -12665), far = Vector(-5141, 949, -12481), width = 210},
		{wall = Vector(-6797, 660, -12987), far = Vector(-6195, 660, -12803), width = 210},
		{wall = Vector(-5793, 1894, -12681), far = Vector(-5191, 1894, -12496), width = 210},
		{wall = Vector(-6797, 1631, -12987), far = Vector(-6195, 1631, -12803), width = 210},
		{wall = Vector(-6195, 1264, -12803), far = Vector(-5592, 1264, -12619), width = 210},
		{wall = Vector(-8082, 1369, -13172), far = Vector(-8684, 1369, -13356), width = 210},
		{wall = Vector(-8835, 634, -13402), far = Vector(-8233, 634, -13218), width = 210},
		{wall = Vector(-9538, 1631, -13617), far = Vector(-8935, 1631, -13433), width = 210},
		{wall = Vector(-10090, 1894, -13786), far = Vector(-9488, 1894, -13601), width = 210},
		{wall = Vector(-9990, 739, -13755), far = Vector(-9990, 1212, -13755), width = 210},
		{wall = Vector(-9387, 1264, -13571), far = Vector(-9839, 1264, -13709), width = 210},
		{wall = Vector(-10241, 1500, -13832), far = Vector(-9889, 1500, -13724), width = 158},
		{wall = Vector(-9664, 1736, -13655), far = Vector(-9664, 1369, -13655), width = 158},
		{wall = Vector(-9387, 1028, -13571), far = Vector(-9739, 1028, -13678), width = 158},
		{wall = Vector(-9613, 529, -13640), far = Vector(-9613, 897, -13640), width = 157},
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

