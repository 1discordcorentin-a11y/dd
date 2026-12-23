-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_oilspot_generator/cl_init.lua
include("shared.lua")

function ENT:HasToolActive()
	if(!LocalPlayer():Alive())then return false end
	if(LocalPlayer() == nil)then return false end
	if(!LocalPlayer():IsValid())then return false end
	if(LocalPlayer():GetActiveWeapon() == nil)then return false end
	if(!LocalPlayer():GetActiveWeapon():IsValid())then return false end
	if(LocalPlayer():GetActiveWeapon():GetClass() == nil)then return false end
	if(LocalPlayer():GetActiveWeapon():GetClass() == "gmod_tool" && LocalPlayer():GetTool())then
		if(LocalPlayer():GetTool().Name == "#OilSpot Spawner")then
			return true
		end
	end
	return false
end

function ENT:Draw()
	if(!self:HasToolActive())then
		return
	end
	self:DrawModel()
	self:DrawInfo01()

	if(self:GetPos():Distance(LocalPlayer():GetPos()) > 300)then return end
	self:DrawInfo02()
end

local circleeIcon = Material("materials/zerochain/zrush/ui/zrush_circle.png", "smooth")

function ENT:DrawInfo01()
	local Pos = self:GetPos()
	local Ang =self:GetAngles()
	local size = self:GetSpawnRadius()
	cam.Start3D2D(Pos , Ang, 1)
		surface.SetDrawColor( 0,0,0,125)
		surface.SetMaterial( circleeIcon )
		surface.DrawTexturedRect( -size/2, -size/2, size, size  )
	cam.End3D2D()
end

function ENT:DrawInfo02()
	local Pos = self:GetPos()
	local Ang = Angle( 0, LocalPlayer():EyeAngles().y - 90, 90 )
	Pos = Pos + Ang:Right() * -20

	local Text = zrush.language.General["OilSpotSpawner"]

	cam.Start3D2D(Pos , Ang, 0.3)
		draw.DrawText(Text, "zrush_oilspotgenerator_font01",0,  -75,  Color(255,255,255,255), TEXT_ALIGN_CENTER )
	cam.End3D2D()
end

function ENT:DrawTranslucent()
	self:Draw()
end

