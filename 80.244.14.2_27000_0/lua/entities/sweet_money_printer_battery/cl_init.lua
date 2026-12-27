-- oink.industries
-- lua source: lua/entities/sweet_money_printer_battery/cl_init.lua
include("shared.lua")


function ENT:Initialize()
end

function ENT:Draw()
self:DrawModel()

if(LocalPlayer():IsValid() and LocalPlayer():Alive() and LocalPlayer():GetEyeTrace()) then
if(LocalPlayer():GetEyeTrace().HitPos:Distance(self:GetPos()) < 50) then
local Pos = self:GetPos()
local Ang = LocalPlayer():EyeAngles()

surface.SetFont("HUDNumber5")


local ang = EyeAngles()+Angle(0,-80,0)
local offset = Vector( 0, 0, 12 )
local pos = self:GetPos() + offset + ang:Up()
local dist = LocalPlayer():GetPos():Distance(EyePos())

ang:RotateAroundAxis( ang:Forward(), 25 )
ang:RotateAroundAxis( ang:Right(), 25 )

  
cam.Start3D2D( pos, Angle( 0, ang.y, 90 ), 0.15 )      
    draw.SimpleTextOutlined("Money Printer Battery", "defaultsmall", 0, 0, Color(204, 102, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1.0, Color(15,15,15))
cam.End3D2D()	
end
end
end
