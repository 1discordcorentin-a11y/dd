-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_kakuzu_bras/cl_init.lua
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

local MDL_R = "models/fire_model/arkaia/ninjustu/kakuzu/kakuzu_hand_r.mdl"
local MDL_L = "models/fire_model/arkaia/ninjustu/kakuzu/kakuzu_hand_l.mdl"

local ATT_R = "anim_attachment_RH"
local ATT_L = "anim_attachment_LH"

local cv_off_r_x = CreateClientConVar("ark_kbras_r_x",     "0", true, false, "Offset X bras droit")
local cv_off_r_y = CreateClientConVar("ark_kbras_r_y",     "0", true, false, "Offset Y bras droit")
local cv_off_r_z = CreateClientConVar("ark_kbras_r_z",     "0", true, false, "Offset Z bras droit")
local cv_ang_r_p = CreateClientConVar("ark_kbras_r_pitch", "0", true, false, "Pitch bras droit")
local cv_ang_r_y = CreateClientConVar("ark_kbras_r_yaw",   "0", true, false, "Yaw bras droit")
local cv_ang_r_r = CreateClientConVar("ark_kbras_r_roll",  "0", true, false, "Roll bras droit")

local cv_off_l_x = CreateClientConVar("ark_kbras_l_x",     "0", true, false, "Offset X bras gauche")
local cv_off_l_y = CreateClientConVar("ark_kbras_l_y",     "0", true, false, "Offset Y bras gauche")
local cv_off_l_z = CreateClientConVar("ark_kbras_l_z",     "0", true, false, "Offset Z bras gauche")
local cv_ang_l_p = CreateClientConVar("ark_kbras_l_pitch", "0", true, false, "Pitch bras gauche")
local cv_ang_l_y = CreateClientConVar("ark_kbras_l_yaw",   "0", true, false, "Yaw bras gauche")
local cv_ang_l_r = CreateClientConVar("ark_kbras_l_roll",  "0", true, false, "Roll bras gauche")

local function PlaySeq(mdl, name)
    if not IsValid(mdl) then return false end
    local seq = mdl:LookupSequence(name)
    if not seq or seq < 0 then return false end
    mdl:ResetSequence(seq)
    mdl:SetCycle(0)
    mdl:SetPlaybackRate(1)
    return true
end

local function FreezeOnFirstFrame(mdl)
    if not IsValid(mdl) then return end
    mdl:SetCycle(0)
    mdl:SetPlaybackRate(0)
end

local function EnsureModels(self, owner)
    if not IsValid(self._mdlR) then
        self._mdlR = ClientsideModel(MDL_R, RENDERGROUP_OPAQUE)
        if IsValid(self._mdlR) then
            self._mdlR:SetNoDraw(true)
            self._mdlR:SetPlaybackRate(0)
            self._mdlR:SetCycle(0)
            local att = owner:LookupAttachment(ATT_R)
            if att and att > 0 then
                self._mdlR:SetParent(owner, att)
            else
                self._mdlR:SetParent(owner)
            end
        end
    end
    if not IsValid(self._mdlL) then
        self._mdlL = ClientsideModel(MDL_L, RENDERGROUP_OPAQUE)
        if IsValid(self._mdlL) then
            self._mdlL:SetNoDraw(true)
            self._mdlL:SetPlaybackRate(0)
            self._mdlL:SetCycle(0)
            local att = owner:LookupAttachment(ATT_L)
            if att and att > 0 then
                self._mdlL:SetParent(owner, att)
            else
                self._mdlL:SetParent(owner)
            end
        end
    end
end

local function ApplyLocalOffset(mdl, x, y, z, p, yaw, r)
    if not IsValid(mdl) then return end
    mdl:SetLocalPos(Vector(x, y, z))
    mdl:SetLocalAngles(Angle(p, yaw, r))
end

function ENT:Initialize()
    self._mdlR = nil
    self._mdlL = nil
    self._lastTickR = 0
    self._lastTickL = 0
    self._playingR = false
    self._playingL = false
    self:SetRenderBounds(Vector(-150, -150, -150), Vector(150, 150, 150))
end

function ENT:Draw()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    EnsureModels(self, owner)

    local now = CurTime()

    local tR = self:GetPlayTickR()
    if tR ~= self._lastTickR then
        self._lastTickR = tR
        local seq = self:GetAttackSeqR()
        if seq > 0 and IsValid(self._mdlR) then
            if PlaySeq(self._mdlR, "attack" .. seq) then
                self._playingR = true
            end
        end
    end

    local tL = self:GetPlayTickL()
    if tL ~= self._lastTickL then
        self._lastTickL = tL
        local seq = self:GetAttackSeqL()
        if seq > 0 and IsValid(self._mdlL) then
            if PlaySeq(self._mdlL, "attack" .. seq) then
                self._playingL = true
            end
        end
    end

    if self._playingR and now >= self:GetAttackEndR() then
        self._playingR = false
        FreezeOnFirstFrame(self._mdlR)
    end
    if self._playingL and now >= self:GetAttackEndL() then
        self._playingL = false
        FreezeOnFirstFrame(self._mdlL)
    end

    ApplyLocalOffset(self._mdlR,
        cv_off_r_x:GetFloat(), cv_off_r_y:GetFloat(), cv_off_r_z:GetFloat(),
        cv_ang_r_p:GetFloat(), cv_ang_r_y:GetFloat(), cv_ang_r_r:GetFloat())
    ApplyLocalOffset(self._mdlL,
        cv_off_l_x:GetFloat(), cv_off_l_y:GetFloat(), cv_off_l_z:GetFloat(),
        cv_ang_l_p:GetFloat(), cv_ang_l_y:GetFloat(), cv_ang_l_r:GetFloat())

    if IsValid(self._mdlR) then
        self._mdlR:SetupBones()
        self._mdlR:DrawModel()
    end
    if IsValid(self._mdlL) then
        self._mdlL:SetupBones()
        self._mdlL:DrawModel()
    end
end

function ENT:Think()
    if self._playingR and IsValid(self._mdlR) then
        self._mdlR:SetPlaybackRate(1)
        self._mdlR:FrameAdvance(FrameTime())
    end
    if self._playingL and IsValid(self._mdlL) then
        self._mdlL:SetPlaybackRate(1)
        self._mdlL:FrameAdvance(FrameTime())
    end
    self:SetNextClientThink(CurTime())
    return true
end

function ENT:OnRemove()
    if IsValid(self._mdlR) then self._mdlR:Remove() self._mdlR = nil end
    if IsValid(self._mdlL) then self._mdlL:Remove() self._mdlL = nil end
end

