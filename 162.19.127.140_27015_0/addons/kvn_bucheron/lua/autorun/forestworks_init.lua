-- oink.industries
-- lua source: addons/kvn_bucheron/lua/autorun/forestworks_init.lua







ForestWorks = ForestWorks or {}
ForestWorks.Version = "1.9.12"

local FW = ForestWorks
local ROOT = "forestworks/"


FW.ConfigFiles = {
	"sh_config.lua",
	"sh_language.lua",
}

local shared = {
	"sh_config.lua",
	"sh_language.lua",
	"sh_util.lua",
	"sh_items.lua",
	"sh_recipes.lua",
	"sh_levels.lua",
	"sh_movement.lua",
	"sh_spawnmenu.lua",
	"sh_sawline_hull.lua",
	"sh_cartpull.lua",
}

local server = {
	"sv_database.lua",
	"sv_network.lua",
	"sv_playerdata.lua",
	"sv_economy.lua",
	"sv_contracts.lua",
	"sv_ecology.lua",
	"sv_world.lua",
	"sv_fixednodes.lua",
	"sv_harvest.lua",
	"sv_transport.lua",
	"sv_planting.lua",
	"sv_handplant.lua",
	"sv_stations.lua",
	"sv_power.lua",
	"sv_equipment.lua",
	"sv_players.lua",
	"sv_tutorial.lua",
	"sv_admin.lua",
	"sv_resources.lua",
}

local client = {
	"cl_kvn_dessin.lua",
	"cl_theme.lua",
	"cl_state.lua",
	"cl_woundmesh.lua",
	"cl_visuals.lua",
	"cl_meadow.lua",
	"cl_tier.lua",
	"cl_benchpose.lua",
	"cl_benchproducts.lua",
	"cl_carrypose.lua",
	"cl_carry.lua",
	"cl_pullpose.lua",
	"cl_cartpull.lua",
	"cl_axepose.lua",
	"cl_axe.lua",
	"cl_treerig.lua",
	"cl_growthpose.lua",
	"cl_growth.lua",
	"cl_plantpose.lua",
	"cl_plant.lua",
	"cl_notifications.lua",
	"cl_hud.lua",
	"cl_menu.lua",
	"cl_stations.lua",
}

if SERVER then
	AddCSLuaFile()

	for _, name in ipairs(shared) do AddCSLuaFile(ROOT .. name) end
	for _, name in ipairs(client) do AddCSLuaFile(ROOT .. name) end
end

for _, name in ipairs(shared) do include(ROOT .. name) end

for _, name in ipairs(SERVER and server or client) do include(ROOT .. name) end

if SERVER then
	MsgN("[ForestWorks] v" .. FW.Version .. " chargé.")
end

