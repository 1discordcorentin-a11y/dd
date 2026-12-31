-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu_options.lua
--[[
	OPTIONS MENU
--]]
function CH_Mining.OptionsMenu()
	local ply = LocalPlayer()

	local GUI_OptionsFrame = vgui.Create( "DFrame" )
	GUI_OptionsFrame:SetTitle( "" )
	GUI_OptionsFrame:SetSize( CH_Mining.ScrW * 0.6, CH_Mining.ScrH * 0.6875 )
	GUI_OptionsFrame:Center()
	GUI_OptionsFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Mining.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.059 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Mining.LangString( "Options" ), "CH_Mining_Font_Size10", w / 2, h * 0.03, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_OptionsFrame:MakePopup()
	GUI_OptionsFrame:SetDraggable( false )
	GUI_OptionsFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_CloseMenu:SetPos( CH_Mining.ScrW * 0.582, CH_Mining.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Red or color_white )
		surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Mining.ScrW * 0.0125, CH_Mining.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_OptionsFrame:Remove()
	end
	
	local GUI_OptionsFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_OptionsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_OptionsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.0475 )
	GUI_OptionsFrameBtn:SetText( "" )
	GUI_OptionsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuDashboard )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Dashboard" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_OptionsFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.DashboardMenu()
	end

	local GUI_InventoryFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_InventoryFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_InventoryFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.095 )
	GUI_InventoryFrameBtn:SetText( "" )
	GUI_InventoryFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuInventory )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Inventory" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_InventoryFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.InventoryMenu()
	end
	
	local GUI_SkillsFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_SkillsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_SkillsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.1425 )
	GUI_SkillsFrameBtn:SetText( "" )
	GUI_SkillsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuSkills )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Skills" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_SkillsFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.SkillsMenu()
	end

	local GUI_CraftingFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_CraftingFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_CraftingFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.19 )
	GUI_CraftingFrameBtn:SetText( "" )
	GUI_CraftingFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuCrafting )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Crafting" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_CraftingFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.CraftingMenu()
	end

	local GUI_TransactionsFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_TransactionsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_TransactionsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.2375 )
	GUI_TransactionsFrameBtn:SetText( "" )
	GUI_TransactionsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuTransactions )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Transactions" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_TransactionsFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.TransactionsMenu()
	end
	
	local GUI_LeaderboardsFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_LeaderboardsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_LeaderboardsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.285 )
	GUI_LeaderboardsFrameBtn:SetText( "" )
	GUI_LeaderboardsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuLeaderboard )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Leaderboards" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_LeaderboardsFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MineralsMined" )
	end
	
	local GUI_StatsFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_StatsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_StatsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.3325 )
	GUI_StatsFrameBtn:SetText( "" )
	GUI_StatsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuStats )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Statistics" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_StatsFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.StatsMenu()
	end
	
	local GUI_OptionsFrameBtn = vgui.Create( "DButton", GUI_OptionsFrame )
	GUI_OptionsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_OptionsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.38 )
	GUI_OptionsFrameBtn:SetText( "" )
	GUI_OptionsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuOptions )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Options" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_OptionsFrameBtn.DoClick = function()
		GUI_OptionsFrame:Remove()
		
		CH_Mining.OptionsMenu()
	end
	
	-- Options
	local should_show_inventory = GetConVar( "CH_Mining_DrawMiningInventory" ):GetInt()
	local should_show_level = GetConVar( "CH_Mining_DrawMiningLevel" ):GetInt()
	
	-- The options panel
	local GUI_OptionsPanel = vgui.Create( "DPanel", GUI_OptionsFrame )
	GUI_OptionsPanel:SetSize( CH_Mining.ScrW * 0.487, CH_Mining.ScrW * 0.356 )
	GUI_OptionsPanel:SetPos( CH_Mining.ScrW * 0.109, CH_Mining.ScrH * 0.0475 )
	GUI_OptionsPanel.Paint = function( self, w, h )
		-- Background
		surface.SetDrawColor( color_transparent )
		surface.DrawRect( 0, 0, w, h )
		
		-- Top box with info
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.14 )
		
		surface.SetFont( "CH_Mining_Font_Size14" )
		local welcome_back = CH_Mining.LangString( "Hey" ) ..", ".. ply:Nick()
		local x, y = surface.GetTextSize( welcome_back )

		draw.SimpleText( welcome_back, "CH_Mining_Font_Size14", w * 0.01, h * 0.04, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.WavingHand )
		surface.DrawTexturedRect( w * 0.01 + ( x + CH_Mining.ScrW * 0.005 ), h * 0.0225, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )

		draw.SimpleText( CH_Mining.LangString( "These options allow you to customize your mining experience." ), "CH_Mining_Font_Size10", w * 0.01, h * 0.1, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Show inventory option box
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.15, w, h * 0.065 )
		
		draw.SimpleText( "Display mineral inventory on HUD?", "CH_Mining_Font_Size10", w * 0.01, h * 0.18, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Show inventory option box
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.2255, w, h * 0.065 )
		
		draw.SimpleText( "Display level progress on HUD?", "CH_Mining_Font_Size10", w * 0.01, h * 0.255, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Show inventory HUD x pos
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.3005, w, h * 0.065 )
		
		draw.SimpleText( "X position for the inventory HUD", "CH_Mining_Font_Size10", w * 0.01, h * 0.33, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Show inventory HUD y pos
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.376, w, h * 0.065 )
		
		draw.SimpleText( "Y position for the inventory HUD", "CH_Mining_Font_Size10", w * 0.01, h * 0.405, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Show level HUD x pos
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.451, w, h * 0.065 )
		
		draw.SimpleText( "X position for the level HUD", "CH_Mining_Font_Size10", w * 0.01, h * 0.48, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		-- Show level HUD y pos
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.52575, w, h * 0.065 )
		
		draw.SimpleText( "Y position for the level HUD", "CH_Mining_Font_Size10", w * 0.01, h * 0.555, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end

	local GUI_Option_ShowInventoryHUD = vgui.Create( "DCheckBox", GUI_OptionsPanel )
	GUI_Option_ShowInventoryHUD:SetPos( CH_Mining.ScrW * 0.46, CH_Mining.ScrW * 0.055 )
	GUI_Option_ShowInventoryHUD:SetSize( CH_Mining.ScrW * 0.032, CH_Mining.ScrW * 0.02 )
	if should_show_inventory == 1 then
		GUI_Option_ShowInventoryHUD:SetValue( true )
	else
		GUI_Option_ShowInventoryHUD:SetValue( false )
	end
	GUI_Option_ShowInventoryHUD.Paint = function( self, w, h )
		if self:GetChecked() then
			surface.SetDrawColor( CH_Mining.Colors.Green )
			surface.SetMaterial( CH_Mining.Materials.CheckmarkIcon )
		else
			surface.SetDrawColor( CH_Mining.Colors.Red )
			surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		end
		surface.DrawTexturedRect( w / 2 - (CH_Mining.ScrW * 0.00625), h / 2 - (CH_Mining.ScrH * 0.011115), CH_Mining.ScrW * 0.0125, CH_Mining.ScrH * 0.02223 )
	end
	GUI_Option_ShowInventoryHUD.OnChange = function( self, checked )
		if checked then
			ply:ConCommand( "CH_Mining_DrawMiningInventory 1" )
		else
			ply:ConCommand( "CH_Mining_DrawMiningInventory 0" )
		end
	end
	
	local GUI_Option_ShowLevelHUD = vgui.Create( "DCheckBox", GUI_OptionsPanel )
	GUI_Option_ShowLevelHUD:SetPos( CH_Mining.ScrW * 0.46, CH_Mining.ScrW * 0.082 )
	GUI_Option_ShowLevelHUD:SetSize( CH_Mining.ScrW * 0.032, CH_Mining.ScrW * 0.02 )
	if should_show_level == 1 then
		GUI_Option_ShowLevelHUD:SetValue( true )
	else
		GUI_Option_ShowLevelHUD:SetValue( false )
	end
	GUI_Option_ShowLevelHUD.Paint = function( self, w, h )
		if self:GetChecked() then
			surface.SetDrawColor( CH_Mining.Colors.Green )
			surface.SetMaterial( CH_Mining.Materials.CheckmarkIcon )
		else
			surface.SetDrawColor( CH_Mining.Colors.Red )
			surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		end
		surface.DrawTexturedRect( w / 2 - (CH_Mining.ScrW * 0.00625), h / 2 - (CH_Mining.ScrH * 0.011115), CH_Mining.ScrW * 0.0125, CH_Mining.ScrH * 0.02223 )
	end
	GUI_Option_ShowLevelHUD.OnChange = function( self, checked )
		if checked then
			ply:ConCommand( "CH_Mining_DrawMiningLevel 1" )
		else
			ply:ConCommand( "CH_Mining_DrawMiningLevel 0" )
		end
	end
	
	local GUI_Slider_InvX = vgui.Create( "DNumSlider", GUI_OptionsPanel )
	GUI_Slider_InvX:SetPos( CH_Mining.ScrW * 0.295, CH_Mining.ScrH * 0.195 )
	GUI_Slider_InvX:SetSize( CH_Mining.ScrW * 0.2, CH_Mining.ScrW * 0.02 )
	GUI_Slider_InvX:SetText( "" )
	GUI_Slider_InvX:SetMin( 0 )
	GUI_Slider_InvX:SetMax( 1 )
	GUI_Slider_InvX:SetDecimals( 2 )
	GUI_Slider_InvX:SetConVar( "CH_Mining_InventoryHUD_X" )
	
	local GUI_Slider_InvY = vgui.Create( "DNumSlider", GUI_OptionsPanel )
	GUI_Slider_InvY:SetPos( CH_Mining.ScrW * 0.295, CH_Mining.ScrH * 0.24 )
	GUI_Slider_InvY:SetSize( CH_Mining.ScrW * 0.2, CH_Mining.ScrW * 0.02 )
	GUI_Slider_InvY:SetText( "" )
	GUI_Slider_InvY:SetMin( 0 )
	GUI_Slider_InvY:SetMax( 1 )
	GUI_Slider_InvY:SetDecimals( 2 )
	GUI_Slider_InvY:SetConVar( "CH_Mining_InventoryHUD_Y" )
	
	local GUI_Slider_LevelX = vgui.Create( "DNumSlider", GUI_OptionsPanel )
	GUI_Slider_LevelX:SetPos( CH_Mining.ScrW * 0.295, CH_Mining.ScrH * 0.29 )
	GUI_Slider_LevelX:SetSize( CH_Mining.ScrW * 0.2, CH_Mining.ScrW * 0.02 )
	GUI_Slider_LevelX:SetText( "" )
	GUI_Slider_LevelX:SetMin( 0 )
	GUI_Slider_LevelX:SetMax( 1 )
	GUI_Slider_LevelX:SetDecimals( 2 )
	GUI_Slider_LevelX:SetConVar( "CH_Mining_LevelHUD_X" )
	
	local GUI_Slider_LevelY = vgui.Create( "DNumSlider", GUI_OptionsPanel )
	GUI_Slider_LevelY:SetPos( CH_Mining.ScrW * 0.295, CH_Mining.ScrH * 0.335 )
	GUI_Slider_LevelY:SetSize( CH_Mining.ScrW * 0.2, CH_Mining.ScrW * 0.02 )
	GUI_Slider_LevelY:SetText( "" )
	GUI_Slider_LevelY:SetMin( 0 )
	GUI_Slider_LevelY:SetMax( 1 )
	GUI_Slider_LevelY:SetDecimals( 2 )
	GUI_Slider_LevelY:SetConVar( "CH_Mining_LevelHUD_Y" )
end
