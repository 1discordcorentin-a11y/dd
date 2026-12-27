-- oink.industries
-- lua source: addons/ch_bitminers/lua/autorun/ch_bitminers_2_initialize.lua
-- INITIALIZE SCRIPT
if SERVER then
	MsgC( Color( 52, 152, 219 ), "-------------------------------------------------------------------------------\n" )
	MsgC( Color( 52, 152, 219 ), "          Bitminers 2 by Crap-Head | ", color_white, "Initializing server files.\n")
	MsgC( Color( 52, 152, 219 ), "-------------------------------------------------------------------------------\n" )
	
	for k, v in ipairs( file.Find( "ch_bitminers_2/shared/*.lua", "LUA" ) ) do
		include( "ch_bitminers_2/shared/" .. v )
		AddCSLuaFile( "ch_bitminers_2/shared/" .. v )
		
		MsgC( Color( 52, 152, 219 ), "Bitminers 2 by Crap-Head | Loaded file ", color_white, v .."\n" )
	end
	
	for k, v in ipairs( file.Find( "ch_bitminers_2/server/*.lua", "LUA" ) ) do
		include( "ch_bitminers_2/server/" .. v )
		
		MsgC( Color( 52, 152, 219 ), "Bitminers 2 by Crap-Head | Loaded file ", color_white, v .."\n" )
	end
	
	for k, v in ipairs( file.Find( "ch_bitminers_2/client/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_bitminers_2/client/" .. v )
		
		MsgC( Color( 52, 152, 219 ), "Bitminers 2 by Crap-Head | Loaded file ", color_white, v .."\n" )
	end
	
	MsgC( Color( 52, 152, 219 ), "-----------------------------------------------------------------------------\n" )
	MsgC( Color( 52, 152, 219 ), "          Bitminers 2 by Crap-Head | ", color_white, "Server files initialized\n" )
	MsgC( Color( 52, 152, 219 ), "-----------------------------------------------------------------------------\n" )
end

if CLIENT then
	MsgC( Color( 52, 152, 219 ), "-------------------------------------------------------------------------------\n" )
	MsgC( Color( 52, 152, 219 ), "       Bitminers 2 by Crap-Head | ", color_white, "Initializing client/shared files\n")
	MsgC( Color( 52, 152, 219 ), "-------------------------------------------------------------------------------\n" )
	
	for k, v in ipairs( file.Find( "ch_bitminers_2/shared/*.lua", "LUA" ) ) do
		include( "ch_bitminers_2/shared/" .. v )
		
		MsgC( Color( 52, 152, 219 ), "Bitminers 2 by Crap-Head | Loaded file ", color_white, v .."\n" )
	end
	
	for k, v in ipairs( file.Find( "ch_bitminers_2/client/*.lua", "LUA" ) ) do
		include( "ch_bitminers_2/client/" .. v )
		
		MsgC( Color( 52, 152, 219 ), "Bitminers 2 by Crap-Head | Loaded file ", color_white, v .."\n" )
	end
	
	MsgC( Color( 52, 152, 219 ), "-----------------------------------------------------------------------------\n" )
	MsgC( Color( 52, 152, 219 ), "          Bitminers 2 by Crap-Head | ", color_white, "Client/shared files initialized\n" )
	MsgC( Color( 52, 152, 219 ), "-----------------------------------------------------------------------------\n" )
end
