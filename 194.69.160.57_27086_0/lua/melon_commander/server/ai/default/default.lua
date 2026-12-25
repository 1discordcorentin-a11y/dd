-- oink.industries
-- lua source: lua/melon_commander/server/ai/default/default.lua
local defaultAI = MelonCommander.AI.RegisterProvider(MelonCommander.AI.DefaultProvider)

-- We now have an empty table that we can play with. The only thing you NEED to set is the Think function. You should run your logic there.

-- This is the information storage of each bot player. It gets passed in the "aiState" parameter to the Think function.
-- Each provider has its own data structure here.
defaultAI.StateClass = {
  -- Where should we rotate the entire build order to face our enemies?
  BaseYaw = nil,

  -- Main base build order state.
  MainBaseBuilds = {},

  -- Tracked army units that should be attacking enemies.
  TrackedUnits = {}
}

-- The following stuff gets filled in neighbour files.

-- Every faction's build order.
defaultAI.BuildOrders = {}
-- Every faction's unit composition.
defaultAI.ArmyTeams = {}
-- Special building/unit interactions.
defaultAI.SpecialInteractions = {}

-- The following functions are unique to this AI provider. You can skip everything right until Think.

defaultAI.CreateBuildOrderEntry = function(buildName, unitIdentifier, offsetFromOutpost, buildAngle, keepAlive, asTurret)
  return {
    BuildName = buildName,
    UnitIdentifier = unitIdentifier,
    OffsetFromOutpost = offsetFromOutpost,
    BuildAngle = buildAngle,
    KeepAlive = keepAlive,
    AsTurret = asTurret
  }
end

defaultAI.CalculateBaseYaw = function(plyIdentifier)
  local startingUnit = MelonCommander.StartingUnits[plyIdentifier]
  if not IsValid(startingUnit) then return 0.0 end

  local basesCenter = Vector(0.0, 0.0, 0.0)
  local basesCount = 0

  for otherIdentifier, otherStartingUnit in pairs(MelonCommander.StartingUnits) do
    if otherIdentifier == plyIdentifier then continue end
    if not IsValid(otherStartingUnit) then continue end

    basesCenter = basesCenter + otherStartingUnit:GetPos()
    basesCount = basesCount + 1
  end

  if basesCount == 0 then
    return 0.0
  end

  basesCenter = basesCenter / basesCount

  local lookDirection = basesCenter - startingUnit:GetPos()
  lookDirection.z = 0.0

  if lookDirection:LengthSqr() == 0 then
    return 0.0
  end

  return lookDirection:Angle().y + 90
end

defaultAI.ProcessSpecialInteractions = function(plyIdentifier, ply, aiState)
  local currentFactionSpecialInteractions = defaultAI.SpecialInteractions[ply.Faction]
  if currentFactionSpecialInteractions == nil then return end

  for k, v in pairs(currentFactionSpecialInteractions) do
      local interactWithUnit = aiState.MainBaseBuilds[k]
      if not IsValid(interactWithUnit) then continue end

      v(ply, plyIdentifier, interactWithUnit, aiState)
  end
end

defaultAI.CollectArmyTeams = function(plyIdentifier, ply, aiState)
  if not MelonCommander.IsPlaying() then return end

  local currentFactionArmyTeams = defaultAI.ArmyTeams[ply.Faction]
  if currentFactionArmyTeams == nil then return end

  local factoryComponentIdentifier = MelonCommander.Expansions.Base.Component.Factory
  local factoryComponentEntry = MelonCommander.Components[factoryComponentIdentifier]

  local teams = {}

  for k, v in pairs(currentFactionArmyTeams) do
    local teamUnits = {}
    local isFull = true

    for fk, f in ipairs(v) do
      local factoryBuilding = aiState.MainBaseBuilds[f]
      if not IsValid(factoryBuilding) then 
        isFull = false
        break 
      end

      local factoryState = factoryBuilding:GetComponentState(factoryComponentIdentifier)
      if factoryState == nil then
        error("AI error: "..f.." considered as factory even though it's not") 
        continue 
      end

      if factoryComponentEntry.IsFull(factoryState) then
        table.Add(teamUnits, factoryState.Units)
      else
        isFull = false
        break
      end
    end

    if isFull then
      teams[k] = teamUnits
    end
  end

  return teams
end

defaultAI.AttackClosestEnemyOutpost = function(plyIdentifier, ply, aiState, units)
  if not MelonCommander.IsPlaying() then return end

  local filteredUnits = {}
  for k, v in pairs(units) do
    if not MelonCommander.IsEntityUnit(v) then continue end 

    local unitTarget = v:GetUnitTarget()
    if MelonCommander.IsEntityUnit(unitTarget) and v:CanReachTarget(unitTarget, v:GetPos()) then
      v:ClearRallyPoints()
      continue 
    end

    if v:GetRallyPoint() ~= nil or #v:GetUnitState().RallyPoints > 1 then continue end

    table.insert(filteredUnits, v)
  end

  if #filteredUnits == 0 then return end

  local closest = nil
  local closestDistance = 999999

  for k, v in pairs(MelonCommander.Outposts) do
    local outpostOwner = v:GetUnitOwner()
    if outpostOwner == "" then continue end

    if outpostOwner == plyIdentifier then continue end
    if MelonCommander.IsSameAlliance(ply.Alliance, v:GetBelongingAlliance()) then continue end

    local distance = v:GetPos():Distance2D(filteredUnits[1]:GetPos())
    if distance < closestDistance then
      closestDistance = distance
      closest = v
    end
  end

  if closest == nil then return end

  MelonCommander.AI.IssueUnitOrder(plyIdentifier, ply, filteredUnits, closest:GetPos(), NULL, false)
end

defaultAI.ClearDeadTrackedUnits = function(aiState)
  for k, v in pairs(aiState.TrackedUnits) do
    if not MelonCommander.IsEntityUnit(v) then aiState.TrackedUnits[k] = nil end
  end
end

defaultAI.UseScouts = function(plyIdentifier, ply, aiState)
  local allUnits = ents.GetAll()
  local pointsOfInterest = {}
  local botUnits = {}

  -- Collect uncaptured points of interest.
  for k, v in ipairs(allUnits) do
    if not MelonCommander.IsEntityUnit(v) then continue end

    local unitOwner = v:GetUnitOwner()
    local isOwnUnit = unitOwner == plyIdentifier
    if isOwnUnit then
      table.insert(botUnits, v)
    end

    if not v:HasFlag(MelonCommander.UnitFlags.PointOfInterest) then continue end

    local isAlly = isOwnUnit or MelonCommander.IsSameAlliance(ply.Alliance, v:GetBelongingAlliance())
    if isAlly and unitOwner ~= "" and v:GetUnitCapturePercent() >= 100 then continue end

    table.insert(pointsOfInterest, v)
  end

  if #pointsOfInterest == 0 then return end

  -- Send idle scouts.
  for k, v in ipairs(botUnits) do
    if not MelonCommander.IsEntityUnit(v) then continue end
    if v:GetUnitOwner() ~= plyIdentifier then continue end

    if not v:HasFlag(MelonCommander.UnitFlags.Scout) then continue end
    if not v:IsFinishedBuilding() then continue end

    if v:GetRallyPoint() ~= nil then continue end 

    -- Find closest uncaptured/enemy outpost and send scouts there.

    local closest = nil
    local closestDistance = 999999

    for j, p in ipairs(pointsOfInterest) do
      local distance = p:GetPos():Distance2D(v:GetPos())
      if distance < closestDistance then
        closestDistance = distance
        closest = p
      end
    end

    MelonCommander.AI.IssueUnitOrder(plyIdentifier, ply, { v }, closest:GetPos(), NULL)
  end
end

defaultAI.MaintainBuildOrder = function(plyIdentifier, ply, aiState)
  if not MelonCommander.IsPlaying() then return end

  local currentFactionBuildOrder = defaultAI.BuildOrders[ply.Faction]
  if currentFactionBuildOrder == nil then return end

  local startingUnit = MelonCommander.StartingUnits[plyIdentifier]
  if not IsValid(startingUnit) then return end

  local baseYaw = aiState.BaseYaw or 0.0
  local baseAngle = Angle(0.0, baseYaw, 0.0)

  for k, v in ipairs(currentFactionBuildOrder) do
    local unitTemplate = MelonCommander.Units[v.UnitIdentifier]
    if unitTemplate == nil then continue end

    local building = aiState.MainBaseBuilds[v.BuildName]
    local rotatedOffset = Vector(v.OffsetFromOutpost)
    rotatedOffset:Rotate(baseAngle)

    local buildPos = startingUnit:GetPos() + rotatedOffset
    local buildAngle = Angle(v.BuildAngle.p, v.BuildAngle.y + baseYaw, v.BuildAngle.r)

    if not unitTemplate.ShouldNotStickToGround then
      buildPos = MelonCommander.Utility.Space.GetGroundPos(buildPos)
    end

    -- Buildings that were never there.
    if building == nil then
      local unit = MelonCommander.AI.Build(plyIdentifier, ply, v.UnitIdentifier, buildPos, buildAngle, v.AsTurret)

      if not IsValid(unit) then break end
      aiState.MainBaseBuilds[v.BuildName] = unit

      return
    end

    -- Buildings that were there previously but got demolished.
    if not IsValid(building) and v.KeepAlive then
      local unit = MelonCommander.AI.Build(plyIdentifier, ply, v.UnitIdentifier, buildPos, buildAngle, v.AsTurret)

      if not IsValid(unit) then break end
      aiState.MainBaseBuilds[v.BuildName] = unit

      return
    end
  end
end

-- Some common superweapon usages.

defaultAI.UseSuperWeaponOnBiggestIncomeEnemyBase = function(ply, plyIdentifier, unitEnt, aiState)
  local superweaponComponent = MelonCommander.Components[MelonCommander.Expansions.Base.Component.SuperWeapon]
  if superweaponComponent == nil then return end

  if not superweaponComponent.IsArmed(unitEnt) then return end
  
  -- Decimate player with the biggest income.
  local chosenPlyIdentifier = nil
  local bestIncome = 0
  for k, v in pairs(MelonCommander.Players) do
    if k == plyIdentifier then continue end
    if not MelonCommander.IsPlayerActive(v) then continue end
    if MelonCommander.IsSameAlliance(v.Alliance, ply.Alliance) then continue end

    if v.WaterPerSecond > bestIncome then
      bestIncome = v.WaterPerSecond
      chosenPlyIdentifier = k
    end
  end

  if chosenPlyIdentifier == nil then return end
  local startingUnit = MelonCommander.StartingUnits[chosenPlyIdentifier]
  if not IsValid(startingUnit) then return end

  MelonCommander.AI.FireSuperWeapon(plyIdentifier, ply, unitEnt, startingUnit:GetPos(), startingUnit)
end

defaultAI.UseSuperWeaponOnMostSpammedUnit = function(ply, plyIdentifier, unitEnt, aiState)
  -- Find which unit is spammed the most by the closest enemy player and shoot the closest one of this type.

  local closestPlyIdentifier = nil
  local closestDistance = 999999
  for k, v in pairs(MelonCommander.StartingUnits) do
    if not MelonCommander.IsEntityUnit(v) then continue end
    if v:GetUnitOwner() == plyIdentifier then continue end
    if MelonCommander.IsSameAlliance(MelonCommander.Players[k].Alliance, ply.Alliance) then continue end

    local distance = v:GetPos():Distance2D(unitEnt:GetPos())
    if distance < closestDistance then
      closestDistance = distance
      closestPlyIdentifier = k
    end
  end

  if closestPlyIdentifier == nil then return end

  local unitScore = {}
  local potentialTargets = {}

  local allUnits = ents.FindByClass("ent_melon_commander_unit")
  for k, v in ipairs(allUnits) do
    if v:GetUnitOwner() ~= closestPlyIdentifier then continue end
    if v:HasOneOfFlags({
      MelonCommander.UnitFlags.Prop,
      MelonCommander.UnitFlags.Building
    }) then continue end

    local unitIdentifier = v:GetUnitIdentifier()
    local currentScore = unitScore[unitIdentifier] 
    if currentScore == nil then currentScore = 0 end
    
    unitScore[unitIdentifier] = currentScore + 1

    table.insert(potentialTargets, v)
  end

  local winner = table.GetWinningKey(unitScore)
  if winner == nil then return end

  local closestUnit = nil
  closestDistance = 999999

  for k, v in ipairs(potentialTargets) do
    if v:GetUnitIdentifier() ~= winner then continue end

    local distance = v:GetPos():Distance2D(unitEnt:GetPos())
    if distance < closestDistance then
      closestDistance = distance
      closestUnit = v
    end
  end

  if closestUnit == nil then return end

  MelonCommander.AI.FireSuperWeapon(plyIdentifier, ply, unitEnt, closestUnit:GetPos(), closestUnit)
end

-- The core of your AI. Runs every real second.
defaultAI.Think = function(plyIdentifier, ply, aiState)
  if aiState.BaseYaw == nil then
    aiState.BaseYaw = defaultAI.CalculateBaseYaw(plyIdentifier)
  end

  defaultAI.MaintainBuildOrder(plyIdentifier, ply, aiState)
  defaultAI.UseScouts(plyIdentifier, ply, aiState)

  local teams = defaultAI.CollectArmyTeams(plyIdentifier, ply, aiState)
  if teams == nil then return end

  for k, v in pairs(teams) do
    for _, u in pairs(v) do
      if aiState.TrackedUnits[u:EntIndex()] ~= nil then continue end

      aiState.TrackedUnits[u:EntIndex()] = u
    end
  end

  defaultAI.AttackClosestEnemyOutpost(plyIdentifier, ply, aiState, aiState.TrackedUnits)
  defaultAI.ClearDeadTrackedUnits(aiState)

  defaultAI.ProcessSpecialInteractions(plyIdentifier, ply, aiState)
end

include("vanilla.lua")
include("void.lua")
include("falcon.lua")
include("empire.lua")

