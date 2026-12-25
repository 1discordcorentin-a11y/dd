-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/stealth_generator.lua
local stealthGenerator = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.StealthGenerator
)

stealthGenerator.DisplayName = "Stealth Generator"
stealthGenerator.Description = [[
  Can be interacted with every 1:30 minutes to enable units around itself to become invisible. Only Void units can be invisible.
  
  If you become invisible you will go blind, because light will pass through your eyes. Not a problem for a hive mind though.
]]

stealthGenerator.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

stealthGenerator.Category = MelonCommander.UnitCategory.Buildings

stealthGenerator.Buildable = true
stealthGenerator.BuildCost = 1200
stealthGenerator.BuildTime = 45.0

stealthGenerator.SpawnOffset = Vector(0, 0, 0)
stealthGenerator.SpaceRequired = 30

stealthGenerator.Healable = false
stealthGenerator.Selectable = true
stealthGenerator.CanBeTurret = false

stealthGenerator.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_lab/servers.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 200,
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.StealthGenerator)
}

