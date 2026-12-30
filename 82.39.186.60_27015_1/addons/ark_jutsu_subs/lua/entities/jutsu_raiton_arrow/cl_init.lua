-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_raiton_arrow/cl_init.lua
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

    local sc = tonumber(self.VisualModelScale or ENT.VisualModelScale) or 1

    self.ArrowModel = ClientsideModel(mdl, RENDERGROUP_OPAQUE_ENTITY)
    if IsValid(self.ArrowModel) then
        self.ArrowModel:SetModelScale(sc, 0)
    end
end

function ENT:Draw()
    local m = self.ArrowModel
    if not IsValid(m) then return end

    -- Même correction que la flèche en main : ce modèle a sa pointe sur l'axe Z,
    -- donc sans -90 de pitch il pointerait vers le haut au lieu de la trajectoire.
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Right(), -90)

    m:SetPos(self:GetPos())
    m:SetAngles(ang)
    m:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.ArrowModel) then
        self.ArrowModel:Remove()
        self.ArrowModel = nil
    end
end

