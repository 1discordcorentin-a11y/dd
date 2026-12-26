-- oink.industries
-- lua source: addons/lbdh_fortifications/lua/lbdh_fortifications/sh_config.lua
--[[-------------------------------------------------------------------------
    Fortifications constructibles par le genie (Pionnier / Engineer).

    Modeles : « Call of Duty: WWII - Fortifications » (Workshop 3302770264,
    MadIvan18), reconstruits pour LBDH : toutes les faces doublees (les « parties
    invisibles »), collision calculee depuis l'espace ou un joueur peut aller
    (portes et salles ouvertes, voir outils/collision_vox.py), textures
    manquantes remplacees. Contenu livre dans LBDH PROPS PACK (3775318930),
    chemins models/lbdh/fortif/ et materials/models/lbdh/fortif/.
    Chaine de reconstruction : Desktop\Claude code\fortifications-lbdh\outils.

    Tout se regle ici. Le reste de l'addon lit ces tables.
---------------------------------------------------------------------------]]

LBDH_Fortif = LBDH_Fortif or {}

local cfg = {}
LBDH_Fortif.Config = cfg

-- Jobs de chaque palier de specialite. Un job construit tout ce qui demande son
-- palier ou moins : un Pionnier niveau 45 construit les petites, moyennes, grandes
-- ET tres grandes fortifications. Les noms doivent etre exactement ceux de jobs.lua.
cfg.Metiers = {
	[0]  = { "✠ Pionnier",              "✪ Engineer" },
	[15] = { "✠ Pionnier · Niveau 15",  "✪ Engineer · Niveau 15" },
	[45] = { "✠ Pionnier · Niveau 45",  "✪ Engineer · Niveau 45" },
	[75] = { "✠ Pionnier · Niveau 75",  "✪ Engineer · Niveau 75" },
}

-- Camp d'un joueur, d'apres le premier symbole de son job. Sert au plafond par camp.
cfg.Camps = {
	["✠"] = "Allemands",
	["✪"] = "Américains",
}

--[[ Regles par taille.
    Palier        : palier de specialite minimal (voir cfg.Metiers).
    Constructeurs : joueurs DIFFERENTS devant frapper le chantier pour depasser 99 %.
    Coups         : coups de pelle pour monter la piece, tous constructeurs confondus
                    (~1 coup/s). Converti en BuildRate d'apres la taille du modele.
    Delai         : duree de vie du chantier inacheve, en secondes.
    Plafond       : pieces de cette taille en meme temps, par camp, chantiers compris.
    PV            : points de vie une fois construite (voir cfg.Degats).
    Famille       : plafond par pionnier (cfg.Familles).
    Categorie     : categorie du menu de l'outil (2 au plus, 31 pieces au plus chacune). ]]
cfg.Tailles = {
	petit      = { Nom = "Petit",      Palier = 0,  Constructeurs = 1, Coups = 10,  Delai = 120, Plafond = 12, PV = 400,  Famille = "murs",    Categorie = "Fortifications : murs" },
	moyen      = { Nom = "Moyen",      Palier = 0,  Constructeurs = 1, Coups = 25,  Delai = 180, Plafond = 8,  PV = 1000, Famille = "murs",    Categorie = "Fortifications : murs" },
	grand      = { Nom = "Grand",      Palier = 15, Constructeurs = 2, Coups = 60,  Delai = 300, Plafond = 3,  PV = 3000, Famille = "bunkers", Categorie = "Fortifications : bunkers" },
	tres_grand = { Nom = "Très grand", Palier = 45, Constructeurs = 3, Coups = 150, Delai = 480, Plafond = 1,  PV = 8000, Famille = "bunkers", Categorie = "Fortifications : bunkers" },
}

--[[ Plafond PAR PIONNIER, toutes tailles de la famille confondues, chantiers compris
     (demande du 20/09 : un bunker et trois murs par pionnier). Le plafond par camp
     ci-dessus reste, en garde-fou quand plusieurs pionniers construisent ensemble.
     Une piece detruite ou retiree rend sa place aussitot ; les pieces du staff
     (menu Q) ne comptent pas. Singulier / Pluriel : texte des messages. ]]
cfg.Familles = {
	murs    = { Plafond = 3, Singulier = "mur",    Pluriel = "murs" },
	bunkers = { Plafond = 1, Singulier = "bunker", Pluriel = "bunkers" },
}

-- Degats subis une fois construite. Les balles ne font rien : seuls les explosions
-- (grenades, obus explosifs, artillerie) et les gros projectiles (obus perforants de
-- char, au-dela du seuil) entament la piece.
cfg.Degats = {
	Explosion = 1.0,   -- multiplicateur des degats DMG_BLAST
	SeuilObus = 200,   -- un coup non explosif compte s'il fait au moins ce montant
}

--[[ Modeles retenus (24). GENERE par outils/generer_config.py depuis les modeles
    compiles : ne retoucher a la main que nom/taille.
    bornes   : |mins| + |maxs| du modele, la base de l'increment d'un coup de pelle.
    sol      : decalage vertical de l'origine par rapport au point vise. 0 = origine
               au sol, partie enterree comprise (fosses, marches, sous-sols) ;
               negatif pour une piece dessinee au-dessus de son origine, qu'on
               redescend jusqu'au sol ; positif pour un bunker dont le plancher des
               salles est sous l'origine (sinon les portes sont sous le terrain).
    morceaux : collision decoupee en K modeles (<id>.mdl porte le morceau 1,
               <id>_c2.mdl .. <id>_cK.mdl les autres, entites lbdh_fortif_morceau).
               Une trace de joueur teste toutes les pieces d'une collision : un
               grand bunker d'un seul tenant coutait 300 a 450 us par trace. ]]
cfg.Modeles = {
	-- petit
	{ id = "hur_bunker_support_01", nom = "Contrefort", taille = "petit", bornes = 252.2, sol = -5.4 }, -- 3.2 x 0.8 x 4.7 m
	{ id = "ndy_concrete_fence_01", nom = "Muret béton 3 m", taille = "petit", bornes = 161.6, sol = 0 }, -- 1.1 x 3.5 x 2.0 m
	{ id = "ndy_mp_hub_wall_03", nom = "Angle ruiné", taille = "petit", bornes = 171.2, sol = 0 }, -- 2.5 x 2.9 x 2.5 m
	-- moyen
	{ id = "ndy_concrete_fence_02", nom = "Chicane 9 m", taille = "moyen", bornes = 378.0, sol = 0 }, -- 2.9 x 9.0 x 2.0 m
	{ id = "ndy_concrete_fence_03", nom = "Chicane 9 m (b)", taille = "moyen", bornes = 377.9, sol = 0 }, -- 2.9 x 9.0 x 2.0 m
	{ id = "ndy_mp_bunker_wall_01", nom = "Mur incliné", taille = "moyen", bornes = 456.1, sol = 0 }, -- 4.9 x 8.9 x 5.0 m
	{ id = "ndy_mp_concrete_fence_01", nom = "Soutènement 15 m", taille = "moyen", bornes = 635.3, sol = 0 }, -- 4.6 x 14.9 x 2.9 m
	{ id = "ndy_mp_concrete_fence_02", nom = "Soutènement (b)", taille = "moyen", bornes = 627.1, sol = 0 }, -- 4.4 x 14.9 x 2.9 m
	{ id = "ndy_mp_hub_concrete_fence_01", nom = "Parapet 8 m", taille = "moyen", bornes = 319.3, sol = 0 }, -- 7.6 x 2.3 x 1.8 m
	{ id = "ndy_mp_hub_concrete_fence_02", nom = "Parapet brisé 8 m", taille = "moyen", bornes = 319.3, sol = 0 }, -- 7.6 x 2.3 x 1.8 m
	{ id = "ndy_stairs_01", nom = "Descente béton", taille = "moyen", bornes = 527.6, sol = 0 }, -- 7.2 x 11.1 x 2.6 m
	{ id = "shr_concrete_wall_01", nom = "Mur béton 7 m", taille = "moyen", bornes = 324.1, sol = 0 }, -- 0.8 x 7.6 x 3.1 m
	-- grand
	{ id = "ndy_bunker_01_cliff", nom = "Tobrouk", taille = "grand", bornes = 540.1, sol = 62, morceaux = 7 }, -- 7.5 x 9.6 x 5.9 m
	{ id = "ndy_mp_armored_dome_01", nom = "Cloche blindée", taille = "grand", bornes = 333.2, sol = 0 }, -- 5.2 x 5.2 x 4.1 m
	{ id = "shr_flak38_position_01", nom = "Cuve de Flak (a)", taille = "grand", bornes = 382.3, sol = 0 }, -- 6.3 x 5.0 x 5.2 m
	{ id = "shr_flak38_position_02", nom = "Cuve de Flak (b)", taille = "grand", bornes = 378.7, sol = 0 }, -- 7.6 x 5.0 x 3.1 m
	{ id = "wlf_mp_bunker_01", nom = "Blockhaus", taille = "grand", bornes = 446.6, sol = 6 }, -- 8.1 x 6.9 x 4.1 m
	{ id = "wlf_mp_bunker_02", nom = "Blockhaus à porte", taille = "grand", bornes = 450.2, sol = 6 }, -- 8.2 x 6.9 x 4.1 m
	-- tres_grand
	{ id = "for_bunker_01", nom = "Bunker d'infanterie", taille = "tres_grand", bornes = 818.6, sol = 0, morceaux = 13 }, -- 16.3 x 11.3 x 6.1 m
	{ id = "for_bunker_02", nom = "Bunker endommagé", taille = "tres_grand", bornes = 1241.1, sol = 0, morceaux = 30 }, -- 20.0 x 22.1 x 8.2 m
	{ id = "hur_bunker_01", nom = "Bunker de PC", taille = "tres_grand", bornes = 1406.4, sol = 0, morceaux = 31 }, -- 20.3 x 27.0 x 9.3 m
	{ id = "ndy_artillery_fortification", nom = "Cuve d'artillerie", taille = "tres_grand", bornes = 926.8, sol = 0, morceaux = 13 }, -- 14.0 x 18.4 x 4.0 m
	{ id = "ndy_bunker_02", nom = "Grande casemate", taille = "tres_grand", bornes = 1292.2, sol = 76, morceaux = 32 }, -- 20.3 x 21.2 x 11.9 m
	{ id = "ndy_mp_hub_bunker_02", nom = "Bunker bas", taille = "tres_grand", bornes = 1291.3, sol = 72, morceaux = 30 }, -- 18.0 x 26.8 x 6.3 m
}

