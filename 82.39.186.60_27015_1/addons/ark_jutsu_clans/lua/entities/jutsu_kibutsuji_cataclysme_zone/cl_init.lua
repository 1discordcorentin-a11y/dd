-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_kibutsuji_cataclysme_zone/cl_init.lua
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

include("shared.lua")
include("autorun/kibutsuji_00_fx_constants.lua")

if CLIENT and game and game.PrecacheParticleSystem then
    local n = KIBUTSUJI_PFX_GROUND_FIRE or "arkaia_nnk_kibugroundfire_v2"
    pcall(game.PrecacheParticleSystem, n)
end

function ENT:Initialize()
end

function ENT:Think()
end

function ENT:OnRemove()
end

function ENT:Draw()
end

