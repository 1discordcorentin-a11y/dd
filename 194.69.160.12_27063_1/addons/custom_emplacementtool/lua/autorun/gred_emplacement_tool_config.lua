-- oink.industries
-- lua source: addons/custom_emplacementtool/lua/autorun/gred_emplacement_tool_config.lua
gred = gred or {}
gred.EmplacementTool = gred.EmplacementTool or {}

-- Multiplicateur de vitesse de construction des emplacements
-- Plus cette valeur est élevée, plus la construction est rapide.
gred.EmplacementTool.BuildRate = 1.0

-- Liste blanche des armes autorisées à construire les emplacements.
-- Associez la classe de l'arme à "true" pour l'activer.
--
-- ⚠️ TABLE VIDE = PLUS AUCUN EMPLACEMENT CONSTRUCTIBLE, quelle que soit la
-- TeamWhiteList ci-dessous. gred_emp_tool ne fait que POSER le chantier ; la
-- barre de progression n'avance que dans le OnTakeDamage du chantier
-- (custom_emplacementtool/lua/weapons/gred_emp_tool/init.lua), et uniquement si
-- l'arme active de celui qui frappe est listée ici.
--
-- Ne mettez PAS ["gred_emp_tool"] = true : son PrimaryAttack se contente de
-- créer l'entité, il n'inflige aucun dégât, donc le chantier resterait à 0 %.
-- Il faut une arme qui frappe réellement.
--
-- Les trois mêlées ci-dessous ont été volontairement conservées lors du
-- nettoyage du pack TFA CoD WW2 pour ce rôle. La pelle est distribuée avec
-- gred_emp_tool aux jobs Artillerie / Artillery / Pionnier / Engineer, via
-- LimKits.Config.JobBaseWeapons (limule_kits/lua/limkits/shared/sh_config.lua).
gred.EmplacementTool.WeaponWhiteList = {
	["tfa_codww2_shovel"]  = true, -- Pelle : outil de creusement distribué avec l'outil d'emplacement
	["tfa_codww2_icepick"] = true, -- Piolet
	["tfa_codww2_fireaxe"] = true, -- Hache d'incendie
}

-- Liste blanche par équipe : si définie, l'équipe ne pourra construire QUE les emplacements spécifiés.
-- Format : ["Nom du job / de l'équipe"] = { ["classe_de_l_emplacement"] = true } ou [TEAM_ID] = { ... }
gred.EmplacementTool.TeamWhiteList = {
	-- Valeur d'une piece : true, ou le NIVEAU GENERAL exige (variable DarkRP
	-- « level », gred.EmplacementTool.RequiredLevel). Sous ce niveau, la piece est
	-- montree verrouillee dans le menu et refusee a la pose.
	--
	-- Deux facons de progresser :
	--   * artillerie, genie : par PALIER DE SPECIALITE. Chaque palier est un job
	--     (« · Niveau 15 / 45 / 75 ») que lbdh_specialites interdit de prendre sous
	--     le niveau de specialite requis : la liste du palier suffit, sans nombre ;
	--   * canonniers et servants de DCA, jobs sans paliers : par niveau general,
	--     avec un nombre, comme leurs armes dans limule_kits (JobAllowedWeapons).
	--
	-- DCA : les trois pieces LVS (Flak 38 20mm, Flak 18 88mm, Bofors L60,
	-- AdditionalEntities plus bas). Les DCA du pack Gredwitch (Flak 38,
	-- Flakvierling 38, Flak 36, Flak 37, Flakzwilling 40, Bofors) ont ete retirees
	-- du serveur le 25/10 (sa demande : « supprime completement la DCA Gredwitch »).
	-- La Flak 38 LVS revient le 27/10 : artillerie, pionnier et Flakartillerist
	-- allemands la construisent des l'entree.
	--
	-- L'USAGE, lui, ne depend pas du job : depuis le 28/10, tout joueur peut
	-- servir une DCA (brevet coupe, addons/lbdh_dca, cfg.BrevetRequis = false).
	-- Un pionnier peut donc CONSTRUIRE une DCA et s'y asseoir.
	--
	-- Repartition choisie sur le site « Canons par metier » (27/10). Chaque palier
	-- reprend la liste du precedent. Les pieces Panpito qu'il a cochees
	-- « a supprimer » (11, plus le 17 cm K 18) sont sorties du pack. La PaK 43/41
	-- est la Panpito ; la PaK 43 Gredwitch reste retiree du serveur. Le PaK(t) et le
	-- projecteur de roquettes, attribues sur le site, ne sont pas encore dans le pack
	-- (mis de cote le 26/10) : leurs lignes sont en commentaire en attendant.
	["✪ Artillery"] = {
		["gred_emp_panpito_m45_quad50"] = true,
		["gred_emp_panpito_m2_60"] = true,
		["gred_emp_panpito_m1897_75"] = true,
		["gred_emp_panpito_m3a3_75"] = true,
		["gred_emp_panpito_m2a1_105"] = true,
	},
	["✪ Artillery · Niveau 15"] = {
		["gred_emp_panpito_m45_quad50"] = true,
		["lvs_trailer_bofors_l60"] = true,
		["gred_emp_panpito_m2_60"] = true,
		["gred_emp_panpito_m1897_75"] = true,
		["gred_emp_panpito_m3a3_75"] = true,
		["gred_emp_panpito_m2a1_105"] = true,
		["gred_emp_panpito_m1_81"] = true,
		["gred_emp_panpito_m3_105"] = true,
		["gred_emp_panpito_m2_107"] = true,
	},
	["✪ Artillery · Niveau 45"] = {
		["gred_emp_panpito_m45_quad50"] = true,
		["lvs_trailer_bofors_l60"] = true,
		["gred_emp_panpito_m1a1_90"] = true,
		["gred_emp_panpito_m2_60"] = true,
		["gred_emp_panpito_m1897_75"] = true,
		["gred_emp_panpito_m3a3_75"] = true,
		["gred_emp_panpito_m2a1_105"] = true,
		["gred_emp_panpito_m1_81"] = true,
		["gred_emp_panpito_m3_105"] = true,
		["gred_emp_panpito_m2_107"] = true,
		["gred_emp_panpito_m1_114"] = true,
		["gred_emp_panpito_m1_155"] = true,
		["gred_emp_panpito_gpf_us_155"] = true,
	},
	["✪ Artillery · Niveau 75"] = {
		["gred_emp_panpito_m45_quad50"] = true,
		["lvs_trailer_bofors_l60"] = true,
		["gred_emp_panpito_m1a1_90"] = true,
		["gred_emp_panpito_m2_60"] = true,
		["gred_emp_panpito_m1897_75"] = true,
		["gred_emp_panpito_m3a3_75"] = true,
		["gred_emp_panpito_m2a1_105"] = true,
		["gred_emp_panpito_m1_81"] = true,
		["gred_emp_panpito_m3_105"] = true,
		["gred_emp_panpito_m2_107"] = true,
		["gred_emp_panpito_m1_114"] = true,
		["gred_emp_panpito_m1_155"] = true,
		["gred_emp_panpito_gpf_us_155"] = true,
		-- ["gred_emp_panpito_rocketproj_50"] = true, -- pas encore dans le pack
		["gred_emp_panpito_longtom_155"] = true,
		["gred_emp_lbdh_long_tom_155"] = true,
	},

	["✠ Artillerie"] = {
		["gred_emp_panpito_flakvierling38_20"] = true,
		["gred_emp_panpito_grw34_81"] = true,
		["gred_emp_panpito_lefh18_105"] = true,
		["gred_emp_panpito_lefh18_40_105"] = true,
		["gred_emp_panpito_sk18_105"] = true,
	},
	["✠ Artillerie · Niveau 15"] = {
		["gred_emp_panpito_flakvierling38_20"] = true,
		["gred_emp_panpito_flak37_37"] = true,
		["gred_emp_panpito_grw34_81"] = true,
		["gred_emp_panpito_lefh18_105"] = true,
		["gred_emp_panpito_lefh18_40_105"] = true,
		["gred_emp_panpito_sk18_105"] = true,
		["gred_emp_panpito_sig33_150"] = true,
	},
	["✠ Artillerie · Niveau 45"] = {
		["gred_emp_panpito_flakvierling38_20"] = true,
		["gred_emp_panpito_flak37_37"] = true,
		["lvs_trailer_flak_18_88mm"] = true,
		["gred_emp_panpito_grw34_81"] = true,
		["gred_emp_panpito_lefh18_105"] = true,
		["gred_emp_panpito_lefh18_40_105"] = true,
		["gred_emp_panpito_sk18_105"] = true,
		["gred_emp_panpito_sig33_150"] = true,
		["gred_emp_panpito_sfh18_150"] = true,
	},
	["✠ Artillerie · Niveau 75"] = {
		["gred_emp_panpito_flakvierling38_20"] = true,
		["gred_emp_panpito_flak37_37"] = true,
		["lvs_trailer_flak_18_88mm"] = true,
		["gred_emp_panpito_grw34_81"] = true,
		["gred_emp_panpito_lefh18_105"] = true,
		["gred_emp_panpito_lefh18_40_105"] = true,
		["gred_emp_panpito_sk18_105"] = true,
		["gred_emp_panpito_sig33_150"] = true,
		["gred_emp_panpito_sfh18_150"] = true,
		["gred_emp_panpito_nbw35_100"] = true,
		["gred_emp_panpito_grw42_120"] = true,
		["gred_emp_panpito_nbw41_150"] = true,
		["gred_emp_panpito_nbw42_210"] = true,
		["gred_emp_panpito_nbw42_300"] = true,
	},


	-- (« ✠ Pionier » à un seul n a été retiré : aucun job ne porte ce nom,
	--  l'entrée ne servait à rien. Le job s'écrit « ✠ Pionnier ».)
	--
	-- Poste radio fixe (ww2_radio_fixe) : le génie des deux camps le construit dès
	-- le palier 0. Il occupe son propre emplacement (Slot « radio » dans
	-- BuildSettings) : poser une radio ne détruit pas la MG du pionnier.
	["✠ Pionnier"] = {
		["gred_emp_mg42"] = true,
		["gred_emp_mg42_alt"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_flakvierling38_20"] = true,
	},
	["✠ Pionnier · Niveau 15"] = {
		["gred_emp_mg42"] = true,
		["gred_emp_mg42_alt"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_flakvierling38_20"] = true,
		["gred_emp_panpito_flak37_37"] = true,
	},
	["✠ Pionnier · Niveau 45"] = {
		["gred_emp_mg42"] = true,
		["gred_emp_mg42_alt"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_flakvierling38_20"] = true,
		["gred_emp_panpito_flak37_37"] = true,
		["lvs_trailer_flak_18_88mm"] = true,
		["gred_emp_panpito_grw34_81"] = true,
	},
	["✠ Pionnier · Niveau 75"] = {
		["gred_emp_mg42"] = true,
		["gred_emp_mg42_alt"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_flakvierling38_20"] = true,
		["gred_emp_panpito_flak37_37"] = true,
		["lvs_trailer_flak_18_88mm"] = true,
		["gred_emp_panpito_grw34_81"] = true,
	},

	["✪ Engineer"] = {
		["gred_emp_bar"] = true,
		["gred_emp_m2"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_m45_quad50"] = true,
	},
	["✪ Engineer · Niveau 15"] = {
		["gred_emp_bar"] = true,
		["gred_emp_m2"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_m45_quad50"] = true,
		["lvs_trailer_bofors_l60"] = true,
	},
	["✪ Engineer · Niveau 45"] = {
		["gred_emp_bar"] = true,
		["gred_emp_m2"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_m45_quad50"] = true,
		["lvs_trailer_bofors_l60"] = true,
		["gred_emp_panpito_m1a1_90"] = true,
		["gred_emp_panpito_m2_60"] = true,
	},
	["✪ Engineer · Niveau 75"] = {
		["gred_emp_bar"] = true,
		["gred_emp_m2"] = true,
		["ww2_radio_fixe"] = true,
		["gred_emp_panpito_m45_quad50"] = true,
		["lvs_trailer_bofors_l60"] = true,
		["gred_emp_panpito_m1a1_90"] = true,
		["gred_emp_panpito_m2_60"] = true,
	},

	-- Canonniers antichar (MAJ escouades) : SEULS a poser le canon antichar, et
	-- rien d'autre. Poste donne par le chef de l'escouade Pionniers (role
	-- « Pak-Richtschütze » / « AT Gunner »), jamais pris au F4. Pas de paliers :
	-- le canon suit le niveau general (0 = des l'entree). Il prend l'emplacement
	-- unique du poseur, comme une MG : il disparait 30 s apres sa mort, a son
	-- changement de job ou a son depart.
	["✠ Pak-Richtschütze"] = {
		["gred_emp_panpito_pak36_37"] = 0,
		-- ["gred_emp_panpito_pakt_47"] = 0, -- pas encore dans le pack (affût à reprendre)
		["gred_emp_panpito_pak38_50"] = 0,
		["gred_emp_panpito_pak40_75"] = 0,
		["gred_emp_panpito_pak9738_75"] = 0,
		["gred_emp_panpito_pak43_88"] = 0,
	},
	["✪ AT Gunner"] = {
		["gred_emp_panpito_m3_37"] = 0,
		["gred_emp_panpito_m1_57"] = 0,
		["gred_emp_panpito_m5_m1_76"] = 0,
		["gred_emp_panpito_m5_m6_76"] = 0,
	},

	-- Servants de DCA dedies, rattaches aux regiments aeriens. Pas de palier de
	-- specialite : progression sur le niveau general (0 / 15 / 45).
	-- Ils n'ont que leur DCA, pas les mortiers ni les MG.
	["✠ Flakartillerist"] = {
		["gred_emp_panpito_flakvierling38_20"] = 0,
		["gred_emp_panpito_flak37_37"] = 15,
		["lvs_trailer_flak_18_88mm"] = 45,
	},
	["✪ Anti-Air"] = {
		["gred_emp_panpito_m45_quad50"] = 0,
		["lvs_trailer_bofors_l60"] = 15,
		["gred_emp_panpito_m1a1_90"] = 45,
	},
}

-- Liste noire par équipe : si définie, l'équipe ne pourra PAS construire les emplacements spécifiés.
-- Format : ["Nom du job / de l'équipe"] = { ["classe_de_l_emplacement"] = true } ou [TEAM_ID] = { ... }
gred.EmplacementTool.TeamBlackList = {
	-- Exemple avec un nom de job :
	-- ["Citoyen"] = {
	-- 	["gred_emp_m2gb"] = true,
	-- },
}

-- Entités additionnelles ne découlant pas de "gred_emp_base" à inclure dans la catégorie "Others" de l'outil.
-- Format : ["classe_de_l_entite"] = "Nom Affiché dans le Menu"
--
-- Les deux DCA viennent de LVS : ce sont de vrais véhicules LVS, avec leur siège
-- et leur visée LVS (les DCA du pack Gredwitch ont été retirées le 25/10).
--   lvs_trailer_bofors_l60    -> LVS Neternal Armaments (Workshop 3781040584)
--   lvs_trailer_flak_18_88mm  -> LVS Neternal Armaments (Workshop 3530465390)
-- Une entité listée ici est gelée pendant et après le chantier. Son poseur peut la
-- libérer ou la retirer (clic droit de l'outil, menu « Modifier »), sinon elle se
-- retire à la mort / au changement de job du poseur, ou en reposant une pièce du
-- même slot.
--
-- La Flak 38 20mm (lvs_trailer_flak, LVS Base 2912816023) revient le 27/10, à
-- côté de la Flak 18 : elle doit rester dans TeamWhiteList, BuildSettings et
-- lbdh_dca (brevet, quotas) — les tables doivent rester d'accord.
--
-- Le nom donné ici est aussi celui qu'affichent la barre de chantier et le menu
-- « Modifier » : le PrintName de ces entités est pensé pour le menu Q.
--
-- ww2_radio_fixe -> addon local radio_ww2_fixe_linked. Tant que son chantier n'est
-- pas à 100 %, le poste n'émet ni ne reçoit (ENT:IsOperational).
gred.EmplacementTool.AdditionalEntities = {
	-- ["ent_custom_turret"] = "Tourelle Personnalisée",
	["lvs_trailer_bofors_l60"]   = "Bofors L60 40mm",
	["lvs_trailer_flak_18_88mm"] = "Flak 18 88mm",
	["ww2_radio_fixe"]           = "Poste radio fixe",
}

-- Textes de la tuile du menu de construction, pour les entités que
-- GetEmplacementStats ne sait pas décrire (pas de calibre à deviner).
-- Format : ["classe"] = { Calibre = "gros texte central", Role = "sous-titre" }
-- Sert aussi a corriger ce que GetEmplacementStats devine mal : le M2A1 sortait
-- « Inconnu », les MG « 7mm » (wac_base_7mm), les DCA LVS « 40mm » / « 88mm ».
gred.EmplacementTool.MenuStats = {
	["ww2_radio_fixe"]           = { Calibre = "90-99 MHz", Role = "Transmissions" },
	["gred_emp_mg42"]            = { Calibre = "7,92 mm", Role = "Mitrailleuse" },
	["gred_emp_mg42_alt"]        = { Calibre = "7,92 mm", Role = "Mitrailleuse" },
	["gred_emp_bar"]             = { Calibre = "7,62 mm", Role = "Fusil-mitrailleur" },
	["gred_emp_m2"]              = { Calibre = "12,7 mm", Role = "Mitrailleuse lourde" },
	["gred_emp_panpito_lefh18_105"]          = { Calibre = "105 mm", Role = "Obusier" },
	["gred_emp_panpito_m2a1_105"]            = { Calibre = "105 mm", Role = "Obusier" },
	["gred_emp_panpito_grw34_81"]           = { Calibre = "81 mm", Role = "Mortier" },
	["gred_emp_panpito_m1_81"]        = { Calibre = "81 mm", Role = "Mortier" },
	["lvs_trailer_flak_18_88mm"] = { Calibre = "88 mm", Role = "DCA" },
	["lvs_trailer_bofors_l60"]   = { Calibre = "40 mm", Role = "DCA" },
	["gred_emp_panpito_flakvierling38_20"] = { Calibre = "4 × 20 mm", Role = "DCA" },
	["gred_emp_panpito_flak37_37"]         = { Calibre = "37 mm", Role = "DCA" },
	["gred_emp_panpito_m45_quad50"]        = { Calibre = "4 × 12,7 mm", Role = "DCA" },
	["gred_emp_panpito_m1a1_90"]           = { Calibre = "90 mm", Role = "DCA" },
	["gred_emp_panpito_pak40_75"]           = { Calibre = "75 mm", Role = "Antichar" },
	["gred_emp_6pdr"]            = { Calibre = "57 mm", Role = "Antichar" },
	-- MAJ kits de l'artillerie (24/10)
	["gred_emp_panpito_pak38_50"]           = { Calibre = "50 mm", Role = "Antichar" },
	["gred_emp_panpito_pak43_88"]   = { Calibre = "88 mm", Role = "Antichar" },
	["gred_emp_panpito_m5_m1_76"]              = { Calibre = "76,2 mm", Role = "Antichar" },
	["gred_emp_panpito_m1_57"]      = { Calibre = "57 mm", Role = "Antichar" },
	["gred_emp_panpito_sfh18_150"]  = { Calibre = "150 mm", Role = "Obusier lourd" },
	["gred_emp_panpito_m1_155"]   = { Calibre = "155 mm", Role = "Obusier lourd" },
	["gred_emp_panpito_nbw41_150"]     = { Calibre = "150 mm", Role = "Lance-roquettes" },
}

-- Nom affiche dans le menu, sur la barre de chantier et dans « Modifier », a la
-- place de celui du pack (NameToPrint / PrintName) ou d'AdditionalEntities.
gred.EmplacementTool.MenuNames = {
	["gred_emp_panpito_grw34_81"]           = "Granatwerfer 34", -- le pack ecrit « Granatfwerfer »
	["gred_emp_mg42"]            = "MG 42 (trépied)",
	["gred_emp_mg42_alt"]        = "MG 42 (bipied)",
	["gred_emp_bar"]             = "BAR M1918",
	["gred_emp_panpito_lefh18_105"]          = "leFH 18",
	["gred_emp_panpito_lefh18_40_105"]       = "leFH 18/40", -- le pack ecrit « LeFH18 »
	["gred_emp_panpito_m2a1_105"]            = "Obusier M2A1",
	["gred_emp_panpito_m3_105"]              = "Obusier M3", -- le pack ecrit « M2A1 », en double avec le precedent
	["gred_emp_panpito_m1_81"]        = "Mortier M1",
	["lvs_trailer_flak_18_88mm"] = "Flak 18",
	["lvs_trailer_bofors_l60"]   = "Bofors L60",
	["gred_emp_panpito_flakvierling38_20"] = "Flakvierling 38",
	["gred_emp_panpito_flak37_37"]         = "Flak 37",
	["gred_emp_panpito_m45_quad50"]        = "M45 Quadmount",
	["gred_emp_panpito_m1a1_90"]           = "90 mm M1A1",
	["gred_emp_panpito_pak40_75"]           = "PaK 40",
	["gred_emp_6pdr"]            = "Canon de 57 mm M1", -- le 6-pdr britannique, que l'US Army fabriquait sous ce nom
	-- MAJ kits de l'artillerie (24/10). Désignation d'époque : l'obusier M114
	-- s'appelait « 155 mm Howitzer M1 » jusqu'en 1962.
	["gred_emp_panpito_pak38_50"]           = "PaK 38",
	["gred_emp_panpito_pak43_88"]   = "PaK 43/41",
	["gred_emp_panpito_m5_m1_76"]              = "Canon de 3 pouces M5 (affût M1)",
	["gred_emp_panpito_m5_m6_76"]              = "Canon de 3 pouces M5 (affût M6)", -- le pack ecrit « M5 »
	["gred_emp_panpito_m1_57"]      = "Canon de 57 mm M1",
	["gred_emp_panpito_sfh18_150"]  = "sFH 18",
	["gred_emp_panpito_m1_155"]   = "Obusier de 155 mm M1",
	["gred_emp_panpito_nbw41_150"]     = "Nebelwerfer 41",
}

-- Categorie 5 : les entites additionnelles sans categorie propre. Aujourd'hui les
-- deux DCA LVS et le poste radio ; a renommer si on y ajoute autre chose.
gred.EmplacementTool.OthersCategoryName = "DCA et transmissions"

-- Ordre d'affichage des categories supplementaires (les cinq de base valent 10 a 50).
-- Sans lui, elles suivraient l'ordre alphabetique : les bunkers avant les murs.
gred.EmplacementTool.CategoryOrder = {
	["Fortifications : murs"]    = 60,
	["Fortifications : bunkers"] = 70,
}

-- Catégorie de menu propre à une entité additionnelle, au lieu de « Others ».
-- Format : ["classe"] = "Nom de la catégorie". Deux catégories supplémentaires au
-- plus (le numéro de catégorie voyage sur 3 bits), 31 entrées au plus chacune.
-- Remplie par lbdh_fortifications (hook GredEmplacementTool_ConfigLoaded).
gred.EmplacementTool.AdditionalCategories = {}

-- Délai avant qu'un chantier laissé inachevé disparaisse tout seul, en secondes.
gred.EmplacementTool.DefaultBuildTimeout = 120

-- Réglages de chantier par classe. Tout est optionnel, les absents prennent la
-- valeur par défaut (BuildRate 1, MinBuilders 1, Timeout DefaultBuildTimeout).
--
--   BuildRate   : multiplicateur de vitesse PROPRE à cette entité, appliqué en plus
--                 du gred.EmplacementTool.BuildRate global. 0.5 = deux fois plus long.
--   MinBuilders : nombre de joueurs DIFFÉRENTS devant frapper le chantier pour qu'il
--                 puisse dépasser 99 %. Un seul constructeur plafonne à 99 %.
--   Timeout     : durée de vie du chantier inachevé, en secondes.
--   Slot        : emplacement PROPRE à cette entité. Sans Slot, tout partage le même
--                 emplacement : un joueur n'a qu'une pièce, en poser une autre retire
--                 la précédente. Avec Slot = "radio", le joueur garde en plus UNE
--                 pièce de ce slot, remplacée seulement par une autre du même slot.
--                 Mort (30 s), changement de job et déconnexion nettoient tous les slots.
--                 Slot = false : pièce LIBRE, sans limite par joueur ; elle survit à la
--                 mort du poseur et part à sa déconnexion ou à son changement de job.
--                 Le plafond éventuel passe par le hook GredEmplacementTool_CanBuild.
--   GroundOffset: pose l'ORIGINE du modèle à cette hauteur au-dessus du point visé,
--                 au lieu de relever le modèle de toute sa partie sous l'origine.
--                 Pour les pièces dessinées avec une partie enterrée.
--   KeepFrozen  : la pièce reste figée ; le menu « Modifier » n'offre plus « Libérer ».
--
-- Repère de calibrage : pour ces entités-là, l'incrément par coup vaut
-- random(10.1,20.1) * 25 / (|Mins| + |Maxs|) du modèle. Mesuré sur les .mdl, à
-- BuildRate 1.0 : Bofors ~1.3 %/coup (~78 coups), Flak 18 ~1.0 %/coup
-- (~102 coups — son modèle est le plus gros des deux, d'où l'incrément plus
-- faible). Le 27/10, retour de 0.5 à 1.0 (construction deux fois plus rapide
-- pour les pionniers et artilleurs) : ~78 coups pour le Bofors et ~102 pour la
-- Flak 18, soit grossièrement 1 min 15 et 1 min 45 à une seule pelle.
--
-- MinBuilders n'est plus posé sur les DCA : elles se montent à un. Le Timeout
-- passe en conséquence de 240 s à 420 s — les 240 s étaient dimensionnées pour
-- deux constructeurs, et un joueur seul aurait couru après le délai de
-- disparition du chantier au lieu de le construire.
gred.EmplacementTool.BuildSettings = {
	["lvs_trailer_bofors_l60"] = {
		BuildRate = 1.0,
		Timeout   = 420,
	},
	["lvs_trailer_flak_18_88mm"] = {
		BuildRate = 1.0,
		Timeout   = 420,
	},
	["gred_emp_panpito_flakvierling38_20"] = {
		BuildRate = 1.0,
		Timeout   = 420,
	},
	["gred_emp_panpito_flak37_37"] = {
		BuildRate = 1.0,
		Timeout   = 420,
	},
	["gred_emp_panpito_m45_quad50"] = {
		BuildRate = 1.0,
		Timeout   = 420,
	},
	["gred_emp_panpito_m1a1_90"] = {
		BuildRate = 1.0,
		Timeout   = 420,
	},
	-- Poste radio : petit modèle, ~7.8 %/coup à BuildRate 1, soit ~13 coups de
	-- pelle. Timeout par défaut (120 s), largement assez à un seul.
	["ww2_radio_fixe"] = {
		Slot = "radio",
	},
}

-- Les tables ci-dessus viennent d'etre recreees : un addon qui y ajoute ses
-- entrees (lbdh_fortifications) doit les reinjecter, sinon un rechargement a chaud
-- de ce fichier les effacerait jusqu'au prochain redemarrage.
hook.Run("GredEmplacementTool_ConfigLoaded")

