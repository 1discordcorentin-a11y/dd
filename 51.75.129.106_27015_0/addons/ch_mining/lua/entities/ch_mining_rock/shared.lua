-- oink.industries
-- lua source: addons/ch_mining/lua/entities/ch_mining_rock/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Rock"
ENT.Author = "Crap-Head"
ENT.Category = "Mining by Crap-Head"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "MineralType" )
	
	self:NetworkVar( "Int", 0, "StartMinerals" )
	self:NetworkVar( "Int", 1, "MineralsLeft" )
	
	self:NetworkVar( "Float", 0, "StartDurability" )
	self:NetworkVar( "Float", 1, "DurabilityLeft" )
	
	self:NetworkVar( "Bool", 0, "IsDead" )
	
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end
