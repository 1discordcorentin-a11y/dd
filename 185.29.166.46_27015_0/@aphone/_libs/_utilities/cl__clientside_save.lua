-- oink.industries
-- lua source: @aphone/_libs/_utilities/cl__clientside_save.lua

aphone.Clientside = aphone.Clientside or {}
aphone.Clientside.Varlist = util.JSONToTable(file.Read("aphone/save.json") or "") or {}

local dir = "aphone/" .. string.Replace(game.GetIPAddress(), ":", "_") .. "/"
file.CreateDir(dir)

function aphone.Clientside.GetSetting(name, fallback)
local val = aphone.Clientside.Varlist[name]

if val == nil then return fallback end

return val
end

local rewrite = false

local function writeSettings()
if not rewrite then return end

file.Write("aphone/save.json", util.TableToJSON(aphone.Clientside.Varlist))
rewrite = false
end

function aphone.Clientside.SaveSetting(name, var, immediate)
aphone.Clientside.Varlist[name] = var
rewrite = true

if immediate then writeSettings() end
end

timer.Create("aphone_InsertNewInfosClientside", 10, 0, writeSettings)

local acceptableTypes = {
string = true,
bool = true,
num = true,
color = true,
sound = true
}

aphone.Params = aphone.Params or {}

if aphone.Params.Core then aphone.Params.Core.AutoLight = nil end

if aphone.Clientside.Varlist.Core_AutoLight ~= nil then
aphone.Clientside.SaveSetting("Core_AutoLight", nil, true)
end

function aphone:RegisterParameters(catName, paramName, shortName, varType, defaultValue, onChange)
if not catName or not paramName or not varType or not acceptableTypes[varType] then return end

table.Merge(aphone.Params, {
[catName] = {
[shortName] = {
var_type = varType,
full_name = paramName,
def = defaultValue,
onChange = onChange
}
}
})
end

function aphone:ChangeParameters(catName, shortName, value, ignore)
local param = aphone.Params[catName] and aphone.Params[catName][shortName]

if not param then return value end

aphone.Clientside.SaveSetting(catName .. "_" .. shortName, value)

if param.onChange then
param.onChange()
end

if not ignore then
hook.Run("APhone_SettingChange", catName, shortName, value)
end

return value
end



local paramKeys = {}

function aphone:GetParameters(catName, shortName, fallback)
local keys = paramKeys[catName]

if not keys then
keys = {}
paramKeys[catName] = keys
end

local key = keys[shortName]

if not key then
key = catName .. "_" .. shortName
keys[shortName] = key
end

return aphone.Clientside.GetSetting(key, fallback)
end

local function rebuildPhonePanel()
if IsValid(aphone.MainDerma) then
gui.EnableScreenClicker(false)
aphone.MainDerma:Remove()
end
end

aphone:RegisterParameters("Core", "2D", "2D", "bool", false, rebuildPhonePanel)
aphone:RegisterParameters("Core", aphone.L("FlatMode") or "Mode À plat (compact)", "FlatMode", "bool", false, rebuildPhonePanel)
aphone:RegisterParameters("Core", aphone.L("SilentMode"), "SilentMode", "bool", false)
aphone:RegisterParameters("Core", aphone.LanguageTable.ReduceTransparency or "Réduire la transparence", "ReduceTransparency", "bool", false)

if aphone.OthersHearRadio then
aphone:RegisterParameters("Core", aphone.L("OnlyMyRadio"), "OnlyMyRadio", "bool", false)
end

aphone:RegisterParameters("Core", aphone.L("SettingFlashlight"), "Flashlight", "bool", false)

for k, v in ipairs(aphone.Ringtones) do
aphone:RegisterParameters("Ringtones", v.name, "Ringstone_" .. k, "sound", false)
end

