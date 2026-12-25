-- oink.industries
-- lua source: lua/melon_commander/client/player.lua
MelonCommander.LocalPlayerPreferences = MelonCommander.LocalPlayerPreferences or MelonCommander.CreatePlayerPreferences()

function MelonCommander.ActualizeLocalPlayerPreferences()
  local ply = MelonCommander.GetLocalPlayer()
  if ply == nil then return end

  MelonCommander.LocalPlayerPreferences = MelonCommander.CopyPreferencesFromPlayer(ply)
end

function MelonCommander.GetLocalPlayer()
  local enginePlayer = LocalPlayer()
  local ply, identifier = MelonCommander.GetPlayerFromEngine(enginePlayer)
  return ply, identifier
end

function MelonCommander.ReplicateLocalPlayerPreferences()
  net.Start(MelonCommander.Net.PreferencesNetMessage)
  net.WriteBool(false)
  net.WriteString("")
  net.WriteTable(MelonCommander.LocalPlayerPreferences)
  net.SendToServer()
end

function MelonCommander.ReplicateOtherPlayerPreferences(plyIdentifier, newPreferences)
  net.Start(MelonCommander.Net.PreferencesNetMessage)
  net.WriteBool(true)
  net.WriteString(plyIdentifier)
  net.WriteTable(newPreferences)
  net.SendToServer()
end

