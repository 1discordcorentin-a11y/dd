-- oink.industries
-- lua source: @militaryrp/gamemode/modules/logistics/cl_logistics.lua
local UI = Paradox.UI
local C = UI.Theme.colors
local Logistics = ParadoxMRP.Logistics

local window
local MRPUI, R = ParadoxMRP.UI, UI.Renderer
local stateData = { faction = "", accounts = {}, loans = {}, requests = {}, ledger = {} }

local function requestState()
net.Start("ParadoxMRP:LogisticsRequest")
net.SendToServer()
end

local pendingDirectory, serial = nil, 0
net.Receive("ParadoxMRP:PaymentMembers", function()
local ticket, id = net.ReadUInt(32), net.ReadUInt(32)
local pending = pendingDirectory
if not pending or pending.serial ~= id or stateData.ticket ~= ticket or not IsValid(pending.panel)
or LocalPlayer():GetCharID() ~= stateData.characterID then return end
pendingDirectory = nil
if not net.ReadBool() then return pending.finish(nil, net.ReadString()) end
local count, size = net.ReadUInt(32), net.ReadUInt(7)
if size > 100 then return end
local members = {}
for i = 1, size do members[i] = {id = net.ReadUInt(32), name = net.ReadString()} end
pending.finish(members, count)
end)

local function openPayment(bank, S, regiment, transfer)
local parent = bank:GetParent()
local panel = vgui.Create("EditablePanel", parent)
panel:Dock(FILL)
bank:SetVisible(false)
local unit = ParadoxMRP.JobRegiments[regiment]
local recipient, count, choice, listID
local function money(n) return ParadoxMRP.FormatMoney(n, stateData.faction) end
local function button(text, x, y, w, style)
local item = MRPUI.LayoutButton(panel)
UI.Place(item, S(x), S(y), S(w), S(48))
item.paradoxVariant = style
item:SetText(text)
return item
end
local function field(hint, x, y, w)
local box = UI.TextEntry(panel)
UI.Place(box, S(x), S(y), S(w), S(48))
box.Entry:SetPlaceholderText(hint)
return box.Entry
end
local back = button("RETOUR AUX SOLDES", 740, 0, 236, "ghost")
back.DoClick = function()
if pendingDirectory and pendingDirectory.panel == panel then pendingDirectory = nil end
panel:Remove()
bank:SetVisible(true)
end
local search = field("Nom du personnage ou SteamID", 0, 76, 732)
local find = button("RECHERCHER", 744, 76, 232, "secondary")
local target = UI.Create("DComboBox", panel)
UI.Place(target, 0, S(136), S(732), S(48))
MRPUI.StyleSelection(target, S)
local amount = field(transfer and "Montant" or "Par compte", 744, 136, 232)
amount:SetNumeric(true)
local reason = field(transfer and "Motif du virement" or "Motif de la prime", 0, 196, 976)
local submit = button(transfer and "VIRER AU MEMBRE" or "VERSER LA PRIME", 688, 354, 288, "primary")
local status, caption = "", nil
local title = (transfer and "VIREMENT   ·   " or "PRIME EXCEPTIONNELLE   ·   ") .. unit.short
local source = transfer and "Débit du régiment" or "Débit de la faction"
local function total()
local value = tonumber(amount:GetValue())
local n = recipient == 0 and count or 1
if not recipient or n < 1 or not value or value < 1 or value % 1 ~= 0 or value * n > 1000000000 then return end
if transfer then return value, n, money(value) end
return value, n, money(value) .. "  ×  " .. n .. "  =  " .. money(value * n)
end
local function updateTotal()
local _, _, current = total()
caption = current
end
amount.OnValueChange = updateTotal
panel.Paint = function()
MRPUI.DrawText(title, "heading", 0, S(24), C.gold, 0, 1)
MRPUI.DrawText(status, "body", 0, S(274), C.muted, 0, 1)
MRPUI.DrawText(transfer and "DÉBIT DU RÉGIMENT" or "DÉBIT DE LA FACTION", "meta", 0, S(336), C.muted, 0, 1)
MRPUI.DrawText(caption or "—", "heading", 0, S(378), C.text, 0, 1)
end
target.OnSelect = function(_, _, label, id)
choice, recipient = label, id
updateTotal()
submit:SetEnabled(id ~= nil and count > 0)
end
local function finish(rows, value)
if not rows then status = value return end
count = value
status = transfer and "Compte personnel du membre, y compris le vôtre. La recherche affiche jusqu’à 100 noms."
or "Une prime par compte, membres hors ligne inclus. La recherche affiche jusqu’à 100 noms."
if count == 0 then status = "Aucun membre affecté à ce régiment." return end
if transfer then
if #rows == 0 then status = "Aucun membre trouvé." return end
else
target:AddChoice("Tout le régiment   ·   " .. count .. (count > 1 and " comptes" or " compte"), 0)
end
for _, row in ipairs(rows) do
local name = MRPUI.FitText(row.name, MRPUI.Font("action"), S(524))
target:AddChoice(name .. "   ·   #" .. row.id, row.id)
end
target:SetValue("Choisir un bénéficiaire")
target:SetEnabled(true)
end
local nextLookup = 0
local function lookup()
local term = string.Trim(search:GetValue())
if #term > 64 then return MRPUI.Toast("warning", "Recherche trop longue", "64 octets maximum.", 4) end
if CurTime() < nextLookup then return end
nextLookup = CurTime() + 0.6
serial = serial % 4294967295 + 1
listID, recipient, choice, count = serial, nil, nil, nil
caption = nil
target:Clear()
target:SetEnabled(false)
target:SetValue("Bénéficiaire")
submit:SetEnabled(false)
status = "Recherche en cours…"
local pending = {serial = serial, panel = panel, finish = finish}
pendingDirectory = pending
net.Start("ParadoxMRP:PaymentMembers")
net.WriteUInt(stateData.characterID, 32)
net.WriteUInt(stateData.ticket, 32)
net.WriteUInt(serial, 32)
net.WriteBool(transfer)
net.WriteString(regiment)
net.WriteString(term)
net.SendToServer()
timer.Simple(8, function()
if pendingDirectory ~= pending then return end
pendingDirectory = nil
if IsValid(panel) then status = "Aucune réponse. Relancez la recherche ou rouvrez le terminal." end
end)
end
find.DoClick, search.OnEnter = lookup, lookup
submit.DoClick = function()
local value, _, confirmed = total()
local detail = string.Trim(reason:GetValue())
if not value or detail == "" or #detail > 240 then
return MRPUI.Toast("warning", transfer and "Virement incomplet" or "Prime incomplète", "Vérifiez le montant et le motif (240 octets maximum).", 4)
end
local selected, request = recipient, listID
MRPUI.Confirm(transfer and "Virement personnel" or "Prime exceptionnelle",
choice .. "\n" .. source .. "   ·   " .. confirmed, function()
if not IsValid(panel) or listID ~= request or selected ~= recipient
or LocalPlayer():GetCharID() ~= stateData.characterID then return end
submit:SetEnabled(false)
net.Start("ParadoxMRP:LogisticsAction")
net.WriteString(transfer and "transfer" or "bonus")
net.WriteUInt(stateData.characterID, 32)
net.WriteUInt(stateData.ticket, 32)
net.WriteUInt(request, 32)
net.WriteUInt(selected, 32)
net.WriteUInt(value, 30)
net.WriteString(detail)
net.SendToServer()
end)
end
lookup()
end

local function factionUnits(combo, S, selected, compact)
MRPUI.StyleSelection(combo, S)
for id, unit in SortedPairs(ParadoxMRP.JobRegiments) do
if ParadoxMRP.JobCorps[unit.corps].faction == stateData.faction then
combo:AddChoice(compact and unit.short or unit.name, id, id == selected)
end
end
end

local function addAllocation(tab, S)
local view, payroll = stateData, stateData.payroll
local funds = "Budget de faction   " .. ParadoxMRP.FormatMoney(payroll.funds, view.faction)
local title = vgui.Create("EditablePanel", tab)
title:Dock(TOP)
title:SetTall(S(44))
title.Paint = function(_, w, h)
MRPUI.DrawText("DOTATION DIRECTE", "heading", 0, h / 2, C.text, 0, 1)
MRPUI.DrawText(funds, "text18", w, h / 2, C.gold, 2, 1)
end

local form = vgui.Create("EditablePanel", tab)
form:Dock(TOP)
form:SetTall(S(46))
local units = UI.Create("DComboBox", form)
units:Dock(LEFT)
units:SetWide(S(262))
local selected = payroll.regiment
factionUnits(units, S, selected, true)
units:SetTooltip(ParadoxMRP.JobRegiments[selected].name)
units.OnSelect = function(_, _, _, id)
selected = id
local unit = ParadoxMRP.JobRegiments[id]
units:SetTooltip(unit and unit.name or nil)
end
local amount = UI.TextEntry(form)
amount:Dock(LEFT)
amount:DockMargin(S(8), 0, 0, 0)
amount:SetWide(S(168))
amount.Entry:SetNumeric(true)
amount.Entry:SetPlaceholderText("Montant")
local submit = MRPUI.LayoutButton(form)
submit:Dock(RIGHT)
submit:SetWide(S(170))
submit:SetText("ATTRIBUER")
submit.paradoxVariant = "primary"
local reason = UI.TextEntry(form)
reason:Dock(FILL)
reason:DockMargin(S(8), 0, S(8), 0)
reason.Entry:SetPlaceholderText("Motif de la dotation")

local sent = false
local function current()
local ply = LocalPlayer()
return IsValid(form) and stateData == view and IsValid(ply) and ply:GetCharID() == view.characterID
end
submit.DoClick = function()
if sent or not current() or not tab:IsVisible() then return end
local id = selected
local unit = ParadoxMRP.JobRegiments[id]
if not unit or ParadoxMRP.JobCorps[unit.corps].faction ~= view.faction then
return MRPUI.Toast("warning", "Régiment inaccessible", "Choisissez une unité de votre faction.", 4)
end
local raw = string.Trim(amount.Entry:GetValue())
local value = raw:match("^%d+$") and tonumber(raw)
local limit = Logistics.Config.maxBudgetRequest
if not value or value < 1 or value > limit then
local message = "Saisissez un entier de 1 à " .. ParadoxMRP.FormatMoney(limit, view.faction) .. "."
return MRPUI.Toast("warning", "Montant invalide", message, 4)
end
if value > payroll.funds then
return MRPUI.Toast("warning", "Budget insuffisant", "Vérifiez le solde de la faction.", 4)
end
local detail = reason.Entry:GetValue()
local text = string.Trim(detail)
if text == "" or #detail > 240 or detail:find("%c") or not utf8.len(detail) then
return MRPUI.Toast("warning", "Motif invalide", "Précisez le motif sur une ligne (240 octets maximum).", 4)
end
local message = unit.name .. "\n" .. ParadoxMRP.FormatMoney(value, view.faction)
.. " prélevés sur la faction, sans remboursement.\n" .. text
MRPUI.Confirm("Attribuer la dotation", message, function()
if sent or not current() or not tab:IsVisible() or selected ~= id
or string.Trim(amount.Entry:GetValue()) ~= raw or reason.Entry:GetValue() ~= detail then return end
sent = true
submit:SetEnabled(false)
net.Start("ParadoxMRP:LogisticsAction")
net.WriteString("allocate")
net.WriteUInt(view.characterID, 32)
net.WriteUInt(view.ticket, 32)
net.WriteString(id)
net.WriteUInt(value, 30)
net.WriteString(text)
net.SendToServer()
timer.Simple(6, function()
if not current() then return end
MRPUI.Toast("warning", "Réponse en attente", "Vérifiez le grand livre. Ne répétez pas la dotation.", 5)
net.Start("ParadoxMRP:LogisticsRequest")
net.WriteUInt(view.characterID, 32)
net.WriteUInt(0, 32)
net.SendToServer()
end)
end)
end

local requests = vgui.Create("EditablePanel", tab)
requests:Dock(TOP)
requests:DockMargin(0, S(18), 0, 0)
requests:SetTall(S(48))
requests.Paint = function(_, w, h)
R.Rect(0, 0, w, 1, 0, C.border)
MRPUI.DrawText("DEMANDES DE BUDGET", "heading", 0, h / 2, C.text, 0, 1)
end
end

local function addPayrollTab(container, S)
local tab = vgui.Create("EditablePanel", container)
tab:Dock(FILL)
local data = stateData.payroll
local side = stateData.faction
local function line(text, title)
local label = UI.Create("DLabel", tab)
label:Dock(TOP)
label:SetTall(S(title and 42 or 32))
label:SetFont(MRPUI.Font(title and "heading" or "body"))
label:SetTextColor(title and C.gold or C.text)
label:SetText(text)
return label
end
if not data then
line("Service de paie indisponible pour cette affectation.")
return
end

local function money(value) return ParadoxMRP.FormatMoney(value, side) end
local function amountRow(buttonName, action, regiment)
local row = vgui.Create("EditablePanel", tab)
row:Dock(TOP)
row:DockMargin(0, S(10), 0, S(14))
row:SetTall(S(46))
local field = UI.TextEntry(row)
field:Dock(LEFT)
field:SetWide(S(230))
field.Entry:SetNumeric(true)
field.Entry:SetPlaceholderText("Montant")
local button = MRPUI.LayoutButton(row)
button:Dock(LEFT)
button:DockMargin(S(12), 0, 0, 0)
button:SetWide(S(306))
if not regiment and data.chief then
local transfer = MRPUI.LayoutButton(row)
transfer:Dock(RIGHT)
transfer:SetWide(S(306))
transfer.paradoxVariant = "secondary"
transfer:SetText("VIREMENT DU RÉGIMENT")
transfer.DoClick = function() openPayment(tab, S, data.regiment, true) end
end
button:SetText(regiment and "FIXER LE SALAIRE" or "VERSER À LA FACTION")
button.paradoxVariant = "primary"
button.DoClick = function()
local amount = tonumber(field.Entry:GetValue())
if not amount or amount < 0 or amount > 1000000000 or amount % 1 ~= 0 then return end
if not regiment and (amount == 0 or amount > data.bank) then return end
local unit = regiment and regiment()
local message = unit and ParadoxMRP.JobRegiments[unit].name .. " · " .. money(amount) .. " par personne"
or "Verser " .. money(amount) .. " de votre banque à la faction ?"
ParadoxMRP.UI.Confirm(buttonName, message, function()
if not IsValid(tab) or LocalPlayer():GetCharID() ~= stateData.characterID then return end
net.Start("ParadoxMRP:LogisticsAction")
net.WriteString(action)
net.WriteUInt(stateData.characterID, 32)
if unit then net.WriteString(unit) else net.WriteUInt(stateData.ticket, 32) end
net.WriteUInt(amount, 30)
net.SendToServer()
end)
end
end

local ceiling = data.bankLimit and (" / " .. money(data.bankLimit) .. "   ·   Niv. " .. data.accountLevel) or ""
line("Compte bancaire   " .. money(data.bank) .. ceiling, true)
local cadence = data.interval > 0 and ("Intervalle de paie  " .. data.interval .. " s") or "Paie suspendue"
local last = data.lastPaid > 0 and os.date("%d/%m à %H:%M", data.lastPaid) or "aucun versement"
line(cadence .. "     ·     Dernier salaire  " .. last)
if data.manager then line("Budget de faction   " .. money(data.funds), true) end
amountRow("Banque vers faction", "deposit_faction")

local selected = data.regiment
local function caption()
local amount = data.salaries[selected]
local unit = ParadoxMRP.JobRegiments[selected]
return unit.name .. "   ·   " .. (amount and money(amount) or "Barème non défini")
end
local current = line(caption(), true)
if not data.manager then return end

local row = vgui.Create("EditablePanel", tab)
row:Dock(TOP)
row:SetTall(S(48))
local bonus = MRPUI.LayoutButton(row)
bonus:Dock(RIGHT)
bonus:SetWide(S(306))
bonus:DockMargin(S(12), 0, 0, 0)
bonus.paradoxVariant = "secondary"
bonus:SetText("PRIME EXCEPTIONNELLE")
bonus.DoClick = function() openPayment(tab, S, selected, false) end
local units = UI.Create("DComboBox", row)
units:Dock(FILL)
factionUnits(units, S, selected)
units.OnSelect = function(_, _, _, id)
selected = id
current:SetText(caption())
end
amountRow("Fixer le salaire", "set_salary", function() return selected end)
line("La faction finance chaque versement. Un salaire nul suspend les paiements du régiment.")
if MarnalFixedAA and MarnalFixedAA.AddServiceButton then MarnalFixedAA.AddServiceButton(tab,S) end
end

local COOKIE_HIDE_FOB_INCOME = "paradoxmrp_ledger_hide_fob"
local FOB_FILTER_LABEL = "Masquer les revenus FOB / secteurs"

local function getHideFobIncome()
return cookie.GetNumber(COOKIE_HIDE_FOB_INCOME, 0) == 1
end

local function setHideFobIncome(hidden)
cookie.Set(COOKIE_HIDE_FOB_INCOME, hidden and "1" or "0")
end

local categories = {
request = "Demande", allocation = "Dotation", regiment_transfer = "Virement",
deposit = "Versement", withdrawal = "Retrait", capture_income = "Revenu FOB",
theft = "Recel", vehicle = "Achat de véhicule", repair = "Réparation",
loan = "Prêt ou aide", repayment = "Remboursement", bonus = "Prime", transfer = "Virement",
vehicle_requisition = "Réquisition", vehicle_refund = "Restitution", armory_weapon = "Dotation",
armory_attachment = "Accessoire", armory_refund = "Restitution",
balance_salary = "Prime renfort",
}

local function accountLabel(key)
if not key or key == "" then return "—" end

if key == "armory" then return "Armurerie" end

if key == "garage" then return "Garage" end

if key == "world:capture" then return "Secteurs / FOB" end

if key == "world:balance" then return "Prime renfort" end

local kind, id = key:match("^(%w+):(.+)$")

if kind == "char" or key == "wallet" then return "Portefeuille" end

if key == "personal" then return "Banque" end

local regiment = kind == "regiment" and ParadoxMRP.JobRegiments[id]

if regiment then return regiment.short end

local faction = ParadoxMRP.GetFaction(id)

return faction and faction.country or "Externe"
end


local surfaceColor = MRPUI.ThemeSwatch("input", 247)
local stripe = MRPUI.ThemeSwatch("surface", 255, 0, 0, 1)
local columns = {
{"CATÉGORIE", 18, 168}, {"DÉBIT", 202, 148}, {"CRÉDIT", 366, 148},
{"MONTANT", 530, 148}, {"DÉTAIL", 694, 264},
}

local function createLedgerRow(canvas, S, entry, rowIndex, cashOnly, unit, payroll, moneyFn)
local row = vgui.Create("EditablePanel", canvas)
row:Dock(TOP)
row:SetTall(S(54))

local values = {
categories[entry.category] or "Opération", accountLabel(entry.debit), accountLabel(entry.credit),
moneyFn(tonumber(entry.amount)), entry.detail or "",
}
local alternate = rowIndex % 2 == 0
local credited = cashOnly and entry.credit == "wallet"
or unit and entry.category ~= "request" and entry.credit == "regiment:" .. payroll.regiment
local clipped = false
local display = {}

for i, col in ipairs(columns) do
local role = i == 4 and "data" or "body"
display[i] = MRPUI.FitText(values[i], MRPUI.Font(role), S(col[3]))

if display[i] ~= values[i] then clipped = true end
end

if clipped then row:SetTooltip(table.concat(values, "   ·   ")) end

row.Paint = function(self, w, h)
if self:IsHovered() or alternate then
R.Rect(0, 0, w, h, 0, self:IsHovered() and C.selected or stripe)
end

for i, col in ipairs(columns) do
local tint = i == 4 and credited and C.success or i == 5 and C.muted or C.text
MRPUI.DrawText(display[i], i == 4 and "data" or "body", S(col[2]), h / 2, tint, 0, 1)
end
end
end

local function addLedger(parent, S, unit, cashOnly)
local side, payroll = stateData.faction, stateData.payroll
local account = stateData.accounts[side]
local hideFob = not cashOnly and getHideFobIncome()
local counterText = ""

local function money(value)
return value and ParadoxMRP.FormatMoney(value, side) or "—"
end

local populateRows

if cashOnly then
local controls = vgui.Create("EditablePanel", parent)
controls:Dock(TOP)
controls:SetTall(S(148))
Logistics.CashControls(controls, S, stateData)
else
local unitAmount = money(unit and payroll.unitBalance)
local sharedAmount = money(account and account.balance)
local summary = vgui.Create("EditablePanel", parent)
summary:Dock(TOP)
summary:SetTall(S(94))
summary.Paint = function(_, _, h)
MRPUI.DrawText("SOLDE DU RÉGIMENT", "meta", 0, S(14), C.muted, 0, 1)
MRPUI.DrawText(unitAmount, "headline", 0, h - S(42), C.gold, 0, 1)
MRPUI.DrawText("COMPTE D’ACHATS", "meta", S(530), S(14), C.muted, 0, 1)
MRPUI.DrawText(sharedAmount, "headline", S(530), h - S(42), C.text, 0, 1)
end

local filterBar = vgui.Create("EditablePanel", parent)
filterBar:Dock(TOP)
filterBar:SetTall(S(34))
filterBar:DockMargin(0, 0, 0, S(6))
filterBar.Paint = function(_, w, h)
MRPUI.DrawText(counterText, "meta", w, h * 0.5, C.muted, 2, 1)
end

local boxSize = S(18)
local glyphSize = S(12)
local checkWidth = math.max(S(310), boxSize + S(14) + MRPUI.TextWidth(FOB_FILTER_LABEL, "body"))
local toggle = vgui.Create("DButton", filterBar)
toggle:Dock(LEFT)
toggle:SetWide(checkWidth)
toggle:SetText("")
toggle:SetCursor("hand")
toggle.Paint = function(self, _, h)
local hovered = self:IsHovered()
local by = math.floor((h - boxSize) * 0.5)

if hideFob then
R.Rect(0, by, boxSize, boxSize, 0, C.gold)
UI.Icon("check", (boxSize - glyphSize) * 0.5, by + (boxSize - glyphSize) * 0.5, glyphSize, C.onGold)
else
R.Rect(0, by, boxSize, boxSize, 0, C.input)
R.Outline(0, by, boxSize, boxSize, 0, hovered and C.gold or C.border, 1)
end

MRPUI.DrawText(FOB_FILTER_LABEL, "body", boxSize + S(10), h * 0.5, hovered and C.text or C.muted, 0, 1)
end
toggle.DoClick = function()
hideFob = not hideFob
setHideFobIncome(hideFob)

if populateRows then populateRows() end
end
end

local header = vgui.Create("EditablePanel", parent)
header:Dock(TOP)
header:SetTall(S(40))
header.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.selected)

for _, col in ipairs(columns) do
MRPUI.DrawText(col[1], "meta", S(col[2]), h / 2, C.text, 0, 1)
end
end

local scroll = UI.Scroll(parent)
local canvas = scroll:GetCanvas()
scroll.paradoxCanvasPadding = 0
canvas:DockPadding(0, 0, 0, 0)

populateRows = function()
canvas:Clear()

local count = 0
local hiddenFob = 0

for _, entry in ipairs(stateData.ledger or {}) do
local matchesScope = (entry.faction == "" or entry.faction == side)
and (not cashOnly or tonumber(entry.own_cash) == 1)

if matchesScope then
if not cashOnly and hideFob and entry.category == "capture_income" then
hiddenFob = hiddenFob + 1
else
count = count + 1
createLedgerRow(canvas, S, entry, count, cashOnly, unit, payroll, money)
end
end
end

if hiddenFob > 0 then
counterText = count .. " écriture(s) · " .. hiddenFob .. " revenu(s) FOB masqué(s)"
else
counterText = count .. " écriture(s)"
end

if count == 0 then
local emptyMsg = hiddenFob > 0
and "Aucun mouvement hors revenus FOB."
or "Aucune écriture disponible."
UI.EmptyNotice(scroll, emptyMsg)
end

canvas:InvalidateLayout(true)
scroll:InvalidateLayout(true)
end

populateRows()
end

local function loanDuration(seconds)
if not isnumber(seconds) or seconds < 60 or seconds > 1000000000 or seconds % 1 ~= 0 then return end
local days = math.floor(seconds / 86400)
if seconds % 86400 == 0 then return days .. (days == 1 and " jour" or " jours") end
local parts = {}
local function add(value, unit)
if value > 0 then parts[#parts + 1] = value .. " " .. unit end
end
add(days, "j")
add(math.floor(seconds / 3600) % 24, "h")
add(math.floor(seconds / 60) % 60, "min")
add(seconds % 60, "s")
return table.concat(parts, " ")
end

local function addLoanTab(tab, S)
local view, payroll = stateData, stateData.payroll
local scroll = UI.Scroll(tab)
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)
if not payroll or not payroll.chief then
UI.EmptyNotice(scroll, "Seul le chef de régiment peut consulter et gérer les prêts.")
return
end

local active = ParadoxMRP.JobRegiments[payroll.regiment]
local function money(value) return ParadoxMRP.FormatMoney(value, stateData.faction) end
local function button(parent, text, w, variant, click)
local item = MRPUI.LayoutButton(parent)
item:Dock(RIGHT)
item:DockMargin(S(8), 0, 0, 0)
item:SetWide(S(w))
item:SetText(text)
item.paradoxVariant = variant
item.DoClick = click
end
local function confirm(action, title, message, write)
local sent = false
MRPUI.Confirm(title, message, function()
local ply = LocalPlayer()
if sent or not IsValid(tab) or not tab:IsVisible() or stateData ~= view
or not IsValid(ply) or ply:GetCharID() ~= view.characterID then return end
sent = true
net.Start("ParadoxMRP:LogisticsAction")
net.WriteString(action)
net.WriteUInt(view.characterID, 32)
write()
net.SendToServer()
end)
end
local function field(parent, hint, width)
local box = UI.TextEntry(parent)
box:Dock(width and LEFT or FILL)
box.Entry:SetPlaceholderText(hint)
if width then
box:DockMargin(S(8), 0, 0, 0)
box:SetWide(S(width))
box.Entry:SetNumeric(true)
end
return box.Entry
end
local function amount(entry, limit)
local n = tonumber(entry:GetValue())
if n and n >= 1 and n <= limit and n % 1 == 0 then return n end
MRPUI.Toast("warning", "Montant invalide", "Saisissez un entier de 1 à " .. money(limit) .. ".", 4)
end
local function line(parent, height)
local panel = vgui.Create("EditablePanel", parent)
panel:Dock(TOP)
panel:SetTall(S(height))
panel:DockMargin(0, 0, 0, S(10))
return panel
end
local form = line(canvas, 48)
local target = UI.Create("DComboBox", form)
target:Dock(LEFT)
target:SetWide(S(316))
MRPUI.StyleSelection(target, S)
target:SetValue("Régiment bénéficiaire")
local selected
for key, unit in SortedPairs(ParadoxMRP.JobRegiments) do
if key ~= payroll.regiment and unit.corps == active.corps then
target:AddChoice(unit.short, key)
end
end
target.OnSelect = function(_, _, _, id) selected = id end
local sum = field(form, "Montant", 206)
local kind = UI.Create("DComboBox", form)
kind:Dock(FILL)
kind:DockMargin(S(8), 0, 0, 0)
MRPUI.StyleSelection(kind, S)
local duration = loanDuration(payroll.loanSeconds)
local terms = duration and ("\nLe solde sera prélevé automatiquement " .. duration
.. " après l’accord, même si le compte passe à découvert.")
kind:AddChoice("Prêt · " .. (duration or "délai indisponible"), "loan", true)
kind:AddChoice("Aide sans remboursement", "grant")
local repayable = true
kind.OnSelect = function(_, _, _, value) repayable = value == "loan" end
local details = line(canvas, 48)
local reason
button(details, "PROPOSER", 200, "primary", function()
local recipient = selected and ParadoxMRP.JobRegiments[selected]
local text = string.Trim(reason:GetValue())
if not recipient or text == "" or #text > 240 then
return MRPUI.Toast("warning", "Proposition incomplète", "Choisissez un régiment et précisez le motif (240 octets maximum).", 4)
end
local value = amount(sum, Logistics.Config.maxLoanAmount)
if not value then return end
local dest, repay = selected, repayable
if not view.ticket or (repay and not duration) then
return MRPUI.Toast("warning", "Proposition indisponible", "Rouvrez le terminal pour actualiser les conditions.", 4)
end
local message = active.short .. " → " .. recipient.short .. "   ·   " .. money(value) .. "\n" .. text
confirm("offer_loan", repay and "Proposer un prêt" or "Proposer une aide sans remboursement",
message .. (repay and terms or ""), function()
net.WriteUInt(view.ticket, 32)
net.WriteString(dest)
net.WriteUInt(value, 30)
net.WriteBool(repay)
net.WriteString(text)
end)
end)
reason = field(details, "Motif de la proposition")

if payroll.older or payroll.nextLoan then
local navigation = line(canvas, 44)
local function page(cursor)
net.Start("ParadoxMRP:LogisticsRequest")
net.WriteUInt(stateData.characterID, 32)
net.WriteUInt(cursor, 32)
net.SendToServer()
end
if payroll.nextLoan then
button(navigation, "PLUS ANCIENS", 200, "secondary", function() page(payroll.nextLoan) end)
end
if payroll.older then button(navigation, "PLUS RÉCENTS", 200, "ghost", function() page(0) end) end
end
local statuses = {offered = "En attente", active = "En cours", repaid = "Remboursé",
cancelled = "Annulé", rejected = "Refusé", granted = "Aide versée"}
for _, loan in SortedPairs(stateData.loans or {}, true) do
local incoming = loan.borrower == payroll.regiment
local unit = ParadoxMRP.JobRegiments[incoming and loan.lender or loan.borrower]
local offered = loan.status == "offered"
local refund = incoming and loan.status == "active"
local row = line(canvas, (offered or refund) and 132 or 78)
local label = (incoming and "De " or "Vers ") .. unit.short .. "   ·   "
.. (loan.repayable and "Prêt" or "Aide") .. "   ·   " .. money(loan.amount) .. "   ·   " .. statuses[loan.status]
local heading = label
if offered and loan.repayable then
heading = label .. "   ·   " .. (duration or "Délai indisponible")
elseif loan.status == "active" then
heading = label .. "   ·   Reste " .. money(loan.remaining) .. " au " .. os.date("%d/%m/%Y à %H:%M:%S", loan.due)
end
local display = MRPUI.FitText(heading, MRPUI.Font("text18"), S(900))
local reasonLabel = MRPUI.FitText(loan.reason, MRPUI.Font("body"), S(900))
if display ~= heading or reasonLabel ~= loan.reason then row:SetTooltip(heading .. "\n" .. loan.reason) end
row.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, stripe)
MRPUI.DrawText(display, "text18", S(14), S(23), C.text, 0, 1)
MRPUI.DrawText(reasonLabel, "body", S(14), S(52), C.muted, 0, 1)
end
if offered or refund then
local controls = vgui.Create("EditablePanel", row)
controls:Dock(BOTTOM)
controls:DockMargin(S(6), 0, S(14), S(12))
controls:SetTall(S(44))
local function decide(text, action)
local accept = action == "accept"
if accept and (not view.ticket or (loan.repayable and not duration)) then return end
local function writeDecision()
net.WriteUInt(loan.id, 32)
net.WriteString(action)
if accept then net.WriteUInt(view.ticket, 32) end
end
button(controls, text, 180, accept and "primary" or "secondary", function()
local message = label .. "\n" .. loan.reason
if accept and loan.repayable then message = message .. terms end
confirm("decide_loan", text, message, writeDecision)
end)
end
if refund then
local payment = field(controls, "Montant à rembourser", 270)
payment:SetValue(tostring(loan.remaining))
button(controls, "REMBOURSER", 212, "primary", function()
local value = amount(payment, loan.remaining)
if not value then return end
confirm("repay_unit", "Rembourser", unit.short .. "   ·   " .. money(value), function()
net.WriteUInt(loan.id, 32)
net.WriteUInt(value, 30)
net.WriteUInt(loan.remaining, 30)
end)
end)
elseif incoming then
decide("REFUSER", "reject")
decide("ACCEPTER", "accept")
else
decide("ANNULER", "cancel")
end
end
end
end

local function buildWindow()
local previous = IsValid(window) and window.characterID == stateData.characterID and window.active
local previousOrderID = IsValid(window) and window.characterID == stateData.characterID and window.selectedOrderID
if IsValid(window) then
window.refreshing = window.bankSession == stateData.bankSession
window:Remove()
end
local scale = math.min(ScrW() / 1920, ScrH() / 1080)
local function S(n) return math.floor(n * scale + 0.5) end
local payroll = stateData.payroll
local activeUnit = payroll and ParadoxMRP.JobRegiments[payroll.regiment]
local root = MRPUI.CreateOverlay("ParadoxMRPLogistics")
window = root
root.characterID = stateData.characterID
root.bankSession = stateData.bankSession
root.selectedOrderID = previousOrderID
root.OnRemove = function(self)
if not self.bankSession or self.refreshing then return end
net.Start("ParadoxMRP:BankClose")
net.WriteUInt(self.bankSession, 32)
net.SendToServer()
end
root.Think = function(self)
local ply = LocalPlayer()
if not IsValid(ply) or ply:GetCharID() ~= stateData.characterID then self:Remove() end
end
local sheet = vgui.Create("EditablePanel", root)
local windowTitle = root.bankSession and "COMPTE PERSONNEL" or "LOGISTIQUE RÉGIMENTAIRE"
sheet:SetSize(S(1040), S(646))
sheet:Center()
sheet.Paint = function(_, w, h)
R.Rect(0, 0, w, h, S(2), surfaceColor)
MRPUI.DrawText(windowTitle, "headline", S(32), S(66), C.text, 0, 1)
if activeUnit then
local left = math.min(S(814), S(942) - MRPUI.TextWidth(activeUnit.short, "heading"))
UI.Icon("regiment", left - S(42), S(54), S(24), C.text)
MRPUI.DrawText(activeUnit.short, "heading", left, S(66), C.gold, 0, 1)
end
end
local close = MRPUI.LayoutButton(sheet)
UI.Place(close, S(960), S(42), S(48), S(48))
close:SetText("")
close.paradoxVariant, close.paradoxIcon = "icon", "close"
close.DoClick = function() MRPUI.CloseOverlay(root) end
if root.bankSession then return Logistics.BuildBank(sheet, S, stateData) end
local treasuryTab = vgui.Create("EditablePanel", sheet)
addLedger(treasuryTab, S, activeUnit)
local bankTab = vgui.Create("EditablePanel", sheet)
addPayrollTab(bankTab, S)


local reqTab = vgui.Create("EditablePanel", sheet)

if payroll and payroll.manager and isnumber(payroll.funds) and stateData.ticket then addAllocation(reqTab, S) end
if payroll and payroll.officer then
local form = vgui.Create("EditablePanel", reqTab)
form:Dock(TOP)
form:DockMargin(0, 0, 0, S(12))
form:SetTall(S(44))
local amount = UI.TextEntry(form)
amount:Dock(LEFT)
amount:SetWide(S(150))
amount.Entry:SetNumeric(true)
amount.Entry:SetPlaceholderText("Montant")
local submit = MRPUI.LayoutButton(form)
submit.paradoxVariant = "primary"
submit:Dock(RIGHT)
submit:SetWide(S(170))
submit:SetText("SOUMETTRE")
local reason = UI.TextEntry(form)
reason:Dock(FILL)
reason:DockMargin(S(8), 0, S(8), 0)
reason.Entry:SetPlaceholderText("Motif · " .. ParadoxMRP.JobRegiments[payroll.regiment].name)
submit.DoClick = function()
if LocalPlayer():GetCharID() ~= stateData.characterID then return end
local value = tonumber(amount.Entry:GetValue())
local text = string.Trim(reason.Entry:GetValue())
if not value or value < 1 or value > Logistics.Config.maxBudgetRequest or value % 1 ~= 0 then return end
if text == "" or #text > 240 then return end
net.Start("ParadoxMRP:LogisticsAction")
net.WriteString("request_budget")
net.WriteUInt(stateData.characterID, 32)
net.WriteUInt(stateData.ticket, 32)
net.WriteUInt(value, 30)
net.WriteString(text)
net.SendToServer()
end
end

local reqScroll = UI.Scroll(reqTab)
local reqCount = 0
local statuses = {approved = "Approuvée", rejected = "Refusée", denied = "Refusée", pending = "En attente"}
for _, req in SortedPairs(stateData.requests or {}, true) do
reqCount = reqCount + 1
local review = payroll and payroll.manager and req.status == "pending"
local row = UI.Create("DPanel", reqScroll:GetCanvas())
row:Dock(TOP)
row:DockMargin(0, 0, 0, S(8))
row:SetTall(S(review and 124 or 86))
row:DockPadding(S(12), S(10), S(12), S(10))

local function line(text, title)
local label = UI.Create("DLabel", row)
label:Dock(TOP)
label:SetTall(S(22))
label:SetFont(MRPUI.Font(title and "text18" or "body"))
label:SetTextColor(title and C.text or C.muted)
label:SetText(text)
if MRPUI.TextWidth(text, title and "text18" or "body") > S(912) then label:SetTooltip(text) end
end
local unit = ParadoxMRP.JobRegiments[req.regiment]
local unitBalance = unit and req.balance and ("   ·   Solde " .. ParadoxMRP.FormatMoney(req.balance, req.faction)) or ""
line((unit and unit.short or "Régiment non vérifié") .. "   ·   " .. req.requesterName
.. "   ·   " .. ParadoxMRP.FormatMoney(req.amount, req.faction) .. "   ·   "
.. (statuses[req.status] or req.status) .. unitBalance, true)
line(req.reason)
if review then
local controls = vgui.Create("EditablePanel", row)
controls:Dock(BOTTOM)
controls:SetTall(S(44))
local reason = UI.TextEntry(controls)
reason.Entry:SetPlaceholderText("Motif de la décision")
local function button(text, approve)
local action = MRPUI.LayoutButton(controls)
action.paradoxVariant = approve and "primary" or "danger"
action:Dock(RIGHT)
action:DockMargin(S(8), 0, 0, 0)
action:SetWide(S(148))
action:SetText(string.upper(text))
action.DoClick = function()
if LocalPlayer():GetCharID() ~= stateData.characterID then return end
local detail = string.Trim(reason.Entry:GetValue())
if detail == "" or #detail > 240 then return end
net.Start("ParadoxMRP:LogisticsAction")
net.WriteString("review_budget")
net.WriteUInt(stateData.characterID, 32)
net.WriteUInt(req.id, 32)
net.WriteBool(approve)
net.WriteString(detail)
net.SendToServer()
end
end
button("Refuser", false)
if req.canApprove and unit then button("Approuver", true) end
reason:Dock(FILL)
elseif req.decision then
line(req.decision)
end
end
if reqCount == 0 then
UI.EmptyNotice(reqScroll, payroll and "Aucune demande de budget enregistrée." or "Affectation indisponible.")
end

local loansTab = vgui.Create("EditablePanel", sheet)
addLoanTab(loansTab, S)

local orders = vgui.Create("EditablePanel", sheet)
UI.Place(orders, S(32), S(196), S(976), S(418))
orders.selectedOrderID = previousOrderID
orders.onOrderSelected = function(orderID)
root.selectedOrderID = orderID
end

if ParadoxMRP.Vehicles and ParadoxMRP.Vehicles.BuildOrdersContent then
local snapshot = stateData
ParadoxMRP.Vehicles.BuildOrdersContent(orders, snapshot, S, function(order, accept, onSubmitted)
if not isnumber(snapshot.ticket) then return end

local recipient = order.requester or "Personnage indisponible"
local amount = ParadoxMRP.FormatMoney(order.price, snapshot.faction)
local title = accept and "Autoriser l'achat" or "Refuser la demande"
local detail = (order.vehicle or "Véhicule") .. "  ·  " .. recipient .. "\n"
.. (accept and ("Débit du régiment de " .. amount) or "Aucun débit.")

MRPUI.Confirm(title, detail, function()
if not IsValid(orders) or stateData ~= snapshot
or LocalPlayer():GetCharID() ~= snapshot.characterID then
return
end

net.Start("ParadoxMRP:LogisticsAction")
net.WriteString("vehicle_decision")
net.WriteUInt(snapshot.characterID, 32)
net.WriteUInt(snapshot.ticket, 32)
net.WriteUInt(order.id, 32)
net.WriteBool(accept)
net.SendToServer()

if onSubmitted then onSubmitted() end
end)
end)
end
local cash = vgui.Create("EditablePanel", sheet)
addLedger(cash, S, nil, true)
local pages = {
{text = "TRÉSORERIE & GRAND LIVRE", panel = treasuryTab, width = 280},
{text = "SOLDES", panel = bankTab, width = 124},
{text = "BUDGETS", panel = reqTab, width = 132},
{text = "PRÊTS", panel = loansTab, width = 120},
{text = "VÉHICULES", panel = orders, width = 148},
{text = "ESPÈCES", panel = cash, width = 132},
}
local function selectPage(index)
root.active = index
for i, page in ipairs(pages) do
page.panel:SetVisible(i == index)
page.button:SetToggle(i == index)
page.button.paradoxVariant = i == index and "secondary" or "ghost"
end
end
local x = 32
for i, page in ipairs(pages) do
local button = MRPUI.LayoutButton(sheet)
UI.Place(button, S(x), S(124), S(page.width), S(48))
x = x + page.width + 8
button:SetText(page.text)
button.DoClick = function() selectPage(i) end
page.button = button
UI.Place(page.panel, S(32), S(196), S(976), S(418))
end
selectPage(previous or 1)
end

net.Receive("ParadoxMRP:BankClose", function()
local session = net.ReadUInt(32)
if not IsValid(window) or window.bankSession ~= session then return end
window.refreshing = true
window:Remove()
end)

net.Receive("ParadoxMRP:LogisticsSync", function()
local len = net.ReadUInt(16)
if len <= 0 or len > 60000 then return end
local raw = util.Decompress(net.ReadData(len), 1024 * 1024)
local decoded = isstring(raw) and util.JSONToTable(raw) or nil
if not istable(decoded) or LocalPlayer():GetCharID() ~= decoded.characterID then return end
hook.Run("ParadoxMRP:LogisticsSync", decoded)
if not decoded.opening and (not IsValid(window) or window.characterID ~= decoded.characterID
or window.bankSession ~= decoded.bankSession) then return end
pendingDirectory = nil
stateData = decoded
buildWindow()
end)

concommand.Add("paradoxmrp_logistics", requestState)
Logistics.Open = requestState

