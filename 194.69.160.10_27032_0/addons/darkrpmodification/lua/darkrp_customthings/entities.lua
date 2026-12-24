-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/entities.lua

-----------------------------------------------------
--[[---------------------------------------------------------------------------
DarkRP custom entities
---------------------------------------------------------------------------

This file contains your custom entities.
This file should also contain entities from DarkRP that you edited.

Note: If you want to edit a default DarkRP entity, first disable it in darkrp_config/disabled_defaults.lua
	Once you've done that, copy and paste the entity to this file and edit it.

The default entities can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua#L111

For examples and explanation please visit this wiki page:
http://wiki.darkrp.com/index.php/DarkRP:CustomEntityFields

Add entities under the following line:
---------------------------------------------------------------------------]]


local earplugBuyers = {TEAM_RECRUEIT, TEAM_FIM, TEAM_SGTFIM, TEAM_LTNFIM, TEAM_CHEFMTF, TEAM_ASSISTANT, TEAM_SUPERVISEUR}
for teamId, job in pairs(RPExtraTeams) do
	if job.category == "Scientifique" and (job.command or ""):match("^sci_%a+_0[1-9]$") then
		earplugBuyers[#earplugBuyers + 1] = teamId
	end
end

DarkRP.createEntity("Bouchons d'oreilles", {
	ent = "scp_513_earplugs",
	model = "models/props_lab/box01a.mdl",
	price = 30,
	max = 1,
	cmd = "buy_scp513_earplugs",
	allowed = earplugBuyers,
	category = "Other"
})

local extinguisherBuyers = {TEAM_TECH, TEAM_TECHS}
for teamId, job in pairs(RPExtraTeams) do
	if job.category == "Sécurité" or (job.category == "Scientifique" and teamId ~= TEAM_SCP073) then
		extinguisherBuyers[#extinguisherBuyers + 1] = teamId
	end
end

DarkRP.createEntity("Extincteur", {
	ent = "weapon_extinguisher",
	model = "models/weapons/w_fire_extinguisher.mdl",
	price = 30,
	max = 1,
	cmd = "buy_extinguisher",
	allowed = extinguisherBuyers,
	category = "Other",
	customCheck = function() return weapons.GetStored("weapon_extinguisher") ~= nil end
})

-- Materiel Zero's MasterChef (categorie Cuisine declaree par l'addon).
DarkRP.createEntity("Livre de cuisine", {
	ent = "zmc_cookbook",
	model = "models/zerochain/props_kitchen/zmc_cookbook.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_cookbook",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Frigo", {
	ent = "zmc_fridge",
	model = "models/zerochain/props_kitchen/zmc_fridge.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_fridge",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Poubelle", {
	ent = "zmc_garbagepin",
	model = "models/zerochain/props_kitchen/zmc_garbagebin.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_garbagepin",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Mixeur", {
	ent = "zmc_mixer",
	model = "models/zerochain/props_kitchen/zmc_mixer.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_mixer",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Plan de travail", {
	ent = "zmc_worktable",
	model = "models/zerochain/props_kitchen/zmc_worktable.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_worktable",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Marmite", {
	ent = "zmc_boilpot",
	model = "models/zerochain/props_kitchen/zmc_boilpot.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_boilpot",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Grill", {
	ent = "zmc_grill",
	model = "models/zerochain/props_kitchen/zmc_heater.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_grill",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Four", {
	ent = "zmc_oven",
	model = "models/zerochain/props_kitchen/zmc_heater.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_oven",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Pot à soupe", {
	ent = "zmc_souppot",
	model = "models/zerochain/props_kitchen/zmc_souppot.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_souppot",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Poêle", {
	ent = "zmc_wok",
	model = "models/zerochain/props_kitchen/zmc_wok.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_wok",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Évier", {
	ent = "zmc_dishtable",
	model = "models/zerochain/props_kitchen/zmc_dishtable.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_dishtable",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Table de commandes", {
	ent = "zmc_ordertable",
	model = "models/zerochain/props_kitchen/zmc_ordertable.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_ordertable",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Table client", {
	ent = "zmc_customertable",
	model = "models/zerochain/props_kitchen/zmc_table.mdl",
	price = 0,
	max = 2,
	cmd = "buyzmc_customertable",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

DarkRP.createEntity("Table de lavage", {
	ent = "zmc_washtable",
	model = "models/zerochain/props_kitchen/zmc_washtable.mdl",
	price = 0,
	max = 1,
	cmd = "buyzmc_washtable",
	allowTools = true,
	allowed = {TEAM_CUISINIER},
	category = "Cuisine"
})

-- Spawn a weapon as a DarkRP pickup for the job-only entity catalogue.
-- @param weaponClass string Weapon class to spawn
-- @param fallbackModel string Model used when the weapon has no WorldModel
-- @return function DarkRP entity spawn callback
local function weaponPickupSpawn(weaponClass, fallbackModel)
	return function(ply, trace)
		local weaponInfo = weapons.Get(weaponClass) or {}
		local weapon = ents.Create("spawned_weapon")
		if not IsValid(weapon) then error("Unable to create spawned_weapon") end

		local model = weaponInfo.WorldModel
		if not isstring(model) or model == "" then model = fallbackModel end
		---@diagnostic disable-next-line: undefined-method
		weapon:SetWeaponClass(weaponClass)
		weapon:SetModel(model)
		weapon:SetPos(trace.HitPos)
		weapon.ammoadd = weaponInfo.Primary and weaponInfo.Primary.DefaultClip or 0
		weapon.clip1 = weaponInfo.Primary and weaponInfo.Primary.ClipSize or 0
		weapon.clip2 = weaponInfo.Secondary and weaponInfo.Secondary.DefaultClip or nil
		weapon.nodupe = true
		weapon:Spawn()
		DarkRP.placeEntity(weapon, trace, ply)
		return weapon
	end
end

local collarBuyers = {}
for teamId, job in pairs(RPExtraTeams) do
	if job.category == "Sécurité" then
		collarBuyers[#collarBuyers + 1] = teamId
	end
end

local collarModel = "models/collier049/w_detonateur.mdl"
DarkRP.createEntity("Kit de confinement SCP-049", {
	ent = "spawned_weapon",
	model = collarModel,
	price = 30,
	max = 1,
	cmd = "buy_collier049",
	allowed = collarBuyers,
	category = "Other",
	spawn = weaponPickupSpawn("weapon_collier049", collarModel)
})

local bagModel = "models/props_junk/MetalBucket01a.mdl"
DarkRP.createEntity("Sac de confinement SCP-096", {
	ent = "spawned_weapon",
	model = bagModel,
	price = 30,
	max = 1,
	cmd = "buy_scp096_bag",
	allowed = {TEAM_FIM},
	category = "Other",
	customCheck = function() return weapons.GetStored("ctx_096_bag") ~= nil end,
	spawn = weaponPickupSpawn("ctx_096_bag", bagModel)
})

local contrebandierWeapons = {
	{"CR 200DS", "arc9_eft_cr200ds", 5, "buy_cr200ds", "models/weapons/w_pistol.mdl"},
	{"M1911", "arc9_eft_m1911", 8, "buy_m1911", "models/weapons/w_pistol.mdl"},
	{"PM", "arc9_eft_pm", 6, "buy_pm_eft", "models/weapons/w_pistol.mdl"},
	{"TT", "arc9_eft_tt33", 6, "buy_tt33", "models/weapons/w_pistol.mdl"},
	{"MP9-N", "arc9_eft_mp9n", 20, "buy_mp9n", "models/weapons/w_smg1.mdl"},
	{"Mosin Sniper", "arc9_eft_mosin_sniper", 30, "buy_mosin_sniper", "models/weapons/w_snip_awp.mdl"},
	{"VPO 215", "arc9_eft_vpo215", 30, "buy_vpo215", "models/weapons/w_snip_awp.mdl"},
	{"SVT 40", "arc9_eft_svt", 40, "buy_svt40", "models/weapons/w_rif_ak47.mdl"},
	{"AVT-40", "arc9_eft_avt", 50, "buy_avt40", "models/weapons/w_rif_ak47.mdl"},
	{"VPO 209", "arc9_eft_vpo209", 60, "buy_vpo209", "models/weapons/w_rif_ak47.mdl"},
	{"PKM", "arc9_eft_pkm", 200, "buy_pkm", "models/weapons/w_mach_m249para.mdl"},
	{"Carte niveau 1", "weapon_scpkc_lvl1", 30, "buy_keycard_lvl1", "models/vinrax/props/keycard.mdl"}
}

for _, item in ipairs(contrebandierWeapons) do
	DarkRP.createEntity(item[1], {
		ent = "spawned_weapon",
		model = item[5],
		price = item[3],
		max = 1,
		cmd = item[4],
		allowed = {TEAM_CLASSEDC},
		category = "Other",
		spawn = weaponPickupSpawn(item[2], item[5])
	})
end

