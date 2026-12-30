-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_pic/cl_init.lua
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

local DEFAULT_MATERIAL = "doton/white"

-- Vector scratch (copie par Matrix:Scale, jamais retenu)
local SCALE_VEC = Vector()

function ENT:Initialize()
    self.CSModel = nil
    self.LerpProgress = 0
    self.SpawnTime = RealTime()
    self.OriginalPos = self:GetPos()
    self.TargetScale = Vector(1, 1, 1)
end

function ENT:Think()

    if not IsValid(self.CSModel) then
        local mdl = self:GetClientModel()
        if mdl and mdl ~= "" then
            self.CSModel = ClientsideModel(mdl)
            if IsValid(self.CSModel) then
                self.CSModel:SetNoDraw(true)

                local matOverride = self:GetMaterialOverride()
                if matOverride and matOverride ~= "" then
                    self.CSModel:SetMaterial(matOverride)
                else
                    self.CSModel:SetMaterial(DEFAULT_MATERIAL)
                end
            end
        end
    end

    if self:GetLerpUp() then
        self.LerpProgress = math.Approach(self.LerpProgress, 1, FrameTime() * 3)
    end
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    local pos = self:GetPos()
    local ang = self:GetAngles()

    local offset = Lerp(self.LerpProgress, -80, 0)
    pos = pos + Vector(0, 0, offset)

    local target = self:GetTargetDirection()
    if IsValid(target) then
        local dir = (target:GetPos() - pos)
        if dir:LengthSqr() > 100 then
            ang = dir:Angle()
            ang:RotateAroundAxis(ang:Right(), 90)
        end
    end

    self.CSModel:SetPos(pos)
    self.CSModel:SetAngles(ang)

    -- matrice re-appliquee uniquement quand le scale change (math.Approach atteint 1 exactement)
    local scale = self.LerpProgress
    if scale ~= self.CSModel._appliedScale then
        self.CSModel._mtx = self.CSModel._mtx or Matrix()
        self.CSModel._mtx:Identity() -- OBLIGATOIRE : Scale multiplie
        SCALE_VEC:SetUnpacked(scale, scale, scale)
        self.CSModel._mtx:Scale(SCALE_VEC)
        self.CSModel:EnableMatrix("RenderMultiply", self.CSModel._mtx)
        self.CSModel._appliedScale = scale
    end

    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end
end

