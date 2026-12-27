-- oink.industries
-- lua source: @militaryrp/gamemode/modules/tickets/cl_supervision.lua
ParadoxMRP.Tickets = ParadoxMRP.Tickets or {}

local Tickets = ParadoxMRP.Tickets
local UI = Paradox.UI
local MRPUI = ParadoxMRP.UI
local R = UI.Renderer
local C = UI.Theme.colors

local NET_SUPERVISION = Tickets.NET_SUPERVISION or "ParadoxMRP:SupervisionNet"

local SUP_QUERY_OVERVIEW = Tickets.SUP_QUERY_OVERVIEW or 1
local SUP_QUERY_STAFF = Tickets.SUP_QUERY_STAFF or 2

local SUP_OVERVIEW_DATA = Tickets.SUP_OVERVIEW_DATA or 1
local SUP_STAFF_DATA = Tickets.SUP_STAFF_DATA or 2

local PERIOD_DAY = Tickets.PERIOD_DAY or 1
local PERIOD_WEEK = Tickets.PERIOD_WEEK or 2
local PERIOD_MONTH = Tickets.PERIOD_MONTH or 3
local PERIOD_TOTAL = Tickets.PERIOD_TOTAL or 4

local PERIODS = {
{id = PERIOD_DAY, label = "Jour"},
{id = PERIOD_WEEK, label = "Semaine"},
{id = PERIOD_MONTH, label = "Mois"},
{id = PERIOD_TOTAL, label = "Total"},
}

local TABLE_COLS = {
{label = "Staff", weight = 0.26, align = TEXT_ALIGN_LEFT},
{label = "Résolus", weight = 0.10, align = TEXT_ALIGN_RIGHT},
{label = "Temps moy.", weight = 0.12, align = TEXT_ALIGN_RIGHT},
{label = "Utiles / Votes", weight = 0.15, align = TEXT_ALIGN_RIGHT},
{label = "Note pondérée", weight = 0.13, align = TEXT_ALIGN_RIGHT},
{label = "Poids moy.", weight = 0.12, align = TEXT_ALIGN_RIGHT},
{label = "Alertes", weight = 0.12, align = TEXT_ALIGN_RIGHT},
}

local CORNER_RADIUS = 2
local QUERY_COOLDOWN = 0.15
local MAX_REQ_ID = 65535
local colModalDim = Color(8, 12, 16, 175)

local supOverlay
local reqSeq = 0
local lastOverviewSend = 0
local lastStaffSend = 0
local activeView = nil

local function canViewKarma()
local access = ParadoxMRP.Access

if not access or not access.HasPrivilege then return false end

return access.HasPrivilege(LocalPlayer(), "paradoxmrp.karma_superadmin") == true
end

local function canViewSupervision()
local access = ParadoxMRP.Access

if not access or not access.HasPrivilege then return false end

local ply = LocalPlayer()

return access.HasPrivilege(ply, "paradoxmrp.supervision_view") == true
or access.HasPrivilege(ply, "paradoxmrp.karma_superadmin") == true
end

local function nextReqId()
reqSeq = (reqSeq % MAX_REQ_ID) + 1

return reqSeq
end

local function decodePayload(raw)
if not isstring(raw) or raw == "" then return nil end

local jsonText = raw

if string.sub(raw, 1, 1) ~= "{" and string.sub(raw, 1, 1) ~= "[" then
local decomp = util.Decompress(raw)

if not isstring(decomp) or decomp == "" then return nil end

jsonText = decomp
end

return util.JSONToTable(jsonText)
end

local function queryOverview(period, view)
local now = SysTime()

if now - lastOverviewSend < QUERY_COOLDOWN then return end

lastOverviewSend = now
local reqId = nextReqId()
view.overviewReqId = reqId
view.loadingOverview = true
view.overviewErr = nil

net.Start(NET_SUPERVISION)
net.WriteUInt(SUP_QUERY_OVERVIEW, 4)
net.WriteUInt(reqId, 16)
net.WriteUInt(period, 3)
net.SendToServer()
end

local function queryStaff(period, sid64, view)
if not isstring(sid64) or sid64 == "" then return end

local now = SysTime()

if now - lastStaffSend < QUERY_COOLDOWN then return end

lastStaffSend = now
local reqId = nextReqId()
view.staffReqId = reqId
view.loadingStaff = true
view.staffErr = nil

net.Start(NET_SUPERVISION)
net.WriteUInt(SUP_QUERY_STAFF, 4)
net.WriteUInt(reqId, 16)
net.WriteUInt(period, 3)
net.WriteString(sid64)
net.SendToServer()
end

local function makeBtn(parent, labelText, opts, onClick)
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn.mrpLabel = labelText
btn.mrpSelected = opts and opts.selected == true
btn.mrpFont = opts and opts.font or Tickets.Font("metaStrong12", "DermaDefaultBold")

btn.Paint = function(self, w, h)
local hot = self:IsEnabled() and self:IsHovered()
local bg = self.mrpSelected and C.selected or (hot and C.hover or C.raised)
local border = self.mrpSelected and C.gold or (hot and C.line or C.border)
local ink = self:IsEnabled() and C.text or C.disabled

R.Rect(0, 0, w, h, CORNER_RADIUS, bg)
R.Outline(0, 0, w, h, CORNER_RADIUS, border, 1)
draw.SimpleText(self.mrpLabel, self.mrpFont, math.floor(w * 0.5), math.floor(h * 0.5),
ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

btn.DoClick = function(self)
if not self:IsEnabled() then return end
if isfunction(onClick) then onClick(self) end
end

return btn
end

local function makeScroll(parent)
local sc = UI.Scroll and UI.Scroll(parent) or vgui.Create("DScrollPanel", parent)
sc:Dock(FILL)
sc.paradoxCanvasPadding = 0

return sc
end

local function readCatCount(categories, index)
if not istable(categories) then return 0 end

return tonumber(categories["c" .. index] or categories[index] or categories[tostring(index)]) or 0
end

local function buildKpiStrip(parent, kpi)
local S = UI.Scale
local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:SetTall(S(74))
row:DockMargin(0, 0, 0, S(12))
row.Paint = function() end

local data = istable(kpi) and kpi or {}
local resolved = tonumber(data.resolved) or 0
local avgFirst = Tickets.FormatDuration(tonumber(data.avgFirstSec) or 0)
local slaPct = string.format("%.0f%% SLA", tonumber(data.slaPct) or 0)
local teamAvg = string.format("%.2f / 5", tonumber(data.teamSmoothed) or 0)
local faqPct = string.format("%.0f%%", tonumber(data.faqPct) or 0)

local specs = {
{title = "TICKETS RÉSOLUS", value = tostring(resolved), extra = ""},
{title = "TEMPS 1RE PRISE SLA", value = avgFirst, extra = slaPct},
{title = "NOTE PONDÉRÉE ÉQUIPE", value = teamAvg, extra = ""},
{title = "TAUX AUTO-AIDE FAQ", value = faqPct, extra = ""},
}

local cards = {}

for i, spec in ipairs(specs) do
local card = vgui.Create("DPanel", row)
card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText(spec.title, Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(14), S(18), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(spec.value, Tickets.Font("heading", "DermaLarge"),
S(14), S(48), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if spec.extra ~= "" then
draw.SimpleText(spec.extra, Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(14), S(48), C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end
cards[i] = card
end

row.PerformLayout = function(_, w, h)
local gap = S(10)
local cardW = math.floor((w - gap * 3) / 4)

for i, card in ipairs(cards) do
card:SetPos((i - 1) * (cardW + gap), 0)
card:SetSize(cardW, h)
end
end
end

local function buildStaffTableRow(canvas, entry, selectedSid, onSelect)
local S = UI.Scale
local avgTime = Tickets.FormatDuration(tonumber(entry.avgResolveSec) or 0)
local usefulTxt = (tonumber(entry.useful) or 0) .. " / " .. (tonumber(entry.votes) or 0)
local scoreVal = tonumber(entry.smoothedAvg) or tonumber(entry.weightedAvg) or tonumber(entry.rawAvg) or 0
local scoreTxt = string.format("%.2f", scoreVal)
local weightTxt = string.format("×%.2f", tonumber(entry.avgWeight) or 1)
local alertsCount = tonumber(entry.alerts) or 0
local alertsTxt = alertsCount > 0 and tostring(alertsCount) or "—"
local staffLine = (entry.name or "Staff") .. (entry.rank and entry.rank ~= "" and (" · " .. entry.rank) or "")

local cells = {
{text = staffLine, col = C.text},
{text = tostring(tonumber(entry.resolved) or 0), col = C.text},
{text = avgTime, col = C.muted},
{text = usefulTxt, col = C.text},
{text = scoreTxt, col = C.gold},
{text = weightTxt, col = C.muted},
{text = alertsTxt, col = alertsCount > 0 and C.danger or C.muted},
}

local btn = vgui.Create("DButton", canvas)
btn:SetText("")
btn:Dock(TOP)
btn:SetTall(S(40))
btn:DockMargin(0, 0, 0, S(4))

btn.Paint = function(self, w, h)
local sel = entry.sid64 == selectedSid
local hot = self:IsHovered()
local bg = sel and C.selected or (hot and C.hover or C.raised)
local border = sel and C.gold or (hot and C.line or C.border)

R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, border, 1)

local cx = S(10)
local availW = w - S(20)
local rowFont = Tickets.Font("meta12", "DermaDefault")
local midY = math.floor(h * 0.5)

for i, colSpec in ipairs(TABLE_COLS) do
local cw = math.floor(availW * colSpec.weight)
local cell = cells[i]
local txt = cell.text

if i == 1 and MRPUI and MRPUI.FitText then
txt = MRPUI.FitText(txt, rowFont, cw - S(6))
end

local tx = colSpec.align == TEXT_ALIGN_RIGHT and (cx + cw - S(4)) or cx
draw.SimpleText(txt, rowFont, tx, midY, cell.col, colSpec.align, TEXT_ALIGN_CENTER)
cx = cx + cw
end
end

btn.DoClick = function()
onSelect(entry.sid64)
end
end

local function buildCategoryBreakdown(canvas, categories)
local S = UI.Scale
local maxCount = 1

for i = 1, 5 do
local v = readCatCount(categories, i)

if v > maxCount then maxCount = v end
end

local box = vgui.Create("DPanel", canvas)
box:Dock(TOP)
box:SetTall(S(154))
box:DockMargin(0, 0, 0, S(10))
box.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText("RÉPARTITION PAR CATÉGORIE", Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(12), S(16), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local y = S(32)
local barX = S(156)
local barW = math.max(S(40), w - barX - S(44))

for i = 1, 5 do
local count = readCatCount(categories, i)
local labelText = Tickets.CategoryLabel(i)
local fitLbl = MRPUI and MRPUI.FitText
and MRPUI.FitText(labelText, Tickets.Font("meta12", "DermaDefault"), S(136))
or labelText
local midY = y + S(9)

draw.SimpleText(fitLbl, Tickets.Font("meta12", "DermaDefault"),
S(12), midY, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

R.Rect(barX, y + S(5), barW, S(8), 0, C.input)
local fillW = math.floor(barW * math.Clamp(count / maxCount, 0, 1))

if fillW > 0 then
R.Rect(barX, y + S(5), fillW, S(8), 0, C.gold)
end

draw.SimpleText(tostring(count), Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(12), midY, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

y = y + S(23)
end
end
end

local function buildActivityChart(canvas, activity)
local S = UI.Scale
local bars = {}
local maxCount = 1
local srcCount = istable(activity) and #activity or 0
local barCount = srcCount > 0 and srcCount or 7

for i = 1, barCount do
local src = srcCount > 0 and activity[i] or nil
local count = src and (tonumber(src.count) or 0) or 0
local lbl = src and tostring(src.label or "") or ("J" .. i)

if count > maxCount then maxCount = count end

bars[i] = {label = lbl, count = count}
end

local box = vgui.Create("DPanel", canvas)
box:Dock(TOP)
box:SetTall(S(134))
box:DockMargin(0, 0, 0, S(10))
box.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText("ACTIVITÉ (" .. barCount .. " PÉRIODES)", Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(12), S(16), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local padX = S(16)
local plotTop = S(36)
local plotH = S(68)
local baseY = plotTop + plotH
local slotW = (w - padX * 2) / barCount
local barW = math.max(S(12), math.floor(slotW * 0.52))
local metaFont = Tickets.Font("meta12", "DermaDefault")

R.Rect(padX, baseY, w - padX * 2, 1, 0, C.line)

for i = 1, barCount do
local b = bars[i]
local cx = math.floor(padX + (i - 0.5) * slotW)
local bh = math.floor(plotH * math.Clamp(b.count / maxCount, 0, 1))
local bx = math.floor(cx - barW * 0.5)

R.Rect(bx, plotTop, barW, plotH, 0, C.input)

if bh > 0 then
R.Rect(bx, baseY - bh, barW, bh, 0, C.gold)
end

draw.SimpleText(tostring(b.count), metaFont, cx, math.max(S(28), baseY - bh - S(8)),
C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(b.label, metaFont, cx, baseY + S(14),
C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end
end

local function buildRatingComparison(canvas, detail)
local S = UI.Scale
local rawTxt = string.format("%.2f", tonumber(detail.rawAvg) or 0)
local weightTxt = string.format("%.2f", tonumber(detail.weightedAvg) or 0)
local smoothTxt = string.format("%.2f", tonumber(detail.smoothedAvg) or 0)
local metaLine = (tonumber(detail.voteCount) or 0) .. " vote(s) · Poids moy. ×"
.. string.format("%.2f", tonumber(detail.avgWeight) or 1)

local items = {
{lbl = "BRUTE", val = rawTxt .. " / 5", col = C.muted},
{lbl = "PONDÉRÉE", val = weightTxt .. " / 5", col = C.text},
{lbl = "FIABILISÉE", val = smoothTxt .. " / 5", col = C.gold},
}

local box = vgui.Create("DPanel", canvas)
box:Dock(TOP)
box:SetTall(S(102))
box:DockMargin(0, 0, 0, S(10))
box.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText("NOTE BRUTE → PONDÉRÉE → FIABILISÉE", Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(12), S(16), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local innerW = w - S(24)
local stepW = math.floor((innerW - S(16)) / 3)
local y = S(30)
local ch = S(44)

for i = 1, 3 do
local x = S(12) + (i - 1) * (stepW + S(8))
local isLast = i == 3
R.Rect(x, y, stepW, ch, 0, isLast and C.selected or C.input)
R.Outline(x, y, stepW, ch, 0, isLast and C.gold or C.border, 1)
draw.SimpleText(items[i].lbl, Tickets.Font("meta12", "DermaDefault"),
x + math.floor(stepW * 0.5), y + S(12), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(items[i].val, Tickets.Font("label14", "DermaDefaultBold"),
x + math.floor(stepW * 0.5), y + S(31), items[i].col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

draw.SimpleText(metaLine, Tickets.Font("meta12", "DermaDefault"),
S(12), h - S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local function buildSamplesBlock(canvas, samples)
local S = UI.Scale
local list = istable(samples) and samples or {}
local hdr = vgui.Create("DPanel", canvas)
hdr:Dock(TOP)
hdr:SetTall(S(24))
hdr:DockMargin(0, 0, 0, S(6))
hdr.Paint = function(_, w, h)
draw.SimpleText("ÉCHANTILLONS ANONYMISÉS (" .. #list .. ")",
Tickets.Font("metaStrong12", "DermaDefaultBold"),
0, math.floor(h * 0.5), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
R.Rect(0, h - 1, w, 1, 0, C.line)
end

if #list == 0 then
local empty = vgui.Create("DLabel", canvas)
empty:Dock(TOP)
empty:SetTall(S(26))
empty:SetFont(Tickets.Font("meta12", "DermaDefault"))
empty:SetTextColor(C.muted)
empty:SetText("Aucun échantillon disponible sur cette période.")

return
end

for _, s in ipairs(list) do
local starsTxt = (tonumber(s.stars) or 0) .. "/5 ★"
local tierTxt = tostring(s.honorTier or "Standard")
local histTxt = "W90: " .. (tonumber(s.warns90) or 0) .. " · B90: " .. (tonumber(s.bans90) or 0)
local weightTxt = string.format("×%.2f", tonumber(s.weight) or 1)

local row = vgui.Create("DPanel", canvas)
row:Dock(TOP)
row:SetTall(S(28))
row:DockMargin(0, 0, 0, S(4))
row.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.input)
R.Outline(0, 0, w, h, 0, C.border, 1)
local midY = math.floor(h * 0.5)
local f = Tickets.Font("meta12", "DermaDefault")
draw.SimpleText(starsTxt, Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(8), midY, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(tierTxt, f, S(58), midY, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(histTxt, f, w - S(62), midY, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(weightTxt, Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(8), midY, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end
end

local function renderStaffDetail(drawer, view)
local S = UI.Scale
drawer:Clear()

if view.selectedSid == "" then
local empty = vgui.Create("DLabel", drawer)
empty:Dock(FILL)
empty:SetContentAlignment(5)
empty:SetFont(Tickets.Font("body14", "DermaDefault"))
empty:SetTextColor(C.muted)
empty:SetText("Sélectionnez un staff dans le tableau.")

return
end

if view.loadingStaff then
local lbl = vgui.Create("DLabel", drawer)
lbl:Dock(FILL)
lbl:SetContentAlignment(5)
lbl:SetFont(Tickets.Font("body14", "DermaDefault"))
lbl:SetTextColor(C.muted)
lbl:SetText("Chargement du détail staff…")

return
end

if view.staffErr and view.staffErr ~= "" then
local lbl = vgui.Create("DLabel", drawer)
lbl:Dock(FILL)
lbl:SetContentAlignment(5)
lbl:SetFont(Tickets.Font("body14", "DermaDefault"))
lbl:SetTextColor(C.danger)
lbl:SetText(view.staffErr)

return
end

local detail = view.staffDetail

if not istable(detail) then return end

local sc = makeScroll(drawer)
local canvas = sc:GetCanvas()

local hdr = vgui.Create("DPanel", canvas)
hdr:Dock(TOP)
hdr:SetTall(S(58))
hdr:DockMargin(0, 0, 0, S(10))
hdr.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText(detail.name or "Staff", Tickets.Font("label14", "DermaDefaultBold"),
S(12), S(18), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(detail.rank or "", Tickets.Font("meta12", "DermaDefault"),
S(12), S(40), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText((tonumber(detail.resolved) or 0) .. " résolus",
Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(12), S(18), C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(string.format("%.0f%% SLA", tonumber(detail.slaPct) or 0),
Tickets.Font("meta12", "DermaDefault"),
w - S(12), S(40), C.success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

buildCategoryBreakdown(canvas, detail.categories)
buildActivityChart(canvas, detail.activity)
buildRatingComparison(canvas, detail)
buildSamplesBlock(canvas, detail.samples)
end

local function renderActivityTab(tabBody, view)
local S = UI.Scale
tabBody:Clear()

local toolbar = vgui.Create("DPanel", tabBody)
toolbar:Dock(TOP)
toolbar:SetTall(S(34))
toolbar:DockMargin(0, 0, 0, S(12))
toolbar.Paint = function() end

local periodBtns = {}

for i, p in ipairs(PERIODS) do
local btn = makeBtn(toolbar, p.label, {selected = p.id == view.period}, function()
if view.period == p.id then return end

view.period = p.id
view.staffDetail = nil

for _, other in ipairs(periodBtns) do
other.mrpSelected = other.mrpPeriodId == view.period
end

queryOverview(view.period, view)

if view.selectedSid ~= "" then
queryStaff(view.period, view.selectedSid, view)
end

view.renderActivity()
end)
btn.mrpPeriodId = p.id
btn:Dock(LEFT)
btn:SetWide(S(96))
btn:DockMargin(i > 1 and S(6) or 0, 0, 0, 0)
periodBtns[#periodBtns + 1] = btn
end

local refreshBtn = makeBtn(toolbar, "Actualiser", {}, function()
queryOverview(view.period, view)

if view.selectedSid ~= "" then
queryStaff(view.period, view.selectedSid, view)
end

view.renderActivity()
end)
refreshBtn:Dock(RIGHT)
refreshBtn:SetWide(S(104))

if view.loadingOverview and not view.overview then
local lbl = vgui.Create("DLabel", tabBody)
lbl:Dock(FILL)
lbl:SetContentAlignment(5)
lbl:SetFont(Tickets.Font("body14", "DermaDefault"))
lbl:SetTextColor(C.muted)
lbl:SetText("Chargement des statistiques de supervision…")

return
end

if view.overviewErr and view.overviewErr ~= "" then
local lbl = vgui.Create("DLabel", tabBody)
lbl:Dock(FILL)
lbl:SetContentAlignment(5)
lbl:SetFont(Tickets.Font("body14", "DermaDefault"))
lbl:SetTextColor(C.danger)
lbl:SetText(view.overviewErr)

return
end

local overview = view.overview or {}
buildKpiStrip(tabBody, overview.kpis or overview.kpi)

local split = vgui.Create("EditablePanel", tabBody)
split:Dock(FILL)
split.Paint = function() end

local drawer = vgui.Create("EditablePanel", split)
drawer:Dock(RIGHT)
drawer:SetWide(S(396))
drawer:DockMargin(S(12), 0, 0, 0)
drawer.Paint = function() end
view.drawer = drawer

local tablePane = vgui.Create("EditablePanel", split)
tablePane:Dock(FILL)
tablePane.Paint = function() end

local tblHdr = vgui.Create("DPanel", tablePane)
tblHdr:Dock(TOP)
tblHdr:SetTall(S(30))
tblHdr:DockMargin(0, 0, 0, S(6))
tblHdr.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.surface)
R.Rect(0, h - 1, w, 1, 0, C.line)

local cx = S(10)
local availW = w - S(20)
local midY = math.floor(h * 0.5)
local hdrFont = Tickets.Font("metaStrong12", "DermaDefaultBold")

for _, colSpec in ipairs(TABLE_COLS) do
local cw = math.floor(availW * colSpec.weight)
local tx = colSpec.align == TEXT_ALIGN_RIGHT and (cx + cw - S(4)) or cx
draw.SimpleText(colSpec.label, hdrFont, tx, midY, C.muted, colSpec.align, TEXT_ALIGN_CENTER)
cx = cx + cw
end
end

local sc = makeScroll(tablePane)
local canvas = sc:GetCanvas()
local staffList = istable(overview.staff) and overview.staff or {}

if #staffList == 0 then
local empty = vgui.Create("DLabel", canvas)
empty:Dock(TOP)
empty:SetTall(S(44))
empty:SetContentAlignment(5)
empty:SetFont(Tickets.Font("body14", "DermaDefault"))
empty:SetTextColor(C.muted)
empty:SetText("Aucune activité enregistrée sur cette période.")
else
for _, entry in ipairs(staffList) do
buildStaffTableRow(canvas, entry, view.selectedSid, function(sid64)
if view.selectedSid == sid64 and view.staffDetail then return end

view.selectedSid = sid64
view.staffDetail = nil
queryStaff(view.period, sid64, view)
view.renderActivity()
end)
end
end

renderStaffDetail(drawer, view)
end

local function buildKarmaDelegate(tabBody, methodName, state)
local karma = ParadoxMRP.Karma

if karma and isfunction(karma[methodName]) then
karma[methodName](tabBody, state)

return
end

local lbl = vgui.Create("DLabel", tabBody)
lbl:Dock(FILL)
lbl:SetContentAlignment(5)
lbl:SetFont(Tickets.Font("body14", "DermaDefault"))
lbl:SetTextColor(C.muted)
lbl:SetText("Module Karma & Honneur non chargé.")
end

local function buildSupervisionPage(parent, paragonState, initialTab)
local S = UI.Scale

if not canViewSupervision() then
local lbl = vgui.Create("DLabel", parent)
lbl:Dock(FILL)
lbl:SetContentAlignment(5)
lbl:SetFont(Tickets.Font("body14", "DermaDefault"))
lbl:SetTextColor(C.muted)
lbl:SetText("Accès réservé à la supervision.")

return
end

local isSuper = canViewKarma()
local tabs = {
{id = "activity", label = "Activité Staff"},
}

if isSuper then
tabs[#tabs + 1] = {id = "karma", label = "Karma & Honneur"}
tabs[#tabs + 1] = {id = "perks", label = "Avantages cachés"}
tabs[#tabs + 1] = {id = "audit", label = "Audit recommandations"}
end

local startTab = "activity"

if isstring(initialTab) then
for _, t in ipairs(tabs) do
if t.id == initialTab then
startTab = initialTab
break
end
end
end

local root = vgui.Create("EditablePanel", parent)
root:Dock(FILL)
root:DockPadding(S(14), S(12), S(14), S(12))
root.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.canvas)
end

local tabBar = vgui.Create("DPanel", root)
tabBar:Dock(TOP)
tabBar:SetTall(S(38))
tabBar:DockMargin(0, 0, 0, S(12))
tabBar.Paint = function(_, w, h)
R.Rect(0, h - 1, w, 1, 0, C.line)
end

local tabBody = vgui.Create("EditablePanel", root)
tabBody:Dock(FILL)
tabBody.Paint = function() end

local view = {
root = root,
activeTab = startTab,
period = PERIOD_WEEK,
overviewReqId = 0,
staffReqId = 0,
loadingOverview = false,
loadingStaff = false,
overview = nil,
overviewErr = nil,
selectedSid = "",
staffDetail = nil,
staffErr = nil,
drawer = nil,
}

local tabButtons = {}

local function renderActiveTab()
if not IsValid(tabBody) then return end

tabBody:Clear()

if view.activeTab == "activity" then
renderActivityTab(tabBody, view)
elseif view.activeTab == "karma" then
buildKarmaDelegate(tabBody, "BuildKarmaTab", paragonState)
elseif view.activeTab == "perks" then
buildKarmaDelegate(tabBody, "BuildPerksTab", paragonState)
elseif view.activeTab == "audit" then
buildKarmaDelegate(tabBody, "BuildAuditTab", paragonState)
end
end

view.renderActivity = function()
if view.activeTab == "activity" and IsValid(tabBody) then
renderActivityTab(tabBody, view)
end
end

view.renderDetail = function()
if view.activeTab == "activity" and IsValid(view.drawer) then
renderStaffDetail(view.drawer, view)
end
end

for i, t in ipairs(tabs) do
local btn = makeBtn(tabBar, t.label, {selected = t.id == view.activeTab}, function()
if view.activeTab == t.id then return end

view.activeTab = t.id

for _, other in ipairs(tabButtons) do
other.mrpSelected = other.mrpTabId == view.activeTab
end

if view.activeTab == "activity" and not view.overview then
queryOverview(view.period, view)
end

renderActiveTab()
end)
btn.mrpTabId = t.id
btn:Dock(LEFT)
btn:SetWide(S(168))
btn:DockMargin(i > 1 and S(6) or 0, 0, 0, S(6))
tabButtons[#tabButtons + 1] = btn
end

if isSuper then
local badge = vgui.Create("DPanel", tabBar)
badge:Dock(RIGHT)
badge:SetWide(S(310))
badge:DockMargin(0, S(2), 0, S(8))
badge.Paint = function(_, w, h)
R.Rect(0, 0, w, h, CORNER_RADIUS, C.selected)
R.Outline(0, 0, w, h, CORNER_RADIUS, C.gold, 1)
draw.SimpleText("SUPERADMINS UNIQUEMENT · CACHÉ AUX JOUEURS",
Tickets.Font("metaStrong12", "DermaDefaultBold"),
math.floor(w * 0.5), math.floor(h * 0.5), C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

activeView = view
root.OnRemove = function()
if activeView == view then activeView = nil end
end

if view.activeTab == "activity" then
queryOverview(view.period, view)
end

renderActiveTab()
end

function Tickets.IsSupervisionOpen()
return IsValid(supOverlay)
end

function Tickets.OpenSupervision(initialTab, forceOpen)
if not canViewSupervision() then
Tickets.Notify(false, "Accès réservé à la supervision.")

return
end

if IsValid(supOverlay) then
if forceOpen == true then
supOverlay:MakePopup()
supOverlay:MoveToFront()

return
end

MRPUI.CloseOverlay(supOverlay)

return
end

local S = UI.Scale
supOverlay = MRPUI.CreateOverlay("ParadoxMRPSupervision", function(w, h)
R.Rect(0, 0, w, h, 0, colModalDim)
end, true)
supOverlay:MakePopup()
supOverlay:MoveToFront()

local function closeFn()
if IsValid(supOverlay) then MRPUI.CloseOverlay(supOverlay) end
end

Tickets.BindEscape(supOverlay, closeFn)

local w = math.min(S(1280), ScrW() - S(40))
local h = math.min(S(780), ScrH() - S(40))
local box = vgui.Create("EditablePanel", supOverlay)
box:SetSize(w, h)
box:Center()
box.Paint = function(_, bw, bh)
R.Rect(0, 0, bw, bh, 0, C.canvas)
R.Outline(0, 0, bw, bh, 0, C.border, 1)
end

local hdr = vgui.Create("DPanel", box)
hdr:Dock(TOP)
hdr:SetTall(S(48))
hdr.Paint = function(_, bw, bh)
R.Rect(0, 0, bw, bh, 0, C.surface)
R.Rect(0, bh - 1, bw, 1, 0, C.line)
draw.SimpleText("SUPERVISION", Tickets.Font("heading", "DermaLarge"),
S(18), math.floor(bh * 0.5), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local closeBtn = vgui.Create("DButton", hdr)
closeBtn:SetText("")
closeBtn:Dock(RIGHT)
closeBtn:SetWide(S(32))
closeBtn:DockMargin(0, S(8), S(12), S(8))
closeBtn.Paint = function(self, bw, bh)
local hot = self:IsHovered()
R.Rect(0, 0, bw, bh, 0, hot and C.hover or C.raised)
R.Outline(0, 0, bw, bh, 0, hot and C.gold or C.border, 1)
local sz = S(14)
UI.Icon("close", math.floor((bw - sz) * 0.5), math.floor((bh - sz) * 0.5), sz, hot and C.text or C.muted)
end
closeBtn.DoClick = closeFn

local body = vgui.Create("EditablePanel", box)
body:Dock(FILL)
body.Paint = function() end

buildSupervisionPage(body, nil, initialTab)
end

local function handleOverviewData()
local reqId = net.ReadUInt(16)
local period = net.ReadUInt(3)
local ok = net.ReadBool()
local err = net.ReadString()
local payload = nil

if ok then
local len = net.ReadUInt(16)
local raw = len > 0 and net.ReadData(len) or ""
payload = decodePayload(raw)
end

if not activeView or not IsValid(activeView.root) then return end
if reqId ~= activeView.overviewReqId or period ~= activeView.period then return end

activeView.loadingOverview = false

if not ok then
activeView.overviewErr = err ~= "" and err or "Erreur de chargement."
activeView.renderActivity()

return
end

activeView.overviewErr = nil
activeView.overview = payload or {}

local staffList = istable(activeView.overview.staff) and activeView.overview.staff or {}
local found = false

for _, entry in ipairs(staffList) do
if entry.sid64 == activeView.selectedSid then
found = true
break
end
end

if not found then
activeView.selectedSid = staffList[1] and staffList[1].sid64 or ""
activeView.staffDetail = nil

if activeView.selectedSid ~= "" then
queryStaff(activeView.period, activeView.selectedSid, activeView)
end
end

activeView.renderActivity()
end

local function handleStaffData()
local reqId = net.ReadUInt(16)
local ok = net.ReadBool()
local err = net.ReadString()
local payload = nil

if ok then
local len = net.ReadUInt(16)
local raw = len > 0 and net.ReadData(len) or ""
payload = decodePayload(raw)
end

if not activeView or not IsValid(activeView.root) then return end
if reqId ~= activeView.staffReqId then return end

activeView.loadingStaff = false

if not ok then
activeView.staffErr = err ~= "" and err or "Erreur de chargement."
else
activeView.staffErr = nil
activeView.staffDetail = payload
end

activeView.renderDetail()
end

net.Receive(NET_SUPERVISION, function()
local msgType = net.ReadUInt(4)

if msgType == SUP_OVERVIEW_DATA then
handleOverviewData()
elseif msgType == SUP_STAFF_DATA then
handleStaffData()
end
end)

if Paragon and Paragon.RegisterPage then
Paragon.RegisterPage("supervision", {
label = "Supervision",
icon = "shield",
section = "admin",
order = 15,
visible = canViewSupervision,
isOpen = function() return ParadoxMRP.Tickets.IsSupervisionOpen() end,
onClick = function()
ParadoxMRP.Tickets.OpenSupervision(nil, true)
end,
})
end

concommand.Add("paradoxmrp_supervision", function(_, _, args)
local initialTab = args and args[1] or nil
Tickets.OpenSupervision(initialTab)
end)

