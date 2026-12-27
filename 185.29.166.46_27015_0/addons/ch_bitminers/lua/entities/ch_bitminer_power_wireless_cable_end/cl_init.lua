-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_wireless_cable_end/cl_init.lua
include( "shared.lua" )

function ENT:DrawTranslucent()
	self:DrawModel()

	local ply = LocalPlayer()
	local pos = self:GetPos()
	
	-- Distance check
	if ply:GetPos():DistToSqr( pos ) >= CH_Bitminers.Config.DistanceTo3D2D then
		return
	end

	pos = pos + self:GetUp() * 1.8 + self:GetForward() * -4.2
	local ang = self:GetAngles()

	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), 90 )

	-- Perf : surface 3D2D visible uniquement de face ; rien à construire vu de dos.
	local to_eye = EyePos()
	to_eye:Sub( pos )
	if to_eye:Dot( ang:Up() ) <= 0 then
		return
	end

	cam.Start3D2D( pos, ang, 0.015 )
		draw.SimpleTextOutlined( "ID: ".. self:GetConnectorID(), "CH_Bitminers_Font_Size85", 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	cam.End3D2D()
end
