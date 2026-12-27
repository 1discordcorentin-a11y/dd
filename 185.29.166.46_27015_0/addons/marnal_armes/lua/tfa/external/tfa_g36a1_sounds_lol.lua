-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_g36a1_sounds_lol.lua
local path = "weapons/tfa_ins2_g36a1/"
local pref = "TFA_INS2_G36A1"
local hudcolor = Color(255, 255, 255, 255)

TFA.AddWeaponSound(pref .. ".Magout", path .. "g36a1_magout.wav")
TFA.AddWeaponSound(pref .. ".Magin", path .. "g36a1_magin.wav")
TFA.AddWeaponSound(pref .. ".Boltback", path .. "g36a1_boltback.wav")
TFA.AddWeaponSound(pref .. ".Boltrelease", path .. "g36a1_boltrelease.wav")
TFA.AddWeaponSound(pref .. ".ROF", path .. "g36a1_rof.wav")

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_g36a1", "marnal/armes/vgui/hud/tfa_ins2_g36a1", hudcolor)
end
