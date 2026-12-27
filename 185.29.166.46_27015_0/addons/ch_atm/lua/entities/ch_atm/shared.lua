-- oink.industries
-- lua source: addons/ch_atm/lua/entities/ch_atm/shared.lua
ENT.Base 					= "base_gmodentity"
ENT.Type 					= "anim"

ENT.PrintName 				= "ATM"
ENT.Author					= "Crap-Head"
ENT.Category 				= "ATM by Crap-Head"

-- Military RP : jamais posé depuis le menu. Les distributeurs utilisables sont les classes
-- mrp_ch_atm_france / mrp_ch_atm_russie du gamemode, placées par carte (mrp_ch_atm_placer).
ENT.Spawnable				= false
ENT.AdminSpawnable			= false

ENT.RenderGroup 			= RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance 	= true

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "IsBeingHacked" )
	self:NetworkVar( "Bool", 1, "IsHackCooldown" )
	self:NetworkVar( "Bool", 2, "IsEmergencyLockdown" )
end
