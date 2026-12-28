-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/vendor/shared/config.lua
Aeris.Vendor.Config = Aeris.Vendor.Config or {}

Aeris.Vendor.Config.MaxBuyQuantity = 99
Aeris.Vendor.Config.InteractDistance = 150
Aeris.Vendor.Config.MergeDistance = 1500

Aeris.Vendor.Config.NPCClasses = {
	["ent_aeris_vendor"] = true,
	["ent_aeris_sellables_seller"] = true,
}

Aeris.Vendor.Config.UI = {
	title = "Vendeur",
	npc_model = "models/aeris/pnj/employe/employe.mdl",
}

Aeris.Vendor.Config.Rarities = {
	[1] = Color(100, 100, 100),
	[2] = Color(49, 148, 31),
	[3] = Color(60, 80, 200),
	[4] = Color(180, 60, 140),
	[5] = Color(180, 130, 0),
}

Aeris.Vendor.Config.Items = {
	{
		classname = "pioche_en_bois",
		price = 400,
	},
	{
		classname = "pioche_en_pierre",
		price = 1500,
	},
	{
		classname = "pioche_en_fer",
		price = 4500,
	},
	{
		classname = "bait_common",
		price = 150,
	},
	{
		classname = "bait_classic",
		price = 250,
	},
	{
		classname = "bait_rare",
		price = 400,
	},
	{
		classname = "fishing_rod_common",
		price = 1200,
	},
	{
		classname = "pokeball",
		price = 500,
	},
	{
		classname = "superball",
		price = 1200,
	},
	{
		classname = "ultraball",
		price = 3000,
	},
	{
		classname = "potion",
		price = 250,
	},
	{
		classname = "super-potion",
		price = 500,
	},
	{
		classname = "hyper-potion",
		price = 1200,
	},
	{
		classname = "max-potion",
		price = 2500,
	},
	{
		classname = "full-restore",
		price = 4500,
	},
	{
		classname = "antidote",
		price = 200,
	},
	{
		classname = "burn-heal",
		price = 200,
	},
	{
		classname = "paralyze-heal",
		price = 200,
	},
	{
		classname = "full-heal",
		price = 800,
	},
	{
		classname = "sac_a_dos",
		price = 5000,
	},
}

