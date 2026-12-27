-- oink.industries
-- lua source: addons/floridarp_receleur/lua/entities/ent_floridarp_receleur/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:GetPos():DistToSqr(self:GetPos()) > 600 * 600 then return end
    local angle = Angle(0, ply:EyeAngles().y - 90, 90)
    cam.Start3D2D(self:GetPos() + Vector(0, 0, 83), angle, 0.1)
        draw.RoundedBox(12, -195, -37, 390, 85, Color(18, 25, 30, 230))
        draw.SimpleText("RECELEUR", "DermaLarge", 0, -30, Color(246, 190, 85), TEXT_ALIGN_CENTER)
        draw.SimpleText("E - Revendre un véhicule", "DermaDefaultBold", 0, 13, color_white, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

