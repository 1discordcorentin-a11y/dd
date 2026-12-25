-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/earthshaker.lua
local earthshaker = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Earthshaker
)

earthshaker.DisplayName = "Earthshaker"
earthshaker.Description = [[
  A long range artillery unit that fires tremor shells at enemies.

  — Dr #######, it's the third week in a row you've brought mortar to board of directors...
  — This one is different!
]]

earthshaker.Flags = {
  MelonCommander.UnitFlags.Ground
}

earthshaker.Category = MelonCommander.UnitCategory.Units

earthshaker.Buildable = true
earthshaker.BuildCost = 800
earthshaker.BuildTime = 50.0
earthshaker.SpawnOffset = Vector(0, 0, 0)

earthshaker.Weapon = MelonCommander.Expansions.Base.Weapon.Earthshaker
earthshaker.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

earthshaker.Components = {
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
    MaxHealth = 150,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}
