-- oink.industries
-- lua source: addons/[core]_experiments/lua/_early/post_init/experiments.lua
AddCSLuaFile()

---@alias RuExperiments.State
---| "cancelled"
---| "run"
---| "done"

RU_EXPERIMENT_001_PVP_CHANGES = "cancelled"
RU_EXPERIMENT_002_PVP_CHANGES = "done"
RU_EXPERIMENT_003_BUILD_MODE_ASK = "done"
RU_EXPERIMENT_004_PVP_NO_NEWTPHYSGUN = "run"
RU_EXPERIMENT_005_PVP_HP_AR_SPAWN_DELAY = "run"
RU_EXPERIMENT_006_TACTICAL_INSERTION_INSTEAD_OF_HOME = "done"

---@type { [integer]: RuExperiments.State }
RU_EXPERIMENTS = {
	[1] = RU_EXPERIMENT_001_PVP_CHANGES,
	[2] = RU_EXPERIMENT_002_PVP_CHANGES,
	[3] = RU_EXPERIMENT_003_BUILD_MODE_ASK,
	[4] = RU_EXPERIMENT_004_PVP_NO_NEWTPHYSGUN,
	[5] = RU_EXPERIMENT_005_PVP_HP_AR_SPAWN_DELAY,
	[6] = RU_EXPERIMENT_006_TACTICAL_INSERTION_INSTEAD_OF_HOME,
}

