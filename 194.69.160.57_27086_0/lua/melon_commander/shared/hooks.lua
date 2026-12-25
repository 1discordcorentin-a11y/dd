-- oink.industries
-- lua source: lua/melon_commander/shared/hooks.lua
-- Hook identifiers
MelonCommander.Hook = {
  -- Incoming hooks
  PlayerInitialSpawn = MelonCommander.Utility.String.Decorate("player_initial_spawn"),
  PlayerDisconnected = MelonCommander.Utility.String.Decorate("player_disconnected"),

  PostDrawTranslucentRenderables = MelonCommander.Utility.String.Decorate("post_draw_translucent_renderables"),
  PreDrawHUD = MelonCommander.Utility.String.Decorate("pre_draw_hud"),

  InitPostEntity = MelonCommander.Utility.String.Decorate("init_post_entity"),
  HUDShouldDraw = MelonCommander.Utility.String.Decorate("hud_should_draw"),

  ShouldCollide = MelonCommander.Utility.String.Decorate("should_collide"),
  
  -- Outgoing (MC's own) hooks
  PreLoadBase = MelonCommander.Utility.String.Decorate("pre_load"),
  PostLoadBase = MelonCommander.Utility.String.Decorate("post_load"),

  LoadExpansions = MelonCommander.Utility.String.Decorate("load_expansions"),
  LoadAIProviders = MelonCommander.Utility.String.Decorate("load_ai_providers"),

  PreRegisterComponentTemplate = MelonCommander.Utility.String.Decorate("pre_register_component_template"),
  PreRegisterUnitTemplate = MelonCommander.Utility.String.Decorate("pre_register_unit_template"),
  PreRegisterFactionTemplate = MelonCommander.Utility.String.Decorate("pre_register_faction_template"),
  PreRegisterLocomotorTemplate = MelonCommander.Utility.String.Decorate("pre_register_locomotor_template"),
  PreRegisterWeaponTemplate = MelonCommander.Utility.String.Decorate("pre_register_weapon_template"),

  PostRegisterComponentTemplate = MelonCommander.Utility.String.Decorate("post_register_component_template"),
  PostRegisterUnitTemplate = MelonCommander.Utility.String.Decorate("post_register_unit_template"),
  PostRegisterFactionTemplate = MelonCommander.Utility.String.Decorate("post_register_faction_template"),
  PostRegisterLocomotorTemplate = MelonCommander.Utility.String.Decorate("post_register_locomotor_template"),
  PostRegisterWeaponTemplate = MelonCommander.Utility.String.Decorate("post_register_weapon_template"),

  PreStartMatch = MelonCommander.Utility.String.Decorate("pre_start_match"),
  PostStartMatch = MelonCommander.Utility.String.Decorate("post_start_match"),
  PlayerDefeated = MelonCommander.Utility.String.Decorate("player_defeated"),
  VictoryCheck = MelonCommander.Utility.String.Decorate("victory_check"),
  VictoryDetected = MelonCommander.Utility.String.Decorate("victory_detected"),
  AnnounceVictory = MelonCommander.Utility.String.Decorate("announce_victory"),
  PreStopMatch = MelonCommander.Utility.String.Decorate("pre_stop_match"),
  PostStopMatch = MelonCommander.Utility.String.Decorate("post_stop_match"),
  PlayerWaterChanged = MelonCommander.Utility.String.Decorate("player_water_changed"),
  PlayerIncomeChanged = MelonCommander.Utility.String.Decorate("player_income_changed"),
  UnitPurchased = MelonCommander.Utility.String.Decorate("unit_purchased"),
  StartingUnitCreated = MelonCommander.Utility.String.Decorate("starting_unit_created"),
  UnitDamaged = MelonCommander.Utility.String.Decorate("unit_damaged"),
  UnitHealed = MelonCommander.Utility.String.Decorate("unit_healed"),
  UnitKilled = MelonCommander.Utility.String.Decorate("unit_killed"),

  BuildCommandPanel = MelonCommander.Utility.String.Decorate("build_command_panel")
}
