-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_ins2_ak12.lua
local path = "weapons/tfa_grovez/ak12/"

TFA.AddFireSound("TFA_AK12.1", path .. "fire/ak12_fire.wav", false, ")" )
TFA.AddFireSound("TFA_AK12.2", path .. "fire/ak12_outdoor_silence_close_loop1.ogg", false, ")" )

TFA.AddWeaponSound("TFA_AK12.ROF", path .. "ak12_selector.wav")
TFA.AddWeaponSound("TFA_AK12.Draw", path .. "ak12_draw.wav")
TFA.AddWeaponSound("TFA_AK12.Holster", path .. "ak12_holster.wav")
TFA.AddWeaponSound("TFA_AK12.Magout", path .. "ak12_reload_start.wav")
TFA.AddWeaponSound("TFA_AK12.Hit", path .. "ak12_mag_hit.wav")
TFA.AddWeaponSound("TFA_AK12.Rattle", path .. "ak12_reload_rattle.wav")
TFA.AddWeaponSound("TFA_AK12.MagRelease", path .. "ak12_mag_out.wav")
TFA.AddWeaponSound("TFA_AK12.Magin", path .. "ak12_mag_in.wav")
TFA.AddWeaponSound("TFA_AK12.Boltback", path .. "ak12_bolt_back.wav")
TFA.AddWeaponSound("TFA_AK12.Boltrelease", path .. "ak12_bolt_release.wav")

