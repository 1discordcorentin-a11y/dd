-- oink.industries
-- lua source: addons/heracles_metal_detector/lua/entities/ent_metal_detector_triggerbox/cl_init.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

include('shared.lua')
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.bTrigger = false
ENT.bHasLicence = false

ENT.lightMaterial = Material( "sprites/gmdm_pickups/light" )
ENT.lightColor = Color( 255, 255, 255, 255 )
ENT.lightGreen = Color( 50, 255, 50, 255 )
ENT.lightOrange = Color( 255, 200, 50, 255 )
ENT.lightRed = Color( 255, 50, 50, 255 )

function ENT:Initialize()
	self.topAttachment1 = self:LookupAttachment("Top_01")
	self.topAttachment2 = self:LookupAttachment("Top_02")
	self.topAttachment3 = self:LookupAttachment("Top_03")
	self.topAttachment4 = self:LookupAttachment("Top_04")
end

function ENT:Draw()
	--self:DrawModel()
end

function ENT:DrawTranslucent()
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= 100000 then return end
	
	local flash = math.abs( math.sin( CurTime() * 10 ) * 255 )

	if self.bTrigger then
		if self.bHasLicence then
			self.lightColor = ColorAlpha( self.lightOrange, flash )
		else
			self.lightColor = ColorAlpha( self.lightRed, flash )
		end
	elseif self.lightColor != Color(50, 255, 50, 255) then
		self.lightColor = Color(50, 255, 50, 255)
	end

	cam.Start3D()
		render.SetMaterial( self.lightMaterial )
		render.DrawSprite( self:GetAttachment(self.topAttachment1).Pos, 10, 10, self.lightColor)
		render.DrawSprite( self:GetAttachment(self.topAttachment2).Pos, 10, 10, self.lightColor)
		render.DrawSprite( self:GetAttachment(self.topAttachment3).Pos, 10, 10, self.lightColor)
		render.DrawSprite( self:GetAttachment(self.topAttachment4).Pos, 10, 10, self.lightColor)
	cam.End3D()
end
