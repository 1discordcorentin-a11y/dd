-- oink.industries
-- lua source: @aphone/apps/releve/cl_main.lua

local APP = {}

local iconReleve = Material("paradox_mrp/aphone/icons/releve.png", "smooth 1")
local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted

APP.name = "Relève"
APP.icon = iconReleve
APP.Order = 12

function APP:NotifyCount()
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetUnreadCount then
return ParadoxMRP.APhone.GetUnreadCount("leaves")
end

return 0
end

local function leaveStatusStyle(status, colors, bridge)
local s = string.lower(tostring(status or "pending"))
local label = bridge and bridge.GetLeaveStatusLabel and bridge.GetLeaveStatusLabel(s)

if s == "approved" then
return colors.success, colors.successSoft, label or "Approuvée"
end

if s == "rejected" or s == "denied" then
return colors.danger, colors.dangerSoft, label or "Refusée"
end

return colors.warning, colors.warningSoft, label or "En attente"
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

local tabKey = "mine"
local mode = "list"
local selectedLeave
local myLeaves = bridge and bridge.GetCache("leaves", "mine") or {}
local teamLeaves = bridge and bridge.GetCache("leaves", "team") or {}
local reqState = {loading = true}
local nowTs = bridge and bridge.ServerNow and bridge.ServerNow() or os.time()
local todayStr = os.date("%d/%m/%Y", nowTs)
local draft = {kind = "permission", startDate = todayStr, endDate = todayStr, reason = ""}

local renderView

local function refreshData()
if bridge and bridge.GetIdentitySnapshot then
snap = bridge.GetIdentitySnapshot()
end

if not bridge then
reqState.loading = false
renderView()
return
end

local expected = snap.isOfficer and 2 or 1
local isCurrent, finish = ui.BeginRequest(reqState, content, renderView, expected, function()
myLeaves = bridge.GetCache("leaves", "mine") or myLeaves
teamLeaves = bridge.GetCache("leaves", "team") or teamLeaves
end)

bridge.Request("leaves", function(rows)
if not isCurrent() then return end

myLeaves = rows or {}
finish()
end, "mine")

if snap.isOfficer then
bridge.Request("leaves", function(rows)
if not isCurrent() then return end

teamLeaves = rows or {}
finish()
end, "team")
end
end

local badgeHookName = "APhone_ReleveBadges_" .. tostring(content)

hook.Add("ParadoxMRP:APhoneBadgesUpdated", badgeHookName, function()
if not IsValid(content) then
hook.Remove("ParadoxMRP:APhoneBadgesUpdated", badgeHookName)
return
end

if not bridge or not bridge.GetIdentitySnapshot then return end

local nextSnap = bridge.GetIdentitySnapshot()

if nextSnap.isOfficer ~= snap.isOfficer then
snap = nextSnap
refreshData()
end
end)

function content:OnRemove()
hook.Remove("ParadoxMRP:APhoneBadgesUpdated", badgeHookName)
end

local function drawSubmitForm(container, showBack)
if showBack then
ui.CreateHeader(container, "Nouvelle demande", "Relève · Permissions", {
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

local kindLbl = vgui.Create("DLabel", scroll)
kindLbl:Dock(TOP)
kindLbl:SetTall(math.floor(scale(18)))
kindLbl:DockMargin(math.floor(scale(2)), 0, 0, math.floor(scale(4)))
kindLbl:SetFont(fonts.small)
kindLbl:SetTextColor(ui.Colors().muted)
kindLbl:SetText("Type d'absence")

ui.CreateTabs(scroll, {
{key = "permission", label = "Perm."},
{key = "absence", label = "Absence"},
{key = "medical", label = "Médical"},
{key = "mission", label = "Mission"}
}, draft.kind, function(nextKind)
draft.kind = nextKind
end)

local startField = ui.CreateInputField(scroll, {
label = "Date de début",
placeholder = "JJ/MM/AAAA",
value = draft.startDate,
maxLength = 32,
onChange = function(val)
draft.startDate = val
end
})

local endField = ui.CreateInputField(scroll, {
label = "Date de fin",
placeholder = "JJ/MM/AAAA",
value = draft.endDate,
maxLength = 32,
onChange = function(val)
draft.endDate = val
end
})

local reasonField = ui.CreateInputField(scroll, {
label = "Motif détaillé",
placeholder = "Précisez le motif de votre demande…",
value = draft.reason,
multiline = true,
maxLength = 320,
onChange = function(val)
draft.reason = val
end
})

local submitBtn
submitBtn = ui.CreateActionButton(scroll, "Soumettre la demande", "primary", function()
if not bridge then
banner:Show("Bridge Relève indisponible.", "error")
return
end

local sDate = string.Trim(startField:GetValue())
local eDate = string.Trim(endField:GetValue())
local reason = string.Trim(reasonField:GetValue())

if sDate == "" or eDate == "" or reason == "" then
banner:Show("Dates et motif sont obligatoires.", "warning")
return
end

submitBtn:SetEnabled(false)
bridge.SubmitLeave(draft.kind, sDate, eDate, reason, function(ok, msg)
if IsValid(submitBtn) then submitBtn:SetEnabled(true) end

if ok then
draft.reason = ""
banner:Show("Demande transmise au commandement.", "success")
mode = "list"
tabKey = "mine"
refreshData()
else
banner:Show(isstring(msg) and msg or "Impossible de soumettre la demande.", "error")
end
end)
end)
submitBtn:Dock(TOP)
submitBtn:SetTall(math.floor(scale(42)))
submitBtn:DockMargin(0, math.floor(scale(4)), 0, math.floor(scale(10)))
end

local function drawDetail(container, item, showBack)
local kindLabel = bridge and bridge.GetLeaveKindLabel(item.kind) or "Permission"

if showBack then
ui.CreateHeader(container, kindLabel, item.startDate .. " → " .. item.endDate, {
compact = compact,
onBack = function()
selectedLeave = nil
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

local applicantLine = string.Trim((item.applicantRank or "") .. " " .. (item.applicantName or ""))
local dateRangeRaw = item.startDate .. "  →  " .. item.endDate
local applicantDisplay = applicantLine ~= "" and ("Demandeur : " .. applicantLine) or "Ma demande"
local dateRangeFit = dateRangeRaw
local applicantFit = applicantDisplay

function head:PerformLayout(w)
local avail = w - scale(30)
dateRangeFit = frosted.FitText(dateRangeRaw, fonts.heading, avail)
applicantFit = frosted.FitText(applicantDisplay, fonts.small, avail)
end

function head:Paint(w, h)
local c = ui.Colors()
local stFg, stBg, stLabel = leaveStatusStyle(item.status, c, bridge)
frosted.Glass(0, 0, w, h, 14, c.card)
draw.RoundedBox(2, scale(6), scale(14), scale(4), h - scale(28), stFg)
ui.DrawBadge(scale(18), scale(22), stLabel, fonts.small, stBg, stFg, false)
draw.SimpleText(kindLabel, fonts.small, w - scale(12), scale(22), c.muted,
TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(dateRangeFit, fonts.heading,
scale(18), scale(56), c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(applicantFit, fonts.small,
scale(18), scale(82), c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

ui.CreateWrappedCard(scroll, item.reason, {
minHeight = 64,
bottomMargin = 8,
emptyText = "Aucun motif renseigné."
})

if item.decisionNote and item.decisionNote ~= "" then
local noteCard = vgui.Create("DPanel", scroll)
noteCard:Dock(TOP)
noteCard:DockMargin(0, 0, 0, math.floor(scale(8)))
noteCard:SetTall(math.floor(scale(64)))

local noteHeaderRaw = "Note de décision" .. (item.decidedBy ~= "" and (" · " .. item.decidedBy) or "")
local noteHeaderFit = noteHeaderRaw
local noteFit = item.decisionNote

function noteCard:PerformLayout(w)
local avail = w - scale(24)
noteHeaderFit = frosted.FitText(noteHeaderRaw, fonts.small, avail)
noteFit = frosted.FitText(item.decisionNote, fonts.small, avail)
end

function noteCard:Paint(w, h)
local c = ui.Colors()
frosted.Glass(0, 0, w, h, 12, c.card)
draw.SimpleText(noteHeaderFit, fonts.small,
scale(12), h * 0.30, c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(noteFit, fonts.small,
scale(12), h * 0.70, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local canDecide = snap.isOfficer and tabKey == "team" and string.lower(item.status or "pending") == "pending"

if not canDecide then return end

local noteField = ui.CreateInputField(scroll, {
label = "Observation du chef (optionnel)",
placeholder = "Commentaire de décision…",
value = "",
maxLength = 200
})

local actions = vgui.Create("DPanel", scroll)
actions:Dock(TOP)
actions:SetTall(math.floor(scale(42)))
actions:DockMargin(0, math.floor(scale(4)), 0, math.floor(scale(10)))
actions:SetPaintBackground(false)

local approveBtn, rejectBtn

local function submitDecision(approved)
if not bridge then return end

approveBtn:SetEnabled(false)
rejectBtn:SetEnabled(false)

bridge.DecideLeave(item.id, approved, noteField:GetValue(), function(ok, err)
if IsValid(approveBtn) then approveBtn:SetEnabled(true) end

if IsValid(rejectBtn) then rejectBtn:SetEnabled(true) end

if ok then
local msgText = approved and "Demande approuvée." or "Demande refusée."
banner:Show(msgText, approved and "success" or "warning")
selectedLeave = nil
mode = "list"
refreshData()
else
banner:Show(isstring(err) and err or "Décision refusée.", "error")
end
end)
end

rejectBtn = ui.CreateActionButton(actions, "Refuser", "danger", function()
submitDecision(false)
end)
approveBtn = ui.CreateActionButton(actions, "Approuver", "success", function()
submitDecision(true)
end)

function actions:PerformLayout(w, h)
local gap = math.floor(scale(8))
local half = math.floor((w - gap) / 2)
rejectBtn:SetPos(0, 0)
rejectBtn:SetSize(half, h)
approveBtn:SetPos(half + gap, 0)
approveBtn:SetSize(w - half - gap, h)
end
end

local function drawList(container, items)
local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
scroll:aphone_PaintScroll()

if reqState.loading and #items == 0 then
ui.CreateEmptyState(scroll, "Chargement…", "Récupération des demandes de permission.")
return
end

if #items == 0 then
local subtitle = tabKey == "team"
and "Aucune demande d'unité en attente."
or "Appuyez sur Demander pour déposer une permission."
ui.CreateEmptyState(scroll, "Aucune demande", subtitle)
return
end

for i = 1, #items do
local item = items[i]
local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(math.floor(scale(compact and 62 or 74)))
row:DockMargin(0, 0, 0, math.floor(scale(6)))
row:SetText("")

local kindLabel = bridge and bridge.GetLeaveKindLabel(item.kind) or "Permission"
local titleLine = tabKey == "team"
and string.Trim((item.applicantRank or "") .. " " .. (item.applicantName or "Militaire"))
or kindLabel
local datesRaw = item.startDate .. " → " .. item.endDate
local titleFit = titleLine
local datesFit = datesRaw
local reasonFit = item.reason

function row:PerformLayout(w)
titleFit = frosted.FitText(titleLine, fonts.bold, w - scale(106))
datesFit = frosted.FitText(datesRaw, fonts.small, w - scale(28))
reasonFit = frosted.FitText(item.reason, fonts.small, w - scale(28))
end

function row:Paint(w, h)
local c = ui.Colors()
local stFg, stBg, stLabel = leaveStatusStyle(item.status, c, bridge)
local isSelected = selectedLeave and selectedLeave.id == item.id
local cardBg = isSelected and c.highlight or (self:IsHovered() and c.cardHover or c.card)
frosted.Glass(0, 0, w, h, 12, cardBg)
draw.RoundedBox(2, scale(5), scale(10), scale(3), h - scale(20), stFg)

draw.SimpleText(titleFit, fonts.bold,
scale(14), h * 0.28, c.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
ui.DrawBadge(w - scale(10), h * 0.28, stLabel, fonts.small, stBg, stFg, true)
draw.SimpleText(datesFit, fonts.small,
scale(14), h * 0.58, c.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(reasonFit, fonts.small,
scale(14), h * 0.84, c.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function row:DoClick()
selectedLeave = item
mode = "read"
renderView()
end
end
end

renderView = function()
content:Clear()
local items = tabKey == "team" and teamLeaves or myLeaves

if not landscape and mode == "compose" then
drawSubmitForm(content, true)
main:aphone_RemoveCursor()
return
end

if not landscape and mode == "read" and selectedLeave then
drawDetail(content, selectedLeave, true)
main:aphone_RemoveCursor()
return
end

ui.CreateHeader(content, "Relève", "Permissions & absences", {
compact = compact,
onRefresh = refreshData,
actionLabel = "Demander",
onAction = function()
mode = "compose"
renderView()
end
})

if snap.isOfficer then
local pendingCount = self:NotifyCount()
local teamLabel = pendingCount > 0 and ("Validation (" .. pendingCount .. ")") or "Validation"
ui.CreateTabs(content, {
{key = "mine", label = "Mes demandes"},
{key = "team", label = teamLabel}
}, tabKey, function(nextTab)
tabKey = nextTab
selectedLeave = nil
mode = "list"
renderView()
end)
end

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

if mode == "compose" then
drawSubmitForm(rightCol, false)
elseif selectedLeave then
drawDetail(rightCol, selectedLeave, false)
elseif items[1] then
drawDetail(rightCol, items[1], false)
else
ui.CreateEmptyState(rightCol, "Dossier de permission", "Sélectionnez une demande ou créez-en une.")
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

