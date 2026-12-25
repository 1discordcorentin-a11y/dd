-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/listening_outpost_deployed.lua
local listeningOutpostDeployed = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.ListeningOutpostDeployed
)

listeningOutpostDeployed.DisplayName = "Listening Outpost"
listeningOutpostDeployed.Description = [[
  An Outpost that scans for invisible units around itself.

  — I will tell you everything i hear!
]]

listeningOutpostDeployed.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.Outpost
}

listeningOutpostDeployed.Buildable = true
listeningOutpostDeployed.BuildCost = 0
listeningOutpostDeployed.BuildTime = 10.0

listeningOutpostDeployed.OutpostRadius = 250.0

listeningOutpostDeployed.Healable = false
listeningOutpostDeployed.Selectable = false
listeningOutpostDeployed.Sellable = false
listeningOutpostDeployed.Repairable = false
listeningOutpostDeployed.CanBeTurret = false

listeningOutpostDeployed.NeverDormant = true

listeningOutpostDeployed.SpawnOffset = Vector(0, 0, 0)

listeningOutpostDeployed.LoopSound = "ambient/levels/labs/equipment_beep_loop1.wav"

listeningOutpostDeployed.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_docks/channelmarker_gib02.mdl",
    Material = "models/debug/debugwhite"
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
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.StealthDetector, {
    AffectRadius = 600.0
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.EnemyDetector, {
    AffectRadius = 800.0,
    DetectEvent = "ListeningOutpostDetectedUnit"
  }),
}

