-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_barrel/cl_init.lua
include("shared.lua")

local ScalarIcon = Material("materials/zerochain/zrush/ui/ui_barrel_scalar.png", "smooth")

//----------------------------//
function ENT:Draw()

	self:DrawModel()

	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 500)then
		local oil = self:GetOil()
		local Fuel = self:GetFuel()

		if(oil > 0)then
			self:Draw_MainInfo("Oil",oil,17.2,3.2,180)
			self:Draw_MainInfo("Oil",oil,-17.2,-3.2,0)
		elseif(Fuel > 0)then
			self:Draw_MainInfo("Fuel",Fuel,17.2,3.2,180)
			self:Draw_MainInfo("Fuel",Fuel,-17.2,-3.2,0)
		else
			self:Draw_MainInfo("Empty",0,17.2,3.2,180)
			self:Draw_MainInfo("Empty",0,-17.2,-3.2,0)
		end
	end
end

function ENT:Draw_MainInfo(ltype,lamount,posR,posF,ang)

	local aBar = 0

	aBar = (435/zrush.config.Machine["Barrel"] .Storage) * lamount

	if(aBar > 435)then
		aBar = 435
	end

	local lColor = Color(255,255,255)

	if(ltype == "Oil")then
		lColor = Color(0,0,0)
	elseif(ltype == "Fuel")then
		lColor = zrush.Fuel[self:GetFuelTypeID()].color
	end

	local nAng = self:GetAngles()
	nAng:RotateAroundAxis(self:GetForward(),-90)
	nAng:RotateAroundAxis(self:GetUp(),ang)

	local nPosA = self:GetPos() + self:GetRight()*posR + self:GetUp()*6.5 + self:GetForward() * posF
	cam.Start3D2D(nPosA , nAng, 0.1)
		draw.RoundedBox( 0, 0, -30, 60, 435, Color(125,125,125) )
		draw.RoundedBox( 0, 0, -30, 60, aBar, Color(lColor.r*0.5,lColor.g*0.5,lColor.b*0.5,lColor.a) )

		surface.SetDrawColor( Color(255,255,255,200) )
		surface.SetMaterial( ScalarIcon )
		surface.DrawTexturedRect(0, -30, 64, 435)
	cam.End3D2D()
end

function ENT:DrawTranslucent()
	self:Draw()
end


function ENT:Think()
	self:SetNextClientThink( CurTime())
    return true
end

