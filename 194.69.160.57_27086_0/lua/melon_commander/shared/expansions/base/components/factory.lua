-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/factory.lua
local factory = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Factory
)

factory.Netvars = {
  MelonCommander.CreateComponentNetvar("Int", "FactoryCurrentUnitCount"),
  MelonCommander.CreateComponentNetvar("Float", "FactoryLastSpawn")
}

factory.ServerInitialize = function(ent, data)
  if data.ProducedUnitIdentifier == nil then
    error("no produced unit identifier passed to this factory")
    return
  end

  data.MaxUnits = data.MaxUnits or 3
  data.Units = {}

  factory.UpdateLastSpawn(ent, data)
  factory.UpdateUnitCount(ent, data)
end

factory.UpdateLastSpawn = function(ent, data)
  if not IsValid(ent) then return end
  
  ent:SetFactoryLastSpawn(CurTime())
end

factory.UpdateUnitCount = function(ent, data)
  if not IsValid(ent) then return end

  local unitCount = MelonCommander.Utility.Table.NonSequentialLength(data.Units)
  ent:SetFactoryCurrentUnitCount(unitCount)
end

factory.ProduceUnit = function(ent, data)
  local plyIdentifier = ent:GetUnitOwner()
  local unitIdentifier = data.ProducedUnitIdentifier

  local unitTemplate = MelonCommander.Units[unitIdentifier]
  if unitTemplate == nil then return false end

  local factoryUnitState = ent:GetUnitState()
  if factoryUnitState == nil then return false end

  local unit = MelonCommander.PurchaseUnit(plyIdentifier, unitIdentifier, 0.5)
  if unit == NULL then return false end

  local unitState = unit:GetUnitState()
  unitState.instantBuild = true

  MelonCommander.ReplicatePlayers()

  local produceOffset = data.ProduceOffset
  if produceOffset == nil then
    produceOffset = Vector(0, 0, ent:BoundingRadius())
  end

  local spawnPos = ent:GetPos() + produceOffset
  local spawnAngle = ent:GetAngles()

  MelonCommander.AdjustPlacingUnit(unit, unitTemplate, spawnPos, spawnAngle, true)

  if not data.ProducedUnitsFollowFactory then
    if #factoryUnitState.RallyPoints == 0 then
      local unitRallyPoint = factoryUnitState.CurrentRallyPoint
      if unitRallyPoint == nil then
        local autoRallyDistance = data.AutoRallyDistance or 50.0
        unitRallyPoint = spawnPos + spawnAngle:Forward() * autoRallyDistance
      end
      
      unitRallyPoint = MelonCommander.Utility.Space.GetGroundPos(unitRallyPoint)
      unit:AddRallyPoint(unitRallyPoint)
    else
      unitState.RallyPoints = table.Copy(factoryUnitState.RallyPoints)
    end

    unit:ReplicateRallyPoints()
  end

  unit:AddRemoveCallback(function()
    if data == nil then return end
     
    data.Units[unit:EntIndex()] = nil

    factory.UpdateUnitCount(ent, data)
  end)

  data.Units[unit:EntIndex()] = unit

  local snd = data.ProduceSound or "doors/door_latch1.wav"
  sound.Play(snd, ent:GetPos(), 70, 100, 1.0)
  return true
end

factory.IsFull = function(data)
  return MelonCommander.Utility.Table.NonSequentialLength(data.Units) >= data.MaxUnits
end

factory.MakeSureUnitsFollow = function(ent, data)
  local entPos = ent:GetPos()
  entPos = MelonCommander.Utility.Space.GetGroundPos(entPos)

  local maxDistance = data.MaxFollowDistance or 400

  for k, v in pairs(data.Units) do
    local vMaxDistance = maxDistance
    if not IsValid(v:GetUnitTarget()) then
      vMaxDistance = vMaxDistance / 2.0
    end

    local distance = v:GetPos():Distance(entPos)
    if distance > vMaxDistance then
      v:SetRallyPoint(entPos)
      v:SetUnitTarget(NULL)
    end
  end
end

factory.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  
  if not ent:IsFinishedBuilding() then return end
  if not ent:IsActive() then return end

  if data.ProducedUnitsFollowFactory then
    factory.MakeSureUnitsFollow(ent, data)
  end

  local producedUnitTemplate = MelonCommander.Units[data.ProducedUnitIdentifier]
  if producedUnitTemplate == nil then return end

  if factory.IsFull(data) then return end

  local timeSinceLastSpawn = CurTime() - ent:GetFactoryLastSpawn()

  local buildTimeMultiplier = data.BuildTimeMultiplier or 1.0
  local buildTime = producedUnitTemplate.BuildTime * buildTimeMultiplier 
  
  if timeSinceLastSpawn >= buildTime then
    local didProduce = factory.ProduceUnit(ent, data)

    if didProduce then
      factory.UpdateLastSpawn(ent, data)
      factory.UpdateUnitCount(ent, data)
    end
  end
end

factory.Draw = function(ent, data)
  if not ent:IsFinishedBuilding() then return end
  local producedUnitTemplate = MelonCommander.Units[data.ProducedUnitIdentifier]
  if producedUnitTemplate == nil then return end

  if data.NoDraw then return end

  local color = ent:GetColor()
  local fullColor = Color(255, 0, 0)

  local lastSpawn = ent:GetFactoryLastSpawn()
  if lastSpawn == nil then return end

  local timeSinceLastSpawn = CurTime() - lastSpawn

  local unitCount = ent:GetFactoryCurrentUnitCount()

  local _, maxs = ent:WorldSpaceAABB()
  local z = maxs.z + 8

  local unitPos = ent:GetPos()
  local barsPos = Vector(unitPos.x, unitPos.y, z)

  local buildTimeMultiplier = data.BuildTimeMultiplier or 1.0
  local buildTime = producedUnitTemplate.BuildTime * buildTimeMultiplier 

  if unitCount < data.MaxUnits then
    MelonCommander.Utility.Render.DrawWorldBar(
      barsPos, 
      timeSinceLastSpawn, 
      buildTime, 
      color, 
      0.25
    )

    barsPos.z = barsPos.z + 10
  end

  local unitRatio = math.Clamp(unitCount / data.MaxUnits, 0.0, 1.0)
  local unitBarColor = color:Lerp(fullColor, unitRatio)

  MelonCommander.Utility.Render.DrawWorldBar(
    barsPos, 
    unitCount, 
    data.MaxUnits, 
    unitBarColor, 
    0.25
  )  
end

