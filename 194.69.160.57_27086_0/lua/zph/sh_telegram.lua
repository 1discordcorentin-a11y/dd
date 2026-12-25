-- oink.industries
-- lua source: lua/zph/sh_telegram.lua
-- Telegram: зірки і подарунки. Колекції лежать у sh_telegram_data.lua, а їхні моделі й символи в sv_telegram_attrs.lua.
-- Правила ринку й крафту взяті з документації Telegram (core.telegram.org/api/gifts, /api/config).
-- Telegram не публікує лише внесок одного подарунка в шанс крафту і ймовірності рівнів: ці числа тут мої.
ZPH.TG = {
	StarPrice = 100, -- $ за одну зірку при купівлі
	StarSell = 65, -- $ за одну зірку при виведенні в гаманець
	Packs = { 100, 250, 500, 1000, 2500, 5000, 10000, 25000 },
	ConvertRate = 0.85, -- звичайний подарунок перетворюється на стільки зірок від ціни
	ConvertDays = 7, -- stargifts_convert_period_max
	MarketFee = 0.20, -- stars_stargift_resale_commission_permille = 800: продавець отримує 80%
	MarketMin = 125, -- stars_stargift_resale_amount_min
	MarketMax = 100000, -- stars_stargift_resale_amount_max
	NoteMax = 128, -- stargifts_message_length_max
	BuyMax = 100, -- подарунків за одну покупку
	BuyKinds = 20, -- різних подарунків за одну покупку
	TransferFee = 25,
	PremiumPrice = 1000, -- зірок за 30 днів
	PremiumDays = 30,
	UsernameMin = 4,
	MaxMsg = 1000,
	Keep = 300,
	Credit = "Gift data and art: @GiftChanges (api.changes.tg)",
	CraftSlots = 4,
	CraftBase = 200, -- проміле шансу від одного подарунка
	-- stargifts_craft_attribute_permilles: шанс, що атрибут лишиться. Рядок - скільки подарунків у крафті, стовпець - у скількох із них цей атрибут.
	CraftKeep = { { 100 }, { 80, 400 }, { 70, 350, 700 }, { 60, 300, 600, 1000 } },
	CraftTiers = { { "uncommon", 60 }, { "rare", 28 }, { "epic", 10 }, { "legendary", 2 } },
	CraftModels = {
		uncommon = { tier = "Uncommon", glow = { 90, 230, 190 } },
		rare = { tier = "Rare", glow = { 90, 160, 255 } },
		epic = { tier = "Epic", glow = { 190, 90, 255 } },
		legendary = { tier = "Legendary", glow = { 255, 190, 60 } },
	},
	-- Старі вигадані подарунки стають справжніми: для бази гравців і старих повідомлень у чатах
	OldGifts = {
		heart = "bdaycandle", bear = "toybear", box = "deskcalendar", rose = "eternalrose", cake = "homemadecake",
		bouquet = "jellybunny", rocket = "lolpop", champagne = "spicedwine", trophy = "minioscar", ring = "signetring",
		diamond = "diamondring", moneybag = "swisswatch", dragon = "preciouspeach", crown = "durovscap",
	},
	Reactions = { "1f44d", "2764", "1f525", "1f602", "1f62e", "1f622", "1f389", "1f4af", "1f44e", "1f4a9" },
	Stickers = { "1f600", "1f602", "1f972", "1f60d", "1f60e", "1f914", "1f62d", "1f621", "1f973", "1f631", "1f92f", "1f921", "1f44d", "1f44e", "1f44f", "1f64f", "1f525", "2764", "1f4af", "1f389", "1f480", "1f4a9", "1f440", "1f91d", "1f62e", "1f622", "1f60f", "1f92c", "1f634", "1f975", "1f976", "1f47b", "1f47d", "1f916", "1f436", "1f431", "1f438", "1f984", "1f355", "1f37a" },
}

local TG = ZPH.TG

-- Панелі питають про подарунок щокадру, а колекцій понад сотню
local giftMap, backMap

function TG.Gift(id)
	if not giftMap then
		giftMap = {}
		for _, g in ipairs(TG.Gifts) do giftMap[g.id] = g end
	end
	return giftMap[TG.OldGifts[id] or id]
end

function TG.Backdrop(id)
	if not backMap then
		backMap = {}
		for _, b in ipairs(TG.Backdrops) do backMap[b.id] = b end
	end
	return backMap[id]
end

function TG.Slug(name)
	return string.lower((string.gsub(name, "[^%w]", "")))
end

-- Назва файлу може мати суфікс -1, бо в колекції бувають дві моделі з однаковою назвою. Показуємо назву без нього.
local function ShowName(file)
	return (string.gsub(file, "%-%d+$", ""))
end

-- Рядки: m назва рідкість рівень, s назва рідкість, b назва рідкість
function TG.ParseAttrs(raw)
	local a = { models = {}, crafted = {}, symbols = {}, backdrops = {}, mById = {}, sById = {}, bById = {}, raw = raw }
	for _, line in ipairs(string.Explode("\n", raw)) do
		local p = string.Explode("\t", line)
		local kind, file, pm = p[1], p[2], tonumber(p[3]) or 0
		if file and file ~= "" then
			local e = { id = TG.Slug(file), name = ShowName(file), file = file, permille = pm }
			if kind == "m" then
				a.mById[e.id] = e
				if p[4] and p[4] ~= "" then
					e.tier = p[4]
					a.crafted[#a.crafted + 1] = e
				else
					a.models[#a.models + 1] = e
				end
			elseif kind == "s" then
				a.sById[e.id] = e
				a.symbols[#a.symbols + 1] = e
			elseif kind == "b" then
				a.bById[e.id] = e
				a.backdrops[#a.backdrops + 1] = e
			end
		end
	end
	return a
end

-- Внесок подарунка в шанс крафту, проміле. Telegram дає кожному подарунку своє число, але не каже, від чого воно залежить:
-- тут рідкісніші атрибути додають трохи шансу. Чотири подарунки дають від 80 до 100%.
function TG.CraftChanceOf(mPm, bPm, sPm)
	local c = TG.CraftBase
	if mPm and mPm <= 5 then c = c + 25 end
	if bPm and bPm <= 10 then c = c + 15 end
	if sPm and sPm <= 2 then c = c + 10 end
	return c
end

-- Як Telegram показує шанс: (сума + 5) / 10
function TG.CraftPercent(sum)
	return math.min(100, math.floor((sum + 5) / 10))
end

