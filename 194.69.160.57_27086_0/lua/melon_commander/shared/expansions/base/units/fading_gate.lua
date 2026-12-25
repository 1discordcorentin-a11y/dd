-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/fading_gate.lua
local fadingGate = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.FadingGate
)

fadingGate.DisplayName = "Fading Gate"
fadingGate.Description = [[
  Works like a fading door. Can be toggled on or off to allow passage for units.
]]

fadingGate.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Prop
}

fadingGate.Category = MelonCommander.UnitCategory.Construction

fadingGate.Buildable = true

fadingGate.BuildCost = 150
fadingGate.BuildTime = 15.0

fadingGate.Healable = false
fadingGate.Selectable = true
fadingGate.Sellable = true
fadingGate.CanBeTurret = false

fadingGate.SpaceRequired = 15.0
fadingGate.SpawnRotation = 90.0
fadingGate.SpawnOffset = Vector(0, 0, 60)

fadingGate.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_outland/basementdoor01a.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 400,
    DeathFX = {
      Sounds = {
        "ambient/explosions/explode_1.wav",
        "ambient/explosions/explode_2.wav",
        "ambient/explosions/explode_3.wav",
        "ambient/explosions/explode_4.wav",
        "ambient/explosions/explode_5.wav",
        "ambient/explosions/explode_7.wav",
        "ambient/explosions/explode_8.wav",
        "ambient/explosions/explode_9.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("destroy_prop")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Toggleable, {
    InteractSound = "buttons/lever8.wav"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Fading)
}

