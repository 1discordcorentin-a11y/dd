-- oink.industries
-- lua source: addons/lp_armes/lua/lp_armes/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_armes : dégâts des armes (validé le 21/10/2026 ; armes à feu baissées d'environ 25 % le 20/11/2026)
    Repère : 100 PV, touché au torse, sans gilet. Tête ×2, bras / jambes ×0,25 (règle du jeu).
    Valeurs ENTIÈRES : le moteur retire les PV en nombres entiers (3,1 de dégâts enlèverait 4 PV).
    Fusils à pompe : dégâts PAR PLOMB (et nombre de plombs si { d, plombs = n }).
    Mêlée : les coups spéciaux de l'arme (coup chargé…) sont réduits dans la même proportion, puis plafonnés (LPArmes.Melee).
    Cadences et chargeurs : inchangés.
---------------------------------------------------------------------------]]
-- 1.1.15 (11/12, « laisse les dégâts d'origine sur les FA:S, le reste on garde ») : true = les armes FA:S gardent les
-- dégâts ET le nombre de plombs de leur pack (les valeurs FA:S ci-dessous sont ignorées, gardées pour revenir en arrière).
-- La mêlée et le reste (accessoires, silencieux, slugs, munitions…) ne changent pas. false = valeurs ci-dessous.
LPArmes.DegatsOrigineFAS = true

LPArmes.Degats = {
    -- 1.1.0 (08/12) : armes à feu FA:S 2.0 (remplacent les TFA, voir sh_fas.lua). Une valeur { d, plombs = n } fixe aussi
    -- le nombre de plombs. FA:S réduit en plus les dégâts avec la distance : ces valeurs sont à bout portant.
    -- 1.1.3 (08/12, « monte un peu les dégâts, ils sont trop bas ») : armes à feu +20 % environ.
    -- 1.1.10 (09/12, « revois les dégâts des armes un peu à la hausse ») : armes à feu +15 % environ (1.1.3 → maintenant).
    -- Depuis 1.1.9 le silencieux est monté d'office (−10 % de dégâts, FA:S) : nombre de balles au torse donné sans / avec.
    -------------------------------------------------- pistolets : 8 balles au torse (9 avec silencieux), OTs-33 9
    fas2_glock20 = 14, lp_fas_glock20_metier = 14, lp_fas_glock20_police = 14,   -- 12 → 14 (ex-Glock P80)
    fas2_m1911 = 14, lp_fas_m1911_metier = 14,                                    -- 12 → 14 (ex-M9 et CZ75)
    lp_fas_p226_police = 14,                                                      -- 12 → 14 (ex-M9 police)
    fas2_ots33 = 12,                                                              -- 10 → 12 (ex-GSh-18, pas de silencieux)
    -------------------------------------------------- gros calibre : 4 balles
    fas2_deagle = 26, fas2_ragingbull = 30,                                       -- 23 → 26 ; 26 → 30 (ex-King Cobra)
    -------------------------------------------------- pistolets-mitrailleurs : 8-9 balles (9-10 avec silencieux)
    lp_fas_mp5a5_police = 13, lp_fas_mp5sd6_police = 12,                          -- 11 → 13 ; 10 → 12 (ex-MP5 / UMP45 police)
    fas2_mp5k = 13,                                                               -- 11 → 13 (ex-Fang 45 et Spectre)
    fas2_uzi = 12, fas2_mac11 = 12, fas2_pp19 = 12,                               -- 10 → 12
    -------------------------------------------------- fusils : 5 à 7 balles (5 à 8 avec silencieux)
    fas2_ak12 = 18, fas2_ak74 = 18, fas2_m4a1 = 18,                               -- 16 → 18
    fas2_rpk = 20, fas2_g36c = 16, fas2_ak47 = 15, fas2_sr25 = 23,                -- 17 → 20 ; 14 → 16 ; 13 → 15 ; 20 → 23
    fas2_an94 = 18, fas2_galil = 16, fas2_rk95 = 16, fas2_sks = 20, fas2_g3 = 21, -- 16 → 18 ; 14 → 16 ; 14 → 16 ; 17 → 20 ; 18 → 21
    fas2_famas = 16, fas2_sg550 = 18, fas2_sg552 = 16,                            -- 14 → 16 ; 16 → 18 ; 14 → 16 (arsenal du RAID)
    -------------------------------------------------- fusils à pompe : 3 tirs à bout portant (2 au TOZ-34 et KS-23 de près)
    fas2_rem870 = { 5, plombs = 9 },                 -- 40 → 45 (ex-Nova)
    fas2_m3s90 = { 5, plombs = 9 },                  -- 40 → 45 (ex-KSG police) ; en slugs : 1 projectile de 45, longue portée
    lp_fas_rem870_police = { 5, plombs = 7 },        -- 32 → 35 (ex-M590A1 police)
    fas2_toz34 = { 5, plombs = 9 },                  -- 40 → 45 (2 coups)
    fas2_ks23 = 48,                                  -- 42 → 48 : balle unique, 3 au torse
    -------------------------------------------------- précision : 2 balles au corps (M14 : 3), 1 à la tête
    fas2_m24 = 56, lp_fas_m24_metier = 56,           -- 49 → 56 (2 au torse, même avec silencieux)
    fas2_m14 = 41,                                   -- 36 → 41 (semi-automatique, 20 coups)
    fas2_m21 = 53,                                   -- 46 → 53 (semi-automatique)
    fas2_m82 = 74,                                   -- 64 → 74 : 2 au torse, 1 à la tête
    -------------------------------------------------- mêlée (1.2.0, 19/12 : baissée, coup de base ; le coup chargé est plafonné par LPArmes.Melee)
    tfa_nmrih_fists = 8,                                                     -- poings
    tfa_nmrih_kknife = 14,                                                   -- couteau
    tfa_nmrih_machete = 16, tfa_nmrih_cleaver = 16, tfa_nmrih_hatchet = 16,  -- lames lourdes
    tfa_nmrih_bcd = 15, tfa_nmrih_crowbar = 15, tfa_nmrih_lpipe = 15, tfa_nmrih_wrench = 15,   -- outils
    tfa_nmrih_bat = 17, tfa_nmrih_etool = 17, tfa_nmrih_spade = 17,          -- batte, pelles
    tfa_nmrih_pickaxe = 20, tfa_nmrih_fireaxe = 20, tfa_nmrih_sledge = 20, tfa_nmrih_fubar = 20,   -- lourdes
    tfa_nmrih_chainsaw = 10, tfa_nmrih_asaw = 10,                            -- coups répétés
}

--[[ 1.2.0 (19/12) : mêlée TFA (armes de l'épicier). Signalé : « coup chargé (clic maintenu) = un coup, mort » et
  « une attaque ouvre une porte fermée à clé en un coup ».
  - Max : dégâts MAXIMUM d'un coup sur un joueur, quel que soit le coup (normal, chargé, dans le dos…), appliqués en
    dernier (EntityTakeDamage). Repère 100 PV sans gilet : il faut au moins 4 coups chargés avec l'arme la plus lourde.
  - Porte : chance (0-1) qu'un coup ouvre une porte FERMÉE À CLÉ. La casse des portes de la base TFA
    (sv_tfa_melee_doordestruction, porte arrachée de ses gonds en un coup) est coupée au démarrage.
  - Classe tfa_nmrih_* absente de la liste : valeurs « Defaut ». ]]
LPArmes.Melee = {
    Defaut = { Max = 22, Porte = 0.03 },
    Armes = {
        tfa_nmrih_fists    = { Max = 10, Porte = 0 },
        tfa_nmrih_kknife   = { Max = 18, Porte = 0 },
        tfa_nmrih_machete  = { Max = 22, Porte = 0.02 },
        tfa_nmrih_cleaver  = { Max = 22, Porte = 0.02 },
        tfa_nmrih_hatchet  = { Max = 22, Porte = 0.04 },
        tfa_nmrih_bcd      = { Max = 20, Porte = 0.03 },
        tfa_nmrih_crowbar  = { Max = 20, Porte = 0.08 },     -- pied-de-biche : l'outil pour forcer une porte
        tfa_nmrih_lpipe    = { Max = 20, Porte = 0.03 },
        tfa_nmrih_wrench   = { Max = 20, Porte = 0.03 },     -- clé à molette (vidéo du 19/12)
        tfa_nmrih_bat      = { Max = 24, Porte = 0.03 },
        tfa_nmrih_etool    = { Max = 24, Porte = 0.04 },
        tfa_nmrih_spade    = { Max = 24, Porte = 0.04 },
        tfa_nmrih_pickaxe  = { Max = 28, Porte = 0.05 },
        tfa_nmrih_fireaxe  = { Max = 28, Porte = 0.07 },
        tfa_nmrih_sledge   = { Max = 28, Porte = 0.10 },     -- masse
        tfa_nmrih_fubar    = { Max = 28, Porte = 0.08 },
        tfa_nmrih_chainsaw = { Max = 12, Porte = 0 },        -- touche très souvent : petit plafond par coup
        tfa_nmrih_asaw     = { Max = 12, Porte = 0 },
    },
    DelaiPorte     = 0.8,      -- s entre deux tirages sur la même porte (un seul tirage par coup)
    ExclureMetiers = true,     -- portes réservées à des métiers / groupes DarkRP (commissariat…) : jamais ouvertes
    CouperCasseTFA = true,     -- sv_tfa_melee_doordestruction 0
}

-- Noms affichés (sélecteur d'armes, fouille, inventaire…)
LPArmes.Noms = {
    tfa_tear_launcher = "Lanceur lacrymogène",
    door_ram = "Bélier",
    swep_spray = "Gazeuse",
}

-- 1.1.1 (08/12) : hitmarker ; 1.1.2 : version discrète (petite croix fine, courte, clic léger)
-- Joueurs et PNJ seulement (pas les props ni les véhicules). Réglages du joueur : lp_hitmarker, lp_hitmarker_son.
LPArmes.Hitmarker = {
    Active             = true,
    ArmesAFeuSeulement = true,            -- false : aussi les coups de mêlée
    Duree              = 0.15,            -- s d'affichage (s'efface progressivement)
    Ecart              = 4,               -- px (en 1080p) entre le centre et le début des traits
    Longueur           = 5,               -- px (en 1080p) de chaque trait
    Alpha              = 200,             -- opacité de départ (0-255)
    Couleur            = Color(255, 255, 255),
    CouleurMort        = Color(235, 120, 120),   -- la cible est tombée (rouge pâle)
    Volume             = 0.35,            -- volume du clic (0-1)
    SonSecours         = "buttons/lightswitch2.wav",   -- si le son du serveur n'est pas encore téléchargé
}

