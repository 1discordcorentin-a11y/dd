-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/entities/ch_fire_extinguisher_cabinet/cl_init.lua
include( "shared.lua" )

local col_bg = Color( 20, 20, 20, 220 )

net.Receive( "CH_FireSystem_Net_StartCabinetCooldown", function( length, ply )
	local countdown_time = net.ReadUInt( 10 )
	local ent = net.ReadEntity()
	
	ent.CooldownTime = CurTime() + countdown_time
end )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) > CH_FireSystem.Config.DistanceTo3D2D then
		return
	end

	-- The front panel
	local Pos = self:GetPos()
	local Ang = self:GetAngles()
	Pos = Pos + self:GetUp() * 9.9 + self:GetForward() * 4.4

	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), -90 )

	cam.Start3D2D( Pos, Ang, 0.02 )
		draw.RoundedBox( 8, -125, 465, 250, 60, col_bg )
		
		local cur_time = CurTime()
		
		if self:GetCooldown() and self:GetCooldown() > cur_time then
			draw.SimpleTextOutlined( string.ToMinutesSeconds( math.Round( self:GetCooldown() - cur_time ) ), "CH_FireSystem_Font_3D2D_50", 0, 495, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		else
			draw.SimpleTextOutlined( CH_FireSystem.LangString( "Take Ext." ), "CH_FireSystem_Font_3D2D_50", 0, 495, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
		end
	cam.End3D2D()
end
