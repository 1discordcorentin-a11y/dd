-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/config/ch_mining_config_rocks.lua
CH_Mining.Rocks = CH_Mining.Rocks or {}

--[[
	READ THIS ARTICLE HOW TO EDIT THIS FILE
	
	YOU CANNOT ADD NEW ROCKS! ONLY MODIFY EXISTING ONES
	
	https://www.gmodstore.com/help/addon/mining/configuration-16/topics/rocks
--]]

CH_Mining.Rocks["Gold"] = {
	Name = "Gold",
	Color = Color( 255, 215, 0, 255 ),
	BasePrice = 15.45,
	MaxPriceAdjust = 1.5,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Stone"] = {
	Name = "Stone",
	Color = Color( 136, 140, 141, 255 ),
	BasePrice = 4.5,
	MaxPriceAdjust = 0.8,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Iron"] = {
	Name = "Iron",
	Color = Color( 161, 157, 178, 255 ),
	BasePrice = 6.25,
	MaxPriceAdjust = 0.5,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Diamond"] = {
	Name = "Diamond",
	Color = Color( 185, 242, 255, 255 ),
	BasePrice = 34.35,
	MaxPriceAdjust = 2,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Ruby"] = {
	Name = "Ruby",
	Color = Color( 155, 17, 30, 255 ),
	BasePrice = 17.65,
	MaxPriceAdjust = 1.3,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Amethyst"] = {
	Name = "Amethyst",
	Color = Color( 153, 102, 204, 255 ),
	BasePrice = 15.5,
	MaxPriceAdjust = 1.25,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Rare"] = {
	Name = "Rare",
	Color = Color( 241, 145, 155, 255 ),
	BasePrice = 23.4,
	MaxPriceAdjust = 2,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Emerald"] = {
	Name = "Emerald",
	Color = Color( 31, 78, 47, 255 ),
	BasePrice = 21.5,
	MaxPriceAdjust = 1.5,
	MinimumLevel = 1,
}

CH_Mining.Rocks["Bloodstone"] = {
	Name = "Bloodstone",
	Color = Color( 112, 8, 8, 255 ),
	BasePrice = 11.75,
	MaxPriceAdjust = 1,
	MinimumLevel = 1,
}
