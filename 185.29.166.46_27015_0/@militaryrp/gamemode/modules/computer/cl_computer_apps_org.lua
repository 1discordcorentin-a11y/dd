-- oink.industries
-- lua source: @militaryrp/gamemode/modules/computer/cl_computer_apps_org.lua


local Computer = ParadoxMRP.Computer
local Org = Computer.Org
local Apps = Computer.ClientApps
local Request = Computer.Request
local Action = Computer.Action
local Op = Org.Op
local UI = Paradox.UI
local R = UI.Renderer

local COL_ONLINE = Color(87, 220, 171)
local COL_VEIL = Color(6, 9, 13, 190)

local ui = {
charID = nil,
mode = "view",
viewFaction = nil,
selected = nil,
pick = nil,
search = "",
form = {},
zoneForm = nil,
confirm = nil,
pendingRebuild = false,
nextRefresh = 0,
}

local rootPanel

local function upper(text)
local mrpUI = ParadoxMRP.UI

if mrpUI and isfunction(mrpUI.Upper) then
return mrpUI.Upper(text)
end

return string.upper(tostring(text or ""))
end

local function fitUncached(text, font, maxW)
surface.SetFont(font)

if maxW <= 0 or surface.GetTextSize(text) <= maxW then
return text
end

while text ~= "" and surface.GetTextSize(text .. "…") > maxW do
local last = utf8.offset(text, -1)
text = string.sub(text, 1, (last or (#text + 1)) - 1)
end

return text .. "…"
end


local FIT_CACHE_MAX = 512
local fitCache, fitCount = {}, 0

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:ComputerOrgFit", function()
fitCache, fitCount = {}, 0
end)

local function fit(text, font, maxW)
text = tostring(text or "")

if maxW ~= maxW then
return fitUncached(text, font, maxW)
end

local byWidth = fitCache[font] and fitCache[font][maxW]
local out = byWidth and byWidth[text]

if out then
return out
end

out = fitUncached(text, font, maxW)

if fitCount >= FIT_CACHE_MAX then
fitCache, fitCount = {}, 0
end

local byFont = fitCache[font] or {}
fitCache[font] = byFont
byWidth = byFont[maxW] or {}
byFont[maxW] = byWidth
byWidth[text] = out
fitCount = fitCount + 1

return out
end

local function displayName(m)
if m.vacant then
return "Poste vacant"
end

local first = tostring(m.firstName or "")
local last = upper(m.lastName or "")

return string.Trim(first .. " " .. last)
end

local function factionLabel(factionID)
local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)

return faction and (faction.country or faction.name) or tostring(factionID or "")
end

local function regimentShort(regID)
local unit = ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[regID]

return unit and unit.short or ""
end

local function brevetLabel(factionID, key)
local brevet = Org.GetBrevet(factionID, key)

return brevet and brevet.label or tostring(key or "")
end

local function sortByOrder(a, b)
if a.order ~= b.order then
return a.order < b.order
end

return a.id < b.id
end


local function index(data)
local out = {staff = {}, zone = {}, trainers = {}, zoneByID = {}, members = {}, memberByID = {}}

for _, z in ipairs(data.zones or {}) do
local zone = table.Copy(z)
zone.members = {}
out.zoneByID[zone.id] = zone
local list = out[zone.kind] or out.zone
list[#list + 1] = zone
end

for _, m in ipairs(data.members or {}) do
local zone = out.zoneByID[m.zoneID]

if zone then
zone.members[#zone.members + 1] = m
out.memberByID[m.id] = m
out.members[#out.members + 1] = m
end
end

for _, key in ipairs({"staff", "zone", "trainers"}) do
table.sort(out[key], sortByOrder)

for _, zone in ipairs(out[key]) do
table.sort(zone.members, sortByOrder)
end
end

return out
end

local function sendEdit(op, writeFn)
local factionID = ui.viewFaction

if not isstring(factionID) or factionID == "" then
return false
end


local focus = vgui.GetKeyboardFocus()

if IsValid(focus) and IsValid(rootPanel) and focus:HasParent(rootPanel) then
focus:KillFocus()
end

local sent = Computer.SendAction(Action.ORG_EDIT, function()
net.WriteUInt(op, 4)
net.WriteString(factionID)
writeFn()
end)

if not sent then
Computer.ShowToast(false, "Patientez un instant avant la prochaine modification.")
end

return sent
end

local function writeKind(kind)
net.WriteUInt(Org.Kind[kind] or Org.Kind.zone, 2)
end

local function requestOrg(factionID)
local session = Computer.ClientState.session
local own = session and session.faction

Computer.RequestData(Request.ORGCHART, factionID ~= own and factionID or nil)
end

Computer.SetFeedbackHandler(Action.ORG_EDIT, function(ok)
if not ok then
return
end

ui.zoneForm = nil
ui.form.addFunc = nil
ui.form.zoneName = nil
ui.form.zoneKind = nil
ui.form.zoneRegiment = nil
ui.pick = nil
ui.search = ""
end)

Computer.SetPreserveRebuildCheck("organigramme", function()
local focus = vgui.GetKeyboardFocus()
local busyInput = IsValid(rootPanel) and IsValid(focus) and focus:HasParent(rootPanel)

if busyInput or IsValid(ui.confirm) then
ui.pendingRebuild = true

return true
end

return false
end)

local function confirmBox(parent, UIKit, text, onYes)
local S = UIKit.S
local veil = vgui.Create("DPanel", parent)
veil:SetZPos(32000)
veil:SetPos(0, 0)
veil:SetSize(parent:GetWide(), parent:GetTall())
ui.confirm = veil

veil.Think = function(self)
local w, h = parent:GetSize()

if self:GetWide() ~= w or self:GetTall() ~= h then
self:SetSize(w, h)
end
end

veil.Paint = function(_, w, h)
local P = UIKit.Palette()
local bw, bh = math.min(S(520), w - S(40)), S(170)
local bx, by = (w - bw) * 0.5, (h - bh) * 0.5
R.Rect(0, 0, w, h, 0, COL_VEIL)
R.Rect(bx, by, bw, bh, 4, P.window)
R.Outline(bx, by, bw, bh, 4, P.danger, 1)
end


local message = vgui.Create("DLabel", veil)
message:SetFont(UI.GetFont("body14"))
message:SetTextColor(UIKit.Palette().text)
message:SetWrap(true)
message:SetContentAlignment(7)
message:SetText(text)

veil.PerformLayout = function(self, w, h)
local bw, bh = math.min(S(520), w - S(40)), S(170)
local bx, by = (w - bw) * 0.5, (h - bh) * 0.5
message:SetPos(bx + S(20), by + S(18))
message:SetSize(bw - S(40), bh - S(80))

if IsValid(self.mrpYes) then
self.mrpYes:SetPos(bx + bw - self.mrpYes:GetWide() - S(20), by + bh - self.mrpYes:GetTall() - S(16))
self.mrpNo:SetPos(self.mrpYes:GetX() - self.mrpNo:GetWide() - S(10), self.mrpYes:GetY())
end
end

local function close()
if IsValid(veil) then
veil:Remove()
end

ui.confirm = nil
end

veil.mrpYes = UIKit.Button(veil, "Confirmer", "danger", function()
close()
onYes()
end)
veil.mrpNo = UIKit.Button(veil, "Annuler", "ghost", close)
veil:InvalidateLayout(true)
end


local function createCard(canvas, m, zone, factionID, UIKit, onClick)
local S = UIKit.S
local card = vgui.Create("DButton", canvas)
card:SetText("")
card:SetCursor("hand")
card.mrpMember = m
card.mrpTrainer = zone.kind == "trainers"
card.mrpStaff = zone.kind == "staff"

local fontFunc = UI.GetFont("meta12")
local fontName = UI.GetFont("label14")
local fontRank = UI.GetFont("meta12")

card.PerformLayout = function(self, w)
local textX = S(58)
local maxW = w - textX - S(18)
local line2 = displayName(m)

if self.mrpTrainer and not m.vacant and m.rankName ~= "" then
line2 = m.rankName .. " " .. line2
end

local line3

if m.vacant then
line3 = "À pourvoir"
elseif self.mrpTrainer then
local reg = regimentShort(m.attachRegiment)
line3 = reg ~= "" and ("Rattaché au " .. reg) or brevetLabel(factionID, m.brevet)
else
line3 = m.rankName ~= "" and m.rankName or m.rankShort
end

self.mrpLines = {
fit(upper(m.func), fontFunc, maxW),
fit(line2, fontName, maxW),
fit(line3 or "", fontRank, maxW),
}
end

card.Paint = function(self, w, h)
local P = UIKit.Palette()
local selected = ui.selected == m.id
local hovered = self:IsHovered()

R.Rect(0, 0, w, h, 4, hovered and P.hover or P.surface)
R.Outline(0, 0, w, h, 4, selected and P.accent or P.border, selected and 2 or 1)

if self.mrpStaff then
surface.SetDrawColor(P.accent)
surface.DrawRect(0, S(6), S(3), h - S(12))
end

local icon = S(38)
local ix, iy = S(10), math.floor((h - icon) * 0.5)

if m.vacant then
R.Outline(ix, iy, icon, icon, 4, P.subtle, 1)
UI.Icon("user", ix + S(9), iy + S(9), icon - S(18), P.subtle)
elseif self.mrpTrainer then
UIKit.DrawCrest(m.attachRegiment ~= "" and m.attachRegiment or m.regimentID, ix, iy, icon)
else
local Ranks = ParadoxMRP.Ranks
local drawn = Ranks and Ranks.DrawInsignia
and Ranks.DrawInsignia(m.rankGroup, m.rankIndex, m.regimentID, ix, iy, icon)

if not drawn then
UI.Icon("star", ix + S(7), iy + S(7), icon - S(14), P.accent)
end
end

local lines = self.mrpLines

if lines then
draw.SimpleText(lines[1], fontFunc, S(58), S(9), P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(lines[2], fontName, S(58), h * 0.5, m.vacant and P.muted or P.text,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(lines[3], fontRank, S(58), h - S(9), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

if m.online then
local d = S(8)
R.Rect(w - d - S(8), S(8), d, d, d * 0.5, COL_ONLINE)
end
end

card.DoClick = function()
onClick(m)
end

return card
end


local function placeCards(ctx, list, top)
local perRow = math.max(1, math.floor((ctx.w + ctx.gap) / (ctx.cardW + ctx.gap)))

for first = 1, #list, perRow do
local last = math.min(#list, first + perRow - 1)
local rowW = (last - first + 1) * (ctx.cardW + ctx.gap) - ctx.gap
local x = math.floor((ctx.w - rowW) * 0.5)

for i = first, last do
ctx.cards[list[i].id]:SetPos(x, top)
ctx.cards[list[i].id]:SetSize(ctx.cardW, ctx.cardH)
x = x + ctx.cardW + ctx.gap
end

top = top + ctx.cardH + ctx.gap
end

return top - ctx.gap
end

local function addLabel(ctx, text, x, y, font, subtle)
ctx.labels[#ctx.labels + 1] = {text, x, y, font, TEXT_ALIGN_CENTER, subtle}
end

local function layoutStaff(ctx)
local S = ctx.S

for _, zone in ipairs(ctx.idx.staff) do
addLabel(ctx, upper(zone.name), ctx.trunkX, ctx.y, ctx.fonts.section)
ctx.y = ctx.y + S(22)

if #zone.members == 0 then
addLabel(ctx, "Aucun poste renseigné", ctx.trunkX, ctx.y + S(6), ctx.fonts.empty, true)
ctx.y = ctx.y + S(28)
else
ctx.y = placeCards(ctx, zone.members, ctx.y) + S(6)
end

ctx.staffBottom = ctx.y
ctx.y = ctx.y + S(18)
end
end


local function layoutZoneColumn(ctx, zone, x, boxTop)
local S = ctx.S
local colW = ctx.cardW + ctx.pad * 2
local cy = boxTop + S(46)

for _, m in ipairs(zone.members) do
ctx.cards[m.id]:SetPos(x + ctx.pad, cy)
ctx.cards[m.id]:SetSize(ctx.cardW, ctx.cardH)
cy = cy + ctx.cardH + S(8)
end

if #zone.members == 0 then
addLabel(ctx, "Aucun poste renseigné", x + colW * 0.5, cy + S(10), ctx.fonts.empty, true)
cy = cy + S(34)
end

local boxH = cy - boxTop + S(2)
ctx.boxes[#ctx.boxes + 1] = {x, boxTop, colW, boxH, zone}

return boxH
end

local function layoutZoneRow(ctx, first, last)
local S = ctx.S
local colW = ctx.cardW + ctx.pad * 2
local rowW = (last - first + 1) * (colW + ctx.gap) - ctx.gap
local x = math.floor((ctx.w - rowW) * 0.5)
local busY = ctx.y
local boxTop = busY + S(16)
local rowH = 0
local centers = {}

for i = first, last do
rowH = math.max(rowH, layoutZoneColumn(ctx, ctx.idx.zone[i], x, boxTop))
centers[#centers + 1] = x + math.floor(colW * 0.5)
x = x + colW + ctx.gap
end


if ctx.staffBottom then
local left = math.min(centers[1], ctx.trunkX)
local right = math.max(centers[#centers], ctx.trunkX)
ctx.lines[#ctx.lines + 1] = {left, busY, right - left + 1, 2}
ctx.lines[#ctx.lines + 1] = {ctx.trunkX - 1, ctx.staffBottom, 2, busY - ctx.staffBottom + 1}

for _, cx in ipairs(centers) do
ctx.lines[#ctx.lines + 1] = {cx - 1, busY, 2, boxTop - busY}
end

ctx.staffBottom = busY
end

ctx.y = boxTop + rowH + S(22)
end

local function groupByBrevet(zone, factionID)
local groups, order = {}, {}

for _, m in ipairs(zone.members) do
if not groups[m.brevet] then
groups[m.brevet] = {}
order[#order + 1] = m.brevet
end

table.insert(groups[m.brevet], m)
end

local rank = {}

for i, b in ipairs(Org.GetBrevets(factionID)) do
rank[b.key] = i
end

table.sort(order, function(a, b)
return (rank[a] or 999) < (rank[b] or 999)
end)

return groups, order
end

local function layoutTrainers(ctx, zone)
local S = ctx.S
ctx.separators[#ctx.separators + 1] = ctx.y
addLabel(ctx, upper(zone.name), ctx.trunkX, ctx.y + S(10), ctx.fonts.section)
ctx.y = ctx.y + S(36)

local groups, order = groupByBrevet(zone, ctx.factionID)

if #order == 0 then
addLabel(ctx, "Aucun formateur renseigné", ctx.trunkX, ctx.y, ctx.fonts.empty, true)
ctx.y = ctx.y + S(30)
end

for _, key in ipairs(order) do
addLabel(ctx, brevetLabel(ctx.factionID, key), ctx.trunkX, ctx.y, ctx.fonts.zone)
ctx.y = placeCards(ctx, groups[key], ctx.y + S(24)) + S(20)
end
end


local function buildChart(parent, data, idx, UIKit, onSelect)
local S = UIKit.S
local scroll = UIKit.Scroll(parent)
local canvas = vgui.Create("DPanel", scroll)
canvas:Dock(TOP)
canvas:SetPaintBackground(false)
canvas.paradoxSurface = "none"

local fontZone = UI.GetFont("label14")
local fontSection = UI.GetFont("meta")
local fontEmpty = UI.GetFont("meta12")
local factionID = data.faction
local cards = {}

for _, list in ipairs({idx.staff, idx.zone, idx.trainers}) do
for _, zone in ipairs(list) do
for _, m in ipairs(zone.members) do
cards[m.id] = createCard(canvas, m, zone, factionID, UIKit, onSelect)
end
end
end

local layout = {}

canvas.PerformLayout = function(self, w)
if w <= 0 then
return
end

local ctx = {
w = w, S = S, cards = cards, idx = idx, factionID = factionID,
cardW = S(236), cardH = S(66), gap = S(12), pad = S(8), y = S(8),
trunkX = math.floor(w * 0.5), lines = {}, labels = {}, boxes = {}, separators = {},
fonts = {zone = fontZone, section = fontSection, empty = fontEmpty},
}

layoutStaff(ctx)

local perRow = math.max(1, math.floor((w + ctx.gap) / (ctx.cardW + ctx.pad * 2 + ctx.gap)))

for first = 1, #idx.zone, perRow do
layoutZoneRow(ctx, first, math.min(#idx.zone, first + perRow - 1))
end

for _, zone in ipairs(idx.trainers) do
layoutTrainers(ctx, zone)
end

layout = ctx
local height = math.max(S(120), ctx.y + S(8))

if self:GetTall() ~= height then
self:SetTall(height)
scroll:InvalidateLayout()
end
end


canvas.Paint = function(_, w)
local P = UIKit.Palette()

for _, sep in ipairs(layout.separators or {}) do
surface.SetDrawColor(P.border)
surface.DrawRect(S(24), sep, w - S(48), 1)
end

for _, l in ipairs(layout.lines or {}) do
surface.SetDrawColor(P.accentLine)
surface.DrawRect(l[1], l[2], l[3], l[4])
end

for _, b in ipairs(layout.boxes or {}) do
local x, y, bw, bh, zone = b[1], b[2], b[3], b[4], b[5]
R.Rect(x, y, bw, bh, 4, P.surfaceAlt)
R.Outline(x, y, bw, bh, 4, P.border, 1)
surface.SetDrawColor(P.accent)
surface.DrawRect(x + 1, y, bw - 2, S(2))

if zone.regiment ~= "" then
UIKit.DrawCrest(zone.regiment, x + S(10), y + S(8), S(30))
end

local tx = zone.regiment ~= "" and S(48) or S(12)
draw.SimpleText(fit(upper(zone.name), fontZone, bw - tx - S(40)), fontZone, x + tx, y + S(23), P.text,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(tostring(#zone.members), fontEmpty, x + bw - S(12), y + S(23), P.muted,
TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

for _, lb in ipairs(layout.labels or {}) do
draw.SimpleText(lb[1], lb[4], lb[2], lb[3], lb[6] and P.subtle or P.muted, lb[5], TEXT_ALIGN_TOP)
end
end

return scroll
end

local function infoRow(parent, UIKit, label, value, onCopy)
local S = UIKit.S
local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:SetTall(S(46))
row:DockMargin(0, 0, 0, S(2))

local fontLabel = UI.GetFont("meta12")
local fontValue = UI.GetFont("body14")
local text = tostring(value or "")

row.Paint = function(_, w, h)
local P = UIKit.Palette()
surface.SetDrawColor(P.borderSoft)
surface.DrawRect(0, h - 1, w, 1)
draw.SimpleText(upper(label), fontLabel, 0, S(6), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
local maxW = w - (onCopy and S(84) or 0)
draw.SimpleText(fit(text ~= "" and text or "—", fontValue, maxW), fontValue, 0, h - S(8), P.text,
TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

if onCopy and text ~= "" then
local btn = UIKit.Button(row, "Copier", "ghost", onCopy, S(76))
btn:Dock(RIGHT)
btn:DockMargin(0, S(6), 0, S(6))
end

return row
end


local function buildFiche(side, data, idx, UIKit)
local S = UIKit.S
local m = ui.selected and idx.memberByID[ui.selected]
local scroll = UIKit.Scroll(side)

if not m then
UIKit.Empty(scroll, "Cliquez sur un nom pour afficher sa fiche.")

return
end

local zone = idx.zoneByID[m.zoneID]
local head = vgui.Create("DPanel", scroll)
head:Dock(TOP)
head:SetTall(S(108))
head:DockMargin(0, 0, 0, S(10))

local fontName = UI.GetFont("heading")
local fontFunc = UI.GetFont("meta12")
local fontRank = UI.GetFont("body14")

head.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.surface)
R.Outline(0, 0, w, h, 4, P.border, 1)
local icon = S(64)
local drawn = false

if not m.vacant then
if zone and zone.kind == "trainers" and m.attachRegiment ~= "" then
UIKit.DrawCrest(m.attachRegiment, S(14), (h - icon) * 0.5, icon)
drawn = true
else
local Ranks = ParadoxMRP.Ranks
drawn = Ranks and Ranks.DrawInsignia
and Ranks.DrawInsignia(m.rankGroup, m.rankIndex, m.regimentID, S(14), (h - icon) * 0.5, icon)
end
end

if not drawn then
UI.Icon("user", S(26), (h - S(40)) * 0.5, S(40), P.muted)
end

local tx = S(92)
local maxW = w - tx - S(12)
draw.SimpleText(fit(upper(m.func), fontFunc, maxW), fontFunc, tx, S(22), P.accent, TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER)
draw.SimpleText(fit(displayName(m), fontName, maxW), fontName, tx, h * 0.5, m.vacant and P.muted or P.text,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(fit(m.vacant and "À pourvoir" or m.rankName, fontRank, maxW), fontRank, tx, h - S(22),
P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

if m.vacant then
UIKit.WrappedText(scroll, "Le personnage qui occupait ce poste a été supprimé. Un administrateur peut y "
.. "affecter une autre personne depuis l'onglet Édition.", "body14", UIKit.Palette().muted)

return
end

infoRow(scroll, UIKit, "Grade", m.rankName ~= "" and m.rankName or m.rankShort)
infoRow(scroll, UIKit, "Nom", upper(m.lastName))
infoRow(scroll, UIKit, "Prénom", m.firstName)
infoRow(scroll, UIKit, "Matricule", m.matricule, function()
SetClipboardText(m.matricule)
Computer.ShowToast(true, "Matricule copié.")
end)
infoRow(scroll, UIKit, "Courrier militaire (Estafette)", m.email ~= "" and m.email
or "Attribuée à la première connexion du personnage", m.email ~= "" and function()
SetClipboardText(m.email)
Computer.ShowToast(true, "Adresse copiée.")
end or nil)
infoRow(scroll, UIKit, "Régiment", m.regimentName ~= "" and m.regimentName or "Non affecté")
infoRow(scroll, UIKit, "Fonction", m.func)
infoRow(scroll, UIKit, "Zone", zone and zone.name or "")

if zone and zone.kind == "trainers" then
infoRow(scroll, UIKit, "Brevet enseigné", brevetLabel(data.faction, m.brevet))
infoRow(scroll, UIKit, "Régiment de rattachement", regimentShort(m.attachRegiment))
end

infoRow(scroll, UIKit, "Statut", m.online and "En service" or "Hors ligne")

if Computer.CanAccessApp(Computer.ClientState.session.roles, "estafette") and m.email ~= "" then
local btn = UIKit.Button(scroll, "Écrire via Estafette", "secondary", function()
SetClipboardText(m.email)
Computer.ShowToast(true, "Adresse copiée : collez-la dans le destinataire.")
Computer.OpenApp("estafette")
end)
btn:Dock(TOP)
btn:DockMargin(0, S(12), 0, 0)
end
end

local function section(parent, UIKit, title)
local S = UIKit.S
local bar = vgui.Create("DPanel", parent)
bar:Dock(TOP)
bar:SetTall(S(34))
bar:DockMargin(0, S(14), 0, S(6))

local font = UI.GetFont("meta")

bar.Paint = function(_, w, h)
local P = UIKit.Palette()
draw.SimpleText(fit(upper(title), font, w), font, 0, h * 0.5, P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
surface.SetDrawColor(P.border)
surface.DrawRect(0, h - 1, w, 1)
end

return bar
end

local function label(parent, UIKit, text)
local S = UIKit.S
local lbl = vgui.Create("DLabel", parent)
lbl:Dock(TOP)
lbl:SetTall(S(22))
lbl:DockMargin(0, S(6), 0, S(2))
lbl:SetFont(UI.GetFont("meta12"))
lbl:SetTextColor(UIKit.Palette().muted)
lbl:SetText(upper(text))

return lbl
end

local function input(parent, UIKit, placeholder, key)
local wrap = UIKit.Input(parent, placeholder, ui.form[key] or "")
wrap:Dock(TOP)
wrap.Entry.OnValueChange = function(_, value)
ui.form[key] = value
end

return wrap
end


local function combo(parent, UIKit, options, key, onChange)
local selected = 1

for i, opt in ipairs(options) do
if opt.value == ui.form[key] then
selected = i
end
end

if options[selected] then
ui.form[key] = options[selected].value
end

local box = UIKit.Combo(parent, options, selected, function(value)
ui.form[key] = value

if onChange then
onChange(value)
end
end)
box:Dock(TOP)

return box
end

local function zoneOptions(idx)
local options = {}

for _, key in ipairs({"staff", "zone", "trainers"}) do
for _, zone in ipairs(idx[key]) do
options[#options + 1] = {label = zone.name .. "  ·  " .. Org.KindLabel[zone.kind], value = zone.id}
end
end

return options
end

local function regimentOptions(factionID, emptyLabel)
local options = {{label = emptyLabel, value = ""}}

for _, reg in ipairs(Org.GetRegiments(factionID)) do
options[#options + 1] = {label = reg.short .. "  ·  " .. reg.name, value = reg.id}
end

return options
end

local function brevetOptions(factionID)
local options = {}

for _, b in ipairs(Org.GetBrevets(factionID)) do
options[#options + 1] = {label = b.label, value = b.key}
end

return options
end

local function buttonRow(parent, UIKit)
local S = UIKit.S
local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:SetTall(S(38))
row:DockMargin(0, S(10), 0, 0)
row:SetPaintBackground(false)
row.paradoxSurface = "none"

return row
end

local function addButton(row, UIKit, text, style, onClick)
local btn = UIKit.Button(row, text, style, onClick)
btn:Dock(LEFT)
btn:DockMargin(0, 0, UIKit.S(8), 0)

return btn
end


local function trainerFields(parent, UIKit, idx, factionID, zoneKey, brevetKey, attachKey)
local zone = idx.zoneByID[ui.form[zoneKey]]

if not zone or zone.kind ~= "trainers" then
ui.form[brevetKey] = ""
ui.form[attachKey] = ""

return
end

label(parent, UIKit, "Brevet enseigné")
combo(parent, UIKit, brevetOptions(factionID), brevetKey)
label(parent, UIKit, "Régiment de rattachement")
combo(parent, UIKit, regimentOptions(factionID, "Aucun"), attachKey)
end

local function selectedMemberEditor(scroll, idx, factionID, UIKit)
local m = ui.selected and idx.memberByID[ui.selected]

if not m then
return
end

if ui.form.editID ~= m.id then
ui.form.editID = m.id
ui.form.editFunc = m.func
ui.form.editZone = m.zoneID
ui.form.editBrevet = m.brevet
ui.form.editAttach = m.attachRegiment
end

section(scroll, UIKit, "Poste sélectionné : " .. displayName(m))
label(scroll, UIKit, "Fonction")
input(scroll, UIKit, "Chef de régiment, adjoint chef de régiment…", "editFunc")
label(scroll, UIKit, "Zone")
combo(scroll, UIKit, zoneOptions(idx), "editZone", function()
Computer.RebuildView("organigramme")
end)
trainerFields(scroll, UIKit, idx, factionID, "editZone", "editBrevet", "editAttach")

local function sendEditMember(charID)
sendEdit(Op.MEMBER_EDIT, function()
net.WriteUInt(m.id, 32)
net.WriteUInt(tonumber(ui.form.editZone) or 0, 32)
net.WriteUInt(charID or 0, 32)
net.WriteString(ui.form.editFunc or "")
net.WriteString(ui.form.editBrevet or "")
net.WriteString(ui.form.editAttach or "")
end)
end

local row = buttonRow(scroll, UIKit)
addButton(row, UIKit, "Enregistrer", "primary", function()
sendEditMember(0)
end)
addButton(row, UIKit, "Monter", "ghost", function()
sendEdit(Op.MEMBER_MOVE, function()
net.WriteUInt(m.id, 32)
net.WriteBool(true)
end)
end)
addButton(row, UIKit, "Descendre", "ghost", function()
sendEdit(Op.MEMBER_MOVE, function()
net.WriteUInt(m.id, 32)
net.WriteBool(false)
end)
end)

local row2 = buttonRow(scroll, UIKit)

if ui.pick then
addButton(row2, UIKit, "Remplacer par " .. ui.pick.name, "secondary", function()
sendEditMember(ui.pick.charID)
end)
end

addButton(row2, UIKit, "Retirer", "danger", function()
confirmBox(rootPanel, UIKit, "Retirer « " .. m.func .. " · " .. displayName(m) .. " » de l'organigramme ?",
function()
sendEdit(Op.MEMBER_REMOVE, function()
net.WriteUInt(m.id, 32)
end)
ui.selected = nil
end)
end)
end


local function characterList(data)
if not data.charactersByObject then
local list = {}

for _, row in ipairs(data.characters or {}) do
list[#list + 1] = {
charID = tonumber(row[1]) or 0,
name = tostring(row[2] or ""),
regimentID = tostring(row[3] or ""),
matricule = tostring(row[4] or ""),
}
end

data.charactersByObject = list
end

return data.charactersByObject
end

local function findCharacters(list, needle, limit)
local found = {}

for _, c in ipairs(list) do
local match = string.find(string.lower(c.name), needle, 1, true)
or string.find(string.lower(c.matricule), needle, 1, true)
or tostring(c.charID) == needle

if match then
found[#found + 1] = c
end

if #found >= limit then
break
end
end

return found
end

local function characterRow(parent, UIKit, c, position)
local reg = regimentShort(c.regimentID)

UIKit.TableRow(parent, {
{frac = 0.5, text = c.name, bold = true},
{frac = 0.25, text = c.matricule, mono = true, muted = true},
{frac = 0.25, text = reg ~= "" and reg or "—", muted = true},
}, position % 2 == 0, ui.pick and ui.pick.charID == c.charID, function()
ui.pick = c
ui.form.addAttach = c.regimentID
Computer.RebuildView("organigramme")
end)
end

local function addPersonEditor(scroll, data, idx, factionID, UIKit)
local S = UIKit.S
section(scroll, UIKit, "Ajouter une personne")
label(scroll, UIKit, "Personnage (matricule ou nom)")

if data.charactersTruncated then
UIKit.WrappedText(scroll, "Liste limitée aux " .. #characterList(data) .. " personnages les plus récents.",
"meta12", UIKit.Palette().warning)
end

local results
local search = UIKit.SearchBox(scroll, "Ex. FR-0012 ou Perrier", ui.search, function(value)
ui.search = value

if IsValid(results) and results.Populate then
results:Populate()
end
end)
search:Dock(TOP)

results = vgui.Create("DPanel", scroll)
results:Dock(TOP)
results:DockMargin(0, S(4), 0, 0)
results:SetPaintBackground(false)
results.paradoxSurface = "none"

function results:Populate()
self:Clear()
local needle = string.lower(string.Trim(ui.search or ""))
local found = needle ~= "" and findCharacters(characterList(data), needle, 6) or {}

for i, c in ipairs(found) do
characterRow(self, UIKit, c, i)
end

if needle ~= "" and #found == 0 then
UIKit.Empty(self, "Aucun personnage de la faction ne correspond.")
end

self:SetTall(#found > 0 and #found * S(52) or (needle ~= "" and S(100) or 0))
end

results:Populate()

if ui.pick then
label(scroll, UIKit, "Personne choisie : " .. ui.pick.name .. " (" .. ui.pick.matricule .. ")")
end

label(scroll, UIKit, "Fonction")
input(scroll, UIKit, "Chef de régiment, adjoint chef de régiment, formateur TP…", "addFunc")
label(scroll, UIKit, "Zone")
combo(scroll, UIKit, zoneOptions(idx), "addZone", function()
Computer.RebuildView("organigramme")
end)
trainerFields(scroll, UIKit, idx, factionID, "addZone", "addBrevet", "addAttach")

local row = buttonRow(scroll, UIKit)
addButton(row, UIKit, "Ajouter", "primary", function()
if not ui.pick then
Computer.ShowToast(false, "Choisissez d'abord un personnage dans la liste.")

return
end

sendEdit(Op.MEMBER_ADD, function()
net.WriteUInt(tonumber(ui.form.addZone) or 0, 32)
net.WriteUInt(ui.pick.charID, 32)
net.WriteString(ui.form.addFunc or "")
net.WriteString(ui.form.addBrevet or "")
net.WriteString(ui.form.addAttach or "")
end)
end)
end

local function iconButton(parent, UIKit, iconName, danger, tooltip, onClick)
local S = UIKit.S
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetCursor("hand")
btn:SetTooltip(tooltip)
btn:Dock(RIGHT)
btn:SetWide(S(32))
btn:DockMargin(S(2), S(4), S(2), S(4))

btn.Paint = function(self, w, h)
local P = UIKit.Palette()
local hovered = self:IsHovered()

if hovered then
R.Rect(0, 0, w, h, 2, danger and P.dangerBg or P.hover)
end

local size = S(14)
UI.Icon(iconName, (w - size) * 0.5, (h - size) * 0.5, size, danger and P.danger or (hovered and P.text or P.muted))
end

btn.DoClick = onClick

return btn
end

local function sendZoneMove(zoneID, up)
sendEdit(Op.ZONE_MOVE, function()
net.WriteUInt(zoneID, 32)
net.WriteBool(up)
end)
end

local function confirmZoneDelete(zone, UIKit)
local extra = #zone.members > 0 and ("\nSes " .. #zone.members .. " poste(s) seront retirés.") or ""

confirmBox(rootPanel, UIKit, "Supprimer la zone « " .. zone.name .. " » ?" .. extra, function()
sendEdit(Op.ZONE_DELETE, function()
net.WriteUInt(zone.id, 32)
end)
end)
end

local function zoneRow(scroll, zone, UIKit)
local S = UIKit.S
local row = vgui.Create("DPanel", scroll)
row:Dock(TOP)
row:SetTall(S(42))
row:DockMargin(0, 0, 0, S(4))

local fontName = UI.GetFont("label14")
local fontKind = UI.GetFont("meta12")
local kindText = Org.KindLabel[zone.kind] .. "  ·  " .. #zone.members .. " poste(s)"

row.Paint = function(_, w, h)
local P = UIKit.Palette()
local editing = ui.zoneForm and ui.zoneForm.id == zone.id
R.Rect(0, 0, w, h, 2, editing and P.selected or P.surface)
local textW = w - S(160)
draw.SimpleText(fit(zone.name, fontName, textW), fontName, S(10), S(13), P.text, TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER)
draw.SimpleText(fit(kindText, fontKind, textW), fontKind, S(10), h - S(11), P.muted, TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER)
end

iconButton(row, UIKit, "close", true, "Supprimer la zone", function()
confirmZoneDelete(zone, UIKit)
end)
iconButton(row, UIKit, "more_horizontal", false, "Renommer / modifier", function()
ui.zoneForm = {id = zone.id}
ui.form.zoneKind = zone.kind
ui.form.zoneName = zone.name
ui.form.zoneRegiment = zone.regiment
Computer.RebuildView("organigramme")
end)
iconButton(row, UIKit, "chevron_down", false, "Descendre", function()
sendZoneMove(zone.id, false)
end)
iconButton(row, UIKit, "chevron_up", false, "Monter", function()
sendZoneMove(zone.id, true)
end)
end

local function zonesEditor(scroll, idx, factionID, UIKit)
section(scroll, UIKit, "Zones")

for _, key in ipairs({"staff", "zone", "trainers"}) do
for _, zone in ipairs(idx[key]) do
zoneRow(scroll, zone, UIKit)
end
end

local editing = ui.zoneForm and ui.zoneForm.id
section(scroll, UIKit, editing and "Modifier la zone" or "Nouvelle zone")
label(scroll, UIKit, "Type")
combo(scroll, UIKit, {
{label = Org.KindLabel.staff, value = "staff"},
{label = Org.KindLabel.zone, value = "zone"},
{label = Org.KindLabel.trainers, value = "trainers"},
}, "zoneKind")
label(scroll, UIKit, "Nom")
input(scroll, UIKit, "Ex. Zone Nord, 24e RI, État-major interarmes…", "zoneName")
label(scroll, UIKit, "Régiment affiché (insigne)")
combo(scroll, UIKit, regimentOptions(factionID, "Aucun"), "zoneRegiment")

local row = buttonRow(scroll, UIKit)
addButton(row, UIKit, editing and "Enregistrer" or "Créer la zone", "primary", function()
if editing then
sendEdit(Op.ZONE_UPDATE, function()
net.WriteUInt(editing, 32)
writeKind(ui.form.zoneKind)
net.WriteString(ui.form.zoneName or "")
net.WriteString(ui.form.zoneRegiment or "")
end)
else
sendEdit(Op.ZONE_CREATE, function()
writeKind(ui.form.zoneKind)
net.WriteString(ui.form.zoneName or "")
net.WriteString(ui.form.zoneRegiment or "")
end)
end
end)

if editing then
addButton(row, UIKit, "Annuler", "ghost", function()
ui.zoneForm = nil
ui.form.zoneName = nil
ui.form.zoneKind = nil
ui.form.zoneRegiment = nil
Computer.RebuildView("organigramme")
end)
end
end

local function buildEditor(side, data, idx, UIKit)
local scroll = UIKit.Scroll(side)
local factionID = data.faction

UIKit.WrappedText(scroll, "Saisie manuelle. Grade, nom et prénom restent lus sur le personnage : une "
.. "promotion apparaît d'elle-même. Cliquez sur une carte de l'arbre pour la modifier.", "body14",
UIKit.Palette().muted)

selectedMemberEditor(scroll, idx, factionID, UIKit)
addPersonEditor(scroll, data, idx, factionID, UIKit)
zonesEditor(scroll, idx, factionID, UIKit)
end

Apps.organigramme = function(parent, data, UIKit)
local S = UIKit.S
local session = Computer.ClientState.session

if session and ui.charID ~= session.charID then
ui.charID = session.charID
ui.mode = "view"
ui.viewFaction = nil
ui.selected = nil
ui.pick = nil
ui.search = ""
ui.form = {}
ui.zoneForm = nil
end

rootPanel = parent
ui.pendingRebuild = false
ui.nextRefresh = CurTime() + Org.REFRESH_SECONDS

local subtitle = data and data.faction and (factionLabel(data.faction) .. "  ·  mis à jour à "
.. os.date("%H:%M:%S", data.builtAt or os.time())) or "Chaîne de commandement"

UIKit.Header(parent, "ORGANIGRAMME", subtitle, "Actualiser", function()
requestOrg(ui.viewFaction or (session and session.faction))
end)

parent.Think = function()
if ui.pendingRebuild and not IsValid(ui.confirm) then
local focus = vgui.GetKeyboardFocus()

if not (IsValid(focus) and focus:HasParent(parent)) then
ui.pendingRebuild = false
Computer.RebuildView("organigramme")

return
end
end

if CurTime() >= ui.nextRefresh then
ui.nextRefresh = CurTime() + Org.REFRESH_SECONDS
requestOrg(ui.viewFaction or (session and session.faction))
end
end

if not data then
UIKit.Empty(parent, "Chargement de l'organigramme...")

return
end

if data.ok == false then
UIKit.Empty(parent, "Organigramme indisponible pour le moment (base de données).")

return
end

ui.viewFaction = data.faction

if not data.canEdit and ui.mode == "edit" then
ui.mode = "view"
end

local idx = index(data)

if ui.selected and not idx.memberByID[ui.selected] then
ui.selected = nil
end

if data.canEdit then
local bar = vgui.Create("DPanel", parent)
bar:Dock(TOP)
bar:SetTall(S(42))
bar:DockMargin(0, 0, 0, S(10))
bar:SetPaintBackground(false)
bar.paradoxSurface = "none"

local tabs = {{key = "view", label = "Organigramme"}, {key = "edit", label = "Édition"}}

for _, tab in ipairs(tabs) do
local btn = UIKit.TabButton(bar, tab.label, ui.mode == tab.key, function()
ui.mode = tab.key
Computer.RebuildView("organigramme")
end)
btn:Dock(LEFT)
btn:DockMargin(0, 0, S(6), 0)
end

local options, selected = {}, 1

for factionID in SortedPairs(ParadoxMRP.Factions or {}) do
options[#options + 1] = {label = "Faction : " .. factionLabel(factionID), value = factionID}

if factionID == data.faction then
selected = #options
end
end

local factionBox = UIKit.Combo(bar, options, selected, function(value)
if value ~= ui.viewFaction then
ui.viewFaction = value
ui.selected = nil
ui.pick = nil
ui.form = {}
ui.zoneForm = nil
requestOrg(value)
end
end)
factionBox:Dock(RIGHT)
factionBox:SetWide(S(260))
end

local side = vgui.Create("DPanel", parent)
side:Dock(RIGHT)
side:SetWide(ui.mode == "edit" and S(430) or S(360))
side:DockMargin(S(14), 0, 0, 0)
side:DockPadding(S(14), S(12), S(10), S(12))

side.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.surfaceAlt)
R.Outline(0, 0, w, h, 4, P.border, 1)
end

local main = UIKit.Transparent(vgui.Create("DPanel", parent))
main:Dock(FILL)

if #idx.staff + #idx.zone + #idx.trainers == 0 then
UIKit.Empty(main, "Aucune zone : un administrateur doit d'abord créer l'organigramme.")
else
buildChart(main, data, idx, UIKit, function(m)
ui.selected = m.id
Computer.RebuildView("organigramme")
end)
end

if ui.mode == "edit" then
buildEditor(side, data, idx, UIKit)
else
buildFiche(side, data, idx, UIKit)
end
end

