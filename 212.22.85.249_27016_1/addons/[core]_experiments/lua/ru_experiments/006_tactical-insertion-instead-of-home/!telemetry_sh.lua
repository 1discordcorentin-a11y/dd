-- oink.industries
-- lua source: addons/[core]_experiments/lua/ru_experiments/006_tactical-insertion-instead-of-home/!telemetry_sh.lua
EXPERIMENT_TELEMETRY = {
	topic = "Tactical Insertion лучше чем !sethome?",
	answers = {
		{ "Да", "+" },
		{ "Похуй", "=" },
		{ "Нет", "-" },
	},
	changes = {
		{ "-", "!sethome" },
		{ "#", "Tactical insertion" },
		{ "//", "(это оригинальный personal spawn pad)" },
		{ "//", "Позволяет установить точку возрождения" },
		{ "//", "Можно уничтожить с помощью урона" },
		{ "+", "Доступно всем игрокам" },
		{ "-", "Можно уничтожить ТОЛЬКО ПУЛЯМИ" },
	},
} --[[@as RuTelemetry.Question]]

if SERVER and EXPERIMENT_STATE == "run" then
	local EXPERIMENT_ID = EXPERIMENT_ID

	hook.Add("PlayerSwitchWeapon", "RU_Experiment006_Ask", function(ply, _, new)
		if IsValid(new) and new:GetClass() == "seal6-tac-insert" then
			RuTelemetry:delayAsk(300, ply, EXPERIMENT_ID)
		end
	end)

	---@param ply Player
	hook.Add("PAM_PlayerGroupChanged", "RU_Experiment006_Ask", function(ply)
		if IsValid(ply) and PAM:hasPermission(ply, "sethome") then
			RuTelemetry:delayAsk(300, ply, EXPERIMENT_ID)
		end
	end)
end

