-- oink.industries
-- lua source: @militaryrp/entities/weapons/mrp_ctf_tool/cl_menu.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local CTF = ParadoxMRP.CapturePoints

local ZONES_HOOK_ID = "ParadoxMRP:CTFToolMenuZones"

local colPanelBg = Color(14, 20, 27, 246)
local colBorder = Color(54, 68, 82, 240)
local colCardBg = Color(20, 27, 34, 235)
local colRowBg = Color(20, 27, 34, 230)
local colRowHover = Color(30, 40, 50, 238)
local colRowSel = Color(38, 50, 62, 245)
local colOutpostBg = Color(222, 197, 139, 34)
local colNewAccent = Color(87, 220, 171, 255)

local function syncMenuPalette()
local colors = UI and UI.Theme and UI.Theme.colors
if not istable(colors) then return end

if colors.window then
colPanelBg.r, colPanelBg.g, colPanelBg.b = colors.window.r, colors.window.g, colors.window.b
end

if colors.border then
colBorder.r, colBorder.g, colBorder.b = colors.border.r, colors.border.g, colors.border.b
end

if colors.surface then
colCardBg.r, colCardBg.g, colCardBg.b = colors.surface.r, colors.surface.g, colors.surface.b
colRowBg.r, colRowBg.g, colRowBg.b = colors.surface.r, colors.surface.g, colors.surface.b
end

if colors.raised then
colRowHover.r, colRowHover.g, colRowHover.b = colors.raised.r, colors.raised.g, colors.raised.b
end

if colors.selected then
colRowSel.r, colRowSel.g, colRowSel.b = colors.selected.r, colors.selected.g, colors.selected.b
end

if colors.gold then
colOutpostBg.r, colOutpostBg.g, colOutpostBg.b = colors.gold.r, colors.gold.g, colors.gold.b
end
end

syncMenuPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:CTFToolMenuPalette", syncMenuPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:CTFToolMenuTheme", syncMenuPalette)

local function buildFactionChoices()
local list = {{id = "", label = "Neutre (Aucune faction)"}}
local ordered = {}

for id, fac in pairs(ParadoxMRP.Factions or {}) do
ordered[#ordered + 1] = {id = id, label = fac.country or id}
end

table.sort(ordered, function(a, b) return a.id < b.id end)

for i = 1, #ordered do
list[#list + 1] = ordered[i]
end

return list
end

local function makeSectionLabel(parent, text, topMargin)
local lbl = UI.Create("DLabel", parent)
lbl:Dock(TOP)
lbl:DockMargin(0, UI.Scale(topMargin or 10), 0, UI.Scale(4))
lbl:SetTall(UI.Scale(18))
lbl:SetFont(MRPUI.Font("meta"))
lbl:SetTextColor(C.muted)
lbl:SetText(text)

return lbl
end

local function styleBtn(btn, label, variant, fontKey)
btn.paradoxVariant = variant
btn:SetFont(MRPUI.Font(fontKey or "section"))
btn:SetText(label)

return btn
end

local function formatPosSummary(state, ply)
local p = state.flagPos or state.spherePos or (IsValid(ply) and ply:GetPos() or vector_origin)
local posLine = string.format("Mât : X %d · Y %d · Z %d",
math.floor(p.x + 0.5), math.floor(p.y + 0.5), math.floor(p.z + 0.5))
local geomLine

if state.shape == "box" and state.minPos and state.maxPos then
local dx = math.floor(math.abs(state.maxPos.x - state.minPos.x) + 0.5)
local dy = math.floor(math.abs(state.maxPos.y - state.minPos.y) + 0.5)
geomLine = string.format("Boîte AABB : %d × %d u", dx, dy)
elseif state.shape == "box" then
geomLine = "Boîte AABB : utilisez « Replacer en 3D » pour tracer 2 coins"
else
geomLine = "Sphère · Rayon " .. state.radius .. " u"
end

return posLine, geomLine
end

return function(ctx)
local state = ctx.state
local u = UI.Scale

local function openMenu(selectZoneID)
if IsValid(ctx.getMenu()) then
ctx.getMenu():Remove()
end

if isstring(selectZoneID) and selectZoneID ~= "" then
local target = CTF.GetZone(selectZoneID)

if target then
ctx.loadZoneIntoDraft(target)
end
end

local fw = math.min(ScrW() - u(64), u(1020))
local fh = math.min(ScrH() - u(64), u(690))
local mapLabel = game.GetMap()

local frame = vgui.Create("DFrame")
ctx.setMenu(frame)
frame:SetSize(fw, fh)
frame:Center()
frame:SetTitle("")
frame:ShowCloseButton(false)
frame:SetDraggable(true)
frame:MakePopup()
frame:DockPadding(u(20), u(62), u(20), u(18))

frame.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colPanelBg)
R.Outline(0, 0, w, h, 0, colBorder, 1)
R.Rect(0, 0, w, u(3), 0, C.gold)
R.Rect(u(20), u(54), w - u(40), 1, 0, C.border)
draw.SimpleText("OUTIL CTF · GESTION DES SECTEURS", MRPUI.Font("heading"),
u(20), u(16), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(mapLabel, MRPUI.Font("meta"),
w - u(72), u(21), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

frame.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
self:Remove()
end
end

local closeBtn = MRPUI.LayoutButton(frame)
closeBtn:SetPos(fw - u(56), u(10))
closeBtn:SetSize(u(38), u(38))
closeBtn:SetText("")
closeBtn.paradoxVariant = "icon"
closeBtn.paradoxIcon = "close"
closeBtn.DoClick = function()
frame:Remove()
end

local body = vgui.Create("EditablePanel", frame)
body:Dock(FILL)

local leftCol = vgui.Create("EditablePanel", body)
leftCol:Dock(LEFT)
leftCol:SetWide(math.floor((fw - u(56)) * 0.47))
leftCol:DockMargin(0, 0, u(16), 0)

local rightCol = vgui.Create("EditablePanel", body)
rightCol:Dock(FILL)


local editZone = state.editZoneID and CTF.GetZone(state.editZoneID) or nil
local isEdit = state.editZoneID ~= nil
local isAP = editZone and editZone.isOutpost == true
local headerLabel = "NOUVEAU SECTEUR CTF"

if isEdit then
local displayName = state.draftName ~= "" and state.draftName or state.editZoneID
headerLabel = "ÉDITION · " .. displayName
end

local formHeader = vgui.Create("DPanel", leftCol)
formHeader:Dock(TOP)
formHeader:SetTall(u(36))
formHeader:DockMargin(0, 0, 0, u(8))
formHeader.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colCardBg)
R.Outline(0, 0, w, h, 0, isEdit and C.gold or C.border, 1)
R.Rect(0, 0, u(3), h, 0, isEdit and C.gold or colNewAccent)
draw.SimpleText(headerLabel, MRPUI.Font("action"), u(12), h * 0.5,
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if isAP then
draw.SimpleText("AVANT-POSTE", MRPUI.Font("meta"), w - u(10), h * 0.5,
C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end

local formFooter = vgui.Create("EditablePanel", leftCol)
formFooter:Dock(BOTTOM)
formFooter:SetTall(u(96))
formFooter:DockMargin(0, u(10), 0, 0)

local saveBtn = styleBtn(
MRPUI.LayoutButton(formFooter),
isEdit and "METTRE À JOUR LA ZONE" or "ENREGISTRER LA ZONE",
"primary",
"action"
)
saveBtn:Dock(TOP)
saveBtn:SetTall(u(46))

local cancelBtn = styleBtn(MRPUI.LayoutButton(formFooter), "ANNULER LE BROUILLON", "ghost", "section")
cancelBtn:Dock(TOP)
cancelBtn:DockMargin(0, u(8), 0, 0)
cancelBtn:SetTall(u(40))

local formScroll = UI.Scroll(leftCol)
formScroll.paradoxCanvasPadding = 0
local formCanvas = formScroll:GetCanvas()

makeSectionLabel(formCanvas, "NOM DU SECTEUR", 2)
local nameFrame = UI.TextEntry(formCanvas)
nameFrame:Dock(TOP)
nameFrame:SetTall(u(42))
nameFrame.Entry:SetFont(MRPUI.Font("body"))
nameFrame.Entry:SetPlaceholderText("ex : Pont Nord, Carrefour Est...")
nameFrame.Entry:SetUpdateOnType(true)
nameFrame.Entry:SetValue(state.draftName ~= "" and state.draftName or "")
nameFrame.Entry.OnValueChange = function(_, val)
state.draftName = val or ""
end

makeSectionLabel(formCanvas, "FORME DE LA ZONE", 10)
local shapeRow = vgui.Create("EditablePanel", formCanvas)
shapeRow:Dock(TOP)
shapeRow:SetTall(u(38))

local sphereBtn = MRPUI.LayoutButton(shapeRow)
local boxBtn = MRPUI.LayoutButton(shapeRow)
local radiusHost
local cachedPosLine, cachedGeomLine = formatPosSummary(state, LocalPlayer())

local function refreshPosCardCache()
cachedPosLine, cachedGeomLine = formatPosSummary(state, LocalPlayer())
end

local function syncShapeButtons()
local isSphere = state.shape == "sphere"
sphereBtn.paradoxVariant = isSphere and "primary" or "ghost"
boxBtn.paradoxVariant = (not isSphere) and "primary" or "ghost"
refreshPosCardCache()

if IsValid(radiusHost) then
radiusHost:SetVisible(isSphere)
formCanvas:InvalidateLayout(true)
end
end

sphereBtn:Dock(LEFT)
sphereBtn:SetWide(math.floor((fw - u(56)) * 0.22))
sphereBtn:SetFont(MRPUI.Font("section"))
sphereBtn:SetText("SPHÈRE")
sphereBtn.DoClick = function()
state.shape = "sphere"
syncShapeButtons()
end

boxBtn:Dock(FILL)
boxBtn:DockMargin(u(8), 0, 0, 0)
boxBtn:SetFont(MRPUI.Font("section"))
boxBtn:SetText("BOÎTE AABB")
boxBtn.DoClick = function()
state.shape = "box"
syncShapeButtons()
end

radiusHost = vgui.Create("EditablePanel", formCanvas)
radiusHost:Dock(TOP)
radiusHost:SetTall(u(94))

local radiusSlider = UI.Slider(radiusHost, "Rayon (unités)", ctx.radiusMin, ctx.radiusMax, state.radius, 0)
radiusSlider:Dock(TOP)
radiusSlider.OnValueChanged = function(_, val)
state.radius = math.Clamp(math.floor(val + 0.5), ctx.radiusMin, ctx.radiusMax)
refreshPosCardCache()
end

local timeSlider = UI.Slider(formCanvas, "Temps de capture (sec)", 5, 300, state.draftCaptureTime, 0)
timeSlider:Dock(TOP)
timeSlider:DockMargin(0, u(4), 0, 0)
timeSlider.OnValueChanged = function(_, val)
state.draftCaptureTime = math.Clamp(math.floor(val + 0.5), 5, 300)
end

makeSectionLabel(formCanvas, "FACTION PAR DÉFAUT", 6)
local factionCombo = UI.Create("DComboBox", formCanvas)
factionCombo:Dock(TOP)
factionCombo:SetTall(u(42))
MRPUI.StyleSelection(factionCombo, u)

local factions = buildFactionChoices()
local selectedIdx = 1

for i = 1, #factions do
factionCombo:AddChoice(factions[i].label, factions[i].id)

if factions[i].id == state.draftDefaultFaction then
selectedIdx = i
end
end

factionCombo:ChooseOptionID(selectedIdx)
factionCombo.OnSelect = function(_, _, _, data)
state.draftDefaultFaction = isstring(data) and data or ""
end

local useCheck = UI.CheckBox(
formCanvas,
"Activation via touche [E] sur le drapeau",
state.draftUseToStart,
function(_, val)
state.draftUseToStart = val == true
end
)
useCheck:Dock(TOP)
useCheck:DockMargin(0, u(10), 0, u(6))

local posCard = vgui.Create("DPanel", formCanvas)
posCard:Dock(TOP)
posCard:DockMargin(0, u(6), 0, u(6))
posCard:SetTall(u(76))
posCard:DockPadding(u(12), u(8), u(12), u(8))
posCard.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colCardBg)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText(cachedPosLine, MRPUI.Font("meta"), u(12), u(12),
C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(cachedGeomLine, MRPUI.Font("meta12"), u(12), u(36),
C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local replaceBtn = styleBtn(MRPUI.LayoutButton(posCard), "REPLACER EN 3D", "secondary", "meta")
replaceBtn:Dock(RIGHT)
replaceBtn:SetWide(u(136))
replaceBtn:DockMargin(0, u(14), 0, u(14))
replaceBtn.DoClick = function()
ctx.beginReposition3D()
frame:Remove()
end

local errorLbl = UI.Create("DLabel", formCanvas)
errorLbl:Dock(TOP)
errorLbl:DockMargin(0, u(4), 0, u(4))
errorLbl:SetTall(u(22))
errorLbl:SetFont(MRPUI.Font("body14"))
errorLbl:SetTextColor(C.danger)
errorLbl:SetText("")

syncShapeButtons()

saveBtn.DoClick = function()
local cleanName = string.Trim(nameFrame.Entry:GetValue() or "")

if cleanName == "" or #cleanName > 64 then
errorLbl:SetText("Veuillez saisir un nom de secteur (1 à 64 caractères).")

return
end

local ply = LocalPlayer()
local targetPos = state.flagPos or state.spherePos or (IsValid(ply) and ply:GetPos() or nil)

if not targetPos then
errorLbl:SetText("Position du drapeau introuvable.")

return
end

local minPos, maxPos = state.minPos, state.maxPos

if state.shape == "box" and (not minPos or not maxPos) then
local half = math.Clamp(state.radius, ctx.radiusMin, 1024)
minPos = Vector(targetPos.x - half, targetPos.y - half, targetPos.z - ctx.boxZBelow)
maxPos = Vector(targetPos.x + half, targetPos.y + half, targetPos.z + ctx.boxZAbove)
end

errorLbl:SetText("")
ctx.sendSaveAction({
zoneID = state.editZoneID,
name = cleanName,
pos = targetPos,
shape = state.shape,
radius = state.radius,
minPos = minPos,
maxPos = maxPos,
captureTime = state.draftCaptureTime,
defaultFaction = state.draftDefaultFaction,
useToStart = state.draftUseToStart,
})
end

cancelBtn.DoClick = function()
ctx.resetDraft()
openMenu(nil)
end


local listTop = vgui.Create("EditablePanel", rightCol)
listTop:Dock(TOP)
listTop:SetTall(u(42))
listTop:DockMargin(0, 0, 0, u(8))

local searchEntry = UI.SearchEntry(listTop, "Rechercher un secteur...", true)
local searchFrame = searchEntry:GetParent()
searchFrame:Dock(FILL)
searchFrame:DockMargin(0, 0, u(8), 0)
MRPUI.StyleSearch(searchFrame, u)

local newBtn = styleBtn(MRPUI.LayoutButton(listTop), "+ NOUVEAU", "secondary", "meta")
newBtn:Dock(RIGHT)
newBtn:SetWide(u(112))
newBtn.DoClick = function()
ctx.resetDraft()
openMenu(nil)
end

local listScroll = UI.Scroll(rightCol)
listScroll.paradoxCanvasPadding = 0
local listCanvas = listScroll:GetCanvas()

local function populateZoneList()
if not IsValid(listCanvas) then return end

listCanvas:Clear()

local zones = CTF.GetOrderedZones()
local query = string.lower(string.Trim(searchEntry:GetValue() or ""))
local shown = 0

for i = 1, #zones do
local z = zones[i]
local hay = string.lower((z.name or "") .. " " .. (z.id or "") .. " " .. (z.ownerFaction or ""))

if query == "" or string.find(hay, query, 1, true) then
shown = shown + 1
local zoneRef = z
local cl = zoneRef._cl or (CTF._cl and CTF._cl.classifyZone(zoneRef))
local accent = cl and cl.color or CTF.GetFactionColor(zoneRef.ownerFaction)
local isSelected = state.editZoneID == zoneRef.id
local isOutpost = zoneRef.isOutpost == true
local rowTitle = zoneRef.name or zoneRef.id
local badgeX = u(14) + MRPUI.TextWidth(rowTitle, "action") + u(8)
local shapeTxt = zoneRef.shape == "box"
and "Boîte AABB"
or ("Sphère · " .. zoneRef.radius .. " u")
local rowSub = shapeTxt .. " · " .. (zoneRef.captureTime or 20) .. " s"
.. (zoneRef.useToStart and " · [E]" or "")
.. " · " .. (cl and cl.badge or "Libre")

local row = vgui.Create("DPanel", listCanvas)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(6))
row:SetTall(u(76))
row:DockPadding(u(12), u(8), u(10), u(8))
row.Paint = function(self, w, h)
local bg = isSelected and colRowSel or (self:IsHovered() and colRowHover or colRowBg)
R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, isSelected and C.gold or C.border, 1)
R.Rect(0, 0, u(3), h, 0, accent)

draw.SimpleText(rowTitle, MRPUI.Font("action"),
u(14), u(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

if isOutpost then
R.Rect(badgeX, u(12), u(32), u(18), 0, colOutpostBg)
draw.SimpleText("AP", MRPUI.Font("meta12"), badgeX + u(16), u(21),
C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

draw.SimpleText(rowSub, MRPUI.Font("meta12"),
u(14), u(42), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local btnRow = vgui.Create("EditablePanel", row)
btnRow:Dock(RIGHT)
btnRow:SetWide(u(236))
btnRow:DockMargin(0, u(12), 0, u(12))

local delBtn = styleBtn(
MRPUI.LayoutButton(btnRow),
isOutpost and "RÉINIT." or "SUPPR.",
"danger",
"meta12"
)
delBtn:Dock(RIGHT)
delBtn:SetWide(u(68))
delBtn.DoClick = function()
local confirmTitle = isOutpost and "Réinitialiser l'avant-poste" or "Supprimer le secteur"
local confirmText = isOutpost
and ("Réinitialiser « " .. zoneRef.name .. " » aux valeurs par défaut ?")
or ("Supprimer définitivement « " .. zoneRef.name .. " » ?")

MRPUI.Confirm(confirmTitle, confirmText, function()
ctx.sendSimpleZoneAction(CTF.ToolAction.DELETE, zoneRef.id)
end)
end

local repBtn = styleBtn(MRPUI.LayoutButton(btnRow), "POS.", "ghost", "meta12")
repBtn:Dock(RIGHT)
repBtn:DockMargin(0, 0, u(4), 0)
repBtn:SetWide(u(48))
repBtn:SetTooltip("Replacer en 3D sur la carte")
repBtn.DoClick = function()
ctx.loadZoneIntoDraft(zoneRef)
ctx.beginReposition3D()
frame:Remove()
end

local editBtn = styleBtn(MRPUI.LayoutButton(btnRow), "ÉDITER", "secondary", "meta12")
editBtn:Dock(RIGHT)
editBtn:DockMargin(0, 0, u(4), 0)
editBtn:SetWide(u(62))
editBtn.DoClick = function()
openMenu(zoneRef.id)
end

local tpBtn = styleBtn(MRPUI.LayoutButton(btnRow), "TP", "ghost", "meta12")
tpBtn:Dock(RIGHT)
tpBtn:DockMargin(0, 0, u(4), 0)
tpBtn:SetWide(u(42))
tpBtn:SetTooltip("Téléporter au drapeau")
tpBtn.DoClick = function()
ctx.sendSimpleZoneAction(CTF.ToolAction.TELEPORT, zoneRef.id)
end
end
end

if shown == 0 then
UI.EmptyNotice(listScroll, #zones == 0
and "Aucun secteur configuré sur cette carte."
or "Aucun secteur ne correspond à la recherche.")
end
end

searchEntry.OnValueChange = function()
populateZoneList()
end

ctx.setMenuRefresh(populateZoneList)
populateZoneList()

hook.Add("ParadoxMRP:CaptureZonesChanged", ZONES_HOOK_ID, function()
if IsValid(frame) and ctx.getMenuRefresh() then
ctx.getMenuRefresh()()
end
end)

frame.OnRemove = function()
hook.Remove("ParadoxMRP:CaptureZonesChanged", ZONES_HOOK_ID)

if ctx.getMenu() == frame then
ctx.setMenu(nil)
ctx.setMenuRefresh(nil)
end
end
end

return openMenu
end

