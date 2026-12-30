-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/jutsu_yoton_hands/cl_init.lua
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

function ENT:Initialize()
    self.ParticleCreated = false
end

function ENT:Think()
    if self.ParticleCreated then return end

    local owner = self:GetNWEntity("YotonHandOwner")
    local boneName = self:GetNWString("YotonHandBone", "")
    if not IsValid(owner) or boneName == "" then return end

    local boneID = owner:LookupBone(boneName)
    if not boneID then return end

    self.ParticleCreated = true

    local fx = CreateParticleSystem(owner, "arkaia_0_yoton_ball_01", PATTACH_POINT_FOLLOW, boneID)
    if fx then
        self.ParticleFX = fx
        fx:SetControlPoint(1, Vector(0.3, 0.3, 0.3))
    end
end

function ENT:Draw()

end

function ENT:OnRemove()
    if IsValid(self.ParticleFX) then
        self.ParticleFX:StopEmission(false, true)
    end
end

