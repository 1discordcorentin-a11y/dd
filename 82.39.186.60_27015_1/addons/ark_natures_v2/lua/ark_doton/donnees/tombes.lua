-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_doton/donnees/tombes.lua
-- Genere par D:\ss_doton\outils\construire_tombes.py : NE PAS EDITER A LA MAIN.
-- Bloc 4efb_5jrbawa1_rock00 (Jirobo eveille). Trajectoire : XML rock_e_blt00 (40 cm/img, gravite 1, guidage 0,3, rayon de touche 240 cm, rayon monde 100 cm), K = 0.576 u/cm.
ARK_DOTON = ARK_DOTON or {}
ARK_DOTON.TOMBES = {
    mdl = "models/slayn/arkaia/arkaia_doton/roches/arkaia_doton_tombes_bloc.mdl",
    v = 691.2, g = 200.0,
    accel = 2.0,   -- demande de l'user, 07/11 : technique plus rapide de bout en bout ; img_lancer 27 au lieu de 43 : QA v4, bloc fige 0,32 s
    img_tir = 19, img_lancer = 23, img_sortie = 6, sortie = Vector(-170.0, 0.0, -150.0),   -- AJOUT sortie du sol, pas dans les donnees
    suivi = { Vector(-47.04, 9.06, 240.90), Vector(-16.03, 9.06, 243.87), Vector(41.34, 9.06, 246.84), Vector(116.66, 9.06, 218.32), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94), Vector(184.43, 9.06, 171.94) },   -- attach_fire00, images 19 a 43
    rayon_sol = 57.60, rayon_touche = 138.24, guidage_deg_par_img = 0.3, vue_deg = 30, vie_max = 11.667,
    croissance = { 0.700 },   -- rock_begin00, 30 i/s
    sons = {
        { t = 0.0333, son = "s_jump1.wav", hauteur = 100 },
        { t = 0.4333, son = "s_pl_se_crumble_rock_00.wav", hauteur = 100, naissance = true },   -- QA v24 : 0,27 s apres le cratere : joue avec lui ; ecart
        { t = 0.4333, son = "s_pl_se_senko.wav", hauteur = 79, vol = 0.6 },
        { t = 0.4667, son = "s_pl_se_swing_midium_00.wav", hauteur = 79, vol = 0.6 },
    },
    son_vol = { "s_pl_se_swing_large_02.wav" },
    sons_impact = { "s_pl_se_hit_ground_02.wav", "s_pl_se_crumble_rock_02.wav" },
    son_touche = {  },
}

