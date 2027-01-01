-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/entities/npc_firetruck/cl_init.lua
include( "shared.lua" )

local mat_firetruck = Material( "materials/craphead_scripts/fire_system/firetruck.png", "noclamp smooth" )
local col_bg = Color( 30, 30, 30, 240 )
local col_orange = Color( 255, 165, 51, 255 )

function ENT:Draw()
	self:DrawModel()
	
	local ply = LocalPlayer()
	
	if ply:GetPos():DistToSqr( self:GetPos() ) >= CH_FireSystem.Config.DistanceTo3D2D then
		return
	end
	
	if CH_FireSystem.Config.OverheadTextDisplay then
		local Ang = self:GetAngles()
		local AngEyes = ply:EyeAngles()

		Ang:RotateAroundAxis( Ang:Forward(), 90 )
		Ang:RotateAroundAxis( Ang:Right(), -90 )
		
		cam.Start3D2D( self:GetPos() + self:GetUp() * 85, Angle( 0, AngEyes.y - 90, 90 ), 0.04 )
			draw.RoundedBox( 12, -270, 0, 560, 200, col_bg )

			-- Draw crate of crops
			surface.SetDrawColor( color_white )
			surface.SetMaterial( mat_firetruck )
			surface.DrawTexturedRect( -260, 0, 210, 210 )
			
			draw.SimpleTextOutlined( CH_FireSystem.Config.NPCDisplayName, "CH_FireSystem_Font_3D2D_50", -40, 40, col_orange, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
			draw.SimpleTextOutlined( CH_FireSystem.Config.NPCDisplayDescription, "CH_FireSystem_Font_3D2D_30", -40, 90, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, color_black )
		cam.End3D2D()
	end
end
