-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_inss_g36k.lua
local path = "weapons/g36k/"
local pref = "TFA_INSS.G36K"
local hudcolor = Color(255, 255, 255, 255)


TFA.AddFireSound(pref .. ".1", path .. "fire1.wav", true, ")")
TFA.AddFireSound(pref .. ".2", path .. "supfire_1.wav", true, ")")

TFA.AddWeaponSound(pref .. ".Empty", path .. "m4a1_empty.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "m4a1_boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "m4a1_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Magout", path .. "m4a1_magout.wav")
TFA.AddWeaponSound(pref .. ".MagoutRattle", path .. "m4a1_magout_rattle.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "m4a1_magin.wav")
TFA.AddWeaponSound(pref .. ".Magrelease", path .. "m4a1_magrelease.wav")
TFA.AddWeaponSound(pref .. ".Maghitrelease", path .. "m4a1_maghitrelease.wav")              
TFA.AddWeaponSound(pref .. ".ROF", path .. "m4a1_fireselect.wav")
TFA.AddWeaponSound(pref .. ".Hit", path .. "m4a1_hit.wav")
