-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/engineer_deployed.lua
local engineerDeployed = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.EngineerDeployed
)

engineerDeployed.DisplayName = "Engineer"
engineerDeployed.Description = [[
  Finished work of an engineer.
]]

engineerDeployed.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.Outpost
}

engineerDeployed.Buildable = true
engineerDeployed.BuildCost = 0
engineerDeployed.BuildTime = 10.0

engineerDeployed.OutpostRadius = 250.0

engineerDeployed.Healable = false
engineerDeployed.Selectable = false
engineerDeployed.Sellable = false
engineerDeployed.Repairable = false
engineerDeployed.CanBeTurret = false

engineerDeployed.NeverDormant = true

engineerDeployed.SpawnOffset = nil

engineerDeployed.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_docks/channelmarker_gib01.mdl",
    Material = "models/debug/debugwhite",
    Scale = 0.8
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 1000,
    DeathFX = {
      Sounds = {
        "ambient/explosions/explode_1.wav",
        "ambient/explosions/explode_2.wav",
        "ambient/explosions/explode_3.wav",
        "ambient/explosions/explode_4.wav",
        "ambient/explosions/explode_5.wav",
        "ambient/explosions/explode_7.wav",
        "ambient/explosions/explode_8.wav",
        "ambient/explosions/explode_9.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("destroy_building")
    }
  })
}

