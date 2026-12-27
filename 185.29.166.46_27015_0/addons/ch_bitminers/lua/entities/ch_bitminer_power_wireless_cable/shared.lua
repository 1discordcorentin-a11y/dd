-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_wireless_cable/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Wireless Power Connector"
ENT.Author = "Crap-Head"
ENT.Category = "Bitminers 2 by Crap-Head"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "Int", 0, "ConnectorID" )
	
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end
