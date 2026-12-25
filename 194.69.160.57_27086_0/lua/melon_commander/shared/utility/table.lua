-- oink.industries
-- lua source: lua/melon_commander/shared/utility/table.lua
-- Table utilities
MelonCommander.Utility.Table = {}

-- Most of these functions are just straight up vanilla "table" copies, but with nil checking for safety

function MelonCommander.Utility.Table.Copy(t)
  if t == nil then return nil end

  return table.Copy(t)
end

function MelonCommander.Utility.Table.ReadOnly(t)
  if t == nil then return nil end

  local proxy = {}
  local meta = {
    __index = t,
    __newindex = function(t, k, v)
      error("attempt to update a read-only table")
    end
  }

  setmetatable(proxy, meta)
  return proxy
end

function MelonCommander.Utility.Table.ToKeyIndex(t)
  if t == nil then return nil end

  local result = {}
  for _, v in pairs(t) do
    result[v] = true
  end

  return result
end

function MelonCommander.Utility.Table.Random(t, excludeKeys)
  if t == nil then return nil end

  local keys = table.GetKeys(t)
  local allowedKeys = {}

  if excludeKeys == nil then
    allowedKeys = keys
  else
    for k, v in ipairs(keys) do
      if excludeKeys[v] ~= nil then continue end
      
      table.insert(allowedKeys, v)
    end
  end

  return t[allowedKeys[math.random(#allowedKeys)]]
end

function MelonCommander.Utility.Table.NonSequentialLength(t)
  if t == nil then return 0 end

  return table.Count(t)
end

function MelonCommander.Utility.Table.Merge(destination, source)
  if destination == nil then return source end
  if source == nil then return destination end

  return table.Merge(destination, source)
end
