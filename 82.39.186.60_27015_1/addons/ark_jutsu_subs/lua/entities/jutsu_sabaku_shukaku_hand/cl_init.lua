-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_sabaku_shukaku_hand/cl_init.lua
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

local HAND_MODEL = "models/arkaia/slayn/83/gaarahand.mdl"
local HAND_SCALE = 0.6
local TOP_HAND_SCALE = 0.8

-- Angle scratch reutilise par main (SetAngles copie la valeur)
local SCRATCH_ANG = Angle()

function ENT:Initialize()
    self.Progress = 0
    self.Hands = {}
end

function ENT:CreateHand(index, scale, sequence)
    local mdl = ClientsideModel(HAND_MODEL)
    if not IsValid(mdl) then return nil end

    mdl:SetParent(self)
    mdl:SetLocalPos(Vector(0, 0, 0))
    mdl:SetLocalAngles(Angle(0, 0, 0))
    mdl:SetNoDraw(true)
    mdl:SetModelScale(0, 0)
    mdl:SetModelScale(scale, 0.3)
    mdl:ResetSequence(mdl:LookupSequence(sequence or "gaarahandspell3"))
    mdl:SetPlaybackRate(2) -- pose une fois au spawn (plus re-pose par frame)

    self.Hands[index] = mdl
    return mdl
end

function ENT:Draw()
end

function ENT:DrawTranslucent()
    local target = self:GetTargetEntity()
    if not IsValid(target) then return end

    self.Progress = math.min((self.Progress or 0) + FrameTime() * 2, 1)

    if self.Progress < 0.5 then return end

    if not IsValid(self.Hands[1]) then
        self:CreateHand(1, HAND_SCALE, "gaarahandspell3")
        self:CreateHand(2, HAND_SCALE, "gaarahandspell3")
        self:CreateHand(3, HAND_SCALE, "gaarahandspell3")
        self:CreateHand(4, HAND_SCALE, "gaarahandspell3")
        self:CreateHand(5, TOP_HAND_SCALE, "gaarahandspell1")
    end

    local pos = target:GetPos()
    local ang = target:GetAngles()

    -- axes de base calcules une fois pour les 5 mains
    local up  = ang:Up()
    local fwd = ang:Forward()
    local rgt = ang:Right()

    local ft = FrameTime()
    local h1, h2 = self.Hands[1], self.Hands[2]
    local h3, h4, h5 = self.Hands[3], self.Hands[4], self.Hands[5]

    -- mains 1 et 2 : UN seul bloc lighting (etat equilibre meme si une main invalide)
    render.SuppressEngineLighting(true)
    render.SetLightingMode(1)

    if IsValid(h1) then
        local a = SCRATCH_ANG
        a:Set(ang)
        a:RotateAroundAxis(a:Up(), 90)
        a:RotateAroundAxis(a:Forward(), 10)
        a:RotateAroundAxis(a:Right(), 25)
        h1:SetPos(pos + up * -10 + fwd * 5 + rgt * 10)
        h1:SetAngles(a)
        h1:DrawModel()
    end

    if IsValid(h2) then
        local a = SCRATCH_ANG
        a:Set(ang)
        a:RotateAroundAxis(a:Up(), -50)
        a:RotateAroundAxis(a:Forward(), 10)
        a:RotateAroundAxis(a:Right(), 25)
        h2:SetPos(pos + up * -10 + fwd * -15 + rgt * -5)
        h2:SetAngles(a)
        h2:DrawModel()
    end

    render.SuppressEngineLighting(false)
    render.SetLightingMode(0)

    if IsValid(h1) then
        h1:FrameAdvance(ft)
        if h1:GetCycle() >= 0.9 then h1:SetCycle(0.9) end
    end
    if IsValid(h2) then
        h2:FrameAdvance(ft)
        if h2:GetCycle() >= 0.9 then h2:SetCycle(0.9) end
    end

    if IsValid(h3) then
        local a = SCRATCH_ANG
        a:Set(ang)
        a:RotateAroundAxis(a:Up(), 180)
        a:RotateAroundAxis(a:Forward(), 10)
        a:RotateAroundAxis(a:Right(), 25)
        h3:SetPos(pos + up * 10 + fwd * 20 + rgt * -10)
        h3:SetAngles(a)
        h3:DrawModel()
        h3:FrameAdvance(ft)
        if h3:GetCycle() >= 0.9 then h3:SetCycle(0.9) end
    end

    if IsValid(h4) then
        local a = SCRATCH_ANG
        a:Set(ang)
        a:RotateAroundAxis(a:Forward(), 10)
        a:RotateAroundAxis(a:Right(), 25)
        h4:SetPos(pos + up * 10 + fwd * -20 + rgt * 10)
        h4:SetAngles(a)
        h4:DrawModel()
        h4:FrameAdvance(ft)
        if h4:GetCycle() >= 0.9 then h4:SetCycle(0.9) end
    end

    if IsValid(h5) then
        local a = SCRATCH_ANG
        a:Set(ang)
        a:RotateAroundAxis(a:Up(), -10)
        a:RotateAroundAxis(a:Right(), 35)
        h5:SetPos(pos + up * 7 + fwd * -20 + rgt * -2)
        h5:SetAngles(a)
        h5:DrawModel()
        h5:FrameAdvance(ft)
        if h5:GetCycle() >= 0.9 then h5:SetCycle(0.9) end
    end
end

function ENT:OnRemove()
    for _, mdl in pairs(self.Hands or {}) do
        if IsValid(mdl) then mdl:Remove() end
    end
end

