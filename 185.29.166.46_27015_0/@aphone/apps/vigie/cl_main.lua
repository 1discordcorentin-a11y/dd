-- oink.industries
-- lua source: @aphone/apps/vigie/cl_main.lua

local APP = {}

local iconVigie = Material("paradox_mrp/aphone/icons/vigie.png", "smooth 1")
local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted

APP.name = "Vigie"
APP.icon = iconVigie
APP.Order = 8

function APP:NotifyCount()
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetUnreadCount then
return ParadoxMRP.APhone.GetUnreadCount("alerts")
end

return 0
end

local function severityTone(severity, colors)
local s = string.lower(tostring(severity or "info"))

if s == "urgent" or s == "critical" or s == "danger" then
return colors.danger, colors.dangerSoft, "URGENT"
end

if s == "warning" or s == "important" then
return colors.warning, colors.warningSoft, "ATTENTION"
end

return colors.accent, colors.accentSoft, "INFO"
end

function APP:Open(main, mainX, mainY, landscape)
local ui = aphone.GUI.MRP
local fonts = ui.Fonts()
local bridge = ParadoxMRP and ParadoxMRP.APhone
local root, compact = ui.SetupRoot(main, mainX, mainY)

local filterKey = "all"
local selectedAlert
local alerts = bridge and bridge.GetCache("alerts") or {}
local reqState = {loading = true}

local content = vgui.Create("DPanel", root)
content:Dock(FILL)
content:SetPaintBackground(false)

local renderView

local function filterAlerts()
local out = {}

for i = 1, #alerts do
local row = alerts[i]
local sev = string.lower(row.severity or "normal")
local isUrgent = sev == "urgent" or sev == "critical"
or sev == "danger" or sev == "warning" or sev == "important"
local keep = filterKey == "all"
or (filterKey == "urgent" and isUrgent)
or (filterKey == "admin" and not isUrgent)

if keep then
out[#out + 1] = row
end
end

return out
end

local function refreshData()
if not bridge then
reqState.loading = false
renderView()
return
end

local isCurrent, finish = ui.BeginRequest(reqState, content, renderView, 1, function()
alerts = bridge.GetCache("alerts") or alerts
end)

bridge.Request("alerts", function(rows)
if not isCurrent() then return end

alerts = rows or {}
bridge.MarkAlertsSeen()
finish()
end)
end

local function drawDetail(container, item, showBack)
if showBack then
ui.CreateHeader(container, "Alerte", ui.FormatTimestamp(item.createdAt), {
compact = compact,
onBack = function()
selectedAlert = nil
renderView()
end
})
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local head = vgui.Create("DPanel", scroll)
head:Dock(TOP)
head:DockMargin(0, 0, 0, math.floor(scale(10)))
head:SetTall(math.floor(scale(98)))

local catLabel = item.category ~= "" and item.category or "Administration"
local titleFit = item.title

function head:PerformLayout(w)
titleFit = frosted.FitText(item.title, fonts.heading, w - scale(32))
end

function head:Paint(w, h)
local c = ui.Colors()
local toneFg, toneBg, badgeLbl = severityTone(item.severity, c)
frosted.Glass(0, 0, w, h, 14, c.card)
draw.RoundedBox(2, scale(6), scale(14), scale(4), h - scale(28), toneFg)
ui.DrawBadge(scale(20), scale(24), badgeLbl, fonts.small, toneBg, toneFg, false)
draw.SimpleText(catLabel, fonts.small,
w - scale(14), scale(24), c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(titleFit, fonts.heading,
scale(20), scale(62), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

ui.CreateWrappedCard(scroll, item.body, {
minHeight = 74,
emptyText = "Aucun détail additionnel."
})
end

local function drawList(container, items)
local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

if reqState.loading and #items == 0 then
ui.CreateEmptyState(scroll, "Veille active…", "Chargement des alertes de la faction.")
return
end

if #items == 0 then
ui.CreateEmptyState(scroll, "Aucune alerte", "Votre flux de veille militaire est à jour.")
return
end

for i = 1, #items do
local item = items[i]
local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 60 or 72)))
row:DockMargin(0, 0, 0, math.floor(scale(6)))
row:SetText("")

local timeLabel = ui.FormatTimestamp(item.createdAt)
local previewRaw = item.body ~= "" and item.body or item.category
local titleFit = item.title
local previewFit = previewRaw

function row:PerformLayout(w)
titleFit = frosted.FitText(item.title, fonts.bold, w - scale(84))
previewFit = frosted.FitText(previewRaw, fonts.small, w - scale(30))
end

function row:Paint(w, h)
local c = ui.Colors()
local toneFg, _, _ = severityTone(item.severity, c)
local isSelected = selectedAlert ~= nil
and selectedAlert.category == item.category and selectedAlert.id == item.id
local bg = isSelected and c.highlight or (self:IsHovered() and c.cardHover or c.card)
frosted.Glass(0, 0, w, h, 12, bg)
draw.RoundedBox(2, scale(5), scale(10), scale(3), h - scale(20), toneFg)

draw.SimpleText(titleFit, fonts.bold,
scale(16), h * 0.28, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(timeLabel, fonts.small,
w - scale(12), h * 0.28, c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(previewFit, fonts.small,
scale(16), h * 0.70, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function row:DoClick()
selectedAlert = item
renderView()
end
end
end

renderView = function()
content:Clear()
local items = filterAlerts()

if not landscape and selectedAlert then
drawDetail(content, selectedAlert, true)
main:aphone_RemoveCursor()
return
end

ui.CreateHeader(content, "Vigie", #alerts .. " notification(s)", {
compact = compact,
onRefresh = refreshData
})

ui.CreateTabs(content, {
{key = "all", label = "Toutes"},
{key = "urgent", label = "Urgentes"},
{key = "admin", label = "Admin"}
}, filterKey, function(nextKey)
filterKey = nextKey
selectedAlert = nil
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

if selectedAlert then
drawDetail(rightCol, selectedAlert, false)
elseif items[1] then
drawDetail(rightCol, items[1], false)
else
ui.CreateEmptyState(rightCol, "Centre d'alertes", "Sélectionnez une alerte à gauche.")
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

