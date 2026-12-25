-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/water_generator.lua
local waterGenerator = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.WaterGenerator
)

waterGenerator.ServerInitialize = function(ent, data)
  data.IncomeAmount = data.IncomeAmount or 0
  data.IncreasedIncome = false
end

waterGenerator.ServerThink = function(ent, data)
  if not ent:IsFinishedBuilding() then return end
  if data.IncreasedIncome then return end

  local plyIdentifier = ent:GetUnitOwner()
  if plyIdentifier == nil then return end

  local ply = MelonCommander.Players[plyIdentifier]
  if ply == nil then return end

  MelonCommander.IncreasePlayerIncome(ply, data.IncomeAmount)
  data.IncreasedIncome = true
end

waterGenerator.ServerRemove = function(ent, data)
  if data.IncomeAmount == 0 then return end
  if not data.IncreasedIncome then return end

  local plyIdentifier = ent:GetUnitOwner()
  if plyIdentifier == nil then return end

  local ply = MelonCommander.Players[plyIdentifier]
  if ply == nil then return end
  
  MelonCommander.DecreasePlayerIncome(ply, data.IncomeAmount)
  data.IncreasedIncome = false
end

waterGenerator.OnOwnerChanged = function(ent, data, oldOwner, newOwner)
  local oldPly = MelonCommander.Players[oldOwner]
  if oldPly == nil then return end

  MelonCommander.DecreasePlayerIncome(oldPly, data.IncomeAmount)
  data.IncreasedIncome = false
end

