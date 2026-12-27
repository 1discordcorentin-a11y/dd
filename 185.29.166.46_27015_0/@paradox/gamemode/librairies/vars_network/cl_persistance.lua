-- oink.industries
-- lua source: @paradox/gamemode/librairies/vars_network/cl_persistance.lua
local settings = util.JSONToTable(file.Read("paradox/player_settings.json") or "{}")

Paradox.Clientside = Paradox.Clientside or {}
Paradox.Clientside.Varlist = settings or {}

if not file.Exists("paradox/", "DATA") then file.CreateDir("paradox/") end
if not file.Exists("paradox/player_settings.json", "DATA") then file.Write("paradox/player_settings.json", util.TableToJSON({})) end


if not settings then
file.Write("paradox/player_settings.json", util.TableToJSON({}))
end

function Paradox.Clientside.GetSetting(name, fallback)
if Paradox.Clientside.Varlist[name] ~= nil then
return Paradox.Clientside.Varlist[name]
end

return fallback
end

local edit = false
function Paradox.Clientside.SaveSetting(name, var)
Paradox.Clientside.Varlist[name] = var
edit = true

hook.Run("Paradox_SettingChanged", name, var)
end

timer.Create("Paradox_SaveClient", 5, 0, function()
if not edit then return end
file.Write("paradox/player_settings.json", util.TableToJSON(Paradox.Clientside.Varlist))
edit = false
end)

