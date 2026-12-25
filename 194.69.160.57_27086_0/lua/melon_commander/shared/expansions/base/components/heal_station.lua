-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/heal_station.lua
local healStation = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.HealStation
)

healStation.SharedInitialize = function(ent, data)
  data.MaxHealingEnergy = data.MaxHealingEnergy or 5
  data.HealingEnergy = data.MaxHealingEnergy
  data.HealSound = data.HealSound or "items/medshot4.wav"

  data.RegainInterval = data.RegainInterval or 2

  data.HealingRadius = data.HealingRadius or 200.0
  data.HealingAmount = data.HealingAmount or 10
  data.HealingInterval = data.HealingInterval or 1

  data.HealingEffect = data.HealingEffect or nil
end

healStation.ServerInitialize = function(ent, data)
  data.NextHeal = CurTime()
  data.NextRegain = CurTime()
end

healStation.PerformTargetedHealing = function(ent, data, target)
  if not (CurTime() >= data.NextHeal) then return end
  if data.HealingEnergy == 0 then return end

  data.HealingEnergy = data.HealingEnergy - 1

  target:CallComponents("Heal", {
    data.HealingAmount
  })

  if data.HealingEffect ~= nil then
    local effectData = EffectData()
    effectData:SetOrigin(target:GetPos())

    util.Effect(data.HealingEffect, effectData)
  end
end

healStation.PerformRadiusHealing = function(ent, data)
  if not (CurTime() >= data.NextHeal) then return end
  if data.HealingEnergy == 0 then return end

  local healed = false

  for k, v in ipairs(ents.FindByClass("ent_melon_commander_unit")) do
    if v == ent then continue end
    if not MelonCommander.IsEntityUnit(v) then continue end
    if not v:IsAlly(ent) then continue end

    local unitTemplate = v:GetUnitTemplate()
    if not unitTemplate.Healable then continue end

    local distance = 0.0
    if data.HorizontalRadius then
      distance = ent:GetPos():Distance2D(v:GetPos())
    else 
      distance = ent:GetPos():Distance(v:GetPos())
    end

    if distance > data.HealingRadius then continue end

    local vitalityComponentState = v:GetComponentState(MelonCommander.Expansions.Base.Component.Vitality)
    if vitalityComponentState == nil then continue end

    if v:GetUnitHealth() >= vitalityComponentState.MaxHealth then continue end

    healed = true
    healStation.PerformTargetedHealing(ent, data, v)
  end

  if healed then
    sound.Play(data.HealSound, ent:GetPos(), 75, 100, 1)
    data.NextHeal = CurTime() + data.HealingInterval
  end
end

healStation.RegainHealingEnergy = function(ent, data)
  if not (CurTime() >= data.NextRegain) then return end

  if data.HealingEnergy >= data.MaxHealingEnergy then return end
  
  data.HealingEnergy = data.HealingEnergy + 1
  if data.HealingEnergy > data.MaxHealingEnergy then
    data.HealingEnergy = data.MaxHealingEnergy
  end

  data.NextRegain = CurTime() + data.RegainInterval
end

healStation.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  
  if not ent:IsActive() then return end
  if not ent:IsFinishedBuilding() then return end

  healStation.PerformRadiusHealing(ent, data)
  healStation.RegainHealingEnergy(ent, data)
end

