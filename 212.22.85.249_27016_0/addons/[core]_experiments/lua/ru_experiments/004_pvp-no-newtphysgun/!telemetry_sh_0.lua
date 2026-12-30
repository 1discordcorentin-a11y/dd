-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/004_pvp-no-newtphysgun/!telemetry_sh.lua
EXPERIMENT_TELEMETRY = {
	topic = "Как повлиял запрет ньютоновского физгана в PvP?",
	answers = {
		{ "Положительно", "+" },
		{ "Нет разницы", "=" },
		{ "Отрицательно", "-" },
	},
	changes = {
		{ "-", "ньютоновский физган нельзя взять в PvP 5 сек. после получения урона" },
		{ "-", "при получении урона с физганом в руках переключает на предыдущее оружие" },
	},
} --[[@as RuTelemetry.Question]]

