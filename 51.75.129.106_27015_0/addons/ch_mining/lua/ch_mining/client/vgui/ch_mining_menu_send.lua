-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu_send.lua
--[[
	SEND MINERALS MENU
--]]
function CH_Mining.SendMineralMenu( mineral_to_send )
	local mineral_info = CH_Mining.Rocks[ mineral_to_send ]
	local mineral_prices = CH_Mining.MineralPrices[ mineral_to_send ]
	
	local ply = LocalPlayer()
	local player_money = CH_Mining.GetMoney( ply )
	local player_owns = ply.CH_Mining_Inventory[ mineral_to_send ]
	
	local mineral_amount_to_send = 0
	local mineral_amount_to_usd = 0
	
	local GUI_SelectedPlayer_Text = CH_Mining.LangString( "Select Player" )
	local SelectedPlayer = nil
	
	local GUI_SendMineralsFrame = vgui.Create( "DFrame" )
	GUI_SendMineralsFrame:SetTitle( "" )
	GUI_SendMineralsFrame:SetSize( CH_Mining.ScrW * 0.23, CH_Mining.ScrH * 0.278 )
	GUI_SendMineralsFrame:Center()
	GUI_SendMineralsFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Mining.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.12 )

		-- Draw the top title.
		draw.SimpleText( CH_Mining.LangString( "Send" ) .." ".. CH_Mining.LangString( mineral_info.Name ), "CH_Mining_Font_Size9", w / 2, CH_Mining.ScrH * 0.015, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Icon
		surface.SetDrawColor( mineral_info.Color )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( CH_Mining.ScrW * 0.008, h * 0.1725, 50, 50 )
		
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
		draw.SimpleText( CH_Mining.FormatMoney( mineral_amount_to_usd ), "CH_Mining_Font_Size10", w * 0.59, CH_Mining.ScrH * 0.151, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Exchange Icon
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.ArrowExchangeIcon )
		surface.DrawTexturedRect( w / 2 - 16, CH_Mining.ScrH * 0.1375, 32, 32 )
	end
	GUI_SendMineralsFrame:MakePopup()
	GUI_SendMineralsFrame:SetDraggable( false )
	GUI_SendMineralsFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_SendMineralsFrame )
	GUI_CloseMenu:SetPos( CH_Mining.ScrW * 0.2175, CH_Mining.ScrH * 0.0085 )
	GUI_CloseMenu:SetSize( 16, 16 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Red or color_white )
		surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, 16, 16 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_SendMineralsFrame:Remove()
	end
	
	local GUI_GoBack = vgui.Create( "DButton", GUI_SendMineralsFrame )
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
		
		GUI_SendMineralsFrame:Remove()
	end
	
	local GUI_TextField = vgui.Create( "DTextEntry", GUI_SendMineralsFrame )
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

		mineral_amount_to_send = math.Round( self:GetValue() )
		mineral_amount_to_usd = math.Round( self:GetValue() * mineral_prices.Price )
	end
	
	local GUI_AutoFillButton = vgui.Create( "DButton", GUI_SendMineralsFrame )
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
	
	local GUI_SelectPlayer = vgui.Create( "DComboBox", GUI_SendMineralsFrame )
	GUI_SelectPlayer:SetSize( CH_Mining.ScrW * 0.221, CH_Mining.ScrH * 0.04 )
	GUI_SelectPlayer:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.1815 )
	GUI_SelectPlayer:SetValue( "" )
	GUI_SelectPlayer.OnSelect = function( index, text, data )
		GUI_SelectedPlayer_Text = data
		GUI_SelectPlayer:SetValue( "" )
	end
	for k, v in ipairs( player.GetAll() ) do
		if ply != v then
			GUI_SelectPlayer:AddChoice( v:Nick() )
		end
	end
	GUI_SelectPlayer.Paint = function( self, w, h )
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		draw.SimpleText( GUI_SelectedPlayer_Text, "CH_Mining_Font_Size8", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	
	local GUI_SendMineralsBtn = vgui.Create( "DButton", GUI_SendMineralsFrame )
	GUI_SendMineralsBtn:SetSize( CH_Mining.ScrW * 0.221, CH_Mining.ScrH * 0.04 )
	GUI_SendMineralsBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.23 )
	GUI_SendMineralsBtn:SetText( "" )
	GUI_SendMineralsBtn.Paint = function( self, w, h )
		if self:IsHovered() and mineral_amount_to_send > 0 then
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
		
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, w, 1 )
			surface.DrawRect( 0, h-1, w, 1 )
			surface.DrawRect( w-1, 0, 1, h )
			surface.DrawRect( 0, 0, 1, h )
		else
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
			
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 1, 10 )
			surface.DrawRect( 0, 0, 10, 1 )
			surface.DrawRect( 0, h-10, 1, 10 )
			surface.DrawRect( 0, h-1, 10, 1 )
			surface.DrawRect( w-1, 0, 1, 10 )
			surface.DrawRect( w-10, 0, 10, 1 )
			surface.DrawRect( w-1, h-10, 1, 10 )
			surface.DrawRect( w-10, h-1, 10, 1 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Send Minerals" ), "CH_Mining_Font_Size8", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_SendMineralsBtn.DoClick = function()
		-- First we need to find the player by looping through all players.
		for k, v in ipairs( player.GetAll() ) do
			if v:Nick() == GUI_SelectedPlayer_Text then
				SelectedPlayer = v
				break
			end
		end
		
		if not SelectedPlayer then
			return
		end
		if mineral_amount_to_send <= 0 then
			return
		end
		
		net.Start( "CH_Mining_Net_SendMinerals" )
			net.WriteString( mineral_to_send )
			net.WriteDouble( mineral_amount_to_send )
			net.WriteEntity( SelectedPlayer )
		net.SendToServer()
		
		GUI_SendMineralsFrame:Remove()
	end
end
