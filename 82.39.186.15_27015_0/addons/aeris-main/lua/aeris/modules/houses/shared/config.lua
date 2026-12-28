-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/houses/shared/config.lua
Aeris.Houses.Config = {
	MaxDaysPerPurchase = 7,
	MaxRemainingDays = 14,
	MaxRoommates = 3,
	SellRefundRate = 0.5,
	UseDistance = 160,
	RoommateInviteDistance = 300,
	PokemonFollowDistance = 300,
	KickRadius = 400,
	ExpiryCheckInterval = 30,
	Blip = {
		Range = 900,
		Size = 10,
		MapSize = 26
	},
	Houses = {
		{
			id = "champi_2", name = "Maison Champignon", pricePerDay = 1000,
			entry = Vector(-4574, -3025.7, -7987.3), yaw = -95, room = "int_2", exit = "ext_2"
		},
		{
			id = "champi_3", name = "Maison du Lanternier", pricePerDay = 1000,
			entry = Vector(-5251.7, -4040.6, -7992.3), yaw = 35, room = "int_3", exit = "ext_3"
		},
		{
			id = "champi_4", name = "Maison Chapeau", pricePerDay = 1000,
			entry = Vector(-4734.2, -4313.8, -7993.1), yaw = 88, room = "int_4", exit = "ext_4"
		},
		{
			id = "champi_5", name = "Maison de la Conteuse", pricePerDay = 1000,
			entry = Vector(-4169.4, -4271.7, -7990.2), yaw = 125, room = "int_5", exit = "ext_5"
		},
		{
			id = "champi_6", name = "Maison Racine", pricePerDay = 1000,
			entry = Vector(-5172.2, -3015.6, -7992.7), yaw = -60, room = "int_6", exit = "ext_6"
		},
		{
			id = "maison_2", name = "Chalet n°2", pricePerDay = 1000,
			entry = Vector(-700, 7437.9, -7655.9), yaw = 90, room = "int_maison_2", exit = "ext_maison_2"
		},
		{
			id = "maison_3", name = "Chalet n°3", pricePerDay = 1000,
			entry = Vector(-1194.3, 7395.6, -7658.6), yaw = 80, room = "int_maison_3", exit = "ext_maison_3"
		},
		{
			id = "maison_8", name = "Chalet n°6", pricePerDay = 1000,
			entry = Vector(4, 6680, -7658), yaw = 0, room = "int_maison_8", exit = "ext_maison_8"
		},
		{
			id = "maison_9", name = "Chalet n°7", pricePerDay = 1000,
			entry = Vector(4, 7250, -7660), yaw = 0, room = "int_maison_9", exit = "ext_maison_9"
		},
		{
			id = "maison_12", name = "Maison de campagne n°5", pricePerDay = 1000,
			entry = Vector(-5086, -2285.5, -7999), yaw = 270, room = "int_maison_12", exit = "ext_maison_12"
		},
		{
			id = "maison_19", name = "Maison de campagne n°12", pricePerDay = 1000,
			entry = Vector(-7141.8, -3685.7, -8022), yaw = 270, room = "int_maison_19", exit = "ext_maison_19"
		},
		{
			id = "maison_20", name = "Maison de campagne n°13", pricePerDay = 1000,
			entry = Vector(-5726.8, -2285.7, -8014.8), yaw = 270, room = "int_maison_20", exit = "ext_maison_20"
		},
		{
			id = "maison_24", name = "Maison de campagne n°17", pricePerDay = 1000,
			entry = Vector(-6546, -3681.5, -8021.9), yaw = 270, room = "int_maison_24", exit = "ext_maison_24"
		},
		{
			id = "maison_27", name = "Maison de pierre n°3", pricePerDay = 1000,
			entry = Vector(8477.1, -5209.2, -7723.3), yaw = 98, room = "int_maison_27", exit = "ext_maison_27"
		},
		{
			id = "maison_29", name = "Maison de pierre n°5", pricePerDay = 1000,
			entry = Vector(7467, -5179.6, -7718.7), yaw = 50, room = "int_maison_29", exit = "ext_maison_29"
		},
		{
			id = "maison_31", name = "Maison de pierre n°7", pricePerDay = 1000,
			entry = Vector(9476.9, -4736.7, -7720.8), yaw = 150, room = "int_maison_31", exit = "ext_maison_31"
		},
		{
			id = "maison_33", name = "Maison de pierre n°8", pricePerDay = 1000,
			entry = Vector(6927.5, -4345.2, -7720.1), yaw = 10, room = "int_maison_33", exit = "ext_maison_33"
		},
		{
			id = "maison_36", name = "Maison côtière n°2", pricePerDay = 1000,
			entry = Vector(-7497.3, -4001, -2898), yaw = 143, room = "int_maison_36", exit = "ext_maison_36"
		},
		{
			id = "maison_41", name = "Maison côtière n°7", pricePerDay = 1000,
			entry = Vector(-8820, -4243.8, -2898), yaw = 53, room = "int_maison_41", exit = "ext_maison_41"
		},
		{
			id = "maison_52", name = "Maison volcanique n°3", pricePerDay = 1000,
			entry = Vector(-3566.1, 5368.8, -2528), yaw = 19, room = "int_maison_52", exit = "ext_maison_52"
		},
		{
			id = "maison_53", name = "Maison volcanique n°4", pricePerDay = 1000,
			entry = Vector(-3366.5, 4796.1, -2528), yaw = 50, room = "int_maison_53", exit = "ext_maison_53"
		},
		{
			id = "maison_57", name = "Maison volcanique n°8", pricePerDay = 1000,
			entry = Vector(-2853.9, 4583, -2528), yaw = 75, room = "int_maison_57", exit = "ext_maison_57"
		},
		{
			id = "maison_58", name = "Maison volcanique n°9", pricePerDay = 1000,
			entry = Vector(-1273.7, 5652.1, -2528.3), yaw = 175, room = "int_maison_58", exit = "ext_maison_58"
		},
		{
			id = "maison_61", name = "Maison du désert n°3", pricePerDay = 1000,
			entry = Vector(7356.8, -5159.5, -2678.1), yaw = 68, room = "int_maison_61", exit = "ext_maison_61"
		},
		{
			id = "maison_62", name = "Maison du désert n°4", pricePerDay = 1000,
			entry = Vector(8303.7, -5000.8, -2678.1), yaw = 100, room = "int_maison_62", exit = "ext_maison_62"
		},
		{
			id = "maison_66", name = "Maison du désert n°8", pricePerDay = 1000,
			entry = Vector(6824.2, -4250.5, -2678), yaw = 12, room = "int_maison_66", exit = "ext_maison_66"
		},
		{
			id = "maison_68", name = "Maison du désert n°10", pricePerDay = 1000,
			entry = Vector(9118.8, -4424.2, -2678), yaw = 150, room = "int_maison_68", exit = "ext_maison_68"
		}
	}
}

Aeris.Houses.Config.Houses = AerisArenes.ForMap(Aeris.Houses.Config.Houses)

Aeris.Houses.Role = {
	NONE = 0,
	OWNER = 1,
	ROOMMATE = 2
}

Aeris.Houses.ById = {}
for _, tHouse in ipairs(Aeris.Houses.Config.Houses) do
	Aeris.Houses.ById[tHouse.id] = tHouse
end

