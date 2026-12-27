-- oink.industries
-- lua source: @paradox/gamemode/librairies/inventory/cl_init.lua
local function readItem()
local entry = { IDName = net.ReadString(), num = net.ReadUInt(32), metaData = net.ReadTable(), uid = net.ReadUInt(32) }
if net.ReadBool() then
entry.craftTimeTotal = net.ReadFloat()
entry.craftTime = CurTime() + net.ReadFloat()
end
return entry
end

net.Receive("Paradox:Inventory", function()
local id, action = net.ReadUInt(32), net.ReadUInt(3)
local inventory
if action == 0 then
local entity, enum = net.ReadEntity(), net.ReadUInt(4)
inventory = Paradox.Inventory:Get(id, entity, enum)
inventory.entAttached, inventory.enum, inventory.items = entity, enum, {}
for index = 1, net.ReadUInt(16) do inventory.items[index] = readItem() end
inventory.Loaded = true
else
inventory = Paradox.Inventory.list[id]
if not inventory then return end
if action == 1 then
local entry = readItem()
local _, index = inventory:GetByUID(entry.uid)
inventory.items[index or #inventory.items + 1] = entry
elseif action == 2 then
local uid, count = net.ReadUInt(32), net.ReadUInt(32)
local entry, index = inventory:GetByUID(uid)
if not entry then return end
entry.num = entry.num - count
if entry.num == 0 then table.remove(inventory.items, index) end
end
end
inventory.weightCache = nil
hook.Run("Paradox:InventoryUpdate", inventory)
end)

net.Receive("Paradox:InventoryUse", function()
local item = Paradox.Items[net.ReadString()]
if item and item.clientsideUse then item.clientsideUse(LocalPlayer()) end
end)

function Paradox.Inventory.OpenCraftMenu()
local inventory = LocalPlayer().InventoryObject
if not inventory then return end
local menu = DermaMenu()
local count = 0
for class, item in SortedPairs(Paradox.Items) do
for index, recipe in ipairs(item.craft or {}) do
local ingredients = {}
for _, requirement in ipairs(recipe.required) do
local definition = Paradox.Items[requirement.class]
local label = requirement.amount .. " × " .. (definition and definition.name or requirement.class)
if requirement.metadataRequired then
local conditions = {}
for key, value in SortedPairs(requirement.metadataRequired) do
conditions[#conditions + 1] = key .. "=" .. tostring(value)
end
if #conditions > 0 then label = label .. " (" .. table.concat(conditions, ", ") .. ")" end
end
ingredients[#ingredients + 1] = label
end
menu:AddOption(item.name .. " · " .. recipe.time .. " s · " .. table.concat(ingredients, ", "), function()
net.Start("Paradox:InventoryCraft")
net.WriteUInt(inventory.id, 32)
net.WriteString(class)
net.WriteUInt(index, 32)
net.SendToServer()
end)
count = count + 1
end
end
if count == 0 then menu:AddOption("Aucune recette disponible"):SetEnabled(false) end
menu:Open()
end

local craftTrack = Color(28, 28, 28, 240)
local craftFill = Color(63, 104, 139)
local craftShade = Color(72, 72, 72, 175)

function Paradox.Inventory.DrawCraftProgress(entry, x, y, w, h, font)
local remaining = math.Clamp(entry.craftTime - CurTime(), 0, entry.craftTimeTotal)
draw.RoundedBox(3, x, y, w, h, craftTrack)
local progress = w * (1 - remaining / entry.craftTimeTotal)
if progress > 0 then draw.RoundedBox(3, x, y, progress, h, craftFill) end
local seconds = math.min(math.ceil(remaining * 100) / 100, entry.craftTimeTotal)
draw.SimpleText(string.format("%g / %g s", seconds, entry.craftTimeTotal), font or "DermaDefault",
x + w * 0.5, y + h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function Paradox.Inventory.Open(first, second)
local frame = vgui.Create("DFrame")
frame:SetTitle(second and "Transfert d'inventaire" or "Inventaire")
frame:SetSize(second and 900 or 500, 500)
frame:Center()
frame:MakePopup()
local charID = LocalPlayer():GetCharID()
function frame:Think()
if not IsValid(LocalPlayer()) or LocalPlayer():GetCharID() ~= charID then self:Remove() end
end
if not second and first == LocalPlayer().InventoryObject then
local craft = vgui.Create("DButton", frame)
craft:Dock(TOP)
craft:SetText("Fabriquer")
craft.DoClick = Paradox.Inventory.OpenCraftMenu
end
local function addInventory(inventory, fromFirst)
local list = vgui.Create("DListView", frame)
list:Dock(second and LEFT or FILL)
if second then list:SetWide(435) end
list:AddColumn("Objet")
list:AddColumn("Quantité")
list:AddColumn("Poids")
local function refresh()
list:Clear()
for _, entry in ipairs(inventory.items) do
local item = Paradox.Items[entry.IDName]
local line = list:AddLine(item and item.name or entry.IDName, entry.num, item and item.Poids * entry.num or "?")
line.uid = entry.uid
if entry.craftTime then
line:SetTooltip("Fabrication en cours")
line.PaintOver = function(_, w, h)
draw.RoundedBox(0, 0, 0, w, h, craftShade)
Paradox.Inventory.DrawCraftProgress(entry, w * 0.67, 1, w * 0.33 - 2, h - 2)
end
continue
end
local descriptions = {}
for name, value in pairs(entry.metaData) do
local metadata = Paradox.Inventory.MetaDataList[name]
if metadata and not metadata.hiddenFromUI then descriptions[#descriptions + 1] = metadata.format(value) or "" end
end
line:SetTooltip(table.concat(descriptions, "\n"))
end
end
refresh()
hook.Add("Paradox:InventoryUpdate", list, function(_, updated)
if updated == inventory then refresh() end
end)
function list:OnRemove() hook.Remove("Paradox:InventoryUpdate", self) end
function list:OnRowRightClick(_, line)
local entry = inventory:GetByUID(line.uid)
if not entry or entry.craftTime then return end
local menu = DermaMenu()
if second then
menu:AddOption("Transférer un objet", function()
net.Start("Paradox:InventoryTransfer")
net.WriteUInt(line.uid, 32)
net.WriteBool(fromFirst)
net.SendToServer()
end)
else
for action, text in ipairs({ "Utiliser / équiper", "Supprimer un objet", "Jeter un objet" }) do
menu:AddOption(text, function()
net.Start("Paradox:InventoryAction")
net.WriteUInt(action - 1, 2)
net.WriteUInt(line.uid, 32)
net.SendToServer()
end)
end
end
menu:Open()
end
end
addInventory(first, true)
if second then addInventory(second, false) end
return frame
end

concommand.Add("paradox_inventory", function()
local ply = LocalPlayer()
if not IsValid(ply) or not ply:InChar() or not ply.InventoryObject then return end
Paradox.Inventory.Open(ply.InventoryObject)
end)

net.Receive("Paradox:InventoryOpen", function()
local first, second = Paradox.Inventory.list[net.ReadUInt(32)], Paradox.Inventory.list[net.ReadUInt(32)]
if first and second then Paradox.Inventory.Open(first, second) end
end)

hook.Add("Paradox_ReceiveVar", "Paradox:InventoryEquipment", function(name, value, ent, old)
if name == "Player:charID" and (not old or old[1] ~= value[1]) then
if ent.InventoryObject then Paradox.Inventory.list[ent.InventoryObject.id] = nil end
ent.InventoryObject = nil
return
end
local slot = name:match("^InvEquipChangePublic_(.+)$")
if not slot then return end
local item = value and Paradox.Items[Paradox.UID:GetUniqueByID("Items", value)]
local previous = old and Paradox.Items[Paradox.UID:GetUniqueByID("Items", old)]
ent.paradoxInventoryModels = ent.paradoxInventoryModels or {}
local model = ent.paradoxInventoryModels[slot]
if IsValid(model) then model:Remove() end
ent.paradoxInventoryModels[slot] = nil
if item and item.model and not item.NoRender and not item.WholeGroup and (slot == "Head" or slot == "Body") then
model = ClientsideModel(item.model)
model:SetParent(ent)
model:AddEffects(EF_BONEMERGE)
if item.Skin then model:SetSkin(item.Skin) end
ent.paradoxInventoryModels[slot] = model
end
if previous and previous.onUnequipClient then previous.onUnequipClient(ent, ent == LocalPlayer()) end
if item and item.onEquipClient then item.onEquipClient(ent, ent == LocalPlayer()) end
end)

hook.Add("EntityRemoved", "Paradox:InventoryModels", function(ent)
for _, model in pairs(ent.paradoxInventoryModels or {}) do
if IsValid(model) then model:Remove() end
end
end)

