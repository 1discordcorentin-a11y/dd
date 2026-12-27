-- oink.industries
-- lua source: @militaryrp/gamemode/modules/jobs/cl_training_search.lua

local M, UI = ParadoxMRP.UI, Paradox.UI
local channel = "ParadoxMRP:TrainingSearch"
local offline, serial, nextSend = nil, 0, 0
local unavailable = "Dossier indisponible. Relancez la recherche."

local function validTarget(item)
return istable(item) and isnumber(item.id) and item.id > 0 and item.id <= 2147483647 and item.id % 1 == 0
and isstring(item.name) and item.name ~= "" and ParadoxMRP.JobRegiments[item.regiment] ~= nil
end

local function label(item)
local parts = {item.name, ParadoxMRP.JobRegiments[item.regiment].short}

if isstring(item.matricule) and item.matricule ~= "" then
parts[#parts + 1] = item.matricule
else
parts[#parts + 1] = "#" .. item.id
end

if isstring(item.email) and item.email ~= "" then
parts[#parts + 1] = item.email
end

return table.concat(parts, " · ")
end

local function copyOfflineEmails(emails, btn, resetLabel)
if #emails == 0 then
chat.AddText(UI.Theme.colors.danger, "[MRBS] Aucune adresse e-mail disponible.")

return
end

SetClipboardText(table.concat(emails, ", "))
local msg = #emails == 1 and "1 adresse e-mail copiée dans le presse-papiers."
or (#emails .. " adresses e-mail copiées dans le presse-papiers.")
chat.AddText(UI.Theme.colors.gold, "[MRBS] " .. msg)

if IsValid(btn) then
btn:SetText("Copié !")
timer.Simple(1.5, function()
if IsValid(btn) then btn:SetText(resetLabel()) end
end)
end
end

local function header(parent, text)
local title = UI.Create("DLabel", parent)
title:Dock(TOP)
title:SetTall(UI.Scale(34))
title:SetFont(M.Font("body"))
title:SetTextColor(UI.Theme.colors.text)
title:SetText(text)
title:SetTooltip(text)

return title
end

local function collectCheckedEmails(list, selected)
local emails, seen = {}, {}
local count = 0

for _, item in ipairs(list) do
if selected[item.id] then
count = count + 1
local addr = isstring(item.email) and string.Trim(item.email) or ""

if addr ~= "" and not seen[addr] then
seen[addr] = true
emails[#emails + 1] = addr
end
end
end

return emails, count
end

local function results(body, data, selectTarget)
local S = UI.Scale
local list = data.results

if not istable(list) or #list > 40 then return header(body, unavailable) end

for _, item in ipairs(list) do
if not validTarget(item) then return header(body, unavailable) end
end

if #list == 0 then return header(body, "Aucun personnage hors ligne dans votre périmètre.") end
if data.partial then header(body, "Résultats partiels. Précisez votre recherche.") end

local selected, boxes = {}, {}
local actions = vgui.Create("EditablePanel", body)
actions:Dock(TOP)
actions:SetTall(S(40))
actions:DockMargin(0, 0, 0, S(6))
local selectAllBtn = M.LayoutButton(actions)
selectAllBtn:Dock(LEFT)
selectAllBtn:SetWide(S(164))
selectAllBtn:SetText("Tout sélectionner")
selectAllBtn.paradoxVariant = "secondary"

local copyAllBtn = M.LayoutButton(actions)
copyAllBtn:Dock(LEFT)
copyAllBtn:DockMargin(S(8), 0, 0, 0)
copyAllBtn:SetWide(S(244))
copyAllBtn.paradoxVariant = "secondary"

local function copyAllCaption()
local _, count = collectCheckedEmails(list, selected)

return count > 0 and ("Copier e-mails (" .. count .. ")") or "Copier e-mails"
end

local function refreshBar()
local _, count = collectCheckedEmails(list, selected)
local allChecked = count == #list and #list > 0
selectAllBtn:SetText(allChecked and "Vider la sélection" or "Tout sélectionner")
copyAllBtn:SetText(copyAllCaption())
copyAllBtn:SetEnabled(count > 0)
copyAllBtn.paradoxVariant = count > 0 and "primary" or "secondary"
end

selectAllBtn.DoClick = function()
local _, count = collectCheckedEmails(list, selected)
local nextState = count < #list

for _, item in ipairs(list) do
selected[item.id] = nextState or nil
local box = boxes[item.id]

if IsValid(box) then box:SetChecked(nextState) end
end

refreshBar()
end

copyAllBtn.DoClick = function()
local emails = collectCheckedEmails(list, selected)
copyOfflineEmails(emails, copyAllBtn, copyAllCaption)
end

refreshBar()
local canvas = UI.Scroll(body):GetCanvas()

for _, item in ipairs(list) do
local row = vgui.Create("EditablePanel", canvas)
row:Dock(TOP)
row:SetTall(S(50))
local box = UI.Create("DCheckBox", row)
box.paradoxDirect = false
box:Dock(LEFT)
box:DockMargin(S(4), S(13), S(10), S(13))
box:SetWide(S(24))
box:SetChecked(false)
box.OnChange = function(_, value)
selected[item.id] = value or nil
refreshBar()
end
boxes[item.id] = box

local open = M.LayoutButton(row)
open:Dock(RIGHT)
open:DockMargin(S(8), S(5), 0, S(5))
open:SetWide(S(132))
open:SetText("Consulter")
open.paradoxVariant = "secondary"
open.DoClick = function() selectTarget(item.id) end

local email = isstring(item.email) and string.Trim(item.email) or ""

if email ~= "" then
local copyBtn = M.LayoutButton(row)
copyBtn:Dock(RIGHT)
copyBtn:DockMargin(S(8), S(5), 0, S(5))
copyBtn:SetWide(S(140))
copyBtn:SetText("Copier e-mail")
copyBtn.paradoxVariant = "ghost"
copyBtn.DoClick = function()
copyOfflineEmails({email}, copyBtn, function() return "Copier e-mail" end)
end
end

header(row, label(item)):Dock(FILL)
end
end

local function formatSummaryList(list, isMedals)
if not istable(list) or #list == 0 then return "Aucun" end

local out = {}

for i = 1, math.min(#list, 12) do
local entry = list[i]
out[i] = isMedals and (istable(entry) and entry.title or "") or tostring(entry)
end

local text = table.concat(out, ", ")

if #list > 12 then
text = text .. " (+" .. (#list - 12) .. ")"
end

return text
end

local function addDetailLine(parent, text, tip)
local line = header(parent, text)
line:SetTall(UI.Scale(26))
line:SetFont(M.Font("meta"))
line:SetTextColor(UI.Theme.colors.text)

if tip then line:SetTooltip(tip) end

return line
end

local function buildOfflineSummary(body, details)
local S = UI.Scale
local card = vgui.Create("EditablePanel", body)
card:Dock(TOP)
card:DockPadding(S(10), S(6), S(10), S(6))
card:DockMargin(0, S(4), 0, S(8))
card:SetTall(S(142))
local bg = UI.Theme.colors.rowSurface
card.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, 0, bg)
end

local rankText = (details.rankName or "—")
if isstring(details.rankGroupName) and details.rankGroupName ~= "" then
rankText = rankText .. " (" .. details.rankGroupName .. ")"
end

local identityLine = "Grade : " .. rankText
.. "   ·   Régiment : " .. (details.regimentName or "—")
.. "   ·   Faction : " .. (details.factionName or "—")
addDetailLine(card, identityLine)

local contactLine = "Matricule : " .. (details.matricule ~= "" and details.matricule or "—")
.. "   ·   E-mail : " .. (details.email ~= "" and details.email or "Non renseignée")
addDetailLine(card, contactLine)

local rolesList = istable(details.roles) and details.roles or {}
local rolesSummary = #rolesList > 0 and table.concat(rolesList, ", ") or "Aucune"
addDetailLine(card, "Fonctions & Habilitations (" .. #rolesList .. ") : " .. rolesSummary, rolesSummary)

local whList = istable(details.whitelists) and details.whitelists or {}
local certList = istable(details.certificates) and details.certificates or {}
local medalList = istable(details.medals) and details.medals or {}
local whText = formatSummaryList(whList, false)
local certText = formatSummaryList(certList, false)
local medalText = formatSummaryList(medalList, true)
addDetailLine(card, "Whitelists (" .. #whList .. ") : " .. whText, whText)
addDetailLine(
card,
"Brevets (" .. #certList .. ") : " .. certText .. "   ·   Médailles (" .. #medalList .. ") : " .. medalText,
"Brevets : " .. certText .. "\nMédailles : " .. medalText
)
end

local function detail(body, data, id, back)
local S = UI.Scale
local items = data.rows

if not validTarget(data.target) or data.target.id ~= id or not istable(items) or #items > 512 then
return header(body, unavailable)
end

for _, item in ipairs(items) do
if not istable(item) or not isstring(item.title) or not isstring(item.scope)
or not isstring(item.tab) or not isbool(item.remove) then return header(body, unavailable) end
end

local bar = vgui.Create("EditablePanel", body)
bar:Dock(TOP)
bar:SetTall(S(42))
local previous = M.LayoutButton(bar)
previous:Dock(RIGHT)
previous:SetWide(S(144))
previous:SetText("Retour")
previous:SetTooltip("Retour aux résultats")
previous.paradoxVariant = "secondary"
previous.DoClick = back

local email = (istable(data.details) and isstring(data.details.email) and data.details.email)
or (isstring(data.target.email) and data.target.email) or ""
email = string.Trim(email)

if email ~= "" then
local copyBtn = M.LayoutButton(bar)
copyBtn:Dock(RIGHT)
copyBtn:DockMargin(0, 0, S(8), 0)
copyBtn:SetWide(S(156))
copyBtn:SetText("Copier e-mail")
copyBtn.paradoxVariant = "secondary"
copyBtn.DoClick = function()
copyOfflineEmails({email}, copyBtn, function() return "Copier e-mail" end)
end
end

header(bar, label(data.target)):Dock(FILL)
local stamp, date = data.connectedAt, "non enregistrée"

if isnumber(stamp) and stamp >= 1 and stamp <= 4294967295 and stamp % 1 == 0 then
date = os.date("%d/%m/%Y à %H:%M", stamp)
end

local info = header(body, "Lecture seule   ·   Dernière connexion " .. date)
info:SetFont(M.Font("meta"))
info:SetTextColor(UI.Theme.colors.muted)

if istable(data.details) then
buildOfflineSummary(body, data.details)
end

if #items == 0 then return header(body, "Aucun droit consultable dans ce dossier.") end

local rights = UI.Create("DListView", body)
rights:Dock(FILL)
rights:SetDataHeight(S(34))
rights:AddColumn("Droit")
rights:AddColumn("Portée"):SetFixedWidth(S(164))
rights:AddColumn("État"):SetFixedWidth(S(126))

for _, item in ipairs(items) do
local status = item.remove and "Accordé" or "Non accordé"
local row = rights:AddLine(item.title, item.scope, status)
row:SetTooltip(item.tab .. " · " .. item.title .. " · " .. item.scope .. " · " .. status)
end
end

function M.TrainingSearch(frame, view, visible)
local S = UI.Scale
local panel = vgui.Create("EditablePanel", frame.Body)
panel:Dock(FILL)
local bar = vgui.Create("EditablePanel", panel)
bar:Dock(TOP)
bar:SetTall(S(48))
bar:DockMargin(0, 0, 0, S(8))
local find = M.LayoutButton(bar)
find:Dock(RIGHT)
find:SetWide(S(192))
find:SetText("Rechercher")
local entry = UI.SearchEntry(bar, "Nom, SteamID64, matricule ou e-mail", true)
local field = entry:GetParent()
field:Dock(FILL)
field:DockMargin(0, 0, S(10), 0)
M.StyleSearch(field, S)
local body = vgui.Create("EditablePanel", panel)
body:Dock(FILL)
local page = {view = view}
offline = page
local function live()
local ply = LocalPlayer()
return offline == page and visible() and IsValid(panel) and IsValid(frame)
and IsValid(ply) and ply:GetCharID() == view.character
end
page.live = live
local function clear(message)
page.serial, page.deadline, page.queued = nil, nil, nil
body:Clear()
if message then header(body, message) end
end
local function dispatch()
local now = CurTime()
if page.deadline and now >= page.deadline then return clear(unavailable) end
if not page.queued or now < nextSend then return end
page.queued, nextSend = nil, now + 0.35
net.Start(channel)
net.WriteUInt(view.revision, 32)
net.WriteUInt(page.serial, 32)
net.WriteUInt(page.id, 32)
net.WriteString(page.id == 0 and page.query or "")
net.SendToServer()
end
local function request(id)
if not live() then return end
local query = string.Trim(entry:GetValue())
if #query < 1 or #query > 64 or query:find("%c") then
return clear("Saisissez un nom ou un SteamID64 valide (64 octets maximum).")
end
if query:match("^%d+$") and not Paragon.IsValidSteamID64(query) then
return clear("Saisissez un SteamID64 complet et valide.")
end
if page.deadline and page.id == id and page.query == query then return end
clear(id == 0 and "Recherche en cours…" or "Chargement du dossier…")
serial = (serial % 4294967295) + 1
page.serial, page.id, page.query = serial, id, query
page.queued, page.deadline = true, CurTime() + 12
dispatch()
end
local function search() request(0) end
find.DoClick, entry.OnEnter = search, search
entry.OnValueChange = function(_, text)
if page.serial and string.Trim(text) ~= page.query then clear() end
end
panel.Think = function()
if live() then dispatch() end
end
panel.OnRemove = function()
if offline == page then offline = nil end
end
function page.receive(data)
if data.denied then return frame:Close() end
if data.stale then return clear(data.error or unavailable) end
if not page.deadline or page.queued then return end
if CurTime() >= page.deadline then return clear(unavailable) end
if data.error then return clear(data.error) end
body:Clear()
page.deadline = nil
if page.id == 0 then results(body, data, request) else detail(body, data, page.id, search) end
end
return panel
end

net.Receive(channel, function(bits)
local page = offline
if not page or not page.serial or bits < 120 or not page.live() then return end
if net.ReadUInt(32) ~= page.view.character or net.ReadUInt(32) ~= page.view.revision
or net.ReadUInt(32) ~= page.serial then return end
local data = M.ReadRecords(bits - 96)
if data then page.receive(data) end
end)

