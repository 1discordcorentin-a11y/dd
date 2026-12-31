-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu_sell.lua
--[[
	SELL MINERAL MENU
--]]
function CH_Mining.SellMineralMenu( mineral_to_sell )
	local mineral_info = CH_Mining.Rocks[ mineral_to_sell ]
	local mineral_prices = CH_Mining.MineralPrices[ mineral_to_sell ]
	
	local ply = LocalPlayer()
	local player_money = CH_Mining.GetMoney( ply )
	local player_owns = ply.CH_Mining_Inventory[ mineral_to_sell ]
	
	local mineral_amount_to_sell = 0
	local mineral_amount_to_earn = 0
	
	-- Calculate bonus based on Payout skill
	local payout_level = ply:CH_Mining_GetSkillPoints( "Payout" )
	local payout_percentage = CH_Mining.Skills["Payout"].Levels[ payout_level ]
	local payout_bonus = 0
	
	local GUI_SellMineralsFrame = vgui.Create( "DFrame" )
	GUI_SellMineralsFrame:SetTitle( "" )
	GUI_SellMineralsFrame:SetSize( CH_Mining.ScrW * 0.23, CH_Mining.ScrH * 0.23 )
	GUI_SellMineralsFrame:Center()
	GUI_SellMineralsFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Mining.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.14 )

		-- Draw the top title.
		draw.SimpleText( CH_Mining.LangString( "Sell" ) .." ".. CH_Mining.LangString( mineral_info.Name ), "CH_Mining_Font_Size9", w / 2, CH_Mining.ScrH * 0.015, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Icon
		surface.SetDrawColor( mineral_info.Color )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( CH_Mining.ScrW * 0.008, h * 0.21, 50, 50 )
		
		-- Mineral name
		draw.SimpleText( CH_Mining.LangString( mineral_info.Name ), "CH_Mining_Font_Size9", CH_Mining.ScrW * 0.04, CH_Mining.ScrH * 0.06, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		surface.SetFont( "CH_Mining_Font_Size9" )
		local x, y = surface.GetTextSize( CH_Mining.FormatMoney( mineral_prices.Price ) )
		
		draw.SimpleText( CH_Mining.FormatMoney( mineral_prices.Price ), "CH_Mining_Font_Size9", CH_Mining.ScrW * 0.04, CH_Mining.ScrH * 0.08, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		--Left Text Entry BG
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.1325, CH_Mining.ScrW * 0.093, CH_Mining.ScrH * 0.04 )
		
		draw.SimpleText( player_owns .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", CH_Mining.ScrW * 0.0045, CH_Mining.ScrH * 0.12, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

		--Right Text Entry BG
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( w * 0.58, CH_Mining.ScrH * 0.1325, CH_Mining.ScrW * 0.093, CH_Mining.ScrH * 0.04 )
		
		draw.SimpleText( CH_Mining.FormatMoney( player_money ), "CH_Mining_Font_Size8", w * 0.975, CH_Mining.ScrH * 0.12, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		
		if payout_bonus > 0 then
			draw.SimpleText( CH_Mining.FormatMoney( mineral_amount_to_earn ) .." (".. CH_Mining.FormatMoney( payout_bonus ) ..")", "CH_Mining_Font_Size10", w * 0.59, CH_Mining.ScrH * 0.151, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		else
			draw.SimpleText( CH_Mining.FormatMoney( mineral_amount_to_earn ), "CH_Mining_Font_Size10", w * 0.59, CH_Mining.ScrH * 0.151, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		-- Exchange Icon
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.ArrowExchangeIcon )
		surface.DrawTexturedRect( w / 2 - 16, CH_Mining.ScrH * 0.1375, 32, 32 )
	end
	GUI_SellMineralsFrame:MakePopup()
	GUI_SellMineralsFrame:SetDraggable( false )
	GUI_SellMineralsFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_SellMineralsFrame )
	GUI_CloseMenu:SetPos( CH_Mining.ScrW * 0.2175, CH_Mining.ScrH * 0.0085 )
	GUI_CloseMenu:SetSize( 16, 16 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Red or color_white )
		surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_SellMineralsFrame:Remove()
	end
	
	local GUI_GoBack = vgui.Create( "DButton", GUI_SellMineralsFrame )
	GUI_GoBack:SetPos( CH_Mining.ScrW * 0.205, CH_Mining.ScrH * 0.0085 )
	GUI_GoBack:SetSize( 16, 16 )
	GUI_GoBack:SetText( "" )
	GUI_GoBack.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or color_white )
		surface.SetMaterial( CH_Mining.Materials.BackIcon )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_GoBack.DoClick = function()
		CH_Mining.InventoryMenu()
		
		GUI_SellMineralsFrame:Remove()
	end
	
	local GUI_TextField = vgui.Create( "DTextEntry", GUI_SellMineralsFrame )
	GUI_TextField:RequestFocus()
	GUI_TextField:SetPos( CH_Mining.ScrW * 0.008, CH_Mining.ScrH * 0.137 )
	GUI_TextField:SetSize( CH_Mining.ScrW * 0.08, CH_Mining.ScrH * 0.03 )
	GUI_TextField:SetFont( "CH_Mining_Font_Size10" )
	GUI_TextField:SetTextColor( color_white )
	GUI_TextField:SetPlaceholderText( "0" )
	GUI_TextField:SetAllowNonAsciiCharacters( false ) -- When allowing non-ASCII characters, a small box appears inside the text entry, indicating your keyboard's current language.  That makes the user unable to input some letters from German, French, Swedish, etc. alphabet. 
	GUI_TextField:SetMultiline( false )
	GUI_TextField:SetNumeric( true )
	GUI_TextField:SetDrawBackground( false )
	GUI_TextField.OnChange = function( self )
		if not tonumber( self:GetValue() ) then
			return
		end
		
		if tonumber( self:GetValue() ) > player_owns then
			self:SetText( player_owns )
		end

		mineral_amount_to_sell = math.Round( self:GetValue() )
		mineral_amount_to_earn = math.Round( self:GetValue() * mineral_prices.Price )
		payout_bonus = math.Round( mineral_amount_to_earn * payout_percentage / 100 )
	end
	
	local GUI_AutoFillButton = vgui.Create( "DButton", GUI_SellMineralsFrame )
	GUI_AutoFillButton:SetPos( CH_Mining.ScrW * 0.0875, CH_Mining.ScrH * 0.1125 )
	GUI_AutoFillButton:SetSize( 20, 20 )
	GUI_AutoFillButton:SetText( "" )
	GUI_AutoFillButton.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Green or color_white )
		surface.SetMaterial( CH_Mining.Materials.AutoFillIcon )
		surface.DrawTexturedRect( 0, 0, 20, 20 )
	end
	GUI_AutoFillButton.DoClick = function()
		GUI_TextField:SetText( player_owns )
		GUI_TextField.OnChange( GUI_TextField )
	end
	
	local GUI_SellMineralsBtn = vgui.Create( "DButton", GUI_SellMineralsFrame )
	GUI_SellMineralsBtn:SetSize( CH_Mining.ScrW * 0.221, CH_Mining.ScrH * 0.04 )
	GUI_SellMineralsBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.1815 )
	GUI_SellMineralsBtn:SetTextColor( Color( 0, 0, 0, 255 ) )
	GUI_SellMineralsBtn:SetText( "" )
	GUI_SellMineralsBtn.Paint = function( self, w, h )
		if self:IsHovered() and mineral_amount_to_sell > 0 then
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
		
			surface.SetDrawColor( CH_Mining.Colors.Red )
			surface.DrawRect( 0, 0, w, 1 )
			surface.DrawRect( 0, h-1, w, 1 )
			surface.DrawRect( w-1, 0, 1, h )
			surface.DrawRect( 0, 0, 1, h )
		else
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
			
			surface.SetDrawColor( CH_Mining.Colors.Red )
			surface.DrawRect( 0, 0, 1, 10 )
			surface.DrawRect( 0, 0, 10, 1 )
			surface.DrawRect( 0, h-10, 1, 10 )
			surface.DrawRect( 0, h-1, 10, 1 )
			surface.DrawRect( w-1, 0, 1, 10 )
			surface.DrawRect( w-10, 0, 10, 1 )
			surface.DrawRect( w-1, h-10, 1, 10 )
			surface.DrawRect( w-10, h-1, 10, 1 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Sell Minerals" ), "CH_Mining_Font_Size8", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_SellMineralsBtn.DoClick = function()
		if mineral_amount_to_sell <= 0 then
			return
		end
		
		net.Start( "CH_Mining_Net_SellMinerals" )
			net.WriteString( mineral_to_sell )
			net.WriteDouble( mineral_amount_to_sell )
		net.SendToServer()
		
		GUI_SellMineralsFrame:Remove()
	end
end
