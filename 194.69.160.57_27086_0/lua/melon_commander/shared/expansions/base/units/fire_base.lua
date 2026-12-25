-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/fire_base.lua
local fireBase = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.FireBase
)

fireBase.DisplayName = "Fire Base"
fireBase.Description = [[
  An artillery defense building that fires explosives at enemies at a long range.

  — You know, sometimes i think that R&D are obsessed with mortars...
]]

fireBase.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.BaseDefense
}

fireBase.Category = MelonCommander.UnitCategory.Buildings

fireBase.Buildable = true
fireBase.BuildCost = 1200
fireBase.BuildTime = 60.0

fireBase.SpaceRequired = nil
fireBase.SpawnOffset = Vector(0, 0, 0)

fireBase.Healable = false
fireBase.Selectable = false
fireBase.CanBeTurret = false

fireBase.Weapon = MelonCommander.Expansions.Base.Weapon.FireBase

fireBase.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_combine/combine_mortar01a.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 380,
    DeathFX = {
      Sounds = {
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("destroy_building")
    }
  })
}

