-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/unit_transport.lua
local unitTransport = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.UnitTransport
)

unitTransport.GlobalContainers = unitTransport.GlobalContainers or {}

unitTransport.GetContainerTable = function(ent, data)
  local index = data.GlobalContainerIndex
  if index ~= nil then
    return unitTransport.GlobalContainers[index]
  end

  return data.Container
end

unitTransport.SetContainerTable = function(ent, data, container)
  local index = data.GlobalContainerIndex
  if index ~= nil then
    unitTransport.GlobalContainers[index] = container
    return
  end

  data.Container = container
end

unitTransport.CreateGlobalContainer = function(ent, data)
  local index = data.GlobalContainerIndex
  if index == nil then return end

  if unitTransport.GlobalContainers[index] ~= nil then return end
  unitTransport.GlobalContainers[index] = {}
end

unitTransport.RemoveGlobalContainer = function(ent, data)
  local index = data.GlobalContainerIndex
  if index == nil then return end

  unitTransport.GlobalContainers[index] = nil
end

unitTransport.GatherAffectedUnits = function(ent, data)
  local result = {}
  
  local cap = data.Cap or 0
  local affectRadius = data.AffectRadius or 250.0
  
  local entsAround = ents.FindInSphere(ent:GetPos(), affectRadius)

  local c = 0
  for k, v in ipairs(ents.FindByClass("ent_melon_commander_unit")) do
    if v == ent then continue end
    if not MelonCommander.IsEntityUnit(v) then continue end
    if not v:IsFinishedBuilding() then continue end
    if v:GetUnitOwner() ~= ent:GetUnitOwner() then continue end
    
    if v:HasFlag(MelonCommander.UnitFlags.Building) then continue end
    if v:HasFlag(MelonCommander.UnitFlags.Prop) then continue end

    local vTemplate = v:GetUnitTemplate()
    if not vTemplate.Transportable then continue end

    local distance = 0.0
    if data.HorizontalRadius then
      distance = ent:GetPos():Distance2D(v:GetPos())
    else
      distance = ent:GetPos():Distance(v:GetPos())
    end

    if distance > affectRadius then continue end

    table.insert(result, v)
    c = c + 1

    if cap > 0 and c >= cap then break end
  end

  return result
end

unitTransport.Evacuate = function(ent, data)
  local transportUnitState = ent:GetUnitState()
  if transportUnitState == nil then return end

  local evacuateRadius = data.AffectRadius or 250.0
  local container = unitTransport.GetContainerTable(ent, data)
  for k, v in ipairs(container) do
    v:PutIntoGame()

    local evacuatePos = ent:GetPos()

    evacuatePos = evacuatePos + Vector(
      math.random(-evacuateRadius, evacuateRadius), 
      math.random(-evacuateRadius, evacuateRadius), 
      30
    )

    v:SetPos(evacuatePos)

    local vState = v:GetUnitState()

    v:ClearRallyPoints()

    if data.RallyUnder then
      v:SetRallyPoint(MelonCommander.Utility.Space.GetGroundPos(ent:GetPos()))
    elseif data.ReplicateRallyPoints then
      if #transportUnitState.RallyPoints == 0 then
        local unitRallyPoint = transportUnitState.CurrentRallyPoint
        if unitRallyPoint == nil then
          local autoRallyDistance = data.AutoRallyDistance or 50.0
          unitRallyPoint = evacuatePos + v:GetAngles():Forward() * autoRallyDistance
        end
        
        unitRallyPoint = MelonCommander.Utility.Space.GetGroundPos(unitRallyPoint)
        v:AddRallyPoint(unitRallyPoint)
      else
        vState.RallyPoints = table.Copy(transportUnitState.RallyPoints)
      end

      v:ReplicateRallyPoints()
    end

    local noCollide = constraint.NoCollide(v, ent, 0, 0, true)
    if not noCollide then continue end

    timer.Simple(10.0, function()
      if not IsValid(noCollide) then return end
      noCollide:Remove()
    end)
  end

  unitTransport.SetContainerTable(ent, data, {})
end

unitTransport.Contain = function(ent, data)
  local container = unitTransport.GetContainerTable(ent, data)

  local affectedUnits = unitTransport.GatherAffectedUnits(ent, data)
  for k, v in ipairs(affectedUnits) do
    v:TakeOutOfGame()
    v:SetPos(Vector(0, 0, 0))

    v:ClearRallyPoints()

    table.insert(container, v)
  end
end

unitTransport.ServerRemove = function(ent, data)
  if data.GlobalContainerIndex ~= nil then return end
  
  unitTransport.Evacuate(ent, data)
end

unitTransport.ServerInitialize = function(ent, data)
  data.NextUse = CurTime()

  if data.Channel ~= nil then
    data.GlobalContainerIndex = ent:GetUnitOwner()..":"..data.Channel

    unitTransport.CreateGlobalContainer(ent, data)
  else
    unitTransport.SetContainerTable(ent, data, {})
  end
end

unitTransport.ServerUse = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local curTime = CurTime()
  if curTime < data.NextUse then return end

  local snd

  local shouldEvacuate = false
  local container = unitTransport.GetContainerTable(ent, data)
  if #container > 0 then
    shouldEvacuate = true
  end

  if shouldEvacuate then
    unitTransport.Evacuate(ent, data)
    data.ShouldEvacuate = false

    snd = "doors/door_metal_thin_open1.wav"
  else
    unitTransport.Contain(ent, data)
    data.ShouldEvacuate = true

    snd = "doors/door_metal_thin_close2.wav"
  end

  local useDelay = data.UseDelay or 1.0

  sound.Play(snd, ent:GetPos(), 75, 100, 1.0)
  data.NextUse = curTime + useDelay
end

