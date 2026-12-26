-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/sh_profils.lua
-- LBDH Canons : effets et sons de tir des pièces Gredwitch (PROTOTYPE des ébauches, 25/10/2026).
--
-- Données seules : familles, variantes d'intensité, profils par classe. Aucun hook ici ;
-- l'installation de la surcharge est dans sh_patch.lua. Ce fichier est chargé tel quel
-- par le banc LuaJIT (canons-effets-sons/scripts/banc_canons_fx.py) : n'y appeler que du
-- Lua pur (pas de Vector, pas de fonctions GMod).
--
-- Sons du lot 1 : uniquement des fichiers DÉJÀ montés (Gredwitch's Base 1131455085,
-- MS1 3751994347, Emplacement Pack 3774949645, LVS 2912816023, Flak 18 LVS 3530465390).
-- Les champs « lot2 » préparent les fichiers propres sound/lbdh_canons/... : ils ne sont
-- joués que s'ils existent chez le joueur (file.Exists), sinon repli sur le lot 1.

LBDH_CANONS = LBDH_CANONS or {}
local C = LBDH_CANONS

C.VERSION = "2026-10-25 prototype 2"
C.NIVEAU_SON_TIR = 0                 -- portée moteur des sons de tir : 0 = pas d'atténuation moteur (cl_tir dose la distance)
C.VOLUME_TIR = 0.8                   -- 29/10, « réduis un tout petit peu le son de tir des canons » : ~ −2 dB sur tous les tirs (cl_tir)
C.VITESSE_SON = 18005.25            -- u/s : 343 m/s avec 1 u = 1,905 cm (comme Gredwitch)

-- Paliers de distance des effets (u, mesurés depuis EyePos)
C.PALIERS = {
	complet  = 4000,    -- en dessous : tout
	allege   = 15000,   -- jusqu'ici : sans onde, frein 2x3, sol 8+3, fumée x0,5
	lointain = 40000,   -- jusqu'ici : lueur et 3 fumées ; au-delà : lueur seule
	derriere = 2000,    -- derrière la caméra et plus loin que ça : aucun visuel (le son reste)
}
C.PLAFOND_LONGUES     = 400   -- particules Lua de plus de 2 s vivantes, toutes pièces confondues
C.PLAFOND_SONS_LOIN   = 6     -- couches lointaines (retardées) lancées par tranche de...
C.FENETRE_SONS_LOIN   = 0.5   -- ... 0,5 s
C.VENT                = { 26, 10, 0 }   -- dérive fixe des fumées (u/s), x y z

-- Familles d'effet : numéro transmis à l'effet Lua par EffectData:SetColor
-- (la DCA Gredwitch a été retirée du serveur le 25/10 : plus de famille DCA ici)
C.EFFET = { at = 1, obusier = 2, mortier = 3, lance_roquettes = 5 }

-- Jeux de rechargement par étapes (ouverture + éjection / obus + refouloir / fermeture).
-- La ligne de temps reste celle de PlayAnim (Gredwitch) : seuls les fichiers changent.
C.Recharges = {
	at_leger = {
		ouverture = "gred_emp/common/reloadsmall_1.wav",
		obus      = "gred_emp/common/reloadsmall_shell.wav",
		fermeture = "gred_emp/common/reloadsmall_2.wav",
		niveau    = 75,
	},
	at_moyen = {
		ouverture = "lvs/vehicles/pak40/cannon_unload.wav",
		obus      = "gred_emp/common/reloadmedium_shell.wav",
		fermeture = "lvs/vehicles/pak40/cannon_reload.wav",
		niveau    = 80,
	},
	at_lourd = {
		ouverture = "gred_emp/common/reloadbig_1.wav",
		obus      = "neti/general/reloadbig_2_shell.wav",
		fermeture = "gred_emp/common/reloadbig_2.wav",
		niveau    = 80,
	},
	obusier = {
		ouverture = "gred_emp/common/reloadbig_1.wav",
		obus      = "gred_emp/common/reloadbig_2_shell.wav",
		fermeture = "gred_emp/common/reloadbig_2.wav",
		niveau    = 85,
	},
}

-- Familles : réglages communs, recopiés dans chaque profil s'il ne les redéfinit pas.
-- D1/D2 : début et fin du fondu proche -> lointain (lot 2) et seuil de l'écho (lot 1).
C.Familles = {
	at_leger        = { type = "Cannon", effet = "at",              D1 = 1500, D2 = 4500, recharge = "at_leger" },
	at_moyen        = { type = "Cannon", effet = "at",              D1 = 2000, D2 = 6000, recharge = "at_moyen" },
	at_lourd        = { type = "Cannon", effet = "at",              D1 = 2000, D2 = 6000, recharge = "at_lourd" },
	obusier         = { type = "Cannon", effet = "obusier",         D1 = 2500, D2 = 8000, recharge = "obusier", fumee_longue = true },
	mortier         = { type = "Mortar", effet = "mortier",         D1 = 1200, D2 = 3500 },
	lance_roquettes = { type = "Cannon", effet = "lance_roquettes", D1 = 2000, D2 = 6000, reseau = false, fumee_longue = true },
}

-- Recul et tremblement au tir, par famille (cl_recul.lua ; sa demande du 25/10 : « que ça tremble,
-- du recul en fonction du canon »). Unités Source (1 u = 1,905 cm), durées en secondes.
--   roule / roule_retour : 27/10 (« pas de recul du canon avec les roues qui devraient bouger en arrière ») : la pièce
--                       entière roule en arrière de tant d'unités en ~0,15 s, roues qui tournent, puis les servants
--                       la ramènent en `roule_retour` s (roues en sens inverse)
--   recul / duree     : à-coup en plus du roulage (rebond de l'affût), revient en `duree`
--   saut / duree_saut : elle se soulève (antichars) ; négatif = la plaque du mortier s'enfonce
--   vibre             : le tube vibre (u), quelques dixièmes de seconde
--   secousse / rayon / freq : tremblement de la vue des joueurs proches (util.ScreenShake, max 16)
--   tireur            : coup de recul dans la vue de visée du servant (degrés) ; tireur_secousse :
--                       tremblement de sa vue en plus
-- Multiplié par `recul_k` du profil (calibre) et par `recul` de la variante.
C.Reculs = {
	-- 26/10 : son retour « aucun recul » : pièce entière ×2,3 à ×2,7, saut ×1,5, coup du servant ×1,5, plus long
	-- 27/10 : roulage en arrière (roule, en u avant recul_k et la variante : PaK 40 ≈ 20 u × 1,4 = 53 cm), retour 1,6-2,4 s
	at_leger        = { roule = 13, roule_retour = 1.5, recul = 5, saut = 2.5,  duree_saut = 0.22, duree = 0.6, vibre = 0.8, secousse = 9,  rayon = 1100, freq = 45, tireur = 5.5,  tireur_secousse = 8 },
	at_moyen        = { roule = 20, roule_retour = 1.8, recul = 7, saut = 3.3,  duree_saut = 0.25, duree = 0.7, vibre = 1.0, secousse = 12, rayon = 1500, freq = 40, tireur = 7.5,  tireur_secousse = 11 },
	at_lourd        = { roule = 24, roule_retour = 2.1, recul = 9, saut = 4.5,  duree_saut = 0.28, duree = 0.8, vibre = 1.3, secousse = 15, rayon = 2000, freq = 35, tireur = 10.0, tireur_secousse = 13 },
	obusier         = { roule = 11, roule_retour = 2.2, recul = 5, saut = 2.0,  duree_saut = 0.25, duree = 0.9, vibre = 1.2, secousse = 14, rayon = 2400, freq = 25, tireur = 6.5,  tireur_secousse = 12 },
	mortier         = { roule = 0,  roule_retour = 1.0, recul = 0, saut = -2.5, duree_saut = 0.15, duree = 0.5, vibre = 0.5, secousse = 7,  rayon = 900,  freq = 40, tireur = 3.0,  tireur_secousse = 6 },
	lance_roquettes = { roule = 3,  roule_retour = 1.2, recul = 2, saut = 1.0,  duree_saut = 0.18, duree = 0.6, vibre = 0.9, secousse = 8,  rayon = 1300, freq = 30, tireur = 3.5,  tireur_secousse = 7 },
}
C.CHAMPS_RECUL = { "roule", "roule_retour", "recul", "saut", "duree_saut", "duree", "vibre", "secousse", "rayon", "freq", "tireur", "tireur_secousse" }

-- Variantes d'intensité visuelle (lbdh_canons_intensite A / B / C ; C par défaut depuis le 26/10), montrées côte à côte
-- à la séance de captures. Les sons sont les mêmes pour les trois.
--   A : sobre, d'après les photos d'époque (Bundesarchiv 183-J16445, 101I-031-2415-15,
--       SC 364307, NAC 2-2196...) : de jour presque pas de flamme, mais un nuage gris-blanc
--       DENSE au ras du sol qui enveloppe la pièce. Pas de PCF Gredwitch au départ.
--   B : appuyée : la PCF Gredwitch d'aujourd'hui + les couches Lua (flamme visible, onde).
--   C : spectaculaire : tout plus grand, boule de feu, étincelles, braises, fumée du tube.
C.Variantes = {
	A = {
		index = 1, cle = "A", nom = "A - sobre (photos d'epoque)",
		pcf_gredwitch = false, fumee_sol_gredwitch = false, pcf_extra = false,
		flamme = 0.7, flamme_jour = 0.15, flamme_nuit = 1.0, flamme_vie = 0.8, boule_feu = 0,
		lumiere = 0.25, lumiere_nuit = 1.3,
		fumee = 1.1, fumee_alpha = 110, fumee_teinte = 228,
		frein = 1.1, flammeches = 0,
		sol = 1.3, sol_alpha = 150, lents = 1.6, lents_vie = 1.5, lents_alpha = 95,
		onde = 0, etincelles = 0, braises = 0, debris = 0.5,
		culasse = 1.0, recul = 1.0,
	},
	B = {
		index = 2, cle = "B", nom = "B - appuyee (Gredwitch + couches LBDH)",
		pcf_gredwitch = true, fumee_sol_gredwitch = true, pcf_extra = false,
		flamme = 1.0, flamme_jour = 1.0, flamme_nuit = 1.0, flamme_vie = 1.0, boule_feu = 0,
		lumiere = 1.0, lumiere_nuit = 1.2,
		fumee = 1.0, fumee_alpha = 80, fumee_teinte = 200,
		frein = 1.0, flammeches = 3,
		sol = 1.0, sol_alpha = 130, lents = 1.0, lents_vie = 1.0, lents_alpha = 80,
		onde = 1.0, etincelles = 0.5, braises = 0, debris = 0.7,
		culasse = 1.0, recul = 1.15,
	},
	C = {
		index = 3, cle = "C", nom = "C - spectaculaire",
		pcf_gredwitch = true, fumee_sol_gredwitch = true, pcf_extra = true,
		flamme = 1.6, flamme_jour = 1.0, flamme_nuit = 1.0, flamme_vie = 1.4, boule_feu = 1,
		lumiere = 1.8, lumiere_nuit = 2.0,
		fumee = 1.6, fumee_alpha = 95, fumee_teinte = 190,
		frein = 1.5, flammeches = 5,
		sol = 1.7, sol_alpha = 165, lents = 1.6, lents_vie = 1.3, lents_alpha = 100,
		onde = 1.4, etincelles = 1.0, braises = 1.0, debris = 1.2,
		culasse = 1.5, recul = 1.4,
	},
}
C.VariantesParIndex = { C.Variantes.A, C.Variantes.B, C.Variantes.C }
C.CHAMPS_VARIANTE = {
	"index", "cle", "nom", "pcf_gredwitch", "fumee_sol_gredwitch", "pcf_extra",
	"flamme", "flamme_jour", "flamme_nuit", "flamme_vie", "boule_feu", "lumiere", "lumiere_nuit",
	"fumee", "fumee_alpha", "fumee_teinte", "frein", "flammeches", "sol", "sol_alpha",
	"lents", "lents_vie", "lents_alpha", "onde", "etincelles", "braises", "debris",
	"culasse", "recul",
}

-- Systèmes PCF utilisés par les couches LBDH (en plus des MuzzleEffect Gredwitch).
-- Tous chargés par gred.Precache (game.AddParticles des PCF de 1131455085) ; ceux qui
-- n'y sont pas précachés le sont par LBDH au premier tir.
C.PCF_UTILISES = {
	"weapon_muzzle_smoke",          -- variante C : filet de fumée qui suit le tube
	"gred_40mm_smoke_ground",       -- variante C : nappe basse après un tir d'obusier
	"doi_impact_dirt_dust_b",       -- variante C : terre soulevée sur sol meuble
	"gred_mortar_explosion_smoke_ground", -- fumée au sol Gredwitch (variantes B et C)
}
C.PCF_A_PRECACHER = { "weapon_muzzle_smoke", "gred_40mm_smoke_ground", "doi_impact_dirt_dust_b" }

-- Matériaux des émetteurs Lua : UnlitGeneric ou Refract du jeu de base, JAMAIS de SpriteCard.
-- (le banc vérifie leur présence et leur shader dans les VPK, et que les effets n'en citent pas d'autres)
C.MATERIAUX = {
	"effects/muzzleflash1", "effects/muzzleflash2", "effects/muzzleflash3", "effects/muzzleflash4",
	"effects/fire_cloud1", "effects/fire_cloud2",
	"effects/fire_embers1", "effects/fire_embers2", "effects/fire_embers3",
	"effects/yellowflare",
	"sprites/flamelet1", "sprites/flamelet2", "sprites/flamelet3", "sprites/flamelet4", "sprites/flamelet5",
	"sprites/light_glow02_add", "sprites/redglow1",
	"particle/warp1_warp",
	"particle/particle_debris_01", "particle/particle_debris_02",
	"particle/smokesprites_0001", "particle/smokesprites_0002", "particle/smokesprites_0003",
	"particle/smokesprites_0004", "particle/smokesprites_0005", "particle/smokesprites_0006",
	"particle/smokesprites_0007", "particle/smokesprites_0008", "particle/smokesprites_0009",
	"particle/smokesprites_0010", "particle/smokesprites_0011", "particle/smokesprites_0012",
	"particle/smokesprites_0013", "particle/smokesprites_0014", "particle/smokesprites_0015",
	"particle/smokesprites_0016",
}

-- Queues d'écho du lot 2, choisies par carte (motif dans game.GetMap()) puis par les traces.
C.QueueCartes = {
	{ motif = "coutances", type = "village" },
	{ motif = "cavigny",   type = "bocage" },
}

-- Pièces des kits volontairement laissées à Gredwitch (MG d'infanterie) : le banc les accepte sans profil.
-- La DCA des kits est LVS (Flak 18, Bofors L60) : elle garde ses propres effets.
C.HorsChamp = {
	gred_emp_mg42 = "MG d'infanterie : sons et effets Gredwitch inchangés",
	gred_emp_mg42_alt = "MG d'infanterie : sons et effets Gredwitch inchangés",
	gred_emp_bar = "MG d'infanterie : sons et effets Gredwitch inchangés",
	gred_emp_m2 = "MG d'infanterie : sons et effets Gredwitch inchangés",
}

local function serie(motif, n)
	local t = {}
	for i = 1, n do t[i] = string.format(motif, i) end
	return t
end
C.Serie = serie

-- Profils par classe ------------------------------------------------------------------
-- sons.tir         : variantes '^' stéréo à variante de distance (gauche proche, droite lointain)
-- sons.niveau      : niveau sonore de sound.Play (140 = audible sur toute la carte, comme aujourd'hui)
-- sons.tir_loin    : couche lointaine ajoutée en fondu au-delà de D1 (mortiers : même fichier, grave)
-- sons.garder_gredwitch : on ne touche pas au son de tir de Gredwitch
-- cle_sons         : préfixe des fichiers du lot 2 (sound/lbdh_canons/tir/<cle>_proche_0N.wav...)
-- pcf_bouche       : PCF de bouche des variantes B et C (nil = MuzzleEffect de la classe, false = aucune)
-- Départ des lance-roquettes (son retour du 16/12, « son bizarre quand on tire ») : en tir indirect, Gredwitch fait
-- naître la roquette au-dessus de la cible (gred_emp_base, IsRocketLauncher) ; son départ (Nebelwerfer_Fire) n'était
-- donc jamais joué à la pièce et l'on n'entendait que le ShootSound « empty.wav ». On joue ici le hurlement d'origine.
local function nebelDepart() return { tir = { "gunsounds/nebelwerfer_rocket.wav" }, niveau = 140, vol = 1.0 } end
C.Profils = {
	-- Pièces Panpito (forge-simfphys, série du 25/10) : profils générés par
	-- forge-simfphys/sources_jeux/panpito/integration_panpito.py ; les sons sont ceux du lot 1 par calibre, les
	-- candidats du 1er tour (son choix) arrivent par les fichiers lot 2 (sound/lbdh_canons/tir/...).
	gred_emp_panpito_pak36_37 = {
		nom = "3,7 cm PaK 36", recul_k = 0.8, famille = "at_leger", calibre = 37, echelle = 0.53,
		frein = false, poussiere = 1.11, cle_sons = "pak36_37",
		sons = { tir = serie("^cannon/cannon_50mm_kwk_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_pakt_47 = {
		nom = "4,7 cm PaK(t)", recul_k = 0.85, famille = "at_leger", calibre = 47, echelle = 0.62,
		frein = false, poussiere = 1.19, cle_sons = "pakt_47",
		sons = { tir = serie("^cannon/cannon_50mm_kwk_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_pak38_50 = {
		nom = "PaK 38", recul_k = 0.87, famille = "at_leger", calibre = 50, echelle = 0.65,
		frein = true, poussiere = 1.22, cle_sons = "pak38_50",
		sons = { tir = serie("^cannon/cannon_50mm_kwk_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_pak40_75 = {
		nom = "PaK 40", recul_k = 1.0, famille = "at_moyen", calibre = 75, echelle = 0.88,
		frein = true, poussiere = 1.43, cle_sons = "pak40_75",
		sons = { tir = serie("^cannon/cannon_75mm_kwk42_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_pak9738_75 = {
		nom = "7,5 cm PaK 97/38", recul_k = 1.0, famille = "at_moyen", calibre = 75, echelle = 0.88,
		frein = true, poussiere = 1.43, cle_sons = "pak9738_75",
		sons = { tir = serie("^cannon/cannon_75mm_kwk42_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_pak43_88 = {
		nom = "PaK 43/41", recul_k = 1.07, famille = "at_lourd", calibre = 88, echelle = 1.0,
		frein = true, poussiere = 1.53, cle_sons = "pak43_88",
		sons = { tir = serie("^cannon/cannon_88mm_kwk36_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m1a1_90 = {
		nom = "90 mm Gun M1A1", recul_k = 1.07, famille = "at_lourd", calibre = 90, echelle = 1.0,
		frein = false, poussiere = 1.53, roule = 0, cle_sons = "pak43_88",
		sons = { tir = serie("^cannon/cannon_88mm_kwk36_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_lefh18_105 = {
		nom = "LeFH18", recul_k = 1.0, famille = "obusier", calibre = 105, echelle = 1.15,
		frein = false, poussiere = 1.68, cle_sons = "lefh18_105",
		sons = { tir = serie("^cannon/cannon_105mm_m4_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_lefh18_40_105 = {
		nom = "LeFH18", recul_k = 1.0, famille = "obusier", calibre = 105, echelle = 1.15,
		frein = true, poussiere = 1.68, cle_sons = "lefh18_40_105",
		sons = { tir = serie("^cannon/cannon_105mm_m4_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_sk18_105 = {
		nom = "10 cm sK 18", recul_k = 1.0, famille = "obusier", calibre = 105, echelle = 1.15,
		frein = false, poussiere = 1.68, cle_sons = "sk18_105",
		sons = { tir = serie("^cannon/cannon_105mm_m4_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_sfh18_150 = {
		nom = "sFH 18", recul_k = 1.43, famille = "obusier", calibre = 150, echelle = 1.64,
		frein = false, poussiere = 1.1, cle_sons = "sfh18_150",
		sons = { tir = { "^gred_emp/common/152mm.wav" }, niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_sig33_150 = {
		nom = "15 cm sIG 33", recul_k = 1.43, famille = "obusier", calibre = 150, echelle = 1.64,
		frein = false, poussiere = 1.1, cle_sons = "sig33_150",
		sons = { tir = { "^gred_emp/common/152mm.wav" }, niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_grw34_81 = {
		nom = "Granatfwerfer 34", recul_k = 1.0, famille = "mortier", calibre = 81, echelle = 0.5,
		frein = false, poussiere = 0.8, cle_sons = "grw34_81", pcf_bouche = false,
		sons = { tir = { "gred_emp/common/mortar_fire.wav" }, niveau = 110, vol = 1.0,
			tir_loin = { fichier = "gred_emp/common/mortar_fire.wav", pitch = 80, vol = 0.5 } },
	},
	gred_emp_panpito_nbw35_100 = {
		nom = "10 cm NbW 35", recul_k = 1.3, famille = "mortier", calibre = 105, echelle = 0.65,
		frein = false, poussiere = 0.8, cle_sons = "nbw35_100", pcf_bouche = false,
		sons = { tir = { "gred_emp/common/mortar_fire.wav" }, niveau = 110, vol = 1.0,
			tir_loin = { fichier = "gred_emp/common/mortar_fire.wav", pitch = 80, vol = 0.5 } },
	},
	gred_emp_panpito_grw42_120 = {
		nom = "12 cm GrW 42", recul_k = 1.48, famille = "mortier", calibre = 120, echelle = 0.74,
		frein = false, poussiere = 0.8, cle_sons = "grw42_120", pcf_bouche = false,
		sons = { tir = { "gred_emp/common/mortar_fire.wav" }, niveau = 110, vol = 1.0,
			tir_loin = { fichier = "gred_emp/common/mortar_fire.wav", pitch = 80, vol = 0.5 } },
	},
	gred_emp_panpito_nbw41_150 = {
		nom = "Nebelwerfer", recul_k = 1.0, famille = "lance_roquettes", calibre = 150, echelle = 1.0,
		frein = false, poussiere = 1.2, cle_sons = "nebelwerfer",
		sons = nebelDepart(),   -- 16/12 : en tir indirect la roquette naît au-dessus de la cible, le départ ne jouait qu'un clic
	},
	gred_emp_panpito_nbw42_210 = {
		nom = "21 cm Nebelwerfer 42", recul_k = 1.4, famille = "lance_roquettes", calibre = 210, echelle = 1.4,
		frein = false, poussiere = 1.2, cle_sons = "nebelwerfer",
		sons = nebelDepart(),   -- 16/12 : en tir indirect la roquette naît au-dessus de la cible, le départ ne jouait qu'un clic
	},
	gred_emp_panpito_nbw42_300 = {
		nom = "30 cm Nebelwerfer 42", recul_k = 2.0, famille = "lance_roquettes", calibre = 300, echelle = 1.6,
		frein = false, poussiere = 1.2, cle_sons = "nebelwerfer",
		sons = nebelDepart(),   -- 16/12 : en tir indirect la roquette naît au-dessus de la cible, le départ ne jouait qu'un clic
	},
	gred_emp_panpito_m3_37 = {
		nom = "37 mm Gun M3", recul_k = 0.8, famille = "at_leger", calibre = 37, echelle = 0.53,
		frein = false, poussiere = 1.11, cle_sons = "m3_37",
		sons = { tir = serie("^cannon/cannon_50mm_kwk_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m1_57 = {
		nom = "6pdr", recul_k = 0.9, famille = "at_leger", calibre = 57, echelle = 0.71,
		frein = false, poussiere = 1.27, cle_sons = "m1_57",
		sons = { tir = serie("^cannon/cannon_57mm_qf6_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m5_m1_76 = {
		nom = "M5", recul_k = 1.01, famille = "at_moyen", calibre = 76, echelle = 0.89,
		frein = false, poussiere = 1.43, cle_sons = "m5_m1_76",
		sons = { tir = serie("^cannon/cannon_75mm_kwk42_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m5_m6_76 = {
		nom = "M5", recul_k = 1.01, famille = "at_moyen", calibre = 76, echelle = 0.89,
		frein = false, poussiere = 1.43, cle_sons = "m5_m6_76",
		sons = { tir = serie("^cannon/cannon_75mm_kwk42_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m1897_75 = {
		nom = "75 mm M1897A4", recul_k = 0.71, famille = "obusier", calibre = 75, echelle = 0.82,
		frein = false, poussiere = 1.43, cle_sons = "m1897_75",
		sons = { tir = serie("^cannon/cannon_75mm_kwk42_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m3a3_75 = {
		nom = "75 mm Howitzer M3A3", recul_k = 0.71, famille = "obusier", calibre = 75, echelle = 0.82,
		frein = false, poussiere = 1.43, cle_sons = "m3a3_75",
		sons = { tir = serie("^cannon/cannon_75mm_kwk42_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m2a1_105 = {
		nom = "M2A1", recul_k = 1.0, famille = "obusier", calibre = 105, echelle = 1.15,
		frein = false, poussiere = 1.68, cle_sons = "m2a1_105",
		sons = { tir = serie("^cannon/cannon_105mm_m4_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m3_105 = {
		nom = "M2A1", recul_k = 1.0, famille = "obusier", calibre = 105, echelle = 1.15,
		frein = false, poussiere = 1.68, cle_sons = "m3_105",
		sons = { tir = serie("^cannon/cannon_105mm_m4_shot_0%d.ogg", 3), niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m1_114 = {
		nom = "4,5-inch Gun M1", recul_k = 1.1, famille = "obusier", calibre = 115, echelle = 1.26,
		frein = false, poussiere = 1.1, cle_sons = "m1_114",
		sons = { tir = { "^gred_emp/common/155mm.wav" }, niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m1_155 = {
		nom = "M1 155", recul_k = 1.48, famille = "obusier", calibre = 155, echelle = 1.7,
		frein = false, poussiere = 1.1, cle_sons = "m1_155",
		sons = { tir = { "^gred_emp/common/155mm.wav" }, niveau = 140, vol = 1.0 },
	},
	-- 10/11 : Long Tom forge en service (le Panpito est retire) ; sons inchanges
	gred_emp_lbdh_long_tom_155 = {
		nom = "Long Tom", recul_k = 1.48, famille = "obusier", calibre = 155, echelle = 1.7,
		frein = false, poussiere = 1.1, cle_sons = "longtom_155",
		sons = { tir = { "^gred_emp/common/155mm.wav" }, niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_gpf_us_155 = {
		nom = "GPF", recul_k = 1.48, famille = "obusier", calibre = 155, echelle = 1.7,
		frein = false, poussiere = 1.1, cle_sons = "gpf_us_155",
		sons = { tir = { "^gred_emp/common/155mm.wav" }, niveau = 140, vol = 1.0 },
	},
	gred_emp_panpito_m2_60 = {
		nom = "60 mm Mortar M2", recul_k = 0.74, famille = "mortier", calibre = 60, echelle = 0.37,
		frein = false, poussiere = 0.8, cle_sons = "m2_60", pcf_bouche = false,
		sons = { tir = { "gred_emp/common/mortar_fire.wav" }, niveau = 110, vol = 1.0,
			tir_loin = { fichier = "gred_emp/common/mortar_fire.wav", pitch = 80, vol = 0.5 } },
	},
	gred_emp_panpito_m1_81 = {
		nom = "M1 Mortar", recul_k = 1.0, famille = "mortier", calibre = 81, echelle = 0.5,
		frein = false, poussiere = 0.8, cle_sons = "m1_81", pcf_bouche = false,
		sons = { tir = { "gred_emp/common/mortar_fire.wav" }, niveau = 110, vol = 1.0,
			tir_loin = { fichier = "gred_emp/common/mortar_fire.wav", pitch = 80, vol = 0.5 } },
	},
	gred_emp_panpito_m2_107 = {
		nom = "4,2-inch Mortar M2", recul_k = 1.32, famille = "mortier", calibre = 107, echelle = 0.66,
		frein = false, poussiere = 0.8, cle_sons = "m2_107", pcf_bouche = false,
		sons = { tir = { "gred_emp/common/mortar_fire.wav" }, niveau = 110, vol = 1.0,
			tir_loin = { fichier = "gred_emp/common/mortar_fire.wav", pitch = 80, vol = 0.5 } },
	},
	gred_emp_panpito_rocketproj_50 = {
		nom = "Projecteur de roquettes", recul_k = 0.33, famille = "lance_roquettes", calibre = 50, echelle = 0.33,
		frein = false, poussiere = 1.2, cle_sons = "nebelwerfer",
		sons = nebelDepart(),   -- 16/12 : en tir indirect la roquette naît au-dessus de la cible, le départ ne jouait qu'un clic
	},
}

-- Signatures de tir par pièce (26/10, sa demande « des effets personnalisés en fonction des canons »).
-- Ajoutées par-dessus l'effet de famille (effects/lbdh_canon_tir) ; tous les champs sont facultatifs :
--   multiplicateurs : fumee (fumée de bouche), souffle_sol (anneau au sol), frein (jets du frein), eclair (lueur),
--                     onde (distorsion), debris (terre projetée)
--   ajouts (nombres de particules, palier complet ; moitié en allégé) :
--     langue / langue_l   longue langue de flamme fine dans l'axe (longueur relative)
--     anneau_bouche       anneau de fumée qui s'ouvre devant la bouche
--     boule / boule_t     boules de feu (même hors variante C) et leur taille relative
--     colonne             fumée lourde qui monte et traîne au-dessus de la pièce
--     voile               rideau de poussière DEVANT la pièce, qui la masque (défaut connu de la PaK 43 et des lourds)
--     poussiere_frein     poussière soulevée au sol sous les jets du frein de bouche
--     anneau_plaque       anneau de poussière ras du sol autour de la plaque (mortiers)
--     arriere_feu / arriere_poussiere / arriere_dist   souffle arrière d'un canon sans recul (u derrière la bouche)
--     etincelles          étincelles en plus ; blanc = éclair blanc bleuté (canon conique)
C.Signatures = {
	fouet = {   -- petits antichars : claquement sec, langue fine et longue, petit anneau blanc, peu de poussière
		fumee = 0.8, souffle_sol = 0.8, eclair = 1.3, langue = 8, langue_l = 2.2, anneau_bouche = 14, etincelles = 6,
	},
	conique = { -- sPzB 41 (tube conique 28/20 mm) : éclair très blanc, gerbe d'étincelles, presque pas de fumée
		fumee = 0.6, souffle_sol = 0.7, eclair = 1.8, blanc = true, langue = 6, langue_l = 1.6, anneau_bouche = 10, etincelles = 16,
	},
	antichar = { -- 75-76 mm : anneau de fumée, poussière soulevée par le frein
		fumee = 1.0, souffle_sol = 1.3, frein = 1.4, langue = 6, langue_l = 1.6, anneau_bouche = 18, poussiere_frein = 6, debris = 1.2,
	},
	voile = {   -- 88 mm et plus : rideau de poussière qui cache la pièce plusieurs secondes
		fumee = 1.1, souffle_sol = 1.6, frein = 1.6, onde = 1.3, debris = 1.5,
		langue = 6, langue_l = 1.8, anneau_bouche = 20, poussiere_frein = 8, voile = 10,
	},
	obusier = { -- 75-105 mm : boule orange, anneau de fumée, fumée qui monte et traîne
		fumee = 1.2, souffle_sol = 1.2, boule = 3, boule_t = 1.0, anneau_bouche = 22, colonne = 8,
	},
	lourd = {   -- 150-210 mm : grosse boule de feu, colonne de fumée, souffle tout autour, rideau de poussière
		fumee = 1.4, souffle_sol = 1.8, eclair = 1.4, onde = 1.5, debris = 2.0,
		boule = 5, boule_t = 1.5, anneau_bouche = 26, colonne = 14, voile = 8,
	},
	sans_recul = { -- LG 40 : jet de feu et de poussière vers l'arrière, qui trahit la position
		fumee = 1.0, souffle_sol = 1.0, boule = 2, boule_t = 0.8, langue = 4, anneau_bouche = 12,
		arriere_feu = 10, arriere_poussiere = 14, arriere_dist = 45,
	},
	mortier = { -- bouffée vers le haut, anneau de poussière autour de la plaque
		fumee = 1.2, eclair = 0.8, anneau_plaque = 14, colonne = 4,
	},
}
-- index transmis à l'effet par EffectData:SetHitBox (0 = aucune signature)
C.SIGNATURES = { "fouet", "conique", "antichar", "voile", "obusier", "lourd", "sans_recul", "mortier" }
C.SIGNATURE_INDEX = {}
for i, nom in ipairs(C.SIGNATURES) do C.SIGNATURE_INDEX[nom] = i end
C.SignaturesParIndex = {}
for i, nom in ipairs(C.SIGNATURES) do C.SignaturesParIndex[i] = C.Signatures[nom] end
-- exceptions par classe ; les autres suivent la famille et le calibre (C.SignatureDefaut)
C.SignatureClasses = {
}
function C.SignatureDefaut(p)
	local cal = p.calibre or 75
	if p.famille == "at_leger" then return "fouet" end
	if p.famille == "at_moyen" then return "antichar" end
	if p.famille == "at_lourd" then return "voile" end
	if p.famille == "obusier" then return cal >= 130 and "lourd" or "obusier" end
	if p.famille == "mortier" then return "mortier" end
	return nil   -- lance-roquettes : le départ est porté par la roquette
end

-- Sons d'explosion des obus explosifs Gredwitch (base_shell, ShellType « HE ») : les trois fichiers que la base envoie
-- à gred.CreateSound (proche / moyen / lointain), remplacés à la création de l'obus par sv_impacts.lua.
-- 26/10, son choix : « War Thunder, frappe d'artillerie » (v3) pour 75 à 105 mm ; mortiers compris (60 à 120 mm).
-- 27/10 (« un son aléatoire parmi plusieurs lors de l'explosion ») : cinq prises par jeu, tirées au hasard à chaque obus
-- (War Thunder + Enlisted ; 28/10 : 12 et 7 prises, les cinq premières se ressemblaient trop) ; au-delà de 130 mm, explosions lourdes (War Thunder « explosion lourde », Enlisted « gros obus »).
C.Impacts = {
	obus = {
		jeu = "obus", calibre_min = 50, calibre_max = 130,
		proche = serie("lbdh_canons/impact/obus_proche_%02d.wav", 12),
		moyen  = serie("lbdh_canons/impact/obus_moyen_%02d.wav", 12),
		loin   = serie("lbdh_canons/impact/obus_loin_%02d.wav", 12),
	},
	lourd = {
		jeu = "lourd", calibre_min = 131, calibre_max = 400,
		proche = serie("lbdh_canons/impact/lourd_proche_%02d.wav", 7),
		moyen  = serie("lbdh_canons/impact/lourd_moyen_%02d.wav", 7),
		loin   = serie("lbdh_canons/impact/lourd_loin_%02d.wav", 7),
	},
}

-- Sifflement d'arrivée des obus de mortier (son choix v1 « Enlisted, sifflement d'obus d'artillerie ») : chaque fichier
-- remplace le sifflement Gredwitch de même numéro (gred_emp_base:FireMortar), à la même durée, pour que l'impact tombe
-- toujours à la fin. Joué au niveau ARRIVEE_NIVEAU au lieu de 140 (étouffé par le moteur, voir C.NIVEAU_SON_TIR).
C.Arrivees = {
	["artillery/flyby/artillery_strike_incoming_01.wav"] = "lbdh_canons/arrivee/obus_01.wav",
	["artillery/flyby/artillery_strike_incoming_02.wav"] = "lbdh_canons/arrivee/obus_02.wav",
	["artillery/flyby/artillery_strike_incoming_03.wav"] = "lbdh_canons/arrivee/obus_03.wav",
	["artillery/flyby/artillery_strike_incoming_04.wav"] = "lbdh_canons/arrivee/obus_04.wav",
}
C.ARRIVEE_NIVEAU = 105

-- Mortiers au sol (28/10, « toujours un peu en lévitation, il faut vraiment les mettre au sol ») : la plaque Panpito ne
-- touche le sol que par un bord et les pieds du bipied (dans le modèle du tube) restent 1 à 3,5 u au-dessus ; l'affût d'un
-- mortier gred_emp est en MOVETYPE_FLY, il ne suit pas le terrain. sv_pose.lua mesure le sol sous la plaque et sous les
-- deux pieds à la pose et enfonce la pièce du plus grand écart + MORTIER_ENFONCE (plafond MORTIER_ENFONCE_MAX).
-- Pieds : pointes basses du bipied, repère du tube (relevées dans les SMD de la forge).
C.PiedsMortiers = {
	gred_emp_panpito_grw34_81  = { Vector(40.2, 19.9, -3.2), Vector(40.2, -20.0, -3.2) },
	gred_emp_panpito_grw42_120 = { Vector(59.6, 25.9, -3.6), Vector(59.6, -25.9, -3.6) },
	gred_emp_panpito_nbw35_100 = { Vector(52.2, 22.0, -3.0), Vector(52.2, -22.1, -3.0) },
	gred_emp_panpito_m2_60     = { Vector(18.1, 13.9, -0.9), Vector(18.2, -13.6, -0.9) },
	gred_emp_panpito_m1_81     = { Vector(35.5, 16.2, -3.2), Vector(35.1, -16.2, -3.4) },
	gred_emp_panpito_m2_107    = { Vector(29.7, 8.7, -1.2), Vector(29.7, -8.4, -1.2) },
}
C.MORTIER_ENFONCE = 1.5       -- u : pieds et plaque mordent dans la terre
C.MORTIER_ENFONCE_MAX = 14    -- u : au-delà (trou, rebord), on ne l'enterre pas plus

-- 27/10 (« il faut augmenter le son de l'explosion de l'impact, il est vraiment pas fort ») : Gredwitch jouait l'explosion
-- proche au niveau moteur 112 (étouffée dès quelques dizaines de mètres, cf. C.NIVEAU_SON_TIR). sv_impacts.lua lui donne
-- désormais un fichier muet par jeu ; cl_impacts.lua reconnaît ce fichier (hook GredExplosion) et joue la vraie prise au
-- niveau 0, avec sa propre loi de distance (C.IMPACT_DIST).
C.ImpactsMuets = {
	obus  = "lbdh_canons/impact/muet_obus.wav",
	lourd = "lbdh_canons/impact/muet_lourd.wav",
}
C.IMPACT_DIST = { proche = 3000, moyen = 10000, ref = 3000, plancher = 0.22, coupe = 160000 }   -- coupe : ~3 km

-- Vol de l'obus (27/10, « quand je tire, il doit y avoir du son dans les airs avant que ça explose et retombe ») :
-- départ = souffle qui s'éloigne, entendu près de la pièce au tir (cl_tir.lua) ; arrivée = sifflement qui finit à l'impact,
-- entendu près du point de chute des obus de canon (cl_impacts.lua ; les mortiers gardent le leur, C.Arrivees).
C.Vol = {
	departs = {
		leger = serie("lbdh_canons/vol/depart_leger_0%d.wav", 4),   -- jusqu'à 57 mm
		moyen = serie("lbdh_canons/vol/depart_moyen_0%d.wav", 4),   -- jusqu'à 100 mm
		lourd = serie("lbdh_canons/vol/depart_lourd_0%d.wav", 4),
	},
	arrivees = {
		obus  = serie("lbdh_canons/vol/arrivee_obus_0%d.wav", 6),
		lourd = serie("lbdh_canons/vol/arrivee_lourd_0%d.wav", 6),   -- au-delà de 130 mm
	},
	DEPART_PORTEE = 3500,    -- u : au-delà, on n'entend pas l'obus partir
	-- vol tenu (5e tour) : frottement d'air joué du départ à l'explosion pour qui était près de la pièce (cl_impacts.lua)
	tenus = {
		leger = "lbdh_canons/vol/vol_leger.wav",
		moyen = "lbdh_canons/vol/vol_moyen.wav",
		lourd = "lbdh_canons/vol/vol_lourd.wav",
	},
	TENU_VOL = 0.9, TENU_REF = 2500, TENU_PLANCHER = 0.12,   -- volume plein jusqu'à 2500 u, puis en racine, jamais sous 0,12
	TENU_MAX = 3,            -- vols tenus à la fois (bataille d'artillerie)
	ARRIVEE_PORTEE = 6000,   -- u (~115 m) du point de chute : on entend l'obus arriver
	ARRIVEE_VOL_MIN = 1.0,   -- s de vol avant de pouvoir siffler (les tirs tendus à courte portée ont le « whizz » Gredwitch)
	-- 28/10 (« un son de sable ou de poussière quand je tire avec un antichar, qui persiste après le tir ») : c'était le
	-- frottement d'air (départ de 7 s puis vol tenu jusqu'à l'impact). Tir tendu des antichars : le coup seul, sans vol.
	SANS_VOL = { at_leger = true, at_moyen = true, at_lourd = true },
}

-- Terre qui retombe après l'explosion (28/10, « il faut plusieurs sons à l'explosion, à l'impact ») : couche Enlisted
-- tirée au hasard par-dessus la prise d'explosion, entendue de près seulement (cl_impacts.lua).
C.Retombees = {
	obus  = serie("lbdh_canons/impact/terre_0%d.wav", 5),
	lourd = serie("lbdh_canons/impact/terre_lourd_0%d.wav", 3),
	PORTEE = 3500,   -- u : au-delà, la terre qui retombe ne s'entend plus
	VOL = 0.75,
}

function C.ClasseDepart(cal)
	cal = cal or 75
	if cal <= 57 then return "leger" end
	if cal <= 100 then return "moyen" end
	return "lourd"
end

-- Résolution : recopie les réglages de famille, la série de rechargement et les chemins du lot 2.
local function copie(t)
	local r = {}
	for k, v in pairs(t) do r[k] = v end
	return r
end

function C.Resoudre()
	local P, noms = {}, {}
	for classe, brut in pairs(C.Profils) do
		local p = copie(brut)
		local fam = C.Familles[p.famille] or {}
		for k, v in pairs(fam) do
			if p[k] == nil then p[k] = v end
		end
		p.classe = classe
		p.signature = p.signature or C.SignatureClasses[classe] or C.SignatureDefaut(p)
		p.signature_index = p.signature and C.SIGNATURE_INDEX[p.signature] or 0
		p.sons = copie(p.sons or {})
		p.mg = (p.type == "MG")
		-- mortiers Panpito : bipied dans le modèle du tube, élévation visuelle figée (sh_patch.lua, ShootAnglesSV)
		p.tube_fige = p.famille == "mortier" and string.find(classe, "gred_emp_panpito_", 1, true) == 1
		-- recul : celui de la famille, à l'échelle du calibre (recul_k)
		local rec = C.Reculs[p.famille]
		if rec then
			local kr = p.recul_k or 1
			p.recul = {}
			for _, champ in ipairs(C.CHAMPS_RECUL) do
				-- surcharge par pièce (ex. roule = 0 du 90 mm M1A1), lue dans le profil BRUT : p.recul vient
				-- d'être remplacé par la table ci-dessus, le lire ici donnait une table (erreur 13/12, prod cassée)
				local surcharge = brut[champ]
				local val = type(surcharge) == "number" and surcharge or rec[champ]
				if champ == "duree" or champ == "duree_saut" or champ == "freq" or champ == "roule_retour" then
					p.recul[champ] = val
				elseif champ == "rayon" then
					p.recul[champ] = val * math.sqrt(kr)
				else
					p.recul[champ] = val * kr
				end
			end
		end
		if type(p.recharge) == "string" then
			p.recharge_cle = p.recharge
			p.recharge = C.Recharges[p.recharge]
		end
		-- Lot 2 : fichiers propres à fabriquer après le choix des sons (mono, sans '^')
		local cle = p.cle_sons or tostring(p.calibre)
		if not p.sons.garder_gredwitch then
			p.sons.lot2 = {
				proche   = serie("lbdh_canons/tir/" .. cle .. "_proche_0%d.wav", 3),
				lointain = serie("lbdh_canons/tir/" .. cle .. "_lointain_0%d.wav", 2),
				queue    = {
					plaine  = serie("lbdh_canons/queue/plaine_0%d.wav", 2),
					bocage  = serie("lbdh_canons/queue/bocage_0%d.wav", 2),
					village = serie("lbdh_canons/queue/village_0%d.wav", 2),
				},
			}
		end
		if p.recharge_cle then
			p.recharge_lot2 = {
				ouverture = "lbdh_canons/recharge/" .. p.recharge_cle .. "_ouverture_01.wav",
				obus      = "lbdh_canons/recharge/" .. p.recharge_cle .. "_obus_01.wav",
				fermeture = "lbdh_canons/recharge/" .. p.recharge_cle .. "_fermeture_01.wav",
			}
		end
		P[classe] = p
		noms[#noms + 1] = classe
	end
	table.sort(noms)
	C.P = P
	C.Index, C.ParIndex = {}, {}
	for i, classe in ipairs(noms) do
		C.Index[classe] = i
		C.ParIndex[i] = P[classe]
	end
end
C.Resoudre()

-- Profil résolu d'une entité (nil si la pièce n'est pas suivie)
function C.Profil(ent)
	if ent == nil then return nil end
	local classe = ent.ClassName
	if classe == nil and ent.GetClass then classe = ent:GetClass() end
	return classe and C.P[classe] or nil
end

function C.Actif()
	return GetGlobalBool ~= nil and GetGlobalBool("lbdh_canons_actif", false) or false
end

