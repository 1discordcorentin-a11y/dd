-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_fond/shared.lua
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


-- Le fond du studio photo : un paysage de nos maps, tendu sur le cadre que donne la map.

ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Fond du studio photo (festival)"
ENT.Spawnable      = false
ENT.RenderGroup    = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Fond")          -- rang dans ARK_FESTIVAL.FONDS
    self:NetworkVar("Int", 1, "Avant")         -- le fond d'avant, pendant que le nouveau descend
    self:NetworkVar("Int", 2, "Largeur")
    self:NetworkVar("Int", 3, "Hauteur")
    self:NetworkVar("Float", 0, "Depuis")
end

function ENT:CanProperty() return false end
function ENT:CanTool() return false end

