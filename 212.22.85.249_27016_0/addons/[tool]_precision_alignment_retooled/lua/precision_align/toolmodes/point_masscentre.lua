-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/precision_align/toolmodes/point_masscentre.lua
local MODE = PrecisionAlign.PointToolMode("Mass Centre", 1020)

function MODE:GetClickPosition(_, _, Ent, Phys)
    if not IsValid(Ent) then return end

    return Ent:LocalToWorld(Phys:GetMassCenter())
end
