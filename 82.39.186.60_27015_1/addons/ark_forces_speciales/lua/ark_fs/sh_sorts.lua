-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/sh_sorts.lua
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

-- FORCES SPÉCIALES : les techniques (Slayn, 18/11/2026). Le sceau, l'ombre et la traque sont des techniques qu'on
-- range dans ses slots, plus des boutons de tablette. Elles ne s'achètent ni ne s'apprennent : le serveur les
-- donne et les reprend lui-même (sv_sorts.lua) — l'ombre et la traque à tout porteur du sceau, le sceau au seul
-- gérant. `hidden` + `no_scroll` : invisibles du catalogue tant qu'on ne les a pas, aucun parchemin.
-- Tous les chiffres sont des clés de niveau (réglables au panneau d'équilibrage).

SUB_JUTSU_TREE = SUB_JUTSU_TREE or {}

local CAT = "Forces spéciales"

SUB_JUTSU_TREE["sub_fs_sceau"] = {
    name             = "Sceau des forces spéciales",
    rank             = "S",
    max_level        = 1,
    skill_point_cost = 0,
    category         = CAT,
    icon             = "ark_sub_hd/ark_sceau_des_forces_speciales",
    hidden           = true,
    no_scroll        = true,
    levels = {
        [1] = {
            description = "Le gérant prend la main d'un ninja de son village et trace le sceau au creux de sa paume. "
                .. "S'il tend la main, il rejoint les forces spéciales sous un nom de code tiré au hasard.",
            chakra_cost = 0,
            cooldown    = 5,
            range       = 140,
        },
    },
}

SUB_JUTSU_TREE["sub_fs_ombre"] = {
    name             = "Fondu dans l'ombre",
    rank             = "A",
    max_level        = 1,
    skill_point_cost = 0,
    category         = CAT,
    icon             = "ark_sub_hd/ark_fondu_dans_l_ombre",
    hidden           = true,
    no_scroll        = true,
    levels = {
        [1] = {
            description = "L'agent se dissout dans une gerbe d'encre : invisible et silencieux. Ses camarades le "
                .. "devinent en silhouette. Sans limite de durée ni recharge. Attaquer ou être touché le révèle. "
                .. "Relancer pour sortir de l'ombre.",
            chakra_cost = 0,
        },
    },
}

SUB_JUTSU_TREE["sub_fs_traque"] = {
    name             = "Traque",
    rank             = "B",
    max_level        = 1,
    skill_point_cost = 0,
    category         = CAT,
    icon             = "ark_sub_hd/ark_traque",
    hidden           = true,
    no_scroll        = true,
    levels = {
        [1] = {
            description = "L'agent lit le sol : les derniers pas de chacun apparaissent autour de lui, une couleur par "
                .. "marcheur, les plus frais en clair. Même un ninja invisible laisse sa piste.",
            chakra_cost = 0,
            cooldown    = 30,
            duration    = 30,
            range       = 1600,  -- u autour de l'agent
            historique  = 180,   -- s : âge maximal des pas montrés
        },
    },
}

-- lecture d'un niveau (surcharges du panneau comprises côté serveur)
function ARK_FS.ConfigSort(jid)
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        local c = ARK_SUBJUTSU_SV.GetJutsuConfig(jid, 1)
        if c then return c end
    end
    local d = SUB_JUTSU_TREE[jid]
    return d and d.levels and d.levels[1] or {}
end

