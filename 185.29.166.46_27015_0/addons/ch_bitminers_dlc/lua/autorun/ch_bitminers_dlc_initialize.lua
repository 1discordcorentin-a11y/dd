-- oink.industries
-- lua source: addons/ch_bitminers_dlc/lua/autorun/ch_bitminers_dlc_initialize.lua
-- INITIALIZE SCRIPT
if SERVER then
	for k, v in ipairs( file.Find( "ch_bitminers_dlc/shared/*.lua", "LUA" ) ) do
		include( "ch_bitminers_dlc/shared/" .. v )
		AddCSLuaFile( "ch_bitminers_dlc/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_bitminers_dlc/server/*.lua", "LUA" ) ) do
		include( "ch_bitminers_dlc/server/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_bitminers_dlc/client/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_bitminers_dlc/client/" .. v )
	end
end

if CLIENT then
	for k, v in ipairs( file.Find( "ch_bitminers_dlc/shared/*.lua", "LUA" ) ) do
		include( "ch_bitminers_dlc/shared/" .. v )
	end
	
	for k, v in ipairs( file.Find( "ch_bitminers_dlc/client/*.lua", "LUA" ) ) do
		include( "ch_bitminers_dlc/client/" .. v )
	end
end
