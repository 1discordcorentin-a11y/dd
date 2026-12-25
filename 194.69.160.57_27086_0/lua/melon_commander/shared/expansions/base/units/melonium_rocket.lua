-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/melonium_rocket.lua
local meloniumRocket = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.MeloniumRocket
)

meloniumRocket.DisplayName = "Melonium Rocket"
meloniumRocket.Description = [[
  A superweapon that launches a large devastating missile at the chosen target. 
]]

meloniumRocket.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
}

meloniumRocket.Category = MelonCommander.UnitCategory.Buildings

meloniumRocket.Buildable = true

meloniumRocket.BuildCost = 10000
meloniumRocket.BuildTime = 200.0

meloniumRocket.Healable = false
meloniumRocket.Selectable = true
meloniumRocket.Sellable = true
meloniumRocket.Repairable = true
meloniumRocket.CanBeTurret = false

meloniumRocket.SpaceRequired = 100
meloniumRocket.SpawnOffset = Vector(0, 0, 47.5)

meloniumRocket.MeloniumRocketRadius = 1500
meloniumRocket.MeloniumRocketDamage = 1500
meloniumRocket.MeloniumRocketSpeed = 50.0

local function fireMeloniumRocket(ent, enginePlayer, firePoint, fireTarget)
  local unitState = ent:GetUnitState()
  if unitState == nil then return end

  local spawnOffset = Vector(0, 0, -600)
  local siloPos = ent:GetPos()

  local rocket = ents.Create("ent_melon_commander_melonium_rocket")
  rocket:SetPos(siloPos + spawnOffset)
  rocket:SetColor(unitState.originalColor)

  rocket.target = firePoint
  rocket.radius = meloniumRocket.MeloniumRocketRadius
  rocket.damage = meloniumRocket.MeloniumRocketDamage
  rocket.speed = meloniumRocket.MeloniumRocketSpeed

  rocket:Spawn()

  util.ScreenShake(siloPos, 10, 3, 8, 2000, true)
end

meloniumRocket.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/hunter/tubes/tube4x4x2to2x2.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 2500,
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.SuperWeapon, {
    ArmDelay = 60*7,
    LaunchSound = "ambient/levels/launch/rockettakeoffblast.wav",

    Fire = fireMeloniumRocket,

    HintMaterial = Material("melon_commander/ui/nuke_sw_ring.vmt"),
    HintRadius = meloniumRocket.MeloniumRocketRadius
  })
}
