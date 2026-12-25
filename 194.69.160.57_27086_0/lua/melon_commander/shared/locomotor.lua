-- oink.industries
-- lua source: lua/melon_commander/shared/locomotor.lua
-- Locomotor registry.
MelonCommander.Locomotors = MelonCommander.Locomotors or {}

MelonCommander.LocomotorMoveType = {
  Ground = 1,
  Air = 2
}

-- Locomotor template class. Holds locomotor stats.
MelonCommander.LocomotorTemplateClass = {
  -- MoveType defines how this unit will move (ground, air, etc.)
  MoveType = MelonCommander.LocomotorMoveType.Ground,

  -- Speed defines how fast this unit will move in units per second.
  Speed = 1,

  -- Height defines how high above the ground this unit will fly.
  Height = 0,

  -- Should the unit circle around while it's standing in place if it's flying?
  FlyCircleAround = false,

  -- Should the unit adjust its height according to rally point?
  AlterHeight = true
}

function MelonCommander.RegisterLocomotorTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  local entry = MelonCommander.Locomotors[identifier]
  if entry ~= nil then return entry end

  entry = MelonCommander.Utility.Table.Copy(MelonCommander.LocomotorTemplateClass)

  local shouldNotRegister = hook.Call(MelonCommander.Hook.PreRegisterLocomotorTemplate, nil, entry, identifier)
  if shouldNotRegister then return entry end

  MelonCommander.Locomotors[identifier] = entry

  hook.Call(MelonCommander.Hook.PostRegisterLocomotorTemplate, nil, entry, identifier)

  return entry
end

function MelonCommander.UnregisterLocomotorTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  MelonCommander.Locomotors[identifier] = nil
end
