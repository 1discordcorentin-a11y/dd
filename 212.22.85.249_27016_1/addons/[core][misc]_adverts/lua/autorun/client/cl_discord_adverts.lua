-- oink.industries
-- lua source: addons/[core][misc]_adverts/lua/autorun/client/cl_discord_adverts.lua
local DISCORD_COLOR = Color(88, 101, 242)

---@type ((Color|string|"*rndply*")[])[]
local MESSAGES = {
	{
		Color(100, 255, 100) --[[@as Color]],
		"Заходите на ",
		DISCORD_COLOR,
		"дискорд",
		Color(100, 255, 100),
		" сервер: $$пиши в чат !ds$$",
	},
	{ "$$!ds    !ds    !ds    !ds    !ds    !ds    !ds    !ds    в чат$$" },
	{
		Color(255, 0, 0) --[[@as Color]],
		"АДМИН: ",
		Color(255, 255, 255) --[[@as Color]],
		"ВСЕ ЖИВО ПИШЕМ ",
		DISCORD_COLOR,
		"!ds",
	},
	{
		DISCORD_COLOR,
		"!dsinvite в чат",
		Color(255, 255, 255) --[[@as Color]],
		" <==",
		Color(255, 0, 255) --[[@as Color]],
		" Самые свежие новости",
	},
	{
		"{rnd_nick}",
		Color(255, 255, 255) --[[@as Color]],
		": го в дс, напиши $$!ds$$",
	},
	{
		Color(0, 255, 0),
		"Привязать свой ",
		DISCORD_COLOR,
		"дискорд",
		Color(0, 255, 0),
		" можно с помощью команды ",
		Color(100, 255, 100),
		"!link",
	},
	{
		color_white,
		"[[,,Написал !ds, перешёл по ссылке, стал успешен. Легко.`` (c) Json Стетхем]]",
	},
	{
		color_white,
		"[[,,Написал !ds, перешёл по ссылке, стал успешен. Легко.`` (c) {rnd_nick}]]",
	},
}

---@return Player
local function randomPly()
	local players = player.GetAll()
	local rndPly = players[1 + (math.Round(((CurTime() + LocalPlayer():Ping() / 1000) * #players) % #players))]

	return rndPly
end

---@return string?
local function randomNick()
	local rndPly = randomPly()

	if not IsValid(rndPly) then
		return nil
	end

	return rndPly:Nick()
end

timer.Create("DiscordAdvert", 100, 0, function()
	local template = MESSAGES[math.random(#MESSAGES)]
	local msg = {}

	for i, part in ipairs(template) do
		local rndNick = randomNick() or "АДМИН"

		if type(part) == "string" then
			---@diagnostic disable-next-line: iter-variable-reassign
			part = part:Replace("{url}", URL)
			part = part:Replace("{rnd_nick}", rndNick)
		end

		msg[i] = part
	end

	chat.AddText(unpack(msg))

	timer.Pause("DiscordAdvert")
end)

hook.Add("OnPlayerChat", "DiscordAdvert_Resume", function()
	timer.UnPause("DiscordAdvert")
end)

hook.Add("ChatText", "DiscordAdvert_Resume", function()
	timer.UnPause("DiscordAdvert")
end)

