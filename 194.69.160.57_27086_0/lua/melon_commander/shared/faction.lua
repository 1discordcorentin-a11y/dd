-- oink.industries
-- lua source: lua/melon_commander/shared/faction.lua
-- Faction registry. Holds list of all existing factions.
MelonCommander.Factions = MelonCommander.Factions or {}

-- Faction template class. Holds information about a faction.
MelonCommander.FactionTemplateClass = {
  -- The nice name of this faction
  DisplayName = "",

  -- Description of this faction
  Description = "",
  
  -- This unit will be spawned at the player's starting location when the match starts.
  StartingUnit = "",

  -- List of units that this faction can build.
  AvailableUnits = {}
}

function MelonCommander.RegisterFactionTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  local entry = MelonCommander.Factions[identifier]
  if entry ~= nil then return entry end

  entry = MelonCommander.Utility.Table.Copy(MelonCommander.FactionTemplateClass)

  local shouldNotRegister = hook.Call(MelonCommander.Hook.PreRegisterFactionTemplate, nil, entry, identifier)
  if shouldNotRegister then return entry end

  MelonCommander.Factions[identifier] = entry

  hook.Call(MelonCommander.Hook.PostRegisterFactionTemplate, nil, entry, identifier)
  
  return entry
end

function MelonCommander.UnregisterFactionTemplate(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  MelonCommander.Factions[identifier] = nil
end

function MelonCommander.DoesFactionExist(identifier)
  if type(identifier) ~= "string" then
    error("the identifier passed into this function should be of type 'string'")
    return
  end

  return MelonCommander.Factions[identifier] ~= nil
end
