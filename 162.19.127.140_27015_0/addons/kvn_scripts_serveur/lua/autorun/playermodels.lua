-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/playermodels.lua
local function AddPlayerModel( name, model )

	list.Set( "PlayerOptionsModel", name, model )
	player_manager.AddValidModel( name, model )
	
end


AddPlayerModel( "mayor1", 				"models/fearless/mayor1.mdl" )
AddPlayerModel( "mayor2", 				"models/fearless/mayor2.mdl" )
