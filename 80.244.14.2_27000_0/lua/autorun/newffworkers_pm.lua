-- oink.industries
-- lua source: lua/autorun/newffworkers_pm.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
	
end

AddPlayerModel( "Fictional FF Worker", "models/player/guard_pack/ffworker_00.mdl.mdl" )


