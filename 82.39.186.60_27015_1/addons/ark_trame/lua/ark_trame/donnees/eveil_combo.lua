-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/donnees/eveil_combo.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

ARK_MATATABI.EVEIL_COMBO = {
    ["PL_ANM_ATK00"] = { seq = "arkaia_matatabi_eveil_cmb00", apres = "PL_ANM_ANY", drapeau = 1, duree = 0.7667,
        touches = {
            { img = 7, img_fin = 10, os = "1nrveff1_dmy01", rayon_cm = 40, pct = 1.500, id = "DAMAGE_ID_SMALL_UL", centre = Vector(43.9, 0.0, 41.6) },
        },
        elans = {{ img = 0, cm_img = 10, n = 6 }, { img = 8, cm_img = 6, n = 3 }, { img = 9, cm_img = 5, n = 6 }, { img = 14, cm_img = 2, n = 10 }, },
    },
    ["PL_ANM_ATK01"] = { seq = "arkaia_matatabi_eveil_cmb01", apres = "PL_ANM_ATK00", drapeau = 1, duree = 0.9667,
        touches = {
            { img = 6, img_fin = 8, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.500, id = "DAMAGE_ID_STAGGER_NORMAL", centre = Vector(43.9, 0.0, 52.6) },
        },
        elans = {{ img = 0, cm_img = 15, n = 9 }, { img = 10, cm_img = 5, n = 10 }, },
    },
    ["PL_ANM_ATK02"] = { seq = "arkaia_matatabi_eveil_cmb02", apres = "PL_ANM_ATK01", drapeau = 1, duree = 0.9333,
        touches = {
            { img = 9, img_fin = 11, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.500, id = "DAMAGE_ID_SMALL_UR", centre = Vector(43.9, 0.0, 41.6) },
        },
        elans = {{ img = 0, cm_img = 10, n = 7 }, { img = 8, cm_img = 10, n = 3 }, },
    },
    ["PL_ANM_ATK03"] = { seq = "arkaia_matatabi_eveil_cmb03", apres = "PL_ANM_ATK02", drapeau = 1, duree = 0.9667,
        touches = {
            { img = 5, img_fin = 7, os = "1nrv00t0 r toe0", rayon_cm = 50, pct = 1.000, id = "DAMAGE_ID_SMALL_CMN", centre = Vector(35.7, -5.2, 58.2) },
            { img = 9, img_fin = 12, os = "1nrv00t0 l toe0", rayon_cm = 50, pct = 1.000, id = "DAMAGE_ID_SMALL_UC", centre = Vector(32.8, -8.3, 62.8) },
        },
        elans = {{ img = 0, cm_img = 5, n = 4 }, { img = 4, cm_img = 5, n = 3 }, { img = 5, cm_img = 3, n = 1 }, { img = 8, cm_img = 5, n = 3 }, { img = 9, cm_img = 3, n = 1 }, { img = 9, cm_img = 5, n = 4 }, },
    },
    ["PL_ANM_ATK04"] = { seq = "arkaia_matatabi_eveil_cmb04", apres = "PL_ANM_ATK03", drapeau = 1, duree = 1.0333,
        touches = {
            { img = 8, img_fin = 10, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.000, id = "DAMAGE_ID_SMALL_UR", centre = Vector(43.9, 0.0, 41.6) },
            { img = 15, img_fin = 17, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.000, id = "DAMAGE_ID_SMALL_UC", centre = Vector(43.9, 0.0, 41.6) },
        },
        elans = {{ img = 4, cm_img = 15, n = 3 }, { img = 8, cm_img = 8, n = 3 }, { img = 14, cm_img = 10, n = 3 }, },
    },
    ["PL_ANM_ATK05"] = { seq = "arkaia_matatabi_eveil_cmb05", apres = "PL_ANM_ATK04", drapeau = 1, duree = 1.3000,
        touches = {
            { img = 12, img_fin = 15, os = "1nrv00t0 r toe0", rayon_cm = 50, pct = 1.250, id = "DAMAGE_ID_SMALL_UC", centre = Vector(26.3, 9.5, 47.8) },
            { img = 17, img_fin = 20, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.250, id = "DAMAGE_ID_SMALL_UL", centre = Vector(38.8, 0.0, 44.6) },
        },
        elans = {{ img = 8, cm_img = 50, n = 3 }, { img = 16, cm_img = 70, n = 4 }, },
    },
    ["PL_ANM_ATK06"] = { seq = "arkaia_matatabi_eveil_cmb06", apres = "PL_ANM_ATK05", drapeau = 1, duree = 1.3667,
        touches = {
            { img = 8, img_fin = 10, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 0.800, id = "DAMAGE_ID_SMALL_UL", centre = Vector(43.9, 0.0, 48.3) },
            { img = 14, img_fin = 16, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 0.800, id = "DAMAGE_ID_SMALL_UR", centre = Vector(43.9, 0.0, 48.3) },
            { img = 20, img_fin = 22, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 0.900, id = "DAMAGE_ID_STAGGER_NORMAL", centre = Vector(43.9, 0.0, 48.3) },
        },
        elans = {{ img = 7, cm_img = 35, n = 4 }, { img = 12, cm_img = 50, n = 4 }, { img = 18, cm_img = 20, n = 4 }, },
    },
    ["PL_ANM_ATK07"] = { seq = "arkaia_matatabi_eveil_cmb07", apres = "PL_ANM_ATK06", drapeau = 1, duree = 1.8000,
        touches = {
            { img = 20, img_fin = 25, os = "1kyu00t0 lhand arm04", rayon_cm = 150, pct = 1.500, id = "DAMAGE_ID_SMALL_UC", centre = Vector(68.6, 4.6, 44.1), approx = "bras de chakra : main + 60 cm" },
            { img = 26, img_fin = 28, os = "1kyu00t0 lhand arm05", rayon_cm = 150, pct = 2.000, id = "DAMAGE_ID_SMASH_SIDE_ROLL", centre = Vector(69.8, 5.6, 42.4), approx = "bras de chakra : main + 60 cm" },
            { img = 26, img_fin = 28, os = "1kyu00t0 lhand arm04", rayon_cm = 150, pct = 2.000, id = "DAMAGE_ID_SMASH_SIDE_ROLL", centre = Vector(69.8, 5.6, 42.4), approx = "bras de chakra : main + 60 cm" },
            { img = 26, img_fin = 28, os = "1kyu00t0 lhand arm03", rayon_cm = 150, pct = 2.000, id = "DAMAGE_ID_SMASH_SIDE_ROLL", centre = Vector(69.8, 5.6, 42.4), approx = "bras de chakra : main + 60 cm" },
        },
        elans = { },
    },
    ["PL_ANM_ATK08"] = { seq = "arkaia_matatabi_eveil_cmb08", apres = "PL_ANM_ATK04", drapeau = 3, duree = 1.1333,
        touches = {
            { img = 1, img_fin = 12, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.000, id = "DAMAGE_ID_SMALL_UC", centre = Vector(27.4, 0.0, 59.0) },
            { img = 13, img_fin = 16, os = "1nrv00t0", rayon_cm = 200, pct = 1.000, id = "DAMAGE_ID_RISE_SMALL", centre = Vector(34.1, 0.0, 39.7) },
        },
        elans = {{ img = 0, cm_img = 15, n = 13 }, { img = 13, cm_img = 2, n = 3 }, },
    },
    ["PL_ANM_ATK09"] = { seq = "arkaia_matatabi_eveil_cmb09", apres = "PL_ANM_ATK08", drapeau = 1, duree = 1.1333,
        touches = {
            { img = 16, img_fin = 19, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 2.000, id = "DAMAGE_ID_SMALL_UR", centre = Vector(32.2, 0.0, 61.6) },
        },
        elans = {{ img = 15, cm_img = 30, n = 0 }, },
    },
    ["PL_ANM_ATK10"] = { seq = "arkaia_matatabi_eveil_cmb10", apres = "PL_ANM_ATK09", drapeau = 1, duree = 0.9667,
        touches = {
            { img = 6, img_fin = 9, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 2.000, id = "DAMAGE_ID_SMALL_UL", centre = Vector(51.3, 0.0, 68.1) },
        },
        elans = {{ img = 4, cm_img = 30, n = 6 }, { img = 10, cm_img = 2, n = 5 }, },
    },
    ["PL_ANM_ATK11"] = { seq = "arkaia_matatabi_eveil_cmb11", apres = "PL_ANM_ATK10", drapeau = 1, duree = 1.4000,
        touches = {
            { img = 7, img_fin = 10, os = "1nrv00t0 r foot", rayon_cm = 50, pct = 0.600, id = "DAMAGE_ID_SMALL_UR", centre = Vector(31.3, -16.6, 61.7) },
            { img = 13, img_fin = 15, os = "1nrv00t0 l foot", rayon_cm = 50, pct = 0.600, id = "DAMAGE_ID_SMALL_UR", centre = Vector(36.2, -15.4, 88.7) },
            { img = 17, img_fin = 19, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 0.800, id = "DAMAGE_ID_RISE_SMALL_PUSH", centre = Vector(50.0, 0.0, 88.3) },
        },
        elans = {{ img = 3, cm_img = 17, n = 7 }, { img = 11, cm_img = 20, n = 5 }, { img = 15, cm_img = 20, n = 4 }, },
    },
    ["PL_ANM_ATK12"] = { seq = "arkaia_matatabi_eveil_cmb12", apres = "PL_ANM_ATK11", drapeau = 1, duree = 0.9667,
        touches = {
            { img = 12, img_fin = 17, os = "1nrv00t0 l foot", rayon_cm = 50, pct = 2.500, id = "DAMAGE_ID_SMASH_DOWN_BOUND", centre = Vector(33.5, 4.5, 79.1) },
        },
        elans = {{ img = 0, cm_img = 15, n = 13 }, },
    },
    ["PL_ANM_ATK13"] = { seq = "arkaia_matatabi_eveil_cmb13", apres = "PL_ANM_ATK04", drapeau = 2, duree = 1.1333,
        touches = {
            { img = 8, img_fin = 12, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 2.000, id = "DAMAGE_ID_RISE_SMALL_PUSH", centre = Vector(40.1, 0.0, 60.4) },
        },
        elans = {{ img = 6, cm_img = 50, n = 4 }, { img = 10, cm_img = 2, n = 3 }, },
    },
    ["PL_ANM_ATK14"] = { seq = "arkaia_matatabi_eveil_cmb14", apres = "PL_ANM_ATK13", drapeau = 1, duree = 1.2000,
        touches = {
            { img = 8, img_fin = 11, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.000, id = "DAMAGE_ID_LOWER_TO_UPPER", centre = Vector(41.7, 0.0, 94.1) },
            { img = 13, img_fin = 15, os = "1nrveff1_dmy01", rayon_cm = 50, pct = 1.000, id = "DAMAGE_ID_RISE_SMALL_PUSH", centre = Vector(41.8, 0.0, 110.5) },
        },
        elans = {{ img = 0, cm_img = 25, n = 3 }, { img = 3, cm_img = 35, n = 11 }, { img = 11, cm_img = 5, n = 2 }, },
    },
    ["PL_ANM_ATK15"] = { seq = "arkaia_matatabi_eveil_cmb15", apres = "PL_ANM_ATK14", drapeau = 1, duree = 0.9667,
        touches = {
            { img = 7, img_fin = 13, os = "1kyu00t0 rhand arm05", rayon_cm = 100, pct = 2.000, id = "DAMAGE_ID_RISE_SMALL", centre = Vector(28.3, -13.9, 58.6), approx = "bras de chakra : main + 60 cm" },
        },
        elans = { },
    },
    ["PL_ANM_ATK16"] = { seq = "arkaia_matatabi_eveil_cmb16", apres = "PL_ANM_ATK15", drapeau = 1, duree = 0.9000,
        touches = {
            { img = 7, img_fin = 13, os = "1kyu00t0 lhand arm05", rayon_cm = 150, pct = 2.500, id = "DAMAGE_ID_RISE", centre = Vector(63.9, 1.5, 3.8), approx = "bras de chakra : main + 60 cm" },
        },
        elans = { },
    },
}
ARK_MATATABI.EVEIL_ECHELLE_U_CM = 0.56776

