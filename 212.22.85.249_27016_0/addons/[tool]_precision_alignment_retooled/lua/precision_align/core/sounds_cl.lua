-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/precision_align/core/sounds_cl.lua

function PrecisionAlign.PlaySoundTrue()
    LocalPlayer():EmitSound("buttons/button15.wav", 100, 100)
end

function PrecisionAlign.PlaySoundFalse()
    LocalPlayer():EmitSound("buttons/lightswitch2.wav", 100, 100)
end

