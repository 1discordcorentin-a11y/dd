-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/precision_align/toolmodes/plane_hitnormal.lua
local MODE = PrecisionAlign.PlaneToolMode("Hitnormal", 3010)

function MODE:OnClick(_, _, Normal)
    PrecisionAlign.Functions.set_plane( PrecisionAlign.SelectedPlane, nil, Normal )
end
