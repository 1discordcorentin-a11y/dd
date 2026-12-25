-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/abomination.lua
local abomination = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Abomination
)

abomination.DisplayName = "Abomination"
abomination.Description = [[
  Fast melee unit with ability to convert buildings and enemy units.

  An uncontrollable nature's mockery that fortunately recognized you as a master, seeking to turn your enemies into their own kind.
]]

abomination.Flags = {
  MelonCommander.UnitFlags.Ground
}

abomination.Category = MelonCommander.UnitCategory.Units

abomination.Healable = true
abomination.Selectable = false
abomination.Sellable = false
abomination.CanBeTurret = false

abomination.Buildable = true
abomination.BuildCost = 0
abomination.BuildTime = 10.0

abomination.Transportable = false

abomination.Weapon = MelonCommander.Expansions.Base.Weapon.WeakClaws
abomination.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastGround

abomination.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/watermelon01.mdl",
    Material = "models/flesh"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 7
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 170,
    DeathFX = {
      Sounds = {
        "physics/flesh/flesh_squishy_impact_hard3.wav",
        "physics/flesh/flesh_squishy_impact_hard2.wav",
        "physics/flesh/flesh_squishy_impact_hard1.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Stealth, {
    StealthDelay = 5.0
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Infector, {
    SpawnedUnitIdentifier = MelonCommander.Expansions.Base.Unit.Abomination,
    SpawnSound = "npc/fast_zombie/car_scream1.wav",
    Filter = function(victim)
      return not victim:HasOneOfFlags({ MelonCommander.UnitFlags.Building, MelonCommander.UnitFlags.Prop })
    end
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Infector, {
    SpawnedUnitIdentifier = MelonCommander.Expansions.Base.Unit.FleshStatue,
    SpawnSound = "physics/flesh/flesh_strider_impact_bullet2.wav",
    Filter = function(victim)
      return victim:HasFlag(MelonCommander.UnitFlags.Building) and
        not victim:HasFlag(MelonCommander.UnitFlags.Outpost)
    end
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Infector, {
    SpawnedUnitIdentifier = MelonCommander.Expansions.Base.Unit.FleshPit,
    SpawnSound = "npc/strider/strider_skewer1.wav",
    Filter = function(victim)
      return victim:HasFlag(MelonCommander.UnitFlags.Outpost)
    end
  }),
}

