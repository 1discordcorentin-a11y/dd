-- oink.industries
-- lua source: addons/ch_mining/lua/autorun/ch_mining_initialize.lua
-- INITIALIZE SCRIPT
if SERVER then
	for k, v in ipairs( file.Find( "ch_mining/shared/config/*.lua", "LUA" ) ) do
		include( "ch_mining/shared/config/".. v )
		AddCSLuaFile( "ch_mining/shared/config/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/shared/*.lua", "LUA" ) ) do
		include( "ch_mining/shared/".. v )
		AddCSLuaFile( "ch_mining/shared/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/shared/currencies/*.lua", "LUA" ) ) do
		include( "ch_mining/shared/currencies/".. v )
		AddCSLuaFile( "ch_mining/shared/currencies/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/server/*.lua", "LUA" ) ) do
		include( "ch_mining/server/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/server/sql/*.lua", "LUA" ) ) do
		include( "ch_mining/server/sql/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/client/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_mining/client/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/client/vgui/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_mining/client/vgui/".. v )
	end
end

if CLIENT then
	for k, v in ipairs( file.Find( "ch_mining/shared/config/*.lua", "LUA" ) ) do
		include( "ch_mining/shared/config/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/shared/*.lua", "LUA" ) ) do
		include( "ch_mining/shared/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/shared/currencies/*.lua", "LUA" ) ) do
		include( "ch_mining/shared/currencies/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/client/*.lua", "LUA" ) ) do
		include( "ch_mining/client/".. v )
	end
	
	for k, v in ipairs( file.Find( "ch_mining/client/vgui/*.lua", "LUA" ) ) do
		include( "ch_mining/client/vgui/".. v )
	end
end
