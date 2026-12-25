-- oink.industries
-- lua source: lua/melon_commander/shared/unit.lua
-- Unit registry. Holds list of all existing units.
MelonCommander.Units = MelonCommander.Units or {}

MelonCommander.UnitCategory = {
  Units = "Units",
  Buildings = "Buildings",
  Construction = "Construction",
  Other = "Other"
}

MelonCommander.UnitCategoryIcon = {
  [MelonCommander.UnitCategory.Units] = "icon16/gun.png",
  [MelonCommander.UnitCategory.Buildings] = "icon16/building.png",
  [MelonCommander.UnitCategory.Construction] = "icon16/bricks.png",
  [MelonCommander.UnitCategory.Other] = "icon16/monkey.png",
}

MelonCommander.UnitFlags = {
  Ground = "Ground",
  Air = "Air",
  Hover = "Hover",
  Building = "Building",
  Prop = "Prop",
  Outpost = "Outpost",
  Weldable = "Weldable",
  Scout = "Scout",
  PointOfInterest = "PointOfInterest",
  BaseDefense = "BaseDefense"
}

-- Unit template class. Holds stats definitions and functionality of a unit.
MelonCommander.UnitTemplateClass = {
  --[[
    DisplayName is the name of the unit that will be rendered 
    to the UI when the player requests information about this unit.
  ]]--
  DisplayName = "",

  --[[
    Description is the summary description of the unit that will be rendered
    to the UI when the player requests information about this unit.
  ]]--
  Description = "",

  --[[ 
    Category is the category in which this unit will be available for building.
    There are some standard categories above the definition of this class.
  ]]--
  Category = "",
  
  CanBeTurret = true,

  -- Buildable defines whether or not this unit can be built by a player.
  Buildable = false,

  -- BuildCost is the amount of water it costs for the player to build this unit.
  BuildCost = 0,

  -- BuildTime is how long in seconds it will take for this unit to become usable after purchase.
  BuildTime = 0.0,

  -- BuildLimit is the maximum amount of this unit a single player can posess at a time. 0 = no limit
  BuildLimit = 0,

  -- OutpostRadius is the radius in which the player can build units around this unit.
  OutpostRadius = 0,

  -- The unit will be moved by this offset when it's purchased. Is a vector.
  SpawnOffset = nil,

  -- The unit's yaw will be rotated by this amount of degrees when it's spawned.
  SpawnRotation = 0,

  -- Can this unit be selected?
  Selectable = true,

  -- Can this unit be healed?
  Healable = true,

  -- Can this unit be sold?
  Sellable = true,

  -- Can this unit be targeted by weapons?
  Targetable = true,

  -- Should this unit stay existing between matches?
  Persistent = false,

  -- Can the player repair this building/prop?
  Repairable = true,

  -- Should this unit never go dormant (always transmit it to clients)?
  NeverDormant = false,

  -- Can the owner set this unit's rally point even though it might not have a locomotor to move with?
  CanSetRallyPoint = false,

  -- Loop sound that will play from this unit
  LoopSound = nil,

  -- Can this unit be put into transports?
  Transportable = true,

  -- Should the unit face the position it's moving to?
  ShouldFaceMoveTarget = false,
  
  -- What space does this unit require around itself to be placed?
  SpaceRequired = 10.0,

  -- General flags that are used across the entire game.
  Flags = {},

  -- How often a unit thinks on the server. By default its 0.3 seconds if a unit has either a weapon or a locomotor, and 1 second if it doesn't.
  ThinkDelay = nil,

  -- Additional brightness that will be added to this unit's color.
  AdditionalBrightness = 0.0,

  -- Components is the list of logic components of this unit. See component.lua
  Components = {},

  -- Should AI not stick this unit to ground when building it from the build order?
  ShouldNotStickToGround = false,

  -- Weapon is the weapon this unit uses to attack enemies. See weapon.lua
  Weapon = "",

  -- Locomotor defines how this unit will move around the world. See locomotor.lua
  Locomotor = "",

  -- Helper functions

  GetNamedComponent = function(self, name)
    for k, v in self.Components do
      if v.Identifier == name then return v end
    end

    return nil
  end
}

function MelonCommander.RegisterUnitTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  local entry = MelonCommander.Units[identifier]
  if entry ~= nil then return entry end

  entry = MelonCommander.Utility.Table.Copy(MelonCommander.UnitTemplateClass)

  local shouldNotRegister = hook.Call(MelonCommander.Hook.PreRegisterUnitTemplate, nil, entry, identifier)
  if shouldNotRegister then return entry end

  MelonCommander.Units[identifier] = entry

  hook.Call(MelonCommander.Hook.PostRegisterUnitTemplate, nil, entry, identifier)
  
  return entry
end

function MelonCommander.UnregisterUnitTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  MelonCommander.Units[identifier] = nil
end

function MelonCommander.DoesUnitExist(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end
  
  return MelonCommander.Units[identifier] ~= nil
end

function MelonCommander.IsEntityUnit(ent)
  return IsValid(ent) and ent.MelonCommanderUnitState ~= nil
end

function MelonCommander.GetUnitTemplateComponent(unitIdentifier, componentIdentifier)
  local unitTemplate = MelonCommander.Units[unitIdentifier]
  if unitTemplate == nil then return end

  for k, v in ipairs(unitTemplate.Components) do
    if v.Identifier == componentIdentifier then return v end
  end

  return nil
end
