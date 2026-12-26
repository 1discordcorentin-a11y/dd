-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/simfphys_menu_vehicules.lua
-- Menu des vehicules simfphys : ce qu'on retire et ce qu'on range ailleurs.
--
-- On edite la liste "simfphys_vehicles" elle-meme, dans les deux realms : le menu (client) ne
-- montre plus ces vehicules et le serveur refuse de les faire apparaitre. Le concessionnaire
-- ignore deja en silence une classe absente de la liste (realistic_cardealer, sv_admin.lua).
--
-- Retires :
--   * LVT(A)-1, LVT(A)-4, T34 Calliope, T95, T26E5 : mini-pack americain 2503038127, sorti de la
--     collection. Son M16 MGMC et son M4A3E2 vivent desormais dans LBDH TANK PACK. La liste ci-dessous
--     ne sert que tant que le serveur ou un client a encore le mini-pack.
--   * Sd.Kfz 251 non arme de William (ps_sdkfz_251, item 2197467246), doublon du sdkfz2 de
--     Vehicule LBDH.
--   * Un seul Sd.Kfz 251 arme, voir plus bas.
--   * Kubelwagen Type II (codww2kubel2) de Vehicule LBDH, doublon de la Kubelwagen codww2kubel.
--   * Categorie "Armed Vehicles" : on garde l'addon [simfphys] - Armed (831680603) pour
--     simfphys.TankApplyDamage (degats des chars Gredwitch) et la mine antichar, pas ses vehicules.
--   * Categories "Half Life 2 - Prewar" et "Half Life 2 / Synergy" de la base simfphys.
--
-- Sd.Kfz 251 arme : le « (Armed) » de Vehicule LBDH (sdkfz) n'a qu'une mitrailleuse de decor, aucun
-- poste de tir. Celui de William (ps_sdkfz_251_armed) a un vrai MG42 Gredwitch au siege 1 ; il vit
-- dans LBDH TANK PACK sous un nom de fichier a nous (FICHIER_251). On le propose seulement quand ce
-- fichier est la, donc quand le pack republie est charge : avec l'ancien item 2197467246 seul, les
-- joueurs n'auraient pas le modele. Sinon on garde sdkfz.
--
-- Deux categories (10/10, sa demande ; une seule depuis le 05/10) : les blindes de combat a canon
-- (CHARS : chars, chasseurs de chars, automitrailleuses, semi-chenilles antichars) vont dans
-- CATEGORIE_CHARS, tout le reste (camions, voitures, motos, semi-chenilles de transport, anti-aeriens)
-- dans CATEGORIE. Les categories des packs ("ALL | lvdl", "US | lvdl", "Civil | lvdl",
-- "Gredwitch's Stuff", "William's WW2 Vehicles") disparaissent du menu sans toucher aux packs.

if SERVER then AddCSLuaFile() end

local RETIRES = {
	gred_simfphys_lvt_a_1 = true,
	gred_simfphys_lvt_a_4_zis2 = true,
	gred_simfphys_t34_calliope = true,
	gred_simfphys_t95 = true,
	gred_simfphys_t26e5 = true,
	ps_sdkfz_251 = true,
	codww2kubel2 = true, -- Kubelwagen Type II : doublon de codww2kubel (14/10, sa demande)

	-- MAJ de fin octobre (29/10, sa demande) : remplaces par les vehicules Panpito (addon panpito_vehicules).
	-- Le M8 Greyhound et le Puma restent ; la Kubelsitzwagen ORPO, les Opel civils et les petits civils aussi.
	codww2_cta = true,                       -- Citroen Traction Avant    -> panpito_citroen_7_ger
	codww2kettenkrad = true,                 -- Kettenkrad                -> panpito_kettenkrad
	codww2kubel = true,                      -- Kubelwagen                -> panpito_kubelwagen
	codww2sdkfz10 = true,                    -- Sd.Kfz. 10 Troop          -> panpito_sdkfz10
	gred_simfphys_m16_mgmc = true,           -- M16 MGMC                  -> panpito_m16_mgmc
	gred_simfphys_sdkfz_6_2_custom = true,   -- Sd.Kfz. 6/2               -> panpito_sdkfz6_2
	sdkfz2 = true,                           -- Sd.Kfz. 251 (non arme)    -> panpito_sdkfz251b / c / d_1
	sdkfz = true,                            -- Sd.Kfz. 251 arme (LBDH)   -> panpito_sdkfz251c
	sdkfz_mg = true,
	ps_sdkfz_251_armed = true,               -- Sd.Kfz. 251 arme (William)
	sim_fphy_codww2opel = true,              -- Opel Blitz                -> panpito_blitz3_6
	sim_fphys_jeep_uscod = true,             -- US Jeep                   -> panpito_willys_mb
	simfphys_cbww2_cckw6x6 = true,           -- CCKW 2 1/2 t 6x6          -> panpito_cckw
	simfphys_lmrx_m3_pc = true,              -- M3 H-T Personnel Carrier  -> panpito_m3_halftrack
	gred_simfphys_sdkfz_251_22_custom = true, -- Sd.Kfz. 251/22           -> panpito_sdkfz251d_22
	simfphys_lmrx_m3_gmc = true,             -- M3 GMC                    -> panpito_m3_gmc
	sim_fphys_opelm = true,                  -- Opel Blitz sanitaire      -> panpito_blitz3_6_sanitaire
	wc54 = true,                             -- Dodge WC54 ambulance      -> panpito_m3_ambulance
	sim_fphys_couch = true,                  -- canape de la base simfphys
	sim_fphys_dukes = true,                  -- GTA 5 Dukes de la base simfphys
	-- 29/10, sa decision : on garde l'ancien M8 (equilibre : 4 613 PV, 3 coups face au Puma et au Stuart) ;
	-- le M8 Panpito (1 388 PV) faisait doublon
	panpito_m8_greyhound = true,
}

-- 10/11 (audit avant MAJ) : ces anciennes classes ne partent QUE si leur remplacante Panpito est declaree et que son
-- modele est sur le serveur. Tant que le pack Panpito n'est pas publie pour la prod, elles restent : le parc du
-- concessionnaire ne se vide pas (lbdh_cardealer_remplacements.lua applique la meme regle).
local REMPLACANTE = {
	codww2_cta = "panpito_citroen_7_ger",
	codww2kettenkrad = "panpito_kettenkrad",
	codww2kubel = "panpito_kubelwagen",
	codww2sdkfz10 = "panpito_sdkfz10",
	gred_simfphys_m16_mgmc = "panpito_m16_mgmc",
	gred_simfphys_sdkfz_6_2_custom = "panpito_sdkfz6_2",
	sdkfz2 = "panpito_sdkfz251d_1",
	sdkfz = "panpito_sdkfz251c",
	sdkfz_mg = "panpito_sdkfz251c",
	ps_sdkfz_251_armed = "panpito_sdkfz251c",
	sim_fphy_codww2opel = "panpito_blitz3_6",
	sim_fphys_jeep_uscod = "panpito_willys_mb",
	simfphys_cbww2_cckw6x6 = "panpito_cckw",
	simfphys_lmrx_m3_pc = "panpito_m3_halftrack",
	gred_simfphys_sdkfz_251_22_custom = "panpito_sdkfz251d_22",
	simfphys_lmrx_m3_gmc = "panpito_m3_gmc",
	sim_fphys_opelm = "panpito_blitz3_6_sanitaire",
	wc54 = "panpito_m3_ambulance",
}

-- Meme nom dans lbdh_cardealer_patch (lbdh_cardealer_sdkfz.lua).
local FICHIER_251 = "autorun/lbdh_sdkfz_251_arme.lua"

local CATEGORIES_RETIREES = {
	["Armed Vehicles"] = true,
	["Half Life 2 - Prewar"] = true,
	["Half Life 2 / Synergy"] = true,
}

local CATEGORIE = "Véhicules LBDH"
local CATEGORIE_CHARS = "Chars LBDH"

local CHARS = {
	-- chars
	gred_simfphys_m24_chaffee_custom = true,
	gred_simfphys_m26 = true,
	gred_simfphys_m3stuart = true,
	gred_simfphys_m4a2_75 = true,
	gred_simfphys_m4a2_76 = true,
	gred_simfphys_m4a3e2 = true,
	gred_simfphys_m5a1 = true,
	gred_simfphys_pantherg = true,
	gred_simfphys_panzer38 = true,
	gred_simfphys_panzeriiij1 = true,
	gred_simfphys_panzerivf1 = true,
	gred_simfphys_panzerivf2 = true,
	gred_simfphys_pzkpfw_iv_h_custom = true,
	gred_simfphys_tigere = true,
	-- chasseurs de chars et canons automoteurs
	gred_simfphys_m10 = true,
	gred_simfphys_m18_blackcat = true,
	gred_simfphys_m18_hellcat = true,
	gred_simfphys_m18_superhellcat = true,
	gred_simfphys_stug3g = true,
	gred_simfphys_jagdpanzer_iv_custom = true,
	gred_simfphys_sdkfz_251_22_custom = true,
	simfphys_lmrx_m3_gmc = true,
	-- Panpito : chasseurs de chars, canons automoteurs, automitrailleuses
	panpito_sdkfz251d_22 = true,
	panpito_m3_gmc = true,
	panpito_m3a1_gmc = true,
	panpito_m6_gmc = true,
	panpito_sdkfz10_pak38 = true,
	panpito_t19_hmc = true,
	panpito_sdkfz222a = true,
	panpito_sdkfz231 = true,
	panpito_sdkfz250a_9 = true,
	-- automitrailleuses
	m8_greyhound = true,
	sdkfz_234 = true,
}

local function Filtrer()
	local liste = list.GetForEdit("simfphys_vehicles")
	local retires, gardes = 0, 0

	-- la remplacante est-elle la, avec son modele ?
	local function Presente(classe)
		local v = liste[classe]
		return istable(v) and (not isstring(v.Model) or file.Exists(v.Model, "GAME") or file.Exists(string.lower(v.Model), "GAME"))
	end

	-- le 251 arme qu'on ne garde pas
	local william = liste.ps_sdkfz_251_armed ~= nil and file.Exists(FICHIER_251, "LUA")
	local autre251 = william and "sdkfz" or "ps_sdkfz_251_armed"

	for classe, v in pairs(liste) do
		local remplacante = REMPLACANTE[classe]
		local attendue = RETIRES[classe] and remplacante and not Presente(remplacante)   -- remplacante absente : on garde l'ancienne
		if attendue then gardes = gardes + 1 end
		if (RETIRES[classe] and not attendue) or classe == autre251 or (istable(v) and CATEGORIES_RETIREES[v.Category]) then
			liste[classe] = nil -- effacer une cle pendant un pairs() est permis en Lua
			retires = retires + 1
		elseif istable(v) then
			v.Category = CHARS[classe] and CATEGORIE_CHARS or CATEGORIE
		end
	end

	return retires, gardes
end

-- Apres tous les autorun (les vehicules sont declares par des addons charges apres nous) et
-- avant que le menu ne soit construit (hook PopulateVehicles, a la creation du spawnmenu).
hook.Add("PreGamemodeLoaded", "lbdh_simfphys_menu_vehicules", function()
	local n, gardes = Filtrer()
	if SERVER then
		print("[lbdh_gred_patch] menu simfphys : " .. n .. " vehicules retires")
		if gardes > 0 then print("[lbdh_gred_patch] ATTENTION : " .. gardes .. " anciens vehicules gardes, leur remplacante Panpito (ou son modele) manque sur ce serveur") end
	end
end)

-- Rechargement a chaud : PreGamemodeLoaded ne repasse pas. Une classe effacee au demarrage ne
-- revient pas ici : un changement de 251 arme attend la map suivante.
Filtrer()

