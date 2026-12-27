-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_ins2_mosin_nagant.lua
local path = "weapons/mosin_nagant/"
local pref = "TFA_INS2.Mosin"

TFA.AddFireSound(pref .. ".Fire", path .. "mosin_fp.wav", true, ")" )
TFA.AddFireSound(pref .. ".Fire_Suppressed", path .. "mosin_suppressed.wav" )

TFA.AddWeaponSound( pref .. ".Boltback", path .. "mosin_boltback.wav" )
TFA.AddWeaponSound( pref .. ".Boltrelease", path .. "mosin_boltrelease.wav" )
TFA.AddWeaponSound( pref .. ".Boltforward", path .. "mosin_boltforward.wav" )
TFA.AddWeaponSound( pref .. ".Boltlatch", path .. "mosin_boltlatch.wav" )
TFA.AddWeaponSound( pref .. ".Roundin", { path .. "mosin_bulletin_1.wav", path .. "mosin_bulletin_2.wav", path .. "mosin_bulletin_3.wav", path .. "mosin_bulletin_4.wav" } )
TFA.AddWeaponSound( pref .. ".Empty", path .. "mosin_empty.wav")
TFA.AddWeaponSound( pref .. ".Draw", path .. "mosin_draw.wav")
TFA.AddWeaponSound( pref .. ".Holster", path .. "mosin_draw.wav")

