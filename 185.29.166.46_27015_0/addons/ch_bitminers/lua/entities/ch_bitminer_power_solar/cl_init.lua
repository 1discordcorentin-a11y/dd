-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_solar/cl_init.lua
include( "shared.lua" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if not CH_Bitminers.Config.PowerSources["SolarPanel"].EnableSolarDirt then
		return
	end
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_Bitminers.Config.DistanceTo3D2D then
		return
	end
	
	local Pos = self:GetPos()
	Pos = Pos + self:GetUp() * 8.3 + self:GetForward() * -7.5 + self:GetRight() * 4
	
	local Ang = self:GetAngles()

	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), 90 )
	Ang:RotateAroundAxis( Ang:Forward(), -90 )

	-- Perf : surface 3D2D visible uniquement de face ; rien à construire vu de dos.
	local to_eye = EyePos()
	to_eye:Sub( Pos )
	if to_eye:Dot( Ang:Up() ) <= 0 then
		return
	end

	cam.Start3D2D( Pos, Ang, 0.015 )
		draw.SimpleTextOutlined( CH_Bitminers.LangString( "Dirt" ) .." - ".. self:GetDirtAmount() .."%", "CH_Bitminers_Font_Size130", 350, 40, CH_Bitminers.Colors.Brown, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		
		draw.RoundedBox( 16, -150, 100, 1000, 125, CH_Bitminers.Colors.BG )
		
		draw.RoundedBox( 16, -150, 100, self:GetDirtAmount() * 10, 125, CH_Bitminers.Colors.Brown )
	cam.End3D2D()
end
