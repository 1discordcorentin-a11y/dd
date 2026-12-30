-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/005_pvp-hp-ar-spawn-delay/!telemetry_sh.lua
EXPERIMENT_TELEMETRY = {
	topic = "Как повлияло это изменение баланса в PvP?",
	answers = {
		{ "Положительно", "+" },
		{ "Нет разницы", "=" },
		{ "Отрицательно", "-" },
	},
	changes = {
		{ "-", "спавн аптечек теперь только 1 аптечка в сек." },
		{ "-", "спавн брони теперь только 1 броня в 0.3 сек." },
	},
} --[[@as RuTelemetry.Question]]

