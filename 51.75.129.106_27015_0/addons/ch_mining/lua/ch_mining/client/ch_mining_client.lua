-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_client.lua
--[[
	This is a method of ensuring that the player is loaded in, so we can network stuff to them (PlayerInitialSpawn is unreliable)
	-- 76561198300513464
--]]
function CH_Mining.IsPlayerLoadedIn()
	if IsValid( LocalPlayer() ) then
		net.Start( "CH_Mining_Net_HUDPaintLoad" )
		net.SendToServer()
		
		hook.Remove( "HUDPaint", "CH_Mining.IsPlayerLoadedIn" )
	end
end
hook.Add( "HUDPaint", "CH_Mining.IsPlayerLoadedIn", CH_Mining.IsPlayerLoadedIn )
