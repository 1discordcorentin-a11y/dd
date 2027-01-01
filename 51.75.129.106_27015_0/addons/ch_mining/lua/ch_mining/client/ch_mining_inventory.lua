-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_inventory.lua
net.Receive( "CH_Mining_Net_PlayerInventory", function( length, ply )
	-- Setup their inventory clientside
	local ply = LocalPlayer()
	
	ply.CH_Mining_Inventory = {
		["Gold"] = net.ReadUInt( 32 ),
		["Stone"] = net.ReadUInt( 32 ),
		["Iron"] = net.ReadUInt( 32 ),
		["Diamond"] = net.ReadUInt( 32 ),
		["Ruby"] = net.ReadUInt( 32 ),
		["Amethyst"] = net.ReadUInt( 32 ),
		["Rare"] = net.ReadUInt( 32 ),
		["Emerald"] = net.ReadUInt( 32 ),
		["Bloodstone"] = net.ReadUInt( 32 ),
	}
end )
