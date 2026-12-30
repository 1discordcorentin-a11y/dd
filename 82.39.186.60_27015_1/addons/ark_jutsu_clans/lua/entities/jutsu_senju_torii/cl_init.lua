-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_senju_torii/cl_init.lua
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

local TORII_MODEL = "models/arkaia/slayn/senju/log_arch.mdl"
local RED_MAT     = "eft/vertexlit/metal/metall_painter_red01"
local FALL_HEIGHT = 1500   -- hauteur de chute (unités)

function ENT:Initialize()
    -- Bounds larges : les torii tombent de très haut
    self:SetRenderBounds(Vector(-300, -300, 0), Vector(300, 300, FALL_HEIGHT + 200))

    local function makeTorii(scale)
        local m = ClientsideModel(TORII_MODEL)
        if IsValid(m) then
            m:SetParent(self)
            m:SetMaterial(RED_MAT)
            m:SetColor(Color(255, 45, 45))
            m:SetNoDraw(true)
            m:SetModelScale(scale, 0)
        end
        return m
    end

    self.t1 = makeTorii(0.13)
    self.t2 = makeTorii(0.20)
    self.t3 = makeTorii(0.30)

    self.P1 = 0
    self.P2 = 0
    self.P3 = 0
end

local function drawGate(model, p, target, fwd, right, rot)
    if not IsValid(model) then return end
    local power = math.ease.OutCirc(p)
    local pos = target:GetPos() + target:GetForward() * fwd + target:GetRight() * right
    pos.z = pos.z + (1 - power) * FALL_HEIGHT
    local ang = target:GetAngles()
    ang:RotateAroundAxis(ang:Up(), rot)
    model:SetPos(pos)
    model:SetAngles(ang)
    model:DrawModel()
end

function ENT:DrawTranslucent()
    local target = self:GetTarget()
    if not IsValid(target) then return end

    local ft = FrameTime()

    -- Porte 1
    self.P1 = math.min(1, self.P1 + ft * 3)
    drawGate(self.t1, self.P1, target, 18, -5, 135)

    -- Porte 2 : démarre à 50% de la 1
    if self.P1 >= 0.5 then
        self.P2 = math.min(1, self.P2 + ft * 3)
        drawGate(self.t2, self.P2, target, 15, 5, 45)
    end

    -- Porte 3 : démarre à 50% de la 2
    if self.P2 >= 0.5 then
        self.P3 = math.min(1, self.P3 + ft * 3)
        drawGate(self.t3, self.P3, target, 3, 8, 135)
    end
end

function ENT:OnRemove()
    SafeRemoveEntity(self.t1)
    SafeRemoveEntity(self.t2)
    SafeRemoveEntity(self.t3)
end

