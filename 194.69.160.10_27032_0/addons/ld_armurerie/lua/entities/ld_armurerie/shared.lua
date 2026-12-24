-- oink.industries
-- lua source: addons/ld_armurerie/lua/entities/ld_armurerie/shared.lua
-- LockDown Armurerie - access point entity (shared)
-- Place on / against any existing prop; the client only draws a 3D2D indicator.
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Armurerie (point d'acces)"
ENT.Author = "LockDown"
ENT.Category = "LockDown"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "ArmoryId")
end

