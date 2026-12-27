-- oink.industries
-- lua source: @paradox/gamemode/librairies/properties/sh_init.lua
Paradox.Properties = Paradox.Properties or {}
local Properties = Paradox.Properties
Properties.Config = Properties.Config or {
maxProperties = 1,
distance = 140,
resale = 0.5
}

Properties.Definitions = Properties.Definitions or {}
Properties.Doors = Properties.Doors or {}
Properties.Action = {
Inspect = 0,
Lock = 1,
Unlock = 2,
Buy = 3,
Sell = 4,
GiveKeys = 5,
RevokeKeys = 6
}

function Properties.Get(door)
if not IsValid(door) then return end

return Properties.Doors[door:MapCreationID()]
end

function Properties.WriteDefinition(definition)
net.WriteString(definition.name)
net.WriteUInt(definition.price, 32)
net.WriteUInt(#definition.doors, 16)
for _, mapID in ipairs(definition.doors) do
net.WriteUInt(mapID, 32)
end

net.WriteUInt(#definition.jobs, 8)
for _, jobID in ipairs(definition.jobs) do
net.WriteString(jobID)
end
end

function Properties.ReadDefinition(id)
local definition = {
id = id,
name = net.ReadString(),
price = net.ReadUInt(32),
doors = {},
jobs = {}
}

local count = net.ReadUInt(16)
for index = 1, count do
definition.doors[index] = net.ReadUInt(32)
end

count = net.ReadUInt(8)
for index = 1, count do
definition.jobs[index] = net.ReadString()
end

return definition
end

CAMI.RegisterPrivilege({
Name = "paradox:properties",
MinAccess = "superadmin",
Label = "Gestion des propriétés & portes",
Category = "Map & Persistance",
Description = "Créer, modifier et supprimer les propriétés et portes de métiers.",
})

if CLIENT then
properties.Add("paradox_property", {
MenuLabel = "Propriété / accès",
MenuIcon = "icon16/door.png",
Order = 900,
Filter = function(_, door) return Properties.Get(door) ~= nil end,
Action = function(_, door) Properties.Request(Properties.Action.Inspect, door) end,
})
end

