-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/davys_mayors.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
	
end

AddPlayerModel( "Mayor 01", "models/suits/male_01_mayor.mdl" )
AddPlayerModel( "Mayor 02", "models/suits/male_02_mayor.mdl" )
AddPlayerModel( "Mayor 03", "models/suits/male_03_mayor.mdl" )
AddPlayerModel( "Mayor 04", "models/suits/male_04_mayor.mdl" )
AddPlayerModel( "Mayor 05", "models/suits/male_05_mayor.mdl" )
AddPlayerModel( "Mayor 06", "models/suits/male_06_mayor.mdl" )
AddPlayerModel( "Mayor 07", "models/suits/male_07_mayor.mdl" )
AddPlayerModel( "Mayor 08", "models/suits/male_08_mayor.mdl" )
AddPlayerModel( "Mayor 09", "models/suits/male_09_mayor.mdl" )

AddPlayerModel( "F Mayor 01", "models/suits/Female_01_mayor.mdl" )
AddPlayerModel( "F Mayor 02", "models/suits/Female_02_mayor.mdl" )
AddPlayerModel( "F Mayor 03", "models/suits/Female_03_mayor.mdl" )
AddPlayerModel( "F Mayor 04", "models/suits/Female_04_mayor.mdl" )
AddPlayerModel( "F Mayor 06", "models/suits/Female_06_mayor.mdl" )
AddPlayerModel( "F Mayor 07", "models/suits/Female_07_mayor.mdl" )
