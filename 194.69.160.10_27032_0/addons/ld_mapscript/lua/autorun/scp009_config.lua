-- oink.industries
-- lua source: addons/ld_mapscript/lua/autorun/scp009_config.lua
-- SCP-009 Red Ice Made by Tyrex --
-- https://steamcommunity.com/id/tyrex_de/ --
-- Made for the Community of ShadowFall334´s SCP Maps --

-- HERE YOU CAN CHANGE STUFF :) --

SCP009_CONFIG = {} -- LEAVE AS IT IS --

SCP009_CONFIG.MaxCharges = 3 -- Self Explaining --
SCP009_CONFIG.PlantingTime = 5 -- Self Explaining --
SCP009_CONFIG.BurnDuration = 7 -- Self Explaining --
SCP009_CONFIG.InfectionDamage = 2 -- Self Explaining --
SCP009_CONFIG.InfectionInterval = 2 -- Self Explaining --
SCP009_CONFIG.MaxStages = 30 -- Self Explaining --
SCP009_CONFIG.SpreadDistance = 20 -- Self Explaining --

SCP009_CONFIG.ProtectedModels = { -- Self Explaining --
    ["models/cyox/scpu/scientist_hazmat.mdl"] = true,
    ["models/player/cod_ghost/hazmatchik/hazmat_pm.mdl"] = true,
    ["models/zoom/atc_hazmat_model.mdl"] = true
}

SCP009_CONFIG.ProtectedJobs = { -- Self Explaining --
    "TEAM_SCP999", "TEAM_SCP131", "TEAM_SCP173", 
    "TEAM_SCP096", "TEAM_STAFF", "TEAM_ROBOT"
}
-- Limites serveur des statues contagieuses (nombre et secondes).
SCP009_CONFIG.MaxStatues = 32
SCP009_CONFIG.StatueLifetime = 600

