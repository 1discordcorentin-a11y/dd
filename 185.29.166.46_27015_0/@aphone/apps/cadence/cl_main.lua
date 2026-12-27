-- oink.industries
-- lua source: @aphone/apps/cadence/cl_main.lua

local APP = {}

local iconCadence = Material("paradox_mrp/aphone/icons/cadence.png", "smooth 1")
local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted

APP.name = "Cadence"
APP.icon = iconCadence
APP.Order = 7

local KIND_LABELS = {
convocation = "Convocation",
bulletin = "Convocation",
training = "Entraînement",
briefing = "Briefing",
permission = "Permission",
leave = "Permission",
deadline = "Échéance"
}

local function buildTimelineItems(scheduleRows, leaveRows, filterKey)
local items = {}
local seenLeaves = {}

for i = 1, #scheduleRows do
local row = scheduleRows[i]
local kind = string.lower(row.kind or "convocation")
local isLeave = kind == "leave" or kind == "permission"

if isLeave and row.id then
seenLeaves[row.id] = true
end

local keep = filterKey == "all"
or (filterKey == "leaves" and isLeave)
or (filterKey == "events" and not isLeave)

if keep then
local whenText = row.startTime ~= "" and row.startTime or "À confirmer"

if row.endTime and row.endTime ~= "" then
whenText = whenText .. " → " .. row.endTime
end

items[#items + 1] = {
id = "sched_" .. kind .. "_" .. tostring(row.id or i),
title = row.title ~= "" and row.title or "Rendez-vous",
description = row.description or "",
kind = kind,
whenText = whenText,
endText = row.endTime or "",
location = row.location ~= "" and row.location or (isLeave and "Relève · Permissions" or ""),
organizer = row.organizer or "",
status = row.status or "scheduled",
isLeave = isLeave
}
end
end

if filterKey ~= "events" then
for i = 1, #leaveRows do
local lv = leaveRows[i]
local status = string.lower(lv.status or "pending")

if not seenLeaves[lv.id] and (status == "approved" or status == "pending") then
local kindLabel = ParadoxMRP and ParadoxMRP.APhone
and ParadoxMRP.APhone.GetLeaveKindLabel(lv.kind) or "Permission"
items[#items + 1] = {
id = "leave_" .. tostring(lv.id or i),
title = kindLabel .. " · " .. (status == "approved" and "Active" or "Demandée"),
description = lv.reason or "",
kind = "permission",
whenText = (lv.startDate or "?") .. " → " .. (lv.endDate or "?"),
endText = "",
location = "Relève · Permissions",
organizer = lv.decidedBy ~= "" and ("Validée par " .. lv.decidedBy) or "En attente de validation",
status = status,
isLeave = true
}
end
end
end

return items
end

function APP:Open(main, mainX, mainY, landscape)
local ui = aphone.GUI.MRP
local fonts = ui.Fonts()
local bridge = ParadoxMRP and ParadoxMRP.APhone
local root, compact = ui.SetupRoot(main, mainX, mainY)

local filterKey = "all"
local selectedItem
local scheduleRows = bridge and bridge.GetCache("schedule") or {}
local leaveRows = bridge and bridge.GetCache("leaves", "mine") or {}
local reqState = {loading = true}

local content = vgui.Create("DPanel", root)
content:Dock(FILL)
content:SetPaintBackground(false)

local renderView

local function refreshData()
if not bridge then
reqState.loading = false
renderView()
return
end

local isCurrent, finish = ui.BeginRequest(reqState, content, renderView, 2, function()
scheduleRows = bridge.GetCache("schedule") or scheduleRows
leaveRows = bridge.GetCache("leaves", "mine") or leaveRows
end)

bridge.Request("schedule", function(rows)
if not isCurrent() then return end

scheduleRows = rows or {}
finish()
end)

bridge.Request("leaves", function(rows)
if not isCurrent() then return end

leaveRows = rows or {}
finish()
end, "mine")
end

local function drawDetail(container, item, showBack)
if showBack then
ui.CreateHeader(container, "Événement", item.whenText, {
compact = compact,
onBack = function()
selectedItem = nil
renderView()
end
})
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local card = vgui.Create("DPanel", scroll)
card:Dock(TOP)
card:DockMargin(0, 0, 0, math.floor(scale(10)))
card:SetTall(math.floor(scale(116)))

local badgeLabel = KIND_LABELS[item.kind] or "Agenda"
local titleFit = item.title
local whenFit = item.whenText

function card:PerformLayout(w)
local avail = w - scale(32)
titleFit = frosted.FitText(item.title, fonts.heading, avail)
whenFit = frosted.FitText(item.whenText, fonts.small, avail)
end

function card:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 14, c.card)
local accentClr = item.isLeave and c.success or c.accent
draw.RoundedBox(2, scale(6), scale(14), scale(4), h - scale(28), accentClr)
ui.DrawBadge(scale(20), scale(24), badgeLabel, fonts.small,
item.isLeave and c.successSoft or c.accentSoft, accentClr, false)
draw.SimpleText(titleFit, fonts.heading,
scale(20), scale(56), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(whenFit, fonts.small,
scale(20), scale(88), c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local meta = vgui.Create("DPanel", scroll)
meta:Dock(TOP)
meta:DockMargin(0, 0, 0, math.floor(scale(10)))
meta:SetTall(math.floor(scale(74)))

local locRaw = "Lieu : " .. (item.location ~= "" and item.location or "Base principale")
local orgRaw = "Responsable : " .. (item.organizer ~= "" and item.organizer or "Commandement")
local locFit = locRaw
local orgFit = orgRaw

function meta:PerformLayout(w)
local avail = w - scale(28)
locFit = frosted.FitText(locRaw, fonts.small, avail)
orgFit = frosted.FitText(orgRaw, fonts.small, avail)
end

function meta:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 12, c.surface)
draw.SimpleText(locFit, fonts.small, scale(14), h * 0.34, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(orgFit, fonts.small, scale(14), h * 0.70, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

ui.CreateWrappedCard(scroll, item.description, {
surface = "card",
radius = 12,
minHeight = 68,
emptyText = "Aucune consigne complémentaire."
})
end

local function drawList(container, items)
if #items > 0 then
local nextUp = items[1]
local spotlight = vgui.Create("DButton", container)
spotlight:Dock(TOP)
spotlight:SetTall(math.floor(scale(compact and 64 or 76)))
spotlight:DockMargin(0, 0, 0, math.floor(scale(8)))
spotlight:SetText("")

local spotTitleFit = nextUp.title
local spotWhenFit = nextUp.whenText

function spotlight:PerformLayout(w)
local avail = w - scale(28)
spotTitleFit = frosted.FitText(nextUp.title, fonts.bold, avail)
spotWhenFit = frosted.FitText(nextUp.whenText, fonts.small, avail)
end

function spotlight:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 14, self:IsHovered() and c.highlight or c.card)
draw.RoundedBox(2, scale(5), scale(12), scale(4), h - scale(24), c.accent)
draw.SimpleText("PROCHAINE ÉCHÉANCE", fonts.small, scale(18), h * 0.24, c.accent,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(spotTitleFit, fonts.bold,
scale(18), h * 0.54, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(spotWhenFit, fonts.small,
scale(18), h * 0.80, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function spotlight:DoClick()
selectedItem = nextUp
renderView()
end
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

if reqState.loading and #items == 0 then
ui.CreateEmptyState(scroll, "Synchronisation…", "Récupération de votre agenda militaire.")
return
end

if #items == 0 then
ui.CreateEmptyState(scroll, "Aucun rendez-vous planifié",
"Convocations et permissions actives s'afficheront ici.")
return
end

for i = 1, #items do
local item = items[i]
local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 56 or 66)))
row:DockMargin(0, 0, 0, math.floor(scale(6)))
row:SetText("")

local subRaw = item.whenText .. (item.location ~= "" and (" · " .. item.location) or "")
local titleFit = item.title
local subFit = subRaw

function row:PerformLayout(w)
local avail = w - scale(28)
titleFit = frosted.FitText(item.title, fonts.bold, avail)
subFit = frosted.FitText(subRaw, fonts.small, avail)
end

function row:Paint(w, h)
local c = ui.Colors()
local isSelected = selectedItem and selectedItem.id == item.id
local bg = isSelected and c.highlight or (self:IsHovered() and c.cardHover or c.card)
frosted.Glass(0, 0, w, h, 12, bg)
local stripe = item.isLeave and c.success or (item.kind == "deadline" and c.warning or c.accent)
draw.RoundedBox(2, scale(5), scale(10), scale(3), h - scale(20), stripe)
draw.SimpleText(titleFit, fonts.bold,
scale(16), h * 0.34, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(subFit, fonts.small,
scale(16), h * 0.70, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function row:DoClick()
selectedItem = item
renderView()
end
end
end

renderView = function()
content:Clear()
local items = buildTimelineItems(scheduleRows, leaveRows, filterKey)

if not landscape and selectedItem then
drawDetail(content, selectedItem, true)
main:aphone_RemoveCursor()
return
end

local nowTs = bridge and bridge.ServerNow and bridge.ServerNow() or os.time()
ui.CreateHeader(content, "Cadence", frosted.Date(nowTs), {
compact = compact,
onRefresh = refreshData
})

ui.CreateTabs(content, {
{key = "all", label = "Tout"},
{key = "events", label = "Agenda"},
{key = "leaves", label = "Permissions"}
}, filterKey, function(nextKey)
filterKey = nextKey
selectedItem = nil
renderView()
end)

if landscape then
local leftCol = vgui.Create("DPanel", content)
leftCol:Dock(LEFT)
leftCol:SetWide(math.floor(mainX * 0.46))
leftCol:DockMargin(0, 0, math.floor(scale(14)), 0)
leftCol:SetPaintBackground(false)
drawList(leftCol, items)

local rightCol = vgui.Create("DPanel", content)
rightCol:Dock(FILL)
rightCol:SetPaintBackground(false)

if selectedItem then
drawDetail(rightCol, selectedItem, false)
elseif items[1] then
drawDetail(rightCol, items[1], false)
else
ui.CreateEmptyState(rightCol, "Détail de l'échéance", "Sélectionnez un rendez-vous à gauche.")
end
else
local listHost = vgui.Create("DPanel", content)
listHost:Dock(FILL)
listHost:SetPaintBackground(false)
drawList(listHost, items)
end

main:aphone_RemoveCursor()
end

refreshData()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY, true)
end

aphone.RegisterApp(APP)

