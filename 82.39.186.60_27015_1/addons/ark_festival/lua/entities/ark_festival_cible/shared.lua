-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_cible/shared.lua
-- Une cible du tir aux boules : un médaillon qui se lève et tombe. Origine = la charnière, en bas.

ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Cible (festival)"
ENT.Spawnable      = false
ENT.RenderGroup    = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

ENT.RAYON = 10.5                     -- u, une fois réduite
ENT.TAILLE = 0.62                    -- les médaillons des enseignes font 34 u

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Leve")
    self:NetworkVar("Bool", 1, "Or")           -- l'étoile : trois points
    self:NetworkVar("Bool", 2, "Courte")       -- sur l'étagère, le mur l'arrête avant qu'elle se couche
    self:NetworkVar("Float", 0, "Depuis")
end

function ENT:CanProperty() return false end
function ENT:CanTool() return false end

