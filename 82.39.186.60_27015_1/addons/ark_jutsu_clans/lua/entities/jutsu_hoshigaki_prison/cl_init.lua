-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hoshigaki_prison/cl_init.lua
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
    local owner = self:GetIsOwner()
    if IsValid(owner) and owner == LocalPlayer() then
        owner:SetDSP(15)
    end

    self:HoshiPrison_PlayIdle()
    self:SetNextClientThink(CurTime())
end

function ENT:Think()
    self:SetNextClientThink(CurTime())
    return true
end

function ENT:Draw()
end

function ENT:DrawTranslucent()
    self:FrameAdvance(FrameTime())

    render.SuppressEngineLighting(true)
    render.SetLightingMode(1)
    self:DrawModel()
    render.SetLightingMode(0)
    render.SuppressEngineLighting(false)

    if not self.GetShowDebugWireframe or not self:GetShowDebugWireframe() then return end

    local r = self:GetZoneRadius()
    if not r or r <= 0 then
        r = math.max(self:BoundingRadius(), 8)
    end
    local c = self:GetPrisonZoneCenter()
    render.DrawWireframeSphere(c, r, 28, 28, Color(80, 200, 255, 220), true)
end

function ENT:OnRemove()
    local owner = self:GetIsOwner()
    if IsValid(owner) and owner == LocalPlayer() then
        owner:SetDSP(0)
    end
end

