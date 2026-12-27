-- oink.industries
-- lua source: addons/ch_bitminers/lua/entities/ch_bitminer_power_generator_fuel_medium/cl_init.lua
include( "shared.lua" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	-- Check config
	if not CH_Bitminers.Config.DrawTitleOnUpgrades then
		return
	end
	
	local ply = LocalPlayer()
	local pos = self:GetPos()
	
	-- Distance check
	if ply:GetPos():DistToSqr( pos ) >= CH_Bitminers.Config.DistanceTo3D2D then
		return
	end

	pos = pos + self:GetUp() * 25
	local ang = self:GetAngles()
	local eyeang = ply:EyeAngles()
	
	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), -90 )
	
	cam.Start3D2D( pos, Angle( 0, eyeang.y - 90, 90 ), 0.04 )
		draw.SimpleTextOutlined( self:GetText(), "CH_Bitminers_Font_Size85", 0, 0, CH_Bitminers.Config.UpgradesTitleColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	cam.End3D2D()
end
