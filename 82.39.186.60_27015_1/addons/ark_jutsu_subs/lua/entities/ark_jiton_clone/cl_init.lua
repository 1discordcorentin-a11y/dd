-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_clone/cl_init.lua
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

local CLONE_MATERIAL = "slayn/arkaia/arkaia_ailes01/black_metal"

function ENT:Initialize()
    self.CSModel = ClientsideModel(self.Config.Model)
    if IsValid(self.CSModel) then
        self.CSModel:SetNoDraw(true)
        self.CSModel:SetMaterial(CLONE_MATERIAL)
    end

    self.LerpPos = self:GetPos()
    self.LerpAng = self:GetAngles()
    self.CurrentAnim = "run"
    self.AnimCycle = 0

    ParticleEffectAttach("arkaia_ji_02_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
    ParticleEffectAttach("arkaia_ji_03_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Think()
    if not IsValid(self.CSModel) then return end

    local dt = FrameTime()
    local targetPos = self:GetPos()
    local cursorPos = self:GetCursorPos()

    self.LerpPos = LerpVector(dt * 10, self.LerpPos, targetPos)

    local dir = (cursorPos - self.LerpPos)
    dir.z = 0
    if dir:LengthSqr() > 1 then
        local targetAng = dir:Angle()
        self.LerpAng = LerpAngle(dt * 10, self.LerpAng, targetAng)
    end

    self:UpdateAnimation(dt)
end

function ENT:UpdateAnimation(dt)
    if not IsValid(self.CSModel) then return end

    local anim = self.CurrentAnim
    local seqName = self.Config.Animations.Run

    if not self:GetIsOnGround() then
        seqName = self.Config.Animations.Fall
    end

    local seq = self.CSModel:LookupSequence(seqName)
    if seq and seq ~= -1 then
        if self.CSModel:GetSequence() ~= seq then
            self.CSModel:ResetSequence(seq)
            self.AnimCycle = 0
        end
        self.AnimCycle = self.AnimCycle + dt * self.CSModel:SequenceDuration(seq)
        self.CSModel:SetCycle(self.AnimCycle % 1)
    end

    self.CSModel:SetupBones()
end

function ENT:PlayAttackAnimation()
    if not IsValid(self.CSModel) then return end

    local seq = self.CSModel:LookupSequence(self.Config.Animations.Attack)
    if seq and seq ~= -1 then
        self.CSModel:ResetSequence(seq)
        self.AnimCycle = 0
    end

    timer.Simple(0.5, function()
        if IsValid(self) then
            self.CurrentAnim = "run"
        end
    end)
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    self.CSModel:SetPos(self.LerpPos)
    self.CSModel:SetAngles(self.LerpAng)
    self.CSModel:SetupBones()
    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end
end

net.Receive("Ark_JitonCloneAttack", function()
    local clone = net.ReadEntity()
    local target = net.ReadEntity()

    if IsValid(clone) and clone.PlayAttackAnimation then
        clone:PlayAttackAnimation()
    end
end)

