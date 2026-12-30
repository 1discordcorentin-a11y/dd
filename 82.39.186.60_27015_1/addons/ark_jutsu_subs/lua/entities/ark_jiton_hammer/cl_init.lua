-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_hammer/cl_init.lua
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

local HAMMER_MODEL = "models/slayn/arkaia/arkaia_jiton_hammer/arkaia_jiton_hammer.mdl"

function ENT:Initialize()
    self.CSModel = ClientsideModel(HAMMER_MODEL)
    if IsValid(self.CSModel) then
        self.CSModel:SetNoDraw(true)

        local seq = self.CSModel:LookupSequence("smash")
        if seq and seq ~= -1 then
            self.CSModel:ResetSequence(seq)
            self.CSModel:SetPlaybackRate(1)
        end
    end

    self.Scale = 0
    self.SpawnTime = RealTime()
end

function ENT:Think()

    self.Scale = Lerp(FrameTime() * 3, self.Scale, 1)

    if IsValid(self.CSModel) then
        self.CSModel:FrameAdvance(FrameTime())
    end
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    local parent = self:GetOwner()
    if not IsValid(parent) then return end

    local pos = parent:GetPos()
    local ang = parent:EyeAngles()

    local forward = ang:Forward()
    local up = ang:Up()

    pos = pos + up * 200 - forward * 300

    self.CSModel:SetPos(pos)
    self.CSModel:SetAngles(ang + Angle(-90, 0, 0))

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
    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end
end

