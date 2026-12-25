-- oink.industries
-- lua source: lua/entities/sent_spawnpoint/cl_init.lua
include("shared.lua")

surface.CreateFont("spawnpoint_roboto_25", {
	font = "Roboto Thin",
	size = 25,
	weight = 350,
	extended = true,
	antialias = true,
})


function ENT:Initialize()
end

local sqdist = 245^2

function ENT:DrawTranslucent()
    self:DrawModel()

    local playerPos = LocalPlayer():GetPos()
    local entPos = self:GetPos()
   
    local distance = playerPos:DistToSqr(entPos)

	if distance >= sqdist then return end

    local Health = self:Health()
    local maxHealth = self:GetMaxHealth()

	local _, max = self:GetRotatedAABB(self:OBBMins(), self:OBBMaxs())
	local rotation = (entPos - EyePos()):Angle().yaw - 90
	local sine = math.sin(RealTime()) / 3 + .5

	cam.Start3D2D(entPos + Vector(0, 0, math.abs(max.z / 2) + 12 + sine), Angle(0, rotation, 90), 0.13)
	
	surface.SetFont("spawnpoint_roboto_25")

	local health_text = string.format("%s/%s", Health, maxHealth)
	local text_width, text_height = surface.GetTextSize(health_text)
	local alpha = math.Clamp(3 - (distance / 80), 0, 1) * 200

	surface.SetDrawColor(17, 17, 18, 200)
	surface.DrawRect(-text_width / 2 - 5, 10, text_width + 10, text_height + 10)
	surface.SetDrawColor(255, 255, 255, 200)
	surface.DrawRect(-text_width / 2 - 5, text_height + 20, text_width + 10, 3)
	draw.DrawText(health_text, "spawnpoint_roboto_25", 0, 14, Color(255, 255, 255), TEXT_ALIGN_CENTER)
	
	cam.End3D2D()
	
	self:DrawModel(STUDIO_DRAWTRANSLUCENTSUBMODELS)
end
