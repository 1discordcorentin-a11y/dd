-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/laser_sniper.lua
local laserSniper = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.LaserSniper
)
 
laserSniper.DisplayName = "Laser Sniper"
laserSniper.Description = [[
  Long-range slow unit. Bleeding-edge, factory new laser rifle provides more firepower and guarantees quicker recharging than its gunpowder counterpart.

  Don't point the rifle at reflective surfaces! And if you did, don't look through the scope!
]]

laserSniper.Flags = {
  MelonCommander.UnitFlags.Ground
}

laserSniper.Category = MelonCommander.UnitCategory.Units

laserSniper.Buildable = true
laserSniper.BuildCost = 550
laserSniper.BuildTime = 25

laserSniper.Weapon = MelonCommander.Expansions.Base.Weapon.LaserSniperRifle
laserSniper.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

laserSniper.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/propane_tank001a.mdl",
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
