-- oink.industries
-- lua source: addons/lbdh_walking_sound/lua/lbdh/footsteps_registry.lua

-- LBDH Walking Sound - registre des sons
-- Basé sur "EFT Footsteps" par DBotThePony (licence MIT), rendu autonome (sans DLib).
-- Les fichiers .ogg (sound/eft/) sont fournis aux clients par le pack workshop "Military Stuff 1".

local registry = {
	walk = {},
	run = {},
	sprint = {},
	turn = {},
	stop = {},
	landing = {},
	jump = {},
	gear = {},
	gearfast = {},
}

-- fichiers défectueux exclus par l'auteur d'origine
local blacklist = {
	['eft/walk_wood_11.ogg'] = true,
	['eft/walk_wood_thin_08.ogg'] = true,
	['eft/sprint_asphalt_07.ogg'] = true,
}

local function reg(category, mattype, basename, from, to, format)
	local target = registry[category][mattype]

	if not target then
		target = {}
		registry[category][mattype] = target
	end

	for i = from, to do
		local path = 'eft/' .. basename .. string.format(format or '%.2d', i) .. '.ogg'

		if not blacklist[path] then
			target[#target + 1] = path
		end
	end
end

reg('walk', MAT_WOOD, 'walk_wood_', 1, 24)
reg('turn', MAT_WOOD, 'turn_wood_', 1, 5)
reg('stop', MAT_WOOD, 'stop_wood_', 1, 6)
reg('sprint', MAT_WOOD, 'sprint_wood_', 1, 13)
reg('run', MAT_WOOD, 'run_wood_', 1, 10)
reg('landing', MAT_WOOD, 'landing_wood_', 1, 9)
reg('jump', MAT_WOOD, 'jump_wood_', 1, 6)

reg('walk', MAT_METAL, 'walk_metal', 1, 6, '%d')
reg('turn', MAT_METAL, 'turn_metal', 1, 3, '%d')
reg('stop', MAT_METAL, 'stop_metal', 1, 3, '%d')
reg('sprint', MAT_METAL, 'sprint_metal', 1, 6, '%d')
reg('run', MAT_METAL, 'run_metal', 1, 6, '%d')
reg('landing', MAT_METAL, 'landing_metal', 1, 3, '%d')
reg('jump', MAT_METAL, 'jump_metal', 1, 3, '%d')

reg('walk', MAT_SLOSH, 'walk_puddle_', 1, 9)
reg('turn', MAT_SLOSH, 'turn_puddle_', 1, 4)
reg('stop', MAT_SLOSH, 'stop_puddle_', 1, 4)
reg('sprint', MAT_SLOSH, 'sprint_puddle_', 1, 10)
reg('run', MAT_SLOSH, 'run_puddle_', 1, 9)
reg('landing', MAT_SLOSH, 'landing_puddle_', 1, 4)
reg('jump', MAT_SLOSH, 'jump_puddle_', 1, 4)

reg('walk', MAT_GLASS, 'walk_whole_glass_', 1, 12)
reg('turn', MAT_GLASS, 'turn_whole_glass_', 1, 7)
reg('stop', MAT_GLASS, 'stop_whole_glass_', 1, 6)
reg('sprint', MAT_GLASS, 'sprint_whole_glass_', 1, 12)
reg('run', MAT_GLASS, 'run_whole_glass_', 1, 12)
reg('landing', MAT_GLASS, 'landing_whole_glass_', 1, 8)
reg('jump', MAT_GLASS, 'jump_whole_glass_', 1, 6)

for _, mat in ipairs({MAT_CONCRETE, MAT_TILE}) do
	reg('walk', mat, 'walk_concrete', 1, 6, '%d')
	reg('turn', mat, 'turn_concrete', 1, 3, '%d')
	reg('stop', mat, 'stop_asphalt_', 1, 8)
	reg('sprint', mat, 'sprint_asphalt_', 1, 17)
	reg('run', mat, 'run_concrete', 1, 6, '%d')
	reg('landing', mat, 'landing_concrete', 1, 3, '%d')
	reg('jump', mat, 'jump_concrete', 1, 3, '%d')
end

for _, mat in ipairs({MAT_DIRT, MAT_SAND}) do
	reg('walk', mat, 'soil_walk_', 1, 8)
	reg('turn', mat, 'soil_turn_', 1, 5)
	reg('stop', mat, 'soil_stop_', 1, 4)
	reg('sprint', mat, 'soil_sprint_', 1, 8)
	reg('run', mat, 'soil_run_', 1, 8)
	reg('landing', mat, 'soil_landing_', 1, 4)
	reg('jump', mat, 'soil_jump_', 1, 4)
end

reg('walk', MAT_GRATE, 'walk_proflist_', 1, 10)
reg('turn', MAT_GRATE, 'turn_proflist_', 1, 5)
reg('stop', MAT_GRATE, 'stop_proflist_', 1, 2)
reg('sprint', MAT_GRATE, 'sprint_proflist_', 1, 12)
reg('run', MAT_GRATE, 'run_proflist_', 1, 10)
reg('landing', MAT_GRATE, 'landing_proflist_', 1, 5)
reg('jump', MAT_GRATE, 'jump_proflist_', 1, 5)

reg('walk', MAT_VENT, 'walk_metal_thin_', 1, 20)
reg('turn', MAT_VENT, 'turn_metal_thin_', 1, 10)
reg('stop', MAT_VENT, 'stop_metal_thin_', 1, 7)
reg('sprint', MAT_VENT, 'sprint_metal_thin_', 1, 22)
reg('run', MAT_VENT, 'run_metal_thin_', 1, 19)
reg('landing', MAT_VENT, 'landing_metal_thin_', 1, 12)
reg('jump', MAT_VENT, 'jump_metal_thin_', 1, 10)

reg('walk', MAT_GRASS, 'walk2_grasslow_', 1, 8)
reg('turn', MAT_GRASS, 'turn2_grasslow_', 1, 6)
reg('sprint', MAT_GRASS, 'sprint2_grasslow_', 1, 8)
reg('run', MAT_GRASS, 'run2_grasslow_', 1, 8)
reg('stop', MAT_GRASS, 'stop_grasslow_', 1, 5)
reg('landing', MAT_GRASS, 'landing_grasslow_', 1, 8)
reg('jump', MAT_GRASS, 'jump_grasslow_', 1, 6)

reg('walk', MAT_PLASTIC, 'walk_plastic_', 1, 16)
reg('turn', MAT_PLASTIC, 'turn_plastic_', 1, 5)
reg('sprint', MAT_PLASTIC, 'sprint_plastic_', 1, 12)
reg('run', MAT_PLASTIC, 'run_plastic_', 1, 16)
reg('stop', MAT_PLASTIC, 'stop_plastic_', 1, 6)
reg('landing', MAT_PLASTIC, 'landing_plastic_', 1, 6)
reg('jump', MAT_PLASTIC, 'jump_plastic_', 1, 5)

reg('walk', 'gravel', 'walk_gravel_', 1, 13)
reg('turn', 'gravel', 'turn_gravel_', 1, 8)
reg('stop', 'gravel', 'stop_gravel_', 1, 6)
reg('sprint', 'gravel', 'sprint_gravel_', 1, 12)
reg('run', 'gravel', 'run_gravel_', 1, 8)
reg('landing', 'gravel', 'landing_gravel_', 1, 9)
reg('jump', 'gravel', 'jump_gravel_', 1, 3)

reg('walk', 'wood_panel', 'walk_wood_thin_', 1, 12)
reg('run', 'wood_panel', 'run_wood_thin_', 1, 12)
reg('sprint', 'wood_panel', 'sprint_wood_thin_', 1, 12)
reg('turn', 'wood_panel', 'turn_wood_thin_', 1, 6)
reg('stop', 'wood_panel', 'stop_wood_thin_', 1, 5)
reg('jump', 'wood_panel', 'jump_wood_thin_', 1, 4)
reg('landing', 'wood_panel', 'landing_wood_thin_', 1, 8)

reg('walk', MAT_SNOW, 'snow_walk_', 1, 14)
reg('run', MAT_SNOW, 'snow_run_', 1, 8)
reg('sprint', MAT_SNOW, 'snow_sprint_', 1, 11)
reg('turn', MAT_SNOW, 'snow_turn_', 1, 5)
reg('stop', MAT_SNOW, 'snow_stop_', 1, 4)
reg('jump', MAT_SNOW, 'snow_jump_', 1, 2)
reg('landing', MAT_SNOW, 'snow_land_', 1, 3)

reg('gear', 1, 'gear_stereo', 1, 20, '%d')
reg('gearfast', 1, 'gear_fast_stereo', 1, 6, '%d')

return registry

