-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/client/cl_nets.lua
--[[
	NET MSG
--]]
net.Receive( "CH_Bitminers_Net_UpdateBitcoinRates", function( length, ply )
	if ply then
		if not ply:IsSuperAdmin() then
			return
		end
	end
	
	local rate = net.ReadUInt( 20 )
	CH_Bitminers.Config.BitcoinRate = math.Clamp( rate, CH_Bitminers.Config.MinBitcoinRate, CH_Bitminers.Config.MaxBitcoinRate )
	
	-- Notify everyone in chat if the config is enabled
	if CH_Bitminers.Config.NotifyPlayersChatRateUpdate then
		chat.AddText( CH_Bitminers.Colors.GMSBlue, "[Bitminers] ", color_white, CH_Bitminers.LangString( "The bitcoin exchange rate has just updated." ) )
		chat.AddText( CH_Bitminers.Colors.GMSBlue, "[Bitminers] ", color_white, CH_Bitminers.LangString( "One bitcoin exchanges for" ) .." ".. CH_Bitminers.FormatMoney( CH_Bitminers.Config.BitcoinRate ) )
	end
end )
