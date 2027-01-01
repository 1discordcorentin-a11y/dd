-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_xp.lua
net.Receive( "CH_Mining_Net_PlayerXP", function( length, ply )
	-- Setup their inventory clientside
	local ply = LocalPlayer()
	
	ply.CH_Mining_Experience = {
		["xp"] = net.ReadUInt( 32 ),
		["level"] = net.ReadUInt( 32 ),
	}
	
	-- Their jackhammer cooldown
	ply.CH_Mining_JackhammerCooling = net.ReadFloat()
	
	-- Show HUD option
	local show = net.ReadBool()
	if show then
		LocalPlayer().CH_Mining_ShowHUD = CurTime() + CH_Mining.Config.HUDShowTime
	end
end )
