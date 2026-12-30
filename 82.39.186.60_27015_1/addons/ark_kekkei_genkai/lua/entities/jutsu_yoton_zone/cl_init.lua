-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/jutsu_yoton_zone/cl_init.lua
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

if CLIENT then
    net.Receive("Ark_YotonZone_StopFX", function()
        local e = net.ReadEntity()
        if IsValid(e) then e:StopParticles() end
    end)
end

function ENT:Initialize()
    self:SetRenderBounds(Vector(-500, -500, -100), Vector(500, 500, 300))
    PrecacheParticleSystem("arkaia_9_snowarea_ground_copy")
    ParticleEffectAttach("arkaia_9_snowarea_ground_copy", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Draw()

end

function ENT:OnRemove()
    self:StopParticles()
end

