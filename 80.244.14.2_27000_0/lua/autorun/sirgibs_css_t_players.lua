-- oink.industries
-- lua source: lua/autorun/sirgibs_css_t_players.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
    player_manager.AddValidHands( "CSS_Phoenix_Enhanced", "models/weapons/c_arms_cstrike.mdl", 0, "00000000" )
    player_manager.AddValidHands( "CSS_Leet_Enhanced", "models/weapons/c_arms_cstrike.mdl", 0, "00000000" )	
    player_manager.AddValidHands( "CSS_Guerilla_Enhanced", "models/weapons/c_arms_cstrike.mdl", 0, "00000000" )	
    player_manager.AddValidHands( "CSS_Arctic_Enhanced", "models/weapons/c_arms_cstrike.mdl", 0, "00000000" )	
end

AddPlayerModel( "CSS_Phoenix_Enhanced", "models/sirgibs/ragdolls/css/terror_phoenix_player.mdl" )
AddPlayerModel( "CSS_Leet_Enhanced", "models/sirgibs/ragdolls/css/terror_leet_player.mdl" )
AddPlayerModel( "CSS_Guerilla_Enhanced", "models/sirgibs/ragdolls/css/terror_guerilla_player.mdl" )
AddPlayerModel( "CSS_Arctic_Enhanced", "models/sirgibs/ragdolls/css/terror_arctic_player.mdl" )

list.Set( "PlayerOptionsAnimations", "CSS_Phoenix_Enhanced", { "idle_knife" } )
list.Set( "PlayerOptionsAnimations", "CSS_Leet_Enhanced", { "idle_knife" } )
list.Set( "PlayerOptionsAnimations", "CSS_Guerilla_Enhanced", { "idle_knife" } )
list.Set( "PlayerOptionsAnimations", "CSS_Arctic_Enhanced", { "idle_knife" } )
