-- oink.industries
-- lua source: lua/melon_commander/shared/state.lua
-- Unit state class. Assigned to the unit entity each time a unit is created.
MelonCommander.UnitStateClass = {
  -- UnitIdentifier is the identifier this unit has been registered with.
  UnitIdentifier = "",

  -- UnitTemplate is a readonly reference to the registered template of this unit.  
  UnitTemplate = nil,

  -- WeaponTemplate is a readonly reference to the registered weapon template of this unit. Shortcut to MelonCommander.Weapons[UnitTemplate.Weapon]  
  WeaponTemplate = nil,

  -- LocomotorTemplate is a readonly reference to the registered locomotor template of this unit. Shortcut to MelonCommander.Locomotors[UnitTemplate.Locomotor]  
  LocomotorTemplate = nil,

  -- ComponentStates holds the state tables of all components that are attached to this unit.
  ComponentStates = nil,

  -- WeaponState holds the state table of the weapon of this unit.
  WeaponState = nil,

  -- LocomotorState holds the state table of the locomotor of this unit.
  LocomotorState = nil,

  -- FlagsCache is a table that holds keys of the flags this unit has. This allows for a efficient flag querying.
  FlagsCache = {},

  -- Stack of rally points this unit should move along.
  RallyPoints = {},

  -- Rally point the unit is moving to right now.
  CurrentRallyPoint = nil,

  -- Is the target forced by a player intent?
  IsTargetForced = false,
}

function MelonCommander.CreateLocomotorState()
  return {}
end

function MelonCommander.CreateWeaponState(weaponIdentifier)
  if type(weaponIdentifier) ~= "string" then
    error("the weaponIdentifier passed into this function should be of type 'string'")
    return
  end

  local weaponTemplate = MelonCommander.Weapons[weaponIdentifier]
  if weaponTemplate == nil then
    error("tried to create a non existing weapon "..weaponIdentifier)
    return
  end

  return {
    NextAttack = 0.0,
    Clip = weaponTemplate.ClipSize,
    NextLeap = 0.0,
    NextTargetSearch = 0.0
  }
end

function MelonCommander.CreateComponentState(params)
  if params ~= nil then
    return MelonCommander.Utility.Table.Copy(params)
  end

  return {}
end

function MelonCommander.CreateUnitState(unitIdentifier)
  if type(unitIdentifier) ~= "string" then
    error("the unitIdentifier passed into this function should be of type 'string'")
    return
  end

  local unitTemplate = MelonCommander.Units[unitIdentifier]
  if unitTemplate == nil then
    error("tried to create a non existing unit "..unitIdentifier)
    return
  end

  local state = MelonCommander.Utility.Table.Copy(MelonCommander.UnitStateClass)
  state.UnitIdentifier = unitIdentifier
  state.UnitTemplate = MelonCommander.Utility.Table.ReadOnly(unitTemplate)
  state.ComponentStates = {}
  state.FlagCache = {}
  state.RallyPoints = {}

  for k, v in ipairs(unitTemplate.Flags) do
    state.FlagCache[v] = true
  end

  if unitTemplate.Weapon ~= "" then
    local weaponTemplate = MelonCommander.Weapons[unitTemplate.Weapon]

    state.WeaponTemplate = MelonCommander.Utility.Table.ReadOnly(weaponTemplate)
    state.WeaponState = MelonCommander.CreateWeaponState(unitTemplate.Weapon)
  end

  if unitTemplate.Locomotor ~= "" then
    local locomotorTemplate = MelonCommander.Locomotors[unitTemplate.Locomotor]

    state.LocomotorTemplate = MelonCommander.Utility.Table.ReadOnly(locomotorTemplate)
    state.LocomotorState = MelonCommander.CreateLocomotorState(unitTemplate.Locomotor)
  end

  local hasComponent = {}

  for k, v in ipairs(unitTemplate.Components) do
    if not v.Instance.AllowMultiple and hasComponent[v.Identifier] then
      error("duplicate component "..v.Identifier.." in unit "..unitIdentifier)
      return nil
    end

    hasComponent[v.Identifier] = true

    state.ComponentStates[k] = MelonCommander.CreateComponentState(v.Parameters)
  end

  return state
end
