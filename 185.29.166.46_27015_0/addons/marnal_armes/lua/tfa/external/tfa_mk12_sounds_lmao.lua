-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_mk12_sounds_lmao.lua
local path = "weapons/tfa_ins2_mk12/"
local hudcolor = Color(255, 255, 255, 255)

TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.Boltback",path .. "m16_boltback.wav" )
TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.Boltrelease",path .. "m16_boltrelease.wav" )
TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.Empty",path .. "m14_empty.wav" )
TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.ROF",path .. "m4a1_fireselect.wav" )
TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.Magrelease",path .. "m14_magrelease.wav" )
TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.Magout",path .. "fg42_magout.wav" )
TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.Magin",path .. "fg42_magin.wav" )
TFA.AddWeaponSound("TFA_INS_PACK_MLG_MK12.Hit",path .. "mk18_hit.wav" )

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_mk12", "marnal/armes/vgui/hud/tfa_ins2_mk12", hudcolor)
end
