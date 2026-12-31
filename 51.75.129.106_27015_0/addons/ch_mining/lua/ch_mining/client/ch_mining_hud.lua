-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/client/ch_mining_hud.lua
CreateClientConVar( "CH_Mining_DrawMiningInventory", "1", true, false, "Should the players mining inventory be displayed on the HUD when pickaxe or jackhammer is equipped?", 0, 1 )
CreateClientConVar( "CH_Mining_DrawMiningLevel", "1", true, false, "Should the players mining xp and level be displayed on the HUD when pickaxe or jackhammer is equipped?", 0, 1 )

CreateClientConVar( "CH_Mining_InventoryHUD_X", CH_Mining.Config.InventoryXPos, true, false, "Set the X position of the inventory HUD on the players screen", 0, 1 )
CreateClientConVar( "CH_Mining_InventoryHUD_Y", CH_Mining.Config.InventoryYPos, true, false, "Set the Y position of the inventory HUD on the players screen", 0, 1 )

CreateClientConVar( "CH_Mining_LevelHUD_X", CH_Mining.Config.LevelXPos, true, false, "Set the X position of the level HUD on the players screen", 0, 1 )
CreateClientConVar( "CH_Mining_LevelHUD_Y", CH_Mining.Config.LevelYPos, true, false, "Set the Y position of the inventory HUD on the players screen", 0, 1 )

local color_gold = CH_Mining.Rocks["Gold"].Color
local color_stone = CH_Mining.Rocks["Stone"].Color
local color_iron = CH_Mining.Rocks["Iron"].Color
local color_diamond = CH_Mining.Rocks["Diamond"].Color
local color_ruby = CH_Mining.Rocks["Ruby"].Color
local color_amethyst = CH_Mining.Rocks["Amethyst"].Color
local color_rare = CH_Mining.Rocks["Rare"].Color
local color_emerald = CH_Mining.Rocks["Emerald"].Color
local color_bloodstone = CH_Mining.Rocks["Bloodstone"].Color

local icon_size = 47

function CH_Mining.DrawMiningHUD()	
	-- Perform multiple checks
	local ply = LocalPlayer()
	
	if not IsValid( ply ) or not ply:Alive() then
		return
	end
	
	if not CH_Mining.Config.HUDShowTime then
		local active_wep = ply:GetActiveWeapon()
		if not IsValid( active_wep ) then
			return
		end
		
		if active_wep:GetClass() != "ch_mining_pickaxe" and active_wep:GetClass() != "ch_mining_pickaxe_afk" and active_wep:GetClass() != "ch_mining_jackhammer" then
			return
		end
	else
		if not ply.CH_Mining_ShowHUD or ply.CH_Mining_ShowHUD < CurTime() then
			return
		end
	end
	
	-- Check for CL var
	local should_show_inventory = GetConVar( "CH_Mining_DrawMiningInventory" ):GetInt()
	local should_show_level = GetConVar( "CH_Mining_DrawMiningLevel" ):GetInt()
	
	if should_show_inventory == 1 then
		if not ply.CH_Mining_Inventory then
			return
		end
		
		-- Setup vars
		local inv_pos_x = CH_Mining.ScrW * GetConVar( "CH_Mining_InventoryHUD_X" ):GetFloat()
		local inv_pos_y = CH_Mining.ScrH * GetConVar( "CH_Mining_InventoryHUD_Y" ):GetFloat()
		
		-- Draw bg, icons and inventory info
		surface.SetDrawColor( CH_Mining.Config.BGColor )
		surface.DrawRect( inv_pos_x, inv_pos_y, CH_Mining.ScrW * 0.1075, CH_Mining.ScrH * 0.455 )
		
		-- Gold
		surface.SetDrawColor( color_gold )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.005 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Gold" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.0175 ), color_gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Gold"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.037 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Stone
		surface.SetDrawColor( color_stone )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.055 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Stone" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.0675 ), color_stone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Stone"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.085 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Iron
		surface.SetDrawColor( color_iron )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.105 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Iron" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.1175 ), color_iron, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Iron"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.137 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Diamond
		surface.SetDrawColor( color_diamond )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.155 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Diamond" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.1675 ), color_diamond, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Diamond"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.185 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Ruby
		surface.SetDrawColor( color_ruby )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.205 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Ruby" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.2175 ), color_ruby, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Ruby"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.237 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Amethyst
		surface.SetDrawColor( color_amethyst )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.255 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Amethyst" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.2675 ), color_amethyst, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Amethyst"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.285 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Rare
		surface.SetDrawColor( color_rare )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.305 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Rare" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.3175 ), color_rare, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Rare"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.337 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Emerald
		surface.SetDrawColor( color_emerald )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.355 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Emerald" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.3675 ), color_emerald, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Emerald"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.385 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		
		-- Bloodstone
		surface.SetDrawColor( color_bloodstone )
		surface.SetMaterial( CH_Mining.Materials.Diamond )
		surface.DrawTexturedRect( inv_pos_x + ( CH_Mining.ScrW * 0.005 ), inv_pos_y + ( CH_Mining.ScrH * 0.405 ), icon_size, icon_size )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "Bloodstone" ), "CH_Mining_Font_Size9", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.4175 ), color_bloodstone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
		draw.SimpleTextOutlined( string.Comma( ply.CH_Mining_Inventory["Bloodstone"] ) .." ".. CH_Mining.LangString( "minerals" ), "CH_Mining_Font_Size8", inv_pos_x + ( CH_Mining.ScrW * 0.0325 ), inv_pos_y + ( CH_Mining.ScrH * 0.437 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black )
	end
	
	if should_show_level == 1 then
		local xp_pos_x = CH_Mining.ScrW * GetConVar( "CH_Mining_LevelHUD_X" ):GetFloat()
		local xp_pos_y = CH_Mining.ScrH * GetConVar( "CH_Mining_LevelHUD_Y" ):GetFloat()
		
		-- xp vars
		local ply_xp = ply:CH_Mining_GetXP()
		local ply_xp_for_level = ply:CH_Mining_XPRequiredForLevel()
		
		-- Draw XP
		draw.SimpleTextOutlined( CH_Mining.LangString( "You have" ) .." ".. ply_xp .." / ".. ply_xp_for_level .." XP", "CH_Mining_Font_Size9", xp_pos_x, xp_pos_y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black )

		local size_of_bar = CH_Mining.ScrW * 0.3
		local size_per_xp = size_of_bar / ply_xp_for_level
		local bar_lenght = size_per_xp * ply_xp
		
		draw.RoundedBox( 3, xp_pos_x - ( CH_Mining.ScrW * 0.15 ), xp_pos_y + ( CH_Mining.ScrH * 0.014 ), bar_lenght, CH_Mining.ScrH * 0.0225, CH_Mining.Colors.GMSBlue )
		
		surface.SetDrawColor( color_white )
		surface.SetMaterial( CH_Mining.Materials.StripesBG )
		surface.DrawTexturedRect( xp_pos_x - ( CH_Mining.ScrW * 0.15 ), xp_pos_y + ( CH_Mining.ScrH * 0.015 ), size_of_bar, CH_Mining.ScrH * 0.0225 )
		
		draw.SimpleTextOutlined( math.floor( ply_xp / ply_xp_for_level * 100 ) .."%", "CH_Mining_Font_Size8", xp_pos_x, xp_pos_y + ( CH_Mining.ScrH * 0.0255 ), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black )
		
		draw.SimpleTextOutlined( CH_Mining.LangString( "You are level" ) .." ".. ply:CH_Mining_GetLevel(), "CH_Mining_Font_Size9", xp_pos_x, xp_pos_y + ( CH_Mining.ScrH * 0.05 ), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black )
	end
end
hook.Add( "HUDPaint", "CH_Mining.DrawMiningHUD", CH_Mining.DrawMiningHUD )
