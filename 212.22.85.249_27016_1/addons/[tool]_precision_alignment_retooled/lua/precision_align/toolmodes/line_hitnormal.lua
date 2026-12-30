-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/precision_align/toolmodes/line_hitnormal.lua
local MODE = PrecisionAlign.LineToolMode("Hitnormal", 2020)

function MODE:OnClick(_, _, Normal)
    PrecisionAlign.Functions.set_line( PrecisionAlign.SelectedLine, nil, nil, Normal, nil )
end
