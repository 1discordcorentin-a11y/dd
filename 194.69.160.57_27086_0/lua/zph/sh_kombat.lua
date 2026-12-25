-- oink.industries
-- lua source: lua/zph/sh_kombat.lua
-- MidexKombat: формули прокачки (спільні, щоб клієнт показував ціни так само, як рахує сервер)
-- 2.0: картки Mine з прибутком за годину, ліги за все зароблене, щоденна нагорода, щоденне комбо,
-- бустери (Multitap, Energy limit, Recharging speed, Full energy). Старі рівні tap/en/pas лишаються як були.
ZPH.Kombat = ZPH.Kombat or {}
local K = ZPH.Kombat

K.MaxLevel = 25
K.CardMax = 25
K.RegenMax = 10

-- скільки кобматів за один тап на рівні l
function K.TapValue(l) return math.floor(20 * 1.5 ^ (math.max(1, l) - 1)) end
function K.MaxEnergy(l) return 500 + 250 * (math.max(1, l) - 1) end
-- енергії за секунду: від запасу енергії і від окремої прокачки швидкості
function K.Regen(l, rs) return 3 + 0.5 * (math.max(1, l) - 1) + 1.5 * (rs or 0) end
function K.PassivePerHour(l) return l <= 0 and 0 or math.floor(40000 * 1.6 ^ (l - 1)) end

-- ціна переходу з поточного рівня на наступний
function K.Cost(kind, l)
	if kind == "tap" then return math.floor(2000 * 1.9 ^ (l - 1)) end
	if kind == "energy" then return math.floor(3000 * 1.8 ^ (l - 1)) end
	if kind == "regen" then return math.floor(5000 * 2.1 ^ l) end -- l починається з 0
	return math.floor(10000 * 1.85 ^ l) -- passive, l починається з 0
end

-- ===== Картки Mine =====
-- cost - ціна першого рівня, pph - прибуток першого рівня за годину. req = { id картки, рівень }.
-- "pas" - старий Passive: ті самі рівень, ціна й прибуток, лише тепер це картка.
K.Cats = {
	{ id = "markets", name = "Markets" },
	{ id = "pr", name = "PR & Team" },
	{ id = "legal", name = "Legal" },
	{ id = "special", name = "Specials" },
}

K.Cards = {
	{ id = "pas", cat = "markets", name = "Midex Fund", img = "zph/crypto/midex.jpg", legacy = true, desc = "The fund that started it all" },
	{ id = "mdx", cat = "markets", name = "MDX listing", img = "zph/crypto/coin_mdx.jpg", cost = 1000, pph = 320, desc = "Get MidexCoin on every exchange" },
	{ id = "tse", cat = "markets", name = "Tsutsikereum staking", img = "zph/crypto/coin_tse.jpg", cost = 1800, pph = 560, desc = "Lock coins, collect the yield" },
	{ id = "jsol", cat = "markets", name = "JFTSolana validator", img = "zph/crypto/coin_jsol.jpg", cost = 3500, pph = 1050, desc = "Fast blocks, faster profit" },
	{ id = "ddg", cat = "markets", name = "DanysDoge memes", img = "zph/crypto/coin_ddg.jpg", cost = 6000, pph = 1750, desc = "Much wow, very income" },
	{ id = "tonc", cat = "markets", name = "Tonchik wallet", img = "zph/crypto/coin_tonc.jpg", cost = 11000, pph = 3100, desc = "A wallet in every chat" },
	{ id = "pepk", cat = "markets", name = "PepeKleiner pump", img = "zph/crypto/coin_pepk.jpg", cost = 24000, pph = 6400, req = { "ddg", 5 }, desc = "Buy the rumor, sell the frog" },
	{ id = "shk", cat = "markets", name = "ShibaKleiner army", img = "zph/crypto/coin_shk.jpg", cost = 42000, pph = 10800, req = { "pepk", 3 }, desc = "A million holders and a dog" },
	{ id = "usdm", cat = "markets", name = "TetherMidex reserve", img = "zph/crypto/coin_usdm.jpg", cost = 90000, pph = 21000, req = { "mdx", 10 }, desc = "Backed by trust (mostly)" },

	{ id = "tiktok", cat = "pr", name = "TikTok promo", img = "zph/apps/ic_tiktok.png", cost = 2200, pph = 640, desc = "Daily videos about Midex" },
	{ id = "snap", cat = "pr", name = "Snapchat streaks", img = "zph/apps/ic_snapchat.png", cost = 4200, pph = 1200, desc = "Never break the streak" },
	{ id = "tg", cat = "pr", name = "Midex Inside channel", img = "zph/apps/ic_telegram.png", cost = 8000, pph = 2250, req = { "tiktok", 3 }, desc = "Insider signals, 90% accuracy" },
	{ id = "mog", cat = "pr", name = "Mog battles", img = "zph/apps/ic_mog.png", cost = 13000, pph = 3600, desc = "Mog the competitors" },
	{ id = "hitman", cat = "pr", name = "Security team", img = "zph/apps/ic_hitman.png", cost = 26000, pph = 6900, desc = "Nobody touches the boss" },
	{ id = "forbes", cat = "pr", name = "Forbes cover", img = "zph/apps/ic_forbes.png", cost = 65000, pph = 15500, req = { "tg", 5 }, desc = "The richest face on the server" },

	{ id = "bank", cat = "legal", name = "Bank license", img = "zph/apps/ios_wallet.png", cost = 6500, pph = 1850, desc = "Your own bank, your own rules" },
	{ id = "quiz", cat = "legal", name = "Quiz show rights", img = "zph/apps/ic_quiz.png", cost = 8500, pph = 2400, desc = "Prime time every evening" },
	{ id = "market", cat = "legal", name = "Marketplace", img = "zph/apps/ic_market.png", cost = 10500, pph = 2950, desc = "A cut of every sale" },
	{ id = "stocks", cat = "legal", name = "Stock exchange IPO", img = "zph/apps/ic_stocks.png", cost = 16000, pph = 4400, desc = "Ring the opening bell" },
	{ id = "upgrader", cat = "legal", name = "Casino license", img = "zph/apps/ic_upgrader.png", cost = 45000, pph = 11500, req = { "bank", 5 }, desc = "The house always wins" },

	{ id = "wheelie", cat = "special", name = "Wheelie sponsor", img = "zph/apps/ic_wheelie.png", cost = 32000, pph = 8400, desc = "Logo on every stunt bike" },
	{ id = "store", cat = "special", name = "Apple Store partner", img = "zph/apps/ic_applestore.png", cost = 85000, pph = 20000, req = { "stocks", 5 }, desc = "Midex edition iPhones" },
	{ id = "midex", cat = "special", name = "Midex Inside", img = "zph/crypto/coin_ltm.jpg", cost = 400000, pph = 80000, req = { "forbes", 5 }, desc = "The final boss of crypto" },
}

K.CardById = {}
for i, c in ipairs(K.Cards) do
	c.order = i
	K.CardById[c.id] = c
end

-- ціна наступного рівня картки, якщо зараз рівень l
function K.CardCost(c, l)
	if c.legacy then return K.Cost("passive", l) end
	return math.floor(c.cost * 1.62 ^ l)
end

-- прибуток картки на рівні l (усі рівні разом)
function K.CardProfit(c, l)
	if l <= 0 then return 0 end
	if c.legacy then return K.PassivePerHour(l) end
	return math.floor(c.pph * (1.42 ^ l - 1) / 0.42)
end

-- на скільки зросте прибуток від наступного рівня
function K.CardGain(c, l) return K.CardProfit(c, l + 1) - K.CardProfit(c, l) end

-- рівні карток: таблиця id -> рівень; "pas" лежить окремо (старе поле)
function K.TotalPPH(cards, pas)
	local sum = K.PassivePerHour(pas or 0)
	for id, l in pairs(cards or {}) do
		local c = K.CardById[id]
		if c and not c.legacy then sum = sum + K.CardProfit(c, l) end
	end
	return sum
end

-- ===== Ліги: за все зароблене за весь час =====
K.Leagues = {
	{ id = "bronze", name = "Bronze", need = 0, col = Color(205, 127, 50) },
	{ id = "silver", name = "Silver", need = 5000, col = Color(196, 202, 214) },
	{ id = "gold", name = "Gold", need = 25000, col = Color(255, 196, 40) },
	{ id = "platinum", name = "Platinum", need = 100000, col = Color(120, 224, 226) },
	{ id = "diamond", name = "Diamond", need = 1000000, col = Color(80, 160, 255) },
	{ id = "epic", name = "Epic", need = 2000000, col = Color(170, 90, 255) },
	{ id = "legendary", name = "Legendary", need = 10000000, col = Color(255, 128, 30) },
	{ id = "master", name = "Master", need = 50000000, col = Color(255, 60, 90) },
	{ id = "grandmaster", name = "Grandmaster", need = 100000000, col = Color(236, 50, 160) },
	{ id = "lord", name = "Lord", need = 1000000000, col = Color(255, 226, 120) },
}

function K.League(earned)
	local idx = 1
	for i, l in ipairs(K.Leagues) do
		if (earned or 0) >= l.need then idx = i end
	end
	return idx, K.Leagues[idx], K.Leagues[idx + 1]
end

-- ===== Щоденне =====
K.DailyRewards = { 500, 1000, 2500, 5000, 15000, 25000, 100000, 500000, 1000000, 5000000 }
function K.DailyAmount(day) return K.DailyRewards[math.Clamp(day, 1, #K.DailyRewards)] end

K.ComboReward = 5000000
K.FullEnergyPerDay = 6
K.FullEnergyCooldown = 600

-- Три картки комбо дня: однакові для всіх і на сервері, і в клієнта (клієнт їх не показує, доки не знайдено)
function K.ComboCards(day)
	local pool = {}
	for _, c in ipairs(K.Cards) do
		if not c.legacy and not c.req then pool[#pool + 1] = c.id end
	end
	local out, seed = {}, (tonumber(day) or 0) * 7919 + 13
	for _ = 1, 3 do
		seed = (seed * 1103515245 + 12345) % 2147483648
		local i = seed % #pool + 1
		out[#out + 1] = table.remove(pool, i)
	end
	return out
end

function K.Fmt(n)
	n = math.floor(tonumber(n) or 0)
	if n >= 1e12 then return string.format("%.2fT", n / 1e12) end
	if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
	if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if n >= 1e4 then return string.format("%.1fK", n / 1e3) end
	return string.Comma(n)
end

