-- oink.industries
-- lua source: addons/ld_armurerie/lua/entities/ld_armurerie/cl_init.lua
-- LockDown Armurerie - access point (client): 3D2D plaque only, no cabinet model
include("shared.lua")

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

local DRAW_DIST = 400 * 400
local SCALE = 0.065

function ENT:Draw()
end

-- Wall-mounted plaque: oriented with the entity so staff can aim it at a prop face.
function ENT:DrawTranslucent()
	if not LDUI or not LDArmory or not LDArmory.PaintLockerLabel then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply:GetPos():DistToSqr(self:GetPos()) > DRAW_DIST then return end

	local pos = self:LocalToWorld(Vector(0, 0, 6))
	local ang = self:LocalToWorldAngles(Angle(0, 90, 90))

	-- Flip when the player stands behind the plaque so the label stays readable.
	if (ply:EyePos() - pos):Dot(ang:Up()) < 0 then
		ang:RotateAroundAxis(ang:Right(), 180)
	end

	cam.Start3D2D(pos, ang, SCALE)
		LDArmory.PaintLockerLabel(self)
	cam.End3D2D()
end

