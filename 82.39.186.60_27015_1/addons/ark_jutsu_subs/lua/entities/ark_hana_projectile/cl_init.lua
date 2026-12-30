-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_hana_projectile/cl_init.lua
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
    self._fxAnchor = ClientsideModel("models/slayn/arkaia/arkaia_cube025x025x025/arkaia_cube025x025x025.mdl", RENDERGROUP_OTHER)
    if IsValid(self._fxAnchor) then
        self._fxAnchor:SetNoDraw(true)
        self._fxAnchor:SetPos(self:GetPos())
        self._fxAnchor:SetAngles(self:GetAngles())
        ParticleEffectAttach("arkaia_kami_01_sakura_2", PATTACH_ABSORIGIN_FOLLOW, self._fxAnchor, 0)
    end

    self._anchorPos = self:GetPos()
end

function ENT:Think()
    if IsValid(self._fxAnchor) then
        local target = self:GetPos()
        self._anchorPos = LerpVector(math.Clamp(FrameTime() * 15, 0, 1), self._anchorPos, target)
        self._fxAnchor:SetPos(self._anchorPos)
        local vel = self:GetVelocity()
        if vel:LengthSqr() > 1 then
            self._fxAnchor:SetAngles(vel:Angle())
        else
            self._fxAnchor:SetAngles(self:GetAngles())
        end
    end
    self:NextThink(CurTime())
    return true
end

function ENT:Draw()

end

function ENT:OnRemove()
    if IsValid(self._fxAnchor) then
        self._fxAnchor:StopParticles()
        self._fxAnchor:Remove()
        self._fxAnchor = nil
    end
end

