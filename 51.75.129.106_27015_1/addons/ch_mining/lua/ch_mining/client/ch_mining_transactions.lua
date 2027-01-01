-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_transactions.lua
--[[
	Receive the players transactions and network it to him
--]]
net.Receive( "CH_Mining_Net_PlayerTransactions", function( len, ply )
	local ply = LocalPlayer()
	local amount_of_entries = net.ReadUInt( 6 )
	
	-- Create transactions if not exists
	ply.CH_Mining_Transactions = CH_Mining_Transactions or {}
	
	for i = 1, amount_of_entries do
		ply.CH_Mining_Transactions[ i ] = {
			Mineral = net.ReadString(),
			Amount = net.ReadUInt( 32 ),
			Price = net.ReadUInt( 32 ),
			TimeStamp = net.ReadString(),
		}
	end
end )
