-- oink.industries
-- lua source: lua/melon_commander/shared/gamerules.lua
MelonCommander.GameRulesDefaults = {
  StartingWater = 5000,
  CurrentAIProvider = "default",
  InstantBuild = false,
  BuildQueue = true,
  StartingUnitHealth = 5000,
  BuildHeight = 300.0,
  BannedUnits = {},
  EngineersCoexistingWithOutposts = false   
}

-- Global game rules that are changeable and are replicated to all clients.
MelonCommander.GameRules = MelonCommander.GameRules or {
  -- Players get this amount of water at the start of the game
  StartingWater = MelonCommander.GameRulesDefaults.StartingWater,

  -- Current AI logic provider for bots in this match.
  CurrentAIProvider = MelonCommander.GameRulesDefaults.CurrentAIProvider,

  -- Do players build stuff instantly?
  InstantBuild = MelonCommander.GameRulesDefaults.InstantBuild,

  -- Do players have build queue?
  BuildQueue = MelonCommander.GameRulesDefaults.BuildQueue,

  -- Starting unit max and initial health
  StartingUnitHealth = MelonCommander.GameRulesDefaults.StartingUnitHealth,

  -- Z distance from center of an outpost within which players can build
  BuildHeight = MelonCommander.GameRulesDefaults.BuildHeight,

  -- Players won't be able to build those units
  BannedUnits = table.Copy(MelonCommander.GameRulesDefaults.BannedUnits),

  -- Can engineer unit be built when outposts are on the map?
  EngineersCoexistingWithOutposts = MelonCommander.GameRulesDefaults.EngineersCoexistingWithOutposts
}

-- This is sent over wire from a host when they're trying to change the game rules.
MelonCommander.GameRulesPreferencesClass = {
  StartingWater = 0,
  CurrentAIProvider = "",
  InstantBuild = false,
  BuildQueue = false,
  StartingUnitHealth = 0,
  BuildHeight = 0,
  BannedUnits = {},
  EngineersCoexistingWithOutposts = false   
}

function MelonCommander.CopyPreferencesFromGameRules(rules)
  local prefs = MelonCommander.Utility.Table.Copy(MelonCommander.GameRulesPreferencesClass)
  prefs.StartingWater = rules.StartingWater
  prefs.CurrentAIProvider = rules.CurrentAIProvider
  prefs.InstantBuild = rules.InstantBuild
  prefs.BuildQueue = rules.BuildQueue
  prefs.StartingUnitHealth = rules.StartingUnitHealth
  prefs.BuildHeight = rules.BuildHeight
  prefs.BannedUnits = table.Copy(rules.BannedUnits)
  prefs.EngineersCoexistingWithOutposts = rules.EngineersCoexistingWithOutposts

  return prefs
end

function MelonCommander.CreateGameRulesPreferences()
  local prefs = MelonCommander.Utility.Table.Copy(MelonCommander.GameRulesPreferencesClass)
  prefs.StartingWater = MelonCommander.GameRulesDefaults.StartingWater
  prefs.CurrentAIProvider = MelonCommander.GameRulesDefaults.CurrentAIProvider
  prefs.InstantBuild = MelonCommander.GameRulesDefaults.InstantBuild
  prefs.BuildQueue = MelonCommander.GameRulesDefaults.BuildQueue
  prefs.StartingUnitHealth = MelonCommander.GameRulesDefaults.StartingUnitHealth
  prefs.BuildHeight = MelonCommander.GameRulesDefaults.BuildHeight
  prefs.BannedUnits = table.Copy(MelonCommander.GameRulesDefaults.BannedUnits)
  prefs.EngineersCoexistingWithOutposts = MelonCommander.GameRulesDefaults.EngineersCoexistingWithOutposts

  return prefs
end

