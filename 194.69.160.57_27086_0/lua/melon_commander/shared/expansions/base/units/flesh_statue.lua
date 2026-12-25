-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/flesh_statue.lua
local fleshStatue = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.FleshStatue
)

fleshStatue.DisplayName = "Flesh Statue"
fleshStatue.Description = [[
  Heals nearby abominations.

  Effigy of a distant memory.
]]

fleshStatue.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

fleshStatue.Category = MelonCommander.UnitCategory.Buildings

fleshStatue.Buildable = true
fleshStatue.BuildCost = 0
fleshStatue.BuildTime = 0.0

fleshStatue.SpawnOffset = Vector(0, 0, 90)
fleshStatue.SpaceRequired = 40

fleshStatue.Healable = false
fleshStatue.Selectable = false
fleshStatue.Sellable = false
fleshStatue.CanBeTurret = false

fleshStatue.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_c17/gravestone_statue001a.mdl",
    Material = "models/flesh"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 150,
    DeathFX = {
      Sounds = {
        "physics/flesh/flesh_squishy_impact_hard3.wav",
        "physics/flesh/flesh_squishy_impact_hard2.wav",
        "physics/flesh/flesh_squishy_impact_hard1.wav",
        "physics/flesh/flesh_bloody_break.wav"
      },

      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.HealStation, {
    MaxHealingEnergy = 10,
    RegainInterval = 1,
    HealingRadius = 250.0,
    HealingAmount = 15,
    HealingInterval = 0.5,

    HealingEffect = "BloodImpact",

    HealSound = "physics/flesh/flesh_impact_hard2.wav"
  })
}

