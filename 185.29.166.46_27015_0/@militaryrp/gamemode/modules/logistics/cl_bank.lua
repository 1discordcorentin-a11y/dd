-- oink.industries
-- lua source: @militaryrp/gamemode/modules/logistics/cl_bank.lua

local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local R, C = UI.Renderer, UI.Theme.colors


function ParadoxMRP.Logistics.CashControls(parent, S, state)
local data = state.payroll
if not data or not data.bankLimit then return end
local board = vgui.Create("EditablePanel", parent)
local atm = state.bankSession ~= nil
UI.Place(board, atm and S(32) or 0, atm and S(498) or 0, S(976), S(122))
local function money(n) return ParadoxMRP.FormatMoney(n, state.faction) end
local function wallet()
local char = LocalPlayer():GetChar()
return char and char:GetMoney() or 0
end
local cash, heading, bankValue, bankFaction, bankLine
board.Paint = function(_, w)
if cash ~= wallet() then
cash = wallet()
heading = "Espèces sur vous   " .. money(cash)
end

R.Rect(0, 0, w, 1, 0, C.border)
MRPUI.DrawText(heading, "text18", 0, S(32), C.text, 0, 1)

if atm then return end

if bankLine == nil or bankValue ~= data.bank or bankFaction ~= state.faction then
bankValue, bankFaction = data.bank, state.faction
bankLine = "En banque   " .. money(bankValue)
end

MRPUI.DrawText(bankLine, "text18", w, S(32), C.gold, 2, 1)
end
local box = UI.TextEntry(board)
UI.Place(box, 0, S(64), S(242), S(52))
box.Entry:SetNumeric(true)
box.Entry:SetPlaceholderText("Montant en espèces")
local sent
local function button(label, operation, x, width, question)
local b = MRPUI.LayoutButton(board)
UI.Place(b, S(x), S(64), S(width), S(52))
b.paradoxVariant = operation == 3 and "ghost" or "secondary"
b:SetText(label)
b.DoClick = function()
if sent then return end
local raw = string.Trim(box.Entry:GetValue())
local amount = raw:match("^%d+$") and tonumber(raw)
if not amount or amount < 1 or amount > math.min(1000000000, operation == 2 and data.bank or wallet()) then
return MRPUI.Toast("warning", "Montant invalide", "Vérifiez le montant et votre solde.", 4)
end
if (operation == 1 and amount > data.bankLimit - data.bank)
or (operation == 2 and amount > 1000000000 - wallet()) then
return MRPUI.Toast("warning", "Plafond dépassé", "Réduisez le montant.", 4)
end
MRPUI.Confirm(label, string.format(question, money(amount)), function()
if sent or not IsValid(board) or LocalPlayer():GetCharID() ~= state.characterID then return end
sent = true
net.Start("ParadoxMRP:Cash")
net.WriteUInt(state.characterID, 32)
net.WriteUInt(state.ticket, 32)
net.WriteUInt(operation, 2)
net.WriteUInt(amount, 30)
net.SendToServer()
timer.Simple(6, function()
if not IsValid(board) then return end
MRPUI.Toast("warning", "Réponse en attente", "Actualisation du solde. Ne répétez pas l’ordre.", 5)
net.Start("ParadoxMRP:LogisticsRequest")
net.WriteUInt(state.characterID, 32)
net.WriteUInt(0, 32)
net.SendToServer()
end)
end)
end
end
button("DÉPOSER EN BANQUE", 1, 254, 228, "Déposer %s de votre portefeuille sur votre compte ?")
button("RETIRER", 2, 494, 164, "Retirer %s de votre compte en espèces ?")
button("VERSER À LA FACTION", 3, 670, 306, "Verser %s de votre portefeuille au budget de votre faction ?")
end

function ParadoxMRP.Logistics.BuildBank(sheet, S, state)
ParadoxMRP.Logistics.CashControls(sheet, S, state)
local data = state.payroll
local level = data.accountLevel
local function money(n) return ParadoxMRP.FormatMoney(n, state.faction) end
local function place(panel, x, y, w)
UI.Place(panel, S(x), S(y), S(w), S(52))
return panel
end
local function button(text, x, y, w, style)
local item = place(MRPUI.LayoutButton(sheet), x, y, w)
item:SetText(text)
item.paradoxVariant = style
return item
end
local function field(hint, y)
local box = place(UI.TextEntry(sheet), 550, y, 458)
box.Entry:SetPlaceholderText(hint)
return box.Entry
end

local balance, limit = money(data.bank), money(data.bankLimit)
local nextLimit = data.nextLimit and money(data.nextLimit)
local upgrade = data.price and ("NIVEAU " .. (level + 1) .. "   ·   " .. money(data.price))
local nextLine = nextLimit and ("Prochain plafond   " .. nextLimit) or "Niveau maximum atteint"
local heading, headingAccount
local background = sheet.Paint
sheet.Paint = function(panel, w, h)
background(panel, w, h)
R.Rect(S(32), S(112), w - S(64), 1, 0, C.border)
R.Rect(S(520), S(146), 1, S(328), 0, C.border)
MRPUI.DrawText("SOLDE DISPONIBLE", "meta", S(32), S(164), C.muted, 0, 1)
MRPUI.DrawText(balance, "headline", S(32), S(210), C.gold, 0, 1)
MRPUI.ProgressBar(S(32), S(254), S(458), S(6), data.bank / data.bankLimit)
MRPUI.DrawText("Plafond", "body", S(32), S(290), C.muted, 0, 1)
MRPUI.DrawText(limit, "data", S(490), S(290), C.text, 2, 1)

if heading == nil or headingAccount ~= data.account then
headingAccount = data.account
heading = "COMPTE N° " .. (data.account or "?") .. "   ·   NIVEAU " .. level
end

MRPUI.DrawText(heading, "heading", S(32), S(350), C.text, 0, 1)
MRPUI.DrawText(nextLine, "body", S(32), S(386), C.muted, 0, 1)
MRPUI.DrawText("VIREMENT", "heading", S(550), S(164), C.text, 0, 1)
end

local target = MRPUI.StyleSelection(place(UI.Create("DComboBox", sheet), 550, 196, 458), S)

local sid = field("Numéro de compte du bénéficiaire", 260)
local amount = field("Montant", 324)
amount:SetNumeric(true)
target:AddChoice("Saisir un numéro de compte", "", true)
local identity = ParadoxMRP.Identity
local mine = Paradox.JobsByTeam[LocalPlayer():Team()]
for _, ply in player.Iterator() do
local job = Paradox.JobsByTeam[ply:Team()]
local account = ply:GetCharID()
local sameFaction = job and mine and job.faction == mine.faction
if ply ~= LocalPlayer() and not ply:IsBot() and account > 0 and sameFaction then
local name = identity and identity.GetDisplayName
and identity.GetDisplayName(ply, LocalPlayer()) or ply:Nick()
local label = MRPUI.FitText(name .. "  ·  n° " .. account, MRPUI.Font("action"), S(374))
target:AddChoice(label, tostring(account))
end
end
target.OnSelect = function(_, _, _, id)
sid:SetText(id)
sid:SetEditable(id == "")
end
local submit = button("EFFECTUER LE VIREMENT", 550, 422, 458, "primary")
local raise = upgrade and button(upgrade, 32, 422, 458, "secondary")
local sent
local function confirm(title, details, write)
MRPUI.Confirm(title, details, function()
if sent or not IsValid(sheet) or LocalPlayer():GetCharID() ~= state.characterID then return end
sent = true
submit:SetEnabled(false)
if raise then raise:SetEnabled(false) end
net.Start("ParadoxMRP:BankAction")
net.WriteUInt(state.characterID, 32)
net.WriteUInt(state.ticket, 32)
write()
net.SendToServer()

timer.Simple(6, function()
if not IsValid(sheet) then return end
MRPUI.Toast("warning", "Réponse en attente", "Actualisation du solde. Ne répétez pas l’ordre.", 5)
net.Start("ParadoxMRP:LogisticsRequest")
net.WriteUInt(state.characterID, 32)
net.WriteUInt(0, 32)
net.SendToServer()
end)
end)
end
if raise then
raise:SetEnabled(data.bank >= data.price)
if data.bank < data.price then raise:SetTooltip("Solde insuffisant pour ce niveau.") end
raise.DoClick = function()
confirm("Améliorer le compte", upgrade .. "\nNouveau plafond   " .. nextLimit, function()
net.WriteUInt(level, 4)
end)
end
end
submit.DoClick = function()
local id = string.Trim(sid:GetValue())
local raw = string.Trim(amount:GetValue())
local value = raw:match("^%d+$") and tonumber(raw)
if not id:match("^%d+$") or #id > 10 or tonumber(id) == LocalPlayer():GetCharID() then
return MRPUI.Toast("warning", "Bénéficiaire invalide",
"Saisissez le numéro de compte d'un autre personnage.", 4)
end
if not value or value < 1 or value > math.min(1000000000, data.bank) then
return MRPUI.Toast("warning", "Montant invalide", "Vérifiez le montant et votre solde.", 4)
end
confirm("Virement bancaire", "Destinataire   " .. id .. "\nDébit   " .. money(value), function()
net.WriteUInt(value, 30)
net.WriteString(id)
end)
end
end

