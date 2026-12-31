-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/autorun/ch_fire_system_initialize.lua
-- INITIALIZE SCRIPT
if SERVER then
	for k, v in ipairs( file.Find( "ch_fire_system/shared/config/*.lua", "LUA" ) ) do
		include( "ch_fire_system/shared/config/" .. v )
		AddCSLuaFile( "ch_fire_system/shared/config/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_fire_system/shared/*.lua", "LUA" ) ) do
		include( "ch_fire_system/shared/" .. v )
		AddCSLuaFile( "ch_fire_system/shared/" .. v )
	end

	for k, v in ipairs( file.Find( "ch_fire_system/server/*.lua", "LUA" ) ) do
		include( "ch_fire_system/server/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_fire_system/client/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_fire_system/client/" .. v )
	end
end

if CLIENT then
	for k, v in ipairs( file.Find( "ch_fire_system/shared/config/*.lua", "LUA" ) ) do
		include( "ch_fire_system/shared/config/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_fire_system/shared/*.lua", "LUA" ) ) do
		include( "ch_fire_system/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_fire_system/client/*.lua", "LUA" ) ) do
		include( "ch_fire_system/client/" .. v )
	end
end

-- 76561198300513464
