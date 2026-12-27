-- oink.industries
-- lua source: @paradox/gamemode/librairies/binds/cl_init.lua
Paradox.Keybinds = Paradox.Keybinds or {
BindnameToFunc = {},
KeyToBindName = {},
BindsInfos = {},
}

local binds = Paradox.Keybinds

function binds.GetKey(bindName)
local info = binds.BindsInfos[bindName]
return info and Paradox.Clientside.GetSetting("Bind_" .. bindName, info.defaultKey)
end

function binds.Register(bindName, defaultKey, callback, desc)
for _, names in pairs(binds.KeyToBindName) do names[bindName] = nil end
binds.BindnameToFunc[bindName] = callback
binds.BindsInfos[bindName] = { defaultKey = defaultKey, desc = desc }
local key = binds.GetKey(bindName)
binds.KeyToBindName[key] = binds.KeyToBindName[key] or {}
binds.KeyToBindName[key][bindName] = true
end

function binds.ChangeKey(bindName, key)
local defaultKey = binds.BindsInfos[bindName].defaultKey
local oldKey = binds.GetKey(bindName)
if binds.KeyToBindName[oldKey] then binds.KeyToBindName[oldKey][bindName] = nil end
if key == KEY_ESCAPE then key = defaultKey end
binds.KeyToBindName[key] = binds.KeyToBindName[key] or {}
binds.KeyToBindName[key][bindName] = true
Paradox.Clientside.SaveSetting("Bind_" .. bindName, key)
return key
end

hook.Add("PlayerButtonDown", "Paradox:Binds", function(ply, button)
if IsValid(binds.Capturing) or not IsFirstTimePredicted() then return end
for bindName in pairs(binds.KeyToBindName[button] or {}) do
local callback = binds.BindnameToFunc[bindName]
if callback and callback() then return true end
end
end)

