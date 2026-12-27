-- oink.industries
-- lua source: @paradox/gamemode/librairies/properties/cl_menu.lua
local Properties = Paradox.Properties
local UI, Action = Paradox.UI, Properties.Action
local screenW, screenH = ScrW(), ScrH()
function Properties.Request(action, door, target)
if not Paradox.Cooldown("Paradox:PropertyAction", LocalPlayer(), 0.25) then return end
net.Start("Paradox:PropertyAction")
net.WriteUInt(action, 3)
net.WriteEntity(door)
net.WriteBool(target ~= nil)

if target then net.WriteEntity(target) end
net.SendToServer()
end

Paradox.RegisterInteraction("property", {
label = "Propriété / accès",
canShow = function(_, door) return Properties.Get(door) ~= nil end,
onClient = function(door) Properties.Request(Action.Inspect, door) end,
})

hook.Add("InitPostEntity", "Paradox:PropertyDefinitions", function()
net.Start("Paradox:PropertyDefinitions")
net.SendToServer()
end)

hook.Add("OnScreenSizeChanged", "Paradox:PropertyMenu", function()
screenW, screenH = ScrW(), ScrH()

if IsValid(Properties.Panel) then Properties.Panel:Remove() end
end)

net.Receive("Paradox:PropertyDefinition", function()
local id = net.ReadUInt(32)
local old = Properties.Definitions[id]

if old then
for _, mapID in ipairs(old.doors) do
Properties.Doors[mapID] = nil
end
end

if not net.ReadBool() then
Properties.Definitions[id] = nil

return
end

local definition = Properties.ReadDefinition(id)
Properties.Definitions[id] = definition
for _, mapID in ipairs(definition.doors) do
Properties.Doors[mapID] = definition
end
end)

net.Receive("Paradox:PropertyMenu", function()
local door = net.ReadEntity()
local access, locked, owner = net.ReadBool(), net.ReadBool(), net.ReadBool()
local refund, keys = 0, {}

if owner then
refund = net.ReadUInt(32)
local count = net.ReadUInt(8)
for _ = 1, count do
keys[net.ReadEntity()] = true
end
end

local definition = Properties.Get(door)

if not definition then return end
local occupied = IsValid(door:CPPIGetOwner())

if IsValid(Properties.Panel) then Properties.Panel:Remove() end
local panel = UI.Create("DFrame")
Properties.Panel = panel
panel:SetTitle(definition.name)
panel:SetSize(screenW * 0.25, screenH * 0.6)
panel:Center()
panel:MakePopup()
local characterID = LocalPlayer():GetCharID()
function panel:Think()
local ply = LocalPlayer()

if ply:GetCharID() ~= characterID or not IsValid(door)
or ply:EyePos():DistToSqr(door:NearestPoint(ply:EyePos())) > Properties.Config.distance ^ 2 then
self:Remove()
end
end

local scroll = UI.Create("DScrollPanel", panel)
scroll:Dock(FILL)
local function button(text, action, target)
local control = UI.Create("DButton", scroll)
control:Dock(TOP)
control:DockMargin(0, 0, 0, UI.Scale(6))
control:SetText(text)
control.DoClick = function() Properties.Request(action, door, target) end
end

if access then
local label = locked and "Déverrouiller cette porte" or "Verrouiller cette porte"
button(label, locked and Action.Unlock or Action.Lock)
end

if #definition.jobs > 0 or (occupied and not owner) then
local label = UI.Create("DLabel", scroll)
label:Dock(TOP)
local text = "Occupée"

if #definition.jobs > 0 then
text = access and "Accès autorisé par votre métier." or "Accès réservé à certains métiers."
end

label:SetText(text)

return
end

if not occupied then
button("Acheter — " .. string.Comma(definition.price) .. " $", Action.Buy)

return
end

button("Revendre — " .. string.Comma(refund) .. " $", Action.Sell)
for _, target in ipairs(player.GetHumans()) do
if target ~= LocalPlayer() and target:InChar() then
local label = keys[target] and "Retirer les clés : " or "Donner les clés : "
button(label .. target:GetChar():GetName(), keys[target] and Action.RevokeKeys or Action.GiveKeys, target)
end
end
end)

hook.Add("HUDPaint", "Paradox:PropertyHint", function()
local ply = LocalPlayer()

if not IsValid(ply) or not ply:InChar() or vgui.CursorVisible() then return end
local trace = ply:GetEyeTrace()
local definition = Properties.Get(trace.Entity)

if not definition or ply:EyePos():DistToSqr(trace.HitPos) > Properties.Config.distance ^ 2 then return end
local text = IsValid(trace.Entity:CPPIGetOwner()) and "Occupée"
or (definition.name .. " — " .. string.Comma(definition.price) .. " $")

if #definition.jobs > 0 then text = "Accès professionnel" end
draw.SimpleTextOutlined(
text, UI.GetFont("body14"), screenW / 2, screenH / 2 + UI.Scale(35),
color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black
)
end)

