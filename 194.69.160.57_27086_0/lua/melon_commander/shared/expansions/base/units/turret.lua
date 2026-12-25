-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/turret.lua
local turret = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Turret
)

turret.DisplayName = "Turret"
turret.Description = [[
  A defense building that attacks nearby enemies.
]]

turret.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.BaseDefense,
}

turret.Category = MelonCommander.UnitCategory.Buildings

turret.ShouldNotStickToGround = true
turret.Buildable = true
turret.BuildCost = 300
turret.BuildTime = 20.0

turret.SpaceRequired = nil
turret.SpawnOffset = nil
turret.SpawnRotation = 180

turret.Healable = false
turret.Selectable = false
turret.CanBeTurret = false -- hehehe....

turret.Weapon = MelonCommander.Expansions.Base.Weapon.Turret

turret.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_trainstation/TrackSign02.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 150,
    DeathFX = {
      Sounds = {
        "phx/epicmetal_hard1.wav",
        "phx/epicmetal_hard2.wav",
        "phx/epicmetal_hard3.wav",
        "phx/epicmetal_hard4.wav",
        "phx/epicmetal_hard5.wav",
        "phx/epicmetal_hard6.wav",
        "phx/epicmetal_hard7.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("metal_death")
    }
  })
}

