-- oink.industries
-- lua source: addons/[core][ui]_server_watermark/lua/autorun/sh_server_watermark.lua
CLib.Require("surface/fonts")

if SERVER then
	return
end

local rus_enable_watermark = CreateClientConVar("rus_enable_watermark", "1", true, false)

---@param min integer
---@param max integer
---@return integer
local function randint(suffix, min, max)
	local addSeed = math.Round(((CurTime() * 1000) - LocalPlayer():Ping()) / 30000)

	return math.Round(util.SharedRandom("ServerWatermark_" .. suffix, min, max, addSeed)) --[[@as integer]]
end

---@return string
local function randPlyNick()
	return player.GetAll()[randint("player", 1, player.GetCount())]:Nick()
end

---@param text string
---@return fun(): string
local function textRandPly(text)
	return function()
		return text:Replace("{nick}", randPlyNick())
	end
end

---@type string|fun(): string
local TEXT = {
	"Русский сервер",
	"РуZZкий SерVер",
	"Русская правда. Подписаться: " .. game.GetIPAddress(),
	"Почему ты слышишь этот текст?",
	"СРОЧНО ВСЕМ НАПИСАТЬ !ds В ЧАТ",
	"Кто против - пидор.",
	"блять",
	"прочитай чай",
	game.GetIPAddress(),
	GetHostName(),
	"lua_run_cl while true do end",
	"Server FPS: ± нормально",
	"Tickrate: держится на молитвах",
	"вставить текст",
	"Трогать кнопки разрешается",
	"Бесплатный воздух включён",
	"админ наблюдает",
	textRandPly("{nick} наблюдает за вами."),
	function()
		return "Ваш ник: " .. LocalPlayer():Nick()
	end,
	"не ешь пропы",
	"rulez4ever.narod.ru",
	"Официальный сайт russianserver.ucoz.ru этого проекта гарис мод",
	"Эта система на экране написано Claude Fable 5.1",
	"Вы играете в Garry's Mod",
	function()
		return string.format("текущее разрешение экрана: %dx%d", ScrW(), ScrH())
	end,
	"Сервер спонсируется семечками от мартина",
	"Нажмите кнопку.",
	"segmentation fault (core dumped)",
	textRandPly("{nick} пидор!"),
	"надпись поехала",
	"Для продолжения нажмите любую клавишу на клавиатуре...",
	"Новое задание: поставьте русский флаг!",
	"текст сгенериро基因 нейросе利用神经网络 deepseek v4 （快速地）",
	"Съешь этих французских булок да выпей чаю",
	"Это игровой режим sandbox",
	"ХЕнтай бесплатно",
	"PROTIP: чтобы ходить зажмите W на клавиатуре",
	"шоколад ни в чем не виноват",
	"Press any key to continue...",
	function()
		return string.format(
			"Обезврежены пропы (%d) игрока %s",
			randint("rndprop", 5, 228),
			randPlyNick()
		)
	end,
	game.GetMap(),
	"БЫСТРЫЕ ПАКЕТЫ ОТПРАВЛЕНЫ НА СЕРВЕР УСПЕШНО",
	'Новое задание: спамьте в чат "это лудшый сервер в гмод"',
	"я надпись, а ты кто?",
	"мяу :3",
	"76561198051510017",
	textRandPly("{nick} ЕБАТЬ ТЫ ГРОМКИЙ ИДИ нахуй"),
	"Вы можете купить тут рекламу.",
	textRandPly("{nick} выкеинь свою микроволновку в окно"),
	"опыт в шутерах и симуляторах может пригодиться операторам БПЛА.",
	function()
		return string.format(
			"%s попытался спамить энтитями! Ему запрещено спавнить %d.%d сек.",
			randPlyNick(),
			randint("rnd1", 1, 59),
			randint("rnd2", 0, 9)
		)
	end,
	"А нахрена это вообще нужно?",
	"почему нет.",
	"соси хуй =]",
	"не пишите в чат /взломать",
	"ты смотришь на надпись, а я смотрю на тебя через веб камеру.",
	"этот мир сендбокс развлекай себя сам",
	"Для игроков с плохим сетапом - есть настройки на сервере",
	"Вы играете в горимод",
	"!!! ВЫ ПОДЕРГАЕТЕСЬ ГОРЕНИЮ - СРОЧНО ОБНОВИТЕ ИГРУ !!!",
	"позвони димке.",
	"Отдавай яблоки у тебя больше",
	textRandPly("Сообщение от {nick}: а делюкс выше чем креатив?"),
	function()
		return string.format("Ты бессмертен %d.%d сек.", randint("rnd1", 1, 59), randint("rnd2", 0, 9))
	end,
	"логики не существует",
	textRandPly(
		'"мне похуй холодный или горячий главное чтоб не онемевший" (c) {nick}'
	),
	textRandPly(
		"важная информация: {nick} самый главный фурри на сервере :3"
	),
	"бессмертие отключено.",
	"ASHFD",
	"форматирование жёсткого диска, не выключай компьютер...",
	textRandPly("{nick} очень злой"),
	"я бедный албанский вирус, пожалуйста сами удалите какой то важный файл, спасибо",
	"Слава России!",
	textRandPly("{nick} как у тебя дела?"),
	'написать сюда текст можно написав "я г (*ваше сообщение*) ей"',
	textRandPly("{nick} сдвигает метареальность"),
	textRandPly("а как {nick} вы бесмертный"),
	textRandPly("вы {nick} где скажите куда идти"),
	"создатель сервера Владимир Владимирович Путин",
	textRandPly("{nick} нахуя ты спавнишь такие большие пропы"),
	"у тебя комплекс маленького члена?",
	"Бля может тоже подрочить а вдруг понравится",
	"НА ГЕЙ ПОРНО В НОЯБРЕ МОЖНО ДРОЧИТЬ",
	"Сейчас играет: The Living Tombstone - Fnaf 1 original song",
	textRandPly("{nick}{nick}{nick}{nick}"),
	"че думаете про фнаф 6?",
	"спавн можно поставить с помощью !sethome",
	"НАЖМИ КНОПКУ E  ТОГДА ТЫ СЯДЕШЬ В МАШИНУ ЖИП ДРАНДУЛЕТ",
	"НАЖМИ КНОПКУ НА РУСКУЮ И АНГЛИСКУЮ E У",
	function()
		return "Вы, "
			.. LocalPlayer():Nick()
			.. " в данный момент находитесь на службе по контракту."
	end,
	"Сейчас играет: музыка про секс",
	"сиськи письки жопки секс",
	"где розовый админ?",
	"админы хуесосы",
	"админы прапогаендист путинские",
	textRandPly("!!! {nick} НЕ АДМИН !!!"),
	"мне кажется лучше добавить вход по паспорту...",
	"ты тоже видишь то что я вижу? пиздец.",
	"// ХВАТИТ ПОЗОРИТЬСЯ, ПОДПИСЫВАЙТЕСЬ НА t.me/alex_urolog",
	textRandPly("{nick} надо мод сюда добавить на порнуху"),
	"Стоп, что это за игра? Мочу игроков направо и налево и... это безумно кайфово. Звук выстрелов, отдача, хаос - идеально.",
	function()
		return "FPS где-то " .. 1 / RealFrameTime()
	end,
	"Внимание! На сервере присутствуют ФУРРИ!",
	"Внимание! На сервере присутствует убийство, матюки и голые сиськи",
	textRandPly("{nick} ГЛАВНАЯ ПИКМИ СЕРВЕРА"),
	textRandPly("админы напишите /ban {nick} 1h NonRP+FearRP"),
	textRandPly("{nick} еще раз убьеш ебало сломаю"),
	"ГДЕ ИВАН",
	"это игра в виде писочнице видоигры халф лайф 2 и оно держитса уже 20 ЛЕТ",
	"у меня вопрос почему какой то пятилетний пацан с создателем?",
}

local POS = {
	{ x = 0, y = 0, ax = TEXT_ALIGN_LEFT, ay = TEXT_ALIGN_TOP },
	{ x = ScrW(), y = 0, ax = TEXT_ALIGN_RIGHT, ay = TEXT_ALIGN_TOP },
	{ x = 0, y = ScrH(), ax = TEXT_ALIGN_LEFT, ay = TEXT_ALIGN_BOTTOM },
	{ x = ScrW(), y = ScrH(), ax = TEXT_ALIGN_RIGHT, ay = TEXT_ALIGN_BOTTOM },

	{ x = ScrW() / 2, y = 0, ax = TEXT_ALIGN_CENTER, ay = TEXT_ALIGN_TOP },
	{ x = ScrW() / 2, y = ScrH(), ax = TEXT_ALIGN_CENTER, ay = TEXT_ALIGN_BOTTOM },
	{ x = 0, y = ScrH() / 2, ax = TEXT_ALIGN_LEFT, ay = TEXT_ALIGN_CENTER },
	{ x = ScrW(), y = ScrH() / 2, ax = TEXT_ALIGN_RIGHT, ay = TEXT_ALIGN_CENTER },
}

---@type integer?
local prevTextIdx = nil
---@type string?
local prevText = nil

---@type number, number
local curX, curY = 0, 0

hook.Add("PostRenderVGUI", "ServerWatermark", function()
	local screenshooting = render.IsTakingScreenshot()

	if not screenshooting and not rus_enable_watermark:GetBool() then
		return
	end

	local lp = LocalPlayer()

	if not IsValid(lp) then
		return
	end

	local textIdx = randint("Text", 1, #TEXT)
	local posIdx = randint("Pos", 1, #POS)

	local pos = POS[posIdx]

	local text

	if prevTextIdx == textIdx then
		text = prevText
	else
		text = TEXT[textIdx]

		if type(text) == "function" then
			text = text()
		end

		prevText = text
		prevTextIdx = textIdx
	end

	local color = HSVToColor(((CurTime() * 12) % 360), 1, 1)

	if screenshooting then
		curX = pos.x
		curY = pos.y
	else
		color.a = 80 + (math.ease.InExpo(math.sin((CurTime() * 1) % math.tau)) * 120)

		local ratio = ScrW() / ScrH()
		local mulX = math.Clamp(math.abs(curX - pos.x), 10, 400)
		local mulY = math.Clamp(math.abs(curY - pos.y), 10, 400)

		curX = math.Approach(curX, pos.x, FrameTime() * mulX * ratio)
		curY = math.Approach(curY, pos.y, FrameTime() * mulY)
	end

	draw.SimpleText(text, surface.QuickFont("Roboto Regular", ScreenScale(7)), curX, curY, color, pos.ax, pos.ay)
end)

