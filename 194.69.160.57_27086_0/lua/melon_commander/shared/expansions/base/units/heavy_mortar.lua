-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/heavy_mortar.lua
local heavyMortar = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.HeavyMortar
)

heavyMortar.DisplayName = "Heavy Mortar"
heavyMortar.Description = [[
  Long-ranged unit that lobs heavy projectiles upon thy enemies.

  — We shoot big bombs! This is 65% more bomb per bomb!
]]

heavyMortar.Flags = {
  MelonCommander.UnitFlags.Ground
}

heavyMortar.Category = MelonCommander.UnitCategory.Units

heavyMortar.Buildable = true
heavyMortar.BuildCost = 700
heavyMortar.BuildTime = 45.0
heavyMortar.SpawnOffset = Vector(0, 0, 0)

heavyMortar.Weapon = MelonCommander.Expansions.Base.Weapon.HeavyMortar
heavyMortar.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

heavyMortar.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_c17/canister_propane01a.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    Upright = true,
    AngularDamping = 10,
    PhysProp = {
      GravityToggle = true,
      Material = "ice"
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 70,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}
