-- oink.industries
-- lua source: addons/[core]_experiments/lua/autorun/__ru_experiments.lua
local function load()
	CLib.IncludeWildcard({
		"ru_experiments/!telemetry/init_*.lua",
		"ru_experiments/!telemetry/*.lua",
	}, { absolute = true })

	for experimentId, state in pairs(RU_EXPERIMENTS) do
		if state ~= "cancelled" then
			---@type RuExperiments.State
			EXPERIMENT_STATE = state
			---@type integer
			EXPERIMENT_ID = experimentId

			local basePath = string.format("ru_experiments/%03d*/", experimentId)

			-- always include serverside for ru_telemetry_votes
			if state == "run" or SERVER then
				---@type RuTelemetry.Question
				EXPERIMENT_TELEMETRY = nil

				---@type CLib.IncludeWildcardOpts
				local opts = { absolute = true }

				if state ~= "run" then
					opts.dict = {}
					opts.defaultIncluder = CLib.IncludeServer
				end

				CLib.IncludeWildcard(basePath .. "!telemetry_sh.lua", opts)

				if type(EXPERIMENT_TELEMETRY) ~= "table" then
					error(
						"BUG: after include "
							.. basePath
							.. "!telemetry_sh.lua "
							.. "EXPERIMENT_TELEMETRY is not a table!"
					)
				end

				RuTelemetry.questions[experimentId] = EXPERIMENT_TELEMETRY

				---@type RuTelemetry.Question
				EXPERIMENT_TELEMETRY = nil
			end

			CLib.IncludeWildcard({
				basePath .. "init_*.lua",
				basePath .. "*.lua",
				basePath .. "*/init_*.lua",
				basePath .. "*/*.lua",
			}, { absolute = true })

			---@diagnostic disable-next-line: assign-type-mismatch
			EXPERIMENT_STATE = nil
			---@diagnostic disable-next-line: assign-type-mismatch
			EXPERIMENT_ID = nil
		end
	end
end

load()

concommand.Add(SERVER and "ru_experiments_reload_sv" or "ru_experiments_reload_cl", function(ply)
	if SERVER and IsValid(ply) and not ply:IsSuperAdmin() then
		return
	end

	if SERVER then
		BroadcastLua([[RunConsoleCommand"ru_experiments_reload_cl"]])
	end

	load()
end)

