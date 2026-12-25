-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/bomb.lua
local bomb = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Bomb
)

bomb.DisplayName = "Bomb"
bomb.Description = [[
  Exploding robot made from scrap and prayers.

  Inside is a blazingly fast AI that sends 42069 requests per minute to central servers!
]]

bomb.Category = MelonCommander.UnitCategory.Units

bomb.Flags = {
  MelonCommander.UnitFlags.Ground
}

bomb.Buildable = true
bomb.BuildCost = 160
bomb.BuildTime = 10.0

bomb.Healable = false

bomb.Weapon = MelonCommander.Expansions.Base.Weapon.Bomb
bomb.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastGround

bomb.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/misc/soccerball.mdl"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 8
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 80,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

