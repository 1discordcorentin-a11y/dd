-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_stats.lua
net.Receive( "CH_Mining_Net_PlayerStats", function( length, ply )
	-- Setup their inventory clientside
	local ply = LocalPlayer()
	
	ply.CH_Mining_Stats = {
		["MineralsMined"] = net.ReadUInt( 32 ),
		["RocksDestroyed"] = net.ReadUInt( 32 ),
		["RocksEmptied"] = net.ReadUInt( 32 ),
		["MineralsSold"] = net.ReadUInt( 32 ),
		["MoneyEarned"] = net.ReadUInt( 32 ),
		["ItemsCrafted"] = net.ReadUInt( 32 ),
	}
end )
