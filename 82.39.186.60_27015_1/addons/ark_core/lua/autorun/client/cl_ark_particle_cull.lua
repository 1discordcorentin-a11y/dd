-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_particle_cull.lua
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

if SERVER then return end

local CULL_DIST = 1500
local CULL_DIST_SQR = CULL_DIST * CULL_DIST

hook.Add("OnEntityCreated", "ArkParticleCull_Tag", function(ent)
    if not IsValid(ent) then return end

    timer.Simple(0, function()
        if not IsValid(ent) then return end
        if ent:GetClass() ~= "info_particle_system" then return end

        local owner = ent:GetOwner()
        if IsValid(owner) and owner == LocalPlayer() then return end

        ent:SetRenderBoundsWS(ent:GetPos() - Vector(50,50,50), ent:GetPos() + Vector(50,50,50))
    end)
end)

print("[ARK PARTICLE CULL] Charge - particles distantes cullees a " .. CULL_DIST .. "u")

