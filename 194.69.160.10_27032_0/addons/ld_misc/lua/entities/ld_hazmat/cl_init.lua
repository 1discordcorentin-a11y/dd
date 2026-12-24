-- oink.industries
-- lua source: addons/ld_misc/lua/entities/ld_hazmat/cl_init.lua
include("shared.lua")

-- Affiche la boîte et son action à proximité du joueur.
function ENT:Draw()
    self:DrawModel()

    local ply = LocalPlayer()
    local armory = rawget(_G, "LDArmory")
    if not IsValid(ply) or not LDUI or not armory or not armory.PaintWorldLabel then return end
    if ply:EyePos():DistToSqr(self:GetPos()) > 256 ^ 2 then return end

    local pos = self:WorldSpaceCenter() + Vector(0, 0, self:BoundingRadius() + 8)
    local ang = Angle(0, ply:EyeAngles().y - 90, 90)
    cam.Start3D2D(pos, ang, 0.045)
        armory.PaintWorldLabel("COMBINAISON", "HAZMAT", LDUI.C.gold, "[E]  ÉQUIPER")
    cam.End3D2D()
end

