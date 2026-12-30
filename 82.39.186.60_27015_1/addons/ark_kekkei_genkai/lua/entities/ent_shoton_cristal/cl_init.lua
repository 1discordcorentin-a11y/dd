-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_shoton_cristal/cl_init.lua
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
    self._cmodel = ClientsideModel("models/ark_s_custom_assets_ark_g/crystal02_kg.mdl", RENDERGROUP_BOTH)
    if IsValid(self._cmodel) then
        self._cmodel:SetModelScale(0.1, 0)
        self._cmodel:DrawShadow(true)
    end

    self._particle = CreateParticleSystem(self, "arkaia_crystal_explosion_2", PATTACH_ABSORIGIN_FOLLOW, 0)
end

function ENT:Draw()
    if not IsValid(self._cmodel) then return end

    local ang = self:GetAngles()
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        local vel = phys:GetVelocity()
        if vel and vel:LengthSqr() > 1 then
            ang = vel:GetNormalized():Angle()
            ang:RotateAroundAxis(ang:Right(), 90)
        end
    end

    self._cmodel:SetPos(self:GetPos())
    self._cmodel:SetAngles(ang)
    self._cmodel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self._cmodel) then
        self._cmodel:Remove()
        self._cmodel = nil
    end

    if IsValid(self._particle) then
        self._particle:StopEmission()
        self._particle = nil
    end
end

