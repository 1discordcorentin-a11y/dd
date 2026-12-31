-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/client/ch_fire_menu.lua
print( "CL - Crap-Head's Fire System Initialized" )
isdarkrpfiresystemactive = true

net.Receive( "CH_FireSystem_Net_SendTruckModelCL", function( len, ply )
	LocalPlayer().CH_FireSystem_CurVehModel = net.ReadString()
end )

local ff_ui = Material( "craphead_scripts/fire_system/ff_ui.png" )

local col_gray_text = Color( 155, 164, 185, 255 )
local col_gray_scroll = Color( 34, 48, 77, 100 )
local col_red_scroll = Color( 255, 30, 30, 155 )

local col_red_button = Color( 255, 30, 30, 255 )
local col_red_button_hover = Color( 200, 20, 20, 255 )
local col_gray_button = Color( 34, 48, 77, 255 )
local col_gray_button_hover = Color( 49, 67, 97, 255 )

local col_bg_outer = Color( 11, 20, 40, 255 )
local col_bg_inner = Color( 19, 30, 54, 255 )

local col_white_alpha = Color( 255, 255, 255, 100 )

net.Receive( "CH_FireSystem_Net_FiretruckMenu", function( len, ply )
	local ply = LocalPlayer()
	
	local VehMenu = vgui.Create( "DFrame" )
	VehMenu:SetTitle( "" )
	VehMenu:SetSize( CH_FireSystem.ScrW * 0.5, CH_FireSystem.ScrH * 0.5 )
	VehMenu:SetPos( CH_FireSystem.ScrW * 0.5, CH_FireSystem.ScrH * 0.5 )
	VehMenu:Center()
	VehMenu.Paint = function( self )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( ff_ui )
		surface.DrawTexturedRect( 0, 0, CH_FireSystem.ScrW * 0.48, CH_FireSystem.ScrH * 0.495 )
		
		-- Draw the top title.
		draw.SimpleText( CH_FireSystem.LangString( "Firetruck Station" ), "CH_FireSystem_Font10", CH_FireSystem.ScrW * 0.034, CH_FireSystem.ScrH * 0.0375, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
	end
	VehMenu:MakePopup()
	VehMenu:ShowCloseButton( false )
	
	local VehMainExit = vgui.Create( "DButton", VehMenu )
	VehMainExit:SetSize( ScreenScale( 6.5 ), ScreenScale( 6.5 ) )
	VehMainExit:SetPos( CH_FireSystem.ScrW * 0.465, CH_FireSystem.ScrH * 0.04 )
	VehMainExit:SetText( "" )
	VehMainExit.Paint = function()
	end
	VehMainExit.DoClick = function()
		VehMenu:Remove()
	end
	
	local VehListPanel = vgui.Create( "DPanelList", VehMenu )
	VehListPanel:SetTall( ScreenScale( 147.5 ) )
	VehListPanel:SetWide( CH_FireSystem.ScrW * 0.466 )
	VehListPanel:SetPos( CH_FireSystem.ScrW * 0.009, CH_FireSystem.ScrH * 0.073 )
	VehListPanel:EnableVerticalScrollbar( true )
	VehListPanel:EnableHorizontal( true )
	VehListPanel.Paint = function( self, w, h )
		draw.RoundedBox( 2, 0, 2, w, h, color_transparent )
	end
	if ( VehListPanel.VBar ) then
		VehListPanel.VBar.Paint = function(self, w, h)
			draw.RoundedBox( 0, 0, 0, w, h, col_gray_scroll ) -- BG
		end
		
		VehListPanel.VBar.btnUp.Paint = function(self, w, h)
			draw.RoundedBox( 4, 0, 2, w, h, color_transparent )
		end
		
		VehListPanel.VBar.btnGrip.Paint = function(self, w, h)
			draw.RoundedBoxEx( 16, 0, 0, w, h, col_red_scroll, true, true, true, true )
		end
		
		VehListPanel.VBar.btnDown.Paint = function(self, w, h)
			draw.RoundedBox( 0, 0, 0, w, h, color_transparent )
		end
	end
	
	for k, v in pairs( CH_FireSystem.Trucks ) do
		if v.Name then
			-- Write them into tables that we can concat
			local temp_allowedteamnames = {}
			for k, v in pairs( v.AllowedTeamNames ) do
				table.insert( temp_allowedteamnames, k )
			end
			
			local allowed_jobs = table.concat( temp_allowedteamnames, ", " )
			
			local temp_ranksallowed = {}
			for k, v in pairs( v.ULXRanksAllowed ) do
				table.insert( temp_ranksallowed, k )
			end
			
			local allowed_ranks = table.concat( temp_ranksallowed, ", " )
			
			-- Draw the vehicle panel per truck
			local VehPanel = vgui.Create( "DPanelList" )
			VehPanel:SetTall( ScreenScale( 55 ) )
			VehPanel:SetWide( CH_FireSystem.ScrW * 0.455 )
			VehPanel:SetPos( ScreenScale( 3.3 ), ScreenScale( 10 ) )
			VehPanel:SetSpacing( 10 )
			VehPanel.Paint = function( self, w, h )
				-- Outer
				draw.RoundedBox( 2, CH_FireSystem.ScrW * 0.007, CH_FireSystem.ScrH * 0.0125, w, h, col_bg_outer )
				
				-- Firetruck model frame
				draw.RoundedBox( 2, CH_FireSystem.ScrW * 0.01, CH_FireSystem.ScrH * 0.0175, CH_FireSystem.ScrW * 0.125, CH_FireSystem.ScrH * 0.13, col_bg_inner )
				
				-- Firetruck text frame
				draw.RoundedBox( 2, CH_FireSystem.ScrW * 0.138, CH_FireSystem.ScrH * 0.0175, CH_FireSystem.ScrW * 0.313, CH_FireSystem.ScrH * 0.13, col_bg_inner )
				
				-- Vehicle name
				draw.SimpleText( v.Name, "CH_FireSystem_Font7", CH_FireSystem.ScrW * 0.07, CH_FireSystem.ScrH * 0.025, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
				
				-- Description
				draw.SimpleText( CH_FireSystem.LangString( "Description" ), "CH_FireSystem_Font7", CH_FireSystem.ScrW * 0.1445, CH_FireSystem.ScrH * 0.025, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
				
				local wrapped_text = DarkRP.textWrap( v.Description, "CH_FireSystem_Font7", w * 0.66 )
				draw.DrawText( wrapped_text, "CH_FireSystem_Font7", CH_FireSystem.ScrW * 0.1445, CH_FireSystem.ScrH * 0.045, col_white_alpha, TEXT_ALIGN_LEFT )
			
				-- Required job title
				surface.SetFont( "CH_FireSystem_Font6" )
				local allowed_jobs_text = CH_FireSystem.LangString( "Allowed Jobs" ) ..":"
				
				if string.len( allowed_jobs ) > 50 then
					allowed_jobs = string.Left( allowed_jobs, 50 ) ..".."
				end
				
				local x, y = surface.GetTextSize( allowed_jobs_text )
				draw.SimpleText( allowed_jobs_text, "CH_FireSystem_Font6", CH_FireSystem.ScrW * 0.1445, CH_FireSystem.ScrH * 0.105, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				
				draw.SimpleText( allowed_jobs, "CH_FireSystem_Font6", CH_FireSystem.ScrW * 0.1445 + ( x + CH_FireSystem.ScrW * 0.0025 ), CH_FireSystem.ScrH * 0.105, col_white_alpha, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

				-- Allowed rank title
				surface.SetFont( "CH_FireSystem_Font6" )
				local allow_rank_text = CH_FireSystem.LangString( "Allowed Ranks" ) ..":"

				if string.len( allowed_ranks ) > 50 then
					allowed_ranks = string.Left( allowed_ranks, 50 ) ..".."
				end
				
				local x, y = surface.GetTextSize( allow_rank_text )
				draw.SimpleText( allow_rank_text, "CH_FireSystem_Font6", CH_FireSystem.ScrW * 0.1445, CH_FireSystem.ScrH * 0.1275, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				
				if CH_FireSystem.Config.UseRequiredULXRanks then
					draw.SimpleText( allowed_ranks, "CH_FireSystem_Font6", CH_FireSystem.ScrW * 0.1445 + ( x + CH_FireSystem.ScrW * 0.0025 ), CH_FireSystem.ScrH * 0.1275, col_white_alpha, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				else
					draw.SimpleText( CH_FireSystem.LangString( "All ranks" ), "CH_FireSystem_Font6", CH_FireSystem.ScrW * 0.2695, CH_FireSystem.ScrH * 0.1275, col_white_alpha, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
				end
			end

			local VehIcon = vgui.Create( "DModelPanel", VehPanel )
			VehIcon:SetPos( -15, ScreenScale( 14 ) )
			VehIcon:SetSize( ScreenScale( 90 ), ScreenScale( 35 ) )
			VehIcon:SetModel( v.Model )
			VehIcon:GetEntity():SetAngles( Angle( -10, 0, 15 ) )
			local mn, mx = VehIcon.Entity:GetRenderBounds()
			local size = 0
			size = math.max( size, math.abs( mn.x ) + math.abs( mx.x ) )
			size = math.max( size, math.abs( mn.y ) + math.abs( mx.y ) )
			size = math.max( size, math.abs( mn.z ) + math.abs( mx.z ) )
			VehIcon:SetFOV( 45 )
			VehIcon:SetCamPos( Vector( size, size, size ) )
			VehIcon:SetLookAt( (mn + mx) * 0.5 )
			function VehIcon:LayoutEntity( Entity ) return end

			-- Retrieve/Remove buttons
			-- Remove
			if ply.CH_FireSystem_CurVehModel == v.Model then
				local VehRemoveCurrent = vgui.Create( "DButton", VehPanel )
				VehRemoveCurrent:SetPos( CH_FireSystem.ScrW * 0.395, CH_FireSystem.ScrH * 0.1075 )
				VehRemoveCurrent:SetSize( CH_FireSystem.ScrW * 0.05, CH_FireSystem.ScrH * 0.0285 )
				VehRemoveCurrent:SetText( "" )
				VehRemoveCurrent.Paint = function( self, w, h )
					draw.RoundedBox( 8, 0, 0, w, h, self:IsHovered() and col_gray_button_hover or col_gray_button )
					
					draw.SimpleText( CH_FireSystem.LangString( "Remove" ), "CH_FireSystem_Font6", w / 2, h * 0.48, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
				VehRemoveCurrent.DoClick = function()
					VehMenu:Remove()
					
					net.Start( "CH_FireSystem_Net_RemoveFireTruck" )
					net.SendToServer()
					ply.CH_FireSystem_CurVehModel = nil
				end
			-- Retrieve
			else
				local VehRetrieveTruck = vgui.Create("DButton", VehPanel)
				VehRetrieveTruck:SetPos( CH_FireSystem.ScrW * 0.395, CH_FireSystem.ScrH * 0.1075 )
				VehRetrieveTruck:SetSize( CH_FireSystem.ScrW * 0.05, CH_FireSystem.ScrH * 0.0285 )
				VehRetrieveTruck:SetText( "" )
				VehRetrieveTruck.Paint = function( self, w, h )
					draw.RoundedBox( 8, 0, 0, w, h, self:IsHovered() and col_red_button_hover or col_red_button )
					
					draw.SimpleText( CH_FireSystem.LangString( "Retrieve" ), "CH_FireSystem_Font6", w / 2, h * 0.48, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
				VehRetrieveTruck.DoClick = function()
					VehMenu:Remove()
					
					net.Start( "CH_FireSystem_Net_SpawnFireTruck" )
						net.WriteString( k )
					net.SendToServer()
				end
			end
			
			VehListPanel:AddItem( VehPanel )
		end
	end
end )
