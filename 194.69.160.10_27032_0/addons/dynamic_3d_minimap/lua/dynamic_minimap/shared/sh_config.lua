-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/shared/sh_config.lua
local DM = DynamicMinimap

DM.Config = DM.Config or {}
local Config = DM.Config

Config.Defs   = {}
Config.Order  = {}
Config.Groups = {}

local cvarCache = {}

local function register( def )
	assert( def.name and def.type and def.realm, "invalid config definition" )

	def.label = def.label or def.name
	def.help  = def.help or ""
	def.group = def.group or "General"

	Config.Defs[def.name] = def
	Config.Order[#Config.Order + 1] = def

	Config.Groups[def.group] = Config.Groups[def.group] or {}
	local grp = Config.Groups[def.group]
	grp[#grp + 1] = def

	if def.realm == "sv" then
		if SERVER then
			CreateConVar( def.name, tostring( def.default ), { FCVAR_ARCHIVE, FCVAR_REPLICATED }, def.help )
		end
	elseif CLIENT then
		CreateConVar( def.name, tostring( def.default ), { FCVAR_ARCHIVE }, def.help )
	end

	return def
end

Config.Register = register

local function cvar( name )
	local cv = cvarCache[name]
	if cv == nil or cv == false then
		cv = GetConVar( name ) or false
		cvarCache[name] = cv
	end
	return cv or nil
end

function Config.Get( name )
	local def = Config.Defs[name]
	local cv = cvar( name )

	if not cv then
		if not def then return nil end
		if def.type == "string" then return def.default end
		if def.type == "bool" then
			return def.default == true
				or def.default == 1
				or def.default == "1"
				or def.default == "true"
		end
		return tonumber( def.default ) or 0
	end

	if not def then return cv:GetString() end

	if def.type == "bool" then
		return cv:GetBool()
	elseif def.type == "int" then
		local v = cv:GetInt()
		if def.min then v = math.max( v, def.min ) end
		if def.max then v = math.min( v, def.max ) end
		return v
	elseif def.type == "float" then
		local v = cv:GetFloat()
		if def.min then v = math.max( v, def.min ) end
		if def.max then v = math.min( v, def.max ) end
		return v
	end

	return cv:GetString()
end

function Config.Coerce( def, value )
	if def.type == "bool" then
		return ( value == true or value == 1 or value == "1" or value == "true" ) and "1" or "0"
	elseif def.type == "int" then
		local v = math.floor( tonumber( value ) or tonumber( def.default ) or 0 )
		if def.min then v = math.max( v, def.min ) end
		if def.max then v = math.min( v, def.max ) end
		return tostring( v )
	elseif def.type == "float" then
		local v = tonumber( value ) or tonumber( def.default ) or 0
		if def.min then v = math.max( v, def.min ) end
		if def.max then v = math.min( v, def.max ) end
		return tostring( math.Round( v, 2 ) )
	end

	return string.sub( tostring( value ), 1, 64 )
end

register{ name = "dm_sv_enabled", default = 1, type = "bool", realm = "sv", group = "General",
	label = "Minimap enabled", help = "Master switch for the minimap on this server." }

register{ name = "dm_sv_theme", default = "standard", type = "string", realm = "sv", group = "Themes",
	label = "Server theme", help = "Default colour theme. Clients may override it when allowed." }

register{ name = "dm_sv_allow_client_theme", default = 1, type = "bool", realm = "sv", group = "Themes",
	label = "Allow client themes", help = "Let players pick their own colour theme." }

register{ name = "dm_sv_prop_lod", default = 2, type = "int", realm = "sv", group = "Rendering",
	min = 0, max = 3, label = "Prop detail",
	help = "Which static props are baked into the map: 0 none, 1 large only, 2 medium, 3 everything.",
	choices = { [0] = "Off", [1] = "Low", [2] = "Medium", [3] = "High" },
	rebake = true }

register{ name = "dm_sv_height_shading", default = 0.6, type = "float", realm = "sv", group = "Rendering",
	min = 0, max = 1, label = "Height shading",
	help = "Intensity of the altitude based shading baked into the map.", rebake = true }

register{ name = "dm_sv_face_shading", default = 0.7, type = "float", realm = "sv", group = "Rendering",
	min = 0, max = 1, label = "Slope shading",
	help = "Darkens faces by their slope and lights them from a fixed sun, so surfaces of the same material stay distinguishable.",
	rebake = true }

register{ name = "dm_sv_height_invert", default = 0, type = "bool", realm = "sv", group = "Rendering",
	label = "Invert height gradient",
	help = "Off: high ground is dark and low ground is light. On: the classic reversed gradient.",
	rebake = true }

register{ name = "dm_sv_foliage", default = 1, type = "bool", realm = "sv", group = "Rendering",
	label = "Trees and bushes",
	help = "Bake foliage silhouettes regardless of the prop detail level.", rebake = true }

register{ name = "dm_sv_water", default = 1, type = "bool", realm = "sv", group = "Rendering",
	label = "Render water", help = "Include water surfaces in the minimap." }

register{ name = "dm_sv_indoors", default = 1, type = "bool", realm = "sv", group = "Indoors",
	label = "Indoors support", help = "Cut away roofs and switch to floor plans when the player is inside." }

register{ name = "dm_sv_cutaway_height", default = 96, type = "int", realm = "sv", group = "Indoors",
	min = 0, max = 512, label = "Cutaway height",
	help = "Height above the player's eyes where indoor geometry is clipped." }

register{ name = "dm_sv_camera_height", default = 900, type = "int", realm = "sv", group = "Camera",
	min = 0, max = 6000, label = "Camera height", help = "Height of the minimap camera above the player." }

register{ name = "dm_sv_camera_back", default = 90, type = "int", realm = "sv", group = "Camera",
	min = 0, max = 6000, label = "Back distance",
	help = "How far behind the player the camera sits. Small values give a top-down map." }

register{ name = "dm_sv_camera_fov", default = 70, type = "int", realm = "sv", group = "Camera",
	min = 20, max = 120, label = "Camera FOV", help = "Field of view of the minimap camera." }

register{ name = "dm_sv_ortho", default = 0, type = "bool", realm = "sv", group = "Camera",
	label = "Orthographic 2D", help = "Parallel projection: object scale no longer depends on distance." }

register{ name = "dm_sv_topdown_lock", default = 0, type = "bool", realm = "sv", group = "Camera",
	label = "Top-down lock", help = "Lock the camera to a 90 degree top-down angle." }

register{ name = "dm_sv_worldmap_lock", default = 0, type = "bool", realm = "sv", group = "Camera",
	label = "World map top-down lock", help = "Top-down camera that also stops rotating with the player." }

register{ name = "dm_sv_player_waypoints", default = 1, type = "bool", realm = "sv", group = "Navigation",
	label = "Personal waypoints", help = "Allow each player to place a private waypoint visible only to themselves." }

register{ name = "dm_sv_nav_enabled", default = 1, type = "bool", realm = "sv", group = "Navigation",
	label = "Navigation", help = "Allow pathfinding to map waypoints." }

register{ name = "dm_sv_nav_roads", default = 1, type = "bool", realm = "sv", group = "Navigation",
	label = "Vehicle road navigation", help = "Snap vehicle routes onto tagged roads (requires a navmesh)." }

register{ name = "dm_sv_editor_access", default = 1, type = "int", realm = "sv", group = "Editor",
	min = 0, max = 2, label = "Editor access",
	help = "CAMI mode uses the 'Dynamic 3D Minimap - Edit Map' privilege from your admin system. Without CAMI it falls back to admins.",
	choices = { [0] = "Everyone", [1] = "CAMI", [2] = "Superadmins" } }

register{ name = "dm_cl_enabled", default = 1, type = "bool", realm = "cl", group = "HUD",
	label = "Enable minimap", help = "Show the minimap on your screen." }

register{ name = "dm_cl_language", default = "en", type = "string", realm = "cl", group = "General",
	label = "Language", help = "Interface language. English is used by default.",
	choices = { en = "English", ru = "Russian", fr = "French" } }

register{ name = "dm_sv_hud_lock", default = 0, type = "bool", realm = "sv", group = "HUD",
	label = "Force minimap placement",
	help = "Position and size the minimap for every player. Shape, opacity and zoom stay personal." }

register{ name = "dm_sv_hud_corner", default = 2, type = "int", realm = "sv", group = "HUD",
	min = 0, max = 3, label = "Corner",
	help = "Screen corner the minimap is anchored to.",
	choices = { [0] = "Top left", [1] = "Top right", [2] = "Bottom left", [3] = "Bottom right" } }

register{ name = "dm_sv_hud_offset_x", default = 2.6, type = "float", realm = "sv", group = "HUD",
	min = 0, max = 60, label = "Horizontal offset",
	help = "Gap from the anchored side, in percent of the screen height. Both offsets use the same unit, so equal numbers give equal gaps." }

register{ name = "dm_sv_hud_offset_y", default = 2.6, type = "float", realm = "sv", group = "HUD",
	min = 0, max = 60, label = "Vertical offset",
	help = "Gap from the anchored side, in percent of the screen height." }

register{ name = "dm_sv_hud_size", default = 28, type = "float", realm = "sv", group = "HUD",
	min = 5, max = 60, label = "Minimap size",
	help = "Diameter of the minimap in percent of the screen height, so it looks the same on every resolution." }

register{ name = "dm_cl_hud_size", default = 300, type = "int", realm = "cl", group = "HUD",
	min = 128, max = 900, label = "HUD size", help = "Diameter of the circular minimap in pixels.",
	lockedBy = "dm_sv_hud_lock" }

register{ name = "dm_cl_hud_shape", default = 0, type = "int", realm = "cl", group = "HUD",
	min = 0, max = 1, label = "HUD shape",
	help = "Shape of the minimap frame.",
	choices = { [0] = "Circle", [1] = "Square" } }

register{ name = "dm_cl_hud_corner", default = 2, type = "int", realm = "cl", group = "HUD",
	min = 0, max = 3, label = "HUD corner",
	help = "Screen corner the minimap is anchored to.",
	choices = { [0] = "Top left", [1] = "Top right", [2] = "Bottom left", [3] = "Bottom right" },
	lockedBy = "dm_sv_hud_lock" }

register{ name = "dm_cl_hud_margin", default = 28, type = "int", realm = "cl", group = "HUD",
	min = 0, max = 400, label = "HUD margin", help = "Distance from the screen edges.",
	lockedBy = "dm_sv_hud_lock" }

register{ name = "dm_cl_hud_alpha", default = 240, type = "int", realm = "cl", group = "HUD",
	min = 30, max = 255, label = "HUD opacity", help = "Opacity of the minimap." }

register{ name = "dm_cl_hud_ring", default = 1, type = "bool", realm = "cl", group = "HUD",
	label = "Compass ring", help = "Draw the ring border and cardinal marks." }

register{ name = "dm_cl_hud_zoom", default = 1, type = "float", realm = "cl", group = "HUD",
	min = 0.25, max = 4, label = "HUD zoom", help = "Zoom multiplier of the HUD camera." }

register{ name = "dm_cl_rotate", default = 1, type = "bool", realm = "cl", group = "HUD",
	label = "Rotate with player", help = "Rotate the map with your view instead of keeping north up." }

register{ name = "dm_cl_labels", default = 1, type = "bool", realm = "cl", group = "HUD",
	label = "Overlay zone labels", help = "Draw overlay zone names on the minimap and fullscreen map." }

register{ name = "dm_cl_marker_scale", default = 1.6, type = "float", realm = "cl", group = "HUD",
	min = 0.5, max = 4, label = "Marker size", help = "Width of the player arrow." }

register{ name = "dm_cl_npcs", default = 1, type = "bool", realm = "cl", group = "HUD",
	label = "NPC markers", help = "Show friendly, hostile and neutral NPCs as coloured 3D markers." }

register{ name = "dm_cl_quality", default = 2, type = "int", realm = "cl", group = "Quality",
	min = 0, max = 3, label = "Quality",
	help = "Overall detail level.",
	choices = { [0] = "Low", [1] = "Medium", [2] = "High", [3] = "Maximum" } }

register{ name = "dm_cl_bake_fps", default = 120, type = "int", realm = "cl", group = "Quality",
	min = 30, max = 300, label = "Frame rate while generating",
	help = "The generator only uses whatever time is left over from this frame rate." }

register{ name = "dm_cl_rt_size", default = 512, type = "int", realm = "cl", group = "Quality",
	min = 256, max = 2048, label = "Render target size",
	help = "Resolution the circular minimap renders at.",
	choices = { [256] = "256", [512] = "512", [1024] = "1024", [2048] = "2048" } }

register{ name = "dm_cl_hud_fps", default = 45, type = "int", realm = "cl", group = "Quality",
	min = 0, max = 144, label = "HUD refresh rate", help = "0 renders every frame, otherwise a cap in frames per second." }

register{ name = "dm_cl_props", default = 1, type = "bool", realm = "cl", group = "Quality",
	label = "Draw props", help = "Draw static props on the minimap." }

register{ name = "dm_cl_map_textures", default = 0, type = "bool", realm = "cl", group = "Quality",
	label = "Map textures",
	help = "Use original map and model textures instead of flat surface colours.",
	rebake = true }

register{ name = "dm_cl_material_colours", default = 1, type = "bool", realm = "cl", group = "Quality",
	label = "Surface colours", help = "Use the average material colour on untextured map surfaces. Turn off for the monochrome palette.",
	rebake = true }

register{ name = "dm_cl_skip_ceilings", default = 1, type = "bool", realm = "cl", group = "Quality",
	label = "Skip ceilings",
	help = "Do not bake downward facing surfaces. They are invisible from above and this cuts bake time and memory.",
	rebake = true }

register{ name = "dm_cl_chunk_size", default = 2048, type = "int", realm = "cl", group = "Quality",
	min = 512, max = 8192, label = "Chunk size",
	help = "Edge length of a baked geometry chunk. Larger chunks mean fewer draw calls but coarser culling.",
	rebake = true }

register{ name = "dm_cl_smooth", default = 12, type = "float", realm = "cl", group = "Camera",
	min = 0, max = 40, label = "Camera smoothing", help = "How quickly the camera follows you. 0 disables smoothing." }

register{ name = "dm_cl_theme", default = "default", type = "string", realm = "cl", group = "Themes",
	label = "Personal theme", help = "Choose Default to follow the server theme." }

register{ name = "dm_cl_waypoint_sound", default = "classic", type = "string", realm = "cl", group = "Navigation",
	label = "Waypoint arrival sound", help = "Sound played when you reach a navigation waypoint.",
	choices = {
		off = "Off",
		classic = "Classic",
		chime = "Chime",
		blip = "Blip",
	},
	choiceOrder = { "off", "classic", "chime", "blip" } }

register{ name = "dm_cl_map_key", default = KEY_NONE, type = "int", realm = "cl", group = "General",
	min = 0, max = 159, label = "Fullscreen map key", help = "Key that opens the fullscreen map." }

-- Renvoie le code du raccourci de la carte (number), avec M traité comme non attribué.
function Config.GetMapKey()
	local key = Config.Get( "dm_cl_map_key" )
	if key == KEY_M then return KEY_NONE end
	return key
end

register{ name = "dm_cl_indoors", default = 1, type = "bool", realm = "cl", group = "General",
	label = "Automatic interiors",
	help = "Cut the roof away by itself when you walk inside. Off keeps the map whole." }

register{ name = "dm_cl_clip_invert", default = 0, type = "bool", realm = "cl", group = "General",
	label = "Invert cutaway clipping",
	help = "Compatibility switch. Enable this if the indoor cutaway hides the floor instead of the roof." }

if SERVER then
	concommand.Add( "dm_sv_set", function( ply, _, args )
		local name, value = args[1], args[2]
		local def = name and Config.Defs[name]

		if not def or def.realm ~= "sv" then
			if IsValid( ply ) then ply:ChatPrint( "[Minimap] Unknown server setting." ) end
			return
		end

		if IsValid( ply ) and not ply:IsSuperAdmin() then
			ply:ChatPrint( "[Minimap] Server settings are superadmin only." )
			return
		end

		local cv = GetConVar( name )
		if not cv then return end

		cv:SetString( Config.Coerce( def, value ) )

		DM.Msg( ( IsValid( ply ) and ply:Nick() or "console" ), " set ", name, " = ", cv:GetString() )
	end, nil, "Changes a Dynamic 3D Minimap server setting." )
end

Config.QualityPresets = {
	[0] = {
		name = "Low",
		description = "Small render target and coarse chunks; original prop geometry.",
		values = {
			dm_cl_rt_size = 256,
			dm_cl_hud_fps = 20,
			dm_cl_props = 1,
			dm_cl_skip_ceilings = 1,
			dm_cl_chunk_size = 4096,
			dm_cl_bake_fps = 144,
		},
	},
	[1] = {
		name = "Medium",
		description = "Balanced map resolution and refresh rate; original prop geometry.",
		values = {
			dm_cl_rt_size = 512,
			dm_cl_hud_fps = 30,
			dm_cl_props = 1,
			dm_cl_skip_ceilings = 1,
			dm_cl_chunk_size = 2048,
			dm_cl_bake_fps = 120,
		},
	},
	[2] = {
		name = "High",
		description = "Sharp render target and real model geometry.",
		values = {
			dm_cl_rt_size = 1024,
			dm_cl_hud_fps = 45,
			dm_cl_props = 1,
			dm_cl_skip_ceilings = 1,
			dm_cl_chunk_size = 2048,
			dm_cl_bake_fps = 100,
		},
	},
	[3] = {
		name = "Maximum",
		description = "Everything: every prop modelled and ceilings kept.",
		values = {
			dm_cl_rt_size = 2048,
			dm_cl_hud_fps = 60,
			dm_cl_props = 1,
			dm_cl_skip_ceilings = 0,
			dm_cl_chunk_size = 1536,
			dm_cl_bake_fps = 80,
		},
	},
}

function Config.ApplyQualityPreset( level )
	local preset = Config.QualityPresets[level]
	if not preset then return end

	RunConsoleCommand( "dm_cl_quality", tostring( level ) )

	for name, value in pairs( preset.values ) do
		RunConsoleCommand( name, tostring( value ) )
	end

	DM.Msg( "quality preset: ", preset.name )
end

function Config.GetQualityPreset()
	return Config.Get( "dm_cl_quality" )
end

local CONFIG_VERSION = 2

local MIGRATE = {
	"dm_sv_camera_height",
	"dm_sv_camera_back",
	"dm_sv_height_shading",
	"dm_sv_prop_lod",
	"dm_sv_foliage",
}

if SERVER then
	CreateConVar( "dm_sv_config_version", "0", { FCVAR_ARCHIVE }, "Internal: applied minimap default set." )

	local function migrate()
		local stamp = GetConVar( "dm_sv_config_version" )
		if not stamp or stamp:GetInt() >= CONFIG_VERSION then return end

		for _, name in ipairs( MIGRATE ) do
			local def = Config.Defs[name]
			local cv = def and GetConVar( name )
			if cv then cv:SetString( tostring( def.default ) ) end
		end

		stamp:SetInt( CONFIG_VERSION )
		DM.Msg( "applied the new default camera and detail values (config version ", CONFIG_VERSION, ")" )
	end

	hook.Add( "Initialize", "dm_config_migrate", migrate )
	timer.Simple( 0, migrate )

	concommand.Add( "dm_sv_defaults", function( ply )
		if IsValid( ply ) and not ply:IsSuperAdmin() then return end

		for _, def in ipairs( Config.Order ) do
			if def.realm == "sv" then
				local cv = GetConVar( def.name )
				if cv then cv:SetString( tostring( def.default ) ) end
			end
		end

		DM.Msg( "every server setting reset to its default" )
	end, nil, "Resets all Dynamic 3D Minimap server settings to their defaults." )
end

if CLIENT then
	local CLIENT_CONFIG_VERSION = 2
	local clientStamp = CreateConVar( "dm_cl_config_version", "0", { FCVAR_ARCHIVE },
		"Internal: applied Dynamic Minimap client defaults." )

	local function migrateClient()
		if not clientStamp then return end

		local oldVersion = clientStamp:GetInt()
		if oldVersion >= CLIENT_CONFIG_VERSION then return end

		if oldVersion < 1 then
			RunConsoleCommand( "dm_cl_enabled", "1" )
		end

		if oldVersion < 2 then
			local themeCvar = GetConVar( "dm_cl_theme" )
			if themeCvar and themeCvar:GetString() == "standard" then
				RunConsoleCommand( "dm_cl_theme", "default" )
			end
		end

		RunConsoleCommand( "dm_cl_config_version", tostring( CLIENT_CONFIG_VERSION ) )
		DM.Msg( "updated the client configuration defaults" )
	end

	timer.Simple( 0, migrateClient )

	concommand.Add( "dm_cl_defaults", function()
		for _, def in ipairs( Config.Order ) do
			if def.realm == "cl" then
				RunConsoleCommand( def.name, tostring( def.default ) )
			end
		end

		DM.Msg( "every client setting reset to its default" )
	end, nil, "Resets all Dynamic 3D Minimap client settings to their defaults." )

	local watched = {}

	timer.Create( "dm_config_watch", 0.5, 0, function()
		if not DM.Bake then return end

		local settled = DM.Bake.IsReady() and not DM.Bake.IsBusy()
		local dirty = nil

		for _, def in ipairs( Config.Order ) do
			if def.rebake then
				local current = tostring( Config.Get( def.name ) )

				if watched[def.name] ~= current then
					watched[def.name] = current
					if settled then dirty = def.label end
				end
			end
		end

		if dirty then
			DM.Bake.Request( "setting changed: " .. dirty )
		end
	end )
end

