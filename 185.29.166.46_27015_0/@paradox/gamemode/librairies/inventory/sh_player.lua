-- oink.industries
-- lua source: @paradox/gamemode/librairies/inventory/sh_player.lua
local PLAYER = FindMetaTable("Player")

for slot in pairs(Paradox.Inventory.Slots) do
for _, public in ipairs({ false, true }) do
Paradox:RegisterNetworkedVar((public and "InvEquipChangePublic_" or "InvEquipChange_") .. slot, function(value)
net.WriteBool(value ~= nil)
if value ~= nil then net.WriteUInt(value, 32) end
end, function()
if net.ReadBool() then return net.ReadUInt(32) end
end, public)
end
end

function PLAYER:GetInventoryWeight() return self.InventoryObject:Weight() end
function PLAYER:GetInventory() return self.InventoryObject:ItemList() end
function PLAYER:Paradox_ItemCount(class) return self.InventoryObject:ItemCount(class) end
function PLAYER:Paradox_HasItem(class) return self.InventoryObject:HasItem(class) end
function PLAYER:Paradox_MaxInventorySize() return self.InventoryObject:MaxSize() end
function PLAYER:Paradox_GetByUID(uid) return self.InventoryObject:GetByUID(uid) end

function PLAYER:Paradox_HasEquipped(class)
local item = Paradox.Items[class]
if not item or not item.Slot then return false end
return self:Paradox_GetVar("InvEquipChangePublic_" .. item.Slot) == Paradox.UID:GetUniqueByStr("Items", class)
end

