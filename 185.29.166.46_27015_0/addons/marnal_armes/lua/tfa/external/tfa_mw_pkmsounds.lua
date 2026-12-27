-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa/external/tfa_mw_pkmsounds.lua
local hudcolor = Color(255, 0, 0, 255)
if killicon and killicon.Add then
    killicon.Add("tfa_mw_pkm", "marnal/armes/vgui/hud/tfa_mw_pkm", hudcolor)
end

-- MW19 PKM Fire Sound
--local path = "iw8_pkm/fire/"

--TFA.AddFireSound("pkm_shot", path .. "fire1.ogg","fire2.ogg","fire3.ogg", false, ")" )
sound.Add( {
    name = "pkm_shot",
    channel = CHAN_WEAPON,
    volume = 0.9,
    level = SNDLVL_GUNFIRE,
    pitch = { 95, 105 },
    sound =  { "iw8_pkm/fire/fire1.ogg", "iw8_pkm/fire/fire2.ogg", "iw8_pkm/fire/fire3.ogg" }
} )
--TFA.AddFireSound("pkm_supp", path .. "fire_suppressor.wav" , false, ")" )

-- MW19 PKM Foley Sound
local path = "iw8_pkm/foley/"

TFA.AddWeaponSound("weap_lm_pkilo.AdsUp", path .. "wfoly_lm_pkilo_ads_up.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.AdsDown", path .. "wfoly_lm_pkilo_ads_down.wav", CHAN_USER_BASE)

TFA.AddWeaponSound("weap_lm_pkilo.FirstRaiseMovement", path .. "wpn_iw8_pkm_first_raise_mvmnt.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.FirstRaiseMovement2", path .. "wpn_iw8_pkm_first_raise_mvmnt2.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.FirstRaiseStart", path .. "wpn_iw8_pkm_first_raise_start.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.FirstRaiseCharge", path .. "wpn_iw8_pkm_first_raise_charge.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.FirstRaiseEnd", path .. "wfoly_plr_lm_pkilo_raise_first_end.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Start", path .. "wpn_iw8_pkm_start.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.End", path .. "wpn_iw8_pkm_end.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Drop", path .. "wfoly_plr_lm_pkilo_drop.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.RaiseUp", path .. "wfoly_plr_lm_pkilo_raise.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Inspect1", path .. "wpn_iw8_pkm_inspect_part1.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Inspect2", path .. "wpn_iw8_pkm_inspect_part2.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Inspect3", path .. "wpn_iw8_pkm_inspect_part3.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Charge1", path .. "wpn_iw8_pkm_charge1.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Charge2", path .. "wpn_iw8_pkm_charge2.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Open", path .. "wpn_iw8_pkm_open.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.MagOff", path .. "wpn_iw8_pkm_mag_off.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.MagOn1", path .. "wpn_iw8_pkm_mag_on1.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.MagOn2", path .. "wpn_iw8_pkm_mag_on2.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.PlaceBelt", path .. "wpn_iw8_pkm_place_belt.wav", CHAN_USER_BASE)
TFA.AddWeaponSound("weap_lm_pkilo.Close", path .. "wpn_iw8_pkm_close.wav", CHAN_USER_BASE)


