-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/entities/npc_indicator/cl_init.lua
include( "shared.lua" )

function ENT:Initialize()
	self.Spin = 0
end

function ENT:Draw()
	local realPos = self:GetPos()
	self.Spin = self.Spin + CH_FireSystem.Config.OverheadSpinningBubbleSpeed
	self:SetAngles( Angle( 0, self.Spin, 0 ) )

	self:SetColor( color_white )
	self:DrawModel()
end

