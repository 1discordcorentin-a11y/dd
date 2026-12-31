-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu_dashboard.lua
--[[
	MINING MENU
--]]
function CH_Mining.DashboardMenu()
	local ply = LocalPlayer()
	
	local mineral1 = table.Random( CH_Mining.MineralPrices )
	local mineral2 = table.Random( CH_Mining.MineralPrices )
	local mineral3 = table.Random( CH_Mining.MineralPrices )
	local mineral4 = table.Random( CH_Mining.MineralPrices )
	
	local GUI_DashboardFrame = vgui.Create( "DFrame" )
	GUI_DashboardFrame:SetTitle( "" )
	GUI_DashboardFrame:SetSize( CH_Mining.ScrW * 0.6, CH_Mining.ScrH * 0.6875 )
	GUI_DashboardFrame:Center()
	GUI_DashboardFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Mining.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.059 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Mining.LangString( "Mining Dashboard" ), "CH_Mining_Font_Size10", w / 2, h * 0.03, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_DashboardFrame:MakePopup()
	GUI_DashboardFrame:SetDraggable( false )
	GUI_DashboardFrame:ShowCloseButton( false )
	
	local GUI_CloseMenu = vgui.Create( "DButton", GUI_DashboardFrame )
	GUI_CloseMenu:SetPos( CH_Mining.ScrW * 0.582, CH_Mining.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Red or color_white )
		surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Mining.ScrW * 0.0125, CH_Mining.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_DashboardFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
	GUI_DashboardFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_DashboardFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.0475 )
	GUI_DashboardFrameBtn:SetText( "" )
	GUI_DashboardFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuDashboard )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Dashboard" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_DashboardFrameBtn.DoClick = function()
		GUI_DashboardFrame:Remove()
		
		CH_Mining.DashboardMenu()
	end

	local GUI_InventoryFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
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
		GUI_DashboardFrame:Remove()
		
		CH_Mining.InventoryMenu()
	end
	
	local GUI_SkillsFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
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
		GUI_DashboardFrame:Remove()
		
		CH_Mining.SkillsMenu()
	end

	local GUI_CraftingFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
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
		GUI_DashboardFrame:Remove()
		
		CH_Mining.CraftingMenu()
	end
	
	local GUI_TransactionsFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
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
		GUI_DashboardFrame:Remove()
		
		CH_Mining.TransactionsMenu()
	end
	
	local GUI_LeaderboardsFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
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
		GUI_DashboardFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MineralsMined" )
	end
	
	local GUI_StatsFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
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
		GUI_DashboardFrame:Remove()
		
		CH_Mining.StatsMenu()
	end
	
	local GUI_OptionsFrameBtn = vgui.Create( "DButton", GUI_DashboardFrame )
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
		GUI_DashboardFrame:Remove()
		
		CH_Mining.OptionsMenu()
	end
	
	-- The dashboard panel
	local GUI_DashboardPanel = vgui.Create( "DPanel", GUI_DashboardFrame )
	GUI_DashboardPanel:SetSize( CH_Mining.ScrW * 0.487, CH_Mining.ScrW * 0.356 )
	GUI_DashboardPanel:SetPos( CH_Mining.ScrW * 0.109, CH_Mining.ScrH * 0.0475 )
	GUI_DashboardPanel.Paint = function( self, w, h )
		-- Background
		surface.SetDrawColor( color_transparent )
		surface.DrawRect( 0, 0, w, h )
		
		-- Top box with info
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.215 )
		
		surface.SetFont( "CH_Mining_Font_Size14" )
		local welcome_back = CH_Mining.LangString( "Welcome back" ) ..", ".. ply:Nick()
		local x, y = surface.GetTextSize( welcome_back )

		draw.SimpleText( welcome_back, "CH_Mining_Font_Size14", w * 0.01, h * 0.04, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.WavingHand )
		surface.DrawTexturedRect( w * 0.01 + ( x + CH_Mining.ScrW * 0.005 ), h * 0.0225, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		-- Draw XP
		draw.SimpleText( CH_Mining.LangString( "You have" ) .." ".. ply:CH_Mining_GetXP() .." / ".. ply:CH_Mining_XPRequiredForLevel() .." XP ".. CH_Mining.LangString( "and are level" ) .." ".. ply:CH_Mining_GetLevel(), "CH_Mining_Font_Size10", w * 0.01, h * 0.1, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

		local size_of_bar = w * 0.98
		local size_per_xp = size_of_bar / ply:CH_Mining_XPRequiredForLevel()
		local bar_lenght = size_per_xp * ply:CH_Mining_GetXP()
		
		draw.RoundedBox( 3, w * 0.01, h * 0.1425, bar_lenght, h * 0.055, CH_Mining.Colors.GMSBlue )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.StripesBG )
		surface.DrawTexturedRect( w * 0.01, h * 0.1425, size_of_bar, h * 0.055 )
		
		draw.SimpleText( math.Round( ply:CH_Mining_GetXP() / ply:CH_Mining_XPRequiredForLevel() * 100 ) .."%", "CH_Mining_Font_Size12", w / 2, h * 0.167, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- 1/4 random minerals
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, h * 0.226, w * 0.249, h * 0.213 )
		
		surface.SetDrawColor( CH_Mining.Rocks[ mineral1.Name ].Color )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( w * 0.012, h * 0.242, CH_Mining.ScrW * 0.026045, CH_Mining.ScrH * 0.0463 )

		draw.SimpleText( CH_Mining.LangString( mineral1.Name ), "CH_Mining_Font_Size9", w * 0.075, h * 0.2595, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( ply.CH_Mining_Inventory[ mineral1.Name ] .. " ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size9", w * 0.075, h * 0.292, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.FormatMoney( mineral1.Price ), "CH_Mining_Font_Size12", w * 0.015, h * 0.343, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		local price_change = mineral1.Change
		local price_change_color = CH_Mining.Colors.Green
		if price_change < 0 then
			price_change_color = CH_Mining.Colors.Red
		end
		local no_change = false
		surface.SetDrawColor( color_white )
		if price_change == 0 then
			no_change = true
		elseif price_change > 0 then
			surface.SetMaterial( CH_Mining.Materials.ArrowUpIcon )
		else
			surface.SetMaterial( CH_Mining.Materials.ArrowDownIcon )
		end
		if not no_change then
			surface.DrawTexturedRect( w * 0.015, h * 0.3865, CH_Mining.ScrW * 0.01044, CH_Mining.ScrH * 0.01854 )
			draw.SimpleText( price_change .."%", "CH_Mining_Font_Size10", w * 0.04, h * 0.398, price_change_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		
		-- 2/4 random minerals
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( w * 0.2575, h * 0.226, w * 0.249, h * 0.213 )
		
		surface.SetDrawColor( CH_Mining.Rocks[ mineral2.Name ].Color )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( w * 0.2675, h * 0.242, CH_Mining.ScrW * 0.026045, CH_Mining.ScrH * 0.0463 )
		
		draw.SimpleText( CH_Mining.LangString( mineral2.Name ), "CH_Mining_Font_Size9", w * 0.33, h * 0.2595, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( ply.CH_Mining_Inventory[ mineral2.Name ] .. " ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size9", w * 0.33, h * 0.292, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.FormatMoney( mineral2.Price ), "CH_Mining_Font_Size12", w * 0.2695, h * 0.343, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		local price_change = mineral2.Change
		local price_change_color = CH_Mining.Colors.Green
		if price_change < 0 then
			price_change_color = CH_Mining.Colors.Red
		end
		local no_change = false
		surface.SetDrawColor( color_white )
		if price_change == 0 then
			no_change = true
		elseif price_change > 0 then
			surface.SetMaterial( CH_Mining.Materials.ArrowUpIcon )
		else
			surface.SetMaterial( CH_Mining.Materials.ArrowDownIcon )
		end
		if not no_change then
			surface.DrawTexturedRect( w * 0.2695, h * 0.3865, CH_Mining.ScrW * 0.01044, CH_Mining.ScrH * 0.01854 )
			draw.SimpleText( price_change .."%", "CH_Mining_Font_Size10", w * 0.2945, h * 0.398, price_change_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		
		-- 3/4 random minerals
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( w * 0.514, h * 0.226, w * 0.249, h * 0.213 )
		
		surface.SetDrawColor( CH_Mining.Rocks[ mineral3.Name ].Color )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( w * 0.525, h * 0.242, CH_Mining.ScrW * 0.026045, CH_Mining.ScrH * 0.0463 )
		
		draw.SimpleText( CH_Mining.LangString( mineral3.Name ), "CH_Mining_Font_Size9", w * 0.585, h * 0.2595, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( ply.CH_Mining_Inventory[ mineral3.Name ] .. " ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size9", w * 0.585, h * 0.292, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.FormatMoney( mineral3.Price ), "CH_Mining_Font_Size12", w * 0.527, h * 0.343, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		local price_change = mineral3.Change
		local price_change_color = CH_Mining.Colors.Green
		if price_change < 0 then
			price_change_color = CH_Mining.Colors.Red
		end
		local no_change = false
		surface.SetDrawColor( color_white )
		if price_change == 0 then
			no_change = true
		elseif price_change > 0 then
			surface.SetMaterial( CH_Mining.Materials.ArrowUpIcon )
		else
			surface.SetMaterial( CH_Mining.Materials.ArrowDownIcon )
		end
		if not no_change then
			surface.DrawTexturedRect( w * 0.527, h * 0.3865, CH_Mining.ScrW * 0.01044, CH_Mining.ScrH * 0.01854 )
			draw.SimpleText( price_change .."%", "CH_Mining_Font_Size10", w * 0.552, h * 0.398, price_change_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		
		-- 4/4 random minerals
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( w * 0.77, h * 0.226, w * 0.249, h * 0.213 )
		
		surface.SetDrawColor( CH_Mining.Rocks[ mineral4.Name ].Color )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( w * 0.78, h * 0.242, CH_Mining.ScrW * 0.026045, CH_Mining.ScrH * 0.0463 )
		
		draw.SimpleText( CH_Mining.LangString( mineral4.Name ), "CH_Mining_Font_Size9", w * 0.8425, h * 0.2595, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( ply.CH_Mining_Inventory[ mineral4.Name ] .. " ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size9", w * 0.8425, h * 0.292, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.FormatMoney( mineral4.Price ), "CH_Mining_Font_Size12", w * 0.782, h * 0.343, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		local price_change = mineral4.Change
		local price_change_color = CH_Mining.Colors.Green
		if price_change < 0 then
			price_change_color = CH_Mining.Colors.Red
		end
		local no_change = false
		surface.SetDrawColor( color_white )
		if price_change == 0 then
			no_change = true
		elseif price_change > 0 then
			surface.SetMaterial( CH_Mining.Materials.ArrowUpIcon )
		else
			surface.SetMaterial( CH_Mining.Materials.ArrowDownIcon )
		end
		if not no_change then
			surface.DrawTexturedRect( w * 0.782, h * 0.3865, CH_Mining.ScrW * 0.01044, CH_Mining.ScrH * 0.01854 )
			draw.SimpleText( price_change .."%", "CH_Mining_Font_Size10", w * 0.807, h * 0.398, price_change_color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
	end
end
