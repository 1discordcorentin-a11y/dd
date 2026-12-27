-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_ins2_hecateii.lua
local path = "weapons/hecateii/"
local pref = "TFA_INS2.hecateii"

TFA.AddFireSound(pref .. ".Fire", {path .. "ax308_fire_1.wav", path .. "ax308_fire_2.wav", path .. "ax308_fire_3.wav"}, true, ")")

TFA.AddWeaponSound( pref .. ".BoltRelease", path .. "ax308_boltrelease.wav" )
TFA.AddWeaponSound( pref .. ".Boltback", path .. "ax308_boltback.wav" )
TFA.AddWeaponSound( pref .. ".Boltforward", path .. "ax308_boltup.wav" )
TFA.AddWeaponSound( pref .. ".BoltLatch", path .. "ax308_boltdown.wav" )

TFA.AddWeaponSound( pref .. ".Rattle", path .. "ax308_rattle.wav" )

TFA.AddWeaponSound( pref .. ".Magrelease", path .. "ax308_magrelease.wav" )
TFA.AddWeaponSound( pref .. ".Magout", path .. "ax308_magout.wav" )
TFA.AddWeaponSound( pref .. ".Magin", path .. "ax308_magin.wav" )

TFA.AddWeaponSound( pref .. ".Empty", path .. "ax308_empty.wav" )
