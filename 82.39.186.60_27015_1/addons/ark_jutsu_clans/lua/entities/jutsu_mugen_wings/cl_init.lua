-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_mugen_wings/cl_init.lua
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
    self:SetStamp(CurTime())
    self:SetModel("models/arkaia/slayn/83/ailemugen.mdl")

    self.Progress = 0

    -- sequences resolues par id une fois (modele fixe)
    self._seqIdle = self:LookupSequence("aileidle")
    self._seqAtk  = self:LookupSequence("aileatk")
    self._curSeq  = self._seqAtk
    self:ResetSequence(self._seqAtk)

    self.ParticleRefreshTime = 0
    self:RefreshParticle()
end

function ENT:RefreshParticle()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
    end

    self.Particle = CreateParticleSystem(owner, "arkaia_0_mugen_aura", PATTACH_ABSORIGIN_FOLLOW, 0)
    if self.Particle then
        self.Particle:SetShouldDraw(true)
    end

    self.ParticleRefreshTime = CurTime() + 3
end

function ENT:Think()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:Alive() then return end

    if CurTime() >= (self.ParticleRefreshTime or 0) then
        if not IsValid(self.Particle) or self.Particle:IsFinished() then
            self:RefreshParticle()
        else
            self.ParticleRefreshTime = CurTime() + 1
        end
    end

    -- fallback hot-reload : ids re-resolus si absents
    if not self._seqIdle then
        self._seqIdle = self:LookupSequence("aileidle")
        self._seqAtk  = self:LookupSequence("aileatk")
    end

    local velocity = owner:GetVelocity():Length()
    -- ResetSequence uniquement sur transition d'etat (ids resolus a l'Initialize)
    local want = (velocity < 300 or self:GetIsDashing()) and self._seqIdle or self._seqAtk
    if self._curSeq ~= want then
        self._curSeq = want
        self:ResetSequence(want)
    end

    local cycle = 0
    if velocity > 300 then
        cycle = (CurTime() * 0.4) % 1
    else
        cycle = CurTime() % 1
    end
    self:SetCycle(cycle)

    if not self.LastCycle then self.LastCycle = cycle end
    if self.LastCycle < 0.85 and cycle >= 0.85 and velocity > 300 then
        self:EmitSound("slayn/arkaia/arkaia_jutsu_futon/futon5.wav", 75, 100, 0.4)
    end
    self.LastCycle = cycle
end

function ENT:OnRemove()
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
    end
end

function ENT:Draw()
    if (self.Progress or 0) < 1 then
        self.Progress = (self.Progress or 0) + FrameTime()
    end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    -- cache LookupBone (invalide si owner OU modele change ; false = bone absent)
    local mdl = owner:GetModel()
    if self._spineBone == nil or self._spineBoneOwner ~= owner or self._spineBoneModel ~= mdl then
        self._spineBone = owner:LookupBone("ValveBiped.Bip01_Spine2") or false
        self._spineBoneOwner = owner
        self._spineBoneModel = mdl
    end

    local boneID = self._spineBone
    if boneID == false then return end

    local pos, boneAng = owner:GetBonePosition(boneID)
    boneAng:RotateAroundAxis(boneAng:Forward(), 90)
    boneAng:RotateAroundAxis(boneAng:Right(), -90)

    local ang = Angle(boneAng.p, owner:EyeAngles().y, boneAng.r)
    self:SetPos(pos + ang:Forward() * 5)
    self:SetAngles(ang)
    self:FrameAdvance()

    if (self.Progress or 0) >= 1 then
        -- fade termine : le couple SetBlend est un no-op visuel
        self:DrawModel()
    else
        render.SetBlend(self.Progress or 0)
        self:DrawModel()
        render.SetBlend(1)
    end
end

