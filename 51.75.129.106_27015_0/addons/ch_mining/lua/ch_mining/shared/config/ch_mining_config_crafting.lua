-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/config/ch_mining_config_crafting.lua
CH_Mining.Crafting = CH_Mining.Crafting or {}

--[[
	READ THIS ARTICLE HOW TO EDIT THIS FILE
	
	https://www.gmodstore.com/help/addon/mining/configuration-16/topics/crafting
--]]

CH_Mining.Crafting["item_ak47"] = {
	Name = "AK-47",
	Model = "models/weapons/w_rif_ak47.mdl",
	Description = "Craft a fully automatic AK-47 assult rifle.",
	MineralsCost = {
		["Stone"] = 2,
		["Iron"] = 2,
		["Diamond"] = 2,
		["Rare"] = 2,
	},
	RequiredLevel = 20,
	XPCost = 500,
	XPEarn = 40,
	MoneyCost = 5000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_ak472" )
	end,
	CustomCheckFailMessage = "Cannot craft because AK-47 is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "weapon_ak472" )
	end,
}

CH_Mining.Crafting["item_deagle"] = {
	Name = "Deagle",
	Model = "models/weapons/w_pist_deagle.mdl",
	Description = "Craft a powerful Desert Eagle pistol.",
	MineralsCost = {
		["Stone"] = 20,
		["Iron"] = 42,
		["Diamond"] = 22,
		["Rare"] = 2,
	},
	RequiredLevel = 1,
	XPCost = 500,
	XPEarn = 40,
	MoneyCost = 5000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_deagle2" )
	end,
	CustomCheckFailMessage = "Cannot craft because Deagle is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "weapon_deagle2" )
	end,
}

CH_Mining.Crafting["item_fiveseven"] = {
	Name = "FiveSeven",
	Model = "models/weapons/w_pist_fiveseven.mdl",
	Description = "Craft a fiveseven pistol.",
	MineralsCost = {
		["Stone"] = 2,
		["Iron"] = 2,
		["Diamond"] = 2,
		["Rare"] = 2,
	},
	RequiredLevel = 1,
	XPCost = 500,
	XPEarn = 40,
	MoneyCost = 5000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_fiveseven2" )
	end,
	CustomCheckFailMessage = "Cannot craft because FiveSeven is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "weapon_fiveseven2" )
	end,
}

CH_Mining.Crafting["item_glock"] = {
	Name = "Glock",
	Model = "models/weapons/w_pist_glock18.mdl",
	Description = "Craft a simple glock pistol.",
	MineralsCost = {
		["Gold"] = 5,
		["Iron"] = 2,
		["Emerald"] = 5,
		["Rare"] = 2,
	},
	RequiredLevel = 1,
	XPCost = 500,
	XPEarn = 40,
	MoneyCost = 5000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_glock2" )
	end,
	CustomCheckFailMessage = "Cannot craft because Glock is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "weapon_glock2" )
	end,
}

CH_Mining.Crafting["item_m4"] = {
	Name = "M4",
	Model = "models/weapons/w_rif_m4a1.mdl",
	Description = "Craft a fully automatic M4 assult rifle.",
	MineralsCost = {
		["Stone"] = 40,
		["Iron"] = 50,
		["Diamond"] = 10,
		["Rare"] = 5,
	},
	RequiredLevel = 1,
	XPCost = 500,
	XPEarn = 40,
	MoneyCost = 5000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_m42" )
	end,
	CustomCheckFailMessage = "Cannot craft because M4 is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "weapon_m42" )
	end,
}

CH_Mining.Crafting["item_mac10"] = {
	Name = "Mac10",
	Model = "models/weapons/w_smg_mac10.mdl",
	Description = "Craft a powerful Mac10 automatic SMG.",
	MineralsCost = {
		["Stone"] = 2,
		["Iron"] = 2,
		["Diamond"] = 2,
		["Rare"] = 2,
	},
	RequiredLevel = 1,
	XPCost = 500,
	XPEarn = 40,
	MoneyCost = 5000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_mac102" )
	end,
	CustomCheckFailMessage = "Cannot craft because Mac10 is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "weapon_mac102" )
	end,
}

CH_Mining.Crafting["item_keypadcracker"] = {
	Name = "Keypad Cracker",
	Model = "models/weapons/w_c4.mdl",
	Description = "Craft a keypad cracker and break into houses.",
	MineralsCost = {
		["Gold"] = 120,
		["Iron"] = 60,
	},
	RequiredLevel = 1,
	XPCost = 0,
	XPEarn = 40,
	MoneyCost = 22500,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "weapon_keypadchecker" )
	end,
	CustomCheckFailMessage = "Cannot craft because Keypad Cracker is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "weapon_keypadchecker" )
	end,
}

CH_Mining.Crafting["item_jackhammer"] = {
	Name = "Jackhammer",
	Model = "models/craphead_scripts/mining/w_jackhammer.mdl",
	Description = "Craft an automatic jackhammer.",
	MineralsCost = {
		["Gold"] = 20,
		["Bloodstone"] = 20,
		["Iron"] = 2,
	},
	RequiredLevel = 2,
	XPCost = 250,
	XPEarn = 40,
	MoneyCost = 150000,
	CustomCheck = function( ply )
		return not ply:HasWeapon( "ch_mining_jackhammer" )
	end,
	CustomCheckFailMessage = "Cannot craft because Jackhammer is already equipped!",
	BuyFunction = function( ply )
		ply:Give( "ch_mining_jackhammer" )
	end,
}

CH_Mining.Crafting["item_entity_bitminerrack"] = {
	Name = "Bitminer Shelf",
	Model = "models/craphead_scripts/bitminers/rack/rack.mdl",
	Description = "Craft a bitminer shelf to start your adventure.",
	MineralsCost = {
		["Rare"] = 24,
		["Stone"] = 22,
		["Iron"] = 12,
		["Amethyst"] = 52,
		["Bloodstone"] = 32,
		["Emerald"] = 22,
		["Gold"] = 52,
	},
	RequiredLevel = 2,
	XPCost = 500,
	XPEarn = 40,
	MoneyCost = 150000,
	CustomCheck = function( ply )
		return true
	end,
	CustomCheckFailMessage = "",
	BuyFunction = function( ply )
		local spawn_entity = ents.Create( "ch_bitminer_shelf" )
		spawn_entity:SetPos( ply:GetPos() + Vector( 0, 50, 0 ) )
		spawn_entity:SetAngles( ply:GetAngles() )
		spawn_entity:Spawn()
	end,
}
