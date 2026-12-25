-- oink.industries
-- lua source: lua/zph/sh_stocks.lua
-- Жекіч Phone: акції компаній телефона (Upgrader, Shop, Market) - спільні налаштування
-- Ціна акції росте, коли в компанії щось купують (виручка), і повільно падає, коли покупок немає.
-- Власники акцій отримують бонус у цій компанії (знижка / кешбек) і частку виручки (дивіденди).
ZPH = ZPH or {}

ZPH.StockCfg = {
	-- perk = "discount": знижка на покупки в застосунку; "cashback": повернення частини програшу
	Companies = {
		{ id = "upgrader", ticker = "UPGR", name = "Upgrader Inc.", app = "upgrader", start = 250, color = Color(175, 82, 222), perk = "cashback" },
		{ id = "shop", ticker = "SHOP", name = "Phone Shop", app = "shop", start = 250, color = Color(0, 122, 255), perk = "discount" },
		{ id = "market", ticker = "MRKT", name = "Marketplace", app = "market", start = 250, color = Color(255, 149, 0), perk = "discount" },
	},

	-- скільки акцій однієї компанії треба мати для бонусу
	Tiers = {
		{ shares = 5, pct = 3, name = "Bronze", color = Color(205, 127, 50) },
		{ shares = 25, pct = 6, name = "Silver", color = Color(192, 200, 214) },
		{ shares = 100, pct = 10, name = "Gold", color = Color(255, 196, 64) },
		{ shares = 400, pct = 15, name = "Diamond", color = Color(110, 220, 255) },
	},

	TickSeconds = 60,       -- як часто перераховується ціна
	ActivityNorm = 5000,    -- стільки $ виручки за тік = помірний ріст
	GrowthPerDouble = 0.012,-- +1.2% за кожне подвоєння виручки (логарифмічно, щоб великі ставки не ламали курс)
	IdleDecay = 0.003,      -- -0.3% за тік, коли нічого не купують
	Noise = 0.003,          -- випадкове коливання ±0.3%
	MaxUp = 0.06,           -- не більше +6% за тік
	MaxDown = 0.04,         -- не більше -4% за тік
	FloorPct = 0.2,         -- ціна не падає нижче 20% стартової
	Impact = 0.0005,        -- кожна куплена акція +0.05% до ціни, продана -0.05%
	MaxTrade = 1000,        -- максимум акцій за одну угоду
	SellFee = 1,            -- % комісії при продажу
	DividendPct = 5,        -- % виручки за тік ділиться між власниками акцій
	HoldMinutes = 10,       -- щойно куплені акції дають бонус лише через 10 хвилин
	History = 120,          -- точок на графіку (по одній на тік)
}

function ZPH.StockCompany(id)
	for _, c in ipairs(ZPH.StockCfg.Companies) do
		if c.id == id then return c end
	end
end

-- рівень бонусу за кількістю акцій: index, tier (або 0, nil)
function ZPH.StockTier(shares)
	local idx, tier = 0, nil
	for i, t in ipairs(ZPH.StockCfg.Tiers) do
		if (shares or 0) >= t.shares then idx, tier = i, t end
	end
	return idx, tier
end

-- вартість купівлі n акцій (ціна росте з кожною акцією) і сума продажу (ціна падає + комісія)
function ZPH.StockBuyCost(price, n)
	local k = ZPH.StockCfg.Impact
	return math.ceil(n * price * (1 + k * n / 2))
end

function ZPH.StockSellValue(price, n)
	local cfg = ZPH.StockCfg
	local gross = n * price * math.max(0, 1 - cfg.Impact * n / 2)
	return math.floor(gross * (1 - cfg.SellFee / 100))
end

function ZPH.StockPerkText(company, pct)
	if not company then return "" end
	if company.perk == "cashback" then return pct .. "% cashback on lost bets" end
	return pct .. "% off in " .. (company.id == "market" and "Market" or "Shop")
end

