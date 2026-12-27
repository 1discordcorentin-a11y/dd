-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/entities/marnal_aa_door/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Porte du boîtier AA"
ENT.Spawnable = false
ENT.DisableDuplicator = true
function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "ControlBox")
end

