-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_bomb/shared.lua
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
ENT.PrintName = "Jiton Bomb"
ENT.Category = "Arkaia | Jiton"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

game.AddParticles("particles/arkaia_wormhole.pcf")
game.AddParticles("particles/arkaia_d13.pcf")
game.AddParticles("particles/arkaia_bigboom_2.pcf")

PrecacheParticleSystem("arkaia_wormhole_green_large_inner_rings_2_2")
PrecacheParticleSystem("arkaia_d13armcloud")
PrecacheParticleSystem("arkaia_explosioncore_buildings_2")

