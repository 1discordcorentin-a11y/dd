-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_deiton_wolf/cl_init.lua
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

local WOLF_SCALE = 0.5
local vecScale = Vector(WOLF_SCALE, WOLF_SCALE, WOLF_SCALE)
local BORNE_MIN, BORNE_MAX = Vector(-60, -60, -10), Vector(60, 60, 80)

function ENT:Initialize()
    self.eWolf = ClientsideModel("models/arkaia/slayn/975/deiton_wolf.mdl")
    if IsValid(self.eWolf) then
        self.eWolf:SetNoDraw(true)

        local oMatrix = Matrix()
        oMatrix:Scale(vecScale)
        self.eWolf:EnableMatrix("RenderMultiply", oMatrix)
    end

    self.LerpedPos = self:GetPos()
    self.LerpedAng = self:GetAngles()

    -- Le porteur est un petit cube : ses bornes decident si le loup est dessine.
    -- On les met a la taille du loup, sinon il disparait au bord de l'ecran.
    self:SetRenderBounds(BORNE_MIN, BORNE_MAX)
end

function ENT:Draw()
    if not IsValid(self.eWolf) then return end

    local targetPos = self:GetPos()
    local targetAng = self:GetAngles() + Angle(0, -90, 0)

    local dt = FrameTime()
    self.LerpedPos = LerpVector(dt * 15, self.LerpedPos or targetPos, targetPos)
    self.LerpedAng = LerpAngle(dt * 15, self.LerpedAng or targetAng, targetAng)

    self.eWolf:SetPos(self.LerpedPos)
    self.eWolf:SetAngles(self.LerpedAng)
    self.eWolf:DrawModel()
end

function ENT:OnRemove()
    SafeRemoveEntity(self.eWolf)
end

