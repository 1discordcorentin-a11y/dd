-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/ch_mining_inventory.lua
local PMETA = FindMetaTable( "Player" )

function PMETA:CH_Mining_InventoryHasSpace( amount )
	-- Get total amount in inventory atm
	local total_amount = 0
	
	for k, v in pairs( self.CH_Mining_Inventory ) do
		total_amount = total_amount + v
	end
	
	-- Get our capacity skill level
	local capacity_level = self:CH_Mining_GetSkillPoints( "Capacity" )
	local max_amount = CH_Mining.Skills["Capacity"].Levels[ capacity_level ]
	
	-- Check if total cur amount + amount is above max allowed amount
	return ( total_amount + amount ) <= max_amount
end

function PMETA:CH_Mining_HasMineral( mineral, amount )
	return self.CH_Mining_Inventory[ mineral ] >= amount
end
