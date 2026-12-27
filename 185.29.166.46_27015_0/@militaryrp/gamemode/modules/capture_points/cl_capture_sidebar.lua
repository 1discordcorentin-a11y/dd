-- oink.industries
-- lua source: @militaryrp/gamemode/modules/capture_points/cl_capture_sidebar.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local CTF = ParadoxMRP.CapturePoints
local Config = CTF.Config
local CL = CTF._cl

local colLetterBg = CL.colLetterBg
local colCardBg = MRPUI.ThemeSwatch("surface", 244)
local colRowBg = MRPUI.ThemeSwatch("surface", 242)
local colRowHover = MRPUI.ThemeSwatch("raised", 246)
local colProgressTrack = CL.colProgressTrack

local UNITS_PER_METER = 52.5

local function normalizeSearch(text)
local upper = CL.upper(string.Trim(text or ""))

return (upper:gsub("É", "E"):gsub("È", "E"):gsub("Ê", "E"):gsub("Ô", "O"):gsub("À", "A"):gsub("’", "'"))
end

local function makeDivider(parent, u, marginTop, marginBot)
local line = vgui.Create("DPanel", parent)
line:Dock(TOP)
line:DockMargin(u(24), u(marginTop or 0), u(24), u(marginBot or 0))
line:SetTall(1)
line.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.border)
end

return line
end

local function buildDrawerHeader(rightCol, u, titleText, closeDrawer)
local header = vgui.Create("EditablePanel", rightCol)
header:Dock(TOP)
header:DockMargin(u(24), u(18), u(24), u(14))
header:SetTall(u(46))

local title = UI.Create("DLabel", header)
title:Dock(FILL)
title:SetFont(MRPUI.Font("heading"))
title:SetTextColor(C.text)
title:SetContentAlignment(4)
title:SetText(titleText)
MRPUI.StyleLabel(title, "heading", 4)

local closeBtn = MRPUI.LayoutButton(header)
closeBtn:Dock(RIGHT)
closeBtn:SetWide(u(44))
closeBtn:SetText("")
closeBtn.paradoxVariant = "icon"
closeBtn.paradoxIcon = "close"
closeBtn.DoClick = function()
if closeDrawer then
closeDrawer()
elseif IsValid(rightCol) then
rightCol:SetVisible(false)
end
end

makeDivider(rightCol, u, 0, 0)
end

local function makeFormField(parent, u, labelText, placeholder, initialValue, numeric)
local cap = UI.Create("DLabel", parent)
cap:Dock(TOP)
cap:DockMargin(0, u(10), 0, u(6))
cap:SetTall(u(20))
cap:SetFont(MRPUI.Font("meta"))
cap:SetTextColor(C.muted)
cap:SetText(labelText)

local frame = UI.TextEntry(parent)
frame:Dock(TOP)
frame:SetTall(u(46))
frame.Entry:SetFont(MRPUI.Font("body"))
frame.Entry:SetPlaceholderText(placeholder or "")
frame.Entry:SetUpdateOnType(true)

if numeric then
frame.Entry:SetNumeric(true)
end

if isstring(initialValue) and initialValue ~= "" then
frame.Entry:SetValue(initialValue)
end

return frame.Entry
end

local function buildAdminCreateView(ctx)
local rightCol = ctx.rightCol
local u = ctx.u
local st = ctx.st
local rebuildDrawer = ctx.rebuildDrawer

buildDrawerHeader(rightCol, u, "CRÉER UN SECTEUR", ctx.closeDrawer)

local footer = vgui.Create("EditablePanel", rightCol)
footer:Dock(BOTTOM)
footer:DockMargin(u(24), u(12), u(24), u(22))
footer:SetTall(u(104))

local createBtn = MRPUI.LayoutButton(footer)
createBtn:Dock(TOP)
createBtn:SetTall(u(48))
createBtn.paradoxVariant = "primary"
createBtn:SetFont(MRPUI.Font("action"))
createBtn:SetContentAlignment(4)
createBtn:SetTextInset(u(16), 0)
createBtn:SetText("CRÉER À MA POSITION")

local backBtn = MRPUI.LayoutButton(footer)
backBtn:Dock(TOP)
backBtn:DockMargin(0, u(8), 0, 0)
backBtn:SetTall(u(44))
backBtn.paradoxVariant = "ghost"
backBtn:SetFont(MRPUI.Font("action"))
backBtn:SetText("RETOUR À LA LISTE")
backBtn.DoClick = function()
st.adminCreating = false
rebuildDrawer()
end

local bodyHost = vgui.Create("EditablePanel", rightCol)
bodyHost:Dock(FILL)
bodyHost:DockMargin(u(24), u(6), u(24), 0)

local scroll = UI.Scroll(bodyHost)
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()

local idEntry = makeFormField(canvas, u, "IDENTIFIANT TECHNIQUE", "ex : pont_nord", "", false)
local nameEntry = makeFormField(canvas, u, "NOM DU SECTEUR", "ex : Pont Nord", "", false)
local radiusEntry = makeFormField(canvas, u, "RAYON DE CAPTURE (64 À 4096 U)",
"260", tostring(Config.defaultRadius or 260), true)
local timeEntry = makeFormField(canvas, u, "TEMPS DE CAPTURE (5 À 300 S)",
"20", tostring(Config.defaultCaptureTime or 20), true)

local errorLbl = UI.Create("DLabel", canvas)
errorLbl:Dock(TOP)
errorLbl:DockMargin(0, u(12), 0, 0)
errorLbl:SetTall(u(24))
errorLbl:SetFont(MRPUI.Font("body14"))
errorLbl:SetTextColor(C.danger)
errorLbl:SetText("")

local me = LocalPlayer()
local posText = "Position actuelle indisponible"
if IsValid(me) then
local p = me:GetPos()
posText = string.format("Position : X %d · Y %d · Z %d",
math.floor(p.x + 0.5), math.floor(p.y + 0.5), math.floor(p.z + 0.5))
end

local infoCard = vgui.Create("DPanel", canvas)
infoCard:Dock(TOP)
infoCard:DockMargin(0, u(14), 0, u(8))
infoCard:SetTall(u(84))
infoCard.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colCardBg)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText(posText, MRPUI.Font("meta"), u(14), u(16), C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText("Placé à votre position via PARAGON (ctf_add).",
MRPUI.Font("body14"), u(14), u(40), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText("Pour une zone rectangulaire (AABB) : outil SWEP mrp_ctf_tool.",
MRPUI.Font("meta12"), u(14), u(60), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

createBtn.DoClick = function()
local zoneID = string.Trim(idEntry:GetValue() or "")
local zoneName = string.Trim(nameEntry:GetValue() or "")
local radius = math.floor(tonumber(radiusEntry:GetValue()) or 0)
local capTime = math.floor(tonumber(timeEntry:GetValue()) or 0)

if zoneID == "" or #zoneID > 48 or not zoneID:match("^[a-zA-Z0-9_%-]+$") then
errorLbl:SetText("Identifiant invalide (lettres, chiffres, _ ou -, max 48).")

return
end

if zoneName == "" or #zoneName > 64 then
errorLbl:SetText("Nom du secteur requis (1 à 64 caractères).")

return
end

if radius < 64 or radius > 4096 then
errorLbl:SetText("Le rayon doit être compris entre 64 et 4096 unités.")

return
end

if capTime < 5 or capTime > 300 then
errorLbl:SetText("Le temps de capture doit être entre 5 et 300 secondes.")

return
end

local sent = CL.runParagonCommand("ctf_add", {
zone_id = zoneID,
name = zoneName,
radius = radius,
capture_time = capTime,
})

if not sent then
errorLbl:SetText("Commande refusée ou délai anti-spam actif. Réessayez.")

return
end

errorLbl:SetText("")
st.adminCreating = false
st.selectedZoneID = zoneID
rebuildDrawer()
end
end

local function buildPlayerDetail(detailHost, ctx, selectedZone)
if not selectedZone then
if detailHost._selectedZoneID ~= nil or IsValid(detailHost._detailCard) or detailHost:IsVisible() then
detailHost:Clear()
detailHost._selectedZoneID = nil
detailHost._detailCard = nil
detailHost._updateDetailZone = nil
detailHost:SetTall(0)
detailHost:SetVisible(false)

if IsValid(detailHost:GetParent()) then
detailHost:GetParent():InvalidateLayout()
end
end

return
end

if detailHost._selectedZoneID == selectedZone.id and IsValid(detailHost._detailCard)
and detailHost._updateDetailZone then
detailHost._updateDetailZone(selectedZone)

return
end

detailHost:Clear()

local u = ctx.u
local myFaction = ctx.myFaction
local uncapTime = Config.defaultUncaptureTime or 30
local intervalMin = math.max(1, math.floor((Config.interestInterval or 300) / 60 + 0.5))
local rewardText = ParadoxMRP.FormatMoney(Config.captureMoneyReward or 250, myFaction)
local incomeText = ParadoxMRP.FormatMoney(Config.interestMoney or 5000, myFaction)
local detail = {
zone = selectedZone,
cl = nil,
upperTitle = "",
ownerLine = "",
ruleLine = "",
rateLine = "",
rateCol = C.muted,
statusRaw = "",
statusFit = "",
statusFitW = -1,
statusCol = C.muted,
}

local function updateDetailZone(zone)
detail.zone = zone
detail.cl = zone._cl or CL.classifyZone(zone)

local ownerFac = ParadoxMRP.GetFaction(zone.ownerFaction)
local isOurs = zone.ownerFaction ~= "" and zone.ownerFaction == myFaction
local capTime = zone.captureTime or Config.defaultCaptureTime or 20
local stable = isOurs and not zone.contested and zone.raiderFaction == "" and (zone.progress or 0) >= 1

detail.upperTitle = zone._upperName or CL.upper(zone.name or "")
detail.ownerLine = ownerFac and ("Contrôle : " .. ownerFac.country .. " · " .. ownerFac.regimentShort)
or "Contrôle : Aucun (Secteur libre)"
detail.ruleLine = string.format("Capture %d s · Neutralisation %d s · +%s capture",
capTime, uncapTime, rewardText)
detail.rateLine = "+" .. incomeText .. " / " .. intervalMin .. " min"
detail.rateCol = stable and C.success or C.muted

if isOurs and zone.contested then
detail.statusRaw = "Versement auto suspendu : secteur contesté"
detail.statusCol = C.warning
elseif isOurs and not stable then
detail.statusRaw = "Versement auto suspendu : secteur instable"
detail.statusCol = C.warning
elseif isOurs then
detail.statusRaw = "Versement auto : +" .. incomeText .. " / " .. intervalMin .. " min → Trésorerie"
detail.statusCol = C.success
else
detail.statusRaw = "Contrôlez le secteur pour alimenter la trésorerie (+"
.. incomeText .. " / " .. intervalMin .. " min)"
detail.statusCol = C.muted
end

detail.statusFitW = -1
detail.statusFit = detail.statusRaw
end

detailHost:SetVisible(true)
detailHost:SetTall(u(216))

local card = vgui.Create("DPanel", detailHost)
card:Dock(FILL)
card:DockPadding(u(14), u(12), u(14), u(12))

card.Paint = function(_, w, h)
local cl = detail.cl

R.Rect(0, 0, w, h, 0, colCardBg)
R.Outline(0, 0, w, h, 0, C.border, 1)
R.Rect(0, 0, u(3), h, 0, cl.color)

draw.SimpleText(detail.upperTitle, MRPUI.Font("action"), u(14), u(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(cl.pctLabel, MRPUI.Font("meta"), w - u(14), u(16), cl.color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

draw.SimpleText(detail.ownerLine, MRPUI.Font("body14"), u(14), u(44), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(detail.ruleLine, MRPUI.Font("meta12"), u(14), u(68), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

R.Rect(u(14), u(90), w - u(28), 1, 0, C.border)

draw.SimpleText("TRÉSORERIE", MRPUI.Font("meta"), u(14), u(100), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(detail.rateLine, MRPUI.Font("meta"), w - u(14), u(100),
detail.rateCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

local availW = w - u(28)

if detail.statusFitW ~= availW then
detail.statusFitW = availW
detail.statusFit = MRPUI.FitText(detail.statusRaw, MRPUI.Font("meta12"), availW)
end

draw.SimpleText(detail.statusFit, MRPUI.Font("meta12"),
u(14), u(124), detail.statusCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local btnRow = vgui.Create("EditablePanel", card)
btnRow:Dock(BOTTOM)
btnRow:SetTall(u(46))

local centerBtn = MRPUI.LayoutButton(btnRow)
centerBtn:Dock(FILL)
centerBtn.paradoxVariant = "secondary"
centerBtn:SetFont(MRPUI.Font("section"))
centerBtn:SetText("CENTRER SUR LA CARTE")
centerBtn.DoClick = function()
ctx.centerOnZone(detail.zone)
end

detailHost._selectedZoneID = selectedZone.id
detailHost._detailCard = card
detailHost._updateDetailZone = updateDetailZone
updateDetailZone(selectedZone)

if IsValid(detailHost:GetParent()) then
detailHost:GetParent():InvalidateLayout()
end
end

local function buildAdminFooter(footerHost, ctx, selectedZone)
local nextKey = selectedZone and selectedZone.id or false

if footerHost._adminBuilt and footerHost._adminSelectedID == nextKey then
footerHost._selectedZone = selectedZone

return
end

footerHost:Clear()
footerHost._adminBuilt = true
footerHost._adminSelectedID = nextKey
footerHost._selectedZone = selectedZone

local u = ctx.u
local st = ctx.st
local rebuildDrawer = ctx.rebuildDrawer
local hasSelection = selectedZone ~= nil

footerHost:SetTall(u(hasSelection and 110 or 54))

if hasSelection then
local actionRow = vgui.Create("EditablePanel", footerHost)
actionRow:Dock(TOP)
actionRow:DockMargin(0, 0, 0, u(10))
actionRow:SetTall(u(42))

local isOutpost = selectedZone.isOutpost == true
local delBtn = MRPUI.LayoutButton(actionRow)
delBtn:Dock(LEFT)
delBtn:SetWide(u(188))
delBtn.paradoxVariant = "danger"
delBtn:SetFont(MRPUI.Font("section"))
delBtn:SetText(isOutpost and "RÉINITIALISER" or "SUPPRIMER")
delBtn.DoClick = function()
local z = footerHost._selectedZone
if not z then return end

local outpost = z.isOutpost == true
local title = outpost and "Réinitialiser l'avant-poste" or "Supprimer le secteur"
local body = outpost
and ("Réinitialiser l'avant-poste « " .. (z.name or z.id) .. " » aux valeurs par défaut ?")
or ("Supprimer définitivement le secteur « " .. (z.name or z.id) .. " » ?")

MRPUI.Confirm(
title,
body,
function()
if CL.runParagonCommand("ctf_remove", {zone_id = z.id}) and not outpost then
st.selectedZoneID = nil
end
end
)
end

local resetBtn = MRPUI.LayoutButton(actionRow)
resetBtn:Dock(FILL)
resetBtn:DockMargin(u(8), 0, 0, 0)
resetBtn.paradoxVariant = "ghost"
resetBtn:SetFont(MRPUI.Font("section"))
resetBtn:SetText("RÉINITIALISER TOUT")
resetBtn.DoClick = function()
MRPUI.Confirm(
"Neutraliser tous les secteurs",
"Remettre tous les secteurs de capture de la carte à l'état neutre ?",
function()
CL.runParagonCommand("ctf_reset", {})
end
)
end
end

local createBtn = MRPUI.LayoutButton(footerHost)
createBtn:Dock(BOTTOM)
createBtn:SetTall(u(48))
createBtn.paradoxVariant = "primary"
createBtn:SetFont(MRPUI.Font("action"))
createBtn:SetContentAlignment(4)
createBtn:SetTextInset(u(16), 0)
createBtn:SetText("CRÉER UN SECTEUR")
createBtn.DoClick = function()
st.adminCreating = true
rebuildDrawer()
end

if IsValid(footerHost:GetParent()) then
footerHost:GetParent():InvalidateLayout()
end
end

local function createSectorRow(canvas, zone, zoneIndex, ctx, myPos, adminMode, onSelect)
local u = ctx.u
local st = ctx.st
local data = {
zone = zone,
cl = nil,
letter = "",
upperName = "",
rightSubText = "",
rightSubCol = C.muted,
cachedFitW = -1,
fittedName = "",
}

local function updateRowData(nextZone, nextIndex, nextPos)
data.zone = nextZone
data.cl = nextZone._cl or CL.classifyZone(nextZone)
data.letter = CTF.GetZoneLetter(nextZone, nextIndex)

local upperName = nextZone._upperName or CL.upper(nextZone.name or nextZone.id or "")

if upperName ~= data.upperName then
data.upperName = upperName
data.cachedFitW = -1
data.fittedName = upperName
end

if not adminMode then
local distM = math.floor(math.sqrt(nextPos:DistToSqr(nextZone.pos)) / UNITS_PER_METER + 0.5)
data.rightSubText = distM .. " m"
data.rightSubCol = C.muted
else
data.rightSubText = ""
data.rightSubCol = C.muted
end
end

updateRowData(zone, zoneIndex, myPos)

local row = UI.Create("DButton", canvas)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(6))
row:SetTall(u(88))
row:SetText("")
row.UpdateZoneData = function(_, nextZone, nextIndex, nextPos)
updateRowData(nextZone, nextIndex, nextPos)
end

row.Paint = function(self, w, h)
local cl = data.cl
local sel = st.selectedZoneID == data.zone.id
local hov = self:IsHovered()
local bg = sel and C.selected or (hov and colRowHover or colRowBg)
local edge = sel and C.gold or (hov and C.line or C.border)
local col = cl.color

R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, edge, 1)

local boxSz = u(46)
local boxX, boxY = u(14), u(15)
colLetterBg.r, colLetterBg.g, colLetterBg.b, colLetterBg.a = col.r, col.g, col.b, 30
R.Rect(boxX, boxY, boxSz, boxSz, 0, colLetterBg)
R.Outline(boxX, boxY, boxSz, boxSz, 0, col, 1)
draw.SimpleText(data.letter, MRPUI.Font("heading"),
boxX + boxSz * 0.5, boxY + boxSz * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local textX = u(74)
local availW = w - textX - u(78)

if availW ~= data.cachedFitW then
data.cachedFitW = availW
data.fittedName = MRPUI.FitText(data.upperName, MRPUI.Font("action"), availW)
end

draw.SimpleText(data.fittedName, MRPUI.Font("action"), textX, u(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(cl.pctLabel, MRPUI.Font("meta"), w - u(14), u(17), col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

draw.SimpleText(cl.rowStatus, MRPUI.Font("meta"), textX, u(44), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

if data.rightSubText ~= "" then
draw.SimpleText(data.rightSubText, MRPUI.Font("meta"),
w - u(14), u(44), data.rightSubCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

local barX, barY, barW, barH = u(14), h - u(14), w - u(28), u(4)
R.Rect(barX, barY, barW, barH, 0, colProgressTrack)

if cl.progress > 0 then
local fillW = math.max(u(4), math.floor(barW * math.Clamp(cl.progress, 0, 1) + 0.5))
R.Rect(barX, barY, fillW, barH, 0, col)
end
end

row.DoClick = function()
onSelect(data.zone)
end

return row
end

function CL.buildRightPanel(ctx)
local rightCol = ctx.rightCol
if not IsValid(rightCol) then return end

local u = ctx.u
local st = ctx.st
local adminMode = st.drawerMode == "admin" and ctx.isMapAdmin(LocalPlayer())

local function rebuildDrawer()
CL.buildRightPanel(ctx)
end

ctx.rebuildDrawer = rebuildDrawer
rightCol._drawerAdminMode = adminMode
rightCol._drawerCreating = st.adminCreating
rightCol:Clear()

if adminMode and st.adminCreating then
rightCol._refreshSectorList = nil
buildAdminCreateView(ctx)

return
end

buildDrawerHeader(rightCol, u, adminMode and "GÉRER LES SECTEURS" or "SECTEURS", ctx.closeDrawer)

local searchHost = vgui.Create("EditablePanel", rightCol)
searchHost:Dock(TOP)
searchHost:DockMargin(u(24), u(14), u(24), u(12))
searchHost:SetTall(u(54))

local search = UI.SearchEntry(searchHost, "Rechercher un secteur", true)
local searchFrame = search:GetParent()
searchFrame:Dock(FILL)
searchFrame:DockMargin(0, 0, 0, 0)
MRPUI.StyleSearch(searchFrame, u)

if isstring(st.searchQuery) and st.searchQuery ~= "" then
search:SetValue(st.searchQuery)
end

local bottomHost = vgui.Create("EditablePanel", rightCol)
bottomHost:Dock(BOTTOM)
bottomHost:DockMargin(u(24), u(10), u(24), u(20))

local listHost = vgui.Create("EditablePanel", rightCol)
listHost:Dock(FILL)
listHost:DockMargin(u(24), 0, u(24), 0)

local scroll = UI.Scroll(listHost)
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()

local renderedIDs = {}
local rowPanels = {}
local renderedEmptyState = "uninitialized"
local rebuildList

local function onSelectZone(zone)
if adminMode and st.selectedZoneID == zone.id then
st.selectedZoneID = nil
rebuildList()

return
end

st.selectedZoneID = zone.id
ctx.centerOnZone(zone, true)
rebuildList()
end

rebuildList = function()
if not IsValid(canvas) then return end

local zones = CTF.GetOrderedZones()
local query = normalizeSearch(st.searchQuery)
local selectedZone = nil
local matchedZones = {}
local matchedIndices = {}
local shown = 0
local me = LocalPlayer()
local myPos = IsValid(me) and me:GetPos() or Vector(0, 0, 0)

for i = 1, #zones do
local z = zones[i]
local cl = z._cl or CL.classifyZone(z)
local letter = CTF.GetZoneLetter(z, i)
local match = query == ""

if not match then
local hay = normalizeSearch((z.name or "") .. " " .. (z.id or "") .. " "
.. letter .. " " .. cl.rowStatus .. " " .. (z.ownerFaction or ""))
match = string.find(hay, query, 1, true) ~= nil
end

if match then
shown = shown + 1
matchedZones[shown] = z
matchedIndices[shown] = i
end

if z.id == st.selectedZoneID then
selectedZone = z
end
end

local nextEmptyState = nil

if #zones == 0 then
nextEmptyState = "no_zones"
elseif shown == 0 then
nextEmptyState = "no_match"
end

local listChanged = nextEmptyState ~= renderedEmptyState or shown ~= #renderedIDs

if not listChanged then
for k = 1, shown do
if matchedZones[k].id ~= renderedIDs[k] or not IsValid(rowPanels[k]) then
listChanged = true
break
end
end
end

if listChanged then
canvas:Clear()
renderedIDs = {}
rowPanels = {}
renderedEmptyState = nextEmptyState

if nextEmptyState == "no_zones" then
local emptyMsg = adminMode
and "Aucun secteur configuré sur cette carte.\nCliquez « CRÉER UN SECTEUR » ci-dessous."
or "Aucun secteur de conquête configuré sur cette carte."
UI.EmptyNotice(scroll, emptyMsg)
elseif nextEmptyState == "no_match" then
UI.EmptyNotice(scroll, "Aucun secteur ne correspond à votre recherche.")
else
for k = 1, shown do
local z = matchedZones[k]
renderedIDs[k] = z.id
rowPanels[k] = createSectorRow(
canvas, z, matchedIndices[k], ctx, myPos, adminMode, onSelectZone
)
end
end
else
for k = 1, shown do
rowPanels[k]:UpdateZoneData(matchedZones[k], matchedIndices[k], myPos)
end
end

if adminMode then
buildAdminFooter(bottomHost, ctx, selectedZone)
else
buildPlayerDetail(bottomHost, ctx, selectedZone)
end
end

search.OnValueChange = function(_, value)
st.searchQuery = value or ""
rebuildList()
end

rightCol._refreshSectorList = rebuildList
rebuildList()
end

