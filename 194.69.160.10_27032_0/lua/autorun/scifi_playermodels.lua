-- oink.industries
-- lua source: lua/autorun/scifi_playermodels.lua
local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
	
end

--Custom Heads
list.Set( "PlayerOptionsModel", "Scifi_hawke",			"models/player/scifi_hawke.mdl" )
player_manager.AddValidModel( "Scifi_hawke",			"models/player/scifi_hawke.mdl" )
player_manager.AddValidHands( "Scifi_hawke", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Fang",			"models/player/scifi_Fang.mdl" )
player_manager.AddValidModel( "Scifi_Fang",			"models/player/scifi_Fang.mdl" )
player_manager.AddValidHands( "Scifi_Fang", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_wraith",			"models/player/Scifi_wraith.mdl" )
player_manager.AddValidModel( "Scifi_wraith",			"models/player/Scifi_wraith.mdl" )
player_manager.AddValidHands( "Scifi_wraith", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_mp1",			"models/player/scifi_mp1.mdl" )
player_manager.AddValidModel( "scifi_mp1",			"models/player/scifi_mp1.mdl" )
player_manager.AddValidHands( "scifi_mp1", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_mp2",			"models/player/scifi_mp2.mdl" )
player_manager.AddValidModel( "scifi_mp2",			"models/player/scifi_mp2.mdl" )
player_manager.AddValidHands( "scifi_mp2", "models/weapons/c_scifi_arms_male.mdl", 1, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_mp3",			"models/player/scifi_mp3.mdl" )
player_manager.AddValidModel( "scifi_mp3",			"models/player/scifi_mp3.mdl" )
player_manager.AddValidHands( "scifi_mp3", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_plr",			"models/player/Scifi_plr.mdl" )
player_manager.AddValidModel( "Scifi_plr",			"models/player/Scifi_plr.mdl" )
player_manager.AddValidHands( "Scifi_plr", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_plr2",			"models/player/Scifi_plr2.mdl" )
player_manager.AddValidModel( "Scifi_plr2",			"models/player/Scifi_plr2.mdl" )
player_manager.AddValidHands( "Scifi_plr2", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

--L4D Heads
list.Set( "PlayerOptionsModel", "scifi_rochelle",			"models/player/scifi_rochelle.mdl" )
player_manager.AddValidModel( "scifi_rochelle",			"models/player/scifi_rochelle.mdl" )
player_manager.AddValidHands( "scifi_rochelle", "models/weapons/c_scifi_arms_female.mdl", 1, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Bill",			"models/player/scifi_bill.mdl" )
player_manager.AddValidModel( "Scifi_Bill",			"models/player/scifi_bill.mdl" )
player_manager.AddValidHands( "Scifi_Bill", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_louis",			"models/player/scifi_louis.mdl" )
player_manager.AddValidModel( "scifi_louis",			"models/player/scifi_louis.mdl" )
player_manager.AddValidHands( "scifi_louis", "models/weapons/c_scifi_arms_male.mdl", 1, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_zoey",			"models/player/scifi_zoey.mdl" )
player_manager.AddValidModel( "Scifi_zoey",			"models/player/scifi_zoey.mdl" )
player_manager.AddValidHands( "Scifi_zoey", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

--Generic Citizens
list.Set( "PlayerOptionsModel", "Scifi_Male01",			"models/player/scifi_male_01.mdl" )
player_manager.AddValidModel( "Scifi_Male01",			"models/player/scifi_male_01.mdl" )
player_manager.AddValidHands( "Scifi_Male01", "models/weapons/c_scifi_arms_male.mdl", 1, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male02",			"models/player/scifi_male_02.mdl" )
player_manager.AddValidModel( "Scifi_Male02",			"models/player/scifi_male_02.mdl" )
player_manager.AddValidHands( "Scifi_Male02", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male03",			"models/player/scifi_male_03.mdl" )
player_manager.AddValidModel( "Scifi_Male03",			"models/player/scifi_male_03.mdl" )
player_manager.AddValidHands( "Scifi_Male03", "models/weapons/c_scifi_arms_male.mdl", 1, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male04",			"models/player/scifi_male_04.mdl" )
player_manager.AddValidModel( "Scifi_Male04",			"models/player/scifi_male_04.mdl" )
player_manager.AddValidHands( "Scifi_Male04", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male05",			"models/player/scifi_male_05.mdl" )
player_manager.AddValidModel( "Scifi_Male05",			"models/player/scifi_male_05.mdl" )
player_manager.AddValidHands( "Scifi_Male05", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male06",			"models/player/scifi_male_06.mdl" )
player_manager.AddValidModel( "Scifi_Male06",			"models/player/scifi_male_06.mdl" )
player_manager.AddValidHands( "Scifi_Male06", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male07",			"models/player/scifi_male_07.mdl" )
player_manager.AddValidModel( "Scifi_Male07",			"models/player/scifi_male_07.mdl" )
player_manager.AddValidHands( "Scifi_Male07", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male08",			"models/player/scifi_male_08.mdl" )
player_manager.AddValidModel( "Scifi_Male08",			"models/player/scifi_male_08.mdl" )
player_manager.AddValidHands( "Scifi_Male08", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "Scifi_Male09",			"models/player/scifi_male_09.mdl" )
player_manager.AddValidModel( "Scifi_Male09",			"models/player/scifi_male_09.mdl" )
player_manager.AddValidHands( "Scifi_Male09", "models/weapons/c_scifi_arms_male.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_female_01",			"models/player/scifi_female_01.mdl" )
player_manager.AddValidModel( "scifi_female_01",			"models/player/scifi_female_01.mdl" )
player_manager.AddValidHands( "scifi_female_01", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_female_02",			"models/player/scifi_female_02.mdl" )
player_manager.AddValidModel( "scifi_female_02",			"models/player/scifi_female_02.mdl" )
player_manager.AddValidHands( "scifi_female_02", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_female_03",			"models/player/scifi_female_03.mdl" )
player_manager.AddValidModel( "scifi_female_03",			"models/player/scifi_female_03.mdl" )
player_manager.AddValidHands( "scifi_female_03", "models/weapons/c_scifi_arms_female.mdl", 1, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_female_04",			"models/player/scifi_female_04.mdl" )
player_manager.AddValidModel( "scifi_female_04",			"models/player/scifi_female_04.mdl" )
player_manager.AddValidHands( "scifi_female_04", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_female_06",			"models/player/scifi_female_06.mdl" )
player_manager.AddValidModel( "scifi_female_06",			"models/player/scifi_female_06.mdl" )
player_manager.AddValidHands( "scifi_female_06", "models/weapons/c_scifi_arms_female.mdl", 0, "00000000" )

list.Set( "PlayerOptionsModel", "scifi_female_07",			"models/player/scifi_female_07.mdl" )
player_manager.AddValidModel( "scifi_female_07",			"models/player/scifi_female_07.mdl" )
player_manager.AddValidHands( "scifi_female_07", "models/weapons/c_scifi_arms_female.mdl", 1, "00000000" )
