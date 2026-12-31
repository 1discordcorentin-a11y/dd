-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_prices.lua
CH_Mining.MineralPrices = CH_Mining.MineralPrices or {}

--[[
	Receive information about mineral prices on client
--]]
net.Receive( "CH_Mining_Net_MineralPrices", function( length, ply )
	local amount_of_entries = net.ReadUInt( 4 )
	
	for i = 1, amount_of_entries do
		local name = net.ReadString()
		local price = net.ReadDouble()
		local change = net.ReadDouble()
		
		CH_Mining.MineralPrices[ name ] = {
			Name = name,
			Price = price,
			Change = change,
		}
	end
end )
