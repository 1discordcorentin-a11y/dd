-- oink.industries
-- lua source: @paradox/gamemode/librairies/vars_network/sh_init.lua
local ENTITY = FindMetaTable("Entity")
Paradox.UnsyncVars = Paradox.UnsyncVars or {}
Paradox.NetVars = Paradox.NetVars or {}
Paradox.VarsBackup = setmetatable(Paradox.VarsBackup or {}, { __mode = "k" })

function Paradox.ApplyNetworkedVar(ent, name, value)
local values = Paradox.VarsBackup[ent] or {}
Paradox.VarsBackup[ent] = values
local oldValue = values[name]
values[name] = value
local apply = Paradox.NetVars[name].Apply
if apply then apply(ent, value, oldValue) end
hook.Run("Paradox_ReceiveVar", name, value, ent, oldValue)
hook.Run("DarkRPVarChanged", ent, name, oldValue, value)
end

function Paradox:RegisterNetworkedVar(name, write, read, all, apply)
self.UID:RegisterUniqueID("Vars2", name)
local netName = "ParadoxVar:" .. name
self.NetVars[name] = { Write = write, Read = read, All = all, NetName = netName, Apply = apply }
if SERVER then
util.AddNetworkString(netName)
return
end
net.Receive(netName, function(len)
local value = read(len)
local index = all and net.ReadUInt(13) or LocalPlayer():EntIndex()
local ent = Entity(index)
if not IsValid(ent) then
Paradox.UnsyncVars[index] = Paradox.UnsyncVars[index] or {}
table.insert(Paradox.UnsyncVars[index], { [name] = value })
return
end
Paradox.ApplyNetworkedVar(ent, name, value)
end)
end

local function create(ent)
local index = ent:EntIndex()
local batches = Paradox.UnsyncVars[index]
if not batches then return end
for _, values in ipairs(batches) do
for name, value in pairs(values) do Paradox.ApplyNetworkedVar(ent, name, value) end
end
Paradox.UnsyncVars[index] = nil
end

function ENTITY:Paradox_GetVar(name, default)
local values = Paradox.VarsBackup[self]
if values and values[name] ~= nil then return values[name] end
return default
end

function ENTITY:Paradox_HardSet(name, value)
Paradox.VarsBackup[self] = Paradox.VarsBackup[self] or {}
Paradox.VarsBackup[self][name] = value
end

hook.Add("OnEntityCreated", "VarManager 2", create)
hook.Add("NetworkEntityCreated", "VarManager 2", create)
hook.Add("EntityRemoved", "VarManager 2", function(ent, fullUpdate)
if fullUpdate then return end
Paradox.VarsBackup[ent] = nil
Paradox.UnsyncVars[ent:EntIndex()] = nil
end)

