-- oink.industries
-- lua source: addons/advanced_jewelry_robbery/lua/entities/jewelryrobbery_glass_base/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Jewelry glass"
ENT.Category = "Advanced Robbery"
ENT.Author = "Venatuss"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar( 'Bool', 0, 'IsBroken' )

	if SERVER then
		self:SetIsBroken( false )
	end
end
