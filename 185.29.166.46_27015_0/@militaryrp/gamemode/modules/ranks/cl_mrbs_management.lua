-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_mrbs_management.lua

local MRP, UI = ParadoxMRP, Paradox.UI
local T, Ranks = MRP.UI, MRP.Ranks
local CL, C, R = Ranks._cl, UI.Theme.colors, UI.Renderer
local V = CL.View

local paper = T.ThemeSwatch("canvas")
local card = T.ThemeSwatch("raised", 255, -1, 0, 0)
local accentOnline = Color(102, 198, 128)
local accentOffline = Color(128, 136, 144)
local accentWarn = Color(214, 166, 76)

local HOOK_PREFIX = "ParadoxMRP:MRBSManagement_"
local HOOK_UPDATED_PREFIX = "ParadoxMRP:MRBSManagementUpdated_"
local RETRY_TIMER = "ParadoxMRP:MRBSManagementRetry"
local HISTORY_PER_PAGE = 5
local LEDGER_PER_PAGE = 7

local FUNCTION_ROLES = {
faction_manager = true,
faction_comanager = true,
regiment_manager = true,
regiment_comanager = true,
}

local HABILITATION_ROLES = {
faction_treasurer = true,
regiment_treasurer = true,
}

local FACTION_FUNCTION_ROLES = {
faction_manager = true,
faction_comanager = true,
}

local REGIMENT_FUNCTION_ROLES = {
regiment_manager = true,
regiment_comanager = true,
}

local ACTION_LABELS = {
grant = "Attribution",
revoke = "Retrait",
replace = "Remplacement",
}

local LEDGER_CATEGORY_LABELS = {
allocation = "Dotation faction",
bank_to_faction = "Don vers faction",
budget_request = "Demande de budget",
budget_approve = "Validation budget",
budget_approved = "Validation budget",
request = "Demande de budget",
transfer = "Virement régiment",
unit_transfer = "Virement régiment",
regiment_transfer = "Virement régiment",
loan = "Prêt",
loan_repay = "Remboursement prêt",
repayment = "Remboursement prêt",
bonus = "Prime",
payroll = "Solde",
salary = "Solde",
balance_salary = "Solde (équilibre)",
capture_income = "Revenu zone",
vehicle = "Véhicule",
order = "Commande logistique",
supply = "Approvisionnement",
repair = "Réparation",
theft = "Vol",
refund = "Remboursement",
}

local mountSerial = 0

local function formatNumber(amount)
local num = math.floor(tonumber(amount) or 0)
local sign = num < 0 and "-" or ""
local digits = tostring(math.abs(num))
local formatted = digits:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")

return sign .. formatted
end

local function formatBalance(amount)
if isfunction(Paradox.FormatMoney) then
return Paradox.FormatMoney(amount)
end

return formatNumber(amount) .. " cr."
end

local function formatStamp(stamp, withTime)
local ts = tonumber(stamp) or 0

if ts <= 0 then return "—" end

return os.date(withTime and "%d/%m/%Y %H:%M" or "%d/%m/%Y", ts)
end

local function formatScope(scopeType, scopeID)
if not isstring(scopeID) or scopeID == "" then return "—" end

if scopeType == "faction" then
local fac = MRP.Factions and MRP.Factions[scopeID]

return fac and fac.country or scopeID
end

local reg = MRP.JobRegiments and MRP.JobRegiments[scopeID]

return reg and (reg.short or reg.name) or scopeID
end

local STATIC_ACCOUNT_LABELS = {
["world:balance"] = "Trésor public",
["world:capture"] = "Zones de capture",
personal = "Compte personnel",
wallet = "Portefeuille",
armory = "Armurerie",
garage = "Garage",
external = "Externe",
system = "Externe",
}

local function formatAccount(account)
if not isstring(account) or account == "" then return "—" end
if STATIC_ACCOUNT_LABELS[account] then return STATIC_ACCOUNT_LABELS[account] end

local facID = account:match("^faction:(.+)$")

if facID then
return "Trésorerie " .. formatScope("faction", facID)
end

local regID = account:match("^regiment:(.+)$")

if regID then
local reg = MRP.JobRegiments and MRP.JobRegiments[regID]

return reg and (reg.name or reg.short) or regID
end

if account:sub(1, 9) == "personal:" then return "Compte personnel" end
if account:sub(1, 7) == "wallet:" then return "Portefeuille" end

return account
end

local function roleLabel(roleType)
local OrgRoles = MRP.OrgRoles
local def = OrgRoles and OrgRoles.GetDefinition and OrgRoles.GetDefinition(roleType)

return def and def.label or tostring(roleType or "")
end

local function labelFitted(parent, text, font, x, y, w, h, color, align, u)
local safe = tostring(text or "")
local fitted = T.FitText(safe, T.Font(font), u(w))
local node = V.Label(parent, fitted, font, x, y, w, h, color or C.text, align or 4)

if fitted ~= safe then node:SetTooltip(safe) end

return node
end

local function canManageRoleScope(summary, roleType, scopeID)
local manageable = istable(summary) and summary.manageableRoles

if not istable(manageable) then return false end

local scopes = manageable[roleType]

if not istable(scopes) then return false end

for _, sid in ipairs(scopes) do
if sid == scopeID then return true end
end

return false
end

local function hasAnyManageable(summary, roleSet)
local manageable = istable(summary) and summary.manageableRoles

if not istable(manageable) then return false end

for roleType, scopes in pairs(manageable) do
if roleSet[roleType] and istable(scopes) and #scopes > 0 then
return true
end
end

return false
end

local function hasAnyRoleInSet(roles, roleSet)
if not istable(roles) then return false end

for _, rec in ipairs(roles) do
if roleSet[rec.roleType] then return true end
end

return false
end

local function hasFunctionTabAccess(summary)
if not istable(summary) then return false end
if summary.isSuperAdmin then return true end
if summary.isFactionManager or summary.factionManager then return true end
if summary.isFactionComanager or summary.factionComanager then return true end
if (isstring(summary.managedRegiment) and summary.managedRegiment ~= "") or summary.regimentManager then
return true
end

if (istable(summary.comanagedRegiments) and #summary.comanagedRegiments > 0) or summary.regimentComanager then
return true
end

return hasAnyManageable(summary, FUNCTION_ROLES)
end

local function hasHabilitationTabAccess(summary, roles)
if not istable(summary) then return false end
if summary.isSuperAdmin or summary.isFactionManager or summary.isFactionComanager
or summary.isFactionTreasurer then return true end
if isstring(summary.managedRegiment) and summary.managedRegiment ~= "" then return true end
if istable(summary.treasurerRegiments) and #summary.treasurerRegiments > 0 then return true end
if hasAnyManageable(summary, HABILITATION_ROLES) then return true end

return hasAnyRoleInSet(roles, HABILITATION_ROLES)
end

local function filterRoles(roles, roleSet)
local out = {}

for _, rec in ipairs(roles or {}) do
if roleSet[rec.roleType] then
out[#out + 1] = rec
end
end

return out
end

local function filterCandidatesForScope(members, scopeType, scopeID)
local out, seen = {}, {}

for _, m in ipairs(members or {}) do
local cid = tonumber(m.charID) or 0
local matches = scopeType == "faction" and m.faction == scopeID
or (scopeType == "regiment" and m.regiment == scopeID)

if cid > 0 and matches and not seen[cid] then
seen[cid] = true
local suffix = isstring(m.regiment) and m.regiment ~= ""
and (" · " .. formatScope("regiment", m.regiment)) or ""
local mat = isstring(m.matricule) and m.matricule ~= "" and (" · " .. m.matricule) or ""
out[#out + 1] = {
value = cid,
label = (m.name or ("#" .. cid)) .. suffix .. mat,
name = m.name or ("#" .. cid),
}
end
end

table.sort(out, function(a, b) return a.label < b.label end)

return out
end

local function findCurrentUniqueHolder(roles, roleType, scopeID)
for _, rec in ipairs(roles or {}) do
if rec.roleType == roleType and rec.scopeID == scopeID then
return rec
end
end
end

local function buildRoleRow(canvas, u, rec, summary, onRevoke)
local row = vgui.Create("EditablePanel", canvas)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(4))
row:SetTall(u(54))
local dotColor = rec.online and accentOnline or accentOffline
local nameText = T.FitText(rec.name or ("#" .. tostring(rec.charID)), T.Font("action"), u(270))
local roleText = T.FitText(roleLabel(rec.roleType), T.Font("body"), u(220))
local scopeText = T.FitText(formatScope(rec.scopeType, rec.scopeID), T.Font("body"), u(180))
local meta = (rec.grantedBy ~= "" and ("Par " .. rec.grantedBy .. " · ") or "")
.. formatStamp(rec.createdAt, false)
local metaText = T.FitText(meta, T.Font("meta"), u(210))
local tip = (rec.name or "") .. " · " .. roleLabel(rec.roleType)
.. " (" .. formatScope(rec.scopeType, rec.scopeID) .. ")\n"
.. (rec.online and "En ligne" or "Hors ligne") .. " · " .. meta
row:SetTooltip(tip)
row.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, card)
R.Rect(u(12), h / 2 - u(5), u(10), u(10), u(5), dotColor)
T.DrawText(nameText, "action", u(32), h / 2, C.text, 0, 1)
T.DrawText(roleText, "body", u(314), h / 2, C.gold, 0, 1)
T.DrawText(scopeText, "body", u(546), h / 2, C.text, 0, 1)
T.DrawText(metaText, "meta", u(736), h / 2, C.muted, 0, 1)
end

if canManageRoleScope(summary, rec.roleType, rec.scopeID) then
V.Button(row, "RETIRER", 954, 7, 118, 40, "danger", function()
onRevoke(rec)
end)
end
end

local function buildRoleListSection(parent, u, x, y, w, h, title, subtitle, list, summary, onRevoke)
local box = V.Panel(parent, x, y, w, h)
V.Label(box, title .. " (" .. #list .. ")", "heading", 0, 0, 500, 36)
V.Label(box, subtitle, "meta", 0, 34, w, 24, C.muted)
V.Panel(box, 0, 62, w, 1, C.divider)
local scroll = MRP.F4._cl.scroll(box, 0, u(70), u(w), u(h - 72))
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)

if #list == 0 then
local empty = vgui.Create("EditablePanel", canvas)
empty:Dock(TOP)
empty:SetTall(u(46))
V.Label(empty, "Aucun titulaire enregistré dans votre périmètre.", "meta", 10, 8, w - 20, 30, C.muted)

return
end

for _, rec in ipairs(list) do
buildRoleRow(canvas, u, rec, summary, onRevoke)
end
end

local function buildGrantForm(parent, u, ctx, title, roleSet, emptyMsg)
local OrgRoles = MRP.OrgRoles
local summary = ctx.dashboard.summary
local manageable = istable(summary) and summary.manageableRoles or {}
local box = V.Panel(parent, 1136, 20, 616, 710, card)
V.Label(box, title, "heading", 24, 18, 568, 42)
V.Panel(box, 24, 66, 568, 1, C.divider)

local roleOptions = {}

for _, roleType in ipairs(OrgRoles and OrgRoles.RoleOrder or {}) do
local scopes = manageable[roleType]

if roleSet[roleType] and istable(scopes) and #scopes > 0 then
roleOptions[#roleOptions + 1] = {
value = roleType,
label = roleLabel(roleType),
scopes = scopes,
}
end
end

if #roleOptions == 0 then
V.Label(box, emptyMsg, "text18", 24, 96, 568, 80, C.muted)

return
end

local formState = ctx.formState
local selectedRole = formState.roleType
local selectedRoleOpt

for _, opt in ipairs(roleOptions) do
if opt.value == selectedRole then
selectedRoleOpt = opt

break
end
end

selectedRoleOpt = selectedRoleOpt or roleOptions[1]
formState.roleType = selectedRoleOpt.value
local roleDef = OrgRoles.GetDefinition(selectedRoleOpt.value)
local scopeType = roleDef and roleDef.scope or "faction"

local scopeOptions = {}
local validScope = false

for _, sid in ipairs(selectedRoleOpt.scopes) do
scopeOptions[#scopeOptions + 1] = {value = sid, label = formatScope(scopeType, sid)}

if sid == formState.scopeID then validScope = true end
end

if not validScope then
formState.scopeID = scopeOptions[1] and scopeOptions[1].value or ""
end

V.Label(box, "Rôle à attribuer", "meta", 24, 86, 568, 24, C.muted)
V.Select(box, 24, 114, 568, 50, roleOptions, formState.roleType, function(val)
formState.roleType = val
formState.scopeID = nil
formState.targetCharID = nil
ctx.redraw()
end)

local scopeTitle = scopeType == "faction" and "Faction cible" or "Régiment cible"
V.Label(box, scopeTitle, "meta", 24, 182, 568, 24, C.muted)
V.Select(box, 24, 210, 568, 50, scopeOptions, formState.scopeID, function(val)
formState.scopeID = val
formState.targetCharID = nil
ctx.redraw()
end)


local pool = {}

for _, m in ipairs(ctx.dashboard.onlineMembers or {}) do
pool[#pool + 1] = m
end

for _, m in ipairs(ctx.searchResults or {}) do
pool[#pool + 1] = m
end

local candidates = filterCandidatesForScope(pool, scopeType, formState.scopeID)
local validTarget = false

for _, opt in ipairs(candidates) do
if opt.value == formState.targetCharID then
validTarget = true

break
end
end

if not validTarget then
formState.targetCharID = candidates[1] and candidates[1].value or nil
end

V.Label(box, "Rechercher un membre hors ligne (facultatif)", "meta", 24, 280, 568, 24, C.muted)
local searchInput = UI.TextEntry(box)
searchInput:Dock(NODOCK)
searchInput:SetPos(u(24), u(308))
searchInput:SetSize(u(396), u(44))
searchInput.Entry:SetPlaceholderText("Nom ou matricule...")

if isstring(formState.searchQuery) and formState.searchQuery ~= "" then
searchInput.Entry:SetValue(formState.searchQuery)
end

V.Button(box, "CHERCHER", 432, 308, 160, 44, "secondary", function()
local query = string.Trim(searchInput.Entry:GetValue() or "")
formState.searchQuery = query
OrgRoles.SendSearch(query)
end)

V.Label(box, "Membre sélectionné (" .. #candidates .. " dans le périmètre)", "meta", 24, 372, 568, 24, C.muted)

if #candidates > 0 then
V.Select(box, 24, 400, 568, 50, candidates, formState.targetCharID, function(val)
formState.targetCharID = val
end)
else
V.Label(box, "Aucun membre trouvé dans ce périmètre.", "body", 24, 406, 568, 38, C.muted)
end

local existingHolder = roleDef and roleDef.unique
and findCurrentUniqueHolder(ctx.dashboard.roles, formState.roleType, formState.scopeID) or nil

if existingHolder then
local warnText = "Poste unique : remplace automatiquement " .. (existingHolder.name or "") .. "."
labelFitted(box, warnText, "meta", 24, 474, 568, 34, accentWarn, 4, u)
end

local applyBtn = V.Button(box, "ATTRIBUER", 24, 634, 568, 52, "primary", function()
local cid = formState.targetCharID

if not isnumber(cid) or cid <= 0 or formState.scopeID == "" then return end

local targetName = "#" .. cid

for _, opt in ipairs(candidates) do
if opt.value == cid then
targetName = opt.name

break
end
end

local detailMsg = roleLabel(formState.roleType) .. " · " .. formatScope(scopeType, formState.scopeID)

if existingHolder and existingHolder.charID ~= cid then
detailMsg = detailMsg .. " (remplace " .. (existingHolder.name or "") .. ")"
end

V.Confirm("CONFIRMER L'ATTRIBUTION ?", targetName, detailMsg, function()
OrgRoles.SendGrant(formState.roleType, formState.scopeID, cid)
end)
end)
applyBtn:SetEnabled(formState.targetCharID ~= nil and formState.scopeID ~= "")
end

local function buildFunctionsTab(body, u, ctx)
local summary = ctx.dashboard.summary
local roles = ctx.dashboard.roles or {}
local banner = V.Panel(body, 24, 20, 1088, 40, card)
banner.PaintOver = function(_, _, h)
R.Rect(0, 0, u(4), h, 0, C.gold)
end
V.Label(
banner,
"Les co-gérants n'ont pas accès à la trésorerie sans l'habilitation Trésorier.",
"meta", 16, 0, 1056, 40, C.gold
)

local function confirmRevoke(rec)
local scopeTxt = formatScope(rec.scopeType, rec.scopeID)
V.Confirm("RETIRER LA FONCTION ?", rec.name, roleLabel(rec.roleType) .. " · " .. scopeTxt, function()
MRP.OrgRoles.SendRevoke(rec.roleType, rec.scopeID, rec.charID)
end)
end

local factionList = filterRoles(roles, FACTION_FUNCTION_ROLES)
local regimentList = filterRoles(roles, REGIMENT_FUNCTION_ROLES)

buildRoleListSection(
body, u, 24, 74, 1088, 306,
"GESTION DES FACTIONS",
"Gérant de faction (1 max · SuperAdmin) · Co-gérant de faction",
factionList, summary, confirmRevoke
)
buildRoleListSection(
body, u, 24, 394, 1088, 336,
"GESTION DES RÉGIMENTS",
"Gérant de régiment (1 max · Gérant de faction) · Co-gérant de régiment",
regimentList, summary, confirmRevoke
)

buildGrantForm(
body, u, ctx,
"ATTRIBUER UNE FONCTION",
FUNCTION_ROLES,
"Consultation uniquement — aucune nomination de fonction autorisée à votre niveau."
)
end

local function buildHistoryRow(list, u, y, item)
local row = V.Panel(list, 0, y, 1088, 44, card)
local stampText = formatStamp(item.createdAt, true)
local actionText = ACTION_LABELS[item.action] or item.action or "—"
local roleText = roleLabel(item.roleType) .. " · " .. formatScope(item.scopeType, item.scopeID)
local targetText = item.targetName or ("#" .. tostring(item.targetCharID or 0))
local actorText = item.actorName or "—"
local fittedRole = T.FitText(roleText, T.Font("meta"), u(340))
local fittedTarget = T.FitText(targetText, T.Font("meta"), u(200))
local fittedActor = T.FitText(actorText, T.Font("meta"), u(180))
row:SetTooltip(stampText .. " · " .. actionText .. " · " .. roleText
.. "\nCible : " .. targetText .. " · Par : " .. actorText)
row.PaintOver = function(_, _, h)
T.DrawText(stampText, "meta", u(12), h / 2, C.muted, 0, 1)
T.DrawText(actionText, "meta", u(172), h / 2, C.gold, 0, 1)
T.DrawText(fittedRole, "meta", u(314), h / 2, C.text, 0, 1)
T.DrawText(fittedTarget, "meta", u(668), h / 2, C.text, 0, 1)
T.DrawText(fittedActor, "meta", u(884), h / 2, C.muted, 0, 1)
end
end

local function buildHabilitationsTab(body, u, ctx)
local summary = ctx.dashboard.summary
local roles = ctx.dashboard.roles or {}
local history = ctx.dashboard.roleHistory or {}

local banner = V.Panel(body, 24, 20, 1088, 44, card)
banner.PaintOver = function(_, _, h)
R.Rect(0, 0, u(4), h, 0, C.gold)
end
V.Label(
banner,
"Habilitations indépendantes : un membre peut être Trésorier sans être gérant. "
.. "Trésoreries faction et régiment sont séparées.",
"meta", 16, 0, 1056, 44, C.text
)

local function confirmRevoke(rec)
local scopeTxt = formatScope(rec.scopeType, rec.scopeID)
V.Confirm("RETIRER L'HABILITATION ?", rec.name, roleLabel(rec.roleType) .. " · " .. scopeTxt, function()
MRP.OrgRoles.SendRevoke(rec.roleType, rec.scopeID, rec.charID)
end)
end

local treasurers = filterRoles(roles, HABILITATION_ROLES)
local treasSub = "Trésorier de faction (Gérant de faction) · Trésorier de régiment (Gérant de régiment)"
buildRoleListSection(
body, u, 24, 78, 1088, 306,
"TRÉSORIERS ACTIFS",
treasSub,
treasurers, summary, confirmRevoke
)


V.Label(body, "HISTORIQUE DES NOMINATIONS & RETRAITS (" .. #history .. ")", "heading", 24, 398, 720, 36)
V.Panel(body, 24, 438, 1088, 1, C.divider)
local histPanel = V.Panel(body, 24, 446, 1088, 286)

local function drawHistoryPage(pageNum)
histPanel:Clear()
local pages = math.max(1, math.ceil(#history / HISTORY_PER_PAGE))
ctx.historyPage = math.Clamp(pageNum or 1, 1, pages)

if #history == 0 then
V.Label(histPanel, "Aucun mouvement enregistré.", "meta", 10, 12, 600, 32, C.muted)

return
end

local first = (ctx.historyPage - 1) * HISTORY_PER_PAGE

for i = 1, math.min(HISTORY_PER_PAGE, #history - first) do
buildHistoryRow(histPanel, u, (i - 1) * 48, history[first + i])
end

if pages > 1 then
V.Pager(histPanel, 0, 236, 1088, ctx.historyPage, pages, drawHistoryPage)
end
end

drawHistoryPage(ctx.historyPage)

buildGrantForm(
body, u, ctx,
"ATTRIBUER UNE HABILITATION",
HABILITATION_ROLES,
"Consultation uniquement — aucune attribution de trésorier autorisée à votre niveau."
)
end

local function buildAllocationCard(body, u, treasury)
local box = V.Panel(body, 1136, 20, 616, 232, card)
V.Label(box, "ATTRIBUTION DE FONDS (FACTION → RÉGIMENT)", "section", 20, 12, 576, 30, C.gold)
V.Panel(box, 20, 46, 576, 1, C.divider)

local unitOpts = {}

for _, unit in ipairs(treasury.units or {}) do
unitOpts[#unitOpts + 1] = {value = unit.id, label = (unit.short or unit.name) .. " · " .. unit.name}
end

if #unitOpts == 0 then
V.Label(box, "Aucun régiment destinataire disponible.", "body", 20, 74, 576, 36, C.muted)

return
end

local selectedReg = unitOpts[1].value
V.Label(box, "Régiment destinataire", "meta", 20, 56, 280, 22, C.muted)
V.Select(box, 20, 80, 366, 44, unitOpts, selectedReg, function(val) selectedReg = val end)

V.Label(box, "Montant", "meta", 400, 56, 196, 22, C.muted)
local amountEntry = UI.TextEntry(box)
amountEntry:Dock(NODOCK)
amountEntry:SetPos(u(400), u(80))
amountEntry:SetSize(u(196), u(44))
amountEntry.Entry:SetNumeric(true)
amountEntry.Entry:SetPlaceholderText("Ex : 5000")

V.Label(box, "Motif (obligatoire, 1–240 caractères)", "meta", 20, 132, 380, 22, C.muted)
local reasonEntry = UI.TextEntry(box)
reasonEntry:Dock(NODOCK)
reasonEntry:SetPos(u(20), u(158))
reasonEntry:SetSize(u(408), u(44))
reasonEntry.Entry:SetPlaceholderText("Dotation trimestrielle, matériel, opération...")

V.Button(box, "TRANSFÉRER", 440, 158, 156, 44, "primary", function()
local amount = math.floor(tonumber(amountEntry.Entry:GetValue()) or 0)
local reason = string.Trim(reasonEntry.Entry:GetValue() or "")

if amount <= 0 then
chat.AddText(C.danger, "[MRBS] Saisissez un montant entier positif.")

return
end

if reason == "" or #reason > 240 then
chat.AddText(C.danger, "[MRBS] Saisissez un motif valide (1 à 240 caractères).")

return
end

local targetName = formatScope("regiment", selectedReg)
V.Confirm("CONFIRMER LE TRANSFERT ?", formatBalance(amount) .. " → " .. targetName, reason, function()
MRP.OrgRoles.SendAllocate(selectedReg, amount, reason)
end)
end)
end

local function buildLedgerRow(panel, u, y, row, odd)
local line = V.Panel(panel, 0, y, 1728, 44)
local bg = odd and paper or nil
local dateStr = formatStamp(row.createdAt, true)
local typeStr = T.FitText(LEDGER_CATEGORY_LABELS[row.category] or row.category or "—", T.Font("meta"), u(228))
local actorStr = T.FitText(row.actorName ~= "" and row.actorName or row.actor or "—", T.Font("meta"), u(232))
local originStr = T.FitText(formatAccount(row.debit), T.Font("meta"), u(328))
local destStr = T.FitText(formatAccount(row.credit), T.Font("meta"), u(328))
local amountStr = formatBalance(row.amount)
local detail = isstring(row.detail) and row.detail ~= "" and row.detail or "Aucun motif renseigné"
line:SetTooltip(dateStr .. " · " .. (LEDGER_CATEGORY_LABELS[row.category] or row.category or "")
.. "\nAuteur : " .. (row.actorName ~= "" and row.actorName or row.actor or "—")
.. "\nOrigine : " .. formatAccount(row.debit) .. " → Destinataire : " .. formatAccount(row.credit)
.. "\nMontant : " .. amountStr .. "\nMotif : " .. detail)
line.Paint = function(_, w, h)
if bg then R.Rect(0, 0, w, h, 0, bg) end

T.DrawText(dateStr, "meta", u(16), h / 2, C.muted, 0, 1)
T.DrawText(typeStr, "meta", u(216), h / 2, C.text, 0, 1)
T.DrawText(actorStr, "meta", u(464), h / 2, C.text, 0, 1)
T.DrawText(originStr, "meta", u(716), h / 2, C.muted, 0, 1)
T.DrawText(destStr, "meta", u(1064), h / 2, C.text, 0, 1)
T.DrawText(amountStr, "action", w - u(20), h / 2, C.gold, 2, 1)
end
end

local function buildTreasuryTab(body, u, ctx)
local treasury = ctx.dashboard.treasury

if not istable(treasury) then return end

local leftW = treasury.canAllocate and 1088 or 1728
local balancesBox = V.Panel(body, 24, 20, leftW, 232, card)
V.Label(balancesBox, "TRÉSORERIES & SOLDES", "section", 20, 12, 420, 30, C.gold)
V.Panel(balancesBox, 20, 46, leftW - 40, 1, C.divider)

local unitsX = 20
local unitsW = leftW - 40

if treasury.factionBalance ~= nil then
local facCard = V.Panel(balancesBox, 20, 58, 324, 156, paper)
facCard.PaintOver = function(_, w, h)
R.Outline(0, 0, w, h, 0, C.gold, 1)
end
V.Label(facCard, "TRÉSORERIE FACTION", "meta", 16, 16, 292, 24, C.muted)
labelFitted(facCard, formatScope("faction", treasury.faction), "heading", 16, 44, 292, 40, C.text, 4, u)
labelFitted(facCard, formatBalance(treasury.factionBalance), "headline", 16, 94, 292, 48, C.gold, 4, u)
unitsX = 360
unitsW = leftW - 380
end

local unitScroll = MRP.F4._cl.scroll(balancesBox, u(unitsX), u(58), u(unitsW), u(156))
local unitCanvas = unitScroll:GetCanvas()
unitCanvas:DockPadding(0, 0, 0, 0)

if #(treasury.units or {}) == 0 then
local empty = vgui.Create("EditablePanel", unitCanvas)
empty:Dock(TOP)
empty:SetTall(u(44))
V.Label(empty, "Aucune trésorerie régimentaire dans votre périmètre.", "meta", 8, 8, unitsW - 16, 30, C.muted)
else
for _, unit in ipairs(treasury.units) do
local uRow = vgui.Create("EditablePanel", unitCanvas)
uRow:Dock(TOP)
uRow:DockMargin(0, 0, 0, u(4))
uRow:SetTall(u(46))
local labelText = T.FitText((unit.short or "") .. " · " .. (unit.name or unit.id), T.Font("body"), u(unitsW - 220))
local balText = formatBalance(unit.balance)
uRow.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, paper)
V.Crest(unit.id, u(10), u(7), u(32))
T.DrawText(labelText, "body", u(52), h / 2, C.text, 0, 1)
T.DrawText(balText, "action", w - u(16), h / 2, C.gold, 2, 1)
end
end
end

if treasury.canAllocate then
buildAllocationCard(body, u, treasury)
end


local ledger = istable(treasury.ledger) and treasury.ledger or {}
local ledgerBox = V.Panel(body, 24, 270, 1728, 460, card)
V.Label(
ledgerBox,
"HISTORIQUE DES TRANSFERTS & MOUVEMENTS FINANCIERS (" .. #ledger .. ")",
"section", 16, 10, 960, 30, C.gold
)
V.Label(ledgerBox, "DATE & HEURE", "meta", 16, 44, 192, 26, C.muted)
V.Label(ledgerBox, "TYPE D'OPÉRATION", "meta", 216, 44, 240, 26, C.muted)
V.Label(ledgerBox, "AUTEUR", "meta", 464, 44, 244, 26, C.muted)
V.Label(ledgerBox, "ORIGINE", "meta", 716, 44, 340, 26, C.muted)
V.Label(ledgerBox, "DESTINATAIRE", "meta", 1064, 44, 340, 26, C.muted)
V.Label(ledgerBox, "MONTANT", "meta", 1412, 44, 296, 26, C.muted, 6)
V.Panel(ledgerBox, 16, 72, 1696, 1, C.divider)
local rowsPanel = V.Panel(ledgerBox, 0, 78, 1728, 376)

local function drawLedgerPage(pageNum)
rowsPanel:Clear()
local pages = math.max(1, math.ceil(#ledger / LEDGER_PER_PAGE))
ctx.ledgerPage = math.Clamp(pageNum or 1, 1, pages)

if #ledger == 0 then
V.Label(rowsPanel, "Aucun mouvement financier enregistré.", "body", 20, 18, 600, 34, C.muted)

return
end

local first = (ctx.ledgerPage - 1) * LEDGER_PER_PAGE

for i = 1, math.min(LEDGER_PER_PAGE, #ledger - first) do
buildLedgerRow(rowsPanel, u, (i - 1) * 46, ledger[first + i], i % 2 == 0)
end

if pages > 1 then
V.Pager(rowsPanel, 0, 324, 1728, ctx.ledgerPage, pages, drawLedgerPage)
end
end

drawLedgerPage(ctx.ledgerPage)
end

function CL.BuildManagement(parent, u)
local OrgRoles = MRP.OrgRoles

if not OrgRoles then
V.Label(parent, "Module de gestion indisponible.", "heading", 0, 24, 800, 48, C.muted)

return
end

mountSerial = mountSerial + 1
local hookName = HOOK_PREFIX .. mountSerial
local updatedHookName = HOOK_UPDATED_PREFIX .. mountSerial
local ctx = {
dashboard = OrgRoles._dashboard,
searchResults = {},
activeSubTab = nil,
feedback = nil,
formState = {},
historyPage = 1,
ledgerPage = 1,
}

local function buildTabsList()
local dash = ctx.dashboard

if not istable(dash) or not istable(dash.summary) then return {} end

local list = {}

if hasFunctionTabAccess(dash.summary) then
list[#list + 1] = {id = "functions", title = "FONCTIONS", width = 200}
end

if hasHabilitationTabAccess(dash.summary, dash.roles) then
list[#list + 1] = {id = "habilitations", title = "HABILITATIONS", width = 224}
end

if istable(dash.treasury) then
list[#list + 1] = {id = "treasury", title = "TRÉSORERIE & LOGISTIQUE", width = 316}
end

return list
end

local function redraw()
if not IsValid(parent) then return end

parent:Clear()

if not istable(ctx.dashboard) or not istable(ctx.dashboard.summary) then
V.Label(parent, "GESTION HIÉRARCHIQUE & LOGISTIQUE", "heading", 0, 0, 900, 52)
V.Label(parent, "Chargement du tableau de gestion...", "text18", 0, 68, 700, 40, C.muted)
V.Button(parent, "ACTUALISER", 0, 124, 212, 48, "secondary", function()
OrgRoles.RequestDashboard()
end)

return
end

local subTabs = buildTabsList()

if #subTabs == 0 then
V.Label(parent, "Aucun accès de gestion disponible.", "heading", 0, 24, 900, 48, C.muted)

return
end

local found = false

for _, tab in ipairs(subTabs) do
if tab.id == ctx.activeSubTab then
found = true

break
end
end

if not found then
ctx.activeSubTab = subTabs[1].id
end

local x = 0

for _, tab in ipairs(subTabs) do
V.Tab(parent, tab.title, x, 0, tab.width, 62, ctx.activeSubTab == tab.id, function()
if ctx.activeSubTab ~= tab.id then
ctx.activeSubTab = tab.id
ctx.formState = {}
redraw()
end
end)
x = x + tab.width
end

if istable(ctx.feedback) and isstring(ctx.feedback.message) and ctx.feedback.message ~= "" then
local fbColor = ctx.feedback.ok and accentOnline or C.danger
labelFitted(parent, ctx.feedback.message, "meta", 764, 12, 800, 40, fbColor, 6, u)
end

V.Button(parent, "ACTUALISER", 1584, 8, 192, 46, "secondary", function()
OrgRoles.RequestDashboard()
end)

local body = V.Panel(parent, 0, 74, 1776, 750, paper)

if ctx.activeSubTab == "functions" then
buildFunctionsTab(body, u, ctx)
elseif ctx.activeSubTab == "habilitations" then
buildHabilitationsTab(body, u, ctx)
elseif ctx.activeSubTab == "treasury" then
buildTreasuryTab(body, u, ctx)
end
end

ctx.redraw = redraw

hook.Add("ParadoxMRP:OrgManagementData", hookName, function(event)
if not IsValid(parent) then
hook.Remove("ParadoxMRP:OrgManagementData", hookName)

return
end

if not istable(event) then return end

local resp = OrgRoles.Response or {}
local kind = event.kind
local data = istable(event.data) and event.data or event

if kind == resp.FEEDBACK or (kind == nil and isbool(data.ok) and not istable(data.summary)) then
ctx.feedback = {ok = data.ok == true, message = tostring(data.message or "")}
redraw()

return
end

if kind == resp.SEARCH_RESULTS or (kind == nil and istable(data.results) and not istable(data.summary)) then
ctx.searchResults = istable(data.results) and data.results or {}
redraw()

return
end

if istable(data.summary) then
ctx.dashboard = data

if istable(data.feedback) then
ctx.feedback = data.feedback
end

if istable(data.searchResults) then
ctx.searchResults = data.searchResults
end

redraw()
end
end)

local function requestDashboard()
if not OrgRoles.RequestDashboard() then
timer.Create(RETRY_TIMER, 0.3, 1, function()
if IsValid(parent) then
OrgRoles.RequestDashboard()
end
end)
end
end

hook.Add("ParadoxMRP:OrgRolesUpdated", updatedHookName, function(summary)
if not IsValid(parent) then
hook.Remove("ParadoxMRP:OrgRolesUpdated", updatedHookName)

return
end


if istable(OrgRoles._dashboard) and OrgRoles._dashboard.summary == summary then return end

ctx.dashboard = nil
OrgRoles._dashboard = nil
local latest = istable(summary) and summary or OrgRoles.GetLocalSummary()
local hasTreasury = istable(latest)
and (latest.canAccessFactionTreasury == true or latest.canAccessRegimentTreasury == true)

if ctx.activeSubTab == "treasury" and not hasTreasury then
ctx.activeSubTab = nil
end

redraw()
requestDashboard()
end)

parent.OnRemove = function()
hook.Remove("ParadoxMRP:OrgManagementData", hookName)
hook.Remove("ParadoxMRP:OrgRolesUpdated", updatedHookName)
timer.Remove(RETRY_TIMER)
end

redraw()
requestDashboard()
end

