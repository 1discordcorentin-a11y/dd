-- oink.industries
-- lua source: @aphone/apps/clairon/cl_main.lua

local APP = {}

local iconClairon = Material("paradox_mrp/aphone/icons/clairon.png", "smooth 1")
local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted

APP.name = "Clairon"
APP.icon = iconClairon
APP.Order = 11

function APP:NotifyCount()
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetUnreadCount then
return ParadoxMRP.APhone.GetUnreadCount("bulletins")
end

return 0
end

local function urgencyStyle(urgency, colors, bridge)
local key = string.lower(tostring(urgency or "normal"))
local label = bridge and bridge.GetUrgencyLabel and bridge.GetUrgencyLabel(key) or "Normal"

if key == "urgent" then
return colors.danger, colors.dangerSoft, string.upper(label)
end

if key == "important" then
return colors.warning, colors.warningSoft, string.upper(label)
end

return colors.accent, colors.accentSoft, "NOTE"
end

function APP:Open(main, mainX, mainY, landscape)
local ui = aphone.GUI.MRP
local fonts = ui.Fonts()
local bridge = ParadoxMRP and ParadoxMRP.APhone
local snap = bridge and bridge.GetIdentitySnapshot and bridge.GetIdentitySnapshot() or {isOfficer = false}
local root, compact = ui.SetupRoot(main, mainX, mainY)

local banner = ui.CreateStatusBanner(root)
local content = vgui.Create("DPanel", root)
content:Dock(FILL)
content:SetPaintBackground(false)

local filterKey = "all"
local mode = "list"
local selectedBulletin
local bulletins = bridge and bridge.GetCache("bulletins") or {}
local reqState = {loading = true}
local draft = {title = "", body = "", urgency = "normal"}

local renderView

local function filteredBulletins()
local out = {}

for i = 1, #bulletins do
local row = bulletins[i]
local urg = string.lower(row.urgency or "normal")

if filterKey == "all" or urg == filterKey then
out[#out + 1] = row
end
end

return out
end

local function refreshData()
if bridge and bridge.GetIdentitySnapshot then
snap = bridge.GetIdentitySnapshot()
end

if not bridge then
reqState.loading = false
renderView()
return
end

local isCurrent, finish = ui.BeginRequest(reqState, content, renderView, 1, function()
bulletins = bridge.GetCache("bulletins") or bulletins
end)

bridge.Request("bulletins", function(rows)
if not isCurrent() then return end

bulletins = rows or {}
bridge.MarkBulletinsSeen()
finish()
end)
end

local badgeHookName = "APhone_ClaironBadges_" .. tostring(content)

hook.Add("ParadoxMRP:APhoneBadgesUpdated", badgeHookName, function()
if not IsValid(content) then
hook.Remove("ParadoxMRP:APhoneBadgesUpdated", badgeHookName)
return
end

if not bridge or not bridge.GetIdentitySnapshot then return end

local nextSnap = bridge.GetIdentitySnapshot()

if nextSnap.isOfficer ~= snap.isOfficer then
snap = nextSnap
renderView()
end
end)

function content:OnRemove()
hook.Remove("ParadoxMRP:APhoneBadgesUpdated", badgeHookName)
end

local function drawComposer(container, showBack)
if showBack then
ui.CreateHeader(container, "Nouvelle note", "Diffusion faction", {
compact = compact,
onBack = function()
mode = "list"
renderView()
end
})
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local titleField = ui.CreateInputField(scroll, {
label = "Titre de la convocation / note",
placeholder = "Ex. Rassemblement d'unité à 20h00",
value = draft.title,
maxLength = 96,
onChange = function(val)
draft.title = val
end
})

local urgLbl = vgui.Create("DLabel", scroll)
urgLbl:Dock(TOP)
urgLbl:SetTall(math.floor(scale(18)))
urgLbl:DockMargin(math.floor(scale(2)), 0, 0, math.floor(scale(4)))
urgLbl:SetFont(fonts.small)
urgLbl:SetTextColor(ui.Colors().muted)
urgLbl:SetText("Niveau de priorité")

ui.CreateTabs(scroll, {
{key = "normal", label = "Normal"},
{key = "important", label = "Important"},
{key = "urgent", label = "Urgent"}
}, draft.urgency, function(nextUrg)
draft.urgency = nextUrg
end)

local bodyField = ui.CreateInputField(scroll, {
label = "Contenu de la note de service",
placeholder = "Ordres, lieu, tenue exigée, horaire…",
value = draft.body,
multiline = true,
maxLength = 1024,
onChange = function(val)
draft.body = val
end
})

local publishBtn
publishBtn = ui.CreateActionButton(scroll, "Diffuser sur Clairon", "primary", function()
if not bridge then
banner:Show("Bridge Clairon indisponible.", "error")
return
end

local title = string.Trim(titleField:GetValue())
local bodyText = string.Trim(bodyField:GetValue())

if title == "" or bodyText == "" then
banner:Show("Titre et contenu requis.", "warning")
return
end

publishBtn:SetEnabled(false)
bridge.PostBulletin(title, bodyText, draft.urgency, function(ok, msg)
if IsValid(publishBtn) then publishBtn:SetEnabled(true) end

if ok then
draft.title = ""
draft.body = ""
draft.urgency = "normal"
banner:Show("Note diffusée à l'unité.", "success")
mode = "list"
refreshData()
else
banner:Show(isstring(msg) and msg or "Échec de la diffusion.", "error")
end
end)
end)
publishBtn:Dock(TOP)
publishBtn:SetTall(math.floor(scale(42)))
publishBtn:DockMargin(0, math.floor(scale(4)), 0, math.floor(scale(10)))
end

local function drawDetail(container, item, showBack)
if showBack then
ui.CreateHeader(container, "Note de service", ui.FormatTimestamp(item.createdAt), {
compact = compact,
onBack = function()
selectedBulletin = nil
mode = "list"
renderView()
end
})
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

local head = vgui.Create("DPanel", scroll)
head:Dock(TOP)
head:DockMargin(0, 0, 0, math.floor(scale(8)))
head:SetTall(math.floor(scale(102)))

local authorLine = string.Trim((item.authorRank or "") .. " " .. (item.authorName or "Commandement"))
local timeLabel = ui.FormatTimestamp(item.createdAt)
local byLine = "Par " .. authorLine
local titleFit = item.title
local byFit = byLine

function head:PerformLayout(w)
local avail = w - scale(30)
titleFit = frosted.FitText(item.title, fonts.heading, avail)
byFit = frosted.FitText(byLine, fonts.small, avail)
end

function head:Paint(w, h)
local c = ui.Colors()
local fg, bg, tag = urgencyStyle(item.urgency, c, bridge)
frosted.Glass(0, 0, w, h, 14, c.card)
draw.RoundedBox(2, scale(6), scale(14), scale(4), h - scale(28), fg)
ui.DrawBadge(scale(18), scale(22), tag, fonts.small, bg, fg, false)
draw.SimpleText(timeLabel, fonts.small,
w - scale(12), scale(22), c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(titleFit, fonts.heading,
scale(18), scale(54), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(byFit, fonts.small,
scale(18), scale(82), c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

ui.CreateWrappedCard(scroll, item.body, {
minHeight = 84,
emptyText = "(Contenu vide)"
})
end

local function drawList(container, items)
local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

if reqState.loading and #items == 0 then
ui.CreateEmptyState(scroll, "Chargement…", "Récupération des notes de service.")
return
end

if #items == 0 then
ui.CreateEmptyState(scroll, "Aucune convocation", "Les ordres et notes de service apparaîtront ici.")
return
end

for i = 1, #items do
local item = items[i]
local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 64 or 76)))
row:DockMargin(0, 0, 0, math.floor(scale(6)))
row:SetText("")

local authorLine = string.Trim((item.authorRank or "") .. " " .. (item.authorName or "Commandement"))
local timeLabel = ui.FormatTimestamp(item.createdAt)
local previewRaw = authorLine .. " · " .. item.body
local titleFit = item.title
local previewFit = previewRaw

function row:PerformLayout(w)
local avail = w - scale(26)
titleFit = frosted.FitText(item.title, fonts.bold, avail)
previewFit = frosted.FitText(previewRaw, fonts.small, avail)
end

function row:Paint(w, h)
local c = ui.Colors()
local fg, bg, tag = urgencyStyle(item.urgency, c, bridge)
local isSelected = selectedBulletin and selectedBulletin.id == item.id
local cardBg = isSelected and c.highlight or (self:IsHovered() and c.cardHover or c.card)
frosted.Glass(0, 0, w, h, 12, cardBg)
draw.RoundedBox(2, scale(5), scale(10), scale(3), h - scale(20), fg)

ui.DrawBadge(scale(14), h * 0.25, tag, fonts.small, bg, fg, false)
draw.SimpleText(timeLabel, fonts.small,
w - scale(10), h * 0.25, c.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(titleFit, fonts.bold,
scale(14), h * 0.56, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(previewFit, fonts.small,
scale(14), h * 0.82, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function row:DoClick()
selectedBulletin = item
mode = "read"
renderView()
end
end
end

renderView = function()
content:Clear()
local items = filteredBulletins()

if not landscape and mode == "compose" then
drawComposer(content, true)
main:aphone_RemoveCursor()
return
end

if not landscape and mode == "read" and selectedBulletin then
drawDetail(content, selectedBulletin, true)
main:aphone_RemoveCursor()
return
end

ui.CreateHeader(content, "Clairon", "Convocations & notes", {
compact = compact,
onRefresh = refreshData,
actionLabel = snap.isOfficer and "Publier" or nil,
onAction = snap.isOfficer and function()
mode = "compose"
renderView()
end or nil
})

ui.CreateTabs(content, {
{key = "all", label = "Toutes"},
{key = "urgent", label = "Urgentes"},
{key = "important", label = "Importantes"}
}, filterKey, function(nextKey)
filterKey = nextKey
selectedBulletin = nil
mode = "list"
renderView()
end)

if landscape then
local leftCol = vgui.Create("DPanel", content)
leftCol:Dock(LEFT)
leftCol:SetWide(math.floor(mainX * 0.45))
leftCol:DockMargin(0, 0, math.floor(scale(14)), 0)
leftCol:SetPaintBackground(false)
drawList(leftCol, items)

local rightCol = vgui.Create("DPanel", content)
rightCol:Dock(FILL)
rightCol:SetPaintBackground(false)

if mode == "compose" and snap.isOfficer then
drawComposer(rightCol, false)
elseif selectedBulletin then
drawDetail(rightCol, selectedBulletin, false)
elseif items[1] then
drawDetail(rightCol, items[1], false)
else
ui.CreateEmptyState(rightCol, "Notes de service", "Sélectionnez une note à gauche.")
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

