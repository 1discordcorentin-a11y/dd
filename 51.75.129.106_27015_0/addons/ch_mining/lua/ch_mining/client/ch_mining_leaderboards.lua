-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_leaderboards.lua
CH_Mining.Leaderboards = CH_Mining.Leaderboards or {}

--[[
	Receive the leaderboard and update the CL table
--]]
net.Receive( "CH_Mining_Net_Leaderboards", function( len, ply )
	local ply = LocalPlayer()
	local temp_table = {}
	
	local leaderboard = net.ReadString()
	local amount_of_entries = net.ReadUInt( 5 )
	
	for i = 1, amount_of_entries do
		temp_table[ i ] = {
			Name = net.ReadString(),
			Amount = net.ReadDouble(),
		}
	end
	
	CH_Mining.Leaderboards[ leaderboard ] = temp_table
end )
