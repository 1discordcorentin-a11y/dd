-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_cable_end/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Power Cable End"
ENT.Author = "Crap-Head"
ENT.Category = "Bitminers 2 by Crap-Head"

ENT.Spawnable = false
ENT.AdminSpawnable = false

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end
