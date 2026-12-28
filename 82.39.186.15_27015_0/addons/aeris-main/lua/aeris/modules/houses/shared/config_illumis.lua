-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/shared/config_illumis.lua
if game.GetMap() ~= "rp_aeris_v2" then return end

local KICK_RADIUS = 650
local ILLUMIS_HOUSES = {
	{
		id = "illumis_1", name = "Studio de l'Azur", pricePerDay = 800,
		entry = Vector(3401.2, 1541.2, 6400), yaw = 198, room = "int_illumis_1", exit = "ext_illumis_1",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(2122, 2800.6, 6016), yaw = 90}
	},
	{
		id = "illumis_2", name = "Appartement du Parc", pricePerDay = 1500,
		entry = Vector(5684.2, 2097.3, 6400), yaw = 288, room = "int_illumis_2", exit = "ext_illumis_2",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(4108, 2720.6, 5632), yaw = 90}
	},
	{
		id = "illumis_3", name = "Loft de la Verrière", pricePerDay = 3000,
		entry = Vector(790.9, 6349.1, 6400), yaw = 79.4, room = "int_illumis_3", exit = "ext_illumis_3",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(736.6, 4870, 5632), yaw = 0}
	},
	{
		id = "illumis_4", name = "Studio des Braises", pricePerDay = 800,
		entry = Vector(2806, -1530.7, 6400), yaw = 331.7, room = "int_illumis_4", exit = "ext_illumis_4",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(4170, -1295.4, 6016), yaw = 90}
	},
	{
		id = "illumis_5", name = "Appartement des Forges", pricePerDay = 1500,
		entry = Vector(6371.5, -189.6, 6400), yaw = 358.1, room = "int_illumis_5", exit = "ext_illumis_5",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(4108, -3423.4, 5632), yaw = 90}
	},
	{
		id = "illumis_6", name = "Studio des Tilleuls", pricePerDay = 800,
		entry = Vector(1557.2, -2740, 6400), yaw = 306, room = "int_illumis_6", exit = "ext_illumis_6",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(74, -6415.4, 6016), yaw = 90}
	},
	{
		id = "illumis_7", name = "Appartement de l'Académie", pricePerDay = 1500,
		entry = Vector(-580.8, -3143.1, 6400), yaw = 259.7, room = "int_illumis_7", exit = "ext_illumis_7",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(12, -4447.4, 5632), yaw = 90}
	},
	{
		id = "illumis_8", name = "Loft du Jardin d'hiver", pricePerDay = 3000,
		entry = Vector(-1743, -6156.8, 6400), yaw = 250.6, room = "int_illumis_8", exit = "ext_illumis_8",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(1760.6, -5370, 5632), yaw = 0}
	},
	{
		id = "illumis_9", name = "Studio du Soleil", pricePerDay = 800,
		entry = Vector(-3664.3, 695.6, 6400), yaw = 342, room = "int_illumis_9", exit = "ext_illumis_9",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(-4022, -1295.4, 6016), yaw = 90}
	},
	{
		id = "illumis_10", name = "Loft de l'Atelier", pricePerDay = 3000,
		entry = Vector(-6050.4, 1247.8, 6400), yaw = 162, room = "int_illumis_10", exit = "ext_illumis_10",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(-4383.4, -3322, 5632), yaw = 0}
	},
	{
		id = "illumis_11", name = "Studio des Lilas", pricePerDay = 800,
		entry = Vector(-4938.7, 3031.4, 6400), yaw = 330.5, room = "int_illumis_11", exit = "ext_illumis_11",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(-1974, 2800.6, 6016), yaw = 90}
	},
	{
		id = "illumis_12", name = "Appartement du Marché", pricePerDay = 1500,
		entry = Vector(-2113, 5475.9, 6400), yaw = 291.1, room = "int_illumis_12", exit = "ext_illumis_12",
		kickRadius = KICK_RADIUS, furniturePanel = {pos = Vector(-4084, 2720.6, 5632), yaw = 90}
	}
}

for _, tHouse in ipairs(ILLUMIS_HOUSES) do
	tHouse.isApartment = true
	table.insert(Aeris.Houses.Config.Houses, tHouse)
	Aeris.Houses.ById[tHouse.id] = tHouse
end

