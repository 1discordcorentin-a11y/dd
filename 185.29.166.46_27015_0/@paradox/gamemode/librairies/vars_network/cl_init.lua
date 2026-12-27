-- oink.industries
-- lua source: @paradox/gamemode/librairies/vars_network/cl_init.lua
local function applySnapshots(snapshots)
if not istable(snapshots) then return end
for _, snapshot in ipairs(snapshots) do
local index, values = snapshot.index, snapshot.values
if isnumber(index) and istable(values) then
local ent = Entity(index)
if not IsValid(ent) then
Paradox.UnsyncVars[index] = Paradox.UnsyncVars[index] or {}
table.insert(Paradox.UnsyncVars[index], values)
else
for name, value in pairs(values) do
if Paradox.NetVars[name] then
Paradox.ApplyNetworkedVar(ent, name, value)
end
end
end
end
end
end

net.Receive("Paradox_SyncPlayer", function()
local snapshots = {}
for _ = 1, net.ReadUInt(14) do
local index = net.ReadUInt(14)
local values = {}
for _ = 1, net.ReadUInt(11) do
local name = Paradox.UID:GetUniqueByID("Vars2", net.ReadUInt(8))
if not name or not Paradox.NetVars[name] then
ErrorNoHalt("[Paradox] Variable inconnue dans le snapshot\n")
return
end
values[name] = Paradox.NetVars[name].Read()
end
snapshots[#snapshots + 1] = { index = index, values = values }
end
applySnapshots(snapshots)
end)

local function bindExpressSync()
if express and express.Receive then
express.Receive("Paradox_SyncPlayer", applySnapshots)
end
end
bindExpressSync()
hook.Add("ExpressLoaded", "Paradox_SyncPlayer", bindExpressSync)

