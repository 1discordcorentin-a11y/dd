-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/autorun/precision_align_init.lua
include("includes/gloader.lua")

PrecisionAlign = {}
PrecisionAlign.PA = "precision_align"
PrecisionAlign.PA_ = PrecisionAlign.PA .. "_"
gloader.Load("PrecisionAlign", "precision_align")
