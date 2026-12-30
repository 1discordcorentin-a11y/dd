-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/sons/assaut.lua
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

ARK_MATATABI.AjouterSons("assaut", {
    ["arkaia_matatabi_assaut_saisie"] = {
        { t = 0.4000, son = "s_pl_se_swing_small_00.wav", hauteur = 79 },
    },
    ["arkaia_matatabi_assaut_assaut"] = {
        { t = 0.7000, son = "s_pl_se_throw_fire_00.wav", hauteur = 79 },
        { t = 1.2000, son = "s_pl_se_swing_midium_02.wav", hauteur = 100 },
        { t = 2.9333, son = "s_pl_se_swing_revs_00.wav", hauteur = 150 },
        { t = 3.0000, son = "s_pl_se_hit_fire_00.wav", hauteur = 100 },
    },
})

