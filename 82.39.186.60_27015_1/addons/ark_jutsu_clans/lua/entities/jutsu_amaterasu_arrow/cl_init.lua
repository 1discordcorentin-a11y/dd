-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_amaterasu_arrow/cl_init.lua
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
    local mdl = self.VisualModel or ENT.VisualModel
    if isstring(mdl) and mdl ~= "" then util.PrecacheModel(mdl) end

    local sc = tonumber(self.VisualModelScale or ENT.VisualModelScale) or 30

    self.ArrowModel = ClientsideModel(mdl, RENDERGROUP_OPAQUE_ENTITY)
    if IsValid(self.ArrowModel) then
        self.ArrowModel:SetModelScale(sc, 0)
    end
end

function ENT:Draw()
    local m = self.ArrowModel
    if not IsValid(m) then return end
    m:SetPos(self:GetPos())
    m:SetAngles(self:GetAngles())
    m:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.ArrowModel) then
        self.ArrowModel:Remove()
        self.ArrowModel = nil
    end
end

