-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_sv98_sounds.lua
local path = "weapons/tfa_ins2_sv98/"
local hudcolor = Color(255, 255, 255, 255)

TFA.AddWeaponSound("TFA_INS2_SV98.Boltback",path .. "m40a1_boltback.wav" )
TFA.AddWeaponSound("TFA_INS2_SV98.BoltRelease",path .. "m40a1_boltrelease.wav" )
TFA.AddWeaponSound("TFA_INS2_SV98.Empty",path .. "m40a1_empty.wav" )
TFA.AddWeaponSound("TFA_INS2_SV98.BoltLatch",path .. "m40a1_boltlatch.wav" )
TFA.AddWeaponSound("TFA_INS2_SV98.Boltforward",path .. "m40a1_boltforward.wav" )
TFA.AddWeaponSound("TFA_INS2_SV98.Roundin",path .. "m40a1_bulletin_1.wav" )

if killicon and killicon.Add then
	killicon.Add("tfa_ins2_m40a5", "marnal/armes/vgui/hud/tfa_ins2_m40a5", hudcolor)
end
