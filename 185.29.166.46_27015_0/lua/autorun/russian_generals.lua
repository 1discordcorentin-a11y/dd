-- oink.industries
-- lua source: lua/autorun/russian_generals.lua
local function AddPlayerModel( name, model )

	list.Set( "PlayerOptionsModel", name, model )
	player_manager.AddValidModel( name, model )
	
end

AddPlayerModel( "Генерал Ген Штаба (Офиска)", 			         "models/Knyaje Pack/generals/General_GenShtab.mdl" )
AddPlayerModel( "Генерал Ген Штаба (Парадный китель)", 			         "models/Knyaje Pack/generals/General_GenShtab_Parad.mdl" )
AddPlayerModel( "Генерал Штаба ВКС (Офиска)", 			         "models/Knyaje Pack/generals/General_VKS.mdl" )
AddPlayerModel( "Генерал Штаба ВКС (Парадный китель)", 			         "models/Knyaje Pack/generals/General_VKS_Parad.mdl" )
AddPlayerModel( "Генерал Штаба ВДВ (Офиска)", 			         "models/Knyaje Pack/generals/General_VDV.mdl" )
AddPlayerModel( "Генерал Штаба ВДВ (Парадный китель)", 			         "models/Knyaje Pack/generals/General_VDV_Parad.mdl" )
AddPlayerModel( "Адмирал Штаба ВМФ (Офиска)", 			         "models/Knyaje Pack/generals/Admiral_GlavShtab.mdl" )
AddPlayerModel( "Адмирал Штаба ВМФ (Парадный китель)", 			         "models/Knyaje Pack/generals/Admiral_VMF_Parad.mdl" )
