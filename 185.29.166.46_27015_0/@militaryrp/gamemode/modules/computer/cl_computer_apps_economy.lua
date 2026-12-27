-- oink.industries
-- lua source: @militaryrp/gamemode/modules/computer/cl_computer_apps_economy.lua
local Computer = ParadoxMRP.Computer
local Apps = Computer.ClientApps
local Action = Computer.Action
local UI = Paradox.UI
local R = UI.Renderer

local localUI = {
relaisTab = "dossiers",
relaisQuery = "",
selectedLoanID = nil,
tresorTab = "ledger",
selectedBudgetID = nil,
mercureTab = "salaries",
souteTab = "catalog",
souteQuery = "",
}

local COOKIE_HIDE_FOB_INCOME = "paradoxmrp_ledger_hide_fob"
local FOB_FILTER_LABEL = "Masquer les revenus FOB / secteurs"

local function getHideFobIncome()
return cookie.GetNumber(COOKIE_HIDE_FOB_INCOME, 0) == 1
end

local function setHideFobIncome(hidden)
cookie.Set(COOKIE_HIDE_FOB_INCOME, hidden and "1" or "0")
end

local LEDGER_CATEGORY_LABELS = {
capture_income = "Revenu FOB",
request = "Demande",
allocation = "Dotation",
regiment_transfer = "Virement",
deposit = "Versement",
withdrawal = "Retrait",
theft = "Recel",
vehicle = "Achat de véhicule",
repair = "Réparation",
loan = "Prêt ou aide",
repayment = "Remboursement",
bonus = "Prime",
transfer = "Virement",
vehicle_requisition = "Réquisition",
vehicle_refund = "Restitution",
armory_weapon = "Dotation",
armory_attachment = "Accessoire",
armory_refund = "Restitution",
salary = "Solde",
interest = "Intérêts",
}

local function formatLedgerAccount(raw)
if raw == "world:capture" then
return "Secteurs / FOB"
end

return raw
end

local LOAN_LABELS = {
offered = "Proposé",
active = "En cours",
repaid = "Remboursé",
granted = "Aide versée",
rejected = "Refusé",
cancelled = "Annulé",
}

local function loanTone(status)
if status == "repaid" or status == "granted" then
return "success"
end

if status == "active" then
return "accent"
end

if status == "offered" then
return "warning"
end

return "danger"
end

local function budgetTone(status)
if status == "approved" then
return "success"
end

if status == "rejected" then
return "danger"
end

return "warning"
end

local function budgetLabel(status)
if status == "approved" then
return "Approuvée"
end

if status == "rejected" then
return "Refusée"
end

return "En attente"
end

local function renderLoanDetail(detail, loan, data, UIKit)
local S = UIKit.S
local ref = (loan.repayable and "PR-" or "AI-") .. string.format("%03d", loan.id)
local fontTitle = UI.GetFont("title")
local fontAmt = UI.GetFont("headline")
local fontBody = UI.GetFont("body14")
local fontMeta = UI.GetFont("meta12")

local head = vgui.Create("DPanel", detail)
head:Dock(TOP)
head:SetTall(S(116))
head:DockMargin(0, 0, 0, S(14))
head:SetPaintBackground(false)
head.paradoxSurface = "none"

local headTitle = ref .. "  /  " .. loan.lenderShort .. " → " .. loan.borrowerShort
local stLabel = LOAN_LABELS[loan.status] or loan.status
local loanAmtText = Computer.FormatMoney(loan.amount)
local loanToneVal = loanTone(loan.status)

head.Paint = function(_, w, h)
local P = UIKit.Palette()
draw.SimpleText(headTitle, fontTitle, 0, S(4), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

local pBg, pFg = UIKit.PillColor(loanToneVal)
surface.SetFont(fontMeta)
local tw = surface.GetTextSize(stLabel)
local pw = tw + S(22)
R.Rect(w - pw, S(4), pw, S(26), 2, pBg)
draw.SimpleText(stLabel, fontMeta, w - pw * 0.5, S(17), pFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

draw.SimpleText(loanAmtText, fontAmt, 0, S(40), P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(loan.reason, fontBody, 0, S(86), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
surface.SetDrawColor(P.border)
surface.DrawRect(0, h - 1, w, 1)
end

local function addKV(label, val, accent)
local row = vgui.Create("DPanel", detail)
row:Dock(TOP)
row:SetTall(S(36))
row:DockMargin(0, 0, 0, S(4))
row:SetPaintBackground(false)
row.paradoxSurface = "none"
local valStr = tostring(val)
row.Paint = function(_, w, h)
local P = UIKit.Palette()
draw.SimpleText(label, fontBody, 0, h * 0.5, P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(
valStr,
fontBody,
w,
h * 0.5,
accent and P.accent or P.text,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
end
end

addKV("Prêteur", loan.lenderShort, false)
addKV("Emprunteur", loan.borrowerShort, false)
addKV("Nature", loan.repayable and "Prêt remboursable" or "Aide financière", false)
addKV("Création", Computer.FormatDate(loan.createdAt, true), false)

if loan.repayable then
addKV("Échéance unique", loan.dueAt > 0 and Computer.FormatDate(loan.dueAt, true) or "À acceptation", false)
addKV("Solde restant dû", Computer.FormatMoney(loan.remaining), true)

local prog = vgui.Create("DPanel", detail)
prog:Dock(TOP)
prog:SetTall(S(18))
prog:DockMargin(0, S(6), 0, S(12))
prog:SetPaintBackground(false)
prog.paradoxSurface = "none"
local paid = math.max(0, loan.amount - loan.remaining)
local frac = loan.amount > 0 and math.Clamp(paid / loan.amount, 0, 1) or 0
prog.Paint = function(_, w)
local P = UIKit.Palette()
R.Rect(0, S(6), w, S(6), 3, P.raised)

if frac > 0 then
R.Rect(0, S(6), math.max(S(6), w * frac), S(6), 3, P.accent)
end
end
end

local actions = UIKit.Transparent(vgui.Create("DPanel", detail))
actions:Dock(BOTTOM)
actions:SetTall(S(54))
actions:DockMargin(0, S(10), 0, 0)

if data.isChief then
local isBorrower = loan.borrower == data.regimentID
local isLender = loan.lender == data.regimentID

if loan.status == "offered" and isBorrower then
local acceptBtn = UIKit.Button(actions, "ACCEPTER →", "primary", function()
Computer.SendAction(Action.DECIDE_LOAN, function()
net.WriteUInt(loan.id, 32)
net.WriteUInt(1, 2)
end)
end)
acceptBtn:Dock(LEFT)
acceptBtn:DockMargin(0, S(4), S(10), S(4))

local rejectBtn = UIKit.Button(actions, "REFUSER", "danger", function()
Computer.SendAction(Action.DECIDE_LOAN, function()
net.WriteUInt(loan.id, 32)
net.WriteUInt(2, 2)
end)
end)
rejectBtn:Dock(LEFT)
rejectBtn:DockMargin(0, S(4), 0, S(4))
elseif loan.status == "offered" and isLender then
local cancelBtn = UIKit.Button(actions, "ANNULER L'OFFRE", "danger", function()
Computer.SendAction(Action.DECIDE_LOAN, function()
net.WriteUInt(loan.id, 32)
net.WriteUInt(3, 2)
end)
end)
cancelBtn:Dock(LEFT)
cancelBtn:DockMargin(0, S(4), 0, S(4))
elseif loan.status == "active" and loan.repayable and isBorrower and loan.remaining > 0 then
local amtIn = UIKit.Input(actions, "Montant à rembourser...", tostring(loan.remaining), false)
amtIn:Dock(LEFT)
amtIn:SetWide(S(200))
amtIn:DockMargin(0, S(4), S(10), S(4))

local repayBtn = UIKit.Button(actions, "REMBOURSER →", "primary", function()
local amt = math.floor(tonumber(amtIn:GetValue()) or 0)

if amt <= 0 or amt > loan.remaining then
Computer.ShowToast(false, "Montant invalide (max " .. Computer.FormatMoney(loan.remaining) .. ").")

return
end

Computer.SendAction(Action.REPAY_LOAN, function()
net.WriteUInt(loan.id, 32)
net.WriteUInt(amt, 30)
net.WriteUInt(loan.remaining, 30)
end)
end)
repayBtn:Dock(LEFT)
repayBtn:DockMargin(0, S(4), 0, S(4))
end
end

UIKit.InfoBar(
detail,
"À l'échéance, le solde restant est prélevé automatiquement, même à découvert."
)
end

Apps.relais = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "PRÊTS ENTRE RÉGIMENTS", "Relais · Logistique", "PROPOSER →", function()
localUI.relaisTab = "new"
Computer.RebuildView()
end)

UIKit.Tabs(parent, {
{key = "dossiers", label = "DOSSIERS"},
{key = "new", label = "NOUVELLE OFFRE"},
{key = "due", label = "ÉCHÉANCES"},
}, localUI.relaisTab, function(k)
localUI.relaisTab = k
Computer.RebuildView()
end)

if not data then
UIKit.Empty(parent, "Chargement des dossiers de prêts...")

return
end

if localUI.relaisTab == "new" then
local form = UIKit.Scroll(parent)

if not data.isChief then
UIKit.Empty(form, "Seul un chef de régiment désigné peut proposer un prêt ou une aide.")

return
end

local regOpts = {}

for _, r in ipairs(data.compatibleRegiments or {}) do
regOpts[#regOpts + 1] = {label = r.short .. " — " .. r.name, value = r.id}
end

if #regOpts == 0 then
UIKit.Empty(form, "Aucun autre régiment compatible dans votre corps.")

return
end

local borrower = regOpts[1].value
local repayable = true

local balLbl = UIKit.WrappedText(
form,
"Caisse disponible (" .. data.regimentShort .. ") : " .. Computer.FormatMoney(data.unitBalance or 0),
"label14",
UIKit.Palette().accent
)
balLbl:DockMargin(0, S(4), 0, S(14))

local l1 = UIKit.WrappedText(form, "Régiment bénéficiaire")
l1:DockMargin(0, 0, 0, S(6))
local bDrop = UIKit.Combo(form, regOpts, 1, function(v)
borrower = v
end)
bDrop:Dock(TOP)
bDrop:DockMargin(0, 0, 0, S(12))

local l2 = UIKit.WrappedText(form, "Nature de l'opération")
l2:DockMargin(0, 0, 0, S(6))
local loanDays = math.floor((data.loanSeconds or 604800) / 86400)
local nDrop = UIKit.Combo(form, {
{label = "Prêt remboursable (échéance " .. loanDays .. " j)", value = true},
{label = "Aide non remboursable", value = false},
}, 1, function(v)
repayable = v == true
end)
nDrop:Dock(TOP)
nDrop:DockMargin(0, 0, 0, S(12))

local currency = ParadoxMRP.GetCurrency(Computer.ClientState.session and Computer.ClientState.session.faction)
local l3 = UIKit.WrappedText(form, "Montant (" .. currency .. ")")
l3:DockMargin(0, 0, 0, S(6))
local amtIn = UIKit.Input(form, "Ex. 5000", "", false)
amtIn:Dock(TOP)
amtIn:DockMargin(0, 0, 0, S(12))

local l4 = UIKit.WrappedText(form, "Motif / Justificatif")
l4:DockMargin(0, 0, 0, S(6))
local reasonIn = UIKit.Input(form, "Ex. Entretien des locaux ou dotation matériel...", "", true, S(100))
reasonIn:Dock(TOP)
reasonIn:DockMargin(0, 0, 0, S(16))

local bar = UIKit.Transparent(vgui.Create("DPanel", form))
bar:Dock(TOP)
bar:SetTall(S(48))

local submitBtn = UIKit.Button(bar, "TRANSMETTRE L'OFFRE →", "primary", function()
local amt = math.floor(tonumber(amtIn:GetValue()) or 0)

if amt <= 0 then
Computer.ShowToast(false, "Montant positif requis.")

return
end

local ok = Computer.SendAction(Action.OFFER_LOAN, function()
net.WriteString(borrower)
net.WriteUInt(amt, 30)
net.WriteBool(repayable)
net.WriteString(reasonIn:GetValue())
end)

if ok then
localUI.relaisTab = "dossiers"
end
end)
submitBtn:Dock(RIGHT)

return
end

local left = vgui.Create("DPanel", parent)
left:Dock(LEFT)
left:SetWide(S(380))
left:DockMargin(0, 0, S(18), 0)
left:DockPadding(S(14), S(14), S(14), S(14))
left.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local listScroll
local populateLoans

local search = UIKit.SearchBox(left, "Nom ou référence", localUI.relaisQuery, function(v)
localUI.relaisQuery = v

if isfunction(populateLoans) then
populateLoans()
end
end)
search:Dock(TOP)
search:DockMargin(0, 0, 0, S(12))

listScroll = UIKit.Scroll(left)

local detail = vgui.Create("DPanel", parent)
detail:Dock(FILL)
detail:DockPadding(S(22), S(18), S(22), S(18))
detail.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.surface)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local loans = data.loans or {}
local selectedLoan

for _, l in ipairs(loans) do
local dueOk = localUI.relaisTab ~= "due" or (l.status == "active" and l.repayable)

if dueOk and (l.id == localUI.selectedLoanID or not selectedLoan) then
selectedLoan = l

if l.id == localUI.selectedLoanID then
break
end
end
end

local fontReg = UI.GetFont("label14")
local fontMeta = UI.GetFont("meta12")

populateLoans = function()
listScroll:Clear()

local needle = string.lower(string.Trim(localUI.relaisQuery or ""))
local count = 0

for _, l in ipairs(loans) do
local dueOk = localUI.relaisTab ~= "due" or (l.status == "active" and l.repayable)
local ref = (l.repayable and "PR-" or "AI-") .. string.format("%03d", l.id)
local txtOk = needle == ""
or string.find(string.lower(ref), needle, 1, true)
or string.find(string.lower(l.lenderShort), needle, 1, true)
or string.find(string.lower(l.borrowerShort), needle, 1, true)

if dueOk and txtOk then
count = count + 1
local isSel = selectedLoan and selectedLoan.id == l.id
local card = vgui.Create("DButton", listScroll)
card:Dock(TOP)
card:SetTall(S(74))
card:DockMargin(0, 0, 0, S(6))
card:SetText("")
card:SetCursor("hand")

local pair = l.lenderShort .. " → " .. l.borrowerShort
local amtTxt = Computer.FormatMoney(l.amount)
local stTxt = LOAN_LABELS[l.status] or l.status
local stTone = loanTone(l.status)

card.Paint = function(self, w, h)
local P = UIKit.Palette()
local bg = isSel and P.selected or (self:IsHovered() and P.hover or P.surfaceAlt)
R.Rect(0, 0, w, h, 4, bg)
R.Outline(0, 0, w, h, 4, isSel and P.accent or P.border, 1)

draw.SimpleText(pair, fontReg, S(12), S(14), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(amtTxt, fontReg, w - S(12), S(14), P.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
draw.SimpleText(ref, fontMeta, S(12), S(44), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

local pBg, pFg = UIKit.PillColor(stTone)
surface.SetFont(fontMeta)
local pw = surface.GetTextSize(stTxt) + S(16)
R.Rect(w - pw - S(12), S(40), pw, S(22), 2, pBg)
draw.SimpleText(stTxt, fontMeta, w - pw * 0.5 - S(12), S(51), pFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

card.DoClick = function()
localUI.selectedLoanID = l.id
Computer.RebuildView()
end
end
end

if count == 0 then
UIKit.Empty(listScroll, "Aucun dossier de prêt.")
end
end

populateLoans()

if selectedLoan then
renderLoanDetail(detail, selectedLoan, data, UIKit)
else
UIKit.Empty(detail, "Sélectionnez un dossier ou créez une nouvelle offre.")
end
end

Apps.tresor = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "TRÉSOR", "Finances et trésorerie", "Actualiser", function()
Computer.RefreshActiveApp()
end)

if not data then
UIKit.Empty(parent, "Chargement des comptes financiers...")

return
end

local kpiRow = UIKit.Transparent(vgui.Create("DPanel", parent))
kpiRow:Dock(TOP)
kpiRow:SetTall(S(88))
kpiRow:DockMargin(0, 0, 0, S(14))

local bankLevel = "Niveau " .. (data.accountLevel or 1)
local cards = {
UIKit.Card(kpiRow, "Portefeuille", Computer.FormatMoney(data.wallet or 0), "Espèces sur soi", "accent"),
UIKit.Card(kpiRow, "Banque perso", Computer.FormatMoney(data.bank or 0), bankLevel, "success"),
UIKit.Card(kpiRow, "Caisse régiment", Computer.FormatMoney(data.unitBalance or 0), "Fonds de l'unité", "accent"),
}

if data.factionBalance ~= nil then
cards[#cards + 1] = UIKit.Card(
kpiRow,
"Trésorerie faction",
Computer.FormatMoney(data.factionBalance),
"Dotation commandement",
"warning"
)
end

kpiRow.PerformLayout = function(_, w, h)
local gap = S(12)
local cw = math.floor((w - gap * (#cards - 1)) / #cards)

for i, c in ipairs(cards) do
c:SetPos((i - 1) * (cw + gap), 0)
c:SetSize(cw, h)
end
end

local tabs = {
{key = "ledger", label = "Grand livre"},
{key = "budgets", label = "Demandes de budget"},
}

if data.canRequestBudget then
tabs[#tabs + 1] = {key = "new_budget", label = "Demander un budget"}
end

UIKit.Tabs(parent, tabs, localUI.tresorTab, function(k)
localUI.tresorTab = k
Computer.RebuildView()
end)

if localUI.tresorTab == "new_budget" and data.canRequestBudget then
local form = UIKit.Scroll(parent)
local currency = ParadoxMRP.GetCurrency(Computer.ClientState.session and Computer.ClientState.session.faction)
local l1 = UIKit.WrappedText(form, "Montant demandé (" .. currency .. ")")
l1:DockMargin(0, S(4), 0, S(6))
local amtIn = UIKit.Input(form, "Ex. 15000", "", false)
amtIn:Dock(TOP)
amtIn:DockMargin(0, 0, 0, S(12))

local l2 = UIKit.WrappedText(form, "Justification de la dotation")
l2:DockMargin(0, 0, 0, S(6))
local reasonIn = UIKit.Input(form, "Précisez l'affectation des fonds demandés...", "", true, S(120))
reasonIn:Dock(TOP)
reasonIn:DockMargin(0, 0, 0, S(16))

local bar = UIKit.Transparent(vgui.Create("DPanel", form))
bar:Dock(TOP)
bar:SetTall(S(48))

local btn = UIKit.Button(bar, "SOUMETTRE LA DEMANDE →", "primary", function()
local amt = math.floor(tonumber(amtIn:GetValue()) or 0)

if amt <= 0 then
Computer.ShowToast(false, "Montant positif requis.")

return
end

local ok = Computer.SendAction(Action.SUBMIT_BUDGET, function()
net.WriteUInt(amt, 30)
net.WriteString(reasonIn:GetValue())
end)

if ok then
localUI.tresorTab = "budgets"
end
end)
btn:Dock(RIGHT)

return
end

if localUI.tresorTab == "budgets" then
if data.canReviewBudget then
local revBar = UIKit.Transparent(vgui.Create("DPanel", parent))
revBar:Dock(BOTTOM)
revBar:SetTall(S(50))
revBar:DockMargin(0, S(8), 0, 0)

local decIn = UIKit.Input(revBar, "Motif de la décision budgétaire...", "", false)
decIn:Dock(FILL)
decIn:DockMargin(0, S(4), S(10), S(4))

local function review(approve)
if not localUI.selectedBudgetID then
Computer.ShowToast(false, "Sélectionnez une demande en attente.")

return
end

Computer.SendAction(Action.REVIEW_BUDGET, function()
net.WriteUInt(localUI.selectedBudgetID, 32)
net.WriteBool(approve)
net.WriteString(decIn:GetValue())
end)
end

local rejBtn = UIKit.Button(revBar, "Refuser", "danger", function()
review(false)
end, S(110))
rejBtn:Dock(RIGHT)
rejBtn:DockMargin(S(8), S(4), 0, S(4))

local appBtn = UIKit.Button(revBar, "Approuver", "primary", function()
review(true)
end, S(120))
appBtn:Dock(RIGHT)
appBtn:DockMargin(S(8), S(4), 0, S(4))
end

UIKit.TableHeader(parent, {
{frac = 0.14, label = "Régiment"},
{frac = 0.18, label = "Demandeur"},
{frac = 0.16, label = "Montant"},
{frac = 0.36, label = "Motif"},
{frac = 0.16, label = "Statut"},
})

local list = data.budgets or {}
UIKit.Footer(parent, tostring(#list) .. " demande(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #list == 0 then
UIKit.Empty(scroll, "Aucune demande de budget enregistrée.")

return
end

for i, b in ipairs(list) do
UIKit.TableRow(scroll, {
{frac = 0.14, text = b.regiment, bold = true},
{frac = 0.18, text = b.requesterName, muted = true},
{frac = 0.16, text = Computer.FormatMoney(b.amount), mono = true, accent = true},
{frac = 0.36, text = b.reason, muted = true},
{frac = 0.16, text = budgetLabel(b.status), pill = true, tone = budgetTone(b.status)},
}, i % 2 == 0, b.id == localUI.selectedBudgetID, function()
localUI.selectedBudgetID = b.id
Computer.RebuildView()
end)
end

return
end

local hideFob = getHideFobIncome()
local filterBar = UIKit.Transparent(vgui.Create("DPanel", parent))
filterBar:Dock(TOP)
filterBar:SetTall(S(34))
filterBar:DockMargin(0, 0, 0, S(8))

local boxSize = S(18)
local glyphSize = S(12)
local fontLabel = UI.GetFont("body14")
surface.SetFont(fontLabel)
local labelW = surface.GetTextSize(FOB_FILTER_LABEL)
local toggle = vgui.Create("DButton", filterBar)
toggle:Dock(LEFT)
toggle:SetWide(boxSize + S(14) + labelW)
toggle:SetText("")
toggle:SetCursor("hand")

toggle.Paint = function(self, _, h)
local P = UIKit.Palette()
local hovered = self:IsHovered()
local by = math.floor((h - boxSize) * 0.5)

if hideFob then
R.Rect(0, by, boxSize, boxSize, 0, P.accent)
UI.Icon("check", (boxSize - glyphSize) * 0.5, by + (boxSize - glyphSize) * 0.5, glyphSize, P.accentText)
else
R.Rect(0, by, boxSize, boxSize, 0, P.input)
R.Outline(0, by, boxSize, boxSize, 0, hovered and P.accent or P.border, 1)
end

draw.SimpleText(
FOB_FILTER_LABEL,
fontLabel,
boxSize + S(10),
h * 0.5,
hovered and P.text or P.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

toggle.DoClick = function()
setHideFobIncome(not hideFob)
Computer.RebuildView()
end

UIKit.TableHeader(parent, {
{frac = 0.14, label = "Date", sort = "desc"},
{frac = 0.16, label = "Catégorie"},
{frac = 0.22, label = "Débit → Crédit"},
{frac = 0.16, label = "Montant"},
{frac = 0.32, label = "Libellé"},
})

local rawLedger = data.ledger or {}
local ledger = {}
local hiddenFob = 0

for _, entry in ipairs(rawLedger) do
if hideFob and entry.category == "capture_income" then
hiddenFob = hiddenFob + 1
else
ledger[#ledger + 1] = entry
end
end

local footerText = hiddenFob > 0
and (tostring(#ledger) .. " écriture(s) · " .. tostring(hiddenFob) .. " revenu(s) FOB masqué(s)")
or (tostring(#ledger) .. " écriture(s)")
UIKit.Footer(parent, footerText, 1, 1)

local scroll = UIKit.Scroll(parent)

if #ledger == 0 then
local emptyMsg = hiddenFob > 0
and "Aucun mouvement hors revenus FOB."
or "Aucun mouvement enregistré dans le grand livre."
UIKit.Empty(scroll, emptyMsg)

return
end

for i, l in ipairs(ledger) do
local catLabel = LEDGER_CATEGORY_LABELS[l.category] or l.category
local catTone = l.category == "capture_income" and "success" or "accent"
local flow = formatLedgerAccount(l.debit) .. " → " .. formatLedgerAccount(l.credit)
UIKit.TableRow(scroll, {
{frac = 0.14, text = Computer.FormatDate(l.createdAt), mono = true, muted = true},
{frac = 0.16, text = catLabel, pill = true, tone = catTone},
{frac = 0.22, text = flow, mono = true, muted = true},
{frac = 0.16, text = Computer.FormatMoney(l.amount), bold = true},
{frac = 0.32, text = l.detail, muted = true},
}, i % 2 == 0, false)
end
end

Apps.mercure = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "MERCURE", "Cours économiques et barèmes", "Actualiser", function()
Computer.RefreshActiveApp()
end)

if not data then
UIKit.Empty(parent, "Chargement des indicateurs économiques...")

return
end

local kpiRow = UIKit.Transparent(vgui.Create("DPanel", parent))
kpiRow:Dock(TOP)
kpiRow:SetTall(S(88))
kpiRow:DockMargin(0, 0, 0, S(14))

local payMins = math.max(1, math.floor((data.paydayInterval or 300) / 60))
local loanDays = math.max(1, math.floor((data.loanSeconds or 604800) / 86400))
local loanVol = Computer.FormatMoney(data.activeLoansVolume or 0)
local cards = {
UIKit.Card(kpiRow, "Cycle de solde", tostring(payMins) .. " min", "Versement automatique", "accent"),
UIKit.Card(kpiRow, "Prêts actifs", tostring(data.activeLoansCount or 0), "Conventions en cours", "warning"),
UIKit.Card(kpiRow, "Encours prêts", loanVol, "Capital restant dû", "accent"),
UIKit.Card(kpiRow, "Durée prêt", tostring(loanDays) .. " jours", "Échéance standard", "success"),
}

kpiRow.PerformLayout = function(_, w, h)
local gap = S(12)
local cw = math.floor((w - gap * 3) / 4)

for i, c in ipairs(cards) do
c:SetPos((i - 1) * (cw + gap), 0)
c:SetSize(cw, h)
end
end

UIKit.Tabs(parent, {
{key = "salaries", label = "Barèmes de solde"},
{key = "units", label = "Trésoreries régimentaires"},
}, localUI.mercureTab, function(k)
localUI.mercureTab = k
Computer.RebuildView()
end)

if localUI.mercureTab == "salaries" then
UIKit.TableHeader(parent, {
{frac = 0.44, label = "Régiment"},
{frac = 0.28, label = "Solde par cycle"},
{frac = 0.28, label = "Dernière mise à jour"},
})

local list = data.salaries or {}
UIKit.Footer(parent, tostring(#list) .. " barème(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #list == 0 then
UIKit.Empty(scroll, "Aucun barème de solde défini pour cette faction.")

return
end

for i, s in ipairs(list) do
UIKit.TableRow(scroll, {
{frac = 0.44, text = s.regimentShort, bold = true},
{frac = 0.28, text = Computer.FormatMoney(s.amount), mono = true, accent = true},
{frac = 0.28, text = Computer.FormatDate(s.updatedAt, true), mono = true, muted = true},
}, i % 2 == 0, false)
end

return
end

UIKit.TableHeader(parent, {
{frac = 0.56, label = "Régiment"},
{frac = 0.44, label = "Solde en caisse"},
})

local units = data.unitFunds or {}
UIKit.Footer(parent, tostring(#units) .. " caisse(s) régimentaire(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #units == 0 then
UIKit.Empty(scroll, "Aucune caisse régimentaire ouverte.")

return
end

for i, u in ipairs(units) do
UIKit.TableRow(scroll, {
{frac = 0.56, text = u.regimentShort, bold = true},
{
frac = 0.44,
text = Computer.FormatMoney(u.balance),
mono = true,
accent = u.balance >= 0,
},
}, i % 2 == 0, false)
end
end

Apps.soute = function(parent, data, UIKit)
local S = UIKit.S

UIKit.Header(parent, "SOUTE", "Stocks, armurerie et livraisons", "Actualiser", function()
Computer.RefreshActiveApp()
end)

UIKit.Tabs(parent, {
{key = "catalog", label = "Catalogue armurerie"},
{key = "owned", label = "Mes acquisitions"},
{key = "orders", label = "Commandes véhicules"},
}, localUI.souteTab, function(k)
localUI.souteTab = k
Computer.RebuildView()
end)

if not data then
UIKit.Empty(parent, "Chargement des stocks...")

return
end

if localUI.souteTab == "orders" then
UIKit.TableHeader(parent, {
{frac = 0.12, label = "Réf."},
{frac = 0.20, label = "Régiment"},
{frac = 0.34, label = "Véhicule"},
{frac = 0.18, label = "Coût"},
{frac = 0.16, label = "Statut"},
})

local orders = data.orders or {}
UIKit.Footer(parent, tostring(#orders) .. " commande(s)", 1, 1)

local scroll = UIKit.Scroll(parent)

if #orders == 0 then
UIKit.Empty(scroll, "Aucune commande de véhicule enregistrée.")

return
end

for i, o in ipairs(orders) do
UIKit.TableRow(scroll, {
{frac = 0.12, text = "#" .. tostring(o.id), mono = true, muted = true},
{frac = 0.20, text = o.regimentShort, bold = true},
{frac = 0.34, text = o.vehicle, bold = true},
{frac = 0.18, text = Computer.FormatMoney(o.price), mono = true, accent = true},
{frac = 0.16, text = budgetLabel(o.status), pill = true, tone = budgetTone(o.status)},
}, i % 2 == 0, false)
end

return
end

local listScroll
local populateItems

local bar = UIKit.Transparent(vgui.Create("DPanel", parent))
bar:Dock(TOP)
bar:SetTall(S(48))
bar:DockMargin(0, 0, 0, S(16))

local search = UIKit.SearchBox(bar, "Filtrer l'armurerie...", localUI.souteQuery, function(v)
localUI.souteQuery = v

if isfunction(populateItems) then
populateItems()
end
end)
search:Dock(LEFT)
search:SetWide(S(444))
search:DockMargin(0, S(2), 0, S(2))

UIKit.InfoBar(
parent,
"Budget d'achat faction : " .. Computer.FormatMoney(data.regimentBalance or 0)
.. " · Les achats s'effectuent auprès de l'armurier."
)

UIKit.TableHeader(parent, {
{frac = 0.32, label = "Équipement"},
{frac = 0.20, label = "Catégorie"},
{frac = 0.12, label = "Grade min."},
{frac = 0.16, label = "Tarif"},
{frac = 0.20, label = "Statut"},
})

listScroll = UIKit.Scroll(parent)

populateItems = function()
listScroll:Clear()

local needle = string.lower(string.Trim(localUI.souteQuery or ""))
local count = 0

for _, item in ipairs(data.items or {}) do
local ownOk = localUI.souteTab ~= "owned" or item.owned
local txtOk = needle == ""
or string.find(string.lower(item.name), needle, 1, true)
or string.find(string.lower(item.category), needle, 1, true)

if ownOk and txtOk then
count = count + 1
UIKit.TableRow(listScroll, {
{frac = 0.32, text = item.name, bold = true},
{frac = 0.20, text = item.category, muted = true},
{frac = 0.12, text = "G" .. tostring(item.minRank), mono = true, muted = true},
{frac = 0.16, text = Computer.FormatMoney(item.price), mono = true, accent = true},
{
frac = 0.20,
text = item.owned and "Acquis" or "Disponible",
pill = true,
tone = item.owned and "success" or "muted",
},
}, count % 2 == 0, false)
end
end

if count == 0 then
UIKit.Empty(listScroll, "Aucun équipement correspondant.")
end
end

populateItems()
end

