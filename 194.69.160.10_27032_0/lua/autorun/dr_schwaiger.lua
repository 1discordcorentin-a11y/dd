-- oink.industries
-- lua source: lua/autorun/dr_schwaiger.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
	
end

--Custom Heads
list.Set( "PlayerOptionsModel", "Dr_Schwaiger",			"models/player/Dr_Schwaiger.mdl" )
player_manager.AddValidModel( "Dr_Schwaiger",			"models/player/Dr_Schwaiger.mdl" )
