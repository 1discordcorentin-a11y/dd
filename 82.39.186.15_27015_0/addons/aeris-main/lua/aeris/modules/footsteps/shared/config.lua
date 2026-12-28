-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/footsteps/shared/config.lua
Aeris.Footsteps = Aeris.Footsteps or {}

Aeris.Footsteps.SOUND_ROOT = "aeris/footsteps"
Aeris.Footsteps.DEFAULT_POKEMON_CATEGORY = "beast"
Aeris.Footsteps.DEFAULT_POKEMON_SIZE = "m"
Aeris.Footsteps.DEFAULT_SURFACE = "soil"
Aeris.Footsteps.DEFAULT_TRAINER_SURFACE = Aeris.Footsteps.DEFAULT_SURFACE
Aeris.Footsteps.FLY_SOUND = "aeris/footsteps/fly/01.ogg"
Aeris.Footsteps.FLY_INTERVAL = 1
Aeris.Footsteps.FLY_VOLUME_MIN = 0.3
Aeris.Footsteps.FLY_VOLUME_MAX = 0.55
Aeris.Footsteps.FLY_PITCH_MIN = 90
Aeris.Footsteps.FLY_PITCH_MAX = 110

Aeris.Footsteps.SURFACES = {
	"soil",
	"grass",
	"sand",
	"gravel",
	"wood",
	"metal",
	"water",
	"ice",
	"snow",
	"mud",
	"carpet",
	"tile",
	"concrete",
	"dummy"
}


Aeris.Footsteps.VOLUME = 0.4
Aeris.Footsteps.LEVEL = 65
Aeris.Footsteps.PITCH_MIN = 95
Aeris.Footsteps.PITCH_MAX = 105

Aeris.Footsteps.SIZE_FALLBACKS = {
	xss = {"xs", "s", "m"},
	xs = {"s", "m", "xss"},
	s = {"m", "xs", "l"},
	m = {"s", "l", "xs"},
	l = {"m", "xl", "s"},
	xl = {"l", "m"},
	xxl = {"xl", "l", "m"}
}

Aeris.Footsteps.POKEMON_SIZES = {
	beast = {"l", "m", "s", "xl", "xs", "xss"},
	bird = {"l", "m", "s", "xl"},
	bug = {"m", "s"},
	cartoon = {"l", "m", "s", "xs", "xss"},
	dig = {"l", "m", "s"},
	dinosaur = {"l", "m", "s", "xl", "xs", "xss"},
	drag = {"l", "m", "s", "xs"},
	fish = {"m"},
	gel = {"l", "m", "s"},
	hoof = {"l", "m", "s", "xl"},
	humanoid = {"l", "m", "s", "xl", "xs"},
	robot = {"l", "m", "s"},
	rock = {"l", "m", "s"},
	roll = {"m", "s", "xs"},
	web = {"l", "m", "s"}
}

Aeris.Footsteps.SURFACE_MAP = {
	{"grass", "grass"},
	{"dirt", "soil"},
	{"mud", "mud"},
	{"sand", "sand"},
	{"gravel", "gravel"},
	{"rock", "gravel"},
	{"concrete", "concrete"},
	{"tile", "tile"},
	{"metal", "metal"},
	{"grate", "metal"},
	{"chainlink", "metal"},
	{"wood", "wood"},
	{"wood_panel", "wood"},
	{"wood_crate", "wood"},
	{"carpet", "carpet"},
	{"rug", "carpet"},
	{"snow", "snow"},
	{"ice", "ice"},
	{"slime", "mud"},
	{"water", "water"},
	{"wade", "water"},
	{"glass", "tile"},
	{"ceiling", "tile"},
	{"plaster", "concrete"},
	{"brick", "concrete"},
	{"default", "soil"}
}

