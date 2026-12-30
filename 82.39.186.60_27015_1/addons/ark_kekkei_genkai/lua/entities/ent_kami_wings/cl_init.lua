-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_kami_wings/cl_init.lua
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
    self.AnimCycle = 0
    self.LastFlapSound = 0
    self.ParticleL = nil
    self.ParticleR = nil
end

function ENT:Draw()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return end

    -- cache LookupBone (invalide si owner OU modele change ; false = bone absent)
    local mdl = pOwner:GetModel()
    if self._spineBone == nil or self._spineBoneOwner ~= pOwner or self._spineBoneModel ~= mdl then
        self._spineBone = pOwner:LookupBone("ValveBiped.Bip01_Spine2") or false
        self._spineBoneOwner = pOwner
        self._spineBoneModel = mdl
    end

    local boneID = self._spineBone
    if boneID == false then
        self:DrawModel()
        return
    end

    local bonePos, boneAng = pOwner:GetBonePosition(boneID)
    if not bonePos then
        self:DrawModel()
        return
    end

    local eyeAng = pOwner:EyeAngles()
    local ang = Angle(0, eyeAng.y - 90, 0)
    ang:RotateAroundAxis(ang:Right(), -90)

    self:SetPos(bonePos + eyeAng:Forward() * -5)
    self:SetAngles(ang)

    local vel = pOwner:GetVelocity():Length()
    local ct = CurTime()

    if vel > 300 then

        self.AnimCycle = self.AnimCycle + FrameTime() * 1.0
    else

        self.AnimCycle = self.AnimCycle + FrameTime() * 0.4
    end

    if self.AnimCycle >= 1 then
        self.AnimCycle = self.AnimCycle - 1
    end

    self:SetCycle(self.AnimCycle)
    self:SetPlaybackRate(0)

    if vel > 300 and self.AnimCycle > 0.85 and ct - self.LastFlapSound > 0.8 then
        self.LastFlapSound = ct
        self:EmitSound("slayn/arkaia/arkaia_jutsu_kami/04_wings_start03.wav", 55, 100, 0.4)
    end

    self:DrawModel()

    if not self:GetLightMode() then
        if not IsValid(self.ParticleR) then
            local pName = self:GetbBlack() and "arkaia_kami_tornado" or "arkaia_kami_shuriken"
            self.ParticleR = CreateParticleSystem(self, pName, PATTACH_ABSORIGIN_FOLLOW)
        end
    end
end

function ENT:OnRemove()
    if IsValid(self.ParticleR) then
        self.ParticleR:StopEmissionAndDestroyImmediately()
    end
    if IsValid(self.ParticleL) then
        self.ParticleL:StopEmissionAndDestroyImmediately()
    end
end

