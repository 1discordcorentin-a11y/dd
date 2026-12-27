-- oink.industries
-- lua source: @paradox/gamemode/librairies/logs/sh_init.lua
Paradox.Logs = Paradox.Logs or {}
local logs = Paradox.Logs
local categories

CAMI.RegisterPrivilege({
Name = "paradox:logs",
MinAccess = "admin",
Label = "Logs & Replays Paradox",
Category = "Logs & Audit",
Description = "Consulter les événements de jeu et les replays de combat."
})

logs.PerPage = 18
logs.IDBits = 9
logs.Combat = "combat.exchange"
logs.List = logs.List or {}

function logs.Register(identifier, definition)
Paradox.UID:RegisterUniqueID("Logs", identifier)
definition.uid = Paradox.UID:GetUniqueByStr("Logs", identifier)
logs.List[identifier] = definition
categories = nil
end

function logs.GetCategories()
if categories then return categories end

categories = {}


for identifier, definition in SortedPairsByMemberValue(logs.List, "uid") do
local category, name = definition.category, definition.name
local modules = categories[category] or {}
categories[category] = modules
local module = modules[name] or {uid = definition.uid, ids = {}}
modules[name] = module
module.ids[#module.ids + 1] = identifier
end

return categories
end

