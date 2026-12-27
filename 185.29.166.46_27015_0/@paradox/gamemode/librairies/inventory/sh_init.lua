-- oink.industries
-- lua source: @paradox/gamemode/librairies/inventory/sh_init.lua
Paradox.Items = Paradox.Items or {}
Paradox.Inventory = Paradox.Inventory or { list = {}, MetaDataList = {} }
Paradox.InventoryMeta = Paradox.InventoryMeta or {}
local INVENTORY = Paradox.InventoryMeta
INVENTORY.__index = INVENTORY

Paradox.Inventory.Enum = { PLAYER = 1, CAR = 4, BANK = 5 }
Paradox.Inventory.Types = {
[Paradox.Inventory.Enum.PLAYER] = { name = "Inventaire", weight = 20 },
[Paradox.Inventory.Enum.CAR] = { name = "Inventaire", weight = 15 },
[Paradox.Inventory.Enum.BANK] = { name = "Banque", weight = 200 },
}

function Paradox.Inventory:Get(id, ent, enum)
local inventory = self.list[id]
local isNew = inventory == nil
if isNew then
inventory = setmetatable({ id = id, items = {}, plys = {}, playerWaiting = {}, entAttached = ent, enum = enum }, INVENTORY)
self.list[id] = inventory
end
if IsValid(ent) then inventory.entAttached, ent.InventoryObject = ent, inventory end
if SERVER and isNew then inventory:fetch() end
return inventory
end

function Paradox.Inventory:RegisterItem(definition)
assert(istable(definition) and isstring(definition.name), "Invalid item definition")
local class = definition.class
assert(isstring(class) and #class <= 64 and class:match("^[%w_]+$"), "Invalid item class")
definition.Poids = definition.Poids or 0
assert(isnumber(definition.Poids) and definition.Poids >= 0, "Invalid item weight")
Paradox.Items[class] = definition
Paradox.UID:RegisterUniqueID("Items", class)
end

function Paradox.Inventory.LoadItems(directory)
directory = directory or (GM or GAMEMODE).FolderName .. "/gamemode/items"
local files = file.Find(directory .. "/*.lua", "LUA", "nameasc") or {}
for _, filename in ipairs(files) do
local path = directory .. "/" .. filename
local definition = include(path)
if SERVER then AddCSLuaFile(path) end
Paradox.Inventory:RegisterItem(definition)
end
end

function INVENTORY:ItemList() return self.items end

function INVENTORY:Weight()
if self.weightCache then return self.weightCache end
local weight = 0
for _, entry in ipairs(self.items) do
local item = Paradox.Items[entry.IDName]
if item then weight = weight + item.Poids * entry.num end
end
self.weightCache = weight
return weight
end

function INVENTORY:ItemCount(class)
local count = 0
for _, entry in ipairs(self.items) do
if entry.uid and entry.IDName == class and not entry.craftTime then count = count + entry.num end
end
return count
end

function INVENTORY:HasItem(class)
for index, entry in ipairs(self.items) do
if entry.uid and entry.IDName == class and not entry.craftTime then return index end
end
return -1
end

function INVENTORY:GetByUID(uid)
if uid == nil then return end
for index, entry in ipairs(self.items) do
if entry.uid == uid then return entry, index end
end
end

function INVENTORY:GetName() return Paradox.Inventory.Types[self.enum].name end
function INVENTORY:MaxSize() return self.maxSize or Paradox.Inventory.Types[self.enum].weight end

function Paradox.Inventory.ApplyMetadatas(ent, values)
for name, value in pairs(values) do
local metadata = Paradox.Inventory.MetaDataList[name]
if metadata then metadata.set(ent, value) end
end
end

function Paradox.Inventory.ReadMetadatas(ent, class)
local values = table.Copy(ent.metadatas or {})
local item = Paradox.Items[class]
for name, metadata in pairs(Paradox.Inventory.MetaDataList) do
if metadata.cond and not metadata.cond(class, item) then continue end
local value = metadata.get(ent)
values[name] = isstring(value) and metadata.toTable(value) or value
end
return values
end

hook.Add("EntityRemoved", "Paradox:Inventory", function(ent, fullUpdate)
if fullUpdate or not ent.InventoryObject then return end
Paradox.Inventory.list[ent.InventoryObject.id] = nil
end)

