-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/tunnel_network.lua
local tunnelNetwork = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.TunnelNetwork
)

tunnelNetwork.DisplayName = "Tunnel Network"
tunnelNetwork.Description = "Relocate your units."

tunnelNetwork.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

tunnelNetwork.Buildable = true
tunnelNetwork.BuildCost = 0
tunnelNetwork.BuildTime = 5.0

tunnelNetwork.SpaceRequired = 70
tunnelNetwork.SpawnOffset = Vector(0, 0, 0)

tunnelNetwork.Selectable = true
tunnelNetwork.Sellable = false
tunnelNetwork.Healable = false
tunnelNetwork.CanBeTurret = false

tunnelNetwork.CanSetRallyPoint = true

tunnelNetwork.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/hunter/tubes/tubebend1x1x90.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE,
    DisableCollisions = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 250,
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

      Effect = MelonCommander.Utility.String.Decorate("destroy_prop")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.UnitTransport, {
    Channel = "TunnelNetwork",
    AffectRadius = 80,
    ReplicateRallyPoints = true
  })
}

