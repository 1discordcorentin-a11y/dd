-- oink.industries
-- lua source: lua/melon_commander/shared/component.lua
-- Component registry. Holds list of all existing logic components.
MelonCommander.Components = MelonCommander.Components or {}

-- Component template class. Holds functionality of the component.
MelonCommander.ComponentTemplateClass = {
  --[[ 
    This table holds definitions of all netvars that this component brings into the unit entity.
    See MelonCommander.CreateComponentNetvar.

    Please don't save all of your state variables using netvars, because networking a lot 
    of values for a big unit count on the map will make the server choke and die painfully. 
    Instead, save values that don't need to appear on the client to component's state
    that is passed in the 'data' argument to all component methods.

    Also, make sure to name your netvars starting with the word 'Unit' to avoid
    collisions with other names.
  ]]--
  Netvars = {},

  -- Can a unit have multiple of this component?
  AllowMultiple = false,

  --[[ 
    ServerInitialize, SharedInitialize and ClientInitialize are the functions that 
    get called by the respective realm each time a unit initalizes.

    ent - Entity of the unit.

    data - Table that gets provided to the component in which it can store
    all the relevant state. It is empty by default. This table doesn't get
    replicated between realms, meaning client and server states are separated.
    Do not store any component-specific data in the entity table itself.
    Your options are only this data table and netvars.
  ]]--

  ServerInitialize = function(ent, data) end,
  SharedInitialize = function(ent, data) end,
  ClientInitialize = function(ent, data) end,

  --[[ 
    ServerRemove, SharedRemove and ClientRemove are the functions that 
    get called by the respective realm each time a unit gets removed from the world.

    ent - Entity of the unit.

    data - Same table that gets passed to ServerInitialize and ClientInitialize. See its comment.
  ]]--

  ServerRemove = function(ent, data) end,
  SharedRemove = function(ent, data) end,
  ClientRemove = function(ent, data) end,

  --[[ 
    ServerThink, SharedThink ClientThink are the functions that 
    get called by the respective realm each time the unit should get a logic update.

    ent - Entity of the unit.

    data - Same table that gets passed to ServerInitialize and ClientInitialize. See its comment.
  ]]--

  ServerThink = function(ent, data) end,
  SharedThink = function(ent, data) end,
  ClientThink = function(ent, data) end,

  --[[ 
    ServerUse and SharedUse are the functions that 
    get called by the respective realm each time the unit gets +used by someone.

    ent - Entity of the unit.

    data - Same table that gets passed to ServerInitialize and ClientInitialize. See its comment.

    enginePlayer - The player that initiated the use command.
  ]]--

  ServerUse = function(ent, data, enginePlayer) end,
  SharedUse = function(ent, data, enginePlayer) end,

  --[[ 
    Draw is the function that gets called when the entity is about to render itself on 
    the client side.

    ent - Entity of the unit.

    data - Same table that gets passed to ClientThink. See its comment.
  ]]--
  Draw = function(ent, data) end,

  --[[
      OnTookDamage and OnDealtDamage are the respective functions that get called
      when the unit either deals or takes damage.

      Gets called only on the server.

      ent - Entity of the unit.

      data - Same table that gets passed to ServerThink. See its comment.

      damage - the amount of damage this unit was attacked for.

      attacker/victim - the attacker or victim unit entity.
  ]]--
  OnTookDamage = function(ent, data, damage, attacker) end,
  OnDealtDamage = function(ent, data, damage, victim) end,

  --[[
      OnUseWeapon gets called whenever this unit uses its weapon.
      Gets called only on the server.

      ent - Entity of the unit.

      data - Same table that gets passed to ServerThink. See its comment.

      victim - Who is this unit shooting at?
  ]]--
  OnUseWeapon = function(ent, data, victim) end,


  --[[
      OnOwnerChanged gets called whenver this unit goes under control of another player.
      Gets called only on the server.

      ent - Entity of the unit.

      data - Same table that gets passed to ServerThink. See its comment.
      
      oldOwner - Player identifier of this unit's previous owner.

      newOwner - Player identifier of this unit's new owner.
  ]]--
  OnOwnerChanged = function(ent, data, oldOwner, newOwner) end,

  --[[
      OnReset gets called when the map is cleaned after the match ends.
      Gets called only on the server.

      ent - Entity of the unit.

      data - Same table that gets passed to ServerThink. See its comment.
  ]]--
  OnReset = function(ent, data) end
}

function MelonCommander.RegisterComponentTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  local entry = MelonCommander.Components[identifier]
  if entry ~= nil then return entry end

  entry = MelonCommander.Utility.Table.Copy(MelonCommander.ComponentTemplateClass)

  local shouldNotRegister = hook.Call(MelonCommander.Hook.PreRegisterComponentTemplate, nil, entry, identifier)
  if shouldNotRegister then return entry end

  MelonCommander.Components[identifier] = entry

  hook.Call(MelonCommander.Hook.PostRegisterComponentTemplate, nil, entry, identifier)

  return entry
end

function MelonCommander.UnregisterComponentTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  MelonCommander.Components[identifier] = nil
end

function MelonCommander.CreateComponent(identifier, parameters)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  local component = MelonCommander.Components[identifier]
  if component == nil then
    error("component with identifier "..identifier.." was not found")
    return
  end

  local instance = MelonCommander.Utility.Table.ReadOnly(component)

  return {
    Identifier = identifier,
    Instance = instance,
    Parameters = parameters
  }
end

-- Name can be anything. For t, see a simple table below.
function MelonCommander.CreateComponentNetvar(t, name)
  if type(t) ~= "string" then
    error("didn't pass string to type")
    return
  end

  if type(name) ~= "string" then
    error("didn't pass string to name")
    return
  end

  local supportedTypes = {
    "String",
    "Bool",
    "Float",
    "Int",
    "Vector",
    "Angle",
    "Entity"
  }

  if not table.HasValue(supportedTypes, t) then
    error("invalid netvar type "..t)
    return
  end

  return {
    Name = name,
    Type = t
  }
end

