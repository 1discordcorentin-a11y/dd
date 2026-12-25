-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/assault_jetpack.lua
local assaultJetpack = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.AssaultJetpack
)

assaultJetpack.DisplayName = "Assault Jetpack"
assaultJetpack.Description = [[
  Trained pilot with jetpack, flying low, avoiding flaks, doing good damage.

  Pilots that were expelled from flying school get a heavy pistol, jetpack and a trip to a battlefield!
]]

assaultJetpack.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Hover
}

assaultJetpack.Category = MelonCommander.UnitCategory.Units

assaultJetpack.Buildable = true
assaultJetpack.BuildCost = 170
assaultJetpack.BuildTime = 13.0

assaultJetpack.Transportable = false
assaultJetpack.CanBeTurret = false

assaultJetpack.Weapon = MelonCommander.Expansions.Base.Weapon.HeavyPistol
assaultJetpack.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularLowAir

assaultJetpack.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/watermelon01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 7
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 100,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

