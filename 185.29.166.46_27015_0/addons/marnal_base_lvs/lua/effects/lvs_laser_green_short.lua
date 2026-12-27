-- oink.industries
-- lua source: addons/marnal_base_lvs/lua/effects/lvs_laser_green_short.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

-- constant render colors hoisted out of EFFECT:Render (render.Draw* reads them immediately)
local RENDER_COLOR_0_255_0_255 = Color( 0, 255, 0, 255 )
local RENDER_COLOR_255_255_255_255 = Color( 255, 255, 255, 255 )

EFFECT.MatBeam = Material( "effects/spark" )
EFFECT.MatSprite = Material( "sprites/light_glow02_add" )

function EFFECT:Init( data )
	local pos  = data:GetOrigin()
	local dir = data:GetNormal()

	self.ID = data:GetMaterialIndex()

	self:SetRenderBoundsWS( pos, pos + dir * 50000 )
end

function EFFECT:Think()
	if not LVS:GetBullet( self.ID ) then return false end

	return true
end

function EFFECT:Render()
	local bullet = LVS:GetBullet( self.ID )

	local endpos = bullet:GetPos()
	local dir = bullet:GetDir()

	local len = 300 * bullet:GetLength()

	render.SetMaterial( MarnalPackChemins.Material(self.MatSprite) ) 
	render.DrawBeam( endpos - dir * len * 2, endpos + dir * len * 2, 100, 1, 0, RENDER_COLOR_0_255_0_255 )

	render.SetMaterial( MarnalPackChemins.Material(self.MatBeam) )
	render.DrawBeam( endpos - dir * len, endpos + dir * len, 60, 1, 0, RENDER_COLOR_0_255_0_255 )
	render.DrawBeam( endpos - dir * len, endpos + dir * len, 15, 1, 0, RENDER_COLOR_255_255_255_255 )
end

