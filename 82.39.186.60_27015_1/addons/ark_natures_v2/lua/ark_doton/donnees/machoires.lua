-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/donnees/machoires.lua
-- Doton A, repris sur la base de la reference (demande de l'user, 07/11) : Doton_07, BaseSkill du code de reference, arkaia-core\Shared\modules\skill\skill\nature\Doton.lua.
-- Unites de la reference en cm, x 0,453 (ark_nt\sh_ark_nt_config.lua). Temps depuis la sortie des murs : Wait(0,4) puis TranslateTo(centre, 0,5), Wait(0,4) : hit ; AOIHitBox nTime 0,9.
ARK_DOTON = ARK_DOTON or {}
ARK_DOTON.MACHOIRES = {
    img_sortie = 12,          -- image du geste : son break_rock_02 de 5jrbskl2_s
    -- ECART de la reference : tout x 0,55 (particules comprises, dans le script de conversion) : a 1:1 un mur sortait de la dalle et les personnages faisaient 5 % de l'image. Session de construction, 07/11
    -- 2e serie, demande de l'user, 07/11 : 3 passes d'eruptions, murs retires : t depuis la sortie, (avant, droite) en u autour de la cible ; memes valeurs dans le script de conversion ; PROVISOIRE
    -- demande de l'user, 20 h 17 : 3 claquements de paires de murs ; axe 0 : gauche et droite, axe 1 : devant et derriere ; t depuis la sortie
    claquements = { { t = 0.0, rot = 0, ecart = 680 }, { t = 1.4, rot = 90, ecart = 680 }, { t = 2.8, rot = 0, ecart = 680 } },      -- 1 500 cm x 0,453, 1:1 de la reference      -- rot : paire tournee autour de la cible ; ecart 300 : le mur arriere reste loin du lanceur   -- verdict v25 : la frappe se voit avant la 1re eruption ;   -- QA v19 : passe 2 plus longue, passes 1 et 3 de part et d'autre de la cible
    pas_eruption = 0.06, rayon_eruption = 130,
    ecart = 373.7,            -- 1 500 cm x 0,453 x 0,55 : depart de chaque mur, de part et d'autre du centre
    longueur = 199.3,         -- moitie des 1 600 cm de la boite de touche
    depart = 0.4, fermeture = 0.5, flash = 0.8, fin = 3.75,
    mur = { depart = 0.4, fermeture = 0.5, impact = 0.0, tenue = 0.0, enfonce = 0.01, enfonce_z = 1020, ecart_min = 110 },      -- 22 h 14 : au contact, le mur se disloque : morceaux en PCF      -- temps de la reference, Doton_07 : Wait 0,4, TranslateTo 0,5, Wait 0,4 ; retour de l'user 20 h 53 : « trop rapide » ; paire suivante 0,4 s apres l'impact
    rayon_ecrase = 400,    -- La reference : fin 0,9 ; QA 07/11 : murs tenus sur la cible apres la touche
    ecart_min = 50,           -- QA v13 : a 0, les deux maillages miroirs se traversaient : treillis ; la cible reste visible dans la fente ; PROVISOIRE
    epaisseur = 50,           -- demi-epaisseur de la boite de 400 cm
    enfonce = 0.35, enfonce_z = 560,   -- QA 07/11 : les murs disparaissaient en une image a decouvert : ils rentrent dans le sol ; QA v10 : loi lineaire, assez loin pour finir sous le sol
    sons_sortie = { { son = "rockcrsh_magic_earth_large_whoosh__projectile_passby__large_rocks_01_asd_s035.wav", hauteur = 100, vol = 1 } },
    -- verdict v25 : meme fichier x 3, sans relief : un son par passe, frappe au sol ; jamais ecoutes ; PROVISOIRE
    sons_frappe = { { son = "s_pl_se_hit_final_01.wav", hauteur = 100, vol = 0.6 } },
    sons_passes = {
        { son = "rockimpt_impact_earth_large_rock_stone_quake_crest_explosion_crunch_03_esm_emwi.wav", hauteur = 100, vol = 0.85 },
        { son = "firebrst_impact_fire_eruption_ground_earth_crumble_rocks_stones_05_esm_emwi.wav", hauteur = 100, vol = 1 },
        { son = "rockimpt_impact_earth_large_rock_stone_quake_crest_explosion_crunch_03_esm_emwi_p3.wav", hauteur = 120, vol = 1 },
    },
    sons_flash = { { son = "rockimpt_impact_earth_large_rock_stone_quake_crest_explosion_crunch_03_esm_emwi.wav", hauteur = 100, vol = 1 } },
}

