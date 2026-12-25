-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/guardian.lua
local guardian = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Guardian
)

guardian.DisplayName = "Guardian"
guardian.Description = [[
  Heavy armored soldier armed with a powerful machine gun. Can attack air units.

  Armored exoskeletons, although very heavy and costly, has won many wars for Empire. You are a walking tank, son, be proud of it!
]]

guardian.Flags = {
  MelonCommander.UnitFlags.Ground
}

guardian.Category = MelonCommander.UnitCategory.Units

guardian.Buildable = true
guardian.BuildCost = 350
guardian.BuildTime = 17.0

guardian.SpawnOffset = Vector(0, 0, 8)

guardian.Weapon = MelonCommander.Expansions.Base.Weapon.MachineGun
guardian.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

guardian.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/plasticbucket001a.mdl",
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
    MaxHealth = 310,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

