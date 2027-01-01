-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu_leaderboards.lua
--[[
	MINING MENU
--]]
function CH_Mining.LeaderboardsMenu( leaderboard )
	local ply = LocalPlayer()

	local GUI_LeaderboardsFrame = vgui.Create( "DFrame" )
	GUI_LeaderboardsFrame:SetTitle( "" )
	GUI_LeaderboardsFrame:SetSize( CH_Mining.ScrW * 0.6, CH_Mining.ScrH * 0.6875 )
	GUI_LeaderboardsFrame:Center()
	GUI_LeaderboardsFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Mining.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.059 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Mining.LangString( "Leaderboards" ), "CH_Mining_Font_Size10", w / 2, h * 0.03, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		--[[ Draw title of list
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( w * 0.182, h * 0.07, w * 0.812, h * 0.059 )
		
		draw.SimpleText( CH_Mining.LangString( "Mineral Sold" ), "CH_Mining_Font_Size10", w * 0.245, h * 0.095, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.LangString( "Amount" ), "CH_Mining_Font_Size10", w * 0.421, h * 0.095, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.LangString( "Earnings" ), "CH_Mining_Font_Size10", w * 0.58, h * 0.095, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.LangString( "Timestamp" ), "CH_Mining_Font_Size10", w * 0.72, h * 0.095, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		--]]
	end
	GUI_LeaderboardsFrame:MakePopup()
	GUI_LeaderboardsFrame:SetDraggable( false )
	GUI_LeaderboardsFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_CloseMenu:SetPos( CH_Mining.ScrW * 0.582, CH_Mining.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Red or color_white )
		surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Mining.ScrW * 0.0125, CH_Mining.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_DashboardFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_DashboardFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.0475 )
	GUI_DashboardFrameBtn:SetText( "" )
	GUI_DashboardFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuDashboard )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Dashboard" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_DashboardFrameBtn.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.DashboardMenu()
	end

	local GUI_InventoryFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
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
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.InventoryMenu()
	end
	
	local GUI_SkillsFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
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
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.SkillsMenu()
	end

	local GUI_CraftingFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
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
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.CraftingMenu()
	end
	
	local GUI_TransactionsFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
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
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.TransactionsMenu()
	end
	
	local GUI_LeaderboardsFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_LeaderboardsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_LeaderboardsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.285 )
	GUI_LeaderboardsFrameBtn:SetText( "" )
	GUI_LeaderboardsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuLeaderboard )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Leaderboards" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_LeaderboardsFrameBtn.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MineralsMined" )
	end
	
	local GUI_StatsFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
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
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.StatsMenu()
	end
	
	local GUI_OptionsFrameBtn = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_OptionsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_OptionsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.38 )
	GUI_OptionsFrameBtn:SetText( "" )
	GUI_OptionsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuOptions )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Options" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, self:IsHovered() and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_OptionsFrameBtn.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.OptionsMenu()
	end
	
	-- Select leaderboard buttons
	local GUI_Board_MineralsMined = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_Board_MineralsMined:SetSize( CH_Mining.ScrW * 0.0775, CH_Mining.ScrH * 0.04 )
	GUI_Board_MineralsMined:SetPos( CH_Mining.ScrW * 0.109, CH_Mining.ScrH * 0.0475 )
	GUI_Board_MineralsMined:SetText( "" )
	GUI_Board_MineralsMined.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		if leaderboard == "MineralsMined" then
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Minerals Mined" ), "CH_Mining_Font_Size8", w / 2, h * 0.475, ( leaderboard == "MineralsMined" ) and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_Board_MineralsMined.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MineralsMined" )
	end
	
	local GUI_Board_MineralsMined = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_Board_MineralsMined:SetSize( CH_Mining.ScrW * 0.0775, CH_Mining.ScrH * 0.04 )
	GUI_Board_MineralsMined:SetPos( CH_Mining.ScrW * 0.191, CH_Mining.ScrH * 0.0475 )
	GUI_Board_MineralsMined:SetText( "" )
	GUI_Board_MineralsMined.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		if leaderboard == "RocksDestroyed" then
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Rocks Destroyed" ), "CH_Mining_Font_Size8", w / 2, h * 0.475, ( leaderboard == "RocksDestroyed" or self:IsHovered() ) and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_Board_MineralsMined.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "RocksDestroyed" )
	end
	
	local GUI_Board_MineralsMined = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_Board_MineralsMined:SetSize( CH_Mining.ScrW * 0.0775, CH_Mining.ScrH * 0.04 )
	GUI_Board_MineralsMined:SetPos( CH_Mining.ScrW * 0.2725, CH_Mining.ScrH * 0.0475 )
	GUI_Board_MineralsMined:SetText( "" )
	GUI_Board_MineralsMined.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		if leaderboard == "RocksEmptied" then
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Rocks Emptied" ), "CH_Mining_Font_Size8", w / 2, h * 0.475, ( leaderboard == "RocksEmptied" or self:IsHovered()) and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_Board_MineralsMined.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "RocksEmptied" )
	end
	
	local GUI_Board_MineralsMined = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_Board_MineralsMined:SetSize( CH_Mining.ScrW * 0.0775, CH_Mining.ScrH * 0.04 )
	GUI_Board_MineralsMined:SetPos( CH_Mining.ScrW * 0.3545, CH_Mining.ScrH * 0.0475 )
	GUI_Board_MineralsMined:SetText( "" )
	GUI_Board_MineralsMined.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		if leaderboard == "MineralsSold" then
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Minerals Sold" ), "CH_Mining_Font_Size8", w / 2, h * 0.475, ( leaderboard == "MineralsSold" or self:IsHovered() ) and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_Board_MineralsMined.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MineralsSold" )
	end
	
	local GUI_Board_MineralsMined = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_Board_MineralsMined:SetSize( CH_Mining.ScrW * 0.0775, CH_Mining.ScrH * 0.04 )
	GUI_Board_MineralsMined:SetPos( CH_Mining.ScrW * 0.436, CH_Mining.ScrH * 0.0475 )
	GUI_Board_MineralsMined:SetText( "" )
	GUI_Board_MineralsMined.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		if leaderboard == "MoneyEarned" then
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Money Earned" ), "CH_Mining_Font_Size8", w / 2, h * 0.475, ( leaderboard == "MoneyEarned" or self:IsHovered() ) and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_Board_MineralsMined.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MoneyEarned" )
	end
	
	local GUI_Board_MineralsMined = vgui.Create( "DButton", GUI_LeaderboardsFrame )
	GUI_Board_MineralsMined:SetSize( CH_Mining.ScrW * 0.0775, CH_Mining.ScrH * 0.04 )
	GUI_Board_MineralsMined:SetPos( CH_Mining.ScrW * 0.518, CH_Mining.ScrH * 0.0475 )
	GUI_Board_MineralsMined:SetText( "" )
	GUI_Board_MineralsMined.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		if leaderboard == "ItemsCrafted" then
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, h - 2, w, 2 )
		end
		
		draw.SimpleText( CH_Mining.LangString( "Items Crafted" ), "CH_Mining_Font_Size8", w / 2, h * 0.475, ( leaderboard == "ItemsCrafted" or self:IsHovered() ) and color_white or CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_Board_MineralsMined.DoClick = function()
		GUI_LeaderboardsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "ItemsCrafted" )
	end
	
	-- The leaderboard
	local GUI_LeaderboardsList = vgui.Create( "DPanelList", GUI_LeaderboardsFrame )
	GUI_LeaderboardsList:SetSize( CH_Mining.ScrW * 0.491, CH_Mining.ScrH * 0.585 )
	GUI_LeaderboardsList:SetPos( CH_Mining.ScrW * 0.109, CH_Mining.ScrH * 0.095 )
	GUI_LeaderboardsList:EnableVerticalScrollbar( true )
	GUI_LeaderboardsList:EnableHorizontal( true )
	GUI_LeaderboardsList:SetSpacing( 8.5 )
	GUI_LeaderboardsList.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, color_transparent )
	end
	if ( GUI_LeaderboardsList.VBar ) then
		GUI_LeaderboardsList.VBar.Paint = function( self, w, h ) -- BG
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_LeaderboardsList.VBar.btnUp.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_LeaderboardsList.VBar.btnGrip.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_LeaderboardsList.VBar.btnDown.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
	end
	
	-- We have no leaderboards to show :(
	if not CH_Mining.Leaderboards[ leaderboard ] then
		return
	end
	
	for number, lead in ipairs( CH_Mining.Leaderboards[ leaderboard ] ) do
		if lead then
			local GUI_TransactionPanel = vgui.Create( "DPanelList" )
			GUI_TransactionPanel:SetSize( CH_Mining.ScrW * 0.48, CH_Mining.ScrH * 0.04 )
			GUI_TransactionPanel.Paint = function( self, w, h )
				-- Background
				surface.SetDrawColor( CH_Mining.Colors.GrayBG )
				surface.DrawRect( 0, 0, w, h )

				-- Place
				if number == 1 then
					surface.SetDrawColor( color_white )
					surface.SetMaterial( CH_Mining.Materials.LeaderboardFirst )
					surface.DrawTexturedRect( w * 0.03, h * 0.14, CH_Mining.ScrW * 0.01667, CH_Mining.ScrH * 0.02963 )
				elseif number == 2 then
					surface.SetDrawColor( color_white )
					surface.SetMaterial( CH_Mining.Materials.LeaderboardSecond )
					surface.DrawTexturedRect( w * 0.03, h * 0.14, CH_Mining.ScrW * 0.01667, CH_Mining.ScrH * 0.02963 )
				elseif number == 3 then
					surface.SetDrawColor( color_white )
					surface.SetMaterial( CH_Mining.Materials.LeaderboardThird )
					surface.DrawTexturedRect( w * 0.03, h * 0.14, CH_Mining.ScrW * 0.01667, CH_Mining.ScrH * 0.02963 )
				else
					draw.SimpleText( "#".. number, "CH_Mining_Font_Size9", w * 0.035, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				end
				
				-- Name
				draw.SimpleText( lead.Name, "CH_Mining_Font_Size9", w * 0.175, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

				-- Amount
				if leaderboard == "MoneyEarned" then
					draw.SimpleText( CH_Mining.FormatMoney( lead.Amount ), "CH_Mining_Font_Size9", w * 0.52, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				elseif leaderboard == "RocksDestroyed" or leaderboard == "RocksEmptied" then
					draw.SimpleText( string.Comma( lead.Amount ) .." ".. CH_Mining.LangString( "rocks" ), "CH_Mining_Font_Size9", w * 0.52, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				elseif leaderboard == "ItemsCrafted" then
					draw.SimpleText( string.Comma( lead.Amount ) .." ".. CH_Mining.LangString( "items" ), "CH_Mining_Font_Size9", w * 0.52, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( string.Comma( lead.Amount ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size9", w * 0.52, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				end
			end

			GUI_LeaderboardsList:AddItem( GUI_TransactionPanel )
		end
	end
end
