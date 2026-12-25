-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/radar.lua
local radar = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Radar
)

radar.DisplayName = "Radar"
radar.Description = [[
  Detects stealth units around itself and notifies you whenever there's enemies nearby.

  — I'm all ears.
]]

radar.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

radar.Category = MelonCommander.UnitCategory.Buildings

radar.Buildable = true
radar.BuildCost = 800
radar.BuildTime = 45.0

radar.SpawnOffset = Vector(0, 0, 0)
radar.SpaceRequired = 20

radar.Healable = false
radar.Selectable = false
radar.CanBeTurret = false

radar.LoopSound = "ambient/levels/labs/equipment_beep_loop1.wav"

radar.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/misc/t_light_x.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 170,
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
    AffectRadius = 650.0
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.EnemyDetector, {
    AffectRadius = 900.0
  }),
}

