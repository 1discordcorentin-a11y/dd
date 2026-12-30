-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/precision_align/toolmodes/point_boundingboxcentre.lua
local MODE = PrecisionAlign.PointToolMode("Bounding Box Centre", 1030)

function MODE:GetClickPosition(_, _, Ent, _)
    if not IsValid(Ent) then return end

    return Ent:LocalToWorld(Ent:OBBCenter())
end
