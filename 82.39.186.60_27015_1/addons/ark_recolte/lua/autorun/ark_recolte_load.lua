-- oink.industries
-- lua source: addons/ark_recolte/lua/autorun/ark_recolte_load.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  ARK_RECOLTE — LE CHARGEUR
--
--  L'ordre est écrit ici plutôt que laissé au tri alphabétique du moteur.
--
--  `ark_recolte` DÉPEND DE `ark_craft` : les noms, les icônes et l'inventaire
--  des ressources y vivent. L'alphabet joue en notre faveur — `ark_craft` passe
--  avant `ark_recolte` — mais on ne s'appuie pas sur un hasard de nommage : les
--  appels au registre se font tous à l'exécution, jamais au chargement, donc
--  l'ordre entre les deux addons n'a pas d'importance.
-- ============================================================================

-- LE VOCABULAIRE DU PANNEAU EST PARTAGE, et il doit l'etre : le client ecrit
-- les memes numeros que le serveur relit. Le laisser dans le fichier serveur a
-- rendu tous les boutons muets en production.
local PARTAGE = {
    "ark_recolte/sh_recolte_res.lua",
    -- APRES le registre, jamais avant : il declare une classe d'entite par
    -- ressource posable, et il lit `Gisements` / `Posable` au chargement.
    "ark_recolte/sh_recolte_entites.lua",
    -- Les reglages, APRES le registre dont ils presentent les valeurs au
    -- panneau d'equilibrage. Partages : le panneau lit les memes bornes.
    "ark_recolte/sh_recolte_balance.lua",
}

local SERVEUR = {
    -- L'émetteur d'abord : la récolte s'y adosse.
    "ark_recolte/sv_recolte_evenement.lua",
    "ark_recolte/sv_recolte.lua",
    "ark_recolte/sv_recolte_nodes.lua",
    "ark_recolte/sv_recolte_admin.lua",
    -- Les surcharges d'equilibrage se posent sur les fiches. Apres tout le
    -- reste : il memorise les valeurs d'origine, et il faut qu'elles soient la.
    "ark_recolte/sv_recolte_balance.lua",
    -- LE PANNEAU `!pve_admin` N'EST PLUS CHARGE, ET C'EST VOULU.
    --
    -- Son ecran, son reseau et son entree SAM restent hors du jeu : le chemin
    -- de placement est le menu Q, puis l'outil PermaProps si l'on veut que le
    -- point reste. `sv_recolte_admin.lua` demeure — il porte `PeutPoser`, le
    -- diagnostic des modeles et les commandes de pose, dont le nouveau verrou
    -- de spawn se sert.
}

local CLIENT_ = {
    "ark_recolte/cl_recolte_hud.lua",
    "ark_recolte/cl_recolte_outil.lua",
    "ark_recolte/cl_recolte_calib_menu.lua",
}

if SERVER then
    for _, f in ipairs(PARTAGE) do AddCSLuaFile(f) end
    for _, f in ipairs(CLIENT_) do AddCSLuaFile(f) end

    for _, f in ipairs(PARTAGE) do include(f) end
    for _, f in ipairs(SERVEUR) do include(f) end
else
    for _, f in ipairs(PARTAGE) do include(f) end
    for _, f in ipairs(CLIENT_) do include(f) end
end

