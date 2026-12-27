-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_bitcoin_screen/cl_init.lua
include( "shared.lua" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_Bitminers.Config.DistanceTo3D2D then
		return
	end
	
	local Pos = self:GetPos()
	local Ang = self:GetAngles()
	
	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), 180 )

	-- Perf : surface 3D2D visible uniquement de face ; rien à construire vu de dos.
	local up = Ang:Up()
	local draw_pos = Pos + up * 0.5
	local to_eye = EyePos()
	to_eye:Sub( draw_pos )
	if to_eye:Dot( up ) <= 0 then
		return
	end

	local bitcoin_rate = 0
	
	if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
		if CH_CryptoCurrencies.CryptosCL[ CH_Bitminers.CryptoBTCIndexCL ] then
			bitcoin_rate = CH_CryptoCurrencies.CryptosCL[ CH_Bitminers.CryptoBTCIndexCL ].Price
		end
	else
		-- Military RP : cours du bitcoin (ressource BTC), pas celui de l'or.
		bitcoin_rate = CH_Bitminers.BitcoinScreenRate and CH_Bitminers.BitcoinScreenRate() or CH_Bitminers.Config.BitcoinRate
	end
	
	cam.Start3D2D( draw_pos, Ang, 0.1 )
		surface.SetDrawColor( CH_Bitminers.Colors.BG )
		surface.DrawRect( -560, -360, 1120, 620 )
			
		surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha2 )
		surface.SetMaterial( CH_Bitminers.Materials.BitcoinIcon )
		surface.DrawTexturedRect( -256, -300, 512, 512 )

		-- Text
		draw.SimpleTextOutlined( CH_Bitminers.LangString( "Bitcoin Price" ), "CH_Bitminers_Font_Size105", 0, -110, CH_Bitminers.Colors.Orange, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		
		draw.SimpleTextOutlined( CH_Bitminers.FormatMoney( bitcoin_rate ), "CH_Bitminers_Font_Size105", 0, -10, CH_Bitminers.Colors.Green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	cam.End3D2D()
end
