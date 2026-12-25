-- oink.industries
-- lua source: lua/zph/sh_zombie.lua
-- Zombie Mode: спільні налаштування режиму (сервер і застосунок у телефоні).
-- Режим за замовчуванням вимкнений у кожного. Хто ввімкнув - на того йдуть зомбі; усі, хто ввімкнув,
-- б'ються з тими самими зомбі разом. Решта гравців їх не бачить, не чує і не може зачепити.
-- Хвиль немає: зомбі просто з'являються самі, поки режим увімкнений.
ZPH.ZombieCfg = {
	MaxAlive = 40,        -- найбільше зомбі одночасно, скільки б гравців не було
	BaseAlive = 7,        -- одночасно для одного гравця
	AlivePerPlayer = 3,   -- +стільки за кожного наступного гравця
	FirstSpawn = 3,       -- секунд до першого зомбі після ввімкнення
	SpawnEvery = 1.5,     -- секунд між появами
	MinDist = 400,        -- як далеко від гравця з'являються
	MaxDist = 1300,
	BodyTime = 20,        -- скільки секунд лежить серверний труп зомбі (Z-City вмикає ai_serverragdolls)
	LoseDist = 2600,      -- зомбі, що відстав далі, прибираємо і ставимо ближче
	KillReward = 150,     -- $ за зомбі
	HealthMul = 100,      -- здоров'я зомбі, % від звичайного
	ToggleCooldown = 3,
	-- різні зомбі з'являються одразу; вага - як часто (бігун і отруйний рідко)
	Classes = {
		{ class = "npc_zombie", name = "Zombie", from = 0, weight = 1.5 },
		{ class = "npc_zombie_torso", name = "Crawler", from = 0, weight = 0.2 },
		{ class = "npc_fastzombie", name = "Runner", from = 0, weight = 6 },
		{ class = "npc_fastzombie_torso", name = "Fast crawler", from = 0, weight = 0.5 },
		{ class = "npc_poisonzombie", name = "Poison zombie", from = 0, weight = 1 },
	},
}

-- Налаштування для суперадмінів (застосунок Zombies > Admin settings). Сервер приймає лише ці ключі й лише в цих межах.
-- Ключ "w_<клас>" - як часто з'являється цей вид зомбі (0 = ніколи).
ZPH.ZombieOpts = {
	{ section = "How many" },
	{ key = "BaseAlive", label = "Zombies at once", hint = "For one player in the mode", min = 1, max = 20, dec = 0 },
	{ key = "AlivePerPlayer", label = "Extra per player", hint = "Added for every other player in the mode", min = 0, max = 10, dec = 0 },
	{ key = "MaxAlive", label = "Hard limit", hint = "Never more than this at the same time", min = 1, max = 40, dec = 0 },
	{ section = "Spawning" },
	{ key = "SpawnEvery", label = "Seconds between spawns", hint = "Lower is faster", min = 0.3, max = 15, dec = 1 },
	{ key = "FirstSpawn", label = "Delay before the first zombie", hint = "Seconds after the mode is turned on", min = 0, max = 30, dec = 0 },
	{ key = "MinDist", label = "Closest spawn distance", hint = "Units from the player", min = 200, max = 2000, dec = 0 },
	{ key = "MaxDist", label = "Farthest spawn distance", hint = "Units from the player", min = 400, max = 4000, dec = 0 },
	{ section = "Zombies" },
	{ key = "HealthMul", label = "Zombie health", hint = "Percent of the normal health", min = 25, max = 500, dec = 0 },
	{ key = "KillReward", label = "Money per kill", hint = "Paid to the player who got the kill", min = 0, max = 5000, dec = 0 },
	{ section = "How often each kind spawns" },
}
for _, c in ipairs(ZPH.ZombieCfg.Classes) do
	ZPH.ZombieOpts[#ZPH.ZombieOpts + 1] = { key = "w_" .. c.class, label = c.name, hint = "0 = never", min = 0, max = 10, dec = 1 }
end

function ZPH.ZombieGet(key)
	local class = string.match(key, "^w_(.+)$")
	if class then
		for _, c in ipairs(ZPH.ZombieCfg.Classes) do
			if c.class == class then return c.weight end
		end
		return nil
	end
	return ZPH.ZombieCfg[key]
end

function ZPH.ZombieSet(key, value)
	local class = string.match(key, "^w_(.+)$")
	if class then
		for _, c in ipairs(ZPH.ZombieCfg.Classes) do
			if c.class == class then c.weight = value end
		end
		return
	end
	ZPH.ZombieCfg[key] = value
end

-- заводські значення, щоб було до чого скидати
ZPH.ZombieDefaults = {}
for _, o in ipairs(ZPH.ZombieOpts) do
	if o.key then ZPH.ZombieDefaults[o.key] = ZPH.ZombieGet(o.key) end
end

