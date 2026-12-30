-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/config_sh.lua
---@type PrivateRooms.RoomConfig[]
PrivateRooms.configs = {
	{
		name = "Оранжевая комната",
		size = "medium",
		publicByDefault = false,
		pos1 = Vector(11022, 9465, -4090),
		pos2 = Vector(9903, 10572, -4626),
		spawnPos = { Vector(10881, 9606, -4537) },
		preview = "rus/private_rooms/preview/orange_gray_walls.png",
	},
	{
		name = "Оранжевая комната с перегородкой",
		size = "medium",
		publicByDefault = false,
		pos1 = Vector(6959, 10633, -4018),
		pos2 = Vector(5775, 9454, -4612),
		spawnPos = { Vector(6372, 9600, -4535) },
		preview = "rus/private_rooms/preview/orange_wall_in_middle.png",
	},
	{
		name = "Бассейны",
		size = "large",
		publicByDefault = false,
		pos1 = Vector(5409, 9348, -4097),
		pos2 = Vector(2895, 12769, -4596),
		spawnPos = { Vector(4720, 10926, -4429), Vector(4560, 10926, -4429), Vector(4230, 10926, -4429) },
		preview = "rus/private_rooms/preview/pools.png",
	},
	{
		name = "Домик в лесу",
		size = "small",
		publicByDefault = false,
		pos1 = Vector(1694, 9774, -4223),
		pos2 = Vector(2447, 10288, -4570),
		spawnPos = { Vector(1937, 9873, -4523) },
		preview = "rus/private_rooms/preview/house_in_forest.png",
	},
	{
		name = "Парк",
		size = "small",
		publicByDefault = false,
		pos1 = Vector(-78, 9739, 11936),
		pos2 = Vector(520, 10354, 11343),
		spawnPos = { Vector(253, 10278, 11407) },
		preview = "rus/private_rooms/preview/park.png",
	},
	{
		name = "gm_construct",
		size = "large",
		publicByDefault = false,
		pos1 = Vector(-7521, 8275, 14270),
		pos2 = Vector(-1265, 15220, 10077),
		spawnPos = {
			Vector(-1766, 8715, 11740),
			Vector(-1766, 8860, 11740),
			Vector(-1766, 8920, 11740),
			Vector(-1766, 8980, 11740),
			Vector(-1766, 9040, 11740),
		},
		preview = "rus/private_rooms/preview/gm_construct.png",
	},
	{
		name = "Ночёвка в лесу",
		size = "small",
		publicByDefault = false,
		pos1 = Vector(-9290, 9245, -3448),
		pos2 = Vector(-7953, 10637, -4551),
		spawnPos = { Vector(-8594, 9643, -4417) },
		preview = "rus/private_rooms/preview/forest_camp.png",
	},
	{
		name = "Гараж",
		size = "large",
		publicByDefault = false,
		pos1 = Vector(-9656, 9241, -3902),
		pos2 = Vector(-13006, 12569, -4331),
		spawnPos = { Vector(-11392, 10881, -4263) },
		preview = "rus/private_rooms/preview/garage.png",
	},
	{
		name = "Умиротворение",
		size = "medium",
		publicByDefault = false,
		pos1 = Vector(14410, 3799, -3044),
		pos2 = Vector(11005, 7425, -5500),
		spawnPos = { Vector(12275, 5491, -4725) },
		preview = "rus/private_rooms/preview/yin_yang.png",
	},
	{
		name = "Кинотеатр",
		size = "medium",
		publicByDefault = true,
		pos1 = Vector(4252, -2562, 958),
		pos2 = Vector(3481, -3174, 604),
		spawnPos = { Vector(4205, -2626, 622) },
		preview = "rus/private_rooms/preview/cinema.png",
		restrictedToGroup = { ["vip"] = true },
	},
	{
		name = "Летающий корабль",
		size = "medium",
		publicByDefault = true,
		pos1 = Vector(-3698, -4378, 7720),
		pos2 = Vector(-4472, -2389, 7378),
		spawnPos = {
			Vector(-7378, -3569, 7446),
			Vector(-7205, -3569, 7446),
			Vector(-7995, -3569, 7446),
			Vector(-7795, -3569, 7446),
		},
		preview = "rus/private_rooms/preview/aircraft.png",
		restrictedToGroup = { ["vip"] = true },
	},
	{
		name = "Бункер",
		size = "small",
		publicByDefault = true,
		pos1 = Vector(3744, 5882, 160),
		pos2 = Vector(4625, 5024, -502),
		spawnPos = { Vector(4217, 5758, -453) },
		preview = "rus/private_rooms/preview/bunker.png",
		restrictedToGroup = { ["vip"] = true },
	},
	{
		name = "Эрудированная комната",
		size = "small",
		publicByDefault = false,
		pos1 = Vector(8084, 10507, -4338),
		pos2 = Vector(8977, 9838, -4774),
		spawnPos = { Vector(8179, 10078, -4519) },
		preview = "rus/private_rooms/preview/erudit.png",
		restrictedToGroup = { ["vip"] = true },
	},
}

if SERVER then
	local function init()
		for id, config in ipairs(PrivateRooms.configs) do
			PrivateRooms:setupRoom(id, config)
		end
	end

	if GAMEMODE then
		init()
	else
		hook.Add("InitPostEntity", "PrivateRooms_Config", init)
	end

	hook.Add("PostCleanupMap", "PrivateRooms_Config", init)
end

