-- oink.industries
-- lua source: lua/autorun/skin_boutique.lua
--[[---------------------------------------------------------------------------
	Sunset EasyRP - Playermodel Boutique
	Enregistrement des playermodels de la boutique.

	Pour ajouter un modele, ajoute une ligne dans MODELS :

		{ "Nom", "models/chemin.mdl" }
		{ "Nom", "models/chemin.mdl", hands = "models/weapons/c_arms.mdl" }
		{ "Nom", "models/chemin.mdl", hands = HANDS_CSTRIKE, skin = 0, body = "00000000" }
		{ "Nom", "models/chemin.mdl", listed = false }

	listed = false  -> le modele reste valide mais n'apparait pas dans le
	                   selecteur de playermodel (PlayerOptionsModel).
	skin / body     -> optionnels, par defaut 0 et "00000000".
---------------------------------------------------------------------------]]

local HANDS_CSTRIKE = "models/weapons/c_arms_cstrike.mdl"
local HANDS_COMBINE = "models/weapons/c_arms_combine.mdl"
local HANDS_WIZARD  = "models/weapons/old_wizard_Arms_New.mdl"

local MODELS = {
	{ "csgo_balkan3",         "models/csgobalkan3pm.mdl"                              , hands = HANDS_CSTRIKE },
	{ "csgo_balkan4",         "models/csgobalkan4pm.mdl"                              , hands = HANDS_CSTRIKE },
	{ "csgo_leet2",           "models/csgoleet2pm.mdl"                                , hands = HANDS_CSTRIKE },
	{ "csgo_leet3",           "models/csgoleet3pm.mdl"                                , hands = HANDS_CSTRIKE },
	{ "csgo_leet4",           "models/csgoleet4pm.mdl"                                , hands = HANDS_CSTRIKE },
	{ "csgo_pheonix1",        "models/csgopheonix1pm.mdl"                             , hands = HANDS_CSTRIKE },
	{ "csgo_pirate2",         "models/csgopirate2pm.mdl"                              , hands = HANDS_CSTRIKE },
	{ "csgo_pirate3",         "models/csgopirate3pm.mdl"                              , hands = HANDS_CSTRIKE },
	{ "csgo_pirate4",         "models/csgopirate4pm.mdl"                              , hands = HANDS_CSTRIKE },
	{ "csgo_professional3",   "models/csgoprofessional3pm.mdl"                        , hands = HANDS_CSTRIKE },
	{ "csgo_professional4",   "models/csgoprofessional4pm.mdl"                        , hands = HANDS_CSTRIKE },
	{ "csgo_separatist4",     "models/csgoseparatist4pm.mdl"                          , hands = HANDS_CSTRIKE },
	{ "Agent Smith",          "models/player/smith.mdl" },
	{ "Palpatine",            "models/player/emperor_palpatine.mdl"                   , hands = "models/player/emperor_palpatine_hands.mdl" },
	{ "John Cena",            "models/fzone96/johncena/johncena.mdl"                  , hands = "models/fzone96/johncena/c_arms.mdl", body = "0" },
	{ "Harry Potter",         "models/player/harry_potter.mdl" },
	{ "Don Corleone",         "models/vito.mdl" },
	{ "Wick Chapter 2",       "models/wick_chapter2/wick_chapter2.mdl"                , hands = "models/wick_chapter2/wick_chapter2_c_arms.mdl" },
	{ "Heavy Combine02",      "models/player/01AR_combine_soldier02.mdl"              , hands = HANDS_COMBINE },
	{ "Heavy Combine03",      "models/player/AR_combine_soldier03B.mdl"               , hands = HANDS_COMBINE },
	{ "Heavy Combine04",      "models/player/combine_soldier04.mdl"                   , hands = HANDS_COMBINE },
	{ "Obunga Gman",          "models/kaydax/gman_obunga.mdl" },
	{ "LiL PEEP",             "models/juicewrld/Playermodels/juicewrld.mdl" },
	{ "Neymar",               "models/player/arturvitormb/neymar/neymar.mdl" },
	{ "Kiryu Kazuma",         "models/kiryu/kiryu_kazuma.mdl"                         , hands = "models/kiryu/kiryu_kazuma_arms/kiryu_kazuma_arms.mdl", listed = false },
	{ "Franklin",             "models/GrandTheftAuto5/Franklin.mdl" },
	{ "Michael",              "models/GrandTheftAuto5/Michael.mdl" },
	{ "Trevor",               "models/GrandTheftAuto5/Trevor.mdl" },
	{ "The Employee",         "models/akuld/fortnite/theemployee.mdl"                 , hands = "models/akuld/fortnite/theemployee_arms.mdl" },
	{ "Anonymous",            "models/player/anonymous.mdl"                           , hands = "models/player/anonymous_arms.mdl" },
	{ "The Wizard",           "models/electric/old_wizard/old_wizard.mdl"             , hands = HANDS_WIZARD, listed = false },
	{ "Gopnik Freeman",       "models/thebigcube/pm_gopnik_freeman/gopnik_freeman.mdl", hands = "models/thebigcube/pm_gopnik_freeman/gopnik_freeman_arms.mdl" },
	{ "zoey pm",              "models/zoey/zoey_pm/zoey_pm.mdl"                       , hands = "models/zoey/zoey_pm/zoey_arms.mdl", listed = false },
	{ "merc1",                "models/blacklist/merc1.mdl"                            , hands = "models/weapons/c_mercarms.mdl" },
	{ "spy1",                 "models/blacklist/spy1.mdl"                             , hands = "models/weapons/c_spyarms.mdl" },
	{ "wheelchair man",       "models/player/group02/wheelchair_man.mdl" },
}

for _, data in ipairs( MODELS ) do

	local name, model = data[ 1 ], data[ 2 ]

	player_manager.AddValidModel( name, model )

	if ( data.listed ~= false ) then
		list.Set( "PlayerOptionsModel", name, model )
	end

	if ( data.hands ) then
		player_manager.AddValidHands( name, data.hands, data.skin or 0, data.body or "00000000" )
	end

end

