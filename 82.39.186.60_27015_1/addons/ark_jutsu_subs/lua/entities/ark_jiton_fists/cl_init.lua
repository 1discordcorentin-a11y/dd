-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_fists/cl_init.lua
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

local SCALE_VEC = Vector()

local FIST_MODEL = "models/slayn/arkaia/arkaia_hand_dontuse_v2/arkaia_hand_dontuse_v2.mdl"
local FIST_SCALE = 0.17
local FIST_OFFSET = Vector(0, 0, 50)

function ENT:Initialize()
    self.CSModel = ClientsideModel(FIST_MODEL)
    if IsValid(self.CSModel) then
        self.CSModel:SetNoDraw(true)
        local idleSeq = self.CSModel:LookupSequence("idle")
        if idleSeq and idleSeq >= 0 then
            self.CSModel:ResetSequence(idleSeq)
            self.CSModel:SetPlaybackRate(1)
        end
    end

    self.LerpPos   = self:GetPos() + FIST_OFFSET
    self.LerpAng   = Angle(0, 0, 0)
    self.Scale     = 0
    self.SpawnTime = RealTime()

    ParticleEffectAttach("arkaia_ji_05_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
end

function ENT:Think()
    self.Scale = Lerp(FrameTime() * 5, self.Scale, FIST_SCALE)

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local parent = self:GetParent()
    local eyeAng = owner:EyeAngles()
    eyeAng.p = 0

    local targetPos
    if parent == owner then
        targetPos = owner:GetPos() + eyeAng:Forward() * 150 + FIST_OFFSET
    else
        targetPos = self:GetPos()
    end

    local lerpRate = (parent == owner) and 15 or 8
    self.LerpPos = LerpVector(FrameTime() * lerpRate, self.LerpPos, targetPos)
    self.LerpAng = LerpAngle(FrameTime() * 5, self.LerpAng, eyeAng)
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    self.CSModel:SetPos(self.LerpPos)
    self.CSModel:SetAngles(self.LerpAng)

    -- Cache porte par le modele : une recreation reapplique toujours la taille.
    if self.CSModel._appliedScale ~= self.Scale then
        self.CSModel._mtx = self.CSModel._mtx or Matrix()
        self.CSModel._mtx:Identity()
        SCALE_VEC:SetUnpacked(self.Scale, self.Scale, self.Scale)
        self.CSModel._mtx:Scale(SCALE_VEC)
        self.CSModel:EnableMatrix("RenderMultiply", self.CSModel._mtx)
        self.CSModel._appliedScale = self.Scale
    end

    self.CSModel:SetupBones()
    self.CSModel:FrameAdvance(FrameTime())
    if self.CSModel:GetCycle() > 0.95 then
        self.CSModel:SetCycle(0)
    end
    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end
end

