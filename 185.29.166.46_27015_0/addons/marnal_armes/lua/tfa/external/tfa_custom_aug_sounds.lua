-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_custom_aug_sounds.lua
local path = "weapons/tfa_custom_aug/"
local pref = "TFA_CUSTOM_AUG"
local hudcolor = Color(255, 255, 255, 255)

TFA.AddWeaponSound(pref .. ".Forearm", path .. "aug_forearm.wav")
TFA.AddWeaponSound(pref .. ".Clipout", path .. "aug_clipout.wav")
TFA.AddWeaponSound(pref .. ".Clipin", path .. "aug_clipin.wav")
TFA.AddWeaponSound(pref .. ".Tap", path .. "aug_tap.wav")
TFA.AddWeaponSound(pref .. ".Boltpull", path .. "aug_boltpull.wav")
TFA.AddWeaponSound(pref .. ".Boltforward", path .. "aug_boltforward.wav")
TFA.AddWeaponSound(pref .. ".Draw", path .. "aug_draw.wav")

if killicon and killicon.Add then
	killicon.Add("tfa_custom_aug", "marnal/armes/vgui/hud/tfa_custom_aug", hudcolor)
end
