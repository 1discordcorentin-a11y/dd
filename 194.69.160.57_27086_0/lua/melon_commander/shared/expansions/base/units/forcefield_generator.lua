-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/forcefield_generator.lua
local forcefieldGenerator = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.ForcefieldGenerator
)

forcefieldGenerator.DisplayName = "Forcefield Generator"
forcefieldGenerator.Description = [[
  This structure generates a big shield around itself that dissolves enemy projectiles, Tremor shells, and Melonium Rockets.
  It has a limited charge but slowly regenerates.
]]

forcefieldGenerator.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

forcefieldGenerator.Category = MelonCommander.UnitCategory.Buildings

forcefieldGenerator.Healable = false
forcefieldGenerator.Sellable = true
forcefieldGenerator.CanBeTurret = false

forcefieldGenerator.SpaceRequired = 60

forcefieldGenerator.Buildable = true
forcefieldGenerator.BuildCost = 3000
forcefieldGenerator.BuildTime = 50.0

forcefieldGenerator.ThinkDelay = 0.3

forcefieldGenerator.SpawnOffset = nil

forcefieldGenerator.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_mining/bucket_mining01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 170,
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

      Effect = MelonCommander.Utility.String.Decorate("destroy_building")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Forcefield, {
    ProtectRadius = 500.0,
    MaxShieldHealth = 100,
    RegenerationTime = 5.0,
    RegenerationAmount = 10,
    DamagePerDissolve = function(ent)
      local damageMap = {
        ["ent_melon_commander_projectile"] = 10,
        ["ent_melon_commander_tremor_shell"] = 10,
        ["ent_melon_commander_melonium_rocket"] = 1000
      }

      local entClass = ent:GetClass()
      return damageMap[entClass]
    end,
    ShouldProtect = function(ent)
      local classWhitelist = {
        ["ent_melon_commander_projectile"] = true,
        ["ent_melon_commander_tremor_shell"] = true,
        ["ent_melon_commander_melonium_rocket"] = true
      }

      local entClass = ent:GetClass()
      return classWhitelist[entClass]
    end
  })
}

