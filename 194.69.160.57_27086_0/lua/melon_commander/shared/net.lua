-- oink.industries
-- lua source: lua/melon_commander/shared/net.lua
-- Network message strings
MelonCommander.Net = {
  GameRulesNetMessage = MelonCommander.Utility.String.Decorate("net_game_rules"),
  PlayersNetMessage = MelonCommander.Utility.String.Decorate("net_players"),
  PreferencesNetMessage = MelonCommander.Utility.String.Decorate("net_preferences"),
  MatchNetMessage = MelonCommander.Utility.String.Decorate("net_match"),
  OpenGUINetMessage = MelonCommander.Utility.String.Decorate("net_open_gui"),
  ModifyGameRulesNetMessage = MelonCommander.Utility.String.Decorate("net_modify_game_rules"),
  SystemNotificationNetMessage = MelonCommander.Utility.String.Decorate("net_system_notification"),
  StartGameNetMessage = MelonCommander.Utility.String.Decorate("net_start_game"),
  UpdateIntentNetMessage = MelonCommander.Utility.String.Decorate("net_update_intent"),
  UpdateSelectionNetMessage = MelonCommander.Utility.String.Decorate("net_update_selection"),
  InteractSelectionNetMessage = MelonCommander.Utility.String.Decorate("net_interact_selection"),
  GameNotificationMessage = MelonCommander.Utility.String.Decorate("net_game_notification"),
  ReplicateRallyPointsMessage = MelonCommander.Utility.String.Decorate("net_replicate_rally_points"),
  RequestBotAdd = MelonCommander.Utility.String.Decorate("net_request_bot_add"),
  RequestBotRemove = MelonCommander.Utility.String.Decorate("net_request_bot_remove")
}
