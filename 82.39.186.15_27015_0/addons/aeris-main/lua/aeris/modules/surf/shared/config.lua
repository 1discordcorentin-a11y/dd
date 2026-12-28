-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/shared/config.lua
Aeris.Surf.Config = {
	Vehicle = "surfboard",
	Price = 6000,
	Boards = {
		{class = "surfboard_vague", texture = "vague", name = "Surf Vague", color = Color(31, 159, 210)},
		{class = "surfboard_couchant", texture = "couchant", name = "Surf Couchant", color = Color(236, 75, 123)},
		{class = "surfboard_ball", texture = "ball", name = "Surf Poké Ball", color = Color(227, 37, 43)},
		{class = "surfboard_tropicale", texture = "tropicale", name = "Surf Tropical", color = Color(43, 183, 125)},
		{class = "surfboard_sharpedo", texture = "sharpedo", name = "Surf Sharpedo", color = Color(31, 76, 150)},
	},
	QuestBoards = {
		{class = "surfboard_magicarpe", texture = "magicarpe", name = "Surf Magicarpe doré", color = Color(246, 176, 40)},
	},

	ToggleCooldown = 1,
	CheckInterval = 0.25,
	MinDepth = 45,
	BeachDepth = 9,
	ShallowDepth = 34,
	ShallowDrag = 4,
	SeaReach = 200,

	DeckHeight = 4,
	SnapHeight = 6,
	RiseSpeed = 170,
	RisePull = 9,

	CruiseSpeed = 300,
	MaxSpeed = 520,
	Accel = 230,
	SteerSpeed = 40,
	GlideDrag = 0.22,
	OverDrag = 0.55,
	BrakeAngle = 130,
	BrakeDecel = 380,
	TurnSlow = 200,
	TurnFast = 85,
	TurnAir = 0.35,
	CarveLoss = 0.35,
	JumpSpeed = 230,

	WaveMinSpeed = 60,
	WaveForce = 4500,
	WaveMaxForce = 260,
	WaveMaxBrake = 100,

	Sequence = "roller_crouch",
	StanceYaw = -70,
	HeadTurn = 45,
}

