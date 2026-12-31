-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/vgui/ch_mining_menu_crafting.lua
--[[
	SKILLS MENU
--]]
function CH_Mining.CraftingMenu()
	local ply = LocalPlayer()
	
	local ply_money = CH_Mining.GetMoney( ply )
	local ply_level = ply:CH_Mining_GetLevel()
	local ply_xp = ply:CH_Mining_GetXP()
	
	local selected_item = nil
	local selected_item_key = nil
	local can_craft_item = true
	local temp_seq_table = {}
	
	local craft_time = 0
	local is_crafting = false
	
	local no_craft_reason = ""
	
	local GUI_CraftingFrame = vgui.Create( "DFrame" )
	GUI_CraftingFrame:SetTitle( "" )
	GUI_CraftingFrame:SetSize( CH_Mining.ScrW * 0.6, CH_Mining.ScrH * 0.6875 )
	GUI_CraftingFrame:Center()
	GUI_CraftingFrame.Paint = function( self, w, h )
		-- Draw frame
		surface.SetDrawColor( CH_Mining.Colors.GrayFront )
		surface.DrawRect( 0, 0, w, h )
		
		-- Draw top
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h * 0.059 )
		
		-- Draw the top title.
		draw.SimpleText( CH_Mining.LangString( "Crafting" ), "CH_Mining_Font_Size10", w / 2, h * 0.03, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		
		-- Draw titles
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( w * 0.182, h * 0.07, w * 0.812, h * 0.059 )
		
		draw.SimpleText( CH_Mining.LangString( "Name" ), "CH_Mining_Font_Size10", w * 0.19, h * 0.095, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.LangString( "Required" ), "CH_Mining_Font_Size10", w * 0.335, h * 0.095, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		
		draw.SimpleText( CH_Mining.LangString( "Total" ), "CH_Mining_Font_Size10", w * 0.4375, h * 0.095, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_CraftingFrame:MakePopup()
	GUI_CraftingFrame:SetDraggable( false )
	GUI_CraftingFrame:ShowCloseButton( false )

	local GUI_CloseMenu = vgui.Create( "DButton", GUI_CraftingFrame )
	GUI_CloseMenu:SetPos( CH_Mining.ScrW * 0.582, CH_Mining.ScrH * 0.01 )
	GUI_CloseMenu:SetSize( 24, 24 )
	GUI_CloseMenu:SetText( "" )
	GUI_CloseMenu.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.Red or color_white )
		surface.SetMaterial( CH_Mining.Materials.CloseIcon )
		surface.DrawTexturedRect( 0, 0, CH_Mining.ScrW * 0.0125, CH_Mining.ScrH * 0.02223 )
	end
	GUI_CloseMenu.DoClick = function()
		GUI_CraftingFrame:Remove()
	end
	
	local GUI_DashboardFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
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
		GUI_CraftingFrame:Remove()
		
		CH_Mining.DashboardMenu()
	end

	local GUI_InventoryFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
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
		GUI_CraftingFrame:Remove()
		
		CH_Mining.InventoryMenu()
	end
	
	local GUI_SkillsFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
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
		GUI_CraftingFrame:Remove()
		
		CH_Mining.SkillsMenu()
	end

	local GUI_CraftingFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
	GUI_CraftingFrameBtn:SetSize( CH_Mining.ScrW * 0.1, CH_Mining.ScrH * 0.04 )
	GUI_CraftingFrameBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.19 )
	GUI_CraftingFrameBtn:SetText( "" )
	GUI_CraftingFrameBtn.Paint = function( self, w, h )
		surface.SetDrawColor( self:IsHovered() and CH_Mining.Colors.GMSBlue or CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
		surface.DrawRect( 0, 0, 2, h )
			
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.MenuCrafting )
		surface.DrawTexturedRect( w * 0.065, h * 0.2, CH_Mining.ScrW * 0.014065, CH_Mining.ScrH * 0.025 )
		
		draw.SimpleText( CH_Mining.LangString( "Crafting" ), "CH_Mining_Font_Size9", w * 0.25, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	end
	GUI_CraftingFrameBtn.DoClick = function()
		GUI_CraftingFrame:Remove()
		
		CH_Mining.CraftingMenu()
	end
	
	local GUI_TransactionsFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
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
		GUI_CraftingFrame:Remove()
		
		CH_Mining.TransactionsMenu()
	end
	
	local GUI_LeaderboardsFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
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
		GUI_CraftingFrame:Remove()
		
		CH_Mining.LeaderboardsMenu( "MineralsMined" )
	end
	
	local GUI_StatsFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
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
		GUI_CraftingFrame:Remove()
		
		CH_Mining.StatsMenu()
	end
	
	local GUI_OptionsFrameBtn = vgui.Create( "DButton", GUI_CraftingFrame )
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
		GUI_CraftingFrame:Remove()
		
		CH_Mining.OptionsMenu()
	end
	
	local GUI_CraftingItemsList = vgui.Create( "DPanelList", GUI_CraftingFrame )
	GUI_CraftingItemsList:SetSize( CH_Mining.ScrW * 0.245, CH_Mining.ScrH * 0.585 )
	GUI_CraftingItemsList:SetPos( CH_Mining.ScrW * 0.109, CH_Mining.ScrH * 0.095 )
	GUI_CraftingItemsList:EnableVerticalScrollbar( true )
	GUI_CraftingItemsList:EnableHorizontal( true )
	GUI_CraftingItemsList:SetSpacing( 8.5 )
	GUI_CraftingItemsList.Paint = function( self, w, h )
		draw.RoundedBox( 0, 0, 0, w, h, color_transparent )
	end
	if GUI_CraftingItemsList.VBar then
		GUI_CraftingItemsList.VBar.Paint = function( self, w, h ) -- BG
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_CraftingItemsList.VBar.btnUp.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_CraftingItemsList.VBar.btnGrip.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 7, h )
		end
		
		GUI_CraftingItemsList.VBar.btnDown.Paint = function( self, w, h )
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, 7, h )
		end
	end
	
	for key, craft in SortedPairsByMemberValue( CH_Mining.Crafting, CH_Mining.Config.SortCraftingBy, CH_Mining.Config.SortCraftingDescending ) do
		-- Cache some variables that doesn't have to be in the Paint hook
		local craft_total_minerals = 0
		for stone, amount in pairs( craft.MineralsCost ) do
			craft_total_minerals = craft_total_minerals + amount
		end
		
		-- Check custom check
		local can_craft_customcheck = craft.CustomCheck( ply )
		local customcheck_failmsg = ""
		
		-- Panel per skill
		local GUI_SkillsPanel = vgui.Create( "DPanelList" )
		GUI_SkillsPanel:SetSize( CH_Mining.ScrW * 0.235, CH_Mining.ScrH * 0.04 )
		GUI_SkillsPanel.Paint = function( self, w, h )
			-- Background
			surface.SetDrawColor( CH_Mining.Colors.GrayBG )
			surface.DrawRect( 0, 0, w, h )
			
			-- Name
			local name = craft.Name
			if string.len( name ) > 18 then
				name = string.Left( name, 18 ) ..".."
			end
			draw.SimpleText( name, "CH_Mining_Font_Size8", w * 0.025, h * 0.475, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			-- Required level
			draw.SimpleText( CH_Mining.LangString( "Level" ) .." ".. craft.RequiredLevel, "CH_Mining_Font_Size8", w * 0.395, h * 0.475, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			-- Required level
			draw.SimpleText( craft_total_minerals .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", w * 0.65, h * 0.475, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		end
		
		-- Inspect button
		local GUI_InspectItemBtn = vgui.Create( "DButton", GUI_SkillsPanel )
		GUI_InspectItemBtn:SetSize( CH_Mining.ScrW * 0.0167, CH_Mining.ScrH * 0.02965 )
		GUI_InspectItemBtn:SetPos( CH_Mining.ScrW * 0.215, CH_Mining.ScrH * 0.005 )
		GUI_InspectItemBtn:SetText( "" )
		GUI_InspectItemBtn.Paint = function( self, w, h )
			if self:IsHovered() then
				surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			else
				surface.SetDrawColor( color_white )
			end
			surface.SetMaterial( CH_Mining.Materials.CraftingInspect )
			surface.DrawTexturedRect( 0, 0, w, h )
		end
		GUI_InspectItemBtn.DoClick = function()
			-- Set our selected item
			selected_item_key = key
			selected_item = craft
			
			-- Turn it into a temp sequence table for the purpose of the craft display in a more optimized loop and positioning
			temp_seq_table = {}
			for k, v in pairs( selected_item.MineralsCost ) do
				table.insert( temp_seq_table, { k, v } )
			end
			
			-- Reset if they can craft it
			can_craft_item = true
			
			-- Set all elements visible
			GUI_CraftingFrame.GUI_CraftItemBtn:SetVisible( true )
			GUI_CraftingFrame.SpawnI:SetVisible( true )
			GUI_CraftingFrame.SpawnI:SetModel( selected_item.Model )
			
			-- Reset craft
			craft_time = 0
			is_crafting = false
			
			no_craft_reason = ""
		end
		
		GUI_CraftingItemsList:AddItem( GUI_SkillsPanel )
	end
	
	local GUI_CraftItemPanel = vgui.Create( "DPanel", GUI_CraftingFrame )
	GUI_CraftItemPanel:SetSize( CH_Mining.ScrW * 0.2425, CH_Mining.ScrH * 0.585 )
	GUI_CraftItemPanel:SetPos( CH_Mining.ScrW * 0.354, CH_Mining.ScrH * 0.095 )
	GUI_CraftItemPanel.Paint = function( self, w, h )
		surface.SetDrawColor( CH_Mining.Colors.GrayBG )
		surface.DrawRect( 0, 0, w, h )
		
		if not selected_item then
			draw.SimpleText( CH_Mining.LangString( "Select an item to craft" ), "CH_Mining_Font_Size12", w / 2, h * 0.035, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			draw.SimpleText( selected_item.Name, "CH_Mining_Font_Size14", w / 2, h * 0.035, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			local wrapped_desc = CH_Mining.textWrap( selected_item.Description, "CH_Mining_Font_Size8", w )
			draw.DrawText( wrapped_desc, "CH_Mining_Font_Size8", w / 2, h * 0.07, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER)
			
			draw.SimpleText( CH_Mining.LangString( "Required Minerals" ), "CH_Mining_Font_Size14", w / 2, h * 0.42, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			for k, v in ipairs( temp_seq_table ) do
				if ply:CH_Mining_HasMineral( v[1], v[2] ) then
					draw.SimpleText( CH_Mining.LangString( v[1] ) .." x ".. v[2], "CH_Mining_Font_Size9", w / 2, h * 0.43 + ( k * 28 ), CH_Mining.Rocks[ v[1] ].Color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( CH_Mining.LangString( v[1] ) .." x ".. v[2], "CH_Mining_Font_Size9", w / 2, h * 0.43 + ( k * 28 ), CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
					
					can_craft_item = false
					
					no_craft_reason = CH_Mining.LangString( "You are missing minerals to craft this item!" )
				end
			end
			
			-- Show money cost, required level and XP cost
			if selected_item.MoneyCost and selected_item.MoneyCost > 0 then
				if ply_money >= selected_item.MoneyCost then
					draw.SimpleText( CH_Mining.FormatMoney( selected_item.MoneyCost ), "CH_Mining_Font_Size9", w * 0.0175, h * 0.89, CH_Mining.Colors.Green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( CH_Mining.FormatMoney( selected_item.MoneyCost ), "CH_Mining_Font_Size9", w * 0.0175, h * 0.89, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
					can_craft_item = false
					
					no_craft_reason = CH_Mining.LangString( "You cannot afford to craft this item!" )
				end
			end
			
			if selected_item.RequiredLevel and selected_item.RequiredLevel > 0 then
				if ply_level >= selected_item.RequiredLevel then
					draw.SimpleText( CH_Mining.LangString( "Level" ) .." ".. selected_item.RequiredLevel, "CH_Mining_Font_Size9", w / 2, h * 0.89, CH_Mining.Colors.GMSBlue, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( CH_Mining.LangString( "Level" ) .." ".. selected_item.RequiredLevel, "CH_Mining_Font_Size9", w / 2, h * 0.89, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
					can_craft_item = false
					
					no_craft_reason = CH_Mining.LangString( "Cannot craft because your level is too low!" )
				end
			end
			
			if selected_item.XPCost and selected_item.XPCost > 0 then
				if ply_xp >= selected_item.XPCost then
					draw.SimpleText( string.Comma( selected_item.XPCost ) .." XP", "CH_Mining_Font_Size9", w * 0.9825, h * 0.89, CH_Mining.Colors.GMSBlue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( string.Comma( selected_item.XPCost ) .." XP", "CH_Mining_Font_Size9", w * 0.9825, h * 0.89, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
					can_craft_item = false
					
					no_craft_reason = CH_Mining.LangString( "Cannot craft due to missing XP!" )
				end
			end
			
			if not selected_item.CustomCheck( ply ) then
				can_craft_item = false
				no_craft_reason = selected_item.CustomCheckFailMessage
			end
			
			draw.SimpleText( no_craft_reason, "CH_Mining_Font_Size7", w / 2, h * 0.8475, CH_Mining.Colors.Red, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
	end
	
	-- Display the item model
	GUI_CraftingFrame.SpawnI = vgui.Create( "SpawnIcon", GUI_CraftItemPanel )
	GUI_CraftingFrame.SpawnI:SetSize( 200, 200 ) -- not responsive. SpawnIcons does not look good if not a power of 2, thus using scrw and scrh will make them look crap?
	GUI_CraftingFrame.SpawnI:SetPos( CH_Mining.ScrW * 0.0675, CH_Mining.ScrH * 0.06 )
	GUI_CraftingFrame.SpawnI:SetModel( "models/props_borealis/bluebarrel001.mdl" )
	GUI_CraftingFrame.SpawnI:SetVisible( false )
	GUI_CraftingFrame.SpawnI.PaintOver = function( self )
		EndTooltip( self )
	end
	GUI_CraftingFrame.SpawnI.OnMousePressed = function()
		return
	end
	
	GUI_CraftingFrame.GUI_CraftItemBtn = vgui.Create( "DButton", GUI_CraftItemPanel )
	GUI_CraftingFrame.GUI_CraftItemBtn:SetSize( CH_Mining.ScrW * 0.235, CH_Mining.ScrH * 0.04 )
	GUI_CraftingFrame.GUI_CraftItemBtn:SetPos( CH_Mining.ScrW * 0.005, CH_Mining.ScrH * 0.538 )
	GUI_CraftingFrame.GUI_CraftItemBtn:SetText( "" )
	GUI_CraftingFrame.GUI_CraftItemBtn.Paint = function( self, w, h )
		if is_crafting then
			-- Finished crafting
			if ( craft_time or 0 ) < CurTime() then
				is_crafting = false
				
				net.Start( "CH_Mining_Net_CraftItem" )
					net.WriteString( selected_item_key )
				net.SendToServer()
				
				GUI_CraftingFrame:Remove()
			end

			local bar_lenght = ( w / 10 ) * ( craft_time - CurTime() )

			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, bar_lenght, h )
			
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, w, 2 )
			surface.DrawRect( 0, h-2, w, 2 )
			surface.DrawRect( w-2, 0, 2, h )
			surface.DrawRect( 0, 0, 2, h )
		elseif can_craft_item and self:IsHovered() then
			surface.SetDrawColor( CH_Mining.Colors.GrayFront )
			surface.DrawRect( 0, 0, w, h )
			
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, w, 2 )
			surface.DrawRect( 0, h-2, w, 2 )
			surface.DrawRect( w-2, 0, 2, h )
			surface.DrawRect( 0, 0, 2, h )
		else
			surface.SetDrawColor( CH_Mining.Colors.GrayFront )
			surface.DrawRect( 0, 0, w, h )
			
			surface.SetDrawColor( CH_Mining.Colors.GMSBlue )
			surface.DrawRect( 0, 0, 2, 10 )
			surface.DrawRect( 0, 0, 10, 2 )
			surface.DrawRect( 0, h-10, 2, 10 )
			surface.DrawRect( 0, h-2, 10, 2 )
			surface.DrawRect( w-2, 0, 2, 10 )
			surface.DrawRect( w-10, 0, 10, 2 )
			surface.DrawRect( w-2, h-10, 2, 10 )
			surface.DrawRect( w-10, h-2, 10, 2 )
		end
		
		if is_crafting then
			draw.SimpleText( CH_Mining.LangString( "Crafting" ) .." ".. selected_item.Name, "CH_Mining_Font_Size9", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		elseif can_craft_item then
			draw.SimpleText( CH_Mining.LangString( "Craft" ) .." ".. selected_item.Name, "CH_Mining_Font_Size9", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			draw.SimpleText( CH_Mining.LangString( "Craft" ) .." ".. selected_item.Name, "CH_Mining_Font_Size9", w / 2, h / 2, CH_Mining.Colors.WhiteAlpha2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
	end
	GUI_CraftingFrame.GUI_CraftItemBtn.DoClick = function()
		if is_crafting then
			return
		end
		
		if not can_craft_item then
			surface.PlaySound( "common/wpn_denyselect.wav" )
			return
		end
		
		craft_time = CurTime() + 10
		is_crafting = true
	end
	GUI_CraftingFrame.GUI_CraftItemBtn:SetVisible( false )
end
