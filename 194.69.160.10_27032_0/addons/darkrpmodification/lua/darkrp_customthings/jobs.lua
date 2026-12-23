-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/jobs.lua
--[[---------------------------------------------------------------------------
	DarkRP Custom Jobs — LockDown
---------------------------------------------------------------------------]]
-- Ordre des jobs conservé (IDs DarkRP). Format unifié pour la lisibilité.
-- Inventaire ARC9 : arc9Limits = {primary = 2, secondary = 1} dans un job.
-- Toute capacité omise vaut 1. Une capacité de 0 interdit la catégorie.
-- Les métiers spécialisés autorisent deux armes principales ARC9.

-- DarkRP charge jobs.lua AVANT categories.lua ; on force les catégories ici
-- pour qu'elles existent avant le merge (évite "category does not exist").
include("darkrp_customthings/categories.lua")

function returnSalary()
	return GM.Config.specialsalary
end


--[[---------------------------------------------------------------------------
	Opérations
---------------------------------------------------------------------------]]

TEAM_CLASSED = DarkRP.createJob("Classe-D", {
	color = Color(226, 154, 12, 255),
	model = {
		"models/arty/scp5k/faction/d-class/regular/grunt - arc9_pm.mdl",

	},
	description = [[Vous êtes un ancien prisonnier, devenu cobaye]],
	weapons = {
		--"poings",
		"surrender_animation_swep",
		"middlefinger_animation_swep",
		--"provocation",
	},
	command = "classed",
	max = 0,
	salary = 1,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	category = "Opérations",
	sortOrder = 1,
	skins = { 0 },
	bodygroups = {

	},
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_CLASSEDC = DarkRP.createJob("Classe-D Contrebandier", {
	color = Color(226, 154, 12, 255),
	model = {
		"models/arty/scp5k/faction/d-class/regular/grunt - arc9_pm.mdl",
	},
	description = [[Vous êtes un ancien prisonnier, devenu cobaye et vend des armes...]],
	weapons = {
		--"poings",
		"surrender_animation_swep",
		"middlefinger_animation_swep",
		--"provocation",
	},
	command = "classedc",
	max = 3,
	salary = 1,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 8,
	category = "Opérations",
	sortOrder = 2,
	skins = { 0 },
	bodygroups = {

	},
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Scientifique"):GetInt() >= 55 then return false else return true end end,
	CustomCheckFailMsg = "Agressivité des classes D réduite par le budget !",
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_CLASSED2108 = DarkRP.createJob("Classe-D 2108", {
	color = Color(226, 154, 12, 255),
	model = {
		"models/arty/scp5k/faction/d-class/regular/grunt - arc9_pm.mdl",
	},
	description = [[Vous avez un status spécial au sein de la fondation]],
	weapons = {
		"surrender_animation_swep",
	},
	command = "classed2108",
	max = 1,
	salary = 1,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 5,
	category = "Opérations",
	sortOrder = 1,
	skins = { 2 },
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
		ply:setRPName("D-2108")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_CONCIERGE = DarkRP.createJob("Concierge", {
	color = Color(144, 142, 13, 255),
	hazmat = true,
	model = {
		"models/player/kerry/janitor_1.mdl",
		"models/player/kerry/janitor_2.mdl",
		"models/player/kerry/janitor_3.mdl",
		"models/player/kerry/janitor_4.mdl",
		"models/player/kerry/janitor_5.mdl",
		"models/player/kerry/janitor_6.mdl",
		"models/player/kerry/janitor_7.mdl",
	},
	description = [[Vous êtes un concierge... n'essayez pas d'en savoir trop]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl0",
		"weapon_new_tool_mop",
	},
	command = "concierge",
	max = 2,
	salary = 2,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 2,
	category = "Opérations",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Entretien"):GetInt() < 5 then return false else return true end end,
	CustomCheckFailMsg = "Le budget attribué à ce pôle n'est pas suffisant !",
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_AVOCAT = DarkRP.createJob("Avocat", {
	color = Color(144, 142, 13, 255),
	model = {
		"models/player/suits/male_01_closed_tie.mdl",
		"models/player/suits/male_02_closed_tie.mdl",
		"models/player/suits/male_03_closed_tie.mdl",
		"models/player/suits/male_04_closed_tie.mdl",
		"models/player/suits/male_05_closed_tie.mdl",
		"models/player/suits/male_06_closed_tie.mdl",
		"models/player/suits/male_07_closed_tie.mdl",
		"models/player/suits/male_08_closed_tie.mdl",
		"models/player/suits/male_09_closed_tie.mdl",
	},
	description = [[Vous êtes un avocat, en charge de défendre devant SCP-2476LD]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl0",
	},
	command = "avocat",
	max = 1,
	salary = 2,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 16,
	category = "Opérations",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Administration"):GetInt() < 10 then return false else return true end end,
	CustomCheckFailMsg = "Le budget attribué à ce pôle n'est pas suffisant !",
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_UDD = DarkRP.createJob("Unité de Désinfection", {
	color = Color(176, 204, 9, 255),
	hazmat = true,
	model = {
		"models/arachnit/wolfenstein2/nazis/nazi_elite_atom_soldier_player.mdl",
	},
	description = [[Vous êtes une unité de désinfection... Vous occupez de brûler les zones contaminées.]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl3",
		"sfw_phoenix",
		"weapon_sanic_m2_flamethrower",
	},
	command = "ud",
	max = 2,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 15,
	category = "Opérations",
	sortOrder = 100,
	bodygroups = {
		["Helmet"] = { 7 },
		["Head"] = { 0 },
		["Mask"] = { 1 },
		["Backpack"] = { 0 },
		["Breathing tube"] = {0},
		["Geiger"] = { 1 },
		["Front piece"] = {1},
		["Shoulder pads"] = {1},
		["Torso armor"] = {2},
		["Neck armor"] = {2},
		["Arm armor"] = {0, 1},
		["Leg armor"] = {0, 1},
		["Pouches"] = { 0 },
	},
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Entretien"):GetInt() < 10 then return false else return true end end,
	CustomCheckFailMsg = "Le budget attribué à ce pôle n'est pas suffisant !",
	PlayerLoadout = function(ply) ply:SetArmor(50) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_INFIRMIER = DarkRP.createJob("Docteur", {
	color = Color(158, 149, 149, 255),
	hazmat = true,
	model = {
		"models/ghosts_fedscientist22.mdl",
	},
	description = [[Vous êtes un Docteur..]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl1",
		"sg_adrenaline3",
		"defibrillator_advanced",
		"med_kit_advanced",
	},
	command = "infirmier",
	max = 3,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 5,
	category = "Opérations",
	sortOrder = 100,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_PSY = DarkRP.createJob("Psychologue", {
	color = Color(158, 149, 149, 255),
	model = {
		"models/player/valley/dawkins.mdl",
	},
	description = [[Vous êtes un Psychologue..]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl1",
	},
	command = "psy",
	max = 1,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 15,
	category = "Opérations",
	sortOrder = 100,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_TECH = DarkRP.createJob("Technicien", {
	color = Color(144, 142, 13, 255),
	hazmat = true,
	model = {
		"models/ghosts_fedoilworkers22.mdl",
	},
	description = [[Vous êtes un technicien... vous réparez les modules pressurisés du site.]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl2",
		"outil_tech",
		"sfw_ember",
		"weapon_crowbar",
		"weapon_new_tool_screwdriver",
		"weapon_new_tool_power_screwdriver",
		"weapon_new_tool_drill",
		"weapon_new_tool_impact_wrench",
		"weapon_new_tool_angle_grinder",
		"weapon_new_tool_welder",
		"weapon_new_tool_soldering_iron",
		"weapon_new_tool_lubricant",
		"weapon_new_tool_glue_gun",
		"cityworker_pliers",
		"cityworker_shovel",
		"cityworker_wrench",
	},
	command = "tech",
	max = 3,
	salary = 2,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 7,
	category = "Opérations",
	sortOrder = 2,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_CUISINIER = DarkRP.createJob("Cuisinier", {
	color = Color(144, 142, 13, 255),
	model = {
		"models/fearless/chef1.mdl",
	},
	description = [[Vous êtes un cuisinier...]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl0",
		"weapon_knife_cookingmod",
		"arc9_cod2019_tac_knife03_v0",
	},
	command = "cuisinier",
	max = 2,
	salary = 2,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 4,
	category = "Opérations",
	sortOrder = 3,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
		ply:ChatPrint("Vous pouvez prendre vos aliments dans le menu spawn, Entitée > Cooking Mod")
		ply:ChatPrint("Vous pouvez prendre vos aliments dans le menu spawn, Entitée > Cooking Mod")
		ply:ChatPrint("Vous pouvez prendre vos aliments dans le menu spawn, Entitée > Cooking Mod")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
	cook = true,
})

TEAM_INSU = DarkRP.createJob("Groupe D'intérêt", {
	arc9Limits = {primary = 2},
	color = Color(90, 104, 33, 255),
	model = {
		"models/lockdown_eit.mdl",

	},
	description = [[Vous voulez infiltrer et détruire la SCP Fondation]],
	weapons = {
		"weapon_scpradio",
		"weapon_scpradio_jammer",
		"swep_drone_controller",
		"weapon_melee",
		"arc9_eft_ak101",
		"arc9_eft_pp1901",
		"weapon_fists",
		"salute_swep",
		"weapon_suicide_glock_cof",
		"weapon_scpkc_hacker"
	},
	command = "insurection",
	max = 3,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = true,
	level = 35,
	category = "Externe",
	sortOrder = 100,
	candemote = false,
	customCheck = function(ply)
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("administrateur") or
				v:IsUserGroup("senior") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
	end,
	CustomCheckFailMsg = "Il n'y a pas de Staff !",
	PlayerLoadout = function(ply) ply:SetArmor(255) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.1)
		ply:SetMaxHealth(200)
		ply:SetHealth(250)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_TECHS = DarkRP.createJob("Technicien Supérieur", {
	color = Color(231, 164, 60, 255),
	hazmat = true,
	model = {
		"models/player/n7legion/deadspace/legionary_soldier.mdl",
		"models/player/n7legion/deadspace/legionary_soldier_elite.mdl"

	},
	description = [[Vous êtes un technicien d'accréditation supérieure, vous atteignez les zones les plus restreintes. Vous devez aider et accompagner les techniciens dans les zones restreintes]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl3",
		"blowtorch",
		"weapon_new_tool_screwdriver",
		"weapon_new_tool_power_screwdriver",
		"weapon_new_tool_drill",
		"weapon_new_tool_impact_wrench",
		"weapon_new_tool_angle_grinder",
		"weapon_new_tool_welder",
		"weapon_new_tool_soldering_iron",
		"weapon_new_tool_lubricant",
		"weapon_new_tool_glue_gun",
		"cityworker_pliers",
		"cityworker_shovel",
		"cityworker_wrench",
	},
	command = "techs",
	max = 2,
	salary = 6,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 15,
	category = "Opérations",
	sortOrder = 3,
	bodygroups = {
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(70) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_LOGISTIQUE = DarkRP.createJob("Directeur Logistique", {
	hazmat = true,
	color = Color(200, 231, 60, 255),
	model = {
		"models/player/griffbo/gordoncole.mdl",
	},
	description = [[Vous gérez tout le pôle logistique/entretien.]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl5",
	},
	command = "logistique",
	max = 1,
	salary = 7,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 26,
	category = "Opérations",
	sortOrder = 3,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_LOUP = DarkRP.createJob("Loup", {
	color = Color(90, 180, 50, 255),
	model = {
		"models/novux/023/novux_scp-023.mdl",
	},
	--modelScale = 2,
	description = [[Vous représentez la nature ou des sujets de test..]],
	weapons = {
		"weapon_pet",
	},
	command = "loup",
	max = 4,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 3,
	category = "Externe",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		--timer.Simple(0.1, function() ply:SetModelScale(2, 1) end)
		ply:SetMaxHealth(300)
		ply:SetHealth(300)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	SÉCURITÉ
---------------------------------------------------------------------------]]

TEAM_RECRUE = DarkRP.createJob("Surveillant Stagiaire", {
	color = Color(21, 201, 224, 255),
	model = {
		"models/mao_long/biolabsecurity_1.mdl",
	},
	description = [[Vous êtes une recrue Garde, maintenez l'ordre au box]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl1",
		"weapon_fists",
		"salute_swep",
	},
	command = "recruegarde",
	max = 4,
	salary = 2,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 6,
	category = "Sécurité",
	sortOrder = 3,
	bodygroups = {
		["HeadGear"] = { 0, 20 },
		["Shades"] = { 2 },
		["Headset"] = { 0 },
		["Gasmask"] = { 1 },
		["Gear"] = { 0, 3 },
		["Top"] = { 0 },
		["Pants"] = { 0, 1 },
		["Gloves"] = { 0, 1 },
		["Pouches"] = { 0, 1 },
		["FrontPouch"] = { 0, 1 },
		["ID"] = { 0 },
		["Watch"] = { 0, 1 },
		["Holster"] = { 1, 2 },
		["Kneepads"] = { 0 },
		["ElbowPads"] = { 0 },
		["LowerBody"] = { 0 },
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(15+GetConVar("Budget_Securite"):GetInt()) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_Garde = DarkRP.createJob("Garde", {
	color = Color(51, 108, 219, 255),
	model = {
		"models/mao_long/biolabsecurity_5.mdl",
	},
	description = [[Vous êtes un Garde, maintenez l'ordre]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_usp",
		"arc9_eft_fn_p90",
		"weapon_fists",
		"weapon_scpkc_lvl3",
	},
	command = "Garde",
	max = 10,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 10,
	category = "Sécurité",
	sortOrder = 4,
	bodygroups = {
		["HeadGear"] = { 0, 1, 2, 3, 4 },
		["Shades"] = { 0, 2 },
		["Gasmask"] = { 0, 1 },
		["Gear"] = { 9, 11 },
		["Pants"] = { 0, 1 },
		["Gloves"] = { 0, 1 },
		["Pouches"] = { 0, 1 },
		["FrontPouch"] = { 0, 1 },
		["ID"] = { 0 },
		["Watch"] = { 0, 1 },
		["Holster"] = { 0, 1, 2 },
		["Kneepads"] = { 0, 1 },
		["ElbowPads"] = { 0, 1 },
		["LowerBody"] = { 0, 1 },
	},
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(25+GetConVar("Budget_Securite"):GetInt()) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_GardeC = DarkRP.createJob("Garde Corrompu", {
	color = Color(51, 108, 219, 255),
	model = {
		"models/mao_long/biolabsecurity_5.mdl",
	},
	description = [[Vous voulez garder votre place, mais vous ne dites pas non à de l'argent]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_usp",
		"arc9_eft_fn_p90",
		"weapon_fists",
		"weapon_scpkc_lvl3",
	},
	command = "GardeC",
	max = 1,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 15,
	category = "Sécurité",
	sortOrder = 4,
	bodygroups = {
		["HeadGear"] = { 0, 1, 2, 3, 4 },
		["Shades"] = { 0, 2 },
		["Gasmask"] = { 0, 1 },
		["Gear"] = { 9, 11 },
		["Pants"] = { 0, 1 },
		["Gloves"] = { 0, 1 },
		["Pouches"] = { 0, 1 },
		["FrontPouch"] = { 0, 1 },
		["ID"] = { 0 },
		["Watch"] = { 0, 1 },
		["Holster"] = { 0, 1, 2 },
		["Kneepads"] = { 0, 1 },
		["ElbowPads"] = { 0, 1 },
		["LowerBody"] = { 0, 1 },
	},
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(25+GetConVar("Budget_Securite"):GetInt()) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_AGENTAE = DarkRP.createJob("Anti-Emeute", {
	arc9Limits = {primary = 2},
	color = Color(51, 108, 219, 255),
	model = {
		"models/mao_long/biolabsecurity_5.mdl",
	},
	description = [[ Vous empêcher les rebéllion et émeute de Classe D...]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_cr50ds",
		"weapon_policeshield",
		"arc9_eft_m870",
		"weapon_fists",
		"weapon_scpkc_lvl3",
		"arc9_eft_zarya",
		"arc9_eft_mp9",
	},
	command = "ae",
	max = 2,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 26,
	category = "Sécurité",
	sortOrder = 40,
	bodygroups = {
		["HeadGear"] = { 17, 18 },
		["Shades"] = { 0 },
		["Gasmask"] = { 1 },
		["Gear"] = { 12 },
		["Pants"] = { 1 },
		["Gloves"] = { 0, 1 },
		["Pouches"] = { 1 },
		["FrontPouch"] = { 1 },
		["ID"] = { 1 },
		["Watch"] = { 1 },
		["Holster"] = { 2 },
		["Kneepads"] = { 3, 4 },
		["ElbowPads"] = { 3 },
		["LowerBody"] = { 0 },
	},
	ammo = {
		["smg"] = 120,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Securite"):GetInt() < 25 then return false else return true end end,
	CustomCheckFailMsg = "Le budget attribué à ce pôle n'est pas suffisant !",
	PlayerLoadout = function(ply) ply:SetArmor(90+GetConVar("Budget_Securite"):GetInt()) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SYNTH = DarkRP.createJob("Garde Robotique", {
	arc9Limits = {primary = 2},
	color = Color(39, 55, 70, 255),
	model = {
		"models/sire/workingjoe.mdl",
	},
	description = [[Vous assistez, malgré vos protocoles ultra évolués vous restez sous les ordres humains.]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_mp5",
		"arc9_eft_m60e4",
		"weapon_cuff_shackles",
		"weapon_scpkc_lvl3",
		"weapon_fists",
		"nvg_ld",
	},
	command = "synth",
	max = 2,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 20,
	category = "Sécurité",
	sortOrder = 60,
	ammo = {
		["ar2"] = 120,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Entretien"):GetInt() < 15 then return false else return true end end,
	CustomCheckFailMsg = "Le budget attribué à ce pôle n'est pas suffisant !",
	PlayerLoadout = function(ply) ply:SetArmor(100+GetConVar("Budget_Securite"):GetInt()) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 0.8, GAMEMODE.Config.runspeed * 0.8)
		ply:SetMaxHealth(250)
		ply:SetHealth(250)
		ply:SetSkin(2)
		ply:SetBloodColor(3)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_CHEFGarde = DarkRP.createJob("Commandant Pénitentiaire", {
	color = Color(51, 108, 219, 255),
	model = {
		"models/mao_long/biolabsecurity_1.mdl",
	},
	description = [[Vous êtes un Garde, maintenez l'ordre]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_m9a3",
		"arc9_eft_g36",
		"weapon_fists",
		"weapon_scpkc_lvl4",
	},
	command = "ChefGarde",
	max = 1,
	salary = 4,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 20,
	category = "Sécurité",
	sortOrder = 4,
	bodygroups = {
		["HeadGear"] = { 0, 15, 20 },
		["Shades"] = { 2 },
		["Headset"] = { 0, 1 },
		["Gasmask"] = { 0, 1 },
		["Gear"] = { 7, 20 },
		["Top"] = { 1 },
		["Pants"] = { 0, 1 },
		["Gloves"] = { 0, 1 },
		["Pouches"] = { 0, 1 },
		["FrontPouch"] = { 0, 1 },
		["ID"] = { 0 },
		["Watch"] = { 0, 1 },
		["Holster"] = { 0, 1, 2 },
		["Kneepads"] = { 0 },
		["ElbowPads"] = { 0 },
		["LowerBody"] = { 0, 1 },
	},
	ammo = {
		["ar2"] = 120,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(25+GetConVar("Budget_Securite"):GetInt()) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	ADMINISTRATIF
---------------------------------------------------------------------------]]

TEAM_GE = DarkRP.createJob("Garde D'Elite", {
	arc9Limits = {primary = 2},
	color = Color(5, 2, 100, 255),
	model = {
		"models/mao_long/biolabsecurity_5.mdl",
	},
	description = [[Vous vous occupez de la sécurité du personnel de classe B ou plus. Vous êtes incorruptible]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_armement",
		"weapon_scpradio",
		"weapon_fists",
		"arc9_eft_glock17",
		"arc9_eft_mcx",
		"weapon_riotshield",
		"weapon_scpkc_lvl4",
		"arc9_eft_sa58",
	},
	command = "ge",
	max = 2,
	salary = 7,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	level = 28,
	category = "Administratif",
	sortOrder = 100,
	bodygroups = {
		["HeadGear"] = { 7, 8 },
		["Shades"] = { 0 },
		["Gasmask"] = { 1 },
		["Gear"] = { 15, 17, 18 },
		["Pants"] = { 0, 1 },
		["Gloves"] = { 0, 1 },
		["Pouches"] = { 0, 1 },
		["FrontPouch"] = { 1 },
		["ID"] = { 1 },
		["Watch"] = { 0, 1 },
		["Holster"] = { 0, 1, 2 },
		["Kneepads"] = { 5 },
		["ElbowPads"] = { 2 },
		["LowerBody"] = { 0, 1 },
	},
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Securite"):GetInt() < 30 then return false else return true end end,
	CustomCheckFailMsg = "Le budget attribué à ce pôle n'est pas suffisant !",
	PlayerLoadout = function(ply) ply:SetArmor(255) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(350)
		ply:SetHealth(350)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	SÉCURITÉ
---------------------------------------------------------------------------]]

TEAM_PARA = DarkRP.createJob("Paramédic", {
	color = Color(31, 197, 141, 255),
	model = {
		"models/payday2/units/medic_player.mdl",
	},
	hazmat = true,
	description = [[Vous êtes un médecin de combat, vous êtes sous la direction du CMD mais votre but est de soigner le personnel en milieu hostile.]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_fn57",
		"arc9_eft_adar15",
		"weapon_scpkc_lvl3",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
		"sg_adrenaline3",
		"defibrillator_advanced",
		"med_kit_advanced",
	},
	command = "para",
	max = 1,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 5,
	category = "Sécurité",
	sortOrder = 53,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_DRONE = DarkRP.createJob("Opérateur Drone", {
	color = Color(127, 140, 144, 255),
	model = {
		"models/blacklist/merc1.mdl",
	},
	description = [[Vous appuyez les différents pôles avec vos drones.]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"swep_drone_controller",
		"weapon_scpradio",
		"arc9_eft_glock17",
		"weapon_scpkc_lvl3",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
	},
	command = "drone",
	max = 1,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 6,
	category = "Sécurité",
	sortOrder = 53,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_RECRUEIT = DarkRP.createJob("Recrue IT", {
	color = Color(21, 13, 144, 255),
	model = {
		"models/lockdown_it.mdl",
	},
	hazmat = true,
	description = [[ Vous apprenez et tentez de monter en grade]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_usp",
		"weapon_scpkc_lvl3",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
	},
	command = "ut",
	max = 3,
	salary = 3,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 17,
	category = "Sécurité",
	sortOrder = 51,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		ply:SetPlayerColor( Vector( 138, 138, 138 ) )
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_FIM = DarkRP.createJob("Agent d'Intervention Tactique", {
	color = Color(21, 13, 144, 255),
	model = {
		"models/lockdown_it.mdl",
	},
	hazmat = true,
	description = [[Vous assurez la sécurité du site et escortez les spécialistes lors de déconfinement et mettez en sécurité le reste du personnel. Tenue Hazmat sous ordre du CMD uniquement.]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_fn57",
		"arc9_eft_m4a1",
		"weapon_scpkc_lvl3",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
	},
	command = "mtf",
	max = 4,
	salary = 4,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 18,
	category = "Sécurité",
	sortOrder = 50,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SGTFIM = DarkRP.createJob("Sergent IT", {
	arc9Limits = {primary = 2},
	color = Color(21, 13, 144, 255),
	model = {
		"models/lockdown_sgt.mdl",
	},
	hazmat = true,
	description = [[Vous assurez la sécurité du site et escortez les spécialistes lors de déconfinement et mettez en sécurité le reste du personnel. Hazmat sous ordre du CMD]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_fn57",
		"arc9_eft_m4a1",
		"weapon_scpkc_lvl3",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
	},
	command = "sgtmtf",
	max = 1,
	salary = 4,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 20,
	category = "Sécurité",
	sortOrder = 53,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_LTNFIM = DarkRP.createJob("Lieutenant IT", {
	arc9Limits = {primary = 2},
	color = Color(21, 13, 144, 255),
	model = {
		"models/lockdown_ltn.mdl",
	},
	hazmat = true,
	description = [[Vous assurez la sécurité du site et escortez les spécialistes lors de déconfinement et mettez en sécurité le reste du personnel. Hazmat sous ordre du CMD]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_fn57",
		"arc9_eft_aug",
		"weapon_scpkc_lvl4",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
	},
	command = "ltnmtf",
	max = 1,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 24,
	category = "Sécurité",
	sortOrder = 54,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_CHEFMTF = DarkRP.createJob("Commandant IT", {
	arc9Limits = {primary = 2},
	color = Color(15, 5, 130, 255),
	model = {
		"models/lockdown_cmd.mdl",
	},
	hazmat = true,
	description = [[Vous assurez la sécurité du site et escortez les spécialistes lors de déconfinement et mettez en sécurité le reste du personnel]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_deagle_l6",
		"weapon_scpkc_lvl5",
		"midnights_gso_xm8",
		"weapon_melee",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
		"cross_arms_infront_swep",
	},
	command = "chefmtf",
	max = 1,
	salary = 6,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 25,
	category = "Sécurité",
	sortOrder = 55,
	bodygroups = {
		["Beret"] = { 0 },
	},
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(250)
		ply:SetHealth(250)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
	chief = true,
})

TEAM_CS = DarkRP.createJob("Directeur Sécurité", {
	color = Color(255, 87, 51, 255),
	model = {
		"models/player/nick/scp/head_of_security/hos.mdl",
	},
	description = [[Vous assurez la coordination des forces de sécurité, entre les gardes et les IT. Vous êtes impartial et représentez le pôle sécurité auprès de l'administrateur.]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_mp5",
		"weapon_scpkc_lvl5",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
		"cross_arms_infront_swep",
	},
	command = "cs",
	max = 1,
	salary = 6,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 27,
	category = "Sécurité",
	sortOrder = 55,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(250)
		ply:SetHealth(250)
		--ply:SetViewOffset(Vector(0,0,25))
		--ply:SetViewOffsetDucked(Vector(0,0,25))
		--ply:SetCurrentViewOffset(Vector(0,0,25))
	end,
	PlayerDeath = function(ply, weapon, killer) end,
	chief = true,
})

TEAM_NEGOCIATEUR = DarkRP.createJob("Négociateur", {
	color = Color(21, 13, 144, 255),
	model = {
		"models/dauge/bf3_gign.mdl",
	},
	description = [[Vous assurez la sécurité de tout le personnel lors de crises, et prises d'Otages visiblement fréquentes]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_melee",
		"weapon_scpradio",
		"weapon_scpkc_lvl4",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
	},
	command = "negociateur",
	max = 1,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 12,
	category = "Sécurité",
	sortOrder = 50,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_TALOS = DarkRP.createJob("TALOS", {
	arc9Limits = {primary = 2},
	color = Color(28, 40, 51, 255),
	model = {
		"models/highimpact.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes équipé d'un prototype d'exosquelette très performant nommé TALOS.]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"bigfist",
		"weapon_scpkc_lvl4",
		"arc9_eft_deagle_l6",
		"arc9_eft_vector9",
		"arc9_eft_spear",
		"nightvision",
		"v92_bms_torch",
		"weapon_stealthcamo",
	},
	command = "talos",
	max = 1,
	salary = 8,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = false,
	level = 1,
	category = "Sécurité",
	sortOrder = 60,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(255) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.2, GAMEMODE.Config.runspeed * 1.2)
		ply:SetJumpPower( 300 )
		ply:SetMaxHealth(400)
		ply:SetHealth(400)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_MASTO2 = DarkRP.createJob("Mastodonte I.T", {
	arc9Limits = {primary = 2},
	color = Color(28, 40, 51, 255),
	model = {
		"models/ghosts_fedjuggernaut_woodland2.mdl",
	},
	description = [[Vous êtes l'objet d'une expérimentation au sein du site]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_glock17",
		"midnights_gso_xm8",
		"weapon_scpkc_lvl4",
		"weapon_fists",
		"arc9_eft_rpk16",
		"salute_swep",
	},
	command = "masto2",
	max = 1,
	salary = 9,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	canTalkToGlobal = false,
	level = 1,
	category = "Sécurité",
	sortOrder = 60,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(455) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 0.8, GAMEMODE.Config.runspeed * 0.8)
		ply:SetMaxHealth(500)
		ply:SetHealth(550)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_RFIM = DarkRP.createJob("F.I.M", {
	arc9Limits = {primary = 2},
	hazmat = true,
	color = Color(28, 40, 51, 255),
	model = {
		"models/lockdown_fim.mdl",
	},
	description = [[Vous appuyez le site lors de déconfinement majeur]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_glock17",
		"midnights_gso_xm8",
		"weapon_scpkc_lvl4",
		"weapon_fists",
		"v92_bms_torch",
		"salute_swep",
		"weapon_076_boum",
	},
	command = "fim",
	max = 6,
	salary = 9,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	canTalkToGlobal = false,
	level = 31,
	category = "Sécurité",
	sortOrder = 60,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("administrateur") or
				v:IsUserGroup("senior") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
		]]--
		return true
	end,
	CustomCheckFailMsg = "Il n'y a pas de Staff !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_MASTO = DarkRP.createJob("Mastodonte F.I.M", {
	arc9Limits = {primary = 2},
	hazmat = true,
	color = Color(28, 40, 51, 255),
	model = {
		"models/ghosts_fedjuggernaut_woodland2.mdl",
	},
	description = [[Vous appuyez le site lors de déconfinement majeur]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_glock17",
		"midnights_gso_xm8",
		"weapon_scpkc_lvl4",
		"weapon_fists",
		"arc9_eft_rpk16",
		"salute_swep",
		"weapon_076_boum",
	},
	command = "masto",
	max = 1,
	salary = 9,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	canTalkToGlobal = false,
	level = 31,
	category = "Sécurité",
	sortOrder = 60,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(300)
		ply:SetHealth(350)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_PRETORIEN = DarkRP.createJob("Garde Prétorien", {
	arc9Limits = {primary = 2},
	color = Color(33, 47, 60, 255),
	model = {
		"models/azimuth/titanfall_2/bt/titanbt7274_player.mdl",
	},
	modelScale = 1.2,
	description = [[Vous êtes le prototype de défense personnel ultime de l'Administrateur, utilisé en dernier recours]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"arc9_eft_m60e6",
		"arc9_eft_pkp",
		"m9k_matador",
		"weapon_scpradio",
		"weapon_scpkc_lvl4",
		"bigfist",
	},
	command = "pretorien",
	max = 1,
	salary = 9,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	canTalkToGlobal = false,
	level = 10,
	category = "Sécurité",
	sortOrder = 60,
	ammo = {
		["ar2"] = 15000,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(255) end,
	PlayerSpawn = function(ply)
		timer.Simple(0.1, function() ply:SetModelScale(1.2, 1) end)
		ply:SetRunSpeed(160)
		ply:SetWalkSpeed(90)
		ply:SetCrouchedWalkSpeed( 0.3 )
		ply:SetBloodColor(3)
		ply:SetMaxHealth(5000)
		ply:SetHealth(5000)
		ply:Freeze(true)
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 72 ) )

		--timer.Simple(30, function()
		--ply:SetRenderMode(RENDERMODE_TRANSALPHA)
		--ply:SetColor( Color(0, 0, 0, 0))
		--end)
		ply:ChatPrint("Vous devez être activé pour pouvoir exterminer la menace")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	ADMINISTRATIF
---------------------------------------------------------------------------]]

TEAM_IA = DarkRP.createJob("IA du site", {
	color = Color(84, 153, 199, 255),
	model = {
		"models/player/scifi_bill.mdl",
		"models/player/scifi_zoey.mdl",
	},
	modelScale = 1,
	description = [[Le rôle le plus important... L'IA, vous contrôlez TOUT sous la supervision de l'O5]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_ld_site_ai",
		"weapon_ld_blackwall",
		"weapon_scpkc_lvl5",
		--"verrouillage",
	},
	command = "ia",
	max = 1,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 26,
	category = "Administratif",
	sortOrder = 100,
	skins = { 0, 1, 2, 3 },
	bodygroups = {
		["Led"] = { 0 },
		["Hair"] = { 0, 1 },
		["Apron"] = { 1 },
		["Clothes"] = { 0, 1 },
		["Hair & hat"] = {0},
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 200) + 0, 0, 0)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.9)
		ply:SetHealth(9999999)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SECRETAIRE = DarkRP.createJob("Secrétaire", {
	color = Color(69, 179, 157, 255),
	model = {
		"models/skullhound/citizens/female_01.mdl",
		"models/skullhound/citizens/female_02.mdl",
		"models/skullhound/citizens/female_03.mdl",
		"models/skullhound/citizens/female_04.mdl",
		"models/skullhound/citizens/female_05.mdl",
		"models/skullhound/citizens/female_06.mdl",
	},
	description = [[Vous aidez le pôle administratif]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl2",
	},
	command = "secretaire",
	max = 1,
	salary = 6,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	level = 10,
	category = "Administratif",
	sortOrder = 1,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 40,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_CONSEILLER = DarkRP.createJob("Haut Conseiller", {
	color = Color(69, 179, 157, 255),
	model = {
		"models/player/suits/male_01_open_tie.mdl",
		"models/player/suits/male_02_open_tie.mdl",
		"models/player/suits/male_03_open_tie.mdl",
		"models/player/suits/male_04_open_tie.mdl",
		"models/player/suits/male_05_open_tie.mdl",
		"models/player/suits/male_06_open_tie.mdl",
		"models/player/suits/male_07_open_tie.mdl",
		"models/player/suits/male_08_open_tie.mdl",
		"models/player/suits/male_09_open_tie.mdl",
	},
	description = [[Vous aidez l'administrateur du site et le remplacez en son absence]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl4",
	},
	command = "conseiller",
	max = 1,
	salary = 6,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	level = 20,
	category = "Administratif",
	sortOrder = 1,
	skins = { 0, 2, 4, 5, 7, 8, 9, 10, 14 },
	bodygroups = {
		["Ties"] = {
			0,
			1,
			2,
			3,
			4,
			5,
			6,
			7,
			8,
			9,
			10,
			11,
			12,
			13,
			14,
			15,
			16,
			17,
			18,
			19,
			20,
			21,
		},
	},
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 40,
	},
	candemote = false,
	customCheck = function(ply) if GetConVar("Budget_Administration"):GetInt() < 20 then return false else return true end end,
	CustomCheckFailMsg = "Le budget attribué à ce pôle n'est pas suffisant !",
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_ADMINISTRATEUR = DarkRP.createJob("Administrateur du site", {
	color = Color(69, 179, 157, 255),
	model = {
		"models/players/mj_tew2_admin.mdl",
	},
	description = [[Vous êtes administrateur du site. Tenue noire ou blanche interdite.]],
	weapons = {
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl5",
		"weapon_fists",
		"arc9_eft_rsh12",
		"weapon_keycard_tablet",
		"weapon_suicide_glock_cof",
		"weapon_scpkc_directeur",
	},
	command = "administrateur",
	max = 1,
	salary = 7,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	level = 28,
	category = "Administratif",
	sortOrder = 2,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 40,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
	chief = true,
})

TEAM_CE = DarkRP.createJob("Membre du Comité d'éthique", {
	color = Color(175, 122, 197, 255),
	model = {
		"models/player/dr_schwaiger.mdl",
	},
	description = [[Vous conseillez l'O5 sur ce qui n'est pas acceptable. Votre rôle est très important]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl3",
	},
	command = "ce",
	max = 1,
	salary = 9,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	canTalkToGlobal = false,
	level = 32,
	category = "Administratif",
	sortOrder = 3,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(50) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_COMPTABLE = DarkRP.createJob("Comptable", {
	color = Color(57, 121, 184, 255),
	model = {
		"models/models/konnie/bioshock/robert.mdl",
		"models/models/konnie/bioshock/rosalind.mdl",
	},
	description = [[Vous aidez l'Administrateur à augmenter le budget.. ou à le diminuer selon les risques]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"weapon_scpkc_lvl2",
		"weapon_keycard_tablet_civ",
	},
	command = "comptable",
	max = 1,
	salary = 7,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 18,
	category = "Administratif",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetMaxHealth(200)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	STAFF
---------------------------------------------------------------------------]]

TEAM_MENTOR = DarkRP.createJob("Mentor", {
	color = Color(255, 255, 255, 255),
	model = {
		"models/player/guard_pack/guard_01.mdl",
		"models/player/guard_pack/guard_02.mdl",
		"models/player/guard_pack/guard_03.mdl",
		"models/player/guard_pack/guard_04.mdl",
		"models/player/guard_pack/guard_05.mdl",
		"models/player/guard_pack/guard_06.mdl",
		"models/player/guard_pack/guard_07.mdl",
		"models/player/guard_pack/guard_08.mdl",
		"models/player/guard_pack/guard_09.mdl",
	},
	description = [[Vous êtes Mentor]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_omni",
		"weaponchecker",
	},
	command = "mentor",
	max = 0,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	category = "Staff",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply) return ply:IsUserGroup("Mentor") end,
	CustomCheckFailMsg = "Vous n'êtes pas mentor !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_MODOT = DarkRP.createJob("Modérateur Test", {
	color = Color(34, 153, 84, 255),
	model = {
		"models/player/scifi_male_02.mdl",
		"models/player/scifi_male_04.mdl",
		"models/player/scifi_male_05.mdl",
		"models/player/scifi_male_06.mdl",
		"models/player/scifi_male_07.mdl",
		"models/player/scifi_male_08.mdl",
		"models/player/scifi_male_09.mdl",
	},
	description = [[Vous êtes Modérateur Test]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_omni",
		"weaponchecker",
	},
	command = "modot",
	max = 0,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	category = "Staff",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply) return ply:IsUserGroup("Modérateur") end,
	CustomCheckFailMsg = "Vous n'êtes pas modérateur !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		ply:SetSkin(1)
		ply:SetBodygroup(1,0)
		ply:SetBodygroup(2,1)
		ply:SetBodygroup(3,0)
		ply:SetBodygroup(4,3)
		ply:SetBodygroup(5,1)
		ply:SetBodygroup(6,1)
		ply:SetBodygroup(7,0)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_MODO = DarkRP.createJob("Modérateur", {
	color = Color(34, 153, 84, 255),
	model = {
		"models/player/scifi_male_02.mdl",
		"models/player/scifi_male_04.mdl",
		"models/player/scifi_male_05.mdl",
		"models/player/scifi_male_06.mdl",
		"models/player/scifi_male_07.mdl",
		"models/player/scifi_male_08.mdl",
		"models/player/scifi_male_09.mdl",
	},
	description = [[Vous êtes Modérateur ]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_omni",
		"weaponchecker",
		"v92_bms_torch",
		"weapon_ld_site_ai",
	},
	command = "modo",
	max = 0,
	salary = 8,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	category = "Staff",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply) return ply:IsUserGroup("Modérateur") end,
	CustomCheckFailMsg = "Vous n'êtes pas modérateur !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		ply:SetSkin(1)
		ply:SetBodygroup(1,0)
		ply:SetBodygroup(2,1)
		ply:SetBodygroup(3,1)
		ply:SetBodygroup(4,3)
		ply:SetBodygroup(5,1)
		ply:SetBodygroup(6,1)
		ply:SetBodygroup(7,0)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_MODOS = DarkRP.createJob("Modérateur Senior", {
	color = Color(20, 90, 50, 255),
	model = {
		"models/player/scifi_male_02.mdl",
		"models/player/scifi_male_04.mdl",
		"models/player/scifi_male_05.mdl",
		"models/player/scifi_male_06.mdl",
		"models/player/scifi_male_07.mdl",
		"models/player/scifi_male_08.mdl",
		"models/player/scifi_male_09.mdl",
	},
	description = [[]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_omni",
	},
	command = "senior",
	max = 0,
	salary = 8,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	category = "Staff",
	sortOrder = 3,
	candemote = false,
	customCheck = function(ply) return ply:IsUserGroup("senior") end,
	CustomCheckFailMsg = "Vous n'êtes pas Senior !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.4, GAMEMODE.Config.runspeed * 1.5)
		ply:SetHealth(999999)
		ply:SetSkin(1)
		ply:SetBodygroup(1,0)
		ply:SetBodygroup(2,1)
		ply:SetBodygroup(3,0)
		ply:SetBodygroup(4,1)
		ply:SetBodygroup(5,1)
		ply:SetBodygroup(6,1)
		ply:SetBodygroup(7,0)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_ADMIN = DarkRP.createJob("Admin", {
	color = Color(52, 152, 219, 255),
	model = {
		"models/player/scifi_male_02.mdl",
		"models/player/scifi_male_04.mdl",
		"models/player/scifi_male_05.mdl",
		"models/player/scifi_male_06.mdl",
		"models/player/scifi_male_07.mdl",
		"models/player/scifi_male_08.mdl",
		"models/player/scifi_male_09.mdl",
	},
	description = [[Vous êtes un #FHDU05//-'tyè [ERROR] [DONNE SUPPR] ]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_omni",
	},
	command = "administr",
	max = 0,
	salary = 9,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	category = "Staff",
	sortOrder = 5,
	candemote = false,
	customCheck = function(ply) return ply:IsUserGroup("administrateur") end,
	CustomCheckFailMsg = "Vous n'êtes pas Admin !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.4, GAMEMODE.Config.runspeed * 2)
		ply:SetHealth(9999999)
		ply:SetSkin(0)
		ply:SetBodygroup(1,0)
		ply:SetBodygroup(2,1)
		ply:SetBodygroup(3,2)
		ply:SetBodygroup(4,1)
		ply:SetBodygroup(5,2)
		ply:SetBodygroup(6,0)
		ply:SetBodygroup(7,0)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_RESPONSABLE = DarkRP.createJob("Responsable Staff", {
	color = Color(197, 61, 3, 255),
	model = {
		"models/player/scifi_male_02.mdl",
		"models/player/scifi_male_04.mdl",
		"models/player/scifi_male_05.mdl",
		"models/player/scifi_male_06.mdl",
		"models/player/scifi_male_07.mdl",
		"models/player/scifi_male_08.mdl",
		"models/player/scifi_male_09.mdl",
	},
	description = [[Vous êtes un #FHDU05//-'tyè [ERROR] [DONNE SUPPR] ]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_omni",
	},
	command = "Admin",
	max = 0,
	salary = 9,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	category = "Staff",
	sortOrder = 6,
	candemote = false,
	customCheck = function(ply) return ply:IsUserGroup("responsable") end,
	CustomCheckFailMsg = "Vous n'êtes pas le Admin !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.4, GAMEMODE.Config.runspeed * 2)
		ply:SetHealth(9999999)
		ply:SetSkin(0)
		ply:SetBodygroup(1,1)
		ply:SetBodygroup(2,0)
		ply:SetBodygroup(3,3)
		ply:SetBodygroup(4,0)
		ply:SetBodygroup(5,2)
		ply:SetBodygroup(6,0)
		ply:SetBodygroup(7,1)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SUPERADMIN = DarkRP.createJob("Co-Fondateur", {
	color = Color(255, 0, 0, 255),
	model = {
		"models/player/scifi_male_02.mdl",
		"models/player/scifi_male_04.mdl",
		"models/player/scifi_male_05.mdl",
		"models/player/scifi_male_06.mdl",
		"models/player/scifi_male_07.mdl",
		"models/player/scifi_male_08.mdl",
		"models/player/scifi_male_09.mdl",
	},
	description = [[Vous êtes un #FHDU05//-'tyè [ERROR] [DONNE SUPPR] ]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_omni",
	},
	command = "superadmin",
	max = 0,
	salary = 10,
	admin = 1,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	category = "Staff",
	sortOrder = 7,
	candemote = false,
	customCheck = function(ply) return ply:IsUserGroup("CoFondateur") or ply:IsUserGroup("superadmin") end,
	CustomCheckFailMsg = "Vous n'êtes pas SuperAdmin !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.4, GAMEMODE.Config.runspeed * 2)
		ply:SetHealth(999999)
		ply:SetSkin(2)
		ply:SetBodygroup(1,0)
		ply:SetBodygroup(2,1)
		ply:SetBodygroup(3,4)
		ply:SetBodygroup(4,0)
		ply:SetBodygroup(5,3)
		ply:SetBodygroup(6,0)
		ply:SetBodygroup(7,1)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_RAVEN = DarkRP.createJob("RAVEN", {
	color = Color(0, 0, 0, 255),
	model = {
		"models/player/scifi_male_09.mdl",
	},
	description = [[]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_fists",
		"weapon_scpkc_omni",
		"ryry_gold",
		"weapon_gb_plaselec2",
	},
	command = "rav1",
	max = 1,
	salary = 10,
	admin = 2,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	level = 90,
	category = "Staff",
	sortOrder = 100,
	skins = { 0, 1, 2 },
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply) return ply:SteamID64() == "76561198111699194" end,
	CustomCheckFailMsg = "Vous n'êtes pas Raven !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 50, 0, 50)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetHealth(9999999)
		ply:SetSkin(2)
		ply:SetBodygroup(1,1)
		ply:SetBodygroup(2,3)
		ply:SetBodygroup(3,0)
		ply:SetBodygroup(4,0)
		ply:SetBodygroup(5,0)
		ply:SetBodygroup(6,0)
		ply:SetBodygroup(7,1)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_O5 = DarkRP.createJob("Envoyé de l'O5", {
	color = Color(0, 0, 0, 255),
	model = {
		"models/player/suits/male_01_closed_coat_tie.mdl",
		"models/player/suits/male_02_closed_coat_tie.mdl",
		"models/player/suits/male_03_closed_coat_tie.mdl",
		"models/player/suits/male_04_closed_coat_tie.mdl",
		"models/player/suits/male_05_closed_coat_tie.mdl",
		"models/player/suits/male_06_closed_coat_tie.mdl",
		"models/player/suits/male_07_closed_coat_tie.mdl",
		"models/player/suits/male_08_closed_coat_tie.mdl",
		"models/player/suits/male_09_closed_coat_tie.mdl",
	},
	description = [[Vous êtes un #FHDU05//-'tyè [ERROR] [DONNE SUPPR] ]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_rsh12",
		"m9k_nerve_gas",
		"weapon_scpkc_lvl5",
		"weapon_fists",
	},
	command = "o5",
	max = 0,
	salary = 10,
	admin = 1,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	category = "Staff",
	sortOrder = 2,
	ammo = {
		["ar2"] = 600,
		["pistol"] = 100,
	},
	candemote = false,
	customCheck = function(ply)
		return (
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
	end,
	CustomCheckFailMsg = "Accreditation Erronée",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetHealth(300)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_EFFACEUR = DarkRP.createJob("Effaceur", {
	color = Color(0, 0, 0, 255),
	model = {
		"models/dizcordum/reaper.mdl",
	},
	description = [[#FHDU05//-'tyè [ERROR] [DONNE SUPPR]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpkc_lvl5",
	},
	command = "effaceur",
	max = 0,
	salary = 10,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 0,
	category = "Staff",
	sortOrder = 100,
	ammo = {
		["ar2"] = 6000,
		["smg1"] = 10000,
		["pistol"] = 3500,
	},
	candemote = false,
	customCheck = function(ply)
		return (
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
	end,
	CustomCheckFailMsg = "Accreditation Erronée",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 50, 0, 50)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.1, GAMEMODE.Config.runspeed * 1.1)
		ply:SetMaxHealth(1000)
		ply:SetHealth(1000)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_RFIM = DarkRP.createJob("Commandant F.I.M", {
	arc9Limits = {primary = 2},
	hazmat = true,
	color = Color(28, 40, 51, 255),
	model = {
		"models/lockdown_fim.mdl",
	},
	description = [[Vous appuyez le site lors de déconfinement majeur]],
	weapons = {
		"weapon_ld_intranet",
		"weapon_scpradio",
		"arc9_eft_scarh",
		"weapon_scpkc_lvl4",
		"weapon_fists",
		"arc9_eft_deagle_l6",
		"v92_bms_torch",
		"salute_swep",
		"weapon_076_boum",
	},
	command = "cfim",
	max = 1,
	salary = 10,
	admin = 1,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	canTalkToGlobal = false,
	level = 1,
	category = "Staff",
	sortOrder = 60,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		return (
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("responsable") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur")
		)
	end,
	CustomCheckFailMsg = "Vous n'êtes pas Accrédité !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0)
		ply:SetHealth(300)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
	chief = true,
})

TEAM_CMDINSU = DarkRP.createJob("CMD Groupe D'intérêt", {
	color = Color(90, 104, 33, 255),
	model = {
		"models/lockdown_eit.mdl",

	},
	description = [[Vous voulez infiltrer et détruire la SCP Fondation]],
	weapons = {
		"weapon_scpradio",
		"weapon_scpradio_jammer",
		"swep_drone_controller",
		"weapon_melee",
		"weapon_fists",
		"salute_swep",
		"weapon_scpkc_hacker"
	},
	command = "cmdinsurection",
	max = 1,
	salary = 4,
	admin = 1,
	vote = false,
	hasLicense = false,
	hasRadio = true,
	level = 35,
	category = "Staff",
	sortOrder = 100,
	candemote = false,
	customCheck = function(ply)
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("administrateur") or
				v:IsUserGroup("senior") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
	end,
	PlayerLoadout = function(ply) ply:SetArmor(255) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.1)
		ply:SetHealth(250)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	SCP
---------------------------------------------------------------------------]]


TEAM_SCP049 = DarkRP.createJob("SCP-049", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/lolozaure/scp49.mdl",
	},
	description = [[Vous êtes SCP 049]],
	weapons = {
		"weapon_fists",
		"scp049",
	},
	command = "scp049",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 12,
	category = "SCP",
	sortOrder = 49,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(15000)
		ply:setRPName("SCP-049")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})
--[[
TEAM_SCP053 = DarkRP.createJob("SCP-053", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/ratdock/krisca_wang.mdl",
	},
	modelScale = 0.6,
	description = "Vous êtes SCP 053",
	weapons = {
		"guthscp_053",
	},
	command = "scp053",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 10,
	category = "SCP",
	sortOrder = 49,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		timer.Simple(0.1, function() ply:SetModelScale(0.6, 1) end)
		ply:SetHealth(999999)
		ply:SetViewOffset(Vector(0,0,40))
		ply:SetCurrentViewOffset(Vector(0,0,40))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 42 ) )
		ply:setRPName("SCP-053")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})
]]--
TEAM_SCP066 = DarkRP.createJob("SCP-066", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/mrsilver/scp_066pm/scp_066_pm.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes SCP 066]],
	weapons = {
		"guthscp_066",
	},
	command = "scp066",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 13,
	category = "SCP",
	sortOrder = 48,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(700)
		ply:SetViewOffset(Vector(0,0,20))
		ply:SetViewOffsetDucked(Vector(0,0,20))
		ply:SetCurrentViewOffset(Vector(0,0,20))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 22 ) )
		ply:SetHullDuck(Vector(-16, -16, 0), Vector(16, 16, 22))
		ply:SelectWeapon("guthscp_066")
		ply:setRPName("SCP-066")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP073 = DarkRP.createJob("SCP-073", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/scientist.mdl",
	},
	description = [[Vous êtes SCP 073]],
	weapons = {
		"weapon_scpradio",
		"ld_amnesiques_injecteur",
		"weapon_ld_intranet",
		"weapon_scpkc_lvl3",

	},
	command = "scp073",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 20,
	category = "Scientifique",
	sortOrder = 49,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(300)
	end,
	CanPlayerSuicide = function(ply) return false end,
})

TEAM_SCP076 = DarkRP.createJob("SCP-076-2", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/abel/abel.mdl",
	},
	description = [[Vous êtes SCP-076-2]],
	weapons = {
		"guthscp_076",
	},
	command = "scp076",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 35,
	category = "SCP",
	skins = { 0 },
	sortOrder = 80,
	candemote = false,
	customCheck = function(ply)
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("administrateur") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
	end,
	CustomCheckFailMsg = "Il n'y a pas de Staff !",
	PlayerLoadout = function(ply) ply:SetArmor(255) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(10666)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.3, GAMEMODE.Config.runspeed * 1.3)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP079 = DarkRP.createJob("SCP-079", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/husk/slow.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes SCP-079. Hors ligne, vous observez le site. Une fois activé, vous contrôlez les équipements compatibles et votre hologramme.]],
	weapons = {
		"weapon_ld_scp079",
		"weapon_ld_blackwall",
	},
	command = "scp079",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = true,
	level = 18,
	category = "SCP",
	sortOrder = 78,
	candemote = false,
	customCheck = function(ply)
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("administrateur") or
				v:IsUserGroup("senior") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
	end,
	CustomCheckFailMsg = "Il n'y a pas de Staff !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 200) + 0, 0, 0)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.9)
		ply:SetHealth(9999999)
		ply:setRPName("SCP-079")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP082 = DarkRP.createJob("SCP-082", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/barbossa/ogre_bull/ogre_bull_pm.mdl",
	},
	modelScale = 1.3,
	description = [[Vous êtes SCP 082]],
	weapons = {
		"guthscp_082",
	},
	command = "scp082",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 15,
	category = "SCP",
	sortOrder = 48,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		timer.Simple(0.1, function() ply:SetModelScale(1.3, 1) end)
		ply:SetHealth(10000)
		ply:SetModelScale(1.3)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP096 = DarkRP.createJob("SCP-096", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/scp096anim/player/scp096pm_raf.mdl",
	},
	modelScale = 1.2,
	description = [[Vous êtes SCP 096]],
	weapons = {
		"guthscp_096",
	},
	command = "scp096",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 14,
	category = "SCP",
	sortOrder = 80,
	candemote = false,
	customCheck = function(ply)
		--[[
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("Modérateur") or
				v:IsUserGroup("administrateur") or
				v:IsUserGroup("senior") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
		]]--
		return true
	end,
	CustomCheckFailMsg = "Il n'y a pas de Staff !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		--timer.Simple(0.1, function() ply:SetModelScale(1.2, 1) end)
		--ply:SetHealth(9999999)
		--ply:SetViewOffset(Vector(0,0,80))
		--ply:SetViewOffsetDucked(Vector(0,0,80))
		--ply:SetCurrentViewOffset(Vector(0,0,80))
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP106 = DarkRP.createJob("SCP-106", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/scp_106/scp_106_model.mdl",
	},
	description = [[Vous êtes SCP 106]],
	weapons = {
		"guthscp_106",
	},
	command = "scp106",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 19,
	category = "SCP",
	sortOrder = 90,
	candemote = false,
	customCheck = function(ply)
		--[[
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("administrateur") or
				v:IsUserGroup("senior") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
		]]--
		return true
	end,
	CustomCheckFailMsg = "Il n'y a pas de Staff !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		--GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 0.5, GAMEMODE.Config.runspeed * 0.2)
		ply:SetHealth(9999999)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
	OnPlayerChangedTeam = function(ply, oldTeam, newTeam) end,
})

TEAM_SCP131 = DarkRP.createJob("SCP-131", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/scp131a2/scp131a2_animated_pm.mdl",
		"models/scp131b2/scp131b2_animated_pm.mdl",
	},
	description = [[ Vous êtes SCP 131]],
	weapons = {
		"guthscp_131",
	},
	command = "scp131",
	max = 2,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 6,
	category = "SCP",
	sortOrder = 93,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 0, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(500)
		ply:SetViewOffset(Vector(0,0,15))
		ply:SetViewOffsetDucked(Vector(0,0,15))
		ply:SetCurrentViewOffset(Vector(0,0,15))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 17 ) )
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.9, GAMEMODE.Config.runspeed * 2.0)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP149 = DarkRP.createJob("SCP-149", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/tsbb/insects/mosquito.mdl",
	},
	description = [[Vous êtes SCP 149]],
	weapons = {
		"guthscp_149",
	},
	command = "scp149",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 18,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(75)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP173 = DarkRP.createJob("SCP-173", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/scp/scp_173/scp_173.mdl",
	},
	description = [[ Vous êtes SCP 173]],
	weapons = {
		"guthscp_173",
	},
	command = "scp173",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 17,
	category = "SCP",
	sortOrder = 93,
	modelScale = 1.4,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 0, 0, 0)) end,
	PlayerSpawn = function(ply)
		timer.Simple(0.1, function() ply:SetModelScale(1.3, 1) end)
		ply:SetHealth(99999999)
		ply:SetBloodColor(3)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP181 = DarkRP.createJob("SCP-181-FR", {
	color = Color(252, 13, 13, 255),
	model = {
		file.Exists("models/lockdown/scp181_fr/scp181_fr.mdl", "GAME") and "models/lockdown/scp181_fr/scp181_fr.mdl" or "models/props_junk/refusebin.mdl",
	},
	description = [[Vous imitez un conteneur à déchets. Restez immobile à l'affût, capturez les sujets à proximité et accélérez brièvement pour prendre la fuite.]],
	weapons = {
		"guthscp_181",
	},
	command = "scp181",
	max = 3,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 26,
	category = "SCP",
	sortOrder = 48,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(1000)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP202 = DarkRP.createJob("SCP-202 ", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/group01/male_01.mdl",
	},
	description = [[Vous êtes SCP 202]],
	weapons = {
	},
	command = "scp202",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 11,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP247 = DarkRP.createJob("SCP-247 ", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/yevocore/cat/cat.mdl",
	},
	modelScale = 0.50,
	description = [[Vous êtes SCP 247]],
	weapons = {
		"guthscp_247",
	},
	command = "scp247",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 15,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		timer.Simple(0.1, function() ply:SetModelScale(0.5, 1) end)
		ply:SetHealth(800)
		ply:SetViewOffset(Vector(0,0,30))
		ply:SetCurrentViewOffset(Vector(0,0,30))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 32 ) )
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP457 = DarkRP.createJob("SCP-457 ", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/omniproject/scp_457/scp_457_new.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes SCP 457]],
	weapons = {
		"guthscp_457",
	},
	command = "scp457",
	max = 1,
	salary = 0,
	skins = { 1 },
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 22,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(999999)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP507 = DarkRP.createJob("SCP-507", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/ratedr4ryan/bas_jack.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes SCP 507]],
	weapons = {
		"weapon_scpradio",
		"guthscp_507"
	},
	command = "scp507",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 14,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(500)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP524 = DarkRP.createJob("SCP-524", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/tsbb/animals/rabbit2.mdl",
	},
	modelScale = 0.75,
	description = [[Vous êtes SCP-524.]],
	weapons = {
		"guthscp_524",
	},
	command = "scp524",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 28,
	category = "SCP",
	sortOrder = 96,
	skins = { 1 },
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 250, 0, 250)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 0.9, GAMEMODE.Config.runspeed * 0.9)
		ply:SetHealth(100)
		ply:SetSkin(1)
		ply:SetViewOffset(Vector(0,0,10))
		ply:SetViewOffsetDucked(Vector(0,0,10))
		ply:SetCurrentViewOffset(Vector(0,0,10))
		timer.Simple(0.1, function() ply:SetModelScale(0.75, 1) end)
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 12 ) )
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP527 = DarkRP.createJob("SCP-527", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/scp_527/scp_527.mdl",
	},
	description = [[Vous êtes SCP 527]],
	weapons = {
	},
	command = "scp527",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 11,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP662 = DarkRP.createJob("M. Deeds", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/martin/andrewryan_pm.mdl",
	},
	description = [[Vous êtes M. Deeds.]],
	weapons = {
		"guthscp_662",
	},
	command = "scp662",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 21,
	category = "SCP",
	sortOrder = 96,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 250, 0, 250)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(400)
		--mrdeeds = ply
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1, GAMEMODE.Config.runspeed * 1)
		ply:ChatPrint("/662 pour accéder à l'armurerie, vous avez également le F4")
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP682 = DarkRP.createJob("SCP-682", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/tw/reptile.mdl",
	},
	modelScale = 0.4,
	description = [[Vous êtes SCP-682.]],
	weapons = {
		"guthscp_682",
	},
	command = "scp682",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 22,
	category = "SCP",
	sortOrder = 96,
	candemote = false,
	customCheck = function(ply)
		--[[
		local nb = 0
		for _, v in pairs(player.GetAll()) do
			if v:IsUserGroup("administrateur") or
				v:IsUserGroup("senior") or
				v:IsUserGroup("superadmin") or
				v:IsUserGroup("CoFondateur") or
				v:IsUserGroup("responsable") then
				nb = nb + 1
			end
		end
		return nb > 0
		]]--
		return true
	end,
	CustomCheckFailMsg = "Il n'y a pas de Staff !",
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 250, 0, 250)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(20000)
		ply:SetColor(Color(180, 180, 180))
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP846 = DarkRP.createJob("SCP-846 ", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/rc/clank_pm.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes SCP 846]],
	weapons = {
		"guthscp_846",
	},
	command = "scp846",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 10,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(500)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP939 = DarkRP.createJob("SCP-939", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/machine/eternitygaming/scp-939_v1.mdl",
	},
	modelScale = 1.3,
	description = [[Vous êtes SCP-939.]],
	weapons = {
		"guthscp_939",
	},
	command = "scp939",
	max = 2,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 16,
	category = "SCP",
	sortOrder = 96,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 250, 0, 250)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(10000)
		timer.Simple(0.1, function() ply:SetModelScale(1.3, 1) end)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP966 = DarkRP.createJob("SCP-966", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/vasey105/scp/scp966/scp-966.mdl",
	},
	description = [[Vous êtes SCP 966]],
	weapons = {
		"guthscp_966",
	},
	command = "scp966",
	max = 3,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 17,
	category = "SCP",
	sortOrder = 80,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(2500)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP999 = DarkRP.createJob("SCP-999", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/999/scp_999_new.mdl",
	},
	description = [[ Vous êtes SCP 999]],
	weapons = {
		"revscp999",
	},
	command = "scp999",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 19,
	category = "SCP",
	sortOrder = 99,
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 0, 0, 0)) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(20000)
		ply:SetViewOffset(Vector(0,0,30))
		ply:SetViewOffsetDucked(Vector(0,0,30))
		ply:SetCurrentViewOffset(Vector(0,0,30))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 32 ) )
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP1048 = DarkRP.createJob("SCP-1048", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/1048/tdy/tdybrownpm.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes SCP 1048]],
	weapons = {
		"guthscp_1048",
	},
	command = "scp1048",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 16,
	category = "SCP",
	sortOrder = 100,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.9, GAMEMODE.Config.runspeed * 2.0)
		ply:SetHealth(8000)
		ply:SetViewOffset(Vector(0,0,20))
		ply:SetViewOffsetDucked(Vector(0,0,20))
		ply:SetCurrentViewOffset(Vector(0,0,20))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 22 ) )
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP1166 = DarkRP.createJob("SCP-1166", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/tsbb/animals/rat2.mdl",
	},
	modelScale = 1,
	description = [[Vous êtes SCP 1166]],
	weapons = {
		"guthscp_1166",
	},
	command = "scp1166",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 28,
	category = "SCP",
	sortOrder = 100,
	candemote = false,
	PlayerLoadout = function(ply) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1, GAMEMODE.Config.runspeed * 1)
		ply:SetHealth(50)
		ply:SetViewOffset(Vector(0,0,10))
		ply:SetViewOffsetDucked(Vector(0,0,10))
		ply:SetCurrentViewOffset(Vector(0,0,10))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 12 ) )
	end,
	PlayerDeath = function(ply, weapon, killer)
		--[[
		print("1")
		ply:EmitSound("ambient/creatures/rats4.wav")
		ply:ChatPrint("patientez le temps de votre régénération")
		ply:Freeze(true)
		ply:SetRenderMode(RENDERMODE_TRANSALPHA)
		ply:SetColor( Color(0, 0, 0, 0))
		print("2")
		local scp1166 = ents.Create( "prop_ragdoll" )
		scp1166:SetModel( "models/tsbb/animals/rat2.mdl" )
		scp1166:SetPos( ply:GetPos() )
		scp1166:Spawn()
		scp1166:Activate()
		scp1166:SetVelocity(ply:GetVelocity())
		print("3")
		local tps = math.random(18, 300)
		print(tps)
		timer.Simple(tps,function() ply:SetPos(scp1166:GetPos()) ply:Freeze(false)	ply:SetColor( Color(255, 255, 255, 255))
		ply:SetRenderMode(0)  SafeRemoveEntity(scp1166) print("end")end)
		]]--
	end,
})

TEAM_SCP1370 = DarkRP.createJob("SCP-1370", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/dravenjv01/fnafar/fnafarendopmv2.mdl",
	},
	modelScale = 0.7,
	description = [[Vous êtes SCP 1370]],
	weapons = {
		"guthscp_1370",
	},
	command = "scp1370",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 16,
	category = "SCP",
	sortOrder = 100,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 200, 0, 200)) end,
	PlayerSpawn = function(ply)
		timer.Simple(0.1, function() ply:SetModelScale(0.7, 1) end)
		ply:SetHealth(4000)
		ply:SetViewOffset(Vector(0,0,45))
		ply:SetCurrentViewOffset(Vector(0,0,45))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 47 ) )
		ply:SetBloodColor(3)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP1867 = DarkRP.createJob("SCP-1867 ", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/reagensfolder/1867/sluggysnaily.mdl",
	},
	modelScale = 0.70,
	description = [[Vous êtes SCP 1867]],
	weapons = {
		"guthscp_1867",
	},
	command = "scp1867",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 10,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 0) + 200, 0, 0)) end,
	PlayerSpawn = function(ply)
		timer.Simple(0.1, function() ply:SetModelScale(0.7, 1) end)
		ply:SetHealth(100)
		ply:SetViewOffset(Vector(0,0,5))
		ply:SetViewOffsetDucked(Vector(0,0,5))
		ply:SetCurrentViewOffset(Vector(0,0,5))
		ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 7 ) )
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 0.3, GAMEMODE.Config.runspeed * 0.3)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})


TEAM_SCP2476 = DarkRP.createJob("SCP-2476-LD", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/player/suits/male_09_open_waistcoat.mdl",
	},
	description = [[Vous êtes SCP 2476]],
	weapons = {
		"guthscp_2476",
	},
	command = "scp2476",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 24,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(200)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SCP3199 = DarkRP.createJob("SCP-3199", {
	color = Color(252, 13, 13, 255),
	model = {
		"models/washton/3199.mdl",
	},
	description = [[Vous êtes SCP 3199]],
	weapons = {
		"scp3199swep",
	},
	command = "scp3199",
	max = 3,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = false,
	hasRadio = false,
	level = 24,
	category = "SCP",
	sortOrder = 92,
	candemote = true,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = function(ply)
		ply:SetHealth(5000)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	Opérations
---------------------------------------------------------------------------]]

TEAM_SPECTATEUR = DarkRP.createJob("Spectateur", {
	color = Color(158, 149, 149, 255),
	model = {
		"models/player/kerry/janitor_1.mdl",
	},
	description = [[Observez le serveur en caméra libre, sans interagir. Pour quitter le mode Spectateur, choisissez un autre métier dans le menu.]],
	weapons = {},
	command = "spectateur",
	max = 1,
	salary = 0,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = false,
	level = 0,
	category = "Opérations",
	sortOrder = 100,
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(0) return true end,
})

--[[---------------------------------------------------------------------------
	SÉCURITÉ
---------------------------------------------------------------------------]]

TEAM_UITS = DarkRP.createJob("U.I.T.S.", {
	arc9Limits = {primary = 3},
	color = Color(21, 13, 144, 255),
	model = {
		"models/keegan.mdl",
	},
	hazmat = true,
	description = [[Unité d'Intervention Tactique Spécialisée. Vous assurez la sécurité du site et escortez les spécialistes lors de déconfinement et mettez en sécurité le reste du personnel. Tenue Hazmat sous ordre du CMD uniquement.]],
	weapons = {
		"glorifiedhandcuffs_handcuffs",
		"weapon_ld_taser",
		"nightstick",
		"weapon_scpkc_armement",
		"weapon_ld_intranet",
		"weapon_scpradio",
		"midnights_gso_xm8",
		"arc9_eft_mcx",
		"arc9_eft_cr50ds",
		"arc9_eft_m700",
		"weapon_scpkc_lvl3",
		"weapon_fists",
		"salute_swep",
		"cross_arms_swep",
	},
	command = "uits",
	max = 1,
	salary = 5,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 10,
	category = "Sécurité",
	sortOrder = 50,
	ammo = {
		["ar2"] = 60,
		["smg1"] = 80,
		["pistol"] = 35,
	},
	candemote = false,
	customCheck = function(ply)
		--[[
		return (
			ply:IsUserGroup("donateur") or
			ply:IsUserGroup("Mentor") or
			ply:IsUserGroup("Modérateur") or
			ply:IsUserGroup("parrain") or
			ply:IsUserGroup("administrateur") or
			ply:IsUserGroup("senior") or
			ply:IsUserGroup("superadmin") or
			ply:IsUserGroup("CoFondateur") or
			ply:IsUserGroup("responsable")
		)
		]]
		return true
	end,
	PlayerLoadout = function(ply) ply:SetArmor(math.Clamp((ply:Armor() or 100) + 140, 0, 140)) end,
	PlayerSpawn = function(ply)
		GAMEMODE:SetPlayerSpeed(ply, GAMEMODE.Config.walkspeed * 1.0, GAMEMODE.Config.runspeed * 1.0) ply:SetSkin(math.random(0,12))
		ply:SetMaxHealth(220)
		ply:SetHealth(220)
	end,
	PlayerDeath = function(ply, weapon, killer) end,
})

--[[---------------------------------------------------------------------------
	Opérations
---------------------------------------------------------------------------]]

--[[---------------------------------------------------------------------------
	SCP
---------------------------------------------------------------------------]]


--[[---------------------------------------------------------------------------
Define which team joining players spawn into and what team you change to if demoted
---------------------------------------------------------------------------]]
GAMEMODE.DefaultTeam = TEAM_CLASSED

if SERVER then
	-- Donne les outils communs au joueur (Player ply), sauf pour les metiers SCP et Ours.
	hook.Add("PlayerLoadout", "weapongive", function(ply)
		local teamID = ply:Team()
		local job = RPExtraTeams[teamID]
		if not job or job.category == "SCP" or teamID == TEAM_LOUP then return end

		ply:Give("weapon_awesome_hands")
		--ply:Give("weapon_physcannon")
		ply:Give("gmod_tool")
		ply:Give("weapon_physgun")
	end)
end


--[[---------------------------------------------------------------------------
Define which teams belong to Opérations protection
---------------------------------------------------------------------------]]
GAMEMODE.OpérationsProtection = GAMEMODE.OpérationsProtection or {}

DarkRP.createAgenda("Administratif", TEAM_ADMINISTRATEUR, {TEAM_IA,TEAM_CONSEILLER})
DarkRP.createAgenda("Cantine", TEAM_CHEFGarde, {TEAM_SYNTH,TEAM_AGENTAE,TEAM_Garde,TEAM_RECRUE,TEAM_CLASSED,TEAM_CLASSEDC,TEAM_GardeC})
DarkRP.createAgenda("IT", TEAM_CHEFMTF, {TEAM_LTNFIM,TEAM_SGTFIM,TEAM_FIM,TEAM_RECRUEIT})

--[[---------------------------------------------------------------------------
	SCIENTIFIQUE
---------------------------------------------------------------------------]]

local scientificModels = { a = {}, b = {} }
for series, models in pairs(scientificModels) do
	for scientist = 1, 9 do
		models[scientist] = string.format("models/lockdown/scientists/ld_scientist_uif_%02d_%s.mdl", scientist, series)
	end
end

-- Autorise toutes les variantes des accessoires et impose la blouse du grade.
local function scientificBodygroups(coat)
	return {
		Coat = { coat },
		Shirt = { 0, 1, 2 },
		Glasses = { 0, 1, 2, 3, 4 },
		Gloves = { 0, 1, 2, 3, 4 },
		Ties = { 0, 1, 2, 3, 4 },
	}
end

-- Applique la blouse du métier au joueur après le choix du modèle.
local function applyScientificCoat(ply)
	local coat = ply:FindBodygroupByName("Coat")
	if coat ~= -1 then
		ply:SetBodygroup(coat, ply:getJobTable().bodygroups.Coat[1])
	end

	ply:SetMaxHealth(200)
	ply:SetHealth(200)
end

TEAM_ASSISTANT = DarkRP.createJob("Assistant scientifique", {
	color = Color(52, 152, 219, 255),
	hazmat = true,
	model = scientificModels.a,
	bodygroups = scientificBodygroups(1),
	skins = { 0, 1, 2 },
	description = [[Vous êtes l'assistant des chercheurs.]],
	weapons = {
		"weapon_scpradio",
		"ld_amnesiques_injecteur",
		"weapon_ld_intranet",
		"weapon_scpkc_lvl1",
	},
	command = "assistant",
	max = 6,
	salary = 4,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	level = 6,
	category = "Scientifique",
	sortOrder = 1,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = applyScientificCoat,
	PlayerDeath = function(ply, weapon, killer) end,
})

TEAM_SUPERVISEUR = DarkRP.createJob("Superviseur", {
	color = Color(204, 0, 255, 255),
	hazmat = true,
	model = scientificModels.b,
	bodygroups = scientificBodygroups(27),
	skins = { 0, 1, 2 },
	description = [[Vous êtes le Chef du pôle scientifique du site]],
	weapons = {
		"weapon_scpradio",
		"ld_amnesiques_injecteur",
		"weapon_ld_intranet",
		"weapon_scpkc_lvl4",
		"weapon_ld_taser",
	},
	command = "superviseur",
	max = 1,
	salary = 8,
	admin = 0,
	vote = false,
	hasLicense = true,
	hasRadio = true,
	canTalkToGlobal = true,
	level = 23,
	category = "Scientifique",
	sortOrder = 101,
	candemote = false,
	PlayerLoadout = function(ply) ply:SetArmor(0) end,
	PlayerSpawn = applyScientificCoat,
	PlayerDeath = function(ply, weapon, killer) end,
})

-- Grades des divisions scientifiques
local scientificGrades = {
	{
		title = "Chercheur junior",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl2" },
	},
	{
		title = "Chercheur",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl3" },
	},
	{
		title = "Chercheur confirmé",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl3" },
	},
	{
		title = "Chercheur senior",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl3" },
	},
	{
		title = "Chercheur principal",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl4", "weapon_ld_taser" },
	},
	{
		title = "Chef de projet",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl4", "weapon_ld_taser" },
	},
	{
		title = "Responsable de programme",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl4" },
	},
	{
		title = "Adjoint au chef de division",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl4", "weapon_ld_taser" },
	},
	{
		title = "Chef de division",
		weapons = { "weapon_scpradio", "weapon_scpkc_lvl4", "weapon_ld_taser" },
	},
}

local scientificDivisions = {
	{ name = "Biologie", command = "bio", series = "a", firstCoat = 2 },
	{ name = "Chimie", command = "chm", series = "a", firstCoat = 11 },
	{ name = "Sciences numériques", command = "num", series = "a", firstCoat = 20 },
	{ name = "Physique", command = "phy", series = "b", firstCoat = 0 },
	{ name = "Ingénierie", command = "eng", series = "b", firstCoat = 9 },
	{ name = "Sciences sociales", command = "soc", series = "b", firstCoat = 18 },
}

local scientificAgendaMembers = { TEAM_ASSISTANT }
for divisionIndex, division in ipairs(scientificDivisions) do
	for grade, config in ipairs(scientificGrades) do
		local weapons = table.Copy(config.weapons)
		weapons[#weapons + 1] = "ld_amnesiques_injecteur"
		weapons[#weapons + 1] = "weapon_ld_intranet"
		local team = DarkRP.createJob(division.name .. " · " .. config.title, {
			color = Color(31, 197, 141, 255),
			hazmat = true,
			model = scientificModels[division.series],
			description = string.format("%s dans la division %s du département scientifique.", config.title, division.name),
			weapons = weapons,
			command = string.format("sci_%s_%02d", division.command, grade),
			max = 1,
			salary = 7,
			admin = 0,
			vote = false,
			hasLicense = true,
			hasRadio = true,
			canTalkToGlobal = true,
			level = 12,
			category = "Scientifique",
			sortOrder = (divisionIndex - 1) * #scientificGrades + grade + 2,
			skins = { 0, 1, 2 },
			bodygroups = scientificBodygroups(division.firstCoat + grade - 1),
			candemote = false,
			PlayerLoadout = function(ply) ply:SetArmor(0) end,
			PlayerSpawn = applyScientificCoat,
		})
		table.insert(scientificAgendaMembers, team)
	end
end

DarkRP.createAgenda("Scientifiques", TEAM_SUPERVISEUR, scientificAgendaMembers)

