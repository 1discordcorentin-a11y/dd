-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_ins2_ultimax100_sounds.lua
local path = "weapons/tfa_ins2_ultimax100/"
local pref = "TFA_INS2_ULTIMAX100"
local hudcolor = Color(255, 255, 255, 255)

sound.Add( {
	name = "TFA_INS2_ULTIMAX100.1",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 93,
	pitch = { 100 },
	sound = {"weapons/tfa_ins2_ultimax100/ultimax-1.wav", "weapons/tfa_ins2_ultimax100/ultimax-2.wav"}
} )

TFA.AddWeaponSound(pref .. ".Magout", path .. "ultimax100_magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "ultimax100_magin.wav")
TFA.AddWeaponSound(pref .. ".DrumMagout", path .. "ultimax100_drumout.wav")
TFA.AddWeaponSound(pref .. ".DrumMagin", path .. "ultimax100_drumin.wav")
TFA.AddWeaponSound(pref .. ".DrumMagHit", path .. "galil_drum_maghit.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "ultimax100_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "ultimax100_boltback.wav")
TFA.AddWeaponSound(pref .. ".ROF", path .. "m16_fireselect.wav")
TFA.AddWeaponSound(pref .. ".Empty", path .. "m16_empty.wav")

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_ultimax100", "marnal/armes/vgui/hud/tfa_ins2_ultimax100", hudcolor)
end
