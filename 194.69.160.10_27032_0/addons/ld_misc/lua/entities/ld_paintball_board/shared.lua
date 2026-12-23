-- oink.industries
-- lua source: addons/ld_misc/lua/entities/ld_paintball_board/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Grande TV Paintball"
ENT.Author = "LockDown"
ENT.Category = "LockDown - Paintball"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- Point le plus proche sur le grand chassis, independamment du petit modele support.
-- Position monde (Vector) ; retourne Vector.
function ENT:PaintballNearestPoint(position)
    local point = self:WorldToLocal(position)
    return self:LocalToWorld(Vector(math.Clamp(point.x, -4, 4), math.Clamp(point.y, -74, 74), math.Clamp(point.z, -44, 44)))
end

