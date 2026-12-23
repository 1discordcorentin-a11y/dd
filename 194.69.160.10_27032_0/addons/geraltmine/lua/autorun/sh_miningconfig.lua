-- oink.industries
-- lua source: addons/geraltmine/lua/autorun/sh_miningconfig.lua
MININGSYSTEM = MININGSYSTEM or {}

--- Autorise les interfaces minieres pour Classe-D et Classe-D 2108 uniquement.
--- @param ply Player
--- @return boolean
function MININGSYSTEM.CanUse(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = ply:Team()
	return (TEAM_CLASSED ~= nil and job == TEAM_CLASSED)
		or (TEAM_CLASSED2108 ~= nil and job == TEAM_CLASSED2108)
end

MINING_Language = MINING_Language or {}
icons = icons or {}
MININGSYSTEM.Background = "miningsystem/background.png"
MININGSYSTEM.CurrentLanguage = "French" -- Available Languages: Russian, English, German, French, Spanish
MININGSYSTEM.FunMode = false

MININGSYSTEM.OreIcon = "miningsystem/icons/ore_stone.png"
MININGSYSTEM.GemIcon = "miningsystem/icons/gem.png"
MININGSYSTEM.WoodIcon = "miningsystem/icons/timber.png"
MININGSYSTEM.SaveDataTimer = 300
MININGSYSTEM.NPCModel = "models/player/missinginfo_odell.mdl"
MININGSYSTEM.CraftingTableModel = "models/props_structure/worktable.mdl"
MININGSYSTEM.SuitModel = "models/player/cdc_soldier_player.mdl"
MININGSYSTEM.LevelProgress = 1000
MININGSYSTEM.RemoveOresOnDie = true 
MININGSYSTEM.BuyPriceMultiplier = 5
MININGSYSTEM.PlayerOreSalesEnabled = true
MININGSYSTEM.SellLot = 30 -- Quantité par défaut pour un lot de vente.
MININGSYSTEM.SellLotPrice = 1
MININGSYSTEM.CanBeDropped = false
MININGSYSTEM.MaxOres = 30 -- maximum amount of ores, that can be handled 
MININGSYSTEM.HoverSound = "garrysmod/ui_hover.wav"
MININGSYSTEM.ClickSound = "garrysmod/ui_click.wav"

MININGSYSTEM.WeatherAddon = "None" --Use (None, StormFox or Atmos)  

MININGSYSTEM.RadioationDamageRadius = 300 --Hammer points

MININGSYSTEM.RadioactiveSuitPrice = 25
MININGSYSTEM.RadioactiveSuitTime = 1200 -- 5 minutes
MININGSYSTEM.AutomaticWeaponsDebuff = 10 --Automatic weapons will have 10x lesser chance to drop ore and 10x lesser XP progress
MININGSYSTEM.DrillOverheatRate = 1 -- overheating speed (the more it is, the faster drill overheating)

MININGSYSTEM.XPProgress = 100 --XP Amount given for each success ore mining which is divide on drop chance. Example: 100 / Iron drop chance will 100 / 95 = ~1
MININGSYSTEM.MiningWeapons = {
	["cms_pickaxe"] = {1}, -- first value is classname, second is bonus, set third to true, if this weapon automatic
	["cms_drill"] = {1, true},
}
MININGSYSTEM.LevelBonus = 1 -- +1 ore per level


icons = {
	ore = Material(MININGSYSTEM.OreIcon, "smooth mips"),
	gem = Material(MININGSYSTEM.GemIcon, "smooth mips"),
	wood = Material(MININGSYSTEM.WoodIcon, "smooth mips"),
	gun = Material("miningsystem/icons/gun.png", "smooth mips"),
	box = Material("miningsystem/icons/box.png", "smooth mips"),
}

MININGSYSTEM.Categories = {
	{
		Name = "Weapons",
	},
	
	{
		Name = "Other",
	},
}

MININGSYSTEM.Ores = {
	["Iron"] = {
		Name = "Iron", -- Name 
		Price = 1,
		DisplayName = "Fer",
		TradeLot = 10, -- Unites par lot d'achat
		Color = Color(100,100,100),
		Icon = icons.ore, --Icon that will be shown in menu 
		Type = "Ore", --Type of material 
		DropChance = 95, --Drop chance, while mining 
		ResourceModel = "models/geralts/preda/rock.mdl", --Model of ore entity
		MaterialModel = "models/geralts/preda/tiny.mdl", --Model of entity, which spawns when you drop material 
	},
	
	["Bronze"] = {
		Name = "Bronze",
		Price = 1,
		DisplayName = "Bronze",
		TradeLot = 10,
		Color = Color(250,86,15),
		Icon = icons.ore,
		Type = "Ore",
		DropChance = 75,
		ResourceModel = "models/geralts/preda/rock.mdl",
		MaterialModel = "models/geralts/preda/tiny.mdl",
	},
	
	["Ruby"] = {
		Name = "Ruby",
		Price = 2,
		DisplayName = "Rubis",
		TradeLot = 10,
		SellLot = 29,
		Color = Color(255,10,10),
		Icon = icons.gem,
		Type = "Gem",
		DropChance = 50,
		ResourceModel = "models/geralts/preda/cr.mdl",
		MaterialModel = "models/geralts/preda/tiny_cr.mdl",
	},	
	
	["Sapphire"] = {
		Name = "Sapphire",
		Price = 2,
		DisplayName = "Saphir",
		TradeLot = 10,
		SellLot = 29,
		Color = Color(82, 45, 186),
		Icon = icons.gem,
		Type = "Gem",
		DropChance = 50,
		ResourceModel = "models/geralts/preda/cr.mdl",
		MaterialModel = "models/geralts/preda/tiny_cr.mdl",
	},
	
	["Titanium"] = {
		Name = "Titanium",
		Price = 3,
		DisplayName = "Titane",
		TradeLot = 10,
		SellLot = 28,
		Color = Color(150,150,150),
		Icon = icons.ore,
		Type = "Ore",
		DropChance = 35,
		ResourceModel = "models/geralts/preda/rock.mdl",		
		MaterialModel = "models/geralts/preda/tiny.mdl",
	},
	
	["Emerald"] = {
		Name = "Emerald",
		Price = 3,
		DisplayName = "Émeraude",
		TradeLot = 10,
		SellLot = 27,
		Color = Color(100,255,100),
		Icon = icons.gem,
		Type = "Gem",
		DropChance = 25,
		ResourceModel = "models/geralts/preda/cr.mdl",
		MaterialModel = "models/geralts/preda/tiny_cr.mdl",
	},
	
	["Gold"] = {
		Name = "Gold",
		Price = 4,
		DisplayName = "Or",
		TradeLot = 10,
		SellLot = 26,
		Color = Color(255,208,0),
		Icon = icons.ore,
		Type = "Ore",
		DropChance = 15,
		ResourceModel = "models/geralts/preda/rock.mdl",
		MaterialModel = "models/geralts/preda/tiny.mdl",
	},
	
	["Platinum"] = {
		Name = "Platinum",
		Price = 5,
		DisplayName = "Platine",
		TradeLot = 10,
		SellLot = 25,
		Color = Color(229,228,226),
		Icon = icons.ore,
		Type = "Ore",
		DropChance = 10,
		ResourceModel = "models/geralts/preda/rock.mdl",
		MaterialModel = "models/geralts/preda/tiny.mdl",
	},
	
	["Diamond"] = {
		Name = "Diamond",
		Price = 6,
		DisplayName = "Diamant",
		TradeLot = 10,
		SellLot = 24,
		Color = Color(185,242,255),
		Icon = icons.gem,
		Type = "Gem",
		DropChance = 10,
		ResourceModel = "models/geralts/preda/cr.mdl",
		MaterialModel = "models/geralts/preda/tiny_cr.mdl",
	},
	
	["Tiberium"] = {
		Name = "Tiberium",
		Price = 10,
		DisplayName = "Tibérium",
		TradeLot = 10,
		SellLot = 22,
		Color = Color(37,255,5),
		Icon = icons.ore,
		Type = "Ore",
		ResourceModel = "models/geralts/preda/rock.mdl",
		MaterialModel = "models/geralts/preda/tiny.mdl",
		DropChance = 1,
		Radioactive = true, -- Should have light?
		Brightness = 2, -- Light brightness
		Size = 512, -- Light size
	},
	
	["Wood"] = {
		Name = "Wood",
		Price = 1,
		DisplayName = "Bois",
		TradeLot = 10,
		Color = Color(105,50,0),
		Icon = icons.wood,
		Type = "Wood",
		ResourceModel = "models/props_foliage/tree_springers_01a.mdl",
		MaterialModel = "models/props_phx/construct/wood/wood_panel1x1.mdl",
		DropChance = 95,
	},
}

MININGSYSTEM.Recipes = {
	["arc9_cod2019_m7_bayonet"] = {Name = "Couteau", DisplayName = "Couteau", ItemID = "arc9_cod2019_m7_bayonet", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 0, Resources = {{2, "LD_Cloth"}, {8, "Iron"}, {1, "Titanium"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_rdg2b"] = {Name = "RDG 2B", DisplayName = "RDG 2B", ItemID = "arc9_eft_rdg2b", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 1, Resources = {{10, "Iron"}, {2, "LD_Cloth"}, {1, "Ruby"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_cr200ds"] = {Name = "CR 200DS", DisplayName = "CR 200DS", ItemID = "arc9_eft_cr200ds", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 1, Resources = {{10, "Iron"}, {10, "Wood"}, {2, "Titanium"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_pm"] = {Name = "PM", DisplayName = "PM", ItemID = "arc9_eft_pm", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 2, Resources = {{15, "Iron"}, {10, "Wood"}, {5, "Titanium"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_m7290"] = {Name = "M7290", DisplayName = "M7290", ItemID = "arc9_eft_m7290", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 2, Resources = {{15, "Iron"}, {5, "LD_Cloth"}, {10, "Ruby"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_aps"] = {Name = "APS", DisplayName = "APS", ItemID = "arc9_eft_aps", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 2, Resources = {{15, "Iron"}, {15, "Wood"}, {10, "Titanium"}, {1, "Platinum"}}, IsWeapon = true, Category = "Weapons"},
	["weapon_scpkc_lvl0"] = {Name = "Carte niveau 0", DisplayName = "Carte niveau 0", ItemID = "weapon_scpkc_lvl0", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 2, Resources = {{10, "Iron"}, {10, "Titanium"}, {10, "Platinum"}, {10, "Gold"}, {10, "Ruby"}, {1, "Tiberium"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_mp18"] = {Name = "MP-18", DisplayName = "MP-18", ItemID = "arc9_eft_mp18", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 3, Resources = {{20, "Iron"}, {20, "Wood"}, {15, "Titanium"}, {5, "Platinum"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_toz106"] = {Name = "TOZ", DisplayName = "TOZ", ItemID = "arc9_eft_toz106", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 3, Resources = {{20, "Iron"}, {30, "Wood"}, {15, "Titanium"}, {10, "Platinum"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_mosin_infantry"] = {Name = "Mosin", DisplayName = "Mosin", ItemID = "arc9_eft_mosin_infantry", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 4, Resources = {{20, "Iron"}, {30, "Wood"}, {15, "Titanium"}, {15, "Platinum"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_mts255"] = {Name = "MT 255", DisplayName = "MT 255", ItemID = "arc9_eft_mts255", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 4, Resources = {{25, "Iron"}, {30, "Wood"}, {20, "Titanium"}, {20, "Platinum"}, {5, "Gold"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_vpo101"] = {Name = "VPO 101", DisplayName = "VPO 101", ItemID = "arc9_eft_vpo101", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 5, Resources = {{30, "Iron"}, {30, "Wood"}, {25, "Titanium"}, {20, "Platinum"}, {10, "Gold"}}, IsWeapon = true, Category = "Weapons"},
	["arc9_eft_kedr"] = {Name = "PP 91", DisplayName = "PP 91", ItemID = "arc9_eft_kedr", Model = "models/weapons/w_pistol.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 5, Resources = {{30, "Iron"}, {30, "Bronze"}, {30, "Titanium"}, {30, "Platinum"}, {20, "Gold"}}, IsWeapon = true, Category = "Weapons"},
	["lockpickrp"] = {Name = "LockpickRP", DisplayName = "LockpickRP", ItemID = "lockpickrp", Model = "models/weapons/w_crowbar.mdl", Color = Color(220,220,220), CraftPrice = 0, Level = 6, Resources = {{40, "Iron"}, {10, "LD_Cloth"}, {10, "Titanium"}, {5, "Platinum"}, {2, "Ruby"}}, IsWeapon = true, Category = "Weapons"},
}


MININGSYSTEM.Colors = {
	Background = Color(222,31,70,200),
	TextColor = Color(255,255,255),
	BuyButtonHover = Color(150,255,150),
	SellButtonHover = Color(200,10,10),
	BlackColor = Color(0,0,0),
	RadioactiveSuitHover = Color(200,200,50),
}


local files = file.Find( "miningsystem/*", "LUA" )
local languagefiles = file.Find( "miningsystem/languages/*", "LUA" )

if CLIENT then
	for _,v in pairs(files) do
		if string.StartWith(v,"cl_") then
			include("miningsystem/" .. v)
		end
	end	
	for _,v in pairs(languagefiles) do
		include("miningsystem/languages/" .. v)
	end
end 

if SERVER then
	for _,v in pairs(files) do
		if string.StartWith(v,"cl_") then
			AddCSLuaFile("miningsystem/" .. v)
		elseif string.StartWith(v,"sv_") then 
	        include("miningsystem/" .. v)
	    end
	end
	for _,v in pairs(languagefiles) do
		AddCSLuaFile("miningsystem/languages/" .. v)
		include("miningsystem/languages/" .. v)
	end
	resource.AddFile("resource/fonts/BebasNeue_B.ttf")
	resource.AddFile("resource/fonts/Dewberry_B.ttf")
	resource.AddWorkshop("1886197680")
end

