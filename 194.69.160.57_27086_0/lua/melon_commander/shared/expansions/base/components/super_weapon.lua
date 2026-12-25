-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/super_weapon.lua
local superWeapon = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.SuperWeapon
)

local defaultHintRing = Material("melon_commander/ui/nuke_sw_ring.vmt")

superWeapon.Netvars = {
  MelonCommander.CreateComponentNetvar("Float", "UnitSuperWeaponArmTime")
}

superWeapon.ServerInitialize = function(ent, data)
  data.DidSetupTimer = false
  data.IsSetupFirstTime = true
  data.DidFire = false
  data.DidNotifyReady = false
end

superWeapon.IsArmed = function(ent)
  local data = ent:GetComponentState(MelonCommander.Expansions.Base.Component.SuperWeapon)
  if data == nil then return false end

  if not data.DidSetupTimer then return false end

  local armTime = ent:GetUnitSuperWeaponArmTime()
  return armTime < CurTime()
end

superWeapon.ClientCreateTimer = function(ent, data)
  local unitTemplate = ent:GetUnitTemplate()
  if unitTemplate == nil then return nil end

  local plyOwner = ent:GetUnitOwner()

  globalTimer = MelonCommander.CreateGlobalTimer(
    ent:EntIndex(),
    unitTemplate.DisplayName,
    plyOwner,
    CurTime()
  )

  return globalTimer
end

superWeapon.ClientUpdateTimer = function(ent, data, newTime)
  local globalTimer = MelonCommander.GetGlobalTimer(ent:EntIndex())
  if globalTimer == nil then
    globalTimer = superWeapon.ClientCreateTimer(ent, data)
    if globalTimer == nil then return end
  end

  globalTimer.EndTime = newTime
end

superWeapon.ClientInitialize = function(ent, data)
  data.NextUpdate = CurTime()
end

superWeapon.ClientRemove = function(ent, data)
  MelonCommander.RemoveGlobalTimer(ent:EntIndex())
end

superWeapon.ClientThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end
  if CurTime() < data.NextUpdate then return end

  local armTime = ent:GetUnitSuperWeaponArmTime()
  superWeapon.ClientUpdateTimer(ent, data, armTime)

  data.NextUpdate = CurTime() + 0.2
end

superWeapon.GetNameAndColor = function(ent)
  local unitTemplate = ent:GetUnitTemplate()
  if unitTemplate == nil then return nil, nil end

  local ownerPlayerIdentifier = ent:GetUnitOwner()

  local color = color_white

  local ownerPlayer = MelonCommander.Players[ownerPlayerIdentifier]
  if ownerPlayer ~= nil then
    color = ownerPlayer.Color
  end

  return unitTemplate.DisplayName, color
end

superWeapon.WarnServerBuilt = function(ent, data)
  local name, color = superWeapon.GetNameAndColor(ent)
  if name == nil or color == nil then return end

  local owner = ent:GetUnitOwner()
  local ownerName = owner
  local engineOwner = MelonCommander.GetEnginePlayerFromIdentifier(owner)
  if IsValid(engineOwner) then
    ownerName = engineOwner:Name()
  end

  MelonCommander.TriggerGameNotification(
    nil,
    "ambient/alarms/apc_alarm_pass1.wav",
    {
      color,
      ownerName,
      " ",
      color_white,
      "has built ",
      color,
      name
    },
    20
  )
end

superWeapon.WarnServerLaunch = function(ent, data)
  local name, color = superWeapon.GetNameAndColor(ent)
  if name == nil or color == nil then return end

  local snd = data.LaunchSound or "ambient/alarms/razortrain_horn1.wav"

  MelonCommander.TriggerGameNotification(
    nil,
    snd,
    {
      "WARNING! ",
      color,
      name,
      color_white,
      " has been LAUNCHED!"
    },
    20
  )
end

superWeapon.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  if not data.DidSetupTimer then
    local armDelay = data.ArmDelay
    local armTime = CurTime() + armDelay

    ent:SetUnitSuperWeaponArmTime(armTime)

    if data.IsSetupFirstTime then
      superWeapon.WarnServerBuilt(ent, data)
      data.IsSetupFirstTime = false
    end

    data.DidSetupTimer = true
    data.DidFire = false
    data.DidNotifyReady = false
  end

  local owner = ent:GetUnitOwner()
  if owner == "" or owner == nil then return end

  local name, color = superWeapon.GetNameAndColor(ent)
  if name == nil or color == nil then return end

  local readySound = "buttons/weapon_confirm.wav"

  if superWeapon.IsArmed(ent) and not data.DidNotifyReady then
    MelonCommander.TriggerGameNotification(
      owner,
      readySound,
      {
        "Your ",
        color,
        name,
        color_white,
        " is ready."
      },
      10
    )

    data.DidNotifyReady = true
  end
end

superWeapon.ServerUse = function(ent, data, enginePlayer)
  local curTime = CurTime()
  if curTime < ent:GetUnitNextUse() then return end
  ent:SetUnitNextUse(curTime + 1.0)

  if data.DidFire then return end
  if not superWeapon.IsArmed(ent) then
    return
  end

  local fire = data.Fire
  if fire == nil then return end

  local params = MelonCommander.CreatePlayerIntentParameters(MelonCommander.PlayerIntentKind.FireSuperWeapon)
  params.Entity = ent
  
  MelonCommander.SetPlayerIntent(
    enginePlayer,
    MelonCommander.CreatePlayerIntent(
      MelonCommander.PlayerIntentKind.FireSuperWeapon,
      params
    )
  )
end

superWeapon.DrawSuperWeaponHUD = function(ent, data, targetEnt, targetPosition)  
  local hintMaterial = data.HintMaterial or defaultHintRing
  local hintRadius = data.HintRadius or 100

  local hintDiameter = hintRadius * 2

  MelonCommander.Utility.Render.DeferDrawCall(function()
    if not IsValid(ent) then return end

    render.SetMaterial(hintMaterial)

    cam.IgnoreZ(true)
    render.DrawQuadEasy(targetPosition, Vector(0, 0, 1), hintDiameter, hintDiameter, ent:GetColor())
    cam.IgnoreZ(false)
  end)
end

superWeapon.TryFireSuperWeapon = function(ent, data, enginePlayer, targetPos, targetUnit)
  if data.DidFire then return end
  if not superWeapon.IsArmed(ent) then return end
  
  local fire = data.Fire
  if fire == nil then return end

  local unitState = ent:GetUnitState()
  if unitState == nil then return end
  
  local firePoint = targetPos
  if firePoint == nil then return end

  local canFire = data.CanFire
  local fireTarget = targetUnit
  if canFire ~= nil then
    if not canFire(ent, enginePlayer, firePoint, fireTarget) then return end
  end

  fire(ent, enginePlayer, firePoint, fireTarget)
  superWeapon.WarnServerLaunch(ent, data)
  
  data.DidSetupTimer = false
  data.DidFire = true
end

