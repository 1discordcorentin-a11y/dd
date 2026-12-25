-- oink.industries
-- lua source: lua/zph/sh_config.lua
-- Phone Settings (редагуй під себе)
ZPH.Cfg = {
	-- Ранги (назви груп у нижньому регістрі) -> рівень
	Ranks = { moderator = 1, operator = 2, admin = 3, superadmin = 4 },
	RankNames = { [0] = "Player", [1] = "Moderator", [2] = "Operator", [3] = "Admin", [4] = "Superadmin" },

	-- Ліміти
	CallCooldown = 45,        -- сек. між викликами адміна
	ReportCooldown = 60,      -- сек. між скаргами
	ReportMaxTargets = 5,
	TransferMax = 1000000,    -- макс. переказ між гравцями
	UpgraderMinBet = 1,
	UpgraderMaxBet = 100000000,
	UpgraderMinChance = 5, -- відсоток, крок налаштовується нижче
	UpgraderMaxChance = 95, -- найбільший шанс виграшу
	UpgraderChanceStep = 5,
	StartingMoney = 10000,   -- стартовий баланс власної економіки телефона
	MaxMoney = 99999999999999, -- максимум балансу (~100 трлн; більше LuaJIT не запише точно)
	CurrencySymbol = "$",
	MaxBought = 6,            -- макс. куплених ентеті одночасно
	MaxInventoryItems = 100,  -- максимальна кількість предметів у телефонному інвентарі
	ShopMaxHealth = 5000,
	DuelMaxStake = 100000,
	DuelMaxRounds = 9,
	DuelAmmoPerRound = 240,
	DuelInviteSeconds = 30,
	DuelMaxSeconds = 300,
	DuelMinSpawnDistance = 700,
	DuelMaxSpawnDistance = 1800,
	DuelDefaultSpawnDistance = 1200,
	DuelCountdownSeconds = 3,

	-- Mog Battle (sv_mog / cl_app_mog)
	MogInviteSeconds = 30,     -- скільки висить виклик
	MogCooldown = 60,          -- сек. між батлами для одного гравця
	MogPairCooldown = 600,     -- той самий суперник дає/знімає очки не частіше
	MogRevealSeconds = 6,      -- скільки показується табличка + відлік до результату
	MogMarkSeconds = 180,      -- скільки висить плашка MOGED
	MogChancePerCategory = 8,  -- +% шансу за кожну виграну категорію
	MogMinChance = 10,
	MogMaxChance = 90,
	MogSound = "zph/mog_loud.mp3", -- нове ім'я, щоб клієнти не брали старий тихий файл з кешу
	-- драбина звань: points = перемоги - поразки (не нижче 0)
	MogTitles = {
		{ points = 0, name = "Unmogged Nobody", color = Color(150, 158, 175) },
		{ points = 1, name = "Mewing Rookie", color = Color(140, 200, 255) },
		{ points = 3, name = "Jawline Cadet", color = Color(90, 220, 160) },
		{ points = 6, name = "Certified Mogger", color = Color(255, 210, 80) },
		{ points = 10, name = "Chad", color = Color(255, 140, 60) },
		{ points = 18, name = "Gigachad", color = Color(255, 70, 90) },
		{ points = 30, name = "Holy Mogger", color = Color(255, 200, 40), holy = true },
	},
	-- пози: act = консольна команда "act <...>" у грі, anim = ACT_* для 3D-моделі в телефоні
	MogPoses = {
		{ id = "dance", name = "Dance", act = "dance", anim = "ACT_GMOD_TAUNT_DANCE" },
		{ id = "muscle", name = "Flex", act = "muscle", anim = "ACT_GMOD_TAUNT_MUSCLE" },
		{ id = "robot", name = "Robot", act = "robot", anim = "ACT_GMOD_TAUNT_ROBOT" },
		{ id = "cheer", name = "Cheer", act = "cheer", anim = "ACT_GMOD_TAUNT_CHEER" },
		{ id = "salute", name = "Salute", act = "salute", anim = "ACT_GMOD_TAUNT_SALUTE" },
		{ id = "laugh", name = "Laugh", act = "laugh", anim = "ACT_GMOD_TAUNT_LAUGH" },
		{ id = "pers", name = "Persistence", act = "pers", anim = "ACT_GMOD_TAUNT_PERSISTENCE" },
		{ id = "zombie", name = "Zombie", act = "zombie", anim = "ACT_GMOD_GESTURE_TAUNT_ZOMBIE" },
	},
	ChainMaxReward = 20000,   -- стеля нагороди для серій квестів
	DailyQuestCount = 3,      -- скільки щоденних квестів видається на день (випадково з пулу, щодня нові)
	MaxQuestReward = 10000000,
	AllowGoto = false,        -- кнопка "телепорт до гравця" після прийняття виклику (для staff)
	ForbesHidden = { "midex777" }, -- ці ніки не показуються у Forbes (регістр неважливий)

	-- Кілер (Hitman): замовлення на гравця
	HitMinReward = 1000,
	HitMaxReward = 1000000,
	HitExpireMinutes = 60,    -- скільки висить незайняте замовлення (потім гроші повертаються замовнику)
	HitTakeMinutes = 10,      -- скільки часу має кілер після прийняття замовлення
	HitMaxOpenPerClient = 3,  -- макс. активних замовлень від одного гравця

	-- Messages / Telegram
	MsgMaxLength = 300,
	MsgKeepPerChat = 200,     -- скільки останніх повідомлень зберігати в одному чаті

	-- Спавн
	ShopBlockSpawnMenu = true, -- true = те, що продається в телефоні, гравці (нижче admin) не можуть безкоштовно взяти з Q-меню
	MidexPhoto = "zph/crypto/midex.jpg", -- фото Мідекса (materials/zph/crypto/midex.jpg)

	-- Питання (Questions)
	QuizCreateLevel = 4,      -- хто може ставити питання (4 = superadmin)
	QuizReviewLevel = 3,      -- хто отримує відповіді і вирішує Yes/No (3 = admin і вище)
	QuizMaxReward = 1000000,  -- макс. нагорода за одне питання
	QuizMaxAttempts = 3,      -- скільки разів гравець може відповісти на одне питання

	-- Крипто-біржа
	CryptoTicker = "ZHK",     -- стара монета (лишилась однією з монет біржі)
	CryptoFeePercent = 1,     -- комісія при купівлі/продажу монет і відкритті позиції (% від розміру), %
	CryptoNoiseSeconds = 30,  -- як часто курс трохи "тремтить"
	CryptoNoisePercent = 0.3, -- макс. дрібна зміна за тремтіння, %
	CryptoStepMinutes = 20,   -- великий крок курсу (про нього пишуть інсайдери)
	CryptoEventMinutes = 120, -- раз на скільки хвилин (±20) стається крах/памп однієї монети
	CryptoMaxPositions = 5,   -- макс. відкритих позицій з плечем на гравця
	CryptoMinMargin = 100,
	CryptoMaxMargin = 50000000,
	CryptoLeverages = { 2, 5, 10 },
	CryptoLiquidation = 0.9,  -- позиція ліквідується, коли втрачено 90% застави
	-- Монети біржі: step = мін/макс зміна за великий крок, %; stable = майже не рухається
	-- img = стандартне фото монети: обличчя Мідекса в стилі логотипа справжньої крипти (MDX = біткоїн, TSE = ефір...)
	-- генератор: C:\claude\midex_coin_avatars.py
	CryptoCoins = {
		{ ticker = "MDX",  name = "MidexCoin",      base = 60000,   step = { 3, 8 },  col = Color(247, 147, 26), img = "zph/crypto/coin_mdx.jpg" },
		{ ticker = "KLC",  name = "KleinerCash",    base = 400,     step = { 4, 10 }, col = Color(141, 198, 63), img = "zph/crypto/coin_klc.jpg" },
		{ ticker = "TSE",  name = "Tsutsikereum",   base = 3000,    step = { 3, 9 },  col = Color(98, 126, 234), img = "zph/crypto/coin_tse.jpg" },
		{ ticker = "ZHK",  name = "Zhekich Coin",   base = 100,     step = { 3, 9 },  col = Color(124, 77, 255), img = "zph/crypto/coin_zhk.jpg" },
		{ ticker = "KNB",  name = "Kleinance Coin", base = 600,     step = { 3, 8 },  col = Color(240, 185, 11), img = "zph/crypto/coin_knb.jpg" },
		{ ticker = "JSOL", name = "JFTSolana",      base = 150,     step = { 4, 11 }, col = Color(153, 69, 255), img = "zph/crypto/coin_jsol.jpg" },
		{ ticker = "XRPK", name = "Ripplik",        base = 0.6,     step = { 4, 11 }, col = Color(35, 41, 47), img = "zph/crypto/coin_xrpk.jpg" },
		{ ticker = "ADJ",  name = "CardanJFT",      base = 0.45,    step = { 4, 11 }, col = Color(0, 51, 173), img = "zph/crypto/coin_adj.jpg" },
		{ ticker = "DDG",  name = "DanysDoge",      base = 0.15,    step = { 5, 14 }, col = Color(194, 166, 51), img = "zph/crypto/coin_ddg.jpg" },
		{ ticker = "TONC", name = "Tonchik",        base = 5,       step = { 4, 11 }, col = Color(0, 152, 234), img = "zph/crypto/coin_tonc.jpg" },
		{ ticker = "PDOT", name = "PolkaDanys",     base = 7,       step = { 4, 12 }, col = Color(230, 0, 122), img = "zph/crypto/coin_pdot.jpg" },
		{ ticker = "LTM",  name = "LiteMidex",      base = 80,      step = { 3, 9 },  col = Color(52, 93, 157), img = "zph/crypto/coin_ltm.jpg" },
		{ ticker = "TRTS", name = "TronTsutsik",    base = 0.12,    step = { 4, 10 }, col = Color(235, 0, 41), img = "zph/crypto/coin_trts.jpg" },
		{ ticker = "SHK",  name = "ShibaKleiner",   base = 0.00002, step = { 6, 16 }, col = Color(255, 161, 9), img = "zph/crypto/coin_shk.jpg" },
		{ ticker = "PEPK", name = "PepeKleiner",    base = 0.00001, step = { 7, 18 }, col = Color(77, 160, 60), img = "zph/crypto/coin_pepk.jpg" },
		{ ticker = "USDM", name = "TetherMidex",    base = 1,       stable = true,    col = Color(38, 161, 123), img = "zph/crypto/coin_usdm.jpg" },
	},
	-- Мемкоїни гравців
	MemeCreatePrice = 200000,
	MemeSupply = 1000000000,  -- монет у коїна: половина творцю, половина в пулі
	MemePoolValue = 200000,   -- скільки $ коштує викупити весь пул (від цього рахується крива ціни; далі можна купувати без стелі)
	MemeIcons = { "coin", "star", "flag", "target", "swords", "shield", "bell", "crypto", "car", "flask", "hammer", "wind" },
	MemeColors = {
		Color(255, 69, 58), Color(255, 159, 10), Color(255, 214, 10), Color(48, 209, 88), Color(100, 210, 255),
		Color(10, 132, 255), Color(94, 92, 230), Color(191, 90, 242), Color(255, 55, 95), Color(142, 142, 147),
	},

	-- MidexKombat (тапалка)
	KombatRate = 1000,        -- скільки кобматів = $1 (виплата в MDX за курсом)
	KombatDailyUsd = 20000,   -- макс. обмін на день, $
	KombatMaxTaps = 30,       -- макс. тапів за секунду, решта не рахується
	KombatPassiveHours = 3,   -- пасивний дохід накопичується максимум стільки годин

	-- Settings великого пальця (підлаштуй під свою модель рук через консоль zph_thumb_gain)
	-- Аліаси зброї: який клас реально вбиває (арбалет вбиває болтом тощо)
	WeaponAlias = {
		weapon_crossbow = { "weapon_crossbow", "crossbow_bolt" },
		weapon_frag = { "weapon_frag", "npc_grenade_frag" },
		weapon_rpg = { "weapon_rpg", "rpg_missile" },
		weapon_ar2 = { "weapon_ar2", "prop_combine_ball" },
	},

	WeaponPresets = {
		"", "weapon_crossbow", "weapon_crowbar", "weapon_pistol", "weapon_357",
		"weapon_smg1", "weapon_ar2", "weapon_shotgun", "weapon_frag", "weapon_rpg", "weapon_stunstick",
	},
	WeaponNames = {
		[""] = "Any weapon", weapon_crossbow = "Crossbow", weapon_crowbar = "Crowbar",
		weapon_pistol = "Pistol", weapon_357 = ".357 Magnum", weapon_smg1 = "SMG1",
		weapon_ar2 = "AR2 (Pulse Rifle)", weapon_shotgun = "Shotgun", weapon_frag = "Grenade",
		weapon_rpg = "RPG", weapon_stunstick = "Stun Stick",
	},

	ReportReasons = {
		"RDM / mass killing", "Roleplay rule violation", "Cheating", "Harassment / toxic behavior",
		"Advertising / spam", "Prop abuse / blocking", "Other",
	},

	Wallpapers = { "Celosia", "Celosia Blue", "18 Pro Silver", "18 Pro Glacier", "18 Pro Black", "18 Pro Burgundy", "Sky", "Shadow", "Halo", "Dusk",
		-- живі (cl_live_walls.lua)
		"Aurora", "Bokeh", "Night Sky", "Waves" },

	KindCategory = {
		hp = "Health", armor = "Armor", ammo = "Ammo", weapon = "Weapons",
		entity = "Entities", prop = "Props", npc = "NPCs", vehicle = "Vehicles", noclip = "Timed powers",
	},

	-- Quests, які створюються при першому запуску (далі їх редагують супер-адміни в телефоні)
	DefaultQuests = {
		{ title = "Play on the server for 30 minutes", title_next = "Play for another 30 minutes", kind = "chain", goal = "playtime", amount = 30, reward = 1500, bonus = 500 },
		{ title = "Kill 10 players with a crossbow", kind = "daily", goal = "kill", weapon = "weapon_crossbow", amount = 10, reward = 6000 },
		{ title = "Kill 5 players with a crowbar", kind = "daily", goal = "kill", weapon = "weapon_crowbar", amount = 5, reward = 3500 },
		{ title = "Kill 5 players with an SMG1", kind = "daily", goal = "kill", weapon = "weapon_smg1", amount = 5, reward = 4000 },
	},
	-- Пул щоденних квестів: щодня з нього випадково обираються DailyQuestCount штук
	DefaultDailyPool = {
		{ title = "Kill 3 players with a pistol", goal = "kill", weapon = "weapon_pistol", amount = 3, reward = 3000 },
		{ title = "Kill 3 players with a shotgun", goal = "kill", weapon = "weapon_shotgun", amount = 3, reward = 3500 },
		{ title = "Kill 3 players with a .357 Magnum", goal = "kill", weapon = "weapon_357", amount = 3, reward = 4000 },
		{ title = "Kill 5 players with an AR2", goal = "kill", weapon = "weapon_ar2", amount = 5, reward = 4500 },
		{ title = "Kill 15 NPCs", goal = "killnpc", amount = 15, reward = 3000 },
		{ title = "Survive for 20 minutes without dying", goal = "survive", amount = 20, reward = 4000 },
		{ title = "Play for 60 minutes today", goal = "playtime", amount = 60, reward = 3500 },
		{ title = "Spend $10,000", goal = "spend", amount = 10000, reward = 2500 },
		{ title = "Earn $20,000", goal = "earn", amount = 20000, reward = 4000 },
	},
	DefaultWeeklyQuests = {
		{ title = "Play on the server for 2 hours", kind = "weekly", goal = "playtime", amount = 120, reward = 7000 },
		{ title = "Kill 25 players this week", kind = "weekly", goal = "kill", amount = 25, reward = 12000 },
	},

	-- Shop за замовчуванням (адміни додають решту через Q-меню)
	DefaultShop = {
		{ kind = "hp", class = "hp25", name = "+25 HP", price = 1500, amount = 25 },
		{ kind = "hp", class = "hp50", name = "+50 HP", price = 2800, amount = 50 },
		{ kind = "hp", class = "hp100", name = "Full Heal", price = 5000, amount = 100 },
		{ kind = "hp", class = "hp1000", name = "+1000 HP", price = 10000, amount = 1000 },
		{ kind = "armor", class = "ar50", name = "+50 Armor", price = 3000, amount = 50 },
		{ kind = "armor", class = "ar100", name = "Full Armor", price = 5500, amount = 100 },
		{ kind = "entity", class = "item_healthkit", name = "Health Kit", price = 1200, icon = "entities/item_healthkit.png" },
		{ kind = "entity", class = "item_battery", name = "Armor Battery", price = 1500, icon = "entities/item_battery.png" },
		{ kind = "weapon", class = "weapon_crowbar", name = "Crowbar", price = 1500, icon = "entities/weapon_crowbar.png" },
		{ kind = "weapon", class = "weapon_pistol", name = "Pistol", price = 4000, icon = "entities/weapon_pistol.png" },
		{ kind = "weapon", class = "weapon_smg1", name = "SMG1", price = 15000, icon = "entities/weapon_smg1.png" },
		{ kind = "weapon", class = "weapon_crossbow", name = "Crossbow", price = 20000, icon = "entities/weapon_crossbow.png" },
		{ kind = "weapon", class = "weapon_frag", name = "Grenade", price = 8000, icon = "entities/weapon_frag.png" },
		{ kind = "ammo", class = "Pistol", name = "Pistol Ammo x50", price = 800, amount = 50 },
		{ kind = "ammo", class = "SMG1", name = "SMG1 Ammo x90", price = 1500, amount = 90 },
		{ kind = "ammo", class = "XBowBolt", name = "Crossbow Bolts x6", price = 1800, amount = 6 },
	},
}

