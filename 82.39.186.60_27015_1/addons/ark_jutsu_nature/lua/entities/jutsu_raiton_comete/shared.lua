-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_raiton_comete/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Comète Électrique"
ENT.Author = "Arkaïa"

ARK_JUTSU_RAITON_COMETE_PFX = {
    "arkaia_3_water_ball_50",
    "arkaia_2_moonlight_ball_add_3",
    "arkaia_2_moonlight_ball_add_2",
    "arkaia_raiton_ball_bis_c_2",
    "arkaia_0_raiton_ball_big",
}
ENT.ParticleLayers = ARK_JUTSU_RAITON_COMETE_PFX

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.Damage       = 250
ENT.StunDuration = 3
ENT.Radius       = 500
ENT.FallSpeed    = 1000
ENT.Lifetime     = 10

