-- oink.industries
-- lua source: addons/ch_mining/lua/entities/ch_mining_npc/cl_init.lua
include( "shared.lua" )

local mat_overhead_icon = Material( "materials/craphead_scripts/mining/gui/skills/extraction.png", "noclamp smooth" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	local ply = LocalPlayer()
	
	if ply:GetPos():DistToSqr( self:GetPos() ) >= CH_Mining.Config.DistanceTo3D2D then
		return
	end
	
	local ang = self:GetAngles()
	local angeyes = ply:EyeAngles()

	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), -90 )
	
	cam.Start3D2D( self:GetPos() + self:GetUp() * 85, Angle( 0, angeyes.y - 90, 90 ), 0.05 )
		if CH_Mining.Config.DrawDetailed3D2D then
			draw.RoundedBox( 8, -300, 20, 600, 200, CH_Mining.Colors.GrayAlpha )

			-- Wallet icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( mat_overhead_icon )
			surface.DrawTexturedRect( -280, 35, 165, 165 )
			
			local ply_name = "Hey" .." ".. ply:Nick() ..","
			if string.len( ply_name ) > 17 then
				ply_name = string.Left( ply_name, 17 ) ..".."
			end

			draw.SimpleTextOutlined( ply_name, "CH_Mining_Font_3D2D_60", -90, 30, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, color_black )
			draw.SimpleTextOutlined( CH_Mining.LangString( "View your mining dashboard" ), "CH_Mining_Font_3D2D_35", -90, 90, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, color_black )
			draw.SimpleTextOutlined( CH_Mining.LangString( "View inventory & leaderboards" ), "CH_Mining_Font_3D2D_35", -90, 125, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, color_black )
			draw.SimpleTextOutlined( CH_Mining.LangString( "Crafting items & upgrade skills" ), "CH_Mining_Font_3D2D_35", -90, 160, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 2, color_black )
		elseif CH_Mining.Config.DrawSimplistc3D2D then
			draw.SimpleTextOutlined( CH_Mining.LangString( "Mining" ), "CH_Mining_Font_3D2D_100", 0, 60, CH_Mining.Colors.GMSBlue, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, color_black )
			draw.SimpleTextOutlined( CH_Mining.LangString( "View your mining dashboard" ), "CH_Mining_Font_3D2D_60", 0, 150, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, color_black )
		end
	cam.End3D2D()
end
