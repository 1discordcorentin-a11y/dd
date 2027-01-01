-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_dronejammer/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-19 10:21

include('shared.lua')

function ENT:Draw()

    self:DrawModel()

    local screen = self:GetAttachment(self:LookupAttachment("screen"))

    if screen == nil then return end

    local screenW = 128
    local screenH = 105

    cam.Start3D2D(screen.Pos, Angle(-screen.Ang.x, screen.Ang.y + 180, -screen.Ang.z + 90), 0.1)
		surface.SetDrawColor(0, 0, 0, 200)
        surface.DrawRect(-screenW / 2, -screenH / 2, screenW, screenH)
        surface.SetFont("AVDrones.BigFont")

        draw.SimpleText(self:GetEnabled() and "On" or "Off", "AVDrones.SmallFont", 0, -screenH / 3, self:GetEnabled() and Color(0, 255, 0) or Color(255, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Force: "..math.floor(self:GetPower() * 100).."%", "AVDrones.SmallFont", 0, screenH / 3, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  cam.End3D2D()
end

