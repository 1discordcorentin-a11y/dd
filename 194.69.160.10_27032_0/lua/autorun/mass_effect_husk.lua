-- oink.industries
-- lua source: lua/autorun/mass_effect_husk.lua
local function AddPlayerModel( name, model )

	list.Set( "PlayerOptionsModel", name, model )
	player_manager.AddValidModel( name, model )
	
end

AddPlayerModel( "Husk", "models/player/husk/slow.mdl" )
