-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/entities/jutsu_corail_kurabu/cl_init.lua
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

local CORAL_MODEL = "models/slayn/arkaia/arkaia_coral/arkaia_coral.mdl"
local CORAL_COLORS = {
    Color(255, 100, 100), Color(255, 150, 150), Color(100, 150, 255),
    Color(150, 180, 255), Color(100, 255, 150), Color(150, 255, 180),
    Color(255, 180, 100), Color(200, 100, 255), Color(220, 150, 255),
}

function ENT:Initialize()
    self:SetRenderBounds(Vector(-250, -250, -50), Vector(250, 250, 250))

    timer.Simple(0, function()
        if not IsValid(self) then return end
        self.CSModel = ClientsideModel(CORAL_MODEL)
        if IsValid(self.CSModel) then
            self.CSModel:SetNoDraw(true)
            self.CSModel:SetColor(CORAL_COLORS[math.random(#CORAL_COLORS)])
            self.CSModel:SetModelScale(1.5, 0)
        end
    end)
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end
    self.CSModel:SetPos(self:GetPos())
    self.CSModel:SetAngles(self:GetAngles())
    self.CSModel:SetupBones()
    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then self.CSModel:Remove() end
end

