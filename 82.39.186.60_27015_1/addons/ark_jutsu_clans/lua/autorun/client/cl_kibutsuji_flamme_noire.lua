-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_kibutsuji_flamme_noire.lua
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

if not CLIENT then return end

include("autorun/kibutsuji_00_fx_constants.lua")

local function precache()
    if not (game and game.PrecacheParticleSystem) then return end
    local n = KIBUTSUJI_PFX_GROUND_FIRE or "arkaia_nnk_kibugroundfire_v2"
    pcall(game.PrecacheParticleSystem, n)
end

precache()
hook.Add("InitPostEntity", "ARK_KibuFlammeNoire_PrecachePfx", precache)

