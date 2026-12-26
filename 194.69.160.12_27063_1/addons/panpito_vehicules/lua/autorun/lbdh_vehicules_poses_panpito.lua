-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/lbdh_vehicules_poses_panpito.lua
-- Poses assises des vehicules Panpito (genere par panpito/serie_panpito2.py) : memes os et angles que
-- lbdh_vehicules_poses.lua (Willys LVS), charge apres lui (ordre alphabetique) et complete P.Classes.
LBDH_PosesVehicules = LBDH_PosesVehicules or {}
local P = LBDH_PosesVehicules
P.Classes = P.Classes or {}
local CONDUCTEUR = { Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0), R_Thigh = Angle(0,-15,-10), L_Thigh = Angle(2,-15,10), R_Calf = Angle(0,30,0), L_Calf = Angle(0,25,0), R_Foot = Angle(0,-20,0), L_Foot = Angle(0,15,0) }
local AVANT = { Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0), R_Thigh = Angle(0,-15,0), L_Thigh = Angle(2,-15,0), R_Calf = Angle(0,-10,0), L_Calf = Angle(0,-10,0), R_Foot = Angle(-20,-20,0), L_Foot = Angle(20,-20,0), R_UpperArm = Angle(15,25,25), L_UpperArm = Angle(-15,-15,-15), R_Forearm = Angle(-15,-25,0), L_Forearm = Angle(0,0,0), R_Hand = Angle(5,-60,50), L_Hand = Angle(0,-25,-35) }
local BANQUETTE = { Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0), R_Thigh = Angle(0,-15,0), L_Thigh = Angle(2,-15,0), R_Calf = Angle(0,-10,0), L_Calf = Angle(0,-10,0), R_Foot = Angle(-20,-20,0), L_Foot = Angle(20,-20,0), R_UpperArm = Angle(25,-25,-15), L_UpperArm = Angle(-25,-25,-15), R_Forearm = Angle(-15,-25,0), L_Forearm = Angle(5,-10,0), R_Hand = Angle(5,-60,50), L_Hand = Angle(0,-40,-35) }
local AVANT_CHAISE = { Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0), R_Thigh = Angle(0,-15,0), L_Thigh = Angle(2,-15,0), R_Calf = Angle(0,20,0), L_Calf = Angle(0,20,0), R_Foot = Angle(-20,-20,0), L_Foot = Angle(20,-20,0), R_UpperArm = Angle(15,25,25), L_UpperArm = Angle(-15,-15,-15), R_Forearm = Angle(-15,-25,0), L_Forearm = Angle(0,0,0), R_Hand = Angle(5,-60,50), L_Hand = Angle(0,-25,-35) }
local BANQUETTE_CHAISE = { Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0), R_Thigh = Angle(0,-15,0), L_Thigh = Angle(2,-15,0), R_Calf = Angle(0,20,0), L_Calf = Angle(0,20,0), R_Foot = Angle(-20,-20,0), L_Foot = Angle(20,-20,0), R_UpperArm = Angle(25,-25,-15), L_UpperArm = Angle(-25,-25,-15), R_Forearm = Angle(-15,-25,0), L_Forearm = Angle(5,-10,0), R_Hand = Angle(5,-60,50), L_Hand = Angle(0,-40,-35) }
local PERCHE = { Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0), R_Thigh = Angle(0,20,0), L_Thigh = Angle(2,20,0), R_Calf = Angle(0,30,0), L_Calf = Angle(0,30,0), R_Foot = Angle(-20,-20,0), L_Foot = Angle(20,-20,0) }
local ALLONGE = { Head1 = Angle(0,0,0), Pelvis = Angle(0,0,0), R_Thigh = Angle(-85,0,0), L_Thigh = Angle(-85,0,0), R_Calf = Angle(85,0,0), L_Calf = Angle(85,0,0), R_Foot = Angle(0,0,0), L_Foot = Angle(0,0,0), R_UpperArm = Angle(10,-20,-10), L_UpperArm = Angle(-10,-20,-10), R_Forearm = Angle(-10,-15,0), L_Forearm = Angle(5,-10,0), R_Hand = Angle(0,-30,20), L_Hand = Angle(0,-30,-20) }
-- cuisse abaissee de t degres, tibia garde vertical (27/10 soir : banquettes hautes, pieds jusqu'au plancher)
local function Baisse(p, t)
	local q = {}
	for k, v in pairs(p) do q[k] = v end
	for _, c in ipairs({ "R", "L" }) do
		local a, b = p[c .. "_Thigh"], p[c .. "_Calf"]
		q[c .. "_Thigh"] = Angle(a.p, a.y + t, a.r)
		q[c .. "_Calf"] = Angle(b.p, b.y - t, b.r)
	end
	return q
end
P.Classes["panpito_blitz3_6"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = Baisse(BANQUETTE_CHAISE, 40), [4] = Baisse(BANQUETTE_CHAISE, 40), [5] = Baisse(BANQUETTE_CHAISE, 40), [6] = Baisse(BANQUETTE_CHAISE, 40), [7] = Baisse(BANQUETTE_CHAISE, 40), [8] = Baisse(BANQUETTE_CHAISE, 40), [9] = Baisse(BANQUETTE_CHAISE, 40), [10] = Baisse(BANQUETTE_CHAISE, 40), [11] = Baisse(BANQUETTE_CHAISE, 40), [12] = Baisse(BANQUETTE_CHAISE, 40), [13] = Baisse(BANQUETTE_CHAISE, 40), [14] = Baisse(BANQUETTE_CHAISE, 40) }
P.Classes["panpito_blitz3_6_art_ammo"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE }
P.Classes["panpito_blitz3_6_flak30"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = AVANT_CHAISE }
P.Classes["panpito_blitz3_6_fuel"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE }
P.Classes["panpito_blitz3_6_radio"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = Baisse(BANQUETTE_CHAISE, 20) }
P.Classes["panpito_blitz3_6_sanitaire"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = Baisse(BANQUETTE_CHAISE, 24), [4] = Baisse(BANQUETTE_CHAISE, 24) }
P.Classes["panpito_cckw"] = { [1] = CONDUCTEUR, [2] = AVANT, [3] = Baisse(BANQUETTE_CHAISE, 40), [4] = Baisse(BANQUETTE_CHAISE, 40), [5] = Baisse(BANQUETTE_CHAISE, 25), [6] = Baisse(BANQUETTE_CHAISE, 25), [7] = Baisse(BANQUETTE_CHAISE, 40), [8] = Baisse(BANQUETTE_CHAISE, 40), [9] = Baisse(BANQUETTE_CHAISE, 25), [10] = Baisse(BANQUETTE_CHAISE, 40), [11] = Baisse(BANQUETTE_CHAISE, 40), [12] = Baisse(BANQUETTE_CHAISE, 40), [13] = Baisse(BANQUETTE_CHAISE, 25), [14] = Baisse(BANQUETTE_CHAISE, 25) }
P.Classes["panpito_cckw_art_ammo"] = { [1] = CONDUCTEUR, [2] = AVANT, [3] = BANQUETTE, [4] = BANQUETTE }
P.Classes["panpito_cckw_engineer"] = { [1] = CONDUCTEUR, [2] = AVANT }
P.Classes["panpito_cckw_engineer_late"] = { [1] = CONDUCTEUR, [2] = AVANT }
P.Classes["panpito_cckw_fuel"] = { [1] = CONDUCTEUR, [2] = AVANT }
P.Classes["panpito_cckw_redball"] = { [1] = CONDUCTEUR, [3] = BANQUETTE, [4] = BANQUETTE }
P.Classes["panpito_citroen_7_ger"] = { [1] = CONDUCTEUR, [2] = AVANT, [3] = BANQUETTE, [4] = BANQUETTE }
P.Classes["panpito_ford_gpa"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE }
P.Classes["panpito_kettenkrad"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = BANQUETTE }
P.Classes["panpito_kfz15"] = { [1] = CONDUCTEUR, [3] = AVANT, [4] = BANQUETTE, [5] = BANQUETTE }
P.Classes["panpito_kfz70"] = { [1] = CONDUCTEUR, [2] = AVANT, [3] = Baisse(BANQUETTE_CHAISE, 40), [4] = Baisse(BANQUETTE_CHAISE, 40), [5] = Baisse(BANQUETTE_CHAISE, 40), [6] = Baisse(BANQUETTE_CHAISE, 40), [7] = Baisse(BANQUETTE_CHAISE, 40), [8] = Baisse(BANQUETTE_CHAISE, 40), [9] = Baisse(BANQUETTE_CHAISE, 26), [10] = Baisse(BANQUETTE_CHAISE, 26) }
P.Classes["panpito_kubelwagen"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE_CHAISE }
P.Classes["panpito_kubelwagen_dak"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE_CHAISE }
P.Classes["panpito_kubelwagen_mg"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE, [4] = BANQUETTE_CHAISE, [5] = BANQUETTE_CHAISE }
P.Classes["panpito_m13_mgmc"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = BANQUETTE, [4] = AVANT_CHAISE, [5] = AVANT_CHAISE, [6] = BANQUETTE }
P.Classes["panpito_m15a1_cgmc"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [5] = AVANT_CHAISE, [6] = BANQUETTE_CHAISE, [7] = BANQUETTE }
P.Classes["panpito_m16_mgmc"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = BANQUETTE, [4] = AVANT_CHAISE, [5] = AVANT_CHAISE, [6] = BANQUETTE }
P.Classes["panpito_m20"] = { [1] = CONDUCTEUR, [3] = AVANT, [4] = BANQUETTE, [5] = BANQUETTE, [6] = BANQUETTE, [7] = BANQUETTE, [8] = BANQUETTE, [9] = BANQUETTE, [10] = BANQUETTE, [11] = BANQUETTE_CHAISE }
P.Classes["panpito_m21_mortar_carrier"] = { [1] = CONDUCTEUR, [4] = Baisse(BANQUETTE_CHAISE, 40), [5] = AVANT_CHAISE, [6] = AVANT_CHAISE }
P.Classes["panpito_m2_halftrack"] = { [1] = CONDUCTEUR, [5] = AVANT_CHAISE, [6] = Baisse(BANQUETTE_CHAISE, 40), [7] = Baisse(BANQUETTE_CHAISE, 20), [8] = Baisse(BANQUETTE_CHAISE, 40), [9] = Baisse(BANQUETTE_CHAISE, 19), [10] = Baisse(BANQUETTE_CHAISE, 40) }
P.Classes["panpito_m3_ambulance"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = AVANT_CHAISE }
P.Classes["panpito_m3_gmc"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [5] = AVANT_CHAISE, [6] = BANQUETTE, [7] = BANQUETTE, [8] = BANQUETTE, [9] = BANQUETTE }
P.Classes["panpito_m3_halftrack"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE, [4] = Baisse(BANQUETTE_CHAISE, 40), [5] = Baisse(BANQUETTE_CHAISE, 22), [6] = Baisse(BANQUETTE_CHAISE, 40), [7] = Baisse(BANQUETTE_CHAISE, 21), [8] = Baisse(BANQUETTE_CHAISE, 19), [9] = Baisse(BANQUETTE_CHAISE, 40), [10] = Baisse(BANQUETTE_CHAISE, 20), [11] = Baisse(BANQUETTE_CHAISE, 19), [12] = Baisse(BANQUETTE_CHAISE, 22), [13] = BANQUETTE, [14] = AVANT_CHAISE }
P.Classes["panpito_m3a1_commander"] = { [1] = CONDUCTEUR, [4] = AVANT_CHAISE, [5] = Baisse(BANQUETTE_CHAISE, 39), [6] = Baisse(BANQUETTE_CHAISE, 39), [7] = Baisse(BANQUETTE_CHAISE, 39), [8] = Baisse(BANQUETTE_CHAISE, 39), [9] = BANQUETTE, [10] = BANQUETTE }
P.Classes["panpito_m3a1_gmc"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [5] = AVANT_CHAISE, [6] = Baisse(BANQUETTE_CHAISE, 40), [7] = Baisse(BANQUETTE_CHAISE, 40) }
P.Classes["panpito_m3a1_halftrack"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE, [4] = Baisse(BANQUETTE_CHAISE, 40), [5] = Baisse(BANQUETTE_CHAISE, 22), [6] = Baisse(BANQUETTE_CHAISE, 40), [7] = Baisse(BANQUETTE_CHAISE, 21), [8] = Baisse(BANQUETTE_CHAISE, 19), [9] = Baisse(BANQUETTE_CHAISE, 40), [10] = Baisse(BANQUETTE_CHAISE, 20), [11] = Baisse(BANQUETTE_CHAISE, 19), [12] = Baisse(BANQUETTE_CHAISE, 22), [13] = Baisse(BANQUETTE_CHAISE, 16), [14] = AVANT_CHAISE }
P.Classes["panpito_m3a1_scout"] = { [1] = CONDUCTEUR, [4] = AVANT_CHAISE, [5] = BANQUETTE_CHAISE, [6] = BANQUETTE_CHAISE, [7] = BANQUETTE, [8] = BANQUETTE, [9] = BANQUETTE, [10] = BANQUETTE }
P.Classes["panpito_m3a1_transport"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE_CHAISE, [5] = BANQUETTE, [6] = BANQUETTE, [7] = BANQUETTE, [8] = BANQUETTE }
P.Classes["panpito_m4a1_mortar_carrier"] = { [1] = CONDUCTEUR, [4] = BANQUETTE, [5] = AVANT_CHAISE, [6] = Baisse(BANQUETTE_CHAISE, 19) }
P.Classes["panpito_m5_hst"] = { [1] = CONDUCTEUR, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE_CHAISE, [5] = BANQUETTE_CHAISE, [6] = BANQUETTE_CHAISE, [7] = BANQUETTE_CHAISE, [8] = BANQUETTE_CHAISE, [9] = BANQUETTE_CHAISE, [10] = BANQUETTE_CHAISE }
P.Classes["panpito_m6_gmc"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = AVANT_CHAISE }
P.Classes["panpito_m8_greyhound"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [4] = AVANT, [5] = BANQUETTE, [6] = BANQUETTE, [7] = BANQUETTE, [8] = BANQUETTE, [9] = BANQUETTE, [10] = BANQUETTE, [11] = BANQUETTE_CHAISE }
P.Classes["panpito_opel_maultier"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE }
P.Classes["panpito_panzerwerfer42"] = { [1] = CONDUCTEUR, [3] = Baisse(BANQUETTE_CHAISE, -20) }
P.Classes["panpito_schwimmwagen"] = { [1] = CONDUCTEUR, [2] = AVANT, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE_CHAISE }
P.Classes["panpito_sdkfz10"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = Baisse(BANQUETTE_CHAISE, 40), [4] = Baisse(BANQUETTE_CHAISE, 15), [5] = Baisse(BANQUETTE_CHAISE, 40), [6] = Baisse(BANQUETTE_CHAISE, 15), [7] = Baisse(BANQUETTE_CHAISE, 40), [8] = Baisse(BANQUETTE_CHAISE, 15) }
P.Classes["panpito_sdkfz10_4"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = AVANT_CHAISE, [4] = BANQUETTE }
P.Classes["panpito_sdkfz10_pak38"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE }
P.Classes["panpito_sdkfz222a"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = BANQUETTE }
P.Classes["panpito_sdkfz231"] = { [1] = CONDUCTEUR, [2] = BANQUETTE }
P.Classes["panpito_sdkfz250a_1"] = { [1] = CONDUCTEUR, [4] = AVANT, [5] = Baisse(BANQUETTE_CHAISE, 8), [6] = Baisse(BANQUETTE_CHAISE, 8) }
P.Classes["panpito_sdkfz250a_3"] = { [1] = CONDUCTEUR, [3] = BANQUETTE_CHAISE, [4] = AVANT, [5] = Baisse(BANQUETTE_CHAISE, 8), [6] = Baisse(BANQUETTE_CHAISE, 8) }
P.Classes["panpito_sdkfz250a_9"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = BANQUETTE, [4] = BANQUETTE, [5] = AVANT, [6] = Baisse(BANQUETTE_CHAISE, 40) }
P.Classes["panpito_sdkfz251b"] = { [1] = CONDUCTEUR, [2] = BANQUETTE_CHAISE, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE_CHAISE, [5] = BANQUETTE_CHAISE, [6] = BANQUETTE_CHAISE, [7] = BANQUETTE_CHAISE, [8] = BANQUETTE_CHAISE, [9] = BANQUETTE_CHAISE, [10] = AVANT_CHAISE }
P.Classes["panpito_sdkfz251c"] = { [1] = CONDUCTEUR, [3] = BANQUETTE, [4] = BANQUETTE, [5] = BANQUETTE, [6] = BANQUETTE, [7] = BANQUETTE, [8] = BANQUETTE, [9] = BANQUETTE, [10] = BANQUETTE, [11] = AVANT_CHAISE }
P.Classes["panpito_sdkfz251c_2"] = { [1] = CONDUCTEUR, [4] = Baisse(BANQUETTE_CHAISE, 40), [5] = AVANT_CHAISE }
P.Classes["panpito_sdkfz251d_16"] = { [1] = CONDUCTEUR, [6] = AVANT_CHAISE }
P.Classes["panpito_sdkfz251d_17"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [4] = BANQUETTE, [5] = AVANT_CHAISE, [6] = BANQUETTE_CHAISE, [7] = BANQUETTE_CHAISE, [8] = BANQUETTE_CHAISE, [9] = Baisse(BANQUETTE_CHAISE, 14) }
P.Classes["panpito_sdkfz251d_1"] = { [1] = CONDUCTEUR, [4] = BANQUETTE_CHAISE, [5] = BANQUETTE_CHAISE, [6] = BANQUETTE_CHAISE, [7] = BANQUETTE_CHAISE, [8] = BANQUETTE_CHAISE, [9] = BANQUETTE_CHAISE, [10] = BANQUETTE_CHAISE, [11] = BANQUETTE_CHAISE, [12] = AVANT_CHAISE }
P.Classes["panpito_sdkfz251d_1_stuka"] = { [1] = CONDUCTEUR, [4] = BANQUETTE_CHAISE, [5] = BANQUETTE_CHAISE, [6] = BANQUETTE_CHAISE, [7] = BANQUETTE_CHAISE, [8] = BANQUETTE_CHAISE, [9] = BANQUETTE_CHAISE, [10] = BANQUETTE_CHAISE, [11] = BANQUETTE_CHAISE, [12] = AVANT_CHAISE }
P.Classes["panpito_sdkfz251d_21"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [5] = AVANT_CHAISE }
P.Classes["panpito_sdkfz251d_22"] = { [1] = CONDUCTEUR, [4] = BANQUETTE, [6] = BANQUETTE, [7] = AVANT_CHAISE }
P.Classes["panpito_sdkfz6_2"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [3] = BANQUETTE, [5] = AVANT }
P.Classes["panpito_sdkfz6_cargo"] = { [1] = CONDUCTEUR, [2] = AVANT }
P.Classes["panpito_sdkfz7"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = Baisse(BANQUETTE_CHAISE, 40), [4] = Baisse(BANQUETTE_CHAISE, 12), [5] = Baisse(BANQUETTE_CHAISE, 40), [6] = Baisse(BANQUETTE_CHAISE, 40), [7] = Baisse(BANQUETTE_CHAISE, 12), [8] = Baisse(BANQUETTE_CHAISE, 40), [9] = Baisse(BANQUETTE_CHAISE, 40), [10] = Baisse(BANQUETTE_CHAISE, 40), [11] = AVANT }
P.Classes["panpito_sdkfz8_flak18"] = { [1] = CONDUCTEUR, [2] = PERCHE }
P.Classes["panpito_t19_hmc"] = { [1] = CONDUCTEUR, [2] = BANQUETTE, [6] = AVANT_CHAISE, [7] = Baisse(BANQUETTE_CHAISE, 5), [8] = Baisse(BANQUETTE_CHAISE, 22), [9] = Baisse(BANQUETTE_CHAISE, 6), [10] = Baisse(BANQUETTE_CHAISE, 19) }
P.Classes["panpito_wc51"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = Baisse(BANQUETTE_CHAISE, 32), [4] = Baisse(BANQUETTE_CHAISE, 16), [5] = Baisse(BANQUETTE_CHAISE, 16), [6] = Baisse(BANQUETTE_CHAISE, 16), [7] = Baisse(BANQUETTE_CHAISE, 18), [8] = Baisse(BANQUETTE_CHAISE, 40) }
P.Classes["panpito_wc52_50cal"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE, [4] = Baisse(BANQUETTE_CHAISE, 34), [5] = Baisse(BANQUETTE_CHAISE, 18), [6] = Baisse(BANQUETTE_CHAISE, 16), [7] = Baisse(BANQUETTE_CHAISE, 16), [8] = Baisse(BANQUETTE_CHAISE, 18), [9] = Baisse(BANQUETTE_CHAISE, 40) }
P.Classes["panpito_willys_mb"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE }
P.Classes["panpito_willys_mb_30cal"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE }
P.Classes["panpito_willys_mb_50cal"] = { [1] = CONDUCTEUR, [3] = AVANT_CHAISE }
P.Classes["panpito_willys_mb_sanitaire"] = { [1] = CONDUCTEUR, [2] = AVANT_CHAISE, [3] = BANQUETTE_CHAISE, [4] = BANQUETTE }

