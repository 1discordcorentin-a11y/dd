-- oink.industries
-- lua source: lua/melon_commander/shared/player.lua
-- List of players in the game. Holds all player data.
MelonCommander.Players = MelonCommander.Players or {}

MelonCommander.NoAlliance = -1
MelonCommander.RandomStartingPosition = "!!RANDOM!!"

MelonCommander.PlayerInformationClass = {
  Color = Color(255, 255, 255, 255),

  -- Players with the same alliance are considered allies and their units don't attack each other.
  Alliance = MelonCommander.NoAlliance,

  -- Current cash of the player
  Water = 0,

  -- Income of the player
  WaterPerSecond = 0,

  -- Observers can't interact with the game world and play, but can check out unit info
  IsObserver = false,

  -- Is this a bot?
  IsBot = false,

  -- Faction of the player
  Faction = "",

  -- Name of the starting position in the world
  StartingPosition = MelonCommander.RandomStartingPosition,

  -- Does the player only want to observe the match?
  WantObserver = false,

  BuildQueue = {}
}

-- This is sent over wire from each player when they're trying to change their preferences.
MelonCommander.PlayerPreferencesClass = {
  Color = Color(255, 255, 255, 255),
  Alliance = MelonCommander.NoAlliance,
  Faction = "",
  StartingPosition = MelonCommander.RandomStartingPosition,
  WantObserver = false
}

function MelonCommander.CopyPreferencesFromPlayer(ply)
  local prefs = MelonCommander.Utility.Table.Copy(MelonCommander.PlayerPreferencesClass)
  prefs.Color = ply.Color:Copy()
  prefs.Alliance = ply.Alliance
  prefs.Faction = ply.Faction
  prefs.StartingPosition = ply.StartingPosition
  prefs.WantObserver = ply.WantObserver

  return prefs
end

function MelonCommander.CreatePlayerPreferences()
  local prefs = MelonCommander.Utility.Table.Copy(MelonCommander.PlayerPreferencesClass)
  prefs.Faction = MelonCommander.Expansions.Base.Faction.Vanilla
  prefs.Color = MelonCommander.Utility.Color.Random()

  return prefs
end

function MelonCommander.CreatePlayer()
  local ply = MelonCommander.Utility.Table.Copy(MelonCommander.PlayerInformationClass)
  ply.Faction = MelonCommander.Expansions.Base.Faction.Vanilla
  ply.Color = MelonCommander.Utility.Color.Random()
  
  return ply
end

function MelonCommander.GetPlayerFromEngine(enginePlayer)
  if not IsValid(enginePlayer) then return nil, nil end

  local identifier = MelonCommander.GetPlayerIdentifierFromEngine(enginePlayer)
  if identifier == nil then return nil, nil end
  
  local ply = MelonCommander.Players[identifier]
  if ply == nil then return nil, nil end

  return ply, identifier
end

function MelonCommander.GetPlayerIdentifierFromEngine(enginePlayer)
  if not IsValid(enginePlayer) then return nil end

  return enginePlayer:SteamID()
end

function MelonCommander.GetEnginePlayerFromIdentifier(plyIdentifier)
  local result = player.GetBySteamID(plyIdentifier)
  if isbool(result) then return nil end

  return result
end

function MelonCommander.IsPlayerActive(ply)
  if ply == nil then return false end

  return not ply.IsObserver
end

function MelonCommander.IsSameAlliance(allianceA, allianceB)
  if allianceA == MelonCommander.NoAlliance or allianceB == MelonCommander.NoAlliance then
    return false
  end

  return allianceA == allianceB
end

function MelonCommander.IsAlly(playerA, playerB)
  return MelonCommander.IsSameAlliance(playerA.Alliance, playerB.Alliance)
end

function MelonCommander.AllianceToString(alliance)
  if alliance == MelonCommander.NoAlliance then
    return "No alliance"
  end

  return tostring(alliance)
end

function MelonCommander.StartingPositionToString(position)
  if position == MelonCommander.RandomStartingPosition then
    return "Random"
  end

  return position
end

function MelonCommander.IsStartingPositionTaken(name)
  if name == MelonCommander.RandomStartingPosition then return false end

  for k, v in pairs(MelonCommander.Players) do
    if v.WantObserver then continue end
    if v.StartingPosition == name then return true end
  end

  return false
end

function MelonCommander.DoesPlayerExist(id)
  return MelonCommander.Players[id] ~= nil
end
