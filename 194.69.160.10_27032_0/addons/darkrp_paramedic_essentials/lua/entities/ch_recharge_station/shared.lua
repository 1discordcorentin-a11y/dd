-- oink.industries
-- lua source: addons/darkrp_paramedic_essentials/lua/entities/ch_recharge_station/shared.lua
ENT.Base 			= "base_ai" 
ENT.Type 			= "ai"

ENT.PrintName		= "Recharge Station"
ENT.Author			= "Crap-Head"
ENT.Category 		= "Paramedic Essentials"

ENT.Spawnable 		= true
ENT.AdminOnly 		= true

ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()	
	self:NetworkVar( "Int", 0, "RechargesLeft" )
end
