-- oink.industries
-- lua source: addons/lbdh_fortifications/lua/entities/lbdh_fortif_base/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fortification"
ENT.Author = "LBDH"
ENT.Category = "LBDH Fortifications"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

-- Remplaces par chaque classe derivee (lbdh_fortifications/sh_fortif.lua)
ENT.Model = "models/props_junk/wood_crate001a.mdl"
ENT.FortifTaille = "petit"

-- Une fortification ne se deplace pas : ni physgun, ni gravgun, ni outils (sauf staff).
ENT.PhysgunDisabled = true

function ENT:GravGunPickupAllowed()
	return false
end

function ENT:CanTool(ply)
	return IsValid(ply) and ply:IsAdmin()
end

function ENT:CanProperty(ply)
	return IsValid(ply) and ply:IsAdmin()
end

