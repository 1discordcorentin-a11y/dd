-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/vitality.lua
local vitality = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Vitality
)

vitality.Netvars = {
  MelonCommander.CreateComponentNetvar("Float", "UnitHealth")
}

vitality.DoDeathFX = function(ent, data)
  local color = Color(255, 255, 255, 255)
  local unitState = ent:GetUnitState()
  if unitState ~= nil then  
    color = unitState.originalColor
  end

  local colorVec = color:ToVector()

  local deathSound = MelonCommander.Utility.Table.Random(data.DeathFX.Sounds)
  if deathSound ~= nil and deathSound ~= "" then 
    local pitchOffset = math.random(-10, 10)
    sound.Play(deathSound, ent:GetPos(), 90, 90 + pitchOffset, 0.6)
  end

  local deathEffect = data.DeathFX.Effect
  if deathEffect == nil or deathEffect == "" then return end

  local effectCount = data.DeathFX.EffectCount or 1
  local effectInterval = data.DeathFX.EffectInterval or 0
  local effectRandomness = data.DeathFX.EffectRandomness or 1

  local entPos = ent:WorldSpaceCenter()

  local timerIdentifier = tostring(ent:EntIndex())
  timer.Create(timerIdentifier, effectInterval, effectCount, function()
    local effectData = EffectData()

    local offsetX = math.random(-effectRandomness, effectRandomness)
    local offsetY = math.random(-effectRandomness, effectRandomness)
    local offsetZ = math.random(0, effectRandomness) / 2.0

    local offset = Vector(offsetX, offsetY, offsetZ)
    effectData:SetStart(entPos + offset)

    effectData:SetOrigin(colorVec)

    util.Effect(deathEffect, effectData)
  end)
end

vitality.Die = function(ent, data, attacker)
  local shouldDie = hook.Call(MelonCommander.Hook.UnitKilled, nil, ent, attacker)
  if shouldDie == false then return end

  local owner = ent:GetUnitOwner()
  MelonCommander.TriggerEventNotification(owner, "UnitLost")

  if data.DeathFX ~= nil then
    vitality.DoDeathFX(ent, data)
  end

  ent:Remove()
end

vitality.GetHealth = function(ent, data)
  return ent:GetUnitHealth()
end

vitality.SetHealth = function(ent, data, health, source)
  local finalHealth = health
  if finalHealth > data.MaxHealth then
    finalHealth = data.MaxHealth
  end

  ent:SetUnitHealth(finalHealth)

  if finalHealth < 0 and not data.IsDead then
    ent:CallComponents("Die", { source })

    if IsValid(source) then
      source:CallComponents("OnKilledVictim", { ent })
    end

    data.IsDead = true
    return
  end
  
  vitality.UpdateBlackness(ent, data)
end

vitality.Harm = function(ent, data, amount, attacker)
  if MelonCommander.GetConVar("IndestructibleUnits"):GetBool() then
    return
  end

  local oldHealth = vitality.GetHealth(ent, data)
  local newHealth = oldHealth - amount

  local shouldHarm, newDamage = hook.Call(MelonCommander.Hook.UnitDamaged, nil, ent, attacker, amount, oldHealth, newHealth)
  if shouldHarm == false then return end

  if newDamage ~= nil and type(newDamage) == "number" then
    newHealth = oldHealth - newDamage
  end

  if not ent:IsFinishedBuilding() then
    ent:CallComponents("Die", { attacker })
    return
  end

  local owner = ent:GetUnitOwner()

  if ent:HasOneOfFlags({
    MelonCommander.UnitFlags.Building,
    MelonCommander.UnitFlags.Prop
  }) then
    MelonCommander.TriggerEventNotification(owner, "BaseUnderAttack")
  else
    MelonCommander.TriggerEventNotification(owner, "UnitUnderAttack")
  end

  vitality.SetHealth(ent, data, newHealth, attacker)
end

vitality.Heal = function(ent, data, amount)
  local oldHealth = vitality.GetHealth(ent, data)
  local newHealth = oldHealth + amount

  local shouldHeal, newHeal = hook.Call(MelonCommander.Hook.UnitHealed, nil, ent, amount, oldHealth, newHealth)
  if shouldHeal == false then return end

  if newHeal ~= nil and type(newHeal) == "number" then
    newHealth = oldHealth + newHeal
  end

  vitality.SetHealth(ent, data, newHealth)
end

vitality.SharedInitialize = function(ent, data)
  data.MaxHealth = data.MaxHealth or 0
end

vitality.ServerInitialize = function(ent, data)
  local initialHealth = data.InitialHealth or data.MaxHealth
  vitality.SetHealth(ent, data, initialHealth)
end

vitality.UpdateBlackness = function(ent, data)
  local unitState = ent:GetUnitState()
  if unitState == nil then return end

  local health = vitality.GetHealth(ent, data)
  local ratio = health / data.MaxHealth
  local brightness = ratio
  brightness = math.max(brightness, 0.15)

  local col = unitState.originalColor:Copy()
  local currentColor = ent:GetColor()

  col = MelonCommander.Utility.Color.Brighten(col, brightness)
  col.a = currentColor.a

  ent:SetColor(col)
end

vitality.OnTookDamage = function(ent, data, damage, attacker)
  if damage <= 100.0 and data.MissChance ~= nil then
    local rng = math.random(100)

    if rng <= data.MissChance then
      return
    end
  end

  vitality.Harm(ent, data, damage, attacker)
end

vitality.Draw = function(ent, data)
  if not data.DrawHealth then return end

  if not ent:IsFinishedBuilding() then return end

  local emptyColor = Color(255, 0, 0)
  local fullColor = Color(0, 255, 0)

  local _, maxs = ent:WorldSpaceAABB()
  local z = maxs.z + 8

  local unitPos = ent:GetPos()
  local barsPos = Vector(unitPos.x, unitPos.y, z)

  local health = vitality.GetHealth(ent, data)
  local healthRatio = math.Clamp(health / data.MaxHealth, 0.0, 1.0)
  local healthBarColor = emptyColor:Lerp(fullColor, healthRatio)

  MelonCommander.Utility.Render.DrawWorldBar(
    barsPos, 
    health, 
    data.MaxHealth, 
    healthBarColor, 
    0.25
  )
end
