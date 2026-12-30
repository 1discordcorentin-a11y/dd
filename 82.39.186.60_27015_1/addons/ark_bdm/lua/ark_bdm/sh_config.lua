-- oink.industries
-- lua source: addons/ark_bdm/lua/ark_bdm/sh_config.lua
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

Ark.BDM = Ark.BDM or {}
Ark.BDM.Config = Ark.BDM.Config or {}

Ark.BDM.Config["iMaxTeamMembers"] = 5
Ark.BDM.Config["iMaxTeamNameLength"] = 20

Ark.BDM.Config["tCardTypes"] = {
    ["Bronze"] = "BR",
    ["Argent"] = "AG",
    ["Or"] = "OR",
    ["VIP"] = "VP"
}

Ark.BDM.Config["tVillages"] = {
    "Konoha",
    "Oto",
    "Suna",
    "Kiri",
    "Samourai",
    "Nukenin"
}

Ark.BDM.Config["tNinjaRanks"] = {
    "Genin",
    "Genin confirme",
    "Tokubetsu Chunin",
    "Chunin",
    "Chunin confirme",
    "Tokubetsu jonin",
    "Jonin",
    "Commandant jonin",
    "Sanin",
    "Kage"
}

Ark.BDM.Config["tMissionRewards"] = {
    ["D"] = {
        ["ryos"] = 1000,
        ["pm_ninja"] = 40,
        ["pm_team"] = 20
    },
    ["C"] = {
        ["ryos"] = 1500,
        ["pm_ninja"] = 70,
        ["pm_team"] = 50
    },
    ["B"] = {
        ["ryos"] = 2000,
        ["pm_ninja"] = 130,
        ["pm_team"] = 80
    },
    ["A"] = {
        ["ryos"] = 3000,
        ["pm_ninja"] = 280,
        ["pm_team"] = 120
    },
    ["S"] = {
        ["ryos"] = 5000,
        ["pm_ninja"] = 700,
        ["pm_team"] = 180
    }
}

Ark.BDM.Config["tAuthorizedGroups"] = {
    ["superadmin"] = true,
    ["admin"] = true,
    ["gerant"] = true,
    ["bdm"] = true
}

