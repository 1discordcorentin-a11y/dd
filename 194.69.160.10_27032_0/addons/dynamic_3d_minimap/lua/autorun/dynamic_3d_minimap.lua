-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/autorun/dynamic_3d_minimap.lua
if not NikNaks then
	local ok, err = pcall( require, "niknaks" )

	if not ok or not NikNaks then
		local msg = "[Dynamic 3D Minimap] FATAL: the NikNaks module is missing. " ..
			"Install the NikNaks addon (lua/includes/modules/niknaks.lua) next to this addon.\n"
		ErrorNoHalt( msg .. ( ok and "" or tostring( err ) .. "\n" ) )
		return
	end
end

DynamicMinimap = DynamicMinimap or {}

local DM = DynamicMinimap

DM.VERSION      = "3.0.0"
DM.DATA_VERSION = 1
DM.NAME         = "Dynamic 3D Minimap"
DM.PREFIX       = "[Minimap] "
DM.MsgColor     = Color( 90, 190, 255 )
DM.DataFolder   = "dynamic_minimap"

function DM.Msg( ... )
	MsgC( DM.MsgColor, DM.PREFIX, color_white, ... )
	MsgN()
end

function DM.Warn( ... )
	MsgC( DM.MsgColor, DM.PREFIX, Color( 255, 180, 60 ), ... )
	MsgN()
end

local SHARED = {
	"dynamic_minimap/shared/sh_enums.lua",
	"dynamic_minimap/shared/sh_util.lua",
	"dynamic_minimap/shared/sh_localization.lua",
	"dynamic_minimap/shared/sh_config.lua",
	"dynamic_minimap/shared/sh_permissions.lua",
	"dynamic_minimap/shared/sh_themes.lua",
	"dynamic_minimap/shared/sh_netstream.lua",
	"dynamic_minimap/shared/sh_mapdata.lua",
}

local SERVER_FILES = {
	"dynamic_minimap/server/sv_mapdata.lua",
	"dynamic_minimap/server/sv_editor.lua",
	"dynamic_minimap/server/sv_navigation.lua",
	"dynamic_minimap/server/sv_waypoints.lua",
}

local CLIENT_FILES = {

	"dynamic_minimap/client/cl_mapdata.lua",
	"dynamic_minimap/client/cl_loading.lua",
	"dynamic_minimap/client/geometry/cl_materials.lua",
	"dynamic_minimap/client/geometry/cl_surface_colours.lua",
	"dynamic_minimap/client/geometry/cl_water.lua",
	"dynamic_minimap/client/geometry/cl_extract.lua",
	"dynamic_minimap/client/geometry/cl_relief.lua",
	"dynamic_minimap/client/geometry/cl_spatial.lua",
	"dynamic_minimap/client/geometry/cl_surface_query.lua",
	"dynamic_minimap/client/geometry/cl_zone_projection.lua",
	"dynamic_minimap/client/geometry/cl_props.lua",
	"dynamic_minimap/client/geometry/cl_bake_cache.lua",
	"dynamic_minimap/client/geometry/cl_bake.lua",

	"dynamic_minimap/client/ui/cl_style.lua",
	"dynamic_minimap/client/ui/cl_keycaps.lua",
	"dynamic_minimap/client/render/cl_camera.lua",
	"dynamic_minimap/client/render/cl_indoor.lua",
	"dynamic_minimap/client/render/cl_zones.lua",
	"dynamic_minimap/client/render/cl_renderzones.lua",
	"dynamic_minimap/client/render/cl_navigation.lua",
	"dynamic_minimap/client/render/cl_marker.lua",
	"dynamic_minimap/client/render/cl_npcs.lua",
	"dynamic_minimap/client/render/cl_native_props.lua",
	"dynamic_minimap/client/render/cl_renderer.lua",
	"dynamic_minimap/client/render/cl_hud.lua",
	"dynamic_minimap/client/render/cl_fullscreen.lua",

	"dynamic_minimap/client/editor/cl_editor_state.lua",
	"dynamic_minimap/client/editor/cl_editor_pick.lua",
	"dynamic_minimap/client/editor/cl_editor_gizmo.lua",
	"dynamic_minimap/client/editor/cl_editor_render.lua",
	"dynamic_minimap/client/editor/cl_editor_ui.lua",

	"dynamic_minimap/client/ui/cl_settings.lua",
	"dynamic_minimap/client/ui/cl_spawnmenu.lua",
}

local function loadShared( path )
	if SERVER then AddCSLuaFile( path ) end
	include( path )
end

local function loadServer( path )
	if SERVER then include( path ) end
end

local function loadClient( path )
	if SERVER then
		AddCSLuaFile( path )
	else
		include( path )
	end
end

for _, path in ipairs( SHARED ) do loadShared( path ) end
for _, path in ipairs( SERVER_FILES ) do loadServer( path ) end
for _, path in ipairs( CLIENT_FILES ) do loadClient( path ) end

DM.Msg( "loaded v", DM.VERSION, " (", SERVER and "server" or "client", ")" )

