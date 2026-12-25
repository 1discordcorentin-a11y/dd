-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/shotgunner.lua
local shotgunner = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Shotgunner
)

shotgunner.DisplayName = "Shotgunner"
shotgunner.Description = [[
   Equipped with medium armor and shotgun this unit turns your enemies into a mess of chunks

   — Nice hustle, 'tons-a-fun'! Next time eat a salad!
]]

shotgunner.Flags = {
  MelonCommander.UnitFlags.Ground
}

shotgunner.Category = MelonCommander.UnitCategory.Units

shotgunner.Buildable = true
shotgunner.BuildCost = 250
shotgunner.BuildTime = 16.0

shotgunner.Weapon = MelonCommander.Expansions.Base.Weapon.Shotgun
shotgunner.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

shotgunner.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_c17/lampShade001a.mdl",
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
    MaxHealth = 200,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

