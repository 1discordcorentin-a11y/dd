-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_decor/shared.lua
-- Un objet posé par le festival quand la map n'en a pas mis (étal, ballots de paille) : il n'existe
-- que festival allumé. Immobile, sa collision est celle du modèle.

ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Objet du festival"
ENT.Spawnable      = false
ENT.RenderGroup    = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:CanProperty() return false end
function ENT:CanTool() return false end

