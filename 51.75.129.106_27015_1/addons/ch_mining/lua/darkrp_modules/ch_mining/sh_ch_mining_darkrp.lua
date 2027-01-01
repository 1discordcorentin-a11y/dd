-- oink.industries
-- lua source: addons/ch_mining/lua/darkrp_modules/ch_mining/sh_ch_mining_darkrp.lua
--[[
	Add jobs, ents and categories here.
	Create a timer delay to make sure all the configs have loaded first
--]]
TEAM_MINEWORKER = DarkRP.createJob( "Mine Worker", {
	color = Color( 52, 152, 219, 255 ),
	model = "models/player/Eli.mdl",
	description = [[You are a mine worker. Your job is to mine minerals in the darkest mine you can find on the map. Minerals can be crafted or sold for money based on their value.]],
	weapons = { "ch_mining_pickaxe" },
	command = "mineworker",
	max = 3,
	salary = 75,
	admin = 0,
	vote = false,
	hasLicense = false
} )

DarkRP.createCategory{
	name = "Mining Equipment",
	categorises = "weapons",
	startExpanded = true,
	color = Color( 52, 152, 219, 255 ),
	canSee = function(ply) return true end,
	sortOrder = 50,
}

DarkRP.createCategory{
	name = "Mining Equipment",
	categorises = "shipments",
	startExpanded = true,
	color = Color( 52, 152, 219, 255 ),
	canSee = function( ply ) return true end,
	sortOrder = 70,
}

local function CH_Mining_DarkRPEntities()
	-- If the table isn't loaded then wait 1 second and retry
	if not CH_Mining then
		timer.Simple( 1, function()
			CH_Mining_DarkRPEntities()
		end )
		
		return
	end
	
	-- Weapons
	DarkRP.createShipment("Pickaxe", {
		model = "models/craphead_scripts/mining/craphead_w_miningpickaxe.mdl",
		entity = "ch_mining_pickaxe",
		price = 2500,
		amount = 10,
		separate = true,
		pricesep = 2500,
		noship = true,
		allowed = {TEAM_CITIZEN, TEAM_MINEWORKER, TEAM_SOMETHING, TEAM_ADMIN},
		category = "Mining Equipment",
	})
	
	if CH_Mining.Config.F4MenuJackhammer then
		DarkRP.createShipment("Jackhammer", {
			model = "models/craphead_scripts/mining/w_jackhammer.mdl",
			entity = "ch_mining_jackhammer",
			price = 50000,
			amount = 10,
			separate = true,
			pricesep = 50000,
			noship = true,
			allowed = {TEAM_CITIZEN, TEAM_MINEWORKER, TEAM_SOMETHING, TEAM_ADMIN},
			category = "Mining Equipment",
		})
	end
end

timer.Simple( 5, function()
	CH_Mining_DarkRPEntities()
end )

