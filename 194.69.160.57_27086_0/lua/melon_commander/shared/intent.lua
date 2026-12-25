-- oink.industries
-- lua source: lua/melon_commander/shared/intent.lua
MelonCommander.PlayerIntentKind = {
  None = "None",

  PlaceUnitAtCrosshair = "PlaceUnitAtCrosshair",
  IssueUnitOrder = "IssueUnitOrder",
  FireSuperWeapon = "FireSuperWeapon",
  SellUnit = "SellUnit",
  RepairBuilding = "RepairBuilding"
}

MelonCommander.PlayerIntentParameterClasses = {
  [MelonCommander.PlayerIntentKind.PlaceUnitAtCrosshair] = {
    -- Which unit are we placing?
    UnitIdentifier = "",

    -- Direct parameters in case if this order is not issued by a real player
    Position = nil,
    Angles = nil,
    AsTurret = false
  },
  [MelonCommander.PlayerIntentKind.IssueUnitOrder] = {
    ClearRallyPoints = true,
    MaintainFormation = false,
    ForceDirectMove = false,

    -- Direct parameters in case if this order is not issued by a real player
    Position = nil,
    Entity = NULL,
    Units = nil
  },
  [MelonCommander.PlayerIntentKind.FireSuperWeapon] = {
    -- SuperWeapon unit entity
    Entity = NULL,

    -- Direct parameters in case if this order is not issued by a real player
    Position = nil,
    HitEntity = NULL
  },
  [MelonCommander.PlayerIntentKind.SellUnit] = {},
  [MelonCommander.PlayerIntentKind.RepairBuilding] = {}
}

-- What is the player about to do? Place a unit? Call in an orbital strike?
MelonCommander.PlayerIntentClass = {
  Kind = MelonCommander.PlayerIntentKind.None,

  -- Intent parameters (what kind of unit we are placing, which orientation, etc.)
  Parameters = {}
}

function MelonCommander.CreatePlayerIntent(kind, parameters)
  kind = kind or MelonCommander.PlayerIntentKind.None
  parameters = parameters or {}

  local intent = MelonCommander.Utility.Table.Copy(MelonCommander.PlayerIntentClass)
  intent.Kind = kind
  intent.Parameters = parameters

  return intent
end

function MelonCommander.CreatePlayerIntentParameters(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  local cls = MelonCommander.PlayerIntentParameterClasses[identifier]
  if cls == nil then return end

  local parameters = MelonCommander.Utility.Table.Copy(cls)
  return parameters
end

function MelonCommander.AdjustPlacingUnit(unit, unitTemplate, spawnPos, spawnAngle, doSpawn)
  spawnAngle = spawnAngle:Forward():GetNegated():Angle()
  spawnAngle = Angle(0.0, spawnAngle.y, 0.0)

  local up = spawnAngle:Up()
  spawnAngle:RotateAroundAxis(up, 180)
  spawnAngle:RotateAroundAxis(up, unitTemplate.SpawnRotation)

  unit:SetPos(spawnPos)
  unit:SetAngles(spawnAngle)

  if doSpawn then
    unit:Spawn()
  end

  local unitSpawnOffset

  if unitTemplate.SpawnOffset ~= nil then
    unitSpawnOffset = unitTemplate.SpawnOffset
  else
    local unitModelRadius = unit:GetModelRadius() or 1
    unitSpawnOffset = Vector(0, 0, unitModelRadius)
  end

  unit:SetPos(spawnPos + unitSpawnOffset)
end

