-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/ion_cannon.lua
local ionCannon = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.IonCannon
)

ionCannon.DisplayName = "Ion Cannon"
ionCannon.Description = [[
  A superweapon that fires an orbital laser strike, destroying units of the same type around the targeted unit.
]]

ionCannon.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
}

ionCannon.Category = MelonCommander.UnitCategory.Buildings

ionCannon.Buildable = true

ionCannon.BuildCost = 7000
ionCannon.BuildTime = 100.0

ionCannon.Healable = false
ionCannon.Selectable = true
ionCannon.Sellable = true
ionCannon.CanBeTurret = false

ionCannon.SpaceRequired = 70
ionCannon.SpawnOffset = nil

ionCannon.IonCannonPulses = 5
ionCannon.IonCannonDamagePerPulse = 80
ionCannon.IonCannonRadius = 900.0

local function canFireIonCannon(ent, enginePlayer, firePoint, fireTarget)
  if not MelonCommander.IsEntityUnit(fireTarget) then
    MelonCommander.SystemNotification("You should select a unit to fire this superweapon.", "buttons/weapon_cant_buy.wav", enginePlayer)
    return false
  end

  if ent:IsAlly(fireTarget) then
    MelonCommander.SystemNotification("You cannot target allies with this superweapon.", "buttons/weapon_cant_buy.wav", enginePlayer)
    return false
  end

  return true
end

local function fireIonCannon(ent, enginePlayer, firePoint, fireTarget)
  local targetIdentifier = fireTarget:GetUnitIdentifier()
  local victims = {}

  local entsAround = ents.FindInSphere(fireTarget:GetPos(), ionCannon.IonCannonRadius)
  for k, v in ipairs(entsAround) do
    if not MelonCommander.IsEntityUnit(v) then continue end

    local vIdentifier = v:GetUnitIdentifier()
    if vIdentifier ~= targetIdentifier then continue end

    if v:IsAlly(ent) then continue end

    table.insert(victims, v)
  end

  local shootPos = ent:GetPos() + Vector(0, 0, 60.0)

  timer.Simple(1.2, function()
    if not IsValid(ent) then return end

    local delayPerCharge = 1.2

    for c = 0, ionCannon.IonCannonPulses do
      local delay = c * delayPerCharge

      timer.Simple(delay, function()
        if not IsValid(ent) then return end

        local shotSomeone = false
        local unitDelayMultiplier = 1
        for k, v in ipairs(victims) do
          if not IsValid(v) then continue end

          local unitDelay = math.random(0.1, 0.3)
          unitDelayMultiplier = unitDelayMultiplier + 1

          timer.Simple(unitDelayMultiplier * unitDelay, function()
            if not IsValid(v) then return end

            local targetUnitPos = v:GetPos()

            local arriveEffectName = MelonCommander.Utility.String.Decorate("ion_beam_arrive")

            local arriveEffectData = EffectData()
            arriveEffectData:SetStart(targetUnitPos)

            util.Effect(arriveEffectName, arriveEffectData)

            timer.Simple(2.0, function ()
              if not IsValid(v) then return end
              v:TakeUnitDamage(ionCannon.IonCannonDamagePerPulse, ent)
            end)
          end)

          shotSomeone = true
        end

        if shotSomeone then
          local shootEffectName = MelonCommander.Utility.String.Decorate("ion_beam_shoot")
          local shootEffectData = EffectData()
          shootEffectData:SetStart(shootPos)

          util.Effect(shootEffectName, shootEffectData)
          util.ScreenShake(shootPos, 10, 3, 0.5, 10000, true)

          MelonCommander.SystemNotification(nil, "npc/strider/fire.wav")
        end
      end)
    end

    local poweroffDelay = ionCannon.IonCannonPulses * delayPerCharge + 1
    timer.Simple(poweroffDelay, function() 
      if not IsValid(ent) then return end
      sound.Play("ambient/energy/powerdown2.wav", ent:GetPos(), 100, 110, 0.9)
    end)
  end)
end

ionCannon.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/hunter/misc/squarecap2x2x2.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 1000,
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
    ArmDelay = (60*4)+30,
    LaunchSound = "weapons/strider_buster/strider_buster_stick1.wav",
    
    CanFire = canFireIonCannon,
    Fire = fireIonCannon,

    HintMaterial = Material("melon_commander/ui/ion_sw_ring.vmt"),
    HintRadius = ionCannon.IonCannonRadius
  })
}

