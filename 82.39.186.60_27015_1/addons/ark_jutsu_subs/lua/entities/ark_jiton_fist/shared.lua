-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_fist/shared.lua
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
ENT.PrintName = "Jiton Fist"
ENT.Category = "Arkaia | Jiton"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

game.AddParticles("particles/arkaia_impact_autoattack_2.pcf")
PrecacheParticleSystem("arkaia_slashhit_heavy_2")

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "sModel")
    self:NetworkVar("Bool", 0, "bIdle")
end

