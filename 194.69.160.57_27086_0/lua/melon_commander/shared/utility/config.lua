-- oink.industries
-- lua source: lua/melon_commander/shared/utility/config.lua
-- Configuration file utilities
MelonCommander.Utility.Config = {}

function MelonCommander.Utility.Config.GetConfigFilePath(name)
  return "melon_commander/config/"..name..".json"
end

function MelonCommander.Utility.Config.EnsureDirs()
  if not file.IsDir("melon_commander", "DATA") then
    file.CreateDir("melon_commander")
  end

  if not file.IsDir("melon_commander/config", "DATA") then
    file.CreateDir("melon_commander/config")
  end
end

function MelonCommander.Utility.Config.Save(tbl, name)
  MelonCommander.Utility.Config.EnsureDirs()

  local json = util.TableToJSON(tbl)

  local path = MelonCommander.Utility.Config.GetConfigFilePath(name)
  file.Write(path, json)
end

function MelonCommander.Utility.Config.Load(tbl, name)
  local path = MelonCommander.Utility.Config.GetConfigFilePath(name)
  local json = file.Read(path)
  if json == nil then return end

  local loadedTbl = util.JSONToTable(json)

  for k, v in pairs(tbl) do
    if loadedTbl[k] == nil then
      print("Melon Commander - Configuration file "..name.." is missing key "..k..". ignoring")
      continue
    end

    local correctType = type(tbl[k])
    local actualType = type(loadedTbl[k])
    if correctType ~= actualType then
      print("Melon Commander - Configuration key "..k.." in file "..name.." has incorrect type: expected "..correctType..", have "..actualType)
      continue
    end

    if IsColor(tbl[k]) then
      tbl[k].r = loadedTbl[k].r
      tbl[k].g = loadedTbl[k].g
      tbl[k].b = loadedTbl[k].b
      tbl[k].a = loadedTbl[k].a
    else
      tbl[k] = loadedTbl[k]
    end
  end
end

