-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/simfphys_phares_lbdh.lua
-- Phares des vehicules simfphys qui n'avaient pas de table de lumieres (LightsTable absent ou vide)
-- alors que leur modele 3D a des optiques. Fichier a nous, partage (le client dessine les sprites).
--
-- Origine des positions : lues dans la geometrie des .mdl (sommets .vvd LOD 0 + triangles .vtx), en repere
-- du jeu = (-y, x, z) des sommets (lacet de 90 de l'os racine, verifie vehicule par vehicule avec l'enveloppe
-- de l'en-tete du .mdl et les roues / sieges du Lua). Chaque point est le premier impact d'un rayon tire le long
-- de l'axe avant (ou arriere) au centre de l'optique, recule de 0,1 u : sprite pose A LA SURFACE DU VERRE, comme
-- sur la Kubel / la Jeep validees en jeu (util.PixelVisible demande 60 % d'un disque de 4 u). Optiques reperees
-- par les materiaux (glass, verre, headlight_glass), les sous-modeles « ex_lantern_* » des chars Gredwitch /
-- Shelby, la couleur des textures (verres rouges) et des rendus de controle :
-- vehicules-enlisted/captures/phares_<classe>.png (face, cote, arriere + zoom par feu).
--
-- Pas de phare dans le modele, donc rien ici : Tiger Ausf. H1 (seulement un feu arriere, deja dans sa table
-- « tigerh1 »). Deja equipes et justes : M3 GMC / M3 PC (m3_halftrack), Sd.Kfz. 250 (sdkfz_250).
-- M5A1 et M10 heritent de la table d'un autre char (M3 Stuart, M4A2) : feux places sur l'autre caisse,
-- donc dans le vide ; on les remplace SEULEMENT si leur LightsTable est encore celle heritee.
--
-- Pas de feu de recul (pas d'epoque), pas de projecteur arriere (L/R_RearLampPos).

if SERVER then AddCSLuaFile() end

-- phare : coeur (light_ignorez, toujours net) + halo
local function Phares(...)
	local t = {}
	for _, p in ipairs({ ... }) do
		t[#t + 1] = { pos = p, size = 14, material = "sprites/light_ignorez", color = Color(255, 240, 215, 255) }
		t[#t + 1] = { pos = p, size = 38, color = Color(255, 235, 200, 130) }
	end
	return t
end

-- feu arriere / stop rouge
local function Feux(...)
	local t = {}
	for _, p in ipairs({ ... }) do
		t[#t + 1] = { pos = p, size = 10, material = "sprites/light_ignorez", color = Color(255, 40, 25, 255) }
		t[#t + 1] = { pos = p, size = 26, color = Color(255, 30, 20, 150) }
	end
	return t
end

-- Notek / feu de black-out : lueur faible
local function Notek(...)
	local t = {}
	for _, p in ipairs({ ... }) do
		t[#t + 1] = { pos = p, size = 14, color = Color(200, 190, 150, 120) }
	end
	return t
end

-- Kettenkrad (models/kettenkrad_2.mdl) ; avant du modele en +y (convention CoD)
--   phare Vector(0,56.6,44.9) : phare unique de fourche (materiau glass)
list.Set("simfphys_lights", "lbdh_ph_codww2kettenkrad", {
	L_HeadLampPos = Vector(0,56.6,44.9), L_HeadLampAng = Angle(2,90,0),
	Headlight_sprites = Phares(Vector(0,56.6,44.9)),
	Headlamp_sprites = Phares(Vector(0,56.6,44.9)),
})

-- BMW R75 (models/codww2r75.mdl)
--   phare Vector(27,0.1,34.8) : phare (ger_trans_r75_glass_col)
--   arriere Vector(-45.5,0.1,23.9) : feu arriere du garde-boue
list.Set("simfphys_lights", "lbdh_ph_sim_fphys_r75ww2", {
	L_HeadLampPos = Vector(27,0.1,34.8), L_HeadLampAng = Angle(2,0,0),
	Headlight_sprites = Phares(Vector(27,0.1,34.8)),
	Headlamp_sprites = Phares(Vector(27,0.1,34.8)),
	Rearlight_sprites = Feux(Vector(-45.5,0.1,23.9)),
	Brakelight_sprites = Feux(Vector(-45.5,0.1,23.9)),
})

-- BMW R75 side-car (models/codww2r75sc.mdl)
--   phare Vector(40.4,6.8,34.4) : phare (ger_trans_r75_glass_col)
--   arriere Vector(-32.1,6.8,23.6) : feu arriere du garde-boue
list.Set("simfphys_lights", "lbdh_ph_sim_fphys_ww2r75sc", {
	L_HeadLampPos = Vector(40.4,6.8,34.4), L_HeadLampAng = Angle(2,0,0),
	Headlight_sprites = Phares(Vector(40.4,6.8,34.4)),
	Headlamp_sprites = Phares(Vector(40.4,6.8,34.4)),
	Rearlight_sprites = Feux(Vector(-32.1,6.8,23.6)),
	Brakelight_sprites = Feux(Vector(-32.1,6.8,23.6)),
})

-- Indian 741 (models/indian/codww2_indian.mdl)
--   phare Vector(32.5,0,36) : phare (..._glass)
--   arriere Vector(-47.3,0,27.8) : feu arriere (..._glass rouge)
list.Set("simfphys_lights", "lbdh_ph_indian", {
	L_HeadLampPos = Vector(32.5,0,36), L_HeadLampAng = Angle(2,0,0),
	Headlight_sprites = Phares(Vector(32.5,0,36)),
	Headlamp_sprites = Phares(Vector(32.5,0,36)),
	Rearlight_sprites = Feux(Vector(-47.3,0,27.8)),
	Brakelight_sprites = Feux(Vector(-47.3,0,27.8)),
})

-- GMC CCKW Bofors (models/lbdh/vehicules/cckw_bofors_d.mdl)
--   phare Vector(113.9,17.6,46.4) : phare gauche (cckwb_verre)
--   phare Vector(113.9,-17.1,46.4) : phare droit (cckwb_verre)
--   Notek   Vector(112.7,26.1,45.5) : feu de black-out a visiere, aile gauche
--   arriere Vector(-160,22.6,32.9) : feu arriere gauche (verre rond rouge)
--   arriere Vector(-159.4,-27.2,32.9) : feu arriere droit
list.Set("simfphys_lights", "lbdh_ph_lbdh_cckw_bofors", {
	L_HeadLampPos = Vector(113.9,17.6,46.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(113.9,-17.1,46.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = Phares(Vector(113.9,17.6,46.4), Vector(113.9,-17.1,46.4)),
	Headlamp_sprites = Phares(Vector(113.9,17.6,46.4), Vector(113.9,-17.1,46.4)),
	FogLight_sprites = Notek(Vector(112.7,26.1,45.5)),
	Rearlight_sprites = Feux(Vector(-160,22.6,32.9), Vector(-159.4,-27.2,32.9)),
	Brakelight_sprites = Feux(Vector(-160,22.6,32.9), Vector(-159.4,-27.2,32.9)),
})

-- Flakpanzer 38(t) (models/lbdh/vehicules/flakpz38_b.mdl)
--   Notek   Vector(89.7,22.8,42.4) : Notek, aile avant gauche (seul feu avant du modele)
list.Set("simfphys_lights", "lbdh_ph_lbdh_flakpz38", {
	Headlight_sprites = Notek(Vector(89.7,22.8,42.4)),
})

-- Horch Kfz. 12 (models/beeman/rpdm/vehicles/kfz_12.mdl)
--   phare Vector(83.4,18.7,43.8) : phare gauche
--   phare Vector(83.4,-18.7,43.8) : phare droit
--   Notek   Vector(83.4,15.1,35.5) : Notek sous le phare gauche
--   arriere Vector(-96,18.4,31.9) : feu arriere gauche (dome)
--   arriere Vector(-96,-18.4,31.9) : feu arriere droit (dome)
list.Set("simfphys_lights", "lbdh_ph_lbdh_horch_kfz12", {
	L_HeadLampPos = Vector(83.4,18.7,43.8), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(83.4,-18.7,43.8), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = Phares(Vector(83.4,18.7,43.8), Vector(83.4,-18.7,43.8)),
	Headlamp_sprites = Phares(Vector(83.4,18.7,43.8), Vector(83.4,-18.7,43.8)),
	FogLight_sprites = Notek(Vector(83.4,15.1,35.5)),
	Rearlight_sprites = Feux(Vector(-96,18.4,31.9), Vector(-96,-18.4,31.9)),
	Brakelight_sprites = Feux(Vector(-96,18.4,31.9), Vector(-96,-18.4,31.9)),
})

-- M15 CGMC (models/lbdh/vehicules/m15_cgmc_d.mdl)
--   phare Vector(92.8,29.8,49.5) : phare gauche (dans sa grille)
--   phare Vector(93,-29.9,49.8) : phare droit (dans sa grille)
--   arriere Vector(-110.8,34,33.6) : feu arriere gauche (rouge, encastre)
--   arriere Vector(-110.8,-34.3,33.5) : feu arriere droit (encastre)
list.Set("simfphys_lights", "lbdh_ph_lbdh_m15_cgmc", {
	L_HeadLampPos = Vector(92.8,29.8,49.5), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(93,-29.9,49.8), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = Phares(Vector(92.8,29.8,49.5), Vector(93,-29.9,49.8)),
	Headlamp_sprites = Phares(Vector(92.8,29.8,49.5), Vector(93,-29.9,49.8)),
	Rearlight_sprites = Feux(Vector(-110.8,34,33.6), Vector(-110.8,-34.3,33.5)),
	Brakelight_sprites = Feux(Vector(-110.8,34,33.6), Vector(-110.8,-34.3,33.5)),
})

-- M24 Chaffee (models/vehicles_shelby/tanks/m24chaffee/m24_chaffee.mdl)
--   phare Vector(85.6,35.5,52.5) : phare gauche ex_lantern_l_01 (headlight_glass_c)
--   phare Vector(85.4,-36.5,52.5) : phare droit ex_lantern_r_01 (headlight_glass_c)
--   arriere Vector(-102.2,37.8,45) : feu arriere gauche ex_lantern_l_03
--   arriere Vector(-102.2,-37.8,45) : feu arriere droit ex_lantern_b_01
list.Set("simfphys_lights", "lbdh_ph_gred_simfphys_m24_chaffee_custom", {
	L_HeadLampPos = Vector(85.6,35.5,52.5), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(85.4,-36.5,52.5), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = Phares(Vector(85.6,35.5,52.5), Vector(85.4,-36.5,52.5)),
	Headlamp_sprites = Phares(Vector(85.6,35.5,52.5), Vector(85.4,-36.5,52.5)),
	Rearlight_sprites = Feux(Vector(-102.2,37.8,45), Vector(-102.2,-37.8,45)),
	Brakelight_sprites = Feux(Vector(-102.2,37.8,45), Vector(-102.2,-37.8,45)),
})

-- Pz.Kpfw. IV Ausf. H (models/vehicles_shelby/tanks/pzkpfwivh/pz_kpfw_iv_h.mdl)
--   phare Vector(94.3,41.9,55.1) : phare Bosch, aile avant gauche (ex_lantern_l_01)
--   arriere Vector(-108.7,46.2,38.8) : feu arriere rouge, bout de l'aile gauche
list.Set("simfphys_lights", "lbdh_ph_gred_simfphys_pzkpfw_iv_h_custom", {
	L_HeadLampPos = Vector(94.3,41.9,55.1), L_HeadLampAng = Angle(2,0,0),
	Headlight_sprites = Phares(Vector(94.3,41.9,55.1)),
	Headlamp_sprites = Phares(Vector(94.3,41.9,55.1)),
	Rearlight_sprites = Feux(Vector(-108.7,46.2,38.8)),
	Brakelight_sprites = Feux(Vector(-108.7,46.2,38.8)),
})

-- Sd.Kfz. 251/22 (models/vehicles_shelby/tanks/sdkfz25122/sdkfz_251_22.mdl)
--   phare Vector(107.3,27.5,49.2) : phare unique, aile avant gauche (ex_lantern_l_01_55)
--   arriere Vector(-92.6,36.2,39.4) : feu arriere, garde-chenille gauche (ex_lantern_b_01_79)
list.Set("simfphys_lights", "lbdh_ph_gred_simfphys_sdkfz_251_22_custom", {
	L_HeadLampPos = Vector(107.3,27.5,49.2), L_HeadLampAng = Angle(2,0,0),
	Headlight_sprites = Phares(Vector(107.3,27.5,49.2)),
	Headlamp_sprites = Phares(Vector(107.3,27.5,49.2)),
	Rearlight_sprites = Feux(Vector(-92.6,36.2,39.4)),
	Brakelight_sprites = Feux(Vector(-92.6,36.2,39.4)),
})

-- StuG III Ausf. G (models/gredwitch/stug3g/stug3g.mdl)
--   Notek   Vector(87.8,0.7,53.9) : Notek au milieu du nez (ex_lantern_01), seul feu avant
--   arriere Vector(-132.8,55.4,59.6) : feu arriere gauche (ex_lantern_b_01)
list.Set("simfphys_lights", "lbdh_ph_gred_simfphys_stug3g", {
	Headlight_sprites = Notek(Vector(87.8,0.7,53.9)),
	Rearlight_sprites = Feux(Vector(-132.8,55.4,59.6)),
	Brakelight_sprites = Feux(Vector(-132.8,55.4,59.6)),
})

-- Sd.Kfz. 6/2 (models/vehicles_shelby/tanks/sdkfz62/sdkfz_6_2.mdl)
--   phare Vector(122.2,19.6,40.4) : phare gauche (ex_lantern_l_01_74)
--   phare Vector(122.2,-19.6,40.4) : phare droit (ex_lantern_r_01_81)
--   arriere Vector(-105.5,-18.1,30.4) : feu arriere droit (ex_lantern_r_03_75)
list.Set("simfphys_lights", "lbdh_ph_gred_simfphys_sdkfz_6_2_custom", {
	L_HeadLampPos = Vector(122.2,19.6,40.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(122.2,-19.6,40.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = Phares(Vector(122.2,19.6,40.4), Vector(122.2,-19.6,40.4)),
	Headlamp_sprites = Phares(Vector(122.2,19.6,40.4), Vector(122.2,-19.6,40.4)),
	Rearlight_sprites = Feux(Vector(-105.5,-18.1,30.4)),
	Brakelight_sprites = Feux(Vector(-105.5,-18.1,30.4)),
})

-- Truppenfahrrad (models/truppenfahrrad.mdl)
--   phare Vector(17,0,40.1) : lanterne de guidon
list.Set("simfphys_lights", "lbdh_ph_truppenfahrrad", {
	L_HeadLampPos = Vector(17,0,40.1), L_HeadLampAng = Angle(2,0,0),
	Headlight_sprites = Phares(Vector(17,0,40.1)),
	Headlamp_sprites = Phares(Vector(17,0,40.1)),
})

-- M5A1 Stuart (models/gredwitch/m5a1/m5a1.mdl)
--   phare Vector(81.2,26.9,53.4) : phare gauche (headlight_glass)
--   phare Vector(81.2,-26.9,53.4) : phare droit (headlight_glass)
list.Set("simfphys_lights", "lbdh_ph_gred_simfphys_m5a1", {
	L_HeadLampPos = Vector(81.2,26.9,53.4), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(81.2,-26.9,53.4), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = Phares(Vector(81.2,26.9,53.4), Vector(81.2,-26.9,53.4)),
	Headlamp_sprites = Phares(Vector(81.2,26.9,53.4), Vector(81.2,-26.9,53.4)),
})

-- M10 GMC (models/gredwitch/m10/m10.mdl)
--   phare Vector(96.9,41,64.2) : phare gauche (headlight_glass)
--   phare Vector(96.9,-41,64.2) : phare droit (headlight_glass)
--   arriere Vector(-127.3,44.9,69.4) : feu arriere gauche (verre rouge)
--   arriere Vector(-127.3,-44.9,69.4) : feu arriere droit (verre rouge)
list.Set("simfphys_lights", "lbdh_ph_gred_simfphys_m10", {
	L_HeadLampPos = Vector(96.9,41,64.2), L_HeadLampAng = Angle(2,2,0),
	R_HeadLampPos = Vector(96.9,-41,64.2), R_HeadLampAng = Angle(2,-2,0),
	Headlight_sprites = Phares(Vector(96.9,41,64.2), Vector(96.9,-41,64.2)),
	Headlamp_sprites = Phares(Vector(96.9,41,64.2), Vector(96.9,-41,64.2)),
	Rearlight_sprites = Feux(Vector(-127.3,44.9,69.4), Vector(-127.3,-44.9,69.4)),
	Brakelight_sprites = Feux(Vector(-127.3,44.9,69.4), Vector(-127.3,-44.9,69.4)),
})

-- classe -> table ; une classe absente (pack non charge) est ignoree
local PHARES = {
	codww2kettenkrad                  = "lbdh_ph_codww2kettenkrad",
	sim_fphys_r75ww2                  = "lbdh_ph_sim_fphys_r75ww2",
	sim_fphys_ww2r75sc                = "lbdh_ph_sim_fphys_ww2r75sc",
	indian                            = "lbdh_ph_indian",
	lbdh_cckw_bofors                  = "lbdh_ph_lbdh_cckw_bofors",
	lbdh_flakpz38                     = "lbdh_ph_lbdh_flakpz38",
	lbdh_horch_kfz12                  = "lbdh_ph_lbdh_horch_kfz12",
	lbdh_m15_cgmc                     = "lbdh_ph_lbdh_m15_cgmc",
	gred_simfphys_m24_chaffee_custom  = "lbdh_ph_gred_simfphys_m24_chaffee_custom",
	gred_simfphys_pzkpfw_iv_h_custom  = "lbdh_ph_gred_simfphys_pzkpfw_iv_h_custom",
	gred_simfphys_sdkfz_251_22_custom = "lbdh_ph_gred_simfphys_sdkfz_251_22_custom",
	gred_simfphys_stug3g              = "lbdh_ph_gred_simfphys_stug3g",
	gred_simfphys_sdkfz_6_2_custom    = "lbdh_ph_gred_simfphys_sdkfz_6_2_custom",
	truppenfahrrad                    = "lbdh_ph_truppenfahrrad",
	gred_simfphys_m5a1                = "lbdh_ph_gred_simfphys_m5a1",
	gred_simfphys_m10                 = "lbdh_ph_gred_simfphys_m10",
}

-- tables heritees d'un autre modele, remplacees seulement si elles n'ont pas change
local REMPLACER = {
	gred_simfphys_m5a1 = "m3stuart", -- M5A1 Stuart
	gred_simfphys_m10 = "m4a2_sherman", -- M10 GMC
}

local function Affecter()
	local liste = list.GetForEdit("simfphys_vehicles")
	local n = 0
	for classe, nom in pairs(PHARES) do
		local v = liste[classe]
		local m = istable(v) and v.Members
		if istable(m) then
			local actuelle = m.LightsTable
			if actuelle == nil or actuelle == "" or (REMPLACER[classe] ~= nil and actuelle == REMPLACER[classe]) then
				m.LightsTable = nom
				n = n + 1
			end
		end
	end
	return n
end

-- Apres tous les autorun (les vehicules sont declares par des addons charges apres nous), comme
-- simfphys_menu_vehicules.lua. Le M5A1 et le M10 peuvent n'etre definis qu'au hook Initialize (si le
-- pack charge leur fichier avant celui du M3 / M4A2) : on repasse au tick suivant d'Initialize.
hook.Add("PreGamemodeLoaded", "lbdh_simfphys_phares", function()
	local n = Affecter()
	if SERVER and n > 0 then print("[lbdh_gred_patch] phares simfphys : " .. n .. " vehicules") end
end)

hook.Add("Initialize", "lbdh_simfphys_phares", function()
	timer.Simple(0, Affecter)
end)

-- Rechargement a chaud : PreGamemodeLoaded ne repasse pas. Seuls les vehicules apparus ensuite ont leurs feux.
Affecter()

