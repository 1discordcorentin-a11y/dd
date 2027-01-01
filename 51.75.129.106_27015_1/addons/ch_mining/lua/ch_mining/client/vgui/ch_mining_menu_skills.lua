-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu_skills.lua
--[[
	SKILLS MENU
--]]
function CH_Mining.SkillsMenu()
	local ply = LocalPlayer()

	local GUI_SkillsFrame = vgui.Create( "DFrame" )
	GUI_SkillsFrame:SetTitle( "" )
	GUI_SkillsFrame:SetSize( CH_Mining.ScrW * 0.6, CH_Mining.ScrH * 0.6875 )
	GUI_SkillsFrame:Center()
	GUI_SkillsFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Mining.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.059 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Mining.LangString( "Manage Skills" ) .. " - " .. ply:CH_Mining_GetSkillPointsTotal() .." ".. CH_Mining.LangString( "Points" ), "CH_Mining_Font_Size10", w / 2, h * 0.03, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end
	GUI_SkillsFrame:MakePopup()
	GUI_SkillsFrame:SetDraggable( false )
	GUI_SkillsFrame:ShowCloseButton( false )

	local GUI_CloseMenu = vgui.Create( "DButton", GUI_SkillsFrame )
	GUI_CloseMenu:SetPos( CH_Mining.ScrW * 0.582, CH_Mining.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Red or color_white )
		surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Mining.ScrW * 0.0125, CH_Mining.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_SkillsFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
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
		GUI_SkillsFrame:Remove()
		
		CH_Mining.DashboardMenu()
	end

	local GUI_InventoryFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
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
		GUI_SkillsFrame:Remove()
		
		CH_Mining.InventoryMenu()
	end
	
	local GUI_SkillsFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
	GUI_SkillsFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_SkillsFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.1425 )
	GUI_SkillsFrameBtn:SetText( "" )
	GUI_SkillsFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )

		surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuSkills )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Skills" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_SkillsFrameBtn.DoClick = function()
		GUI_SkillsFrame:Remove()
		
		CH_Mining.SkillsMenu()
	end

	local GUI_CraftingFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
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
		GUI_SkillsFrame:Remove()
		
		CH_Mining.CraftingMenu()
	end
	
	local GUI_TransactionsFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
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
		GUI_SkillsFrame:Remove()
		
		CH_Mining.TransactionsMenu()
	end
	
	local GUI_LeaderboardsFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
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
		GUI_SkillsFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MineralsMined" )
	end
	
	local GUI_StatsFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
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
		GUI_SkillsFrame:Remove()
		
		CH_Mining.StatsMenu()
	end
	
	local GUI_OptionsFrameBtn = vgui.Create( "DButton", GUI_SkillsFrame )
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
		GUI_SkillsFrame:Remove()
		
		CH_Mining.OptionsMenu()
	end
	
	-- reset skills button (if enabled)
	if CH_Mining.Config.EnableSkillResetButton then
		local GUI_ResetSkillsBtn = vgui.Create( "DButton", GUI_SkillsFrame )
		GUI_ResetSkillsBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
		GUI_ResetSkillsBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.64 )
		GUI_ResetSkillsBtn:SetText( "" )
		GUI_ResetSkillsBtn.Paint = function( self, w, h )
			if self:IsHovered() then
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

			draw.SimpleText( CH_Mining.LangString( "Reset Skills" ), "CH_Mining_Font_Size8", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		GUI_ResetSkillsBtn.DoClick = function()
			GUI_SkillsFrame:Remove()
			
			net.Start( "CH_Mining_Net_ResetSkills" )
			net.SendToServer()
		end
	end
	
	local GUI_SkillsList = vgui.Create( "DPanelList", GUI_SkillsFrame )
	GUI_SkillsList:SetSize( CH_Mining.ScrW * 0.491, CH_Mining.ScrH * 0.635 )
	GUI_SkillsList:SetPos( CH_Mining.ScrW * 0.109, CH_Mining.ScrH * 0.0475 )
	GUI_SkillsList:EnableVerticalScrollbar( true )
	GUI_SkillsList:EnableHorizontal( true )
	GUI_SkillsList:SetSpacing( 7 )
	GUI_SkillsList.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, color_transparent )
	end
	if ( GUI_SkillsList.VBar ) then
		GUI_SkillsList.VBar.Paint = function( self, w, h ) -- BG
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_SkillsList.VBar.btnUp.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_SkillsList.VBar.btnGrip.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_SkillsList.VBar.btnDown.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
	end
	
	for skill, value in pairs( ply.CH_Mining_Skills ) do
		if skill == "Points" then
			continue
		end
		
		-- Cache some variables that doesn't have to be in the Paint hook
		local skill_desc = CH_Mining.Skills[ skill ].Description
		local skill_levels = CH_Mining.Skills[ skill ].Levels -- issa table
		local skill_max_level = #skill_levels
		local skill_icon = CH_Mining.Skills[ skill ].Icon
		
		-- Panel per skill
		local GUI_SkillsPanel = vgui.Create( "DPanelList" )
		GUI_SkillsPanel:SetSize( CH_Mining.ScrW * 0.487, CH_Mining.ScrH * 0.1 )
		GUI_SkillsPanel.Paint = function( self, w, h )
			-- Background
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
			
			-- Skill Icon
			surface.SetDrawColor( 230, 230, 230 )
			surface.SetMaterial( skill_icon )
			surface.DrawTexturedRect( w * 0.015, h * 0.14, CH_Mining.ScrW * 0.04167, CH_Mining.ScrH * 0.07408 )

			-- Mineral name and description
			surface.SetFont( "CH_Mining_Font_Size14" )
			local skill_name = CH_Mining.LangString( skill )
			local x, y = surface.GetTextSize( skill_name )
			draw.SimpleText( skill_name, "CH_Mining_Font_Size14", w * 0.12, h * 0.215, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( skill_desc, "CH_Mining_Font_Size8", w * 0.12 + ( x + CH_Mining.ScrW * 0.005 ), h * 0.255, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			draw.SimpleText( CH_Mining.LangString( "Current level" ) ..": ".. value .." / ".. skill_max_level, "CH_Mining_Font_Size8", w * 0.12, h * 0.47, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			-- Cost if applicable
			if CH_Mining.Config.ShouldCostToUpgradeSkills then
				if value != skill_max_level then
					draw.SimpleText( CH_Mining.LangString( "Price to upgrade" ) ..": ".. CH_Mining.FormatMoney( CH_Mining.Config.CostToUpgradeSkillPerLevel * ( value + 1 ) ), "CH_Mining_Font_Size8", w * 0.99, h * 0.47, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
				end
			end
			
			-- Skill progress bar
			local lenght_per_value = 0.872 / skill_max_level
			local bar_lenght = lenght_per_value * value
	
			draw.RoundedBox( 3, w * 0.12, h * 0.63, w * bar_lenght, h * 0.3, value == skill_max_level and CH_Mining.Colors.Green or CH_Mining.Colors.GMSBlue )
			
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Mining.Materials.StripesBG )
			surface.DrawTexturedRect( w * 0.12, h * 0.63, w * 0.872, h * 0.3 )
			
			if value == skill_max_level then
				draw.SimpleText( CH_Mining.LangString( "Max" ), "CH_Mining_Font_Size10", w * 0.985, h * 0.76, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			elseif value == 0 then
				draw.SimpleText( "0%", "CH_Mining_Font_Size10", w * 0.13, h * 0.76, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			else
				draw.SimpleText( math.Round( value / skill_max_level * 100 ) .."%", "CH_Mining_Font_Size10", w * 0.06 + w * bar_lenght, h * 0.76, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			end
		end
		
		-- hover info
		local GUI_SkillInfoHover = vgui.Create( "DButton", GUI_SkillsPanel )
		GUI_SkillInfoHover:SetSize( 32, 32 )
		GUI_SkillInfoHover:SetPos( CH_Mining.ScrW * 0.4675, CH_Mining.ScrH * 0.007 )
		GUI_SkillInfoHover:SetText( "" )
		GUI_SkillInfoHover:SetToolTip( "" )
		GUI_SkillInfoHover.Paint = function( self, w, h )
			if self:IsHovered() then
				surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			else
				surface.SetDrawColor( color_white )
			end
			surface.SetMaterial( CH_Mining.Materials.SkillsInfo )
			surface.DrawTexturedRect( 0, 0, w, h )
			
			-- TOOLTIPS
			if skill == "Capacity" then
				if value == skill_max_level then
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "Your current level allows you to carry" ) .." ".. string.Comma( skill_levels[ value ] ) .." ".. CH_Mining.LangString( "minerals" ) )
				else
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "Your current level allows you to carry" ) .." ".. string.Comma( skill_levels[ value ] ) .." ".. CH_Mining.LangString( "minerals" ) .."\n".. CH_Mining.LangString( "Upgrading to the next level will allow you to carry" ) .." ".. string.Comma( skill_levels[ value + 1 ] ) .." ".. CH_Mining.LangString( "minerals" ) )
				end
			elseif skill == "Extraction" then
				if value == skill_max_level then
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "At your current level you mine between" ) .." ".. string.Comma( skill_levels[ value ][1] ) .." - ".. string.Comma( skill_levels[ value ][2] ) .." ".. CH_Mining.LangString( "minerals per hit." ) )
				else
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "At your current level you mine between" ) .." ".. string.Comma( skill_levels[ value ][1] ) .." - ".. string.Comma( skill_levels[ value ][2] ) .." ".. CH_Mining.LangString( "minerals per hit." ) .."\n".. CH_Mining.LangString( "At the next level you will mine between" ) .." ".. string.Comma( skill_levels[ value + 1 ][1] ) .." - ".. string.Comma( skill_levels[ value + 1 ][2] ) .." ".. CH_Mining.LangString( "minerals per hit." ) )
				end
			elseif skill == "Experience" then
				if value == skill_max_level then
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "At your current level you receive between" ) .." ".. string.Comma( skill_levels[ value ][1] ) .." - ".. string.Comma( skill_levels[ value ][2] ) .." ".. CH_Mining.LangString( "experience per hit." ) )
				else
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "At your current level you receive between" ) .." ".. string.Comma( skill_levels[ value ][1] ) .." - ".. string.Comma( skill_levels[ value ][2] ) .." ".. CH_Mining.LangString( "experience per hit." ) .."\n".. CH_Mining.LangString( "At the next level you will receive between" ) .." ".. string.Comma( skill_levels[ value + 1 ][1] ) .." - ".. string.Comma( skill_levels[ value + 1 ][2] ) .." ".. CH_Mining.LangString( "experience per hit." ) )
				end
			elseif skill == "Speed" then
				if value == skill_max_level then
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "At your current level you have a" ) .." ".. string.Comma( skill_levels[ value ] ) .." ".. CH_Mining.LangString( "seconds delay for the pickaxe." ) )
				else
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "At your current level you have a" ) .." ".. string.Comma( skill_levels[ value ] ) .." ".. CH_Mining.LangString( "seconds delay for the pickaxe." ) .."\n".. CH_Mining.LangString( "Upgrading to the next level will decrease your delay to" ) .." ".. string.Comma( skill_levels[ value + 1 ] ) .." ".. CH_Mining.LangString( "seconds." ) )
				end
			elseif skill == "Payout" then
				if value == skill_max_level then
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "You currently receive" ) .." ".. string.Comma( skill_levels[ value ] ) .."% ".. CH_Mining.LangString( "extra when selling minerals." ) )
				else
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "You currently receive" ) .." ".. string.Comma( skill_levels[ value ] ) .."% ".. CH_Mining.LangString( "extra when selling minerals." ) .."\n".. CH_Mining.LangString( "Upgrading to the next level will increase your bonus to" ) .." ".. string.Comma( skill_levels[ value + 1 ] ) .."% ".. CH_Mining.LangString( "extra when selling minerals." ) )
				end
			elseif skill == "Chance" then
				if value == skill_max_level then
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "You currently have a" ) .." ".. string.Comma( skill_levels[ value ] ) .."% ".. CH_Mining.LangString( "chance of receiving minerals when mining." ) )
				else
					GUI_SkillInfoHover:SetToolTip( CH_Mining.LangString( "You currently have a" ) .." ".. string.Comma( skill_levels[ value ] ) .."% ".. CH_Mining.LangString( "chance of receiving minerals when mining." ) .."\n".. CH_Mining.LangString( "Upgrading to the next level will increase your chance to" ) .." ".. string.Comma( skill_levels[ value + 1 ] ) .."%" )
				end
			end
		end
		GUI_SkillInfoHover.DoClick = function()
		end
		
		GUI_SkillsPanel.GUI_UpgradeSkillBtn = vgui.Create( "DButton", GUI_SkillsPanel )
		GUI_SkillsPanel.GUI_UpgradeSkillBtn:SetSize( 24, 24 )
		GUI_SkillsPanel.GUI_UpgradeSkillBtn:SetPos( CH_Mining.ScrW * 0.467, CH_Mining.ScrH * 0.067 )
		GUI_SkillsPanel.GUI_UpgradeSkillBtn:SetText( "" )
		GUI_SkillsPanel.GUI_UpgradeSkillBtn.Paint = function( self, w, h )
			if self:IsHovered() then
				surface.SetDrawColor( CH_Mining.Colors.Green )
			else
				surface.SetDrawColor( color_white )
			end
			surface.SetMaterial( CH_Mining.Materials.SkillsPlus )
			surface.DrawTexturedRect( 0, 0, w, h )
		end
		GUI_SkillsPanel.GUI_UpgradeSkillBtn.DoClick = function( self )
			if not ply:CH_Mining_CanAffordSkill() then
				surface.PlaySound( "common/wpn_denyselect.wav" )
				return
			end
			
			if CH_Mining.Config.ShouldCostToUpgradeSkills then
				local price = CH_Mining.Config.CostToUpgradeSkillPerLevel * ( tonumber( value + 1 ) )
				if not CH_Mining.CanAfford( ply, price ) then
					surface.PlaySound( "common/wpn_denyselect.wav" )
					return
				end
			end
			
			net.Start( "CH_Mining_Net_AddSkill" )
				net.WriteString( skill )
			net.SendToServer()
			
			value = value + 1
			
			surface.PlaySound( "UI/buttonclick.wav" )
			
			-- Hide if no points or maxed out
			if value == skill_max_level or not ply:CH_Mining_CanAffordSkill() then
				self:SetVisible( false )
			end
			
			-- Show the downgrade button if we're not at level 0
			if value != 0 and CH_Mining.Config.AbilityToDecreaseSkills then
				GUI_SkillsPanel.GUI_DowngradeSkillBtn:SetVisible( true )
			end				
		end
		
		if value == skill_max_level then
			GUI_SkillsPanel.GUI_UpgradeSkillBtn:SetVisible( false )
		end
		
		if CH_Mining.Config.AbilityToDecreaseSkills then
			GUI_SkillsPanel.GUI_DowngradeSkillBtn = vgui.Create( "DButton", GUI_SkillsPanel )
			GUI_SkillsPanel.GUI_DowngradeSkillBtn:SetSize( 24, 24 )
			GUI_SkillsPanel.GUI_DowngradeSkillBtn:SetPos( CH_Mining.ScrW * 0.06, CH_Mining.ScrH * 0.067 )
			GUI_SkillsPanel.GUI_DowngradeSkillBtn:SetText( "" )
			GUI_SkillsPanel.GUI_DowngradeSkillBtn.Paint = function( self, w, h )
				if self:IsHovered() then
					surface.SetDrawColor( CH_Mining.Colors.Red )
				else
					surface.SetDrawColor( color_white )
				end
				surface.SetMaterial( CH_Mining.Materials.SkillsMinus )
				surface.DrawTexturedRect( 0, 0, w, h )
			end
			GUI_SkillsPanel.GUI_DowngradeSkillBtn.DoClick = function( self )
				net.Start( "CH_Mining_Net_TakeSkill" )
					net.WriteString( skill )
				net.SendToServer()
				
				value = value - 1
				
				surface.PlaySound( "UI/buttonclick.wav" )
				
				if value == 0 then
					self:SetVisible( false )
				end
				
				-- draw upgrade button if we're not at maxed
				if value < skill_max_level then
					GUI_SkillsPanel.GUI_UpgradeSkillBtn:SetVisible( true )
				end
			end
		end
		
		if value == 0 and CH_Mining.Config.AbilityToDecreaseSkills then
			GUI_SkillsPanel.GUI_DowngradeSkillBtn:SetVisible( false )
		end
		
		GUI_SkillsList:AddItem( GUI_SkillsPanel )
	end
end
