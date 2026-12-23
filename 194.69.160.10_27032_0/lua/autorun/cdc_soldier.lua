-- oink.industries
-- lua source: lua/autorun/cdc_soldier.lua
if ( SERVER ) then

	AddCSLuaFile( "lua/autorun/cdc_soldier.lua" )	

end

list.Set( "PlayerOptionsModel", "CDC Soldier", "models/player/cdc_soldier_player.mdl" )
player_manager.AddValidModel( "CDC Soldier", "models/player/cdc_soldier_player.mdl" )
