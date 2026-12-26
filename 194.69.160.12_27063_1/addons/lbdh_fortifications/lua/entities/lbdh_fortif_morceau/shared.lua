-- oink.industries
-- lua source: addons/lbdh_fortifications/lua/entities/lbdh_fortif_morceau/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fortification (morceau de collision)"
ENT.Author = "LBDH"
ENT.Category = "LBDH Fortifications"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

--[[ Morceau invisible de la collision d'une grande fortification (sh_config.lua,
     champ morceaux). Une trace de joueur teste toutes les pieces d'une collision :
     decoupee en morceaux, le moteur ne teste que ceux dont la boite croise la trace.
     Pose et retire avec sa piece ; ses degats lui reviennent. ]]
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true -- la piece recree ses morceaux a la pose

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Fortif")
end

function ENT:GravGunPickupAllowed()
	return false
end

function ENT:CanTool(ply)
	return IsValid(ply) and ply:IsAdmin()
end

function ENT:CanProperty(ply)
	return IsValid(ply) and ply:IsAdmin()
end

