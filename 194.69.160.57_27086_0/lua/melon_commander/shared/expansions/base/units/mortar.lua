-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/mortar.lua
local mortar = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Mortar
)

mortar.DisplayName = "Mortar"
mortar.Description = [[
  Long range artillery. Deals heavy explosive damage in a good radius.

  — LOAD FASTER GOD DAMMIT
]]

mortar.Flags = {
  MelonCommander.UnitFlags.Ground
}

mortar.Category = MelonCommander.UnitCategory.Units

mortar.Buildable = true
mortar.BuildCost = 700
mortar.BuildTime = 40.0
mortar.SpawnOffset = Vector(0, 0, 0)

mortar.Weapon = MelonCommander.Expansions.Base.Weapon.Mortar
mortar.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

mortar.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/oildrum001.mdl",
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
    MaxHealth = 60,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}
