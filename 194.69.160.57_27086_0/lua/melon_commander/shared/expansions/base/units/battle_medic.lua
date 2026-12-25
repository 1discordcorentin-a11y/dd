-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/battle_medic.lua
local battleMedic = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.BattleMedic
)

battleMedic.DisplayName = "Battle Medic"
battleMedic.Description = [[
  Same as a regular medic, but has less healing power. Has more health and wields a deadly crowbar.

  Captured on the battlefield, brainwashed, forced to mend creatures which biology they don't understand.
  At least they got better weapon out of it.
]]

battleMedic.Flags = {
  MelonCommander.UnitFlags.Ground
}

battleMedic.Category = MelonCommander.UnitCategory.Units

battleMedic.Buildable = true
battleMedic.BuildCost = 220
battleMedic.BuildTime = 12.0

battleMedic.Healable = false
battleMedic.AdditionalBrightness = 0.6

battleMedic.Weapon = MelonCommander.Expansions.Base.Weapon.Crowbar
battleMedic.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

battleMedic.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/watermelon01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 7
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 40,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.HealStation, {
    MaxHealingEnergy = 3,
    RegainInterval = 3.8,
    HealingRadius = 100.0,
    HealingAmount = 12,
    HealingInterval = 0.5,

    HealingEffect = "StunstickImpact"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Stealth, {
    StealthDelay = 5.0
  })
}

