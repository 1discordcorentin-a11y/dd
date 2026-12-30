-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/002_pvp-changes/weapon_medkit-boost_sh.lua
local function init()
	local weapon_medkit = weapons.GetStored("weapon_medkit") --[[@as SWEP]]

	weapon_medkit.HealAmount = 100
	weapon_medkit.AmmoRegenAmount = 10
end

if GAMEMODE then
	init()
else
	hook.Add("Initialize", "RU_Experiment004_WeaponMedkitBoost", init)
end

