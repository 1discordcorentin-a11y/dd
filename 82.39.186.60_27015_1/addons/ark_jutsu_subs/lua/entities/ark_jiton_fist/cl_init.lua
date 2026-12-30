-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_fist/cl_init.lua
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

-- Vector scratch (copie par Matrix:Scale, jamais retenu)
local SCALE_VEC = Vector()

local FIST_MODELS = {
    ["models/slayn/arkaia/arkaia_jiton_fist_droit/arkaia_jiton_fist_droit.mdl"]  = Vector(40, -30, 60),
    ["models/slayn/arkaia/arkaia_jiton_fist_gauche/arkaia_jiton_fist_gauche.mdl"] = Vector(40, 30, 60)
}

function ENT:Initialize()
    self.CSModel = nil
    self.Scale = 0
    self.SpawnTime = RealTime()
    self.flNextParticle = 0
end

function ENT:Think()

    self.Scale = Lerp(FrameTime() * 3, self.Scale, 1)
    if self.Scale > 0.99 then self.Scale = 1 end -- snap : fige la matrice

    if not IsValid(self.CSModel) then
        local mdl = self:GetsModel()
        if mdl and mdl ~= "" then
            self.CSModel = ClientsideModel(mdl)
            if IsValid(self.CSModel) then
                self.CSModel:SetNoDraw(true)
            end
            self.ModelOffset = FIST_MODELS[mdl] or Vector(40, 0, 60)
        end
    end

    if RealTime() > self.flNextParticle then
        self.flNextParticle = RealTime() + 1.5

        local parent = self:GetOwner()
        if IsValid(parent) then
            ParticleEffect("arkaia_explosion_building_lightning_2_2", parent:GetPos() + Vector(0, 0, 50), Angle(0, 0, 0))
        end
    end
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    local parent = self:GetOwner()
    if not IsValid(parent) then return end

    local eyeAng = parent:EyeAngles()
    local pos = parent:GetPos()

    local offset = self.ModelOffset or Vector(40, 0, 60)
    local forward = eyeAng:Forward()
    local right = eyeAng:Right()
    local up = eyeAng:Up()

    pos = pos + forward * offset.x + right * offset.y + up * offset.z

    local ang = eyeAng + Angle(0, 0, 0)

    self.CSModel:SetPos(pos)
    self.CSModel:SetAngles(ang)

    -- matrice re-appliquee uniquement quand le scale change (une Matrix par entite)
    if self.Scale ~= self.CSModel._appliedScale then
        self.CSModel._mtx = self.CSModel._mtx or Matrix()
        self.CSModel._mtx:Identity() -- OBLIGATOIRE : Scale multiplie
        SCALE_VEC:SetUnpacked(self.Scale, self.Scale, self.Scale)
        self.CSModel._mtx:Scale(SCALE_VEC)
        self.CSModel:EnableMatrix("RenderMultiply", self.CSModel._mtx)
        self.CSModel._appliedScale = self.Scale
    end

    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end
end

