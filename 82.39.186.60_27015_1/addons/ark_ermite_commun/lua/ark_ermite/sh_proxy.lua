-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_ermite/sh_proxy.lua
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

local E = ARK_ERMITE

E.NET_ETAT    = "ArkErm_Etat"
E.NET_REPRISE = "ArkErm_Reprise"

E.PROXY_MODELE = "models/slayn/arkaia/arkaia_ermite_01/anims/arkaia_ermite_anims.mdl"
E.PROXY_FONDU_ENTREE = 0.2
E.PROXY_FONDU_SORTIE = 0.3

E.ANIMS_PROXY = {
    ["arkaia_ermite_d101nj1_start"] = { duree = 1.7333, boucle = false },
    ["arkaia_ermite_d101nj1_air_start"] = { duree = 1.7333, boucle = false },
    ["arkaia_ermite_d101nj2_start"] = { duree = 1.0000, boucle = false, haut = true },
    ["arkaia_ermite_d101nj2_air_start"] = { duree = 0.5000, boucle = false },
    ["arkaia_ermite_d101nj3_start"] = { duree = 3.0000, boucle = false },
    ["arkaia_ermite_d101nj3_air_start"] = { duree = 3.0000, boucle = false },
    ["arkaia_ermite_d101nj3_secondary"] = { duree = 3.5000, boucle = false },
    ["arkaia_ermite_d101nj3_air_secondary"] = { duree = 3.5000, boucle = false },
    ["arkaia_ermite_d102nj1_start"] = { duree = 0.6667, boucle = false },
    ["arkaia_ermite_d102nj1_loop"] = { duree = 0.5000, boucle = true },
    ["arkaia_ermite_d102nj1_end"] = { duree = 2.2667, boucle = false },
    ["arkaia_ermite_d102nj1_end_composite"] = { duree = 1.8333, boucle = false },
    ["arkaia_ermite_d102nj1_attack_a"] = { duree = 2.3667, boucle = false },
    ["arkaia_ermite_d102nj1_air_start"] = { duree = 0.6667, boucle = false },
    ["arkaia_ermite_d102nj1_air_loop"] = { duree = 0.5000, boucle = true },
    ["arkaia_ermite_d102nj1_air_end"] = { duree = 1.5333, boucle = false },
    ["arkaia_ermite_d102nj1_air_end_composite"] = { duree = 1.1000, boucle = false },
    ["arkaia_ermite_d102nj1_air_attack_a"] = { duree = 2.1333, boucle = false },
    ["arkaia_ermite_d102nj1_air_attack_b"] = { duree = 0.8333, boucle = false },
    ["arkaia_ermite_d102nj1_air_attack_c"] = { duree = 0.8333, boucle = false },
    ["arkaia_ermite_d102nj2_start"] = { duree = 1.4333, boucle = false },
    ["arkaia_ermite_d102nj2_start_composite"] = { duree = 1.0000, boucle = false },
    ["arkaia_ermite_d102nj2_loop"] = { duree = 2.0000, boucle = true },
    ["arkaia_ermite_d102nj2_end"] = { duree = 1.4333, boucle = false },
    ["arkaia_ermite_d102nj2_throw_kunai"] = { duree = 0.9667, boucle = false },
    ["arkaia_ermite_d102nj2_throw_shuriken"] = { duree = 0.8333, boucle = false },
    ["arkaia_ermite_d102nj2_air_start"] = { duree = 0.6667, boucle = false },
    ["arkaia_ermite_d102nj2_air_loop"] = { duree = 1.1667, boucle = true },
    ["arkaia_ermite_d102nj2_air_land"] = { duree = 0.8333, boucle = false },
    ["arkaia_ermite_d102nj2_air_end"] = { duree = 1.0000, boucle = false },
    ["arkaia_ermite_d102nj2_air_end_composite"] = { duree = 0.5333, boucle = false },
    ["arkaia_ermite_d102nj2_land_loop"] = { duree = 1.5000, boucle = true },
    ["arkaia_ermite_d102nj2_land_end"] = { duree = 0.8333, boucle = false },
    ["arkaia_ermite_d102nj2_wall_start"] = { duree = 0.8333, boucle = false },
    ["arkaia_ermite_d102nj2_air_throw_kunai"] = { duree = 0.8333, boucle = false },
    ["arkaia_ermite_d102nj2_air_throw_shuriken"] = { duree = 0.6667, boucle = false },

    ["arkaia_ermite_sumnj11_summon_start"] = { duree = 2.3556, boucle = false },
    ["arkaia_ermite_sumnj11_attack"] = { duree = 1.6111, boucle = false },
}

E.PROXY_MODELE_REACTIONS = "models/slayn/arkaia/arkaia_ermite_01/anims/arkaia_ermite_reactions.mdl"
for seq, d in pairs({
    ["arkaia_m_beaten_stagger_belly"] = { 2.0000 },
    ["arkaia_m_beaten_aerial_stagger_belly"] = { 2.0000 },
    ["arkaia_m_beaten_blasted"] = { 1.4889 },
    ["arkaia_m_beaten_spinblowoff"] = { 1.3333 },
    ["arkaia_m_beaten_spinblowoff_conect_tostand"] = { 1.2667 },
    ["arkaia_m_beaten_bind_loop"] = { 1.0000, true },
    ["arkaia_m_beaten_electricshock_end"] = { 0.6000 },
}) do
    E.ANIMS_PROXY[seq] = { duree = d[1], boucle = d[2] or false, modele = E.PROXY_MODELE_REACTIONS }
end

E.CRAPAUDS_ORDRE = { "fukasaku", "shima", "langue" }
E.CRAPAUDS_MODELES = {
    fukasaku = "models/slayn/arkaia/arkaia_ermite_01/d101/fukasaku.mdl",
    shima    = "models/slayn/arkaia/arkaia_ermite_01/d101/shima.mdl",
    langue   = "models/slayn/arkaia/arkaia_ermite_01/d101/shima_langue.mdl",
}

E.CRAPAUDS_REPOS = { fukasaku = "idle", shima = "idle", langue = "repos" }

E.CRAPAUDS_DUREES = {
    fukasaku = { idle = 0.500, souffle_vent = 1.733, jet_eau_debut = 0.650, jet_eau_boucle = 0.367, jet_eau_fin = 0.633, chant_debut = 0.583, chant_boucle = 0.417, chant_fin = 0.667, gamarinsho_debut = 0.833, gamarinsho_boucle = 1.333, gamarinsho_secondaire = 3.500, gamarinsho_jiraiya_debut = 0.833, gamarinsho_jiraiya_boucle = 1.333, gamarinsho_jiraiya_secondaire = 3.500 },
    shima = { idle = 0.500, souffle_feu = 1.733, langue_debut = 0.583, langue_boucle = 0.417, langue_fin = 0.667, chant_debut = 0.650, chant_boucle = 0.367, chant_fin = 0.633, gamarinsho_debut = 0.833, gamarinsho_boucle = 1.333, gamarinsho_secondaire = 3.500, gamarinsho_jiraiya_debut = 0.833, gamarinsho_jiraiya_boucle = 1.333, gamarinsho_jiraiya_secondaire = 3.500 },
    langue = { repos = 0.032, sortie = 0.274, prise = 0.000, rentree = 0.274 },
}
E.LANGUE_LONGUEUR = 315
E.LANGUE_VITESSE_RENTREE = 0.5

if SERVER then
    util.AddNetworkString(E.NET_ETAT)
    util.AddNetworkString(E.NET_REPRISE)
    util.PrecacheModel(E.PROXY_MODELE)
    util.PrecacheModel(E.PROXY_MODELE_REACTIONS)
    for _, m in pairs(E.CRAPAUDS_MODELES) do util.PrecacheModel(m) end
end

