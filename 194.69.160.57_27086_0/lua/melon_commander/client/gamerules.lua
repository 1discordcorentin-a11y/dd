-- oink.industries
-- lua source: lua/melon_commander/client/gamerules.lua
MelonCommander.GameRulesPreferences = MelonCommander.GameRulesPreferences or MelonCommander.CreateGameRulesPreferences()

function MelonCommander.ActualizeGameRulesPreferences()
  MelonCommander.GameRulesPreferences = MelonCommander.CopyPreferencesFromGameRules(MelonCommander.GameRules)
end

function MelonCommander.ReplicateGameRulesPreferences()
  net.Start(MelonCommander.Net.ModifyGameRulesNetMessage)
  net.WriteTable(MelonCommander.GameRulesPreferences)
  net.SendToServer()
end
