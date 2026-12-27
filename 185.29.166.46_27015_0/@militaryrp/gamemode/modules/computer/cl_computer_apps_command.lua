-- oink.industries
-- lua source: @militaryrp/gamemode/modules/computer/cl_computer_apps_command.lua
local Computer = ParadoxMRP.Computer
local Apps = Computer.ClientApps
local Action = Computer.Action
local UI = Paradox.UI
local R = UI.Renderer

local localUI = {
chevronsTab = "roster",
chevronsQuery = "",
chevronsGrade = "Tous les grades",
selectedPromoChar = nil,
boussoleTab = "list",
ralliementQuery = "",
ralliementReg = "Tous les régiments",
balanceTab = "propose",
balanceMeasureIdx = 2,
bastionTab = "bulletins",
sesameTab = "terminals",
}

Apps.chevrons = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "MRBS  /  PROMOTIONS", "EFFECTIF DU RÉGIMENT", "Actualiser", function()
Computer.RefreshActiveApp()
end)

UIKit.Tabs(parent, {
{key = "roster", label = "Effectif"},
{key = "eligible", label = "Éligibilité"},
{key = "ladder", label = "Échelle des grades"},
}, localUI.chevronsTab, function(k)
localUI.chevronsTab = k
Computer.RebuildView()
end)

UIKit.InfoBar(
parent,
"La note est consultative. Les règles de passage et les mandats du MRBS s'appliquent."
)

if not data then
UIKit.Empty(parent, "Chargement des effectifs MRBS...")

return
end

if localUI.chevronsTab == "ladder" then
UIKit.TableHeader(parent, {
{frac = 0.08, label = "#"},
{frac = 0.14, label = "Abrév."},
{frac = 0.34, label = "Grade"},
{frac = 0.24, label = "Catégorie"},
{frac = 0.20, label = "Accès"},
})

local scroll = UIKit.Scroll(parent)

for i, r in ipairs(data.ladder or {}) do
local modeLabel = ParadoxMRP.Ranks and ParadoxMRP.Ranks.AccessModeLabels[r.accessMode] or r.accessMode
UIKit.TableRow(scroll, {
{frac = 0.08, text = tostring(r.id), mono = true, muted = true},
{frac = 0.14, text = r.short, bold = true, accent = true},
{frac = 0.34, text = r.name, bold = true},
{frac = 0.24, text = r.category, muted = true},
{frac = 0.20, text = modeLabel, pill = true, tone = "accent"},
}, i % 2 == 0, false)
end

return
end

local selectedEntry

for _, item in ipairs(data.roster or {}) do
if item.charID == localUI.selectedPromoChar then
selectedEntry = item
break
end
end

if selectedEntry and (selectedEntry.canPromote or selectedEntry.canDemote) then
local actBar = UIKit.Transparent(vgui.Create("DPanel", parent))
actBar:Dock(BOTTOM)
actBar:SetTall(S(54))
actBar:DockMargin(0, S(8), 0, 0)

local reasonIn = UIKit.Input(
actBar,
"Motif pour " .. selectedEntry.name .. " (" .. selectedEntry.rankShort .. ")...",
"",
false
)
reasonIn:Dock(FILL)
reasonIn:DockMargin(0, S(5), S(10), S(5))

local function sendRank(nextRank)
Computer.SendAction(Action.PROMOTE_PLAYER, function()
net.WriteUInt(selectedEntry.charID, 32)
net.WriteUInt(nextRank, 8)
local rText = reasonIn:GetValue()
local hasReason = isstring(rText) and string.Trim(rText) ~= ""
net.WriteBool(hasReason)

if hasReason then
net.WriteString(rText)
end
end)
end

if selectedEntry.canPromote then
local upBtn = UIKit.Button(actBar, "PROMOUVOIR (+1) →", "primary", function()
sendRank(selectedEntry.rankID + 1)
end)
upBtn:Dock(RIGHT)
upBtn:DockMargin(S(8), S(3), 0, S(3))
end

if selectedEntry.canDemote then
local dnBtn = UIKit.Button(actBar, "Rétrograder (-1)", "danger", function()
sendRank(selectedEntry.rankID - 1)
end)
dnBtn:Dock(RIGHT)
dnBtn:DockMargin(S(8), S(7), 0, S(7))
end
end

local filterBar = UIKit.Transparent(vgui.Create("DPanel", parent))
filterBar:Dock(TOP)
filterBar:SetTall(S(48))
filterBar:DockMargin(0, 0, 0, S(16))

local listScroll
local populateRoster

local search = UIKit.SearchBox(filterBar, "Rechercher un militaire", localUI.chevronsQuery, function(val)
localUI.chevronsQuery = val

if isfunction(populateRoster) then
populateRoster()
end
end)
search:Dock(LEFT)
search:SetWide(S(444))
search:DockMargin(0, S(2), S(14), S(2))

local grades = {"Tous les grades"}

for _, r in ipairs(data.ladder or {}) do
grades[#grades + 1] = r.short
end

local gradeIdx = 1

for i, g in ipairs(grades) do
if g == localUI.chevronsGrade then
gradeIdx = i
break
end
end

local gradeDrop = UIKit.Combo(filterBar, grades, gradeIdx, function(v)
localUI.chevronsGrade = v

if isfunction(populateRoster) then
populateRoster()
end
end)
gradeDrop:Dock(LEFT)
gradeDrop:SetWide(S(308))
gradeDrop:DockMargin(0, S(2), S(10), S(2))

UIKit.TableHeader(parent, {
{frac = 0.24, label = "Militaire"},
{frac = 0.12, label = "Grade"},
{frac = 0.14, label = "Échelon"},
{frac = 0.12, label = "Note"},
{frac = 0.14, label = "Brevets"},
{frac = 0.24, label = "Passage de grade"},
})

listScroll = UIKit.Scroll(parent)

populateRoster = function()
listScroll:Clear()

local needle = string.lower(string.Trim(localUI.chevronsQuery or ""))
local count = 0

for _, m in ipairs(data.roster or {}) do
local eligOk = localUI.chevronsTab ~= "eligible" or m.canPromote or m.readyNomination
local gradeOk = localUI.chevronsGrade == "Tous les grades" or m.rankShort == localUI.chevronsGrade
local txtOk = needle == ""
or string.find(string.lower(m.name), needle, 1, true)
or string.find(string.lower(m.rankShort), needle, 1, true)

if eligOk and gradeOk and txtOk then
count = count + 1
local echelonText = m.maxEchelon > 0
and (tostring(m.stepsDone) .. " / " .. tostring(m.maxEchelon))
or "Initial"
local noteText = m.evalCount > 0 and (tostring(m.avgRating) .. " / 5") or "—"
local certText = m.certCount > 0 and (tostring(m.certCount) .. " brevet(s)") or "Aucun"
local statusText = m.canPromote and "Proposition possible"
or (m.readyNomination and "Éligible nomination" or "Progression en cours")
local statusTone = m.canPromote and "success"
or (m.readyNomination and "accent" or "muted")

UIKit.TableRow(listScroll, {
{frac = 0.24, text = m.name, bold = true, accent = m.charID == localUI.selectedPromoChar},
{frac = 0.12, text = m.rankShort, mono = true},
{frac = 0.14, text = echelonText, muted = true},
{frac = 0.12, text = noteText, mono = true},
{frac = 0.14, text = certText, muted = true},
{frac = 0.24, text = statusText, pill = true, tone = statusTone},
}, count % 2 == 0, m.charID == localUI.selectedPromoChar, function()
localUI.selectedPromoChar = m.charID
Computer.RebuildView()
end)
end
end

if count == 0 then
UIKit.Empty(listScroll, "Aucun militaire en ligne correspondant.")
end
end

populateRoster()
end

Apps.boussole = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "BOUSSOLE", "Évaluations d'effectifs", "NOUVELLE ÉVALUATION →", function()
localUI.boussoleTab = "new"
Computer.RebuildView()
end)

local tabs = {{key = "list", label = "Historique des notes"}}

if data and data.canCreate then
tabs[#tabs + 1] = {key = "new", label = "Noter un militaire"}
end

UIKit.Tabs(parent, tabs, localUI.boussoleTab, function(k)
localUI.boussoleTab = k
Computer.RebuildView()
end)

if not data then
UIKit.Empty(parent, "Chargement des évaluations...")

return
end

if localUI.boussoleTab == "new" and data.canCreate then
local form = UIKit.Scroll(parent)
local opts = {}

for _, s in ipairs(data.soldiers or {}) do
if s.charID ~= Computer.ClientState.session.charID then
opts[#opts + 1] = {
label = s.rankShort .. " " .. s.name .. " (" .. s.regimentShort .. ")",
value = s.charID,
}
end
end

if #opts == 0 then
UIKit.Empty(form, "Aucun autre militaire en ligne dans votre faction.")

return
end

local targetID = opts[1].value
local rating = 4

local l1 = UIKit.WrappedText(form, "Militaire évalué")
l1:DockMargin(0, S(4), 0, S(6))
local tCombo = UIKit.Combo(form, opts, 1, function(v)
targetID = v
end)
tCombo:Dock(TOP)
tCombo:DockMargin(0, 0, 0, S(12))

local l2 = UIKit.WrappedText(form, "Note d'appréciation (1 à 5)")
l2:DockMargin(0, 0, 0, S(6))
local rCombo = UIKit.Combo(form, {
{label = "5 / 5 — Exemplaire", value = 5},
{label = "4 / 5 — Très satisfaisant", value = 4},
{label = "3 / 5 — Conforme", value = 3},
{label = "2 / 5 — À améliorer", value = 2},
{label = "1 / 5 — Insuffisant", value = 1},
}, 2, function(v)
rating = v
end)
rCombo:Dock(TOP)
rCombo:DockMargin(0, 0, 0, S(12))

local l3 = UIKit.WrappedText(form, "Commentaire")
l3:DockMargin(0, 0, 0, S(6))
local commentIn = UIKit.Input(
form,
"Observations sur le comportement, la discipline et l'efficacité...",
"",
true,
S(130)
)
commentIn:Dock(TOP)
commentIn:DockMargin(0, 0, 0, S(16))

local bar = UIKit.Transparent(vgui.Create("DPanel", form))
bar:Dock(TOP)
bar:SetTall(S(48))

local saveBtn = UIKit.Button(bar, "ENREGISTRER L'ÉVALUATION →", "primary", function()
local ok = Computer.SendAction(Action.CREATE_EVAL, function()
net.WriteUInt(targetID, 32)
net.WriteUInt(rating, 3)
net.WriteString(commentIn:GetValue())
end)

if ok then
localUI.boussoleTab = "list"
end
end)
saveBtn:Dock(RIGHT)

return
end

UIKit.TableHeader(parent, {
{frac = 0.14, label = "Date", sort = "desc"},
{frac = 0.22, label = "Militaire"},
{frac = 0.20, label = "Évaluateur"},
{frac = 0.10, label = "Note"},
{frac = 0.34, label = "Appréciation"},
})

local evals = data.evals or {}
UIKit.Footer(parent, tostring(#evals) .. " évaluation(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #evals == 0 then
UIKit.Empty(scroll, "Aucune évaluation enregistrée.")

return
end

for i, e in ipairs(evals) do
local tone = e.rating >= 4 and "success" or (e.rating == 3 and "accent" or "warning")
UIKit.TableRow(scroll, {
{frac = 0.14, text = Computer.FormatDate(e.createdAt), mono = true, muted = true},
{frac = 0.22, text = e.subjectName, bold = true},
{frac = 0.20, text = e.evaluatorName, muted = true},
{frac = 0.10, text = tostring(e.rating) .. " / 5", pill = true, tone = tone},
{frac = 0.34, text = e.comment, muted = true},
}, i % 2 == 0, false)
end
end

Apps.ralliement = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "RALLIEMENT", "Effectifs et présence en service", "Actualiser", function()
Computer.RefreshActiveApp()
end)

if not data then
UIKit.Empty(parent, "Chargement des effectifs...")

return
end

local totalRegistered = 0

for _, t in ipairs(data.totals or {}) do
totalRegistered = totalRegistered + (t.total or 0)
end

local kpiRow = UIKit.Transparent(vgui.Create("DPanel", parent))
kpiRow:Dock(TOP)
kpiRow:SetTall(S(88))
kpiRow:DockMargin(0, 0, 0, S(14))

local cards = {
UIKit.Card(kpiRow, "En service", tostring(#(data.online or {})), "Militaires en ligne", "success"),
UIKit.Card(kpiRow, "Régiments", tostring(#(data.regiments or {})), "Unités de la faction", "accent"),
UIKit.Card(kpiRow, "Inscrits", tostring(totalRegistered), "Dossiers enregistrés", "accent"),
}

kpiRow.PerformLayout = function(_, w, h)
local gap = S(12)
local cw = math.floor((w - gap * 2) / 3)

for i, c in ipairs(cards) do
c:SetPos((i - 1) * (cw + gap), 0)
c:SetSize(cw, h)
end
end

local filterBar = UIKit.Transparent(vgui.Create("DPanel", parent))
filterBar:Dock(TOP)
filterBar:SetTall(S(48))
filterBar:DockMargin(0, 0, 0, S(16))

local listScroll
local footerBar
local populate

local search = UIKit.SearchBox(filterBar, "Rechercher par nom ou matricule...", localUI.ralliementQuery, function(v)
localUI.ralliementQuery = v

if isfunction(populate) then
populate()
end
end)
search:Dock(LEFT)
search:SetWide(S(444))
search:DockMargin(0, S(2), S(14), S(2))

local regOpts = {"Tous les régiments"}

for _, reg in ipairs(data.regiments or {}) do
regOpts[#regOpts + 1] = reg.short
end

local regIdx = 1

for i, r in ipairs(regOpts) do
if r == localUI.ralliementReg then
regIdx = i
break
end
end

local regDrop = UIKit.Combo(filterBar, regOpts, regIdx, function(v)
localUI.ralliementReg = v

if isfunction(populate) then
populate()
end
end)
regDrop:Dock(LEFT)
regDrop:SetWide(S(308))
regDrop:DockMargin(0, S(2), 0, S(2))

UIKit.TableHeader(parent, {
{frac = 0.24, label = "Militaire"},
{frac = 0.12, label = "Matricule"},
{frac = 0.12, label = "Grade"},
{frac = 0.16, label = "Régiment"},
{frac = 0.22, label = "Spécialité"},
{frac = 0.14, label = "État"},
})

footerBar = UIKit.Footer(parent, "0 militaire(s)", 1, 1)
listScroll = UIKit.Scroll(parent)

populate = function()
listScroll:Clear()

local needle = string.lower(string.Trim(localUI.ralliementQuery or ""))
local count = 0

for _, m in ipairs(data.online or {}) do
local regOk = localUI.ralliementReg == "Tous les régiments" or m.regimentShort == localUI.ralliementReg
local txtOk = needle == ""
or string.find(string.lower(m.name), needle, 1, true)
or string.find(string.lower(m.matricule), needle, 1, true)

if regOk and txtOk then
count = count + 1
local stateTxt = m.detained and "Détenu" or (m.alive and "En service" or "Hors combat")
local stateTone = m.detained and "danger" or (m.alive and "success" or "warning")

UIKit.TableRow(listScroll, {
{frac = 0.24, text = m.name, bold = true},
{frac = 0.12, text = m.matricule, mono = true, muted = true},
{frac = 0.12, text = m.rankShort, bold = true, accent = true},
{frac = 0.16, text = m.regimentShort, muted = true},
{frac = 0.22, text = m.jobName, muted = true},
{frac = 0.14, text = stateTxt, pill = true, tone = stateTone},
}, count % 2 == 0, false)
end
end

footerBar:SetInfo(tostring(count) .. " militaire(s)", 1, 1)

if count == 0 then
UIKit.Empty(listScroll, "Aucun militaire en service ne correspond.")
end
end

populate()
end

Apps.balance = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "DISCIPLINE", "Prévôtale & Commandement", "Actualiser", function()
Computer.RefreshActiveApp()
end)

UIKit.Tabs(parent, {
{key = "propose", label = "Mesure disciplinaire"},
{key = "warnings", label = "Avertissements"},
{key = "detention", label = "Détention"},
}, localUI.balanceTab, function(k)
localUI.balanceTab = k
Computer.RebuildView()
end)

if not data then
UIKit.Empty(parent, "Chargement du registre disciplinaire...")

return
end

if localUI.balanceTab == "propose" then
local rightCard = vgui.Create("DPanel", parent)
rightCard:Dock(RIGHT)
rightCard:SetWide(S(360))
rightCard:DockMargin(S(18), 0, 0, 0)
rightCard:DockPadding(S(18), S(18), S(18), S(18))
rightCard.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local cardHead = UIKit.WrappedText(rightCard, "Mesures possibles", "title")
cardHead:DockMargin(0, 0, 0, S(14))

local fontItem = UI.GetFont("body14")

for i, measure in ipairs(Computer.DisciplineMeasures) do
local active = localUI.balanceMeasureIdx == i
local row = vgui.Create("DButton", rightCard)
row:Dock(TOP)
row:SetTall(S(42))
row:DockMargin(0, 0, 0, S(6))
row:SetText("")
row:SetCursor("hand")

row.Paint = function(self, w, h)
local P = UIKit.Palette()

if active then
R.Rect(0, 0, w, h, 4, P.selected)
R.Outline(0, 0, w, h, 4, P.accent, 1)
elseif self:IsHovered() then
R.Rect(0, 0, w, h, 4, P.hover)
end

local col = active and P.accent or P.text
draw.SimpleText(measure, fontItem, S(14), h * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if active then
UI.Icon("check", w - S(28), (h - S(16)) * 0.5, S(16), P.accent)
end
end

row.DoClick = function()
localUI.balanceMeasureIdx = i
Computer.RebuildView()
end
end

local notice = UIKit.WrappedText(
rightCard,
"Seul le blocage d'avancement est limité à sept jours.\n\nAutorité de décision  /  État-Major",
"meta12",
UIKit.Palette().muted
)
notice:Dock(BOTTOM)

local left = UIKit.Scroll(parent)
local targetOpts = {}

for _, t in ipairs(data.targets or {}) do
targetOpts[#targetOpts + 1] = {
label = t.rankShort .. " " .. t.name .. "  /  " .. t.regimentShort,
value = t,
}
end

local selectedTarget = targetOpts[1] and targetOpts[1].value or nil

local l1 = UIKit.WrappedText(left, "Militaire")
l1:DockMargin(0, S(4), 0, S(6))
local tDrop = UIKit.Combo(left, targetOpts, 1, function(v)
selectedTarget = v
end)
tDrop:Dock(TOP)
tDrop:DockMargin(0, 0, 0, S(12))

local l2 = UIKit.WrappedText(left, "Motif obligatoire")
l2:DockMargin(0, 0, 0, S(6))
local reasonIn = UIKit.Input(left, "Décrivez les faits constatés et la date...", "", true, S(120))
reasonIn:Dock(TOP)
reasonIn:DockMargin(0, 0, 0, S(12))

local l3 = UIKit.WrappedText(left, "Justificatif (optionnel)")
l3:DockMargin(0, 0, 0, S(6))
local proofIn = UIKit.Input(left, "Ex. Registre de présence, rapport d'incident...", "", false)
proofIn:Dock(TOP)
proofIn:DockMargin(0, 0, 0, S(18))

local bar = UIKit.Transparent(vgui.Create("DPanel", left))
bar:Dock(TOP)
bar:SetTall(S(48))

local function sendMeasure(mode)
if not selectedTarget then
Computer.ShowToast(false, "Aucun militaire cible disponible.")

return
end

local measureName = Computer.DisciplineMeasures[localUI.balanceMeasureIdx] or "Blâme"
Computer.SendAction(Action.ISSUE_WARNING, function()
net.WriteUInt(mode, 2)
net.WriteString(selectedTarget.steamID64)
net.WriteString(selectedTarget.name)
net.WriteString(measureName)
net.WriteString(reasonIn:GetValue())
local proofVal = proofIn:GetValue()
local hasProof = isstring(proofVal) and string.Trim(proofVal) ~= ""
net.WriteBool(hasProof)

if hasProof then
net.WriteString(proofVal)
end
end)
end

local txBtn = UIKit.Button(bar, "TRANSMETTRE À L'ÉTAT-MAJOR →", "primary", function()
sendMeasure(2)
end)
txBtn:Dock(RIGHT)
txBtn:DockMargin(S(8), 0, 0, 0)

local draftBtn = UIKit.Button(bar, "ENREGISTRER LE BROUILLON", "secondary", function()
sendMeasure(3)
end)
draftBtn:Dock(RIGHT)
draftBtn:DockMargin(S(8), 0, 0, 0)

if data.canWarn then
local warnBtn = UIKit.Button(bar, "AVERTIR (STAFF)", "danger", function()
sendMeasure(1)
end)
warnBtn:Dock(LEFT)
end

return
end

if localUI.balanceTab == "warnings" then
UIKit.TableHeader(parent, {
{frac = 0.14, label = "Date", sort = "desc"},
{frac = 0.20, label = "Cible"},
{frac = 0.18, label = "Auteur"},
{frac = 0.34, label = "Motif"},
{frac = 0.14, label = "Statut"},
})

local list = data.warnings or {}
UIKit.Footer(parent, tostring(#list) .. " avertissement(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #list == 0 then
UIKit.Empty(scroll, "Aucun avertissement enregistré.")

return
end

for i, w in ipairs(list) do
UIKit.TableRow(scroll, {
{frac = 0.14, text = Computer.FormatDate(w.createdAt), mono = true, muted = true},
{frac = 0.20, text = w.targetName, bold = true},
{frac = 0.18, text = w.actorName, muted = true},
{frac = 0.34, text = w.reason, muted = true},
{frac = 0.14, text = w.active and "Actif" or "Archivé", pill = true, tone = w.active and "danger" or "muted"},
}, i % 2 == 0, false)
end

return
end

UIKit.TableHeader(parent, {
{frac = 0.26, label = "Détenu"},
{frac = 0.18, label = "Temps restant"},
{frac = 0.40, label = "Motif d'incarcération"},
{frac = 0.16, label = "Action"},
})

local sentences = data.sentences or {}
UIKit.Footer(parent, tostring(#sentences) .. " incarcération(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #sentences == 0 then
UIKit.Empty(scroll, "Aucune incarcération active dans votre faction.")

return
end

for i, s in ipairs(sentences) do
local mins = math.ceil((s.remaining or 0) / 60)
UIKit.TableRow(scroll, {
{frac = 0.26, text = s.name, bold = true},
{frac = 0.18, text = tostring(mins) .. " min", mono = true, accent = true},
{frac = 0.40, text = s.reason, muted = true},
{
frac = 0.16,
text = data.canUnjail and "Libérer" or "En cellule",
pill = true,
tone = data.canUnjail and "warning" or "danger",
},
}, i % 2 == 0, false, data.canUnjail and function()
Computer.SendAction(Action.UNJAIL_PLAYER, function()
net.WriteUInt(s.charID, 32)
end)
end or nil)
end
end

Apps.bastion = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "BASTION", "Commandement et notes de service", "PUBLIER UNE NOTE →", function()
localUI.bastionTab = "publish"
Computer.RebuildView()
end)

local tabs = {{key = "bulletins", label = "Notes & Convocations"}}

if data and data.canPublish then
tabs[#tabs + 1] = {key = "publish", label = "Publier une note"}
end

UIKit.Tabs(parent, tabs, localUI.bastionTab, function(k)
localUI.bastionTab = k
Computer.RebuildView()
end)

if not data then
UIKit.Empty(parent, "Chargement du centre de commandement...")

return
end

if localUI.bastionTab == "publish" and data.canPublish then
local form = UIKit.Scroll(parent)
local urgency = "normal"
local scope = ""
local scopeOpts = {}

if data.canFactionScope then
scopeOpts[#scopeOpts + 1] = {label = "Toute la faction", value = ""}
end

local sessionReg = Computer.ClientState.session and Computer.ClientState.session.regimentID or ""

for _, reg in ipairs(data.regiments or {}) do
if data.canFactionScope or reg.id == sessionReg then
scopeOpts[#scopeOpts + 1] = {label = reg.short .. " — " .. reg.name, value = reg.id}
end
end

if #scopeOpts == 0 then
UIKit.Empty(form, "Affectation régimentaire requise pour publier une note de service.")

return
end

scope = scopeOpts[1].value

local l1 = UIKit.WrappedText(form, "Titre de la convocation / note")
l1:DockMargin(0, S(4), 0, S(6))
local titleIn = UIKit.Input(form, "Ex. Rassemblement général 20h00", "", false)
titleIn:Dock(TOP)
titleIn:DockMargin(0, 0, 0, S(12))

local l2 = UIKit.WrappedText(form, "Urgence")
l2:DockMargin(0, 0, 0, S(6))
local urgDrop = UIKit.Combo(form, {
{label = "Normal", value = "normal"},
{label = "Important", value = "important"},
{label = "Urgent", value = "urgent"},
}, 1, function(v)
urgency = v
end)
urgDrop:Dock(TOP)
urgDrop:DockMargin(0, 0, 0, S(12))

local l3 = UIKit.WrappedText(form, "Diffusion")
l3:DockMargin(0, 0, 0, S(6))
local scopeDrop = UIKit.Combo(form, scopeOpts, 1, function(v)
scope = v
end)
scopeDrop:Dock(TOP)
scopeDrop:DockMargin(0, 0, 0, S(12))

local l4 = UIKit.WrappedText(form, "Date d'événement (optionnel)")
l4:DockMargin(0, 0, 0, S(6))
local dateIn = UIKit.Input(form, "Ex. 16/12/2026 20:00", "", false)
dateIn:Dock(TOP)
dateIn:DockMargin(0, 0, 0, S(12))

local l5 = UIKit.WrappedText(form, "Contenu")
l5:DockMargin(0, 0, 0, S(6))
local bodyIn = UIKit.Input(form, "Ordres, consignes ou convocation...", "", true, S(130))
bodyIn:Dock(TOP)
bodyIn:DockMargin(0, 0, 0, S(16))

local bar = UIKit.Transparent(vgui.Create("DPanel", form))
bar:Dock(TOP)
bar:SetTall(S(48))

local pubBtn = UIKit.Button(bar, "PUBLIER LA NOTE →", "primary", function()
local urgencyCode = Computer.UrgencyCode[urgency] or Computer.UrgencyCode.normal
local ok = Computer.SendAction(Action.POST_BULLETIN, function()
net.WriteString(titleIn:GetValue())
net.WriteString(bodyIn:GetValue())
net.WriteUInt(urgencyCode, 2)
local hasScope = isstring(scope) and scope ~= ""
net.WriteBool(hasScope)

if hasScope then
net.WriteString(scope)
end

local dtVal = dateIn:GetValue()
local hasDate = isstring(dtVal) and string.Trim(dtVal) ~= ""
net.WriteBool(hasDate)

if hasDate then
net.WriteString(dtVal)
end
end)

if ok then
localUI.bastionTab = "bulletins"
end
end)
pubBtn:Dock(RIGHT)

return
end

local kpiRow = UIKit.Transparent(vgui.Create("DPanel", parent))
kpiRow:Dock(TOP)
kpiRow:SetTall(S(88))
kpiRow:DockMargin(0, 0, 0, S(14))

local cards = {
UIKit.Card(kpiRow, "En service", tostring(data.onlineCount or 0), "Faction active", "success"),
UIKit.Card(kpiRow, "Permissions", tostring(data.pendingLeaves or 0), "En attente de décision", "warning"),
UIKit.Card(kpiRow, "Rapports", tostring(data.openReports or 0), "Transmis à traiter", "accent"),
}

kpiRow.PerformLayout = function(_, w, h)
local gap = S(12)
local cw = math.floor((w - gap * 2) / 3)

for i, c in ipairs(cards) do
c:SetPos((i - 1) * (cw + gap), 0)
c:SetSize(cw, h)
end
end

UIKit.TableHeader(parent, {
{frac = 0.14, label = "Date", sort = "desc"},
{frac = 0.14, label = "Urgence"},
{frac = 0.28, label = "Titre"},
{frac = 0.20, label = "Auteur"},
{frac = 0.24, label = "Détail"},
})

local bulletins = data.bulletins or {}
UIKit.Footer(parent, tostring(#bulletins) .. " note(s) de service", 1, 1)

local scroll = UIKit.Scroll(parent)

if #bulletins == 0 then
UIKit.Empty(scroll, "Aucune note de service publiée.")

return
end

for i, b in ipairs(bulletins) do
local tone = b.urgency == "urgent" and "danger" or (b.urgency == "important" and "warning" or "accent")
UIKit.TableRow(scroll, {
{frac = 0.14, text = Computer.FormatDate(b.createdAt), mono = true, muted = true},
{frac = 0.14, text = Computer.UrgencyLabels[b.urgency] or b.urgency, pill = true, tone = tone},
{frac = 0.28, text = b.title, bold = true},
{frac = 0.20, text = b.authorName, muted = true},
{frac = 0.24, text = b.body, muted = true},
}, i % 2 == 0, false)
end
end

Apps.sesame = function(parent, data, UIKit)
UIKit.Header(parent, "SÉSAME", "Administration & Droits", "Actualiser", function()
Computer.RefreshActiveApp()
end)

UIKit.Tabs(parent, {
{key = "terminals", label = "Postes sur la carte"},
{key = "players", label = "Effectifs & Rangs"},
{key = "privileges", label = "Privilèges CAMI"},
}, localUI.sesameTab, function(k)
localUI.sesameTab = k
Computer.RebuildView()
end)

UIKit.InfoBar(
parent,
"Commandes console : mrp_computer_placer [faction] [label]  ·  mrp_computer_supprimer"
)

if not data then
UIKit.Empty(parent, "Chargement des données d'administration...")

return
end

if data.denied then
UIKit.Empty(parent, "Accès réservé à l'administration.")

return
end

if localUI.sesameTab == "terminals" then
UIKit.TableHeader(parent, {
{frac = 0.12, label = "ID SQL"},
{frac = 0.28, label = "Libellé"},
{frac = 0.16, label = "Faction"},
{frac = 0.44, label = "Position (" .. tostring(data.mapName or "") .. ")"},
})

local scroll = UIKit.Scroll(parent)
local terms = data.terminals or {}

if #terms == 0 then
UIKit.Empty(scroll, "Aucun poste Common Computer placé sur cette carte.")

return
end

for i, t in ipairs(terms) do
UIKit.TableRow(scroll, {
{frac = 0.12, text = t.permaID > 0 and ("#" .. tostring(t.permaID)) or "Temp", mono = true, accent = t.permaID > 0},
{frac = 0.28, text = t.label, bold = true},
{frac = 0.16, text = t.faction ~= "" and t.faction or "Partagé", pill = true, tone = "accent"},
{frac = 0.44, text = t.pos, mono = true, muted = true},
}, i % 2 == 0, false)
end
elseif localUI.sesameTab == "players" then
UIKit.TableHeader(parent, {
{frac = 0.22, label = "Joueur"},
{frac = 0.22, label = "Personnage"},
{frac = 0.14, label = "Faction"},
{frac = 0.16, label = "Régiment"},
{frac = 0.12, label = "PARAGON"},
{frac = 0.14, label = "SteamID64"},
})

local scroll = UIKit.Scroll(parent)

for i, p in ipairs(data.players or {}) do
UIKit.TableRow(scroll, {
{frac = 0.22, text = p.nick, bold = true},
{frac = 0.22, text = p.charName, muted = true},
{frac = 0.14, text = p.faction, muted = true},
{frac = 0.16, text = p.regiment, muted = true},
{frac = 0.12, text = p.staffRank, pill = true, tone = p.staffRank ~= "user" and "warning" or "muted"},
{frac = 0.14, text = p.steamID64, mono = true, muted = true},
}, i % 2 == 0, false)
end
else
UIKit.TableHeader(parent, {
{frac = 0.72, label = "Privilège CAMI"},
{frac = 0.28, label = "État sur votre compte"},
})

local scroll = UIKit.Scroll(parent)

for i, pr in ipairs(data.privileges or {}) do
UIKit.TableRow(scroll, {
{frac = 0.72, text = pr.name, mono = true, bold = true},
{
frac = 0.28,
text = pr.granted and "Accordé" or "Refusé",
pill = true,
tone = pr.granted and "success" or "muted",
},
}, i % 2 == 0, false)
end
end
end

