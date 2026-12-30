-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/sh_ark_toshi_donnees.lua
-- Ark_Toshi Kenjutsu : chorégraphies des auto-attaques (coup par coup, réactions, durées des séquences).
-- Unités : cm, cm/s (ramenées aux unités Source par C.ECHELLE).
Ark_Toshi = Ark_Toshi or {}
Ark_Toshi.Coups = {}
local C = Ark_Toshi.Coups

Ark_Toshi.DureeSeq = {
    arkaia_m_attack_chakrakatana_a_rightslash = 1.6,
    arkaia_m_attack_chakrakatana_a_reversediagonalslash = 1.4,
    arkaia_rengoku_a_p0012_v00_c00_atkcmbw02 = 1.5333,
    arkaia_rengoku_a_p0012_v00_c00_atkcmbw04 = 1.9,
    ark_toshi_katana_combo_attack_05_04_v02 = 2.2667,
    arkaia_style_s08_v3_11 = 1.24,
    arkaia_style_s08_v3_3 = 0.92,
    arkaia_style_s08_v3_8 = 0.84,
}

C["Katana_1_Air_1"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_style_s08_v3_3"}, rate = 1.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 700, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.1, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 20, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Katana_1_Air_2"] = {
    fin = 0.3,
    exec = {
        {0, "anim", choix = {"arkaia_style_s08_v3_8"}, rate = 1.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 700, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.1, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.3, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 20, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Katana_1_Air_3"] = {
    fin = 0.4,
    exec = {
        {0, "anim", choix = {"arkaia_style_s08_v3_11"}, rate = 1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 800, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.15, "hitbox", id = "hitbox1", os = "LeftFoot", duree = 0.22, zone = {120, 80, 160}, qui = "a"},
        {0.4, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 30, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 4, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 1400, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
            {0, "fin_elan", qui = "a"},
            {0, "stop", qui = "a"},
        },
    },
}
-- 14/11 (go de l'user) : coups 1 à 4 du Katana = M1 du Kenjutsu classique à une lame (sh_clips.lua, m1_01 à m1_04) :
-- chakrakatana_a_rightslash, _reversediagonalslash (slot wOS cancer), rengoku atkcmbw02, atkcmbw04 (slot wOS l4d), à
-- 30 i/s, coupés à la fin de leur tranche (jusqua) ; hitbox placée au contact du classique (images 9, 9, 4, 11), main
-- droite (la lame) ; dégâts, élans, sons et réactions inchangés. Coup 5 (finisher) inchangé.
-- Avant : 05_01_02_v02 / 02_01_v02 (05_01_v02 à l'origine) / 05_02_v02 / 05_03_v02, vitesse 1,1, hitbox 0,05 / 0,1 / 0,1 / 0,12 s.
C["Katana_1_Ground_1"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_m_attack_chakrakatana_a_rightslash"}, rate = 1, jusqua = 0.9333, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 1600, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"lame_lancer_12", "lame_lancer_13", "lame_lancer_14", "lame_lancer_15"}, vol = 0.7, pitch = 1.5, qui = "a"},
        {0.3000, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"lame_touche_07", "lame_touche_08", "lame_touche_09", "lame_touche_10"}, vol = 0.8, pitch = 120, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Katana_1_Ground_2"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_m_attack_chakrakatana_a_reversediagonalslash"}, rate = 1, jusqua = 0.8333, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 900, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"lame_lancer_12", "lame_lancer_13", "lame_lancer_14", "lame_lancer_15"}, vol = 0.7, pitch = 1.5, qui = "a"},
        {0.3000, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"lame_touche_07", "lame_touche_08", "lame_touche_09", "lame_touche_10"}, vol = 0.8, pitch = 120, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Katana_1_Ground_3"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_rengoku_a_p0012_v00_c00_atkcmbw02"}, rate = 1, jusqua = 0.8000, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 900, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"lame_lancer_12", "lame_lancer_13", "lame_lancer_14", "lame_lancer_15"}, vol = 0.7, pitch = 1.5, qui = "a"},
        {0.1333, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"lame_touche_07", "lame_touche_08", "lame_touche_09", "lame_touche_10"}, vol = 0.8, pitch = 120, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Katana_1_Ground_4"] = {
    fin = 0.27,
    exec = {
        {0, "anim", choix = {"arkaia_rengoku_a_p0012_v00_c00_atkcmbw04"}, rate = 1, jusqua = 1.5000, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 900, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"lame_lancer_12", "lame_lancer_13", "lame_lancer_14", "lame_lancer_15"}, vol = 0.7, pitch = 1.5, qui = "a"},
        {0.3667, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.27, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"lame_touche_07", "lame_touche_08", "lame_touche_09", "lame_touche_10"}, vol = 0.8, pitch = 120, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Katana_1_Ground_5"] = {
    fin = 0.6,
    exec = {
        {0, "anim", choix = {"ark_toshi_katana_combo_attack_05_04_v02"}, rate = 1.1, fondu_sortie = 1.2, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 1000, duree = 0.15, amorti = true, qui = "a"},
        {0, "son", choix = {"lame_lancer_12", "lame_lancer_13", "lame_lancer_14", "lame_lancer_15"}, vol = 0.7, pitch = 1.5, qui = "a"},
        {0.12, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.6, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 20, sans_fx = true, qui = "v"},
            {0, "fx", nom = "ARK_ImpactHit_V2", duree = 3, impact = true, qui = "v"},
            {0, "son", choix = {"lame_touche_11"}, vol = 0.8, pitch = 1.1, qui = "v"},
            {0, "secousse", n = 5, qui = "a"},
            {0, "elan", dir = {-1, 0, 0}, force = 1000, duree = 1, qui = "v"},
            {0, "anim", choix = {"arkaia_m_beaten_spinblowoff_bound_end"}, rate = 1.5, qui = "v"},
            {0, "etourdi", d = 1.25, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}

-- style -> stade -> Ground/Air -> nombre de coups
Ark_Toshi.Styles = {
    ["Katana"] = {[1] = {Ground = 5, Air = 3}},
}

-- Style Taijutsu (mains nues). Combo au sol : coup de pied avant, coup de pied sauté, poing, coup bas accroupi,
-- coup de pied haut (finisher). Combo en l'air : quatre coups. Hitbox ouverte 0,05 s avant le contact. L'anim
-- n'avance pas le perso : élan de l'attaquant 1500 sur 0,2 s, recul de la victime 400 (au sol) pour qu'elle reste
-- à portée.
C["Taijutsu_1_Ground_1"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cmb00"}, rate = 1, jusqua = 0.6667, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 1500, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.0800, "hitbox", id = "hitbox1", os = "LeftFoot", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 400, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Ground_2"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cmb02"}, rate = 1, jusqua = 0.8000, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 1500, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.2200, "hitbox", id = "hitbox1", os = "RightFoot", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 400, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Ground_3"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cmb03"}, rate = 1, jusqua = 1.0333, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 1500, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.1500, "hitbox", id = "hitbox1", os = "LeftHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 400, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Ground_4"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cmb01"}, rate = 1, jusqua = 0.9000, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 1500, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.1200, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 400, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Ground_5"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cmb04"}, rate = 1, jusqua = 1.3333, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 1500, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.3200, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 20, sans_fx = true, qui = "v"},
            {0, "fx", nom = "ARK_ImpactHit_V2", duree = 3, impact = true, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 5, qui = "a"},
            {0, "elan", dir = {-1, 0, 0}, force = 1000, duree = 1, qui = "v"},
            {0, "anim", choix = {"arkaia_m_beaten_spinblowoff_bound_end"}, rate = 1.5, qui = "v"},
            {0, "etourdi", d = 1.25, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Air_1"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cma00"}, rate = 1, jusqua = 0.6333, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 700, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.0800, "hitbox", id = "hitbox1", os = "RightFoot", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Air_2"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cma01"}, rate = 1, jusqua = 1.0333, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 700, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.3800, "hitbox", id = "hitbox1", os = "RightFoot", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Air_3"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cma02"}, rate = 1, jusqua = 1.0667, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 700, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.3200, "hitbox", id = "hitbox1", os = "LeftFoot", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 18, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 1, qui = "a"},
            {0, "anim", choix = {"arkaia_m_beaten_left_head", "arkaia_m_beaten_right", "arkaia_m_beaten_left", "arkaia_m_beaten_upfront_head"}, qui = "v"},
            {0, "elan", dir = {-1, 0, 0}, force = 800, duree = 0.2, amorti = true, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
C["Taijutsu_1_Air_4"] = {
    fin = 0.25,
    exec = {
        {0, "anim", choix = {"arkaia_taiexpert_cma03"}, rate = 1, jusqua = 1.7333, fondu_sortie = 0.1, qui = "a"},
        {0, "elan", dir = {1, 0, 0}, force = 700, duree = 0.2, amorti = true, qui = "a"},
        {0, "son", choix = {"Dans_le_vent_1", "Dans_le_vent_2", "Dans_le_vent_3", "Dans_le_vent_4"}, qui = "a"},
        {0.9800, "hitbox", id = "hitbox1", os = "RightHand", duree = 0.2, zone = {120, 80, 160}, qui = "a"},
        {0.25, "fin", qui = "a"},
    },
    ctx = {
        ["hitbox1"] = {
            {0, "degats", n = 20, sans_fx = true, qui = "v"},
            {0, "fx", nom = "ARK_ImpactHit_V2", duree = 3, impact = true, qui = "v"},
            {0, "son", choix = {"Touche_1", "Touche_2", "Touche_3"}, qui = "v"},
            {0, "secousse", n = 5, qui = "a"},
            {0, "elan", dir = {-1, 0, 0}, force = 1000, duree = 1, qui = "v"},
            {0, "anim", choix = {"arkaia_m_beaten_spinblowoff_bound_end"}, rate = 1.5, qui = "v"},
            {0, "etourdi", d = 1.25, qui = "v"},
            {0, "regarde", qui = "v"},
        },
    },
}
Ark_Toshi.Styles["Taijutsu"] = {[1] = {Ground = 5, Air = 4}}
-- durées des anims du taijutsu expert (le modèle du joueur ne les a pas : elles sont jouées par le proxy)
for seq, d in pairs({nut0 = 2.3333, cmb00 = 0.6667, cmb01 = 0.9, cmb02 = 0.8, cmb03 = 1.0333, cmb04 = 1.3333,
                     cma00 = 0.6333, cma01 = 1.0333, cma02 = 1.0667, cma03 = 1.7333, grd0 = 1.5, ghf0 = 0.3667, ght1 = 0.3667,
                     dsf0 = 1.1333, dsb0 = 1.2667, dsl0 = 1.1333, dsr0 = 1.1333, dsh0s = 0.3, dsh0l = 0.2667, jmp0 = 0.5333,
                     jmp1 = 0.5667, lan0 = 0.4, hola0 = 1.6333, hola1 = 3.9, gbr0 = 1.0333}) do
    Ark_Toshi.DureeSeq["arkaia_taiexpert_" .. seq] = d
end
-- 15/11 : locomotion du Taijutsu (anims arkaia_taiexpert_jeu.mdl : proxy seulement). 21/11 : sans la foulée de sprint
-- (course de Gai, retirée), ni la course run1 du modèle d'anims (jamais jouée)
for seq, d in pairs({marche = 1.1, accroupi = 2.6667}) do
    Ark_Toshi.DureeSeq["arkaia_taiexpert_jeu_" .. seq] = d
end

