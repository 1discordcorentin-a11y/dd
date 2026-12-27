-- oink.industries
-- lua source: lua/autorun/municipal_police_v2.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
    
end

AddPlayerModel( "dpls_v2_police_01","models/player/dpd/municipal_v2/male/male_01.mdl")
AddPlayerModel( "dpls_v2_police_02","models/player/dpd/municipal_v2/male/male_02.mdl")
AddPlayerModel( "dpls_v2_police_03","models/player/dpd/municipal_v2/male/male_03.mdl")
AddPlayerModel( "dpls_v2_police_04","models/player/dpd/municipal_v2/male/male_04.mdl")
AddPlayerModel( "dpls_v2_police_05","models/player/dpd/municipal_v2/male/male_05.mdl")
AddPlayerModel( "dpls_v2_police_06","models/player/dpd/municipal_v2/male/male_06.mdl")
AddPlayerModel( "dpls_v2_police_07","models/player/dpd/municipal_v2/male/male_07.mdl")
AddPlayerModel( "dpls_v2_police_08","models/player/dpd/municipal_v2/male/male_08.mdl")
AddPlayerModel( "dpls_v2_police_09","models/player/dpd/municipal_v2/male/male_09.mdl")
