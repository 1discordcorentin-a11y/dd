-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/infection.lua
local infection = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Infection
)

infection.DisplayName = "Infection"
infection.Description = [[
  A superweapon that infects random enemy units around targeted area, turning them into Abominations after some time. 
  Abominations are a fast, weak melee unit that can infect other enemies and turn them into Abominations as well.
  Abominations also assimilate destroyed buildings to take advantage in further pushes.
]]

infection.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
}

infection.Category = MelonCommander.UnitCategory.Buildings

infection.Buildable = true

infection.BuildCost = 6000
infection.BuildTime = 100.0

infection.Healable = false
infection.Selectable = true
infection.Sellable = true
infection.CanBeTurret = false

infection.SpaceRequired = 50
infection.SpawnOffset = nil

local infectionRadius = 200
local infectionMaxUnits = 100

local function canFireInfection(ent, enginePlayer, firePoint, fireTarget)
  return true
end

local function fireInfection(ent, enginePlayer, firePoint, fireTarget)
  local victims = {}

  local entsAround = ents.FindInSphere(firePoint, infectionRadius)
  for k, v in ipairs(entsAround) do
    if #victims > infectionMaxUnits then break end

    if not MelonCommander.IsEntityUnit(v) then continue end

    if v:HasFlag(MelonCommander.UnitFlags.Prop) then continue end
    if v:HasFlag(MelonCommander.UnitFlags.Building) then continue end

    table.insert(victims, v)
  end

  local infectionEffectName = MelonCommander.Utility.String.Decorate("infection_cloud")

  local infectionEffectData = EffectData()
  infectionEffectData:SetStart(firePoint)
  infectionEffectData:SetScale(5)

  util.Effect(infectionEffectName, infectionEffectData)

  local coughs = {
    "ambient/voices/cough1.wav",
    "ambient/voices/cough2.wav",
    "ambient/voices/cough3.wav",
    "ambient/voices/cough4.wav"
  }

  local startDelay = 4.0
  local zombifyDelay = 10
  local owner = ent:GetUnitOwner()

  for k, v in ipairs(victims) do
    local dDivider = 0.2
    local randomDelayOffset = math.random(0.4, 0.8)

    local unitStartDelay = startDelay + randomDelayOffset
    for d = 0, zombifyDelay, 1 do
      timer.Simple(unitStartDelay + (d / dDivider), function()
        if not IsValid(v) then return end

        local coughSound = MelonCommander.Utility.Table.Random(coughs)
        sound.Play(coughSound, v:GetPos(), 80, 90 + zombifyDelay, 1)
      end)

      dDivider = dDivider + 0.085
    end

    timer.Simple(unitStartDelay + zombifyDelay, function()
      if not IsValid(v) then return end

      if not MelonCommander.IsPlayerActive(MelonCommander.Players[owner]) then return end

      v:CallComponents("Die")

      local unitIdentifier = MelonCommander.Expansions.Base.Unit.Abomination
      local unitTemplate = MelonCommander.Units[unitIdentifier]

      local unit = MelonCommander.PurchaseUnit(owner, unitIdentifier, 0)
      if unit == NULL then return end

      local unitState = unit:GetUnitState()
      unitState.instantBuild = true

      local spawnPos = v:GetPos()
      local spawnAngle = v:GetAngles()

      MelonCommander.AdjustPlacingUnit(unit, unitTemplate, spawnPos, spawnAngle, true)
      
      sound.Play("npc/fast_zombie/car_scream1.wav", spawnPos, 70, 110, 0.8)
    end)
  end

  if #victims > 1 then
    timer.Simple(startDelay + zombifyDelay, function()
      MelonCommander.SystemNotification(nil, "ambient/creatures/town_zombie_call1.wav")
    end)
  end
end

infection.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_c17/gravestone_cross001a.mdl",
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
    ArmDelay = (60*2)+30,
    LaunchSound = "npc/zombine/zombine_alert2.wav",
    
    CanFire = canFireInfection,
    Fire = fireInfection,

    HintMaterial = Material("melon_commander/ui/toxin_sw_ring.vmt"),
    HintRadius = infectionRadius
  })
}

