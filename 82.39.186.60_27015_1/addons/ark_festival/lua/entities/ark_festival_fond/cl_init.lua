-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_fond/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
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

local F = ARK_FESTIVAL

function ENT:Initialize()
    local l, h = math.max(self:GetLargeur(), 64) / 2, math.max(self:GetHauteur(), 64)
    self:SetRenderBounds(Vector(-4, -l, 0), Vector(4, l, h))
end

local DUREE = 0.8                    -- s : le nouveau fond descend par-dessus l'ancien

function ENT:Draw()
    local l, h = self:GetLargeur(), self:GetHauteur()
    if l <= 0 or h <= 0 then return end
    local k = math.Clamp((CurTime() - self:GetDepuis()) / DUREE, 0, 1)
    k = 1 - (1 - k) ^ 3
    if k < 1 then F.DessinerFond(self, self:GetAvant(), l, h, 1, 0) end
    F.DessinerFond(self, self:GetFond(), l, h, k, 0.3)
end

