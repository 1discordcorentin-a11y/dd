-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_barriere/shared.lua
-- L'entrée d'un stand du festival : deux poteaux, l'enseigne, un portillon à deux battants.
-- La collision est une boîte droite (jamais de VPhysics) : pleine portillon fermé, absente ouvert.

ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Entrée de stand (festival)"
ENT.Spawnable      = false
ENT.RenderGroup    = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Rang")          -- rang du stand dans ARK_FESTIVAL.ORDRE
    self:NetworkVar("Int", 1, "Largeur")       -- largeur du passage, donnée par la map
    self:NetworkVar("Float", 0, "Cap")         -- direction du dehors
    self:NetworkVar("Float", 1, "Depuis")      -- heure du dernier mouvement du portillon
    self:NetworkVar("Bool", 0, "Ouvert")
    self:NetworkVar("Bool", 1, "Portique")     -- faux : la map a sa propre enseigne
end

function ENT:CanProperty() return false end
function ENT:CanTool() return false end

