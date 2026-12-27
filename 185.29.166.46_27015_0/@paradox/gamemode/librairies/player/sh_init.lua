-- oink.industries
-- lua source: @paradox/gamemode/librairies/player/sh_init.lua
Paradox.Player = Paradox.Player or {}
Paradox.Player.Vars = Paradox.Player.Vars or {}
Paradox.Player.SQLTable = "paradox_users"

local PLAYER = FindMetaTable("Player")
local ENTITY = FindMetaTable("Entity")

function Paradox.RegisterPlayerVar(name, dataType, options)
options = Paradox._internalState.RegisterVar(PLAYER, Paradox.Player.Vars, "paradoxUserData",
name, dataType, options, ENTITY)
options.networkName = "Player:" .. name
Paradox:RegisterNetworkedVar(options.networkName, function(value)
net.WriteBool(value[1] ~= nil)
if value[1] ~= nil then dataType.write(value[1]) end
end, function()
if net.ReadBool() then return { dataType.read() } end
return {}
end, options.globalShare, function(ply, value, oldValue)
ply.paradoxUserData = ply.paradoxUserData or {}
ply.paradoxUserData[name] = value[1]
if options.onChanged then options.onChanged(ply, value[1], oldValue and oldValue[1]) end
end)
return options
end

function PLAYER:_syncVar(name, value)
self:Paradox_SetVar2(Paradox.Player.Vars[name].networkName, { value })
end

