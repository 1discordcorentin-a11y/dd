-- oink.industries
-- lua source: @paradox/gamemode/librairies/properties/cl_editor.lua
local Properties = Paradox.Properties
local UI = Paradox.UI
local screenW, screenH = ScrW(), ScrH()
local editor
local window
local previewMins, previewMaxs = Vector(), Vector()
local function writeDefinition(removing, input)
if not Paradox.Cooldown("Paradox:PropertyEdit", LocalPlayer(), 0.5) then return end
net.Start("Paradox:PropertyEdit")
net.WriteBool(removing)
net.WriteUInt(input.id, 32)

if not removing then Properties.WriteDefinition(input) end
net.SendToServer()
end

local function openEditor()
if IsValid(window) then window:Remove() end
window = UI.Create("DFrame")
window:SetTitle("Éditeur de propriétés")
window:SetSize(screenW * 0.3, screenH * 0.8)
window:Center()
window:MakePopup()
local scroll = UI.Create("DScrollPanel", window)
scroll:Dock(FILL)
local function button(text, callback)
local control = UI.Create("DButton", scroll)
control:Dock(TOP)
control:DockMargin(0, 0, 0, UI.Scale(6))
control:SetText(text)
control.DoClick = callback
end

button("Nouveau — dessiner une zone", function()
editor = {
id = 0,
name = "",
price = 1000,
doors = {},
jobs = {},
stage = "first"
}

window:Remove()
end)

if not editor then
for _, definition in SortedPairs(Properties.Definitions) do
button(definition.name, function()
editor = table.Copy(definition)
openEditor()
end)
end

return
end

button("Retour à la liste", function()
editor = nil
openEditor()
end)

local name = UI.Create("DTextEntry", scroll)
name:Dock(TOP)
name:DockMargin(0, 0, 0, 6)
name:SetPlaceholderText("Nom de la propriété / du service")
name:SetText(editor.name)
name.OnValueChange = function(_, value) editor.name = value end
local professional = UI.Create("DCheckBoxLabel", scroll)
professional:Dock(TOP)
professional:DockMargin(0, 0, 0, 8)
professional:SetText("Portes réservées à des métiers (non achetables)")
professional:SetValue(#editor.jobs > 0)
local price = UI.Create("DNumberWang", scroll)
price:Dock(TOP)
price:SetMinMax(1, nil)
price:SetDecimals(0)
price:SetValue(math.max(1, editor.price))
local jobSelections = {}
for _, job in SortedPairsByMemberValue(Paradox.Jobs, "name") do
local check = UI.Create("DCheckBoxLabel", scroll)
check:Dock(TOP)
check:SetText(job.name)
check:SetValue(table.HasValue(editor.jobs, job.id))
jobSelections[job.id] = check
end

button("Ajouter/retirer une porte visée", function()
editor.stage = "door"
window:Remove()
end)

for _, mapID in ipairs(editor.doors) do
local check = UI.Create("DCheckBoxLabel", scroll)
check:Dock(TOP)
check:SetText("Porte " .. mapID)
check:SetValue(true)
check.OnChange = function(_, checked)

if checked then
if not table.HasValue(editor.doors, mapID) then editor.doors[#editor.doors + 1] = mapID end
else
table.RemoveByValue(editor.doors, mapID)
end
end
end

button("Confirmer la sélection et enregistrer", function()
editor.jobs = {}

if professional:GetChecked() then
for jobID, check in pairs(jobSelections) do
if check:GetChecked() then editor.jobs[#editor.jobs + 1] = jobID end
end

if #editor.jobs == 0 then
notification.AddLegacy("Sélectionnez au moins un métier.", NOTIFY_ERROR, 4)

return
end
end

editor.price = math.floor(price:GetValue())
writeDefinition(false, editor)
end)

if editor.id ~= 0 then
button("Supprimer ce bien libre", function()
Derma_Query(
"Supprimer cette définition de portes ?", "Propriétés", "Supprimer",
function() writeDefinition(true, editor) end, "Annuler"
)
end)
end
end

concommand.Add("paradox_properties_editor", function()

if not Paragon.Can(LocalPlayer(), "cami:paradox:properties") then return end
openEditor()
end)

hook.Add("PlayerBindPress", "Paradox:PropertyEditor", function(ply, bind, pressed)

if not editor or not editor.stage or not pressed then return end

if not Paragon.Can(ply, "cami:paradox:properties") then
editor = nil

return
end

if bind == "+attack2" then
editor.stage = nil
openEditor()

return true
end

if bind ~= "+attack" then return end
local trace = ply:GetEyeTrace()

if editor.stage == "first" then
editor.first, editor.stage = trace.HitPos, "second"
elseif editor.stage == "second" then
local a, b = editor.first, trace.HitPos
local mins = Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))
local maxs = Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
editor.doors = {}
for _, door in ents.Iterator() do
local definition = Properties.Get(door)

if door:isDoor() and door:GetPos():WithinAABox(mins, maxs) and door:MapCreationID() >= 0
and (not definition or definition.id == editor.id) then
editor.doors[#editor.doors + 1] = door:MapCreationID()
end
end

editor.stage = nil
openEditor()
elseif editor.stage == "door" then
local door = trace.Entity

if IsValid(door) and door:isDoor() and door:MapCreationID() >= 0 then
local mapID = door:MapCreationID()

if table.HasValue(editor.doors, mapID) then
table.RemoveByValue(editor.doors, mapID)
else
editor.doors[#editor.doors + 1] = mapID
end
end

editor.stage = nil
openEditor()
end

return true
end)

hook.Add("PostDrawTranslucentRenderables", "Paradox:PropertyEditor", function(_, skybox)

if skybox or not editor then return end

if editor.stage == "second" then
local a, b = editor.first, LocalPlayer():GetEyeTrace().HitPos
previewMins:SetUnpacked(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z))
previewMaxs:SetUnpacked(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
render.DrawWireframeBox(vector_origin, angle_zero, previewMins, previewMaxs, color_white, true)
end

for _, mapID in ipairs(editor.doors) do
local door = ents.GetMapCreatedEntity(mapID)

if IsValid(door) then
render.DrawWireframeBox(
door:GetPos(), door:GetAngles(), door:OBBMins(), door:OBBMaxs(), color_white, true
)
end
end
end)

hook.Add("OnScreenSizeChanged", "Paradox:PropertyEditor", function()
screenW, screenH = ScrW(), ScrH()

if IsValid(window) then openEditor() end
end)

hook.Add("HUDPaint", "Paradox:PropertyEditor", function()

if not editor then return end

if editor.stage then
local text = editor.stage == "first" and "Coin 1 du volume : clic gauche."
or "Coin 2 opposé, à une autre hauteur : clic gauche."

if editor.stage == "door" then text = "Cliquez sur une porte pour l'ajouter/retirer." end
draw.SimpleTextOutlined(
text .. " Clic droit : retour.", UI.GetFont("body14"), screenW / 2, screenH - UI.Scale(90),
color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black
)
end

local door = LocalPlayer():GetEyeTrace().Entity

if IsValid(door) and door:isDoor() then
draw.SimpleTextOutlined(
"Porte " .. door:MapCreationID(), UI.GetFont("body14"), screenW / 2, screenH / 2 + UI.Scale(60),
color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black
)
end
end)

