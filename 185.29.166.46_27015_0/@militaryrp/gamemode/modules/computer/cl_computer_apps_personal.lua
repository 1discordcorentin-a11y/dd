-- oink.industries
-- lua source: @militaryrp/gamemode/modules/computer/cl_computer_apps_personal.lua
local Computer = ParadoxMRP.Computer
local Apps = Computer.ClientApps
local State = Computer.ClientState
local Action = Computer.Action
local Request = Computer.Request
local MailMode = Computer.MailRecipientMode
local ApptStatus = Computer.AppointmentStatus
local ApptResp = Computer.AppointmentResponse
local UI = Paradox.UI
local R = UI.Renderer

local PLUME_PER_PAGE = 7
local SEARCH_DEBOUNCE_TIMER = "ParadoxMRP:ComputerMailSearch"
local SEARCH_DEBOUNCE_SECONDS = 0.22
local COL_ONLINE_DOT = Color(87, 220, 171)

local MONTH_NAMES = {
"Janvier", "Février", "Mars", "Avril", "Mai", "Juin",
"Juillet", "Août", "Septembre", "Octobre", "Novembre", "Décembre",
}

local WEEKDAY_HEADERS = {"Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"}

local SHARED_KIND_LABELS = {
trainer = "FORMATEUR",
regiment = "RÉGIMENT",
staff = "ÉTAT-MAJOR",
}

local SHARED_KIND_TONES = {
trainer = "accent",
regiment = "success",
staff = "warning",
}

local function createEmptyMailDraft()
return {
searchQuery = "",
selected = nil,
recipientMode = MailMode.EMAIL,
targetStr = "",
targetCharID = 0,
isTargetShared = false,
subject = "",
body = "",
hasReplyContext = false,
replyToMailID = 0,
fromMailboxKey = "",
attachAppointment = false,
apptTraining = "",
apptDate = "",
apptLocation = "",
apptNote = "",
}
end

local nowTable = os.date("*t")

local localUI = {
matriculeTab = "medals",
mailTab = "inbox",
mailSharedBox = "all",
mailFilterQuery = "",
selectedMailID = nil,
mailDraft = createEmptyMailDraft(),
mailSearchLatestQuery = "",
mailSearchResults = {},
mailSearchHighlight = 1,
counterApptID = nil,
counterDate = "",
counterNote = "",
cadenceTab = "appointments",
cadenceApptFilter = "pending",
cadenceScheduleView = "list",
cadenceScheduleKind = "all",
cadenceYear = nowTable.year,
cadenceMonth = nowTable.month,
cadenceDay = nowTable.day,
vigieTab = "all",
selectedBulletinID = nil,
selectedBulletinFallback = nil,
plumeTab = "all",
plumeCategory = "Tous les types",
plumeQuery = "",
plumeView = "list",
plumeSortDesc = true,
plumePage = 1,
selectedReportID = nil,
releveTab = "mine",
selectedLeaveID = nil,
}

local activeSearchAnchor
local activeSearchRebuildDropdown

local function attachAutoHeight(panel, padTop, padBot)
local topP = padTop or 0
local botP = padBot or 0

panel.PerformLayout = function(self)
local totalH = topP + botP

for _, child in ipairs(self:GetChildren()) do
if IsValid(child) and child:IsVisible() then
local _, mt, _, mb = child:GetDockMargin()
totalH = totalH + child:GetTall() + mt + mb
end
end

if math.abs(self:GetTall() - totalH) > 1 then
self:SetTall(totalH)
end
end
end

local function reportTone(status)
if status == "processed" then
return "success"
end

if status == "sent" then
return "accent"
end

return "muted"
end

local function leaveTone(status)
if status == "approved" then
return "success"
end

if status == "rejected" then
return "danger"
end

return "warning"
end

local function appointmentMeta(status)
if status == ApptStatus.ACCEPTED then
return "success", "Accepté · Synchronisé Cadence"
end

if status == ApptStatus.DECLINED then
return "danger", "Refusé"
end

if status == ApptStatus.COUNTERED then
return "accent", "Nouvelle date proposée"
end

return "warning", "En attente"
end

local function sharedKindBadge(kind)
return SHARED_KIND_LABELS[kind] or "BOÎTE COMMUNE", SHARED_KIND_TONES[kind] or "accent"
end

Computer.SetPreserveRebuildCheck("estafette", function()
return localUI.mailTab == "compose"
end)

Computer.SetFeedbackHandler(Action.SEND_MAIL, function(ok)
if not ok then
return
end

timer.Remove(SEARCH_DEBOUNCE_TIMER)
localUI.mailDraft = createEmptyMailDraft()
localUI.mailTab = "sent"
Computer.ClearDropdownOverlay()
Computer.RebuildView("estafette")
end)

Computer.SetFeedbackHandler(Action.RESPOND_APPOINTMENT, function(ok)
if ok then
localUI.counterApptID = nil
localUI.counterDate = ""
localUI.counterNote = ""
end
end)

Computer.SetMailSearchListener(function(payload)
if not istable(payload) then
return
end

local query = isstring(payload.query) and payload.query or ""

if query ~= localUI.mailSearchLatestQuery then
return
end

localUI.mailSearchResults = istable(payload.results) and payload.results or {}
localUI.mailSearchHighlight = 1

if isfunction(activeSearchRebuildDropdown) and IsValid(activeSearchAnchor) then
activeSearchRebuildDropdown(localUI.mailSearchResults)
end
end)

hook.Add("Paradox_ReceiveVar", "ParadoxMRP:ComputerPersonalCharReset", function(name, value, ent, oldValue)
if ent ~= LocalPlayer() or name ~= "Player:charID" then
return
end

if istable(oldValue) and istable(value) and oldValue[1] == value[1] then
return
end

timer.Remove(SEARCH_DEBOUNCE_TIMER)
localUI.mailDraft = createEmptyMailDraft()
localUI.mailTab = "inbox"
localUI.mailSharedBox = "all"
localUI.mailFilterQuery = ""
localUI.selectedMailID = nil
localUI.mailSearchResults = {}
localUI.counterApptID = nil
localUI.counterDate = ""
localUI.counterNote = ""
localUI.selectedBulletinID = nil
localUI.selectedBulletinFallback = nil
localUI.selectedReportID = nil
localUI.selectedLeaveID = nil
end)

function Computer.OpenEstafetteMail(mailID)
local targetID = tonumber(mailID) or 0

if targetID > 0 then
localUI.selectedMailID = targetID
local mailData = State.cache[Request.MAIL_LIST]

if mailData and istable(mailData.mails) then
for _, m in ipairs(mailData.mails) do
if m.id == targetID then
if m.isSent then
localUI.mailTab = "sent"
elseif m.isShared then
localUI.mailTab = "shared"
localUI.mailSharedBox = m.mailboxKey ~= "" and m.mailboxKey or "all"
else
localUI.mailTab = "inbox"
end

break
end
end
else
localUI.mailTab = "inbox"
end
end

Computer.OpenApp("estafette")
Computer.RebuildView("estafette")
end

function Computer.OpenEstafetteAppointmentCompose()
local draft = createEmptyMailDraft()
draft.attachAppointment = true
localUI.mailDraft = draft
localUI.mailTab = "compose"
Computer.OpenApp("estafette")
Computer.RebuildView("estafette")
end

local function sendAppointmentResponse(apptID, responseCode, counterAt, counterNote)
local cleanAt = isstring(counterAt) and string.Trim(counterAt) or ""
local cleanNote = isstring(counterNote) and string.Trim(counterNote) or ""
local hasAt = cleanAt ~= ""
local hasNote = cleanNote ~= ""

return Computer.SendAction(Action.RESPOND_APPOINTMENT, function()
net.WriteUInt(apptID, 32)
net.WriteUInt(responseCode, 3)
net.WriteBool(hasAt)

if hasAt then
net.WriteString(cleanAt)
end

net.WriteBool(hasNote)

if hasNote then
net.WriteString(cleanNote)
end
end)
end

local function renderAppointmentCounterForm(card, appt, UIKit, sourceApp)
local S = UIKit.S
local padV = S(10)
local form = vgui.Create("DPanel", card)
form:Dock(TOP)
form:DockMargin(0, S(10), 0, 0)
form:DockPadding(S(12), padV, S(12), padV)
form.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.surface)
R.Outline(0, 0, w, h, 4, P.accent, 1)
end

local l1 = UIKit.WrappedText(form, "Nouvelle date et heure (JJ/MM/AAAA HH:MM)", "meta12", UIKit.Palette().muted)
l1:DockMargin(0, 0, 0, S(4))

local dateIn = UIKit.Input(form, "Ex. 23/12/2026 20:30", localUI.counterDate, false)
dateIn:Dock(TOP)
dateIn:DockMargin(0, 0, 0, S(8))
dateIn.Entry.OnValueChange = function(_, v)
localUI.counterDate = v
end

local l2 = UIKit.WrappedText(form, "Note / motif (optionnel)", "meta12", UIKit.Palette().muted)
l2:DockMargin(0, 0, 0, S(4))

local noteIn = UIKit.Input(form, "Précisez vos disponibilités...", localUI.counterNote, false)
noteIn:Dock(TOP)
noteIn:DockMargin(0, 0, 0, S(10))
noteIn.Entry.OnValueChange = function(_, v)
localUI.counterNote = v
end

local fActions = UIKit.Transparent(vgui.Create("DPanel", form))
fActions:Dock(TOP)
fActions:SetTall(S(38))

local sendProp = UIKit.Button(fActions, "Envoyer la proposition", "primary", function()
local proposedDate = string.Trim(dateIn:GetValue() or "")

if #proposedDate < 4 then
Computer.ShowToast(false, "Indiquez une nouvelle date (ex. 23/12/2026 20:30).")

return
end

sendAppointmentResponse(appt.id, ApptResp.COUNTER, proposedDate, noteIn:GetValue())
end)
sendProp:Dock(RIGHT)
sendProp:DockMargin(S(8), 0, 0, 0)

local cancelProp = UIKit.Button(fActions, "Annuler", "ghost", function()
localUI.counterApptID = nil
Computer.RebuildView(sourceApp)
end)
cancelProp:Dock(RIGHT)

attachAutoHeight(form, padV, padV)
end

local function renderAppointmentCard(parent, appt, UIKit, sourceApp)
if not istable(appt) then
return
end

local S = UIKit.S
local padV = S(12)
local tone, statusText = appointmentMeta(appt.status)
local isCounterOpen = localUI.counterApptID == appt.id

local card = vgui.Create("DPanel", parent)
card:Dock(TOP)
card:DockMargin(0, S(6), 0, S(8))
card:DockPadding(S(16), padV, S(14), padV)

card.Paint = function(_, w, h)
local P = UIKit.Palette()
local _, accentCol = UIKit.PillColor(tone)
R.Rect(0, 0, w, h, 4, P.raised)
R.Outline(0, 0, w, h, 4, P.border, 1)
surface.SetDrawColor(accentCol)
surface.DrawRect(0, 0, S(4), h)
end

local head = vgui.Create("DPanel", card)
head:Dock(TOP)
head:SetTall(S(28))
head:DockMargin(0, 0, 0, S(6))
head:SetPaintBackground(false)
head.paradoxSurface = "none"

local fontTitle = UI.GetFont("label14")
local fontMeta = UI.GetFont("meta12")
local fontMono = UI.GetFont("meta")
local cardTitle = "Rendez-vous Formation · " .. tostring(appt.trainingLabel or "Formation")

head.Paint = function(_, w, h)
local P = UIKit.Palette()
local pBg, pFg = UIKit.PillColor(tone)
local isz = S(16)
UI.Icon("calendar", 0, (h - isz) * 0.5, isz, pFg)
draw.SimpleText(cardTitle, fontTitle, isz + S(8), h * 0.5, P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

surface.SetFont(fontMeta)
local tw = surface.GetTextSize(statusText)
local pw = tw + S(18)
local ph = S(22)
R.Rect(w - pw, (h - ph) * 0.5, pw, ph, 2, pBg)
draw.SimpleText(statusText, fontMeta, w - pw * 0.5, h * 0.5, pFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local dateLine = "Créneau : " .. tostring(appt.scheduledAt or "À définir")

if isstring(appt.location) and appt.location ~= "" then
dateLine = dateLine .. "   ·   Lieu : " .. appt.location
end

local dateRow = vgui.Create("DPanel", card)
dateRow:Dock(TOP)
dateRow:SetTall(S(24))
dateRow:DockMargin(0, 0, 0, S(2))
dateRow:SetPaintBackground(false)
dateRow.paradoxSurface = "none"
dateRow.Paint = function(_, _, h)
draw.SimpleText(dateLine, fontMono, 0, h * 0.5, UIKit.Palette().accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local peopleLine = "Formateur : " .. tostring(appt.proposerName or "—")
.. "   ·   Candidat : " .. tostring(appt.targetName or "—")
local peopleLbl = UIKit.WrappedText(card, peopleLine, "meta12", UIKit.Palette().muted)
peopleLbl:DockMargin(0, 0, 0, S(4))

if isstring(appt.note) and appt.note ~= "" then
local noteLbl = UIKit.WrappedText(card, "Consignes : " .. appt.note, "body14", UIKit.Palette().text)
noteLbl:DockMargin(0, S(2), 0, S(6))
end

if appt.status == ApptStatus.COUNTERED and isstring(appt.counterAt) and appt.counterAt ~= "" then
local cPad = S(8)
local counterBox = vgui.Create("DPanel", card)
counterBox:Dock(TOP)
counterBox:DockMargin(0, S(4), 0, S(8))
counterBox:DockPadding(S(10), cPad, S(10), cPad)
counterBox.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 3, P.selected)
R.Outline(0, 0, w, h, 3, P.accent, 1)
end

local cTitle = UIKit.WrappedText(
counterBox,
"Nouvelle date proposée : " .. appt.counterAt,
"label14",
UIKit.Palette().accent
)
cTitle:DockMargin(0, 0, 0, S(2))

if isstring(appt.counterNote) and appt.counterNote ~= "" then
UIKit.WrappedText(counterBox, "Note : " .. appt.counterNote, "meta12", UIKit.Palette().text)
end

attachAutoHeight(counterBox, cPad, cPad)
elseif appt.status == ApptStatus.DECLINED and isstring(appt.counterNote) and appt.counterNote ~= "" then
local decLbl = UIKit.WrappedText(card, "Motif du refus : " .. appt.counterNote, "meta12", UIKit.Palette().muted)
decLbl:DockMargin(0, S(2), 0, S(6))
end

local hasActions = appt.canAccept or appt.canAcceptCounter or appt.canDecline or appt.canCounter
or sourceApp == "estafette" or (sourceApp == "cadence" and (appt.mailID or 0) > 0)

if hasActions then
local btnBar = UIKit.Transparent(vgui.Create("DPanel", card))
btnBar:Dock(TOP)
btnBar:SetTall(S(40))
btnBar:DockMargin(0, S(6), 0, 0)

if appt.canAccept then
local acceptBtn = UIKit.Button(btnBar, "Accepter", "primary", function()
sendAppointmentResponse(appt.id, ApptResp.ACCEPT)
end)
acceptBtn:Dock(LEFT)
acceptBtn:DockMargin(0, 0, S(8), 0)
end

if appt.canAcceptCounter then
local acceptNewBtn = UIKit.Button(btnBar, "Accepter la nouvelle date", "primary", function()
sendAppointmentResponse(appt.id, ApptResp.ACCEPT_COUNTER)
end)
acceptNewBtn:Dock(LEFT)
acceptNewBtn:DockMargin(0, 0, S(8), 0)
end

if appt.canDecline then
local declineBtn = UIKit.Button(btnBar, "Refuser", "danger", function()
sendAppointmentResponse(appt.id, ApptResp.DECLINE)
end)
declineBtn:Dock(LEFT)
declineBtn:DockMargin(0, 0, S(8), 0)
end

if appt.canCounter then
local counterBtn = UIKit.Button(btnBar, "Proposer une nouvelle date", "ghost", function()
if localUI.counterApptID == appt.id then
localUI.counterApptID = nil
else
localUI.counterApptID = appt.id
localUI.counterDate = appt.counterAt ~= "" and appt.counterAt or (appt.scheduledAt or "")
localUI.counterNote = ""
end

Computer.RebuildView(sourceApp)
end)
counterBtn:Dock(LEFT)
counterBtn:DockMargin(0, 0, S(8), 0)
end

if sourceApp == "estafette" then
local cadBtn = UIKit.Button(btnBar, "Voir dans Cadence", "ghost", function()
Computer.OpenApp("cadence")
end)
cadBtn:Dock(RIGHT)
elseif sourceApp == "cadence" and (appt.mailID or 0) > 0 then
local mailBtn = UIKit.Button(btnBar, "Voir le mail", "ghost", function()
Computer.OpenEstafetteMail(appt.mailID)
end)
mailBtn:Dock(RIGHT)
end
end

if isCounterOpen and appt.canCounter then
renderAppointmentCounterForm(card, appt, UIKit, sourceApp)
end

attachAutoHeight(card, padV, padV)
end

Apps.bivouac = function(parent, data, UIKit)
local session = State.session
local S = UIKit.S

UIKit.Header(parent, "BIVOUAC", "Espace personnel", "Actualiser", function()
Computer.RefreshApp("bivouac")
end)

local banner = vgui.Create("DPanel", parent)
banner:Dock(TOP)
banner:SetTall(S(92))
banner:DockMargin(0, 0, 0, S(12))

local fontName = UI.GetFont("title")
local fontSub = UI.GetFont("body14")
local fontMeta = UI.GetFont("meta12")
local unitSub = session.rankName .. " · " .. session.regimentName
local matLine = "MATRICULE " .. session.matricule .. "  /  " .. string.upper(session.factionLabel)
local emailLine = isstring(session.email) and session.email or ""

banner.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.surface)
R.Outline(0, 0, w, h, 4, P.border, 1)
surface.SetDrawColor(P.accent)
surface.DrawRect(0, 0, S(4), h)

UIKit.DrawCrest(session.regimentID, S(18), (h - S(54)) * 0.5, S(54))
draw.SimpleText(session.name, fontName, S(86), S(18), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(unitSub, fontSub, S(86), S(46), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(matLine, fontMeta, w - S(18), S(28), P.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

if emailLine ~= "" then
draw.SimpleText(emailLine, fontMeta, w - S(18), S(54), P.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end

local kpiRow = UIKit.Transparent(vgui.Create("DPanel", parent))
kpiRow:Dock(TOP)
kpiRow:SetTall(S(86))
kpiRow:DockMargin(0, 0, 0, S(12))

local d = data or {}
local unread = d.unreadMail or 0
local cards = {
UIKit.Card(kpiRow, "Portefeuille", Computer.FormatMoney(d.wallet or 0), "Solde personnel", "accent"),
UIKit.Card(kpiRow, "Estafette", tostring(unread), "Messages non lus", unread > 0 and "warning" or "success"),
UIKit.Card(kpiRow, "Plume", tostring(d.myReports or 0), "Rapports enregistrés", "accent"),
UIKit.Card(
kpiRow,
"Effectifs",
tostring(d.onlineCount or 0),
"En service · " .. session.factionLabel,
"success"
),
}

kpiRow.PerformLayout = function(_, w, h)
local gap = S(10)
local cw = math.floor((w - gap * 3) / 4)

for i, card in ipairs(cards) do
card:SetPos((i - 1) * (cw + gap), 0)
card:SetSize(cw, h)
end
end

local quickRow = UIKit.Transparent(vgui.Create("DPanel", parent))
quickRow:Dock(TOP)
quickRow:SetTall(S(44))
quickRow:DockMargin(0, 0, 0, S(12))

for _, id in ipairs({"matricule", "estafette", "cadence", "plume", "releve", "vigie", "tresor"}) do
local app = Computer.AppByID[id]

if app and Computer.CanAccessApp(session.roles, id) then
local b = UIKit.Button(quickRow, app.name, "ghost", function()
Computer.OpenApp(id)
end)
b:Dock(LEFT)
b:DockMargin(0, S(3), S(8), S(3))
end
end

local scroll = UIKit.Scroll(parent)
local bulletins = d.bulletins or {}

if #bulletins == 0 then
UIKit.Empty(scroll, data and "Aucune note de service récente." or "Chargement du tableau de bord...")

return
end

local fontBTitle = UI.GetFont("label14")
local fontBBody = UI.GetFont("body14")

for _, b in ipairs(bulletins) do
local card = vgui.Create("DPanel", scroll)
card:Dock(TOP)
card:SetTall(S(70))
card:DockMargin(0, 0, 0, S(8))

local metaStr = b.authorName .. " · " .. Computer.FormatDate(b.createdAt, true)

card.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.surface)
R.Outline(0, 0, w, h, 4, P.border, 1)

local barCol = b.urgency == "urgent" and P.danger or (b.urgency == "important" and P.warning or P.accent)
surface.SetDrawColor(barCol)
surface.DrawRect(0, 0, S(3), h)

draw.SimpleText(b.title, fontBTitle, S(14), S(12), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(b.body, fontBBody, S(14), S(36), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(metaStr, fontMeta, w - S(14), S(14), P.subtle, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end
end
end

Apps.matricule = function(parent, data, UIKit)
local session = State.session
local S = UIKit.S

UIKit.Header(parent, "MATRICULE", "Dossier individuel", "Actualiser", function()
Computer.RefreshApp("matricule")
end)

if not data then
UIKit.Empty(parent, "Chargement du dossier individuel...")

return
end

local left = vgui.Create("DPanel", parent)
left:Dock(LEFT)
left:SetWide(S(320))
left:DockMargin(0, 0, S(16), 0)
left:DockPadding(S(14), S(14), S(14), S(14))

left.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local previewBox = vgui.Create("DPanel", left)
previewBox:Dock(TOP)
previewBox:SetTall(S(146))
previewBox:DockMargin(0, 0, 0, S(10))
previewBox.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.input)
R.Outline(0, 0, w, h, 6, P.border, 1)

if ParadoxMRP.Ranks and ParadoxMRP.Ranks.DrawInsignia then
ParadoxMRP.Ranks.DrawInsignia(data.groupID, data.rankID, session.regimentID, w - S(54), S(10), S(44))
end
end

local preview = ParadoxMRP.UI.ModelPreview(
previewBox,
session.model,
S(14),
S(6),
S(136),
S(134),
{head = true, skin = session.skin}
)

if IsValid(preview) then
preview:SetMouseInputEnabled(false)
end

local infoFont = UI.GetFont("body14")
local metaFont = UI.GetFont("meta12")

local function addField(label, value, accentVal)
local row = vgui.Create("DPanel", left)
row:Dock(TOP)
row:SetTall(S(32))
row:DockMargin(0, 0, 0, S(3))
row:SetPaintBackground(false)
row.paradoxSurface = "none"
local upLabel = string.upper(label)
local valStr = tostring(value)
row.Paint = function(_, w, h)
local P = UIKit.Palette()
draw.SimpleText(upLabel, metaFont, 0, h * 0.5, P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(
valStr,
infoFont,
w,
h * 0.5,
accentVal and P.accent or P.text,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
surface.SetDrawColor(P.borderSoft)
surface.DrawRect(0, h - 1, w, 1)
end
end

local mailAddr = isstring(data.email) and data.email ~= "" and data.email or (session.email or "—")
addField("Nom", data.name)
addField("Matricule", data.matricule, true)
addField("Messagerie", mailAddr, true)
addField("Grade", data.rankShort .. " · " .. data.rankName)
addField("Régiment", session.regimentShort)
addField("Âge / Genre", tostring(data.age or 20) .. " ans · " .. tostring(data.sex or "homme"))
addField("Échelons", tostring(data.stepsDone or 0) .. " / " .. tostring(data.maxEchelon or 0))
addField("Solde", Computer.FormatMoney(data.wallet or 0))

if isstring(data.description) and data.description ~= "" then
local bio = UIKit.WrappedText(left, data.description, "meta12", UIKit.Palette().muted)
bio:DockMargin(0, S(8), 0, 0)
end

local right = UIKit.Transparent(vgui.Create("DPanel", parent))
right:Dock(FILL)

UIKit.Tabs(right, {
{key = "medals", label = "Décorations (" .. tostring(#(data.medals or {})) .. ")"},
{key = "certs", label = "Brevets (" .. tostring(#(data.certificates or {})) .. ")"},
{key = "history", label = "Historique MRBS"},
}, localUI.matriculeTab, function(k)
localUI.matriculeTab = k
Computer.RebuildView("matricule")
end)

local scroll = UIKit.Scroll(right)

if localUI.matriculeTab == "medals" then
local medals = data.medals or {}

if #medals == 0 then
UIKit.Empty(scroll, "Aucune décoration enregistrée sur ce matricule.")

return
end

for i, m in ipairs(medals) do
UIKit.TableRow(scroll, {
{frac = 0.65, text = m.title or m.id, bold = true},
{frac = 0.35, text = m.variant or "Titulaire", pill = true, tone = "accent"},
}, i % 2 == 0, false)
end
elseif localUI.matriculeTab == "certs" then
local certs = data.certificates or {}

if #certs == 0 then
UIKit.Empty(scroll, "Aucun brevet militaire enregistré.")

return
end

for i, c in ipairs(certs) do
UIKit.TableRow(scroll, {
{frac = 0.75, text = c.title or c.id, bold = true},
{frac = 0.25, text = "Validé", pill = true, tone = "success"},
}, i % 2 == 0, false)
end
else
local hist = data.history or {}

if #hist == 0 then
UIKit.Empty(scroll, "Aucune transition de grade archivée.")

return
end

UIKit.TableHeader(scroll, {
{frac = 0.18, label = "Date", sort = "desc"},
{frac = 0.24, label = "Transition"},
{frac = 0.18, label = "Type"},
{frac = 0.40, label = "Motif"},
})

for i, entry in ipairs(hist) do
UIKit.TableRow(scroll, {
{frac = 0.18, text = Computer.FormatDate(entry.createdAt), mono = true, muted = true},
{frac = 0.24, text = entry.fromShort .. " → " .. entry.toShort, bold = true, accent = true},
{frac = 0.18, text = entry.kind, pill = true, tone = "accent"},
{frac = 0.40, text = entry.reason ~= "" and entry.reason or "—", muted = true},
}, i % 2 == 0, false)
end
end
end

local function selectRecipientSuggestion(item)
if not istable(item) then
return
end

local draft = localUI.mailDraft
draft.selected = item
draft.recipientMode = item.isShared and MailMode.SHARED_BOX or MailMode.EMAIL
draft.targetStr = tostring(item.email or "")
draft.targetCharID = tonumber(item.charID) or 0
draft.isTargetShared = item.isShared == true
draft.searchQuery = draft.targetStr

if item.isShared then
draft.attachAppointment = false
end

Computer.ClearDropdownOverlay()
Computer.RebuildView("estafette")
end

local function showMailSearchDropdown(anchorWrap, results, UIKit)
local screen = Computer.GetScreenPanel()

if not IsValid(anchorWrap) or not IsValid(screen) then
return
end

local S = UIKit.S
local items = istable(results) and results or {}
local rowH = S(48)
local visibleRows = math.max(1, math.min(#items, 6))
local dropH = #items == 0 and S(54) or (visibleRows * rowH + S(8))

local drop = vgui.Create("DPanel", screen)
drop:DockPadding(S(4), S(4), S(4), S(4))
drop.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.window)
R.Outline(0, 0, w, h, 4, P.accent, 1)
end

local function syncDropdownPos()
if not IsValid(anchorWrap) or not anchorWrap:IsVisible() or not IsValid(screen) then
Computer.ClearDropdownOverlay()

return
end

local sx, sy = anchorWrap:LocalToScreen(0, anchorWrap:GetTall() + 2)
local lx, ly = screen:ScreenToLocal(sx, sy)
local aw = math.max(S(320), anchorWrap:GetWide())
local sw, sh = screen:GetWide(), screen:GetTall()
local clampedH = math.min(dropH, math.max(S(64), sh - ly - S(16)))
drop:SetPos(math.Clamp(lx, S(8), math.max(S(8), sw - aw - S(8))), ly)
drop:SetSize(aw, clampedH)
end

syncDropdownPos()
drop.Think = syncDropdownPos

Computer.SetDropdownOverlay(drop, anchorWrap)

if #items == 0 then
local emptyLbl = UIKit.WrappedText(
drop,
"Aucun militaire ou boîte commune trouvé pour cette recherche.",
"meta12",
UIKit.Palette().muted
)
emptyLbl:DockMargin(S(10), S(14), S(10), S(8))

return
end

local scroll = UIKit.Scroll(drop)
local fontEmail = UI.GetFont("meta")
local fontMeta = UI.GetFont("body14")
local fontBadge = UI.GetFont("meta12")

for idx, item in ipairs(items) do
local row = vgui.Create("DButton", scroll)
row:Dock(TOP)
row:SetTall(rowH)
row:DockMargin(0, 0, 0, 1)
row:SetText("")
row:SetCursor("hand")

local badgeLabel, badgeTone

if item.isShared then
badgeLabel, badgeTone = sharedKindBadge(item.sharedKind)
end

local emailStr = tostring(item.email or "")
local metaStr = tostring(item.displayMeta or item.name or "")

row.Paint = function(self, w, h)
local P = UIKit.Palette()
local highlighted = localUI.mailSearchHighlight == idx
local hovered = self:IsHovered()
local bg = (highlighted or hovered) and P.selected or P.surface
R.Rect(0, 0, w, h, 3, bg)

if highlighted then
surface.SetDrawColor(P.accent)
surface.DrawRect(0, 0, S(3), h)
end

local padX = S(12)
local compact = w < S(560)

if compact then
local leftX = padX

if item.online and not item.isShared then
R.Rect(leftX, S(11), S(7), S(7), 4, COL_ONLINE_DOT)
leftX = leftX + S(12)
end

draw.SimpleText(emailStr, fontEmail, leftX, S(14), P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if badgeLabel then
local pBg, pFg = UIKit.PillColor(badgeTone)
surface.SetFont(fontBadge)
local bw = surface.GetTextSize(badgeLabel) + S(12)
R.Rect(w - bw - padX, S(5), bw, S(18), 2, pBg)
draw.SimpleText(
badgeLabel,
fontBadge,
w - bw * 0.5 - padX,
S(14),
pFg,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

draw.SimpleText(metaStr, fontBadge, padX, h - S(13), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return
end

local splitX = math.floor(w * 0.42)
local leftX = padX

if item.online and not item.isShared then
R.Rect(leftX, math.floor((h - S(7)) * 0.5), S(7), S(7), 4, COL_ONLINE_DOT)
leftX = leftX + S(13)
end

if badgeLabel then
draw.SimpleText(
emailStr,
fontEmail,
leftX,
h * 0.5 - S(8),
P.accent,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
local pBg, pFg = UIKit.PillColor(badgeTone)
surface.SetFont(fontBadge)
local bw = surface.GetTextSize(badgeLabel) + S(12)
R.Rect(leftX, h * 0.5 + S(2), bw, S(17), 2, pBg)
draw.SimpleText(
badgeLabel,
fontBadge,
leftX + bw * 0.5,
h * 0.5 + S(10),
pFg,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
else
draw.SimpleText(emailStr, fontEmail, leftX, h * 0.5, P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

draw.SimpleText(metaStr, fontMeta, splitX + S(10), h * 0.5, P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

row.DoClick = function()
selectRecipientSuggestion(item)
end
end
end

local function renderComposeAppointmentSection(form, data, draft, UIKit)
local S = UIKit.S
local toggleBtn = vgui.Create("DButton", form)
toggleBtn:Dock(TOP)
toggleBtn:SetTall(S(42))
toggleBtn:DockMargin(0, 0, 0, S(8))
toggleBtn:SetText("")
toggleBtn:SetCursor("hand")

local fontLbl = UI.GetFont("label14")
local fontBadge = UI.GetFont("meta12")

toggleBtn.Paint = function(self, w, h)
local P = UIKit.Palette()
local active = draft.attachAppointment == true
local bg = active and P.selected or (self:IsHovered() and P.hover or P.surface)
R.Rect(0, 0, w, h, 4, bg)
R.Outline(0, 0, w, h, 4, active and P.accent or P.border, 1)

local cbSz = S(18)
local cbY = math.floor((h - cbSz) * 0.5)
R.Rect(S(12), cbY, cbSz, cbSz, 2, active and P.accent or P.input)
R.Outline(S(12), cbY, cbSz, cbSz, 2, active and P.accent or P.border, 1)

if active then
UI.Icon("check", S(14), cbY + S(2), cbSz - S(4), P.accentText)
end

local isz = S(16)
UI.Icon("calendar", S(40), (h - isz) * 0.5, isz, active and P.accent or P.muted)
draw.SimpleText(
"Joindre un rendez-vous formation",
fontLbl,
S(64),
h * 0.5,
active and P.text or P.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)

local tag = active and "ACTIVÉ" or "OPTIONNEL"
local pBg, pFg = UIKit.PillColor(active and "accent" or "muted")
surface.SetFont(fontBadge)
local tw = surface.GetTextSize(tag) + S(16)
R.Rect(w - tw - S(12), (h - S(22)) * 0.5, tw, S(22), 2, pBg)
draw.SimpleText(tag, fontBadge, w - tw * 0.5 - S(12), h * 0.5, pFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

toggleBtn.DoClick = function()
draft.attachAppointment = not draft.attachAppointment
Computer.RebuildView("estafette")
end

if not draft.attachAppointment then
return
end

local padV = S(12)
local apptBox = vgui.Create("DPanel", form)
apptBox:Dock(TOP)
apptBox:DockMargin(0, 0, 0, S(12))
apptBox:DockPadding(S(14), padV, S(14), padV)
apptBox.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.surface)
R.Outline(0, 0, w, h, 4, P.accent, 1)
surface.SetDrawColor(P.accent)
surface.DrawRect(0, 0, S(3), h)
end

local presets = data.trainingPresets or {}
local trainInput

if #presets > 0 then
local lPre = UIKit.WrappedText(apptBox, "Formation (sélection rapide)", "meta12", UIKit.Palette().muted)
lPre:DockMargin(0, 0, 0, S(4))

local presetOpts = {{label = "Choisir une formation ou saisir librement ci-dessous...", value = ""}}
local selIdx = 1

for i, label in ipairs(presets) do
presetOpts[#presetOpts + 1] = {label = label, value = label}

if label == draft.apptTraining then
selIdx = i + 1
end
end

local preCombo = UIKit.Combo(apptBox, presetOpts, selIdx, function(v)
if isstring(v) and v ~= "" then
draft.apptTraining = v

if IsValid(trainInput) then
trainInput:SetValue(v)
end
end
end)
preCombo:Dock(TOP)
preCombo:DockMargin(0, 0, 0, S(8))
end

local lTrain = UIKit.WrappedText(apptBox, "Intitulé de la formation", "meta12", UIKit.Palette().muted)
lTrain:DockMargin(0, 0, 0, S(4))
trainInput = UIKit.Input(apptBox, "Ex. Tireur de Précision (FR-F2)", draft.apptTraining, false)
trainInput:Dock(TOP)
trainInput:DockMargin(0, 0, 0, S(8))
trainInput.Entry.OnValueChange = function(_, v)
draft.apptTraining = v
end

local splitRow = UIKit.Transparent(vgui.Create("DPanel", apptBox))
splitRow:Dock(TOP)
splitRow:SetTall(S(64))
splitRow:DockMargin(0, 0, 0, S(8))

local leftCol = UIKit.Transparent(vgui.Create("DPanel", splitRow))
local lDate = UIKit.WrappedText(leftCol, "Date et heure (JJ/MM/AAAA HH:MM)", "meta12", UIKit.Palette().muted)
lDate:DockMargin(0, 0, 0, S(4))
local dateIn = UIKit.Input(leftCol, "Ex. 22/12/2026 21:00", draft.apptDate, false)
dateIn:Dock(TOP)
dateIn.Entry.OnValueChange = function(_, v)
draft.apptDate = v
end

local rightCol = UIKit.Transparent(vgui.Create("DPanel", splitRow))
local lLoc = UIKit.WrappedText(rightCol, "Lieu", "meta12", UIKit.Palette().muted)
lLoc:DockMargin(0, 0, 0, S(4))
local locIn = UIKit.Input(rightCol, "Ex. Stand de tir / Salle d'instruction", draft.apptLocation, false)
locIn:Dock(TOP)
locIn.Entry.OnValueChange = function(_, v)
draft.apptLocation = v
end

splitRow.PerformLayout = function(_, w, h)
local gap = S(10)
local half = math.floor((w - gap) * 0.5)
leftCol:SetPos(0, 0)
leftCol:SetSize(half, h)
rightCol:SetPos(half + gap, 0)
rightCol:SetSize(w - half - gap, h)
end

local lNote = UIKit.WrappedText(apptBox, "Note / consignes (optionnel)", "meta12", UIKit.Palette().muted)
lNote:DockMargin(0, 0, 0, S(4))
local noteIn = UIKit.Input(apptBox, "Équipement requis, tenue, consignes...", draft.apptNote, true, S(68))
noteIn:Dock(TOP)
noteIn.Entry.OnValueChange = function(_, v)
draft.apptNote = v
end

attachAutoHeight(apptBox, padV, padV)
end

local function submitMailDraft(draft, canPropose)
local mode = draft.recipientMode
local targetStr = draft.targetStr
local targetCharID = draft.targetCharID
local isSharedTarget = draft.isTargetShared

if not draft.selected then
local rawAddr = string.lower(string.Trim(draft.searchQuery or ""))

if rawAddr ~= "" and string.find(rawAddr, "@", 1, true) then
local sharedMb = Computer.GetSharedMailbox(rawAddr)
mode = sharedMb and MailMode.SHARED_BOX or MailMode.EMAIL
targetStr = rawAddr
isSharedTarget = sharedMb ~= nil
elseif mode == MailMode.CHARACTER_ID and targetCharID > 0 then
isSharedTarget = false
else
Computer.ShowToast(false, "Sélectionnez un destinataire ou saisissez une adresse mail valide.")

return
end
end

local subj = string.Trim(draft.subject or "")
local body = string.Trim(draft.body or "")

if #subj < 2 then
Computer.ShowToast(false, "L'objet doit contenir au moins 2 caractères.")

return
end

if #body < 1 then
Computer.ShowToast(false, "Rédigez le contenu du message.")

return
end

local hasAppointment = canPropose and draft.attachAppointment and not isSharedTarget
and mode ~= MailMode.SHARED_BOX and mode ~= MailMode.REGIMENT
local trainLabel = string.Trim(draft.apptTraining or "")
local schedAt = string.Trim(draft.apptDate or "")
local locStr = string.Trim(draft.apptLocation or "")
local noteStr = string.Trim(draft.apptNote or "")

if hasAppointment then
if #trainLabel < 2 then
Computer.ShowToast(false, "Indiquez l'intitulé de la formation (2 caractères min.).")

return
end

if #schedAt < 4 then
Computer.ShowToast(false, "Indiquez la date et l'heure du rendez-vous.")

return
end
end

local hasReply = draft.hasReplyContext == true and (draft.replyToMailID or 0) > 0

Computer.SendAction(Action.SEND_MAIL, function()
net.WriteUInt(mode, 3)

if mode == MailMode.CHARACTER_ID then
net.WriteUInt(targetCharID, 32)
else
net.WriteString(targetStr)
end

net.WriteString(subj)
net.WriteString(body)
net.WriteBool(hasReply)

if hasReply then
net.WriteUInt(draft.replyToMailID, 32)
net.WriteString(draft.fromMailboxKey or "")
end

net.WriteBool(hasAppointment)

if hasAppointment then
net.WriteString(trainLabel)
net.WriteString(schedAt)
net.WriteString(locStr)
net.WriteString(noteStr)
end
end)
end

local function renderEstafetteCompose(parent, data, UIKit)
local S = UIKit.S
local draft = localUI.mailDraft
local session = State.session
local form = UIKit.Scroll(parent)
local canPropose = (data.canProposeAppointment == true)
or (session ~= nil and session.canProposeAppointment == true)

if draft.fromMailboxKey ~= "" then
local ctxBar = vgui.Create("DPanel", form)
ctxBar:Dock(TOP)
ctxBar:SetTall(S(40))
ctxBar:DockMargin(0, 0, 0, S(10))
ctxBar:DockPadding(S(12), S(4), S(10), S(4))
local ctxText = "Réponse au nom de la boîte commune : " .. draft.fromMailboxKey
local fontMeta = UI.GetFont("meta12")

ctxBar.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.selected)
R.Outline(0, 0, w, h, 4, P.accent, 1)
draw.SimpleText(ctxText, fontMeta, S(12), h * 0.5, P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local clearBoxBtn = UIKit.Button(ctxBar, "Envoyer en perso", "ghost", function()
draft.fromMailboxKey = ""
draft.hasReplyContext = false
draft.replyToMailID = 0
Computer.RebuildView("estafette")
end)
clearBoxBtn:Dock(RIGHT)
end

local lblTo = UIKit.WrappedText(
form,
"Destinataire (mail, nom, prénom, grade, régiment, métier ou boîte commune)",
"label14"
)
lblTo:DockMargin(0, S(2), 0, S(6))

local selBar

if draft.selected then
local sel = draft.selected
selBar = vgui.Create("DPanel", form)
selBar:Dock(TOP)
selBar:SetTall(S(46))
selBar:DockMargin(0, 0, 0, S(8))
selBar:DockPadding(S(12), S(4), S(8), S(4))

local fontEmail = UI.GetFont("meta")
local fontMeta = UI.GetFont("meta12")
local selEmail = tostring(sel.email or draft.targetStr)
local selMeta = tostring(sel.displayMeta or sel.name or "")
local badgeText, badgeTone

if sel.isShared then
badgeText, badgeTone = sharedKindBadge(sel.sharedKind)
end

selBar.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.selected)
R.Outline(0, 0, w, h, 4, P.accent, 1)

local tx = S(12)

if badgeText then
local pBg, pFg = UIKit.PillColor(badgeTone)
surface.SetFont(fontMeta)
local bw = surface.GetTextSize(badgeText) + S(14)
R.Rect(tx, (h - S(22)) * 0.5, bw, S(22), 2, pBg)
draw.SimpleText(badgeText, fontMeta, tx + bw * 0.5, h * 0.5, pFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
tx = tx + bw + S(10)
end

draw.SimpleText(selEmail, fontEmail, tx, h * 0.5 - S(8), P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if selMeta ~= "" then
draw.SimpleText(selMeta, fontMeta, tx, h * 0.5 + S(9), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local clearSel = UIKit.Button(selBar, "Changer", "ghost", function()
draft.selected = nil
draft.targetStr = ""
draft.targetCharID = 0
draft.isTargetShared = false
draft.searchQuery = ""
Computer.RebuildView("estafette")
end, S(96))
clearSel:Dock(RIGHT)
clearSel:DockMargin(S(8), S(2), 0, S(2))
end

local searchBox
local function triggerMailSearch(rawText)
local clean = Computer.CleanText(rawText or "", 64, false)
localUI.mailSearchLatestQuery = clean
Computer.RequestMailSearch(clean)
end

searchBox = UIKit.SearchBox(
form,
"Tapez une adresse, un nom, un grade, un régiment ou « formateur »...",
draft.searchQuery,
function(val)
draft.searchQuery = val

if draft.selected and val ~= draft.selected.email then
draft.selected = nil
draft.isTargetShared = false

if IsValid(selBar) then
selBar:SetVisible(false)
end
end

timer.Create(SEARCH_DEBOUNCE_TIMER, SEARCH_DEBOUNCE_SECONDS, 1, function()
if IsValid(searchBox) then
triggerMailSearch(draft.searchQuery)
end
end)
end
)
searchBox:Dock(TOP)
searchBox:DockMargin(0, 0, 0, S(8))

activeSearchAnchor = searchBox
activeSearchRebuildDropdown = function(results)
showMailSearchDropdown(searchBox, results, UIKit)
end

searchBox.Entry.OnGetFocus = function()
if #localUI.mailSearchResults > 0 then
showMailSearchDropdown(searchBox, localUI.mailSearchResults, UIKit)
end

triggerMailSearch(draft.searchQuery)
end

searchBox.Entry.OnKeyCodeTyped = function(_, code)
if not Computer.HasDropdownOverlay() then
return
end

local list = localUI.mailSearchResults

if code == KEY_DOWN and #list > 0 then
localUI.mailSearchHighlight = (localUI.mailSearchHighlight % #list) + 1

return true
end

if code == KEY_UP and #list > 0 then
localUI.mailSearchHighlight = ((localUI.mailSearchHighlight - 2) % #list) + 1

return true
end

if code == KEY_ENTER and #list > 0 then
local chosen = list[localUI.mailSearchHighlight] or list[1]

if chosen then
selectRecipientSuggestion(chosen)

return true
end
end

if code == KEY_ESCAPE then
Computer.ClearDropdownOverlay()
Computer.ConsumeEscapePress()

return true
end
end

local allBoxes = data.allSharedMailboxes or {}

if #allBoxes > 0 then
local quickBoxOpts = {
{label = "Accès rapide : écrire à une boîte commune de la faction...", value = nil},
}

for _, mb in ipairs(allBoxes) do
local kindTag = SHARED_KIND_LABELS[mb.kind] or "BOÎTE"
quickBoxOpts[#quickBoxOpts + 1] = {
label = "[" .. kindTag .. "] " .. mb.email .. " — " .. mb.label,
value = mb,
}
end

local quickCombo = UIKit.Combo(form, quickBoxOpts, 1, function(mb)
if not istable(mb) then
return
end

selectRecipientSuggestion({
email = mb.email,
isShared = true,
sharedKind = mb.kind,
displayMeta = mb.displayMeta,
charID = 0,
name = mb.label,
mailboxKey = mb.key,
})
end)
quickCombo:Dock(TOP)
quickCombo:DockMargin(0, 0, 0, S(10))
end

local lblSub = UIKit.WrappedText(form, "Objet", "label14")
lblSub:DockMargin(0, S(2), 0, S(4))

local subInput = UIKit.Input(form, "Objet du courrier...", draft.subject, false)
subInput:Dock(TOP)
subInput:DockMargin(0, 0, 0, S(10))
subInput.Entry.OnValueChange = function(_, v)
draft.subject = v
end

local lblBody = UIKit.WrappedText(form, "Message", "label14")
lblBody:DockMargin(0, S(2), 0, S(4))

local bodyInput = UIKit.Input(form, "Rédigez votre message...", draft.body, true, S(140))
bodyInput:Dock(TOP)
bodyInput:DockMargin(0, 0, 0, S(12))
bodyInput.Entry.OnValueChange = function(_, v)
draft.body = v
end

local showApptOption = canPropose and not draft.isTargetShared

if showApptOption then
renderComposeAppointmentSection(form, data, draft, UIKit)
end

local actions = UIKit.Transparent(vgui.Create("DPanel", form))
actions:Dock(TOP)
actions:SetTall(S(46))
actions:DockMargin(0, S(4), 0, S(12))

local resetBtn = UIKit.Button(actions, "Effacer le brouillon", "ghost", function()
timer.Remove(SEARCH_DEBOUNCE_TIMER)
localUI.mailDraft = createEmptyMailDraft()
Computer.ClearDropdownOverlay()
Computer.RebuildView("estafette")
end)
resetBtn:Dock(LEFT)

local sendLabel = (showApptOption and draft.attachAppointment)
and "ENVOYER AVEC RDV →"
or "ENVOYER LE MESSAGE →"

local sendBtn = UIKit.Button(actions, sendLabel, "primary", function()
submitMailDraft(draft, canPropose)
end)
sendBtn:Dock(RIGHT)
end

local function renderSharedEmptyState(parent, UIKit)
local S = UIKit.S
local padV = S(20)
local emptyCard = vgui.Create("DPanel", parent)
emptyCard:Dock(TOP)
emptyCard:DockPadding(S(20), padV, S(20), padV)
emptyCard.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local t1 = UIKit.WrappedText(emptyCard, "Aucune boîte commune administrée", "title")
t1:DockMargin(0, 0, 0, S(8))

local t2 = UIKit.WrappedText(
emptyCard,
"Votre profil actuel ne dispose pas d'accès en réception à une boîte commune "
.. "(Formateurs, Chef de régiment ou État-Major). Vous pouvez néanmoins écrire "
.. "à toutes les boîtes communes de votre faction via l'onglet « + Nouveau mail ».",
"body14",
UIKit.Palette().muted
)
t2:DockMargin(0, 0, 0, S(14))

local actRow = UIKit.Transparent(vgui.Create("DPanel", emptyCard))
actRow:Dock(TOP)
actRow:SetTall(S(44))

local writeBtn = UIKit.Button(actRow, "ÉCRIRE À UNE BOÎTE COMMUNE →", "primary", function()
localUI.mailTab = "compose"
Computer.RebuildView("estafette")
end)
writeBtn:Dock(LEFT)

attachAutoHeight(emptyCard, padV, padV)
end

local function renderSharedMailboxBar(parent, accessibleBoxes, sharedUnclaimed, UIKit)
local S = UIKit.S
local subRow = UIKit.Transparent(vgui.Create("DPanel", parent))
subRow:Dock(TOP)
subRow:SetTall(S(36))
subRow:DockMargin(0, 0, 0, S(10))

local subScroll = vgui.Create("DHorizontalScroller", subRow)
subScroll:Dock(FILL)
subScroll:SetOverlap(-S(6))

local fontChip = UI.GetFont("meta12")

local function addBoxChip(key, label, count, tone)
local active = localUI.mailSharedBox == key
local fullText = count > 0 and (label .. " (" .. count .. ")") or label
surface.SetFont(fontChip)
local cw = math.max(S(88), surface.GetTextSize(fullText) + S(24))

local chip = vgui.Create("DButton")
chip:SetSize(cw, S(32))
chip:SetText("")
chip:SetCursor("hand")

chip.Paint = function(self, w, h)
local P = UIKit.Palette()
local _, accentCol = UIKit.PillColor(tone or "accent")
local bg = active and P.selected or (self:IsHovered() and P.hover or P.surface)
R.Rect(0, 0, w, h, 3, bg)
R.Outline(0, 0, w, h, 3, active and accentCol or P.border, 1)
draw.SimpleText(
fullText,
fontChip,
w * 0.5,
h * 0.5,
active and P.text or P.muted,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

chip.DoClick = function()
localUI.mailSharedBox = key
Computer.RebuildView("estafette")
end

subScroll:AddPanel(chip)
end

addBoxChip("all", "Toutes", sharedUnclaimed, "accent")

for _, mb in ipairs(accessibleBoxes) do
local _, tone = sharedKindBadge(mb.kind)
addBoxChip(mb.key, mb.label, mb.unclaimedCount or 0, tone)
end
end

local function getFolderEmptyMessage()
if localUI.mailTab == "inbox" then
return "Votre boîte personnelle est vide."
end

if localUI.mailTab == "shared" then
return "Aucun message dans cette boîte commune."
end

if localUI.mailTab == "sent" then
return "Aucun message envoyé."
end

return "Aucun message dans ce dossier."
end

local function filterMailsForCurrentTab(mails, query)
local needle = string.lower(string.Trim(query or ""))
local filtered = {}

for _, m in ipairs(mails) do
local tabMatch = false

if localUI.mailTab == "sent" then
tabMatch = m.isSent == true
elseif localUI.mailTab == "shared" then
tabMatch = m.isShared == true and not m.isSent
and (localUI.mailSharedBox == "all" or m.mailboxKey == localUI.mailSharedBox)
else
tabMatch = not m.isSent and not m.isShared
end

if tabMatch then
local txtOk = needle == ""
or string.find(string.lower(m.subject or ""), needle, 1, true)
or string.find(string.lower(m.senderName or ""), needle, 1, true)
or string.find(string.lower(m.senderEmail or ""), needle, 1, true)
or string.find(string.lower(m.recipientName or ""), needle, 1, true)
or string.find(string.lower(m.mailboxLabel or ""), needle, 1, true)

if txtOk then
filtered[#filtered + 1] = m
end
end
end

return filtered
end

local function canDeleteMail(mail, session)
if not session or mail.isSent then
return false
end

if mail.recipientCharID == session.charID then
return true
end

if not mail.isShared then
return false
end

if mail.claimedByCharID == session.charID then
return true
end

local roles = session.roles

return roles ~= nil and (roles.chief == true or roles.staff == true or roles.admin == true)
end

local function openReplyComposer(selectedMail)
local draft = createEmptyMailDraft()
local hasEmail = isstring(selectedMail.senderEmail) and selectedMail.senderEmail ~= ""
draft.recipientMode = hasEmail and MailMode.EMAIL or MailMode.CHARACTER_ID
draft.targetStr = hasEmail and selectedMail.senderEmail or ""
draft.targetCharID = selectedMail.senderCharID
draft.isTargetShared = false
draft.searchQuery = hasEmail and selectedMail.senderEmail or selectedMail.senderName
draft.selected = {
email = hasEmail and selectedMail.senderEmail or selectedMail.senderName,
isShared = false,
sharedKind = "",
displayMeta = selectedMail.senderName,
charID = selectedMail.senderCharID,
name = selectedMail.senderName,
}
local subj = tostring(selectedMail.subject or "")
draft.subject = string.sub(subj, 1, 4) == "Re: " and subj or ("Re: " .. subj)
draft.hasReplyContext = true
draft.replyToMailID = selectedMail.id
draft.fromMailboxKey = selectedMail.isShared and selectedMail.mailboxKey or ""
localUI.mailDraft = draft
localUI.mailTab = "compose"
Computer.RebuildView("estafette")
end

local function renderMailReader(reader, selectedMail, UIKit)
reader:Clear()

if not selectedMail then
UIKit.Empty(reader, getFolderEmptyMessage())

return
end

local S = UIKit.S
local session = State.session
local fontItem = UI.GetFont("label14")
local fontMeta = UI.GetFont("meta12")
local fontSubj = UI.GetFont("title")

local rHead = vgui.Create("DPanel", reader)
rHead:Dock(TOP)
rHead:SetTall(S(64))
rHead:DockMargin(0, 0, 0, S(10))
rHead:SetPaintBackground(false)
rHead.paradoxSurface = "none"

local fromStr = selectedMail.senderName
.. (selectedMail.senderEmail ~= "" and (" <" .. selectedMail.senderEmail .. ">") or "")
local toStr = selectedMail.recipientName
.. (selectedMail.recipientEmail ~= "" and (" <" .. selectedMail.recipientEmail .. ">") or "")
local line1 = "De " .. fromStr .. "  →  " .. toStr
local dateFull = Computer.FormatDate(selectedMail.createdAt, true)

rHead.Paint = function(_, w, h)
local P = UIKit.Palette()
draw.SimpleText(selectedMail.subject, fontSubj, 0, S(2), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(dateFull, fontMeta, w, S(6), P.subtle, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
draw.SimpleText(line1, fontMeta, 0, S(36), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
surface.SetDrawColor(P.border)
surface.DrawRect(0, h - 1, w, 1)
end

if selectedMail.isShared and not selectedMail.isSent then
local claimedID = selectedMail.claimedByCharID or 0
local claimedByMe = session ~= nil and claimedID == session.charID
local canForceRelease = session ~= nil and session.roles
and (session.roles.admin == true or session.roles.staff == true)
local claimTone = claimedID == 0 and "warning" or (claimedByMe and "success" or "accent")
local boxName = selectedMail.mailboxLabel ~= "" and selectedMail.mailboxLabel or selectedMail.mailboxKey
local claimMsg = claimedID == 0
and ("Non pris en charge  ·  " .. boxName)
or (claimedByMe and "✓ Pris en charge par vous" or ("Pris en charge par " .. selectedMail.claimedByName))

local claimBar = vgui.Create("DPanel", reader)
claimBar:Dock(TOP)
claimBar:SetTall(S(46))
claimBar:DockMargin(0, 0, 0, S(10))
claimBar:DockPadding(S(12), S(4), S(8), S(4))

claimBar.Paint = function(_, w, h)
local pBg, pFg = UIKit.PillColor(claimTone)
R.Rect(0, 0, w, h, 4, pBg)
R.Outline(0, 0, w, h, 4, pFg, 1)
draw.SimpleText(claimMsg, fontItem, S(12), h * 0.5, pFg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

if claimedID == 0 then
local claimBtn = UIKit.Button(claimBar, "Prendre en charge", "primary", function()
Computer.SendAction(Action.CLAIM_SHARED_MAIL, function()
net.WriteUInt(selectedMail.id, 32)
net.WriteBool(false)
end)
end)
claimBtn:Dock(RIGHT)
elseif claimedByMe or canForceRelease then
local releaseBtn = UIKit.Button(claimBar, "Libérer", "ghost", function()
Computer.SendAction(Action.CLAIM_SHARED_MAIL, function()
net.WriteUInt(selectedMail.id, 32)
net.WriteBool(true)
end)
end)
releaseBtn:Dock(RIGHT)
end
end

local rFoot = UIKit.Transparent(vgui.Create("DPanel", reader))
rFoot:Dock(BOTTOM)
rFoot:SetTall(S(42))
rFoot:DockMargin(0, S(10), 0, 0)

if not selectedMail.isSent then
if selectedMail.senderCharID > 0 and (not session or selectedMail.senderCharID ~= session.charID) then
local replyBtn = UIKit.Button(rFoot, "Répondre", "primary", function()
openReplyComposer(selectedMail)
end)
replyBtn:Dock(LEFT)
replyBtn:DockMargin(0, 0, S(8), 0)
end

if canDeleteMail(selectedMail, session) then
local delBtn = UIKit.Button(rFoot, "Supprimer", "danger", function()
Computer.SendAction(Action.DELETE_MAIL, function()
net.WriteUInt(selectedMail.id, 32)
end)
end)
delBtn:Dock(RIGHT)
end
end

local rScroll = UIKit.Scroll(reader)
local bodyLbl = UIKit.WrappedText(rScroll, selectedMail.body, "body14")
bodyLbl:DockMargin(0, 0, 0, S(10))

if istable(selectedMail.appointment) then
renderAppointmentCard(rScroll, selectedMail.appointment, UIKit, "estafette")
end
end

local function renderMailListItem(listScroll, m, isSel, UIKit, onSelect)
local S = UIKit.S
local session = State.session
local fontItem = UI.GetFont("label14")
local fontMeta = UI.GetFont("meta12")
local isPersonalIn = not m.isSent and not m.isShared and session and m.recipientCharID == session.charID
local unread = isPersonalIn and not m.isRead
local unclaimed = m.isShared and not m.isSent and (m.claimedByCharID or 0) == 0
local party = m.isSent and ("À " .. m.recipientName) or m.senderName
local dateStr = Computer.FormatDate(m.createdAt)
local hasAppt = istable(m.appointment)
local statusSub = ""
local statusSubTone = "muted"

if m.isShared and not m.isSent then
if (m.claimedByCharID or 0) > 0 then
statusSub = "✓ " .. m.claimedByName
statusSubTone = "success"
else
statusSub = "Non pris en charge · " .. (m.mailboxLabel ~= "" and m.mailboxLabel or m.mailboxKey)
statusSubTone = "warning"
end
elseif hasAppt then
local aTone, aLabel = appointmentMeta(m.appointment.status)
statusSub = "RDV · " .. aLabel
statusSubTone = aTone
end

local item = vgui.Create("DButton", listScroll)
item:Dock(TOP)
item:SetTall(statusSub ~= "" and S(78) or S(64))
item:DockMargin(0, 0, 0, S(6))
item:SetText("")
item:SetCursor("hand")

item.Paint = function(self, w, h)
local P = UIKit.Palette()
local bg = isSel and P.selected or (self:IsHovered() and P.hover or P.surface)
R.Rect(0, 0, w, h, 4, bg)
R.Outline(0, 0, w, h, 4, isSel and P.accent or P.border, 1)

if isSel then
surface.SetDrawColor(P.accent)
surface.DrawRect(0, 0, S(3), h)
end

local dotCol = unread and P.accent or (unclaimed and P.warning or nil)

if dotCol then
R.Rect(S(10), S(16), S(7), S(7), 4, dotCol)
end

local leftX = dotCol and S(24) or S(12)
draw.SimpleText(m.subject, fontItem, leftX, S(11), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(party, fontMeta, leftX, S(35), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(dateStr, fontMeta, w - S(10), S(35), P.subtle, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

if statusSub ~= "" then
local _, fg = UIKit.PillColor(statusSubTone)
draw.SimpleText(statusSub, fontMeta, leftX, S(54), fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

if hasAppt then
local isz = S(13)
UI.Icon("calendar", w - S(10) - isz, S(12), isz, P.accent)
end
end

item.DoClick = function()
if isPersonalIn and not m.isRead then
m.isRead = true
Computer.SendAction(Action.MARK_MAIL_READ, function()
net.WriteUInt(m.id, 32)
end)
end

onSelect(m)
end
end

Apps.estafette = function(parent, data, UIKit)
local S = UIKit.S
local session = State.session
local selfEmail = data and data.selfEmail or (session and session.email or "")
local selfMat = data and data.selfMatricule or (session and session.matricule or "")
local headerSub = selfEmail ~= "" and (selfEmail .. " · " .. selfMat) or "Courrier interne"

UIKit.Header(parent, "ESTAFETTE", headerSub, "+ NOUVEAU MAIL →", function()
localUI.mailTab = "compose"
Computer.RebuildView("estafette")
end)

local mails = data and data.mails or {}
local personalUnread = 0
local sharedUnclaimed = 0

for _, m in ipairs(mails) do
if not m.isSent then
if m.isShared then
if (m.claimedByCharID or 0) == 0 then
sharedUnclaimed = sharedUnclaimed + 1
end
elseif session and m.recipientCharID == session.charID and not m.isRead then
personalUnread = personalUnread + 1
end
end
end

local inboxLbl = personalUnread > 0 and ("Boîte perso (" .. personalUnread .. ")") or "Boîte perso"
local sharedLbl = sharedUnclaimed > 0 and ("Boîtes communes (" .. sharedUnclaimed .. ")") or "Boîtes communes"

UIKit.Tabs(parent, {
{key = "inbox", label = inboxLbl},
{key = "shared", label = sharedLbl},
{key = "sent", label = "Envoyés"},
{key = "compose", label = "+ Nouveau mail"},
}, localUI.mailTab, function(k)
localUI.mailTab = k
Computer.ClearDropdownOverlay()
Computer.RebuildView("estafette")
end)

if not data then
UIKit.Empty(parent, "Chargement de la messagerie...")

return
end

if localUI.mailTab == "compose" then
renderEstafetteCompose(parent, data, UIKit)

return
end

local accessibleBoxes = data.sharedMailboxes or {}

if localUI.mailTab == "shared" then
if #accessibleBoxes == 0 then
renderSharedEmptyState(parent, UIKit)

return
end

renderSharedMailboxBar(parent, accessibleBoxes, sharedUnclaimed, UIKit)
end

local split = UIKit.Transparent(vgui.Create("DPanel", parent))
split:Dock(FILL)

local listPane = UIKit.Transparent(vgui.Create("DPanel", split))
listPane:Dock(LEFT)
listPane:SetWide(S(320))
listPane:DockMargin(0, 0, S(14), 0)

local reader = vgui.Create("DPanel", split)
reader:Dock(FILL)
reader:DockPadding(S(18), S(14), S(18), S(14))
reader.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

split.PerformLayout = function(_, w)
local targetW = math.Clamp(math.floor(w * 0.34), S(230), S(340))

if listPane:GetWide() ~= targetW then
listPane:SetWide(targetW)
end
end

local listScroll
local populateMailList

local filterBox = UIKit.SearchBox(listPane, "Filtrer les messages...", localUI.mailFilterQuery, function(val)
localUI.mailFilterQuery = val

if isfunction(populateMailList) then
populateMailList()
end
end)
filterBox:Dock(TOP)
filterBox:DockMargin(0, 0, 0, S(8))

listScroll = UIKit.Scroll(listPane)

populateMailList = function()
listScroll:Clear()

local filtered = filterMailsForCurrentTab(mails, localUI.mailFilterQuery)

if #filtered == 0 then
UIKit.Empty(listScroll, getFolderEmptyMessage())
renderMailReader(reader, nil, UIKit)

return
end

local selectedMail = filtered[1]

for _, m in ipairs(filtered) do
if m.id == localUI.selectedMailID then
selectedMail = m
break
end
end

localUI.selectedMailID = selectedMail.id

for _, m in ipairs(filtered) do
renderMailListItem(listScroll, m, m.id == selectedMail.id, UIKit, function(picked)
localUI.selectedMailID = picked.id
populateMailList()
end)
end

renderMailReader(reader, selectedMail, UIKit)
end

populateMailList()
end

local function daysInMonth(year, month)
local nextY = month == 12 and (year + 1) or year
local nextM = month == 12 and 1 or (month + 1)
local ts = os.time({year = nextY, month = nextM, day = 0, hour = 12})

return tonumber(os.date("%d", ts)) or 30
end

local function firstWeekdayMonBased(year, month)
local wday = tonumber(os.date("%w", os.time({year = year, month = month, day = 1, hour = 12}))) or 1

return wday == 0 and 7 or wday
end

local function scheduleKindMeta(kind)
if kind == "training" then
return "Formation", "accent"
end

if kind == "leave" then
return "Permission", "warning"
end

return "Note / Convocation", "muted"
end

local function scheduleStatusMeta(kind, status)
if kind == "training" then
if status == "accepted" then
return "Accepté", "success"
end

if status == "countered" then
return "Nouvelle date", "accent"
end

if status == "declined" then
return "Refusé", "danger"
end

return "En attente", "warning"
end

if kind == "leave" then
return Computer.LeaveStatusLabels[status] or status, leaveTone(status)
end

return "Publié", "accent"
end

local function renderCadenceCalendar(parent, scheduleItems, UIKit)
local S = UIKit.S
local year = localUI.cadenceYear
local month = localUI.cadenceMonth
local selDay = math.Clamp(localUI.cadenceDay, 1, daysInMonth(year, month))
localUI.cadenceDay = selDay

local nav = UIKit.Transparent(vgui.Create("DPanel", parent))
nav:Dock(TOP)
nav:SetTall(S(40))
nav:DockMargin(0, 0, 0, S(10))

local prevBtn = UIKit.Button(nav, "‹", "ghost", function()
if localUI.cadenceMonth <= 1 then
localUI.cadenceMonth = 12
localUI.cadenceYear = localUI.cadenceYear - 1
else
localUI.cadenceMonth = localUI.cadenceMonth - 1
end

localUI.cadenceDay = 1
Computer.RebuildView("cadence")
end, S(38))
prevBtn:Dock(LEFT)

local monthTitle = (MONTH_NAMES[month] or "") .. " " .. tostring(year)
local titleBox = vgui.Create("DPanel", nav)
titleBox:Dock(LEFT)
titleBox:SetWide(S(180))
titleBox:SetPaintBackground(false)
titleBox.paradoxSurface = "none"
local fontMonth = UI.GetFont("title")
titleBox.Paint = function(_, w, h)
draw.SimpleText(
monthTitle,
fontMonth,
w * 0.5,
h * 0.5,
UIKit.Palette().text,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

local nextBtn = UIKit.Button(nav, "›", "ghost", function()
if localUI.cadenceMonth >= 12 then
localUI.cadenceMonth = 1
localUI.cadenceYear = localUI.cadenceYear + 1
else
localUI.cadenceMonth = localUI.cadenceMonth + 1
end

localUI.cadenceDay = 1
Computer.RebuildView("cadence")
end, S(38))
nextBtn:Dock(LEFT)

local todayBtn = UIKit.Button(nav, "Aujourd'hui", "ghost", function()
local t = os.date("*t")
localUI.cadenceYear = t.year
localUI.cadenceMonth = t.month
localUI.cadenceDay = t.day
Computer.RebuildView("cadence")
end)
todayBtn:Dock(LEFT)
todayBtn:DockMargin(S(10), 0, 0, 0)

local eventsByDay = {}

for _, item in ipairs(scheduleItems) do
local rawDate = isstring(item.startDate) and string.gsub(item.startDate, "%s*%(proposé%)$", "") or ""
local ts = Computer.ParseScheduleTimestamp(rawDate)

if ts <= 0 and isnumber(item.createdAt) and item.createdAt > 0 then
ts = item.createdAt
end

if ts > 0 then
local dt = os.date("*t", ts)

if dt.year == year and dt.month == month then
eventsByDay[dt.day] = eventsByDay[dt.day] or {}
local bucket = eventsByDay[dt.day]
bucket[#bucket + 1] = item
end
end
end

local calSplit = UIKit.Transparent(vgui.Create("DPanel", parent))
calSplit:Dock(FILL)

local detailPane = vgui.Create("DPanel", calSplit)
detailPane:Dock(RIGHT)
detailPane:SetWide(S(260))
detailPane:DockMargin(S(12), 0, 0, 0)
detailPane:DockPadding(S(14), S(12), S(14), S(12))
detailPane.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

calSplit.PerformLayout = function(_, w)
local dw = math.Clamp(math.floor(w * 0.30), S(200), S(280))

if detailPane:GetWide() ~= dw then
detailPane:SetWide(dw)
end
end

local dayHeader = UIKit.WrappedText(
detailPane,
tostring(selDay) .. " " .. string.lower(MONTH_NAMES[month] or "") .. " " .. tostring(year),
"title"
)
dayHeader:DockMargin(0, 0, 0, S(10))

local detailScroll = UIKit.Scroll(detailPane)
local dayEvents = eventsByDay[selDay] or {}

if #dayEvents == 0 then
UIKit.Empty(detailScroll, "Aucun événement prévu ce jour.")
else
local fontItem = UI.GetFont("label14")
local fontMeta = UI.GetFont("meta12")

for _, ev in ipairs(dayEvents) do
local kindLbl, kindTone = scheduleKindMeta(ev.kind)
local card = vgui.Create("DButton", detailScroll)
card:Dock(TOP)
card:SetTall(S(74))
card:DockMargin(0, 0, 0, S(8))
card:SetText("")
card:SetCursor("hand")

local subLine = (ev.startDate ~= "" and ev.startDate or Computer.FormatDate(ev.createdAt, true))
.. (ev.location ~= "" and (" · " .. ev.location) or "")

card.Paint = function(self, w, h)
local P = UIKit.Palette()
local _, fg = UIKit.PillColor(kindTone)
R.Rect(0, 0, w, h, 4, self:IsHovered() and P.hover or P.raised)
R.Outline(0, 0, w, h, 4, P.border, 1)
surface.SetDrawColor(fg)
surface.DrawRect(0, 0, S(3), h)
draw.SimpleText(kindLbl, fontMeta, S(10), S(8), fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(ev.title, fontItem, S(10), S(26), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(subLine, fontMeta, S(10), S(48), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

card.DoClick = function()
if ev.kind == "training" then
localUI.cadenceTab = "appointments"
localUI.cadenceApptFilter = "all"
Computer.RebuildView("cadence")
elseif ev.kind == "leave" then
Computer.OpenApp("releve")
else
Computer.OpenApp("vigie")
end
end
end
end

local calWrap = vgui.Create("DPanel", calSplit)
calWrap:Dock(FILL)
calWrap:DockPadding(S(8), S(8), S(8), S(8))
calWrap.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local weekRow = vgui.Create("DPanel", calWrap)
weekRow:Dock(TOP)
weekRow:SetTall(S(26))
weekRow:DockMargin(0, 0, 0, S(4))
weekRow:SetPaintBackground(false)
weekRow.paradoxSurface = "none"
local fontWeek = UI.GetFont("meta12")

weekRow.Paint = function(_, w, h)
local P = UIKit.Palette()
local colW = w / 7

for i, name in ipairs(WEEKDAY_HEADERS) do
draw.SimpleText(name, fontWeek, (i - 0.5) * colW, h * 0.5, P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

local grid = UIKit.Transparent(vgui.Create("DPanel", calWrap))
grid:Dock(FILL)

local totalDays = daysInMonth(year, month)
local startOffset = firstWeekdayMonBased(year, month) - 1
local today = os.date("*t")
local cells = {}
local fontDay = UI.GetFont("label14")

for dayNum = 1, totalDays do
local isToday = today.year == year and today.month == month and today.day == dayNum
local isSelected = selDay == dayNum
local evs = eventsByDay[dayNum] or {}
local cell = vgui.Create("DButton", grid)
cell:SetText("")
cell:SetCursor("hand")

cell.Paint = function(self, w, h)
local P = UIKit.Palette()
local bg = isSelected and P.selected or (self:IsHovered() and P.hover or P.raised)
R.Rect(0, 0, w, h, 3, bg)
R.Outline(0, 0, w, h, 3, isToday and P.accent or P.borderSoft, isToday and 2 or 1)
draw.SimpleText(
tostring(dayNum),
fontDay,
S(8),
S(6),
(isToday or isSelected) and P.accent or P.text,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_TOP
)

local dotY = h - S(12)
local dotX = S(8)

for i = 1, math.min(#evs, 3) do
local ev = evs[i]
local _, tone = scheduleStatusMeta(ev.kind, ev.status)
local _, dotCol = UIKit.PillColor(tone)
R.Rect(dotX, dotY, S(7), S(7), 4, dotCol)
dotX = dotX + S(10)
end

if #evs > 3 then
draw.SimpleText(
"+" .. tostring(#evs - 3),
fontWeek,
dotX,
dotY + S(3),
P.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end
end

cell.DoClick = function()
localUI.cadenceDay = dayNum
Computer.RebuildView("cadence")
end

cells[dayNum] = cell
end

grid.PerformLayout = function(_, w, h)
local gap = S(4)
local cw = math.floor((w - gap * 6) / 7)
local ch = math.floor((h - gap * 5) / 6)

for dayNum, cell in ipairs(cells) do
local slot = startOffset + dayNum - 1
local col = slot % 7
local row = math.floor(slot / 7)
cell:SetPos(col * (cw + gap), row * (ch + gap))
cell:SetSize(cw, ch)
end
end
end

Apps.cadence = function(parent, data, UIKit)
local S = UIKit.S
local canPropose = data ~= nil and data.canPropose == true

if canPropose then
UIKit.Header(parent, "CADENCE", "Agenda militaire & rendez-vous formation", "PROPOSER UN RDV →", function()
Computer.OpenEstafetteAppointmentCompose()
end)
else
UIKit.Header(parent, "CADENCE", "Agenda militaire & rendez-vous formation", "Actualiser", function()
Computer.RefreshApp("cadence")
end)
end

local appts = data and data.appointments or {}
local actionable = 0

for _, a in ipairs(appts) do
if a.canAccept or a.canAcceptCounter then
actionable = actionable + 1
end
end

local apptTabLbl = actionable > 0
and ("Rendez-vous formation (" .. actionable .. ")")
or "Rendez-vous formation"

UIKit.Tabs(parent, {
{key = "appointments", label = apptTabLbl},
{key = "schedule", label = "Agenda complet"},
}, localUI.cadenceTab, function(k)
localUI.cadenceTab = k
Computer.RebuildView("cadence")
end)

if not data then
UIKit.Empty(parent, "Chargement de l'agenda Cadence...")

return
end

if localUI.cadenceTab == "appointments" then
local filterBar = UIKit.Transparent(vgui.Create("DPanel", parent))
filterBar:Dock(TOP)
filterBar:SetTall(S(42))
filterBar:DockMargin(0, 0, 0, S(10))

for _, flt in ipairs({
{key = "pending", label = "À traiter"},
{key = "accepted", label = "Acceptés"},
{key = "all", label = "Tous"},
}) do
local b = UIKit.TabButton(filterBar, flt.label, localUI.cadenceApptFilter == flt.key, function()
localUI.cadenceApptFilter = flt.key
Computer.RebuildView("cadence")
end)
b:Dock(LEFT)
b:DockMargin(0, 0, S(6), 0)
end

local refreshBtn = UIKit.Button(filterBar, "Actualiser", "ghost", function()
Computer.RefreshApp("cadence")
end)
refreshBtn:Dock(RIGHT)

local filtered = {}

for _, a in ipairs(appts) do
local ok = localUI.cadenceApptFilter == "all"
or (localUI.cadenceApptFilter == "pending"
and (a.status == ApptStatus.PENDING or a.status == ApptStatus.COUNTERED))
or (localUI.cadenceApptFilter == "accepted" and a.status == ApptStatus.ACCEPTED)

if ok then
filtered[#filtered + 1] = a
end
end

local scroll = UIKit.Scroll(parent)

if #filtered == 0 then
local emptyTxt = localUI.cadenceApptFilter == "pending"
and "Aucun rendez-vous formation en attente de réponse."
or (localUI.cadenceApptFilter == "accepted"
and "Aucun rendez-vous formation confirmé pour le moment."
or "Aucun rendez-vous formation enregistré.")
UIKit.Empty(scroll, emptyTxt)

return
end

for _, appt in ipairs(filtered) do
renderAppointmentCard(scroll, appt, UIKit, "cadence")
end

return
end

local toolBar = UIKit.Transparent(vgui.Create("DPanel", parent))
toolBar:Dock(TOP)
toolBar:SetTall(S(42))
toolBar:DockMargin(0, 0, 0, S(10))

for _, kindOpt in ipairs({
{key = "all", label = "Tout"},
{key = "training", label = "Formations"},
{key = "leave", label = "Permissions"},
{key = "bulletin", label = "Convocations"},
}) do
local b = UIKit.TabButton(toolBar, kindOpt.label, localUI.cadenceScheduleKind == kindOpt.key, function()
localUI.cadenceScheduleKind = kindOpt.key
Computer.RebuildView("cadence")
end)
b:Dock(LEFT)
b:DockMargin(0, 0, S(6), 0)
end

local calBtn = UIKit.TabButton(toolBar, "Calendrier", localUI.cadenceScheduleView == "calendar", function()
localUI.cadenceScheduleView = "calendar"
Computer.RebuildView("cadence")
end)
calBtn:Dock(RIGHT)

local listBtn = UIKit.TabButton(toolBar, "Liste", localUI.cadenceScheduleView == "list", function()
localUI.cadenceScheduleView = "list"
Computer.RebuildView("cadence")
end)
listBtn:Dock(RIGHT)
listBtn:DockMargin(0, 0, S(6), 0)

local schedule = {}

for _, item in ipairs(data.schedule or {}) do
if localUI.cadenceScheduleKind == "all" or item.kind == localUI.cadenceScheduleKind then
schedule[#schedule + 1] = item
end
end

if localUI.cadenceScheduleView == "calendar" then
renderCadenceCalendar(parent, schedule, UIKit)

return
end

UIKit.TableHeader(parent, {
{frac = 0.20, label = "Date / Créneau"},
{frac = 0.14, label = "Type"},
{frac = 0.28, label = "Événement"},
{frac = 0.22, label = "Détail / Lieu"},
{frac = 0.16, label = "Statut"},
})

UIKit.Footer(parent, tostring(#schedule) .. " événement(s) planifié(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #schedule == 0 then
UIKit.Empty(scroll, "Aucun événement dans cette catégorie.")

return
end

for i, item in ipairs(schedule) do
local kindLabel, kindTone = scheduleKindMeta(item.kind)
local statusLabel, statusTone = scheduleStatusMeta(item.kind, item.status)
local dateStr = item.startDate ~= "" and item.startDate or Computer.FormatDate(item.createdAt)

if item.endDate ~= "" then
dateStr = dateStr .. " → " .. item.endDate
end

local detailStr = item.location ~= "" and (item.location .. " · " .. item.detail) or item.detail

UIKit.TableRow(scroll, {
{frac = 0.20, text = dateStr, mono = true, muted = true},
{frac = 0.14, text = kindLabel, pill = true, tone = kindTone},
{frac = 0.28, text = item.title, bold = true},
{frac = 0.22, text = detailStr, muted = true},
{frac = 0.16, text = statusLabel, pill = true, tone = statusTone},
}, i % 2 == 0, false, function()
if item.kind == "training" then
localUI.cadenceTab = "appointments"
localUI.cadenceApptFilter = "all"
Computer.RebuildView("cadence")
elseif item.kind == "leave" then
Computer.OpenApp("releve")
else
Computer.OpenApp("vigie")
end
end)
end
end

Apps.vigie = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "VIGIE", "Notifications et notes de service", "Actualiser", function()
Computer.RefreshApp("vigie")
end)

UIKit.Tabs(parent, {
{key = "all", label = "Toutes"},
{key = "mail", label = "Courriers"},
{key = "appointment", label = "RDV Formation"},
{key = "leave", label = "Permissions"},
{key = "bulletin", label = "Bulletins"},
}, localUI.vigieTab, function(k)
localUI.vigieTab = k
localUI.selectedBulletinID = nil
localUI.selectedBulletinFallback = nil
Computer.RebuildView("vigie")
end)

if not data then
UIKit.Empty(parent, "Chargement des notifications...")

return
end

if localUI.selectedBulletinID then
local chosen

for _, b in ipairs(data.bulletins or {}) do
if b.id == localUI.selectedBulletinID then
chosen = b
break
end
end

if not chosen and localUI.selectedBulletinFallback then
local fb = localUI.selectedBulletinFallback
chosen = {
id = fb.refID or fb.id,
title = fb.title,
body = fb.detail or fb.body or "",
authorName = "Commandement",
urgency = fb.urgency or "normal",
eventDate = "",
createdAt = fb.createdAt or 0,
}
end

if chosen then
local topBar = UIKit.Transparent(vgui.Create("DPanel", parent))
topBar:Dock(TOP)
topBar:SetTall(S(44))
topBar:DockMargin(0, 0, 0, S(12))

local backBtn = UIKit.Button(topBar, "← Retour aux notifications", "ghost", function()
localUI.selectedBulletinID = nil
localUI.selectedBulletinFallback = nil
Computer.RebuildView("vigie")
end)
backBtn:Dock(LEFT)

if State.session and Computer.CanAccessApp(State.session.roles, "bastion") then
local bastionBtn = UIKit.Button(topBar, "Ouvrir Bastion →", "secondary", function()
localUI.selectedBulletinID = nil
localUI.selectedBulletinFallback = nil
Computer.OpenApp("bastion")
end)
bastionBtn:Dock(RIGHT)
end

local card = vgui.Create("DPanel", parent)
card:Dock(FILL)
card:DockPadding(S(20), S(18), S(20), S(18))
card.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local detailScroll = UIKit.Scroll(card)
local tLbl = UIKit.WrappedText(detailScroll, chosen.title, "title")
tLbl:DockMargin(0, 0, 0, S(6))

local urgText = Computer.UrgencyLabels[chosen.urgency] or chosen.urgency or "Normal"
local metaText = urgText .. " · " .. tostring(chosen.authorName or "Commandement")
.. " · " .. Computer.FormatDate(chosen.createdAt, true)

if isstring(chosen.eventDate) and chosen.eventDate ~= "" then
metaText = metaText .. " · Événement : " .. chosen.eventDate
end

local mLbl = UIKit.WrappedText(detailScroll, metaText, "meta12", UIKit.Palette().muted)
mLbl:DockMargin(0, 0, 0, S(16))

UIKit.WrappedText(detailScroll, chosen.body, "body14")

return
end

localUI.selectedBulletinID = nil
localUI.selectedBulletinFallback = nil
end

local list = {}

for _, item in ipairs(data.alerts or {}) do
if localUI.vigieTab == "all" or item.kind == localUI.vigieTab then
list[#list + 1] = item
end
end

UIKit.TableHeader(parent, {
{frac = 0.14, label = "Date", sort = "desc"},
{frac = 0.15, label = "Type"},
{frac = 0.30, label = "Titre"},
{frac = 0.41, label = "Détail"},
})

UIKit.Footer(parent, tostring(#list) .. " notification(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #list == 0 then
UIKit.Empty(scroll, "Aucune notification dans cette catégorie.")

return
end

for i, item in ipairs(list) do
local tone = item.urgency == "urgent" and "danger"
or (item.urgency == "important" and "warning" or "accent")
local kindLabel = "Bulletin"

if item.kind == "mail" then
kindLabel = "Courrier"
elseif item.kind == "appointment" then
kindLabel = "RDV Formation"
elseif item.kind == "leave" then
kindLabel = "Permission"
end

UIKit.TableRow(scroll, {
{frac = 0.14, text = Computer.FormatDate(item.createdAt), mono = true, muted = true},
{frac = 0.15, text = kindLabel, pill = true, tone = tone},
{frac = 0.30, text = item.title, bold = true},
{frac = 0.41, text = item.detail, muted = true},
}, i % 2 == 0, false, function()
if item.kind == "mail" then
Computer.OpenApp("estafette")
elseif item.kind == "appointment" then
Computer.OpenApp("cadence")
elseif item.kind == "leave" then
Computer.OpenApp("releve")
else
localUI.selectedBulletinID = item.refID or item.id
localUI.selectedBulletinFallback = item
Computer.RebuildView("vigie")
end
end)
end
end

Apps.plume = function(parent, data, UIKit)
local S = UIKit.S

if localUI.plumeView == "compose" then
UIKit.Header(parent, "NOUVEAU RAPPORT", "Plume · Administration", "Retour", function()
localUI.plumeView = "list"
Computer.RebuildView("plume")
end)

local form = UIKit.Scroll(parent)
local selCat = Computer.ReportCategories[1]
local recipients = {"Chef de régiment", "État-Major", "Prévôtale", "Commandement logistique"}
local selRec = recipients[1]

local lblCat = UIKit.WrappedText(form, "Type de rapport", "label14")
lblCat:DockMargin(0, S(4), 0, S(6))
local catCombo = UIKit.Combo(form, Computer.ReportCategories, 1, function(v)
selCat = v
end)
catCombo:Dock(TOP)
catCombo:DockMargin(0, 0, 0, S(12))

local lblRec = UIKit.WrappedText(form, "Destinataire", "label14")
lblRec:DockMargin(0, 0, 0, S(6))
local recCombo = UIKit.Combo(form, recipients, 1, function(v)
selRec = v
end)
recCombo:Dock(TOP)
recCombo:DockMargin(0, 0, 0, S(12))

local lblObj = UIKit.WrappedText(form, "Objet", "label14")
lblObj:DockMargin(0, 0, 0, S(6))
local titleIn = UIKit.Input(form, "Ex. Contrôle du matériel", "", false)
titleIn:Dock(TOP)
titleIn:DockMargin(0, 0, 0, S(12))

local lblBody = UIKit.WrappedText(form, "Contenu du rapport", "label14")
lblBody:DockMargin(0, 0, 0, S(6))
local bodyIn = UIKit.Input(form, "Détaillez les faits, observations ou demandes...", "", true, S(190))
bodyIn:Dock(TOP)
bodyIn:DockMargin(0, 0, 0, S(16))

local bar = UIKit.Transparent(vgui.Create("DPanel", form))
bar:Dock(TOP)
bar:SetTall(S(48))

local function submitReport(isDraft)
local ok = Computer.SendAction(Action.CREATE_REPORT, function()
net.WriteString(selCat)
net.WriteString(selRec)
net.WriteString(titleIn:GetValue())
net.WriteString(bodyIn:GetValue())
net.WriteBool(isDraft)
end)

if ok then
localUI.plumeView = "list"
end
end

local sendBtn = UIKit.Button(bar, "TRANSMETTRE LE RAPPORT →", "primary", function()
submitReport(false)
end)
sendBtn:Dock(RIGHT)
sendBtn:DockMargin(S(10), 0, 0, 0)

local draftBtn = UIKit.Button(bar, "ENREGISTRER LE BROUILLON", "secondary", function()
submitReport(true)
end)
draftBtn:Dock(RIGHT)

return
end

UIKit.Header(parent, "MES RAPPORTS", "Administration", "NOUVEAU RAPPORT →", function()
localUI.plumeView = "compose"
Computer.RebuildView("plume")
end)

if not data then
UIKit.Empty(parent, "Chargement des rapports...")

return
end

if localUI.plumeView == "detail" and localUI.selectedReportID then
local chosen

for _, r in ipairs(data.reports or {}) do
if r.id == localUI.selectedReportID then
chosen = r
break
end
end

if chosen then
local topBar = UIKit.Transparent(vgui.Create("DPanel", parent))
topBar:Dock(TOP)
topBar:SetTall(S(48))
topBar:DockMargin(0, 0, 0, S(12))

local back = UIKit.Button(topBar, "← Retour à la liste", "ghost", function()
localUI.plumeView = "list"
Computer.RebuildView("plume")
end)
back:Dock(LEFT)

local function setStatus(st)
local code = Computer.ReportStatusCode[st]

if not code then
return
end

Computer.SendAction(Action.UPDATE_REPORT_STATUS, function()
net.WriteUInt(chosen.id, 32)
net.WriteUInt(code, 3)
end)
localUI.plumeView = "list"
end

if chosen.authorCharID == State.session.charID and chosen.status == "draft" then
local txBtn = UIKit.Button(topBar, "Transmettre →", "primary", function()
setStatus("sent")
end)
txBtn:Dock(RIGHT)
elseif data.canReview and chosen.status ~= "draft" then
local arch = UIKit.Button(topBar, "Archiver", "ghost", function()
setStatus("archived")
end)
arch:Dock(RIGHT)
arch:DockMargin(S(8), 0, 0, 0)

local proc = UIKit.Button(topBar, "Marquer traité", "primary", function()
setStatus("processed")
end)
proc:Dock(RIGHT)
proc:DockMargin(S(8), 0, 0, 0)

local readBtn = UIKit.Button(topBar, "Marquer lu", "secondary", function()
setStatus("read")
end)
readBtn:Dock(RIGHT)
end

local card = vgui.Create("DPanel", parent)
card:Dock(FILL)
card:DockPadding(S(20), S(18), S(20), S(18))
card.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local scroll = UIKit.Scroll(card)
local tLbl = UIKit.WrappedText(scroll, chosen.title, "title")
tLbl:DockMargin(0, 0, 0, S(6))

local metaText = chosen.category .. " · De " .. chosen.authorName
.. " → " .. chosen.recipientLabel
.. " · " .. Computer.FormatDate(chosen.createdAt, true)
.. " · Statut : " .. (Computer.ReportStatusLabels[chosen.status] or chosen.status)
local mLbl = UIKit.WrappedText(scroll, metaText, "meta12", UIKit.Palette().muted)
mLbl:DockMargin(0, 0, 0, S(16))

UIKit.WrappedText(scroll, chosen.body, "body14")

return
end

localUI.plumeView = "list"
end

local filterBar = UIKit.Transparent(vgui.Create("DPanel", parent))
filterBar:Dock(TOP)
filterBar:SetTall(S(46))
filterBar:DockMargin(0, 0, 0, S(14))

local listScroll
local footerBar
local populateReports

for _, tab in ipairs({
{key = "all", label = "Tous", wide = 96},
{key = "draft", label = "Brouillons", wide = 122},
{key = "sent", label = "Transmis", wide = 114},
}) do
local isAct = localUI.plumeTab == tab.key
local b = UIKit.TabButton(filterBar, tab.label, isAct, function()
localUI.plumeTab = tab.key
localUI.plumePage = 1
Computer.RebuildView("plume")
end, S(tab.wide))
b:Dock(LEFT)
b:DockMargin(0, S(2), S(6), S(2))
end

local catOptions = {"Tous les types"}

for _, cat in ipairs(Computer.ReportCategories) do
catOptions[#catOptions + 1] = cat
end

local catIdx = 1

for i, c in ipairs(catOptions) do
if c == localUI.plumeCategory then
catIdx = i
break
end
end

local catDrop = UIKit.Combo(filterBar, catOptions, catIdx, function(v)
localUI.plumeCategory = v
localUI.plumePage = 1

if isfunction(populateReports) then
populateReports()
end
end)
catDrop:Dock(RIGHT)
catDrop:SetWide(S(240))
catDrop:DockMargin(S(10), S(2), 0, S(2))

local search = UIKit.SearchBox(filterBar, "Rechercher dans les rapports", localUI.plumeQuery, function(val)
localUI.plumeQuery = val
localUI.plumePage = 1

if isfunction(populateReports) then
populateReports()
end
end)
search:Dock(RIGHT)
search:SetWide(S(320))
search:DockMargin(S(10), S(2), 0, S(2))

UIKit.TableHeader(parent, {
{frac = 0.13, label = "Date", sort = localUI.plumeSortDesc and "desc" or "asc"},
{frac = 0.36, label = "Objet"},
{frac = 0.17, label = "Type"},
{frac = 0.17, label = "Destinataire"},
{frac = 0.17, label = "Statut"},
}, function(colIdx)
if colIdx == 1 then
localUI.plumeSortDesc = not localUI.plumeSortDesc
localUI.plumePage = 1
Computer.RebuildView("plume")
end
end)

footerBar = UIKit.Footer(parent, "0 rapport(s)", localUI.plumePage, 1, function(nextPage)
localUI.plumePage = nextPage

if isfunction(populateReports) then
populateReports()
end
end)

listScroll = UIKit.Scroll(parent)

populateReports = function()
listScroll:Clear()

local needle = string.lower(string.Trim(localUI.plumeQuery or ""))
local matched = {}

for _, r in ipairs(data.reports or {}) do
local tabOk = localUI.plumeTab == "all"
or (localUI.plumeTab == "draft" and r.status == "draft")
or (localUI.plumeTab == "sent" and r.status ~= "draft")
local catOk = localUI.plumeCategory == "Tous les types" or r.category == localUI.plumeCategory
local txtOk = needle == ""
or string.find(string.lower(r.title), needle, 1, true)
or string.find(string.lower(r.authorName), needle, 1, true)

if tabOk and catOk and txtOk then
matched[#matched + 1] = r
end
end

table.sort(matched, function(a, b)
local ta = tonumber(a.createdAt) or 0
local tb = tonumber(b.createdAt) or 0

if ta == tb then
return (tonumber(a.id) or 0) > (tonumber(b.id) or 0)
end

if localUI.plumeSortDesc then
return ta > tb
end

return ta < tb
end)

local total = #matched
local totalPages = math.max(1, math.ceil(total / PLUME_PER_PAGE))
localUI.plumePage = math.Clamp(localUI.plumePage or 1, 1, totalPages)
footerBar:SetInfo(tostring(total) .. " rapport(s)", localUI.plumePage, totalPages)

if total == 0 then
UIKit.Empty(listScroll, "Aucun rapport ne correspond aux filtres.")

return
end

local firstIdx = (localUI.plumePage - 1) * PLUME_PER_PAGE + 1
local lastIdx = math.min(total, firstIdx + PLUME_PER_PAGE - 1)
local rowNum = 0

for idx = firstIdx, lastIdx do
local r = matched[idx]
rowNum = rowNum + 1
UIKit.TableRow(listScroll, {
{frac = 0.13, text = Computer.FormatDate(r.createdAt), mono = true, muted = true},
{frac = 0.36, text = r.title, bold = true},
{frac = 0.17, text = r.category, muted = true},
{frac = 0.17, text = r.recipientLabel, muted = true},
{
frac = 0.17,
text = Computer.ReportStatusLabels[r.status] or r.status,
pill = true,
tone = reportTone(r.status),
},
}, rowNum % 2 == 0, false, function()
localUI.selectedReportID = r.id
localUI.plumeView = "detail"
Computer.RebuildView("plume")
end)
end
end

populateReports()
end

Apps.releve = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "RELÈVE", "Permissions et absences", "NOUVELLE DEMANDE →", function()
localUI.releveTab = "new"
Computer.RebuildView("releve")
end)

local tabs = {
{key = "mine", label = "Mes demandes"},
{key = "new", label = "Nouvelle demande"},
}

if data and data.canDecide then
tabs[#tabs + 1] = {key = "regiment", label = "Validation régiment"}
end

UIKit.Tabs(parent, tabs, localUI.releveTab, function(k)
localUI.releveTab = k
Computer.RebuildView("releve")
end)

if not data then
UIKit.Empty(parent, "Chargement des permissions...")

return
end

if localUI.releveTab == "new" then
local form = UIKit.Scroll(parent)
local selKind = Computer.LeaveKinds[1].value
local today = os.date("%d/%m/%Y")

local l1 = UIKit.WrappedText(form, "Type d'absence", "label14")
l1:DockMargin(0, S(4), 0, S(6))
local kindDrop = UIKit.Combo(form, Computer.LeaveKinds, 1, function(v)
selKind = v
end)
kindDrop:Dock(TOP)
kindDrop:DockMargin(0, 0, 0, S(12))

local l2 = UIKit.WrappedText(form, "Date de début (JJ/MM/AAAA)", "label14")
l2:DockMargin(0, 0, 0, S(6))
local startIn = UIKit.Input(form, "Ex. 16/12/2026", today, false)
startIn:Dock(TOP)
startIn:DockMargin(0, 0, 0, S(12))

local l3 = UIKit.WrappedText(form, "Date de fin (JJ/MM/AAAA)", "label14")
l3:DockMargin(0, 0, 0, S(6))
local endIn = UIKit.Input(form, "Ex. 18/12/2026", today, false)
endIn:Dock(TOP)
endIn:DockMargin(0, 0, 0, S(12))

local l4 = UIKit.WrappedText(form, "Motif", "label14")
l4:DockMargin(0, 0, 0, S(6))
local reasonIn = UIKit.Input(form, "Précisez la raison de la permission...", "", true, S(110))
reasonIn:Dock(TOP)
reasonIn:DockMargin(0, 0, 0, S(16))

local bar = UIKit.Transparent(vgui.Create("DPanel", form))
bar:Dock(TOP)
bar:SetTall(S(48))

local submit = UIKit.Button(bar, "SOUMETTRE LA DEMANDE →", "primary", function()
local kindCode = Computer.LeaveKindCode[selKind] or Computer.LeaveKindCode.permission
local ok = Computer.SendAction(Action.SUBMIT_LEAVE, function()
net.WriteUInt(kindCode, 3)
net.WriteString(startIn:GetValue())
net.WriteString(endIn:GetValue())
net.WriteString(reasonIn:GetValue())
end)

if ok then
localUI.releveTab = "mine"
end
end)
submit:Dock(RIGHT)

return
end

local rows = localUI.releveTab == "regiment" and (data.regiment or {}) or (data.mine or {})

if #rows == 0 then
UIKit.Empty(parent, "Aucune demande de permission enregistrée.")

return
end

if localUI.releveTab == "regiment" and data.canDecide then
local noteBar = UIKit.Transparent(vgui.Create("DPanel", parent))
noteBar:Dock(BOTTOM)
noteBar:SetTall(S(50))
noteBar:DockMargin(0, S(10), 0, 0)

local noteIn = UIKit.Input(noteBar, "Note de décision optionnelle (demande sélectionnée)...", "", false)
noteIn:Dock(FILL)
noteIn:DockMargin(0, S(4), S(10), S(4))

local function decideSelected(approved)
if not localUI.selectedLeaveID then
Computer.ShowToast(false, "Sélectionnez une demande en attente.")

return
end

Computer.SendAction(Action.DECIDE_LEAVE, function()
net.WriteUInt(localUI.selectedLeaveID, 32)
net.WriteBool(approved)
local noteVal = noteIn:GetValue()
local hasNote = isstring(noteVal) and string.Trim(noteVal) ~= ""
net.WriteBool(hasNote)

if hasNote then
net.WriteString(noteVal)
end
end)
end

local rejectBtn = UIKit.Button(noteBar, "Refuser", "danger", function()
decideSelected(false)
end, S(110))
rejectBtn:Dock(RIGHT)
rejectBtn:DockMargin(S(8), S(4), 0, S(4))

local approveBtn = UIKit.Button(noteBar, "Approuver", "primary", function()
decideSelected(true)
end, S(120))
approveBtn:Dock(RIGHT)
approveBtn:DockMargin(S(8), S(4), 0, S(4))
end

UIKit.TableHeader(parent, {
{frac = 0.18, label = "Militaire"},
{frac = 0.20, label = "Type"},
{frac = 0.20, label = "Période"},
{frac = 0.26, label = "Motif"},
{frac = 0.16, label = "Statut"},
})

UIKit.Footer(parent, tostring(#rows) .. " demande(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

for i, item in ipairs(rows) do
local isSel = item.id == localUI.selectedLeaveID
UIKit.TableRow(scroll, {
{frac = 0.18, text = item.charName, bold = true},
{frac = 0.20, text = Computer.GetLeaveKindLabel(item.kind), muted = true},
{frac = 0.20, text = item.startDate .. " → " .. item.endDate, mono = true},
{frac = 0.26, text = item.reason, muted = true},
{
frac = 0.16,
text = Computer.LeaveStatusLabels[item.status] or item.status,
pill = true,
tone = leaveTone(item.status),
},
}, i % 2 == 0, isSel, function()
localUI.selectedLeaveID = item.id
Computer.RebuildView("releve")
end)
end
end

