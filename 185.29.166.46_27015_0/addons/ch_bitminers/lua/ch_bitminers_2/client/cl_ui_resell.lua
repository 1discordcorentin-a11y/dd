-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/client/cl_ui_resell.lua
--[[
	RESELL MENU
--]]
net.Receive( "CH_Bitminers_Net_OpenSellBitminerMenu", function()
	if not CH_Bitminers.Config.EnableBitminerSell then
		return
	end
	
	-- Vars
	local ply = LocalPlayer()
	local ent = net.ReadEntity()
	local worth = net.ReadUInt( 32 )

	-- Menu
	local GUI_SellBitminerFrame = vgui.Create( "DFrame" )
	GUI_SellBitminerFrame:SetTitle( "" )
	GUI_SellBitminerFrame:SetSize( CH_Bitminers.ScrW * 0.25, CH_Bitminers.ScrH * 0.2 )
	GUI_SellBitminerFrame:Center()
	GUI_SellBitminerFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Bitminers.Colors.BG )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Bitminers.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.2 )
		
		surface.SetDrawColor( color_black )
		surface.DrawOutlinedRect( 0, 0, w, h * 0.2, 1 )
		
		surface.SetDrawColor( color_black )
		surface.DrawOutlinedRect( 0, 0, w, h, 1 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Bitminers.LangString( "Sell Bitminer" ), "CH_Bitminers_Font_Size10", w / 2, h * 0.1, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Sell text
		draw.SimpleText( CH_Bitminers.LangString( "Are you sure you want to sell?" ), "CH_Bitminers_Font_Size10", w / 2, h * 0.325, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Bitminers.LangString( "Your bitminer is worth" ) .." ".. CH_Bitminers.FormatMoney( worth ), "CH_Bitminers_Font_Size10", w / 2, h * 0.475, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_SellBitminerFrame:MakePopup()
	GUI_SellBitminerFrame:SetDraggable( false )
	GUI_SellBitminerFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_SellBitminerFrame )
	GUI_CloseMenu:SetPos( CH_Bitminers.ScrW * 0.2325, CH_Bitminers.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( color_white )
		if self:IsHovered() then
			surface.SetDrawColor( CH_Bitminers.Colors.Red )
		else
			surface.SetDrawColor( color_white )
		end
		surface.SetMaterial( CH_Bitminers.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, 24, 24 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_SellBitminerFrame:Remove()
	end

	local GUI_SellBtn = vgui.Create( "DButton", GUI_SellBitminerFrame )
	GUI_SellBtn:SetSize( CH_Bitminers.ScrW * 0.2, CH_Bitminers.ScrH * 0.05 )
	GUI_SellBtn:SetPos( CH_Bitminers.ScrW * 0.025, CH_Bitminers.ScrH * 0.125 )
	GUI_SellBtn:SetText( "" )
	GUI_SellBtn.Paint = function( self, w, h )
		if self:IsHovered() then
			surface.SetDrawColor( CH_Bitminers.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
		
			surface.SetDrawColor( CH_Bitminers.Colors.GMSBlue )
			surface.DrawRect( 0, 0, w, 1 )
			surface.DrawRect( 0, h-1, w, 1 )
			surface.DrawRect( w-1, 0, 1, h )
			surface.DrawRect( 0, 0, 1, h )
		else
			surface.SetDrawColor( CH_Bitminers.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
			
			surface.SetDrawColor( CH_Bitminers.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 1, 10 )
			surface.DrawRect( 0, 0, 10, 1 )
			surface.DrawRect( 0, h-10, 1, 10 )
			surface.DrawRect( 0, h-1, 10, 1 )
			surface.DrawRect( w-1, 0, 1, 10 )
			surface.DrawRect( w-10, 0, 10, 1 )
			surface.DrawRect( w-1, h-10, 1, 10 )
			surface.DrawRect( w-10, h-1, 10, 1 )
		end

		draw.SimpleText( CH_Bitminers.LangString( "Sell Bitminer" ), "CH_Bitminers_Font_Size10", w / 2, h * 0.45, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_SellBtn.DoClick = function()
		net.Start( "CH_Bitminers_Net_SellBitminer" )
			net.WriteEntity( ent )
		net.SendToServer()
		
		GUI_SellBitminerFrame:Remove()
	end
end )
