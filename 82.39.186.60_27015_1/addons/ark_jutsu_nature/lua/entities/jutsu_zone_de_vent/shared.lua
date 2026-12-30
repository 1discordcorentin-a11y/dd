-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_zone_de_vent/shared.lua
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
ENT.PrintName = "Futon Zone de Vent"
ENT.Author = "Arkaïa"

AddCSLuaFile()
AddCSLuaFile("cl_init.lua")

ENT.Duration = 10
ENT.Radius = 250

if SERVER then
    util.PrecacheSound("slayn/arkaia/arkaia_sfx/hmz_futon.wav")
end

