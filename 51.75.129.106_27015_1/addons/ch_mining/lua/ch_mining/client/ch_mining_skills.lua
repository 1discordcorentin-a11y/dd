-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_skills.lua
net.Receive( "CH_Mining_Net_PlayerSkills", function( length, ply )
	-- Setup their inventory clientside
	local ply = LocalPlayer()
	
	ply.CH_Mining_Skills = {
		["Points"] = net.ReadUInt( 10 ),
		["Capacity"] = net.ReadUInt( 10 ),
		["Extraction"] = net.ReadUInt( 10 ),
		["Experience"] = net.ReadUInt( 10 ),
		["Speed"] = net.ReadUInt( 10 ),
		["Payout"] = net.ReadUInt( 10 ),
		["Chance"] = net.ReadUInt( 10 ),
	}
end )
