-- oink.industries
-- lua source: @militaryrp/gamemode/modules/jobs/cl_training.lua

local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local channel = "ParadoxMRP:Training"
local deltaChannel = "ParadoxMRP:TrainingDelta"
local window, current, opening, session
local context = "ParadoxMRP:TrainingContext"
local scopeCharacter, scopeHint
local FLUSH_TIMER = "ParadoxMRP:TrainingFlush"
local FLUSH_DELAY = 0.12
local MIN_SEND_INTERVAL = 0.07
local INFLIGHT_TIMEOUT = 5
local lastSendAt = 0

net.Receive(context, function()
scopeCharacter, scopeHint = net.ReadUInt(32), net.ReadUInt(2)
if scopeHint == 0 and current and current.character == scopeCharacter and current.canSearch then
if IsValid(window) then window:Close() end
if session and IsValid(session.parent) then session.parent:Clear() end
end
end)

local function open(target, owner)
local ply = LocalPlayer()
if not IsValid(ply) or not ply:InChar() then return end
opening = owner
if owner then owner.opened = RealTime() end
net.Start(context)
net.WriteUInt(ply:GetCharID(), 32)
if target then
net.WriteUInt(target:EntIndex(), 16)
net.WriteUInt(target:GetCharID(), 32)
end
net.SendToServer()
end

ParadoxMRP.OpenTraining = open
concommand.Add("marnal_wh", function() open() end)

hook.Add("Initialize", "ParadoxMRP:TrainingShortcuts", function()
local icon = "icon16/award_star_gold_1.png"
list.Set("DesktopWindows", "ParadoxMRPTraining", {
title = "Habilitations", icon = icon, width = 320, height = 200,
init = function(_, frame)
frame:Remove()
open()
end,
})
properties.Add("marnal_wh_character", {
MenuLabel = "Habilitations et brevets", MenuIcon = icon, Order = 710,
Filter = function(_, target, ply)
if not IsValid(ply) or not IsValid(target) or not target:IsPlayer() or target == ply
or scopeCharacter ~= ply:GetCharID() or (scopeHint ~= 1 and scopeHint ~= 2 and scopeHint ~= 3) then return false end
local actor, subject = ply:GetChar(), target:GetChar()
if not actor or not subject or (scopeHint ~= 3 and actor:GetFaction() ~= subject:GetFaction()) then return false end
if scopeHint == 1 and (actor:GetRegimentID() == "" or actor:GetRegimentID() ~= subject:GetRegimentID()) then return false end
return ply:GetShootPos():DistToSqr(target:WorldSpaceCenter()) <= 1024 ^ 2
end,
Action = function(self, target)
if self:Filter(target, LocalPlayer()) then open(target) end
end,
})
end)

local BATCH_SENTINEL = 65534
local MAX_BATCH_OPS = 256

local function request(view, id, index)
if current ~= view or LocalPlayer():GetCharID() ~= view.character then return end

lastSendAt = RealTime()
net.Start(channel)
net.WriteUInt(view.revision, 32)
net.WriteUInt(id, 32)
net.WriteUInt(index, 16)
net.SendToServer()
end

local function requestBatch(view, id, indices)
if current ~= view or LocalPlayer():GetCharID() ~= view.character then return end
if not istable(indices) or #indices == 0 then return end

local count = math.min(#indices, MAX_BATCH_OPS)
lastSendAt = RealTime()
net.Start(channel)
net.WriteUInt(view.revision, 32)
net.WriteUInt(id, 32)
net.WriteUInt(BATCH_SENTINEL, 16)
net.WriteUInt(count, 16)

for i = 1, count do
net.WriteUInt(indices[i], 16)
end

net.SendToServer()
end

local function takePost(frame, view, item, regiment)
local function submit()
local ply = LocalPlayer()
if not IsValid(frame) or current ~= view or not IsValid(ply) or ply:GetCharID() ~= view.character then return end
frame:Close()
RunConsoleCommand(regiment and "paradoxmrp_regiment" or "paradoxmrp_job", item.id)
end
if not regiment then return submit() end
local message = "Nouvelle affectation · " .. item.name .. "\nVotre personnage quittera sa whitelist actuelle."
MRPUI.Confirm("Confirmer l’affectation", message, submit)
end

local function certificatePreview(parent, profile, names)
local ids = profile.certificateIDs
if profile.faction ~= "france" or not istable(ids) or #ids ~= #names then return end
local images, first = {}
for i, name in ipairs(names) do
if isstring(name) then
images[i] = MRPUI.CertificateImage(ids[i])
if images[i] and not first then first = i end
end
end
if not first then return end

local page = vgui.Create("EditablePanel", parent)
page:Dock(FILL)
local preview = vgui.Create("EditablePanel", page)
preview:Dock(RIGHT)
preview:DockMargin(UI.Scale(16), 0, 0, 0)
preview:SetWide(math.min(UI.Scale(240), 256))
preview.selected = first
preview.Paint = function(self, w, h)
local image = images[self.selected]
if not image then return end
local side = math.min(w, h)
local width = math.floor(math.min(side, side * image.ratio) + 0.5)
local height = math.floor(math.min(side, side / image.ratio) + 0.5)
surface.SetDrawColor(255, 255, 255, 255)
surface.SetMaterial(image.material)
surface.DrawTexturedRect(math.floor((w - width) / 2), math.floor((side - height) / 2), width, height)
end
return page, preview
end

local function personalRow(frame, view, canvas, colors, index, item, regiment, preview)
local S = UI.Scale
local row = vgui.Create("EditablePanel", canvas)
row:Dock(TOP)
row:SetTall(S(54))
local name = item.name
local catalog = MRPUI.UnitCatalog
local crest = regiment and catalog.units[item.id]
local inset = crest and S(56) or S(16)
local status = item.denial
if item.active then
local active = regiment and "Affectation actuelle" or "En poste"
status = status and (active .. " · " .. status) or active
end
local reserve = status and MRPUI.TextWidth(status, "meta") + S(16) or 0
if item.id and not status then
local action = MRPUI.LayoutButton(row)
action:Dock(RIGHT)
action:DockMargin(0, S(7), S(10), S(7))
action:SetWide(S(212))
action:SetText(regiment and "Rejoindre" or "Prendre le poste")
action.paradoxVariant = "secondary"
action.DoClick = function() takePost(frame, view, item, regiment) end
reserve = S(222)
end
local bg = item.active and colors.selected or (index % 2 == 0 and colors.rowSurface)
if preview then
row.OnCursorEntered = function() preview.selected = index end
end
row.PerformLayout = function(self, w)
name = MRPUI.FitText(item.name, MRPUI.Font("body"), w - inset - S(16) - reserve)
self:SetTooltip(name ~= item.name and item.name or nil)
end
row.Paint = function(_, w, h)
local fill = preview and preview.selected == index and colors.selected or bg
if fill then UI.Renderer.Rect(0, 0, w, h, 0, fill) end
if crest then catalog.DrawCrest(crest, S(10), (h - S(38)) / 2, S(38) / 208) end
MRPUI.DrawText(name, "body", inset, h / 2, colors.text, 0, 1)
if status then MRPUI.DrawText(status, "meta", w - S(16), h / 2, item.active and colors.gold or colors.muted, 2, 1) end
end
end

local function personal(frame, view)
local S = UI.Scale
local profile = view.profile
local colors = ParadoxMRP.Palettes.GetFactionPreviewColors(profile.faction)
local tabs = vgui.Create("EditablePanel", frame.Body)
tabs:Dock(TOP)
tabs:DockMargin(0, S(14), 0, S(14))
tabs:SetTall(S(42))
local buttons, page, selected = {}
local function show(button, items, regiment, empty)
if selected == button then return end
if selected then selected.paradoxVariant = "secondary" end
selected = button
selected.paradoxVariant = "primary"
if IsValid(page) then page:Remove() end
if not items then
page = MRPUI.TrainingSearch(frame, view, function() return current == view and selected == button end)
return
end
local container, preview
if items == view.own then container, preview = certificatePreview(frame.Body, profile, items) end
local scroll = UI.Scroll(container or frame.Body)
page = container or scroll
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)
if #items == 0 then return UI.EmptyNotice(scroll, empty) end
for i, item in ipairs(items) do
if items == view.own then
if isstring(item) then personalRow(frame, view, canvas, colors, i, {name = item}, false, preview) end
else
personalRow(frame, view, canvas, colors, i, item, regiment)
end
end
end
local function tab(label, items, regiment, empty)
local button = MRPUI.LayoutButton(tabs)
button:SetText(items and (label .. " · " .. #items) or label)
button.paradoxVariant = "secondary"
button.DoClick = function() show(button, items, regiment, empty) end
buttons[#buttons + 1] = button
end
tab("Whitelists", profile.jobs, false, "Aucune whitelist pour cette affectation")
tab("Régiments", profile.regiments, true, "Aucun régiment pour cette faction")
tab("Brevets", view.own, false, "Aucun brevet enregistré")
if view.canSearch then tab("Hors ligne") end
tabs.PerformLayout = function(_, w, h)
local gap = S(8)
local width = math.floor((w - gap * (#buttons - 1)) / #buttons)
for i, button in ipairs(buttons) do
local x = (width + gap) * (i - 1)
UI.Place(button, x, 0, i == #buttons and w - x or width, h)
end
end
buttons[1]:DoClick()
end

local function personalWindow(view)
local S = UI.Scale
if IsValid(window) then window:Remove() end
current = view
local frame = UI.Window("MRBS · Habilitations", math.min(S(990), ScrW() - S(48)), math.min(S(650), ScrH() - S(48)), true)
window = frame
local think = frame.Think
frame.Think = function(self)
if not IsValid(LocalPlayer()) or LocalPlayer():GetCharID() ~= view.character then
if current == view then current = nil end
return self:Remove()
end
if think then think(self) end
end
frame.OnClose = function()
if current == view then
request(view, 0, 65535)
current = nil
end
end

local body = frame.Body
body:DockPadding(S(18), S(14), S(18), S(18))
if view.profile then personal(frame, view) end
end

local Ranks, CL = ParadoxMRP.Ranks, ParadoxMRP.Ranks._cl
local V, C, R = CL.View, UI.Theme.colors, UI.Renderer
local incoming

local function clearQueue(page)
timer.Remove(FLUSH_TIMER)

if page then
page.queue = {}
page.inflight = nil
end
end

local function flushQueue(page)
if session ~= page or not IsValid(page.parent) or not current or not page.selected
or page.selected.id ~= current.selected then
return clearQueue(page)
end

if page.inflight then
if RealTime() - page.inflight.sentAt < INFLIGHT_TIMEOUT then return end

page.inflight = nil
end

local pending = {}

for idx in pairs(page.queue or {}) do
pending[#pending + 1] = idx
end

if #pending == 0 then return end

local elapsed = RealTime() - lastSendAt

if elapsed < MIN_SEND_INTERVAL then
local wait = math.max(0.02, MIN_SEND_INTERVAL - elapsed)
timer.Create(FLUSH_TIMER, wait, 1, function()
flushQueue(page)
end)

return
end

table.sort(pending)
local count = math.min(#pending, MAX_BATCH_OPS)
local batch = {}

for i = 1, count do
local idx = pending[i]
batch[i] = idx
page.queue[idx] = nil
end

page.inflight = {revision = current.revision, targetID = current.selected, sentAt = RealTime()}

if count == 1 then
request(current, current.selected, batch[1])
else
requestBatch(current, current.selected, batch)
end
end

local function copyToClipboardWithFeedback(text, count, btn, defaultText)
if not isstring(text) or text == "" then
chat.AddText(C.danger, "[MRBS] Aucune adresse e-mail disponible pour la sélection.")

return
end

SetClipboardText(text)
local msg = count == 1 and "1 adresse e-mail copiée dans le presse-papiers."
or (count .. " adresses e-mail copiées dans le presse-papiers.")
chat.AddText(C.gold, "[MRBS] " .. msg)

if IsValid(btn) then
btn:SetText("COPIÉ !")
timer.Simple(1.5, function()
if IsValid(btn) then
btn:SetText(defaultText())
end
end)
end
end

local function collectUniqueEmails(members, selectedMap)
local emails, seen = {}, {}
local selectedCount = 0

for _, member in ipairs(members) do
if selectedMap[member.id] then
selectedCount = selectedCount + 1
local addr = isstring(member.email) and string.Trim(member.email) or ""

if addr ~= "" and not seen[addr] then
seen[addr] = true
emails[#emails + 1] = addr
end
end
end

return emails, selectedCount
end

local function roster(view, admin, command)
local members, byID = {}, {}

for _, item in ipairs(view.members) do
local member = {
id = item.id,
name = item.name:match("^(.*) · ") or item.name,
nick = item.nick or "",
matricule = item.matricule or "",
email = item.email or "",
faction = item.faction or "",
regiment = item.regiment,
roles = istable(item.roles) and item.roles or {},
dossier = true,
}
members[#members + 1] = member
byID[item.id] = member
end

local actor = LocalPlayer()
local _, actorGroup = Ranks.GetPlayerRank(actor)

for _, ply in player.Iterator() do
local char = ply:GetChar()

if char then
local id = ply:GetCharID()
local rank, group = Ranks.GetPlayerRank(ply)
local canNominate = admin or (command and actor ~= ply
and (group == actorGroup or Ranks.GetPromotionLimit(actor, group) > 0))
local member = byID[id]

if not member and canNominate then
local fac = char:GetFaction()
local prefix = fac == "russie" and "RU" or "FR"
member = {
id = id,
name = char:GetName(),
nick = ply:Nick(),
matricule = string.format("%s-%05d", prefix, id),
email = "",
faction = fac,
regiment = char:GetRegimentID(),
roles = {},
}
members[#members + 1] = member
byID[id] = member
end

if member then
member.player, member.command = ply, canNominate
member.rank, member.group = rank, group

if member.nick == "" then member.nick = ply:Nick() end
if member.faction == "" then member.faction = char:GetFaction() end
end
end
end

table.sort(members, function(a, b)
if a.name == b.name then return a.id < b.id end

return a.name < b.name
end)

return members, byID
end

local function memberMatches(member, rank, caption, query, upper)
if query == "" then return true end

local rolesText = istable(member.roles) and #member.roles > 0 and table.concat(member.roles, " ") or ""
local haystack = member.name .. " " .. (member.nick or "") .. " " .. (member.matricule or "")
.. " " .. (member.email or "") .. " " .. caption .. " " .. (rank and rank.name or "") .. " " .. rolesText

return upper(haystack):find(query, 1, true) ~= nil
end

local function buildMemberTooltip(member, caption)
local lines = {member.name .. " · " .. caption}

if isstring(member.matricule) and member.matricule ~= "" then
lines[#lines + 1] = "Matricule : " .. member.matricule
end

if isstring(member.email) and member.email ~= "" then
lines[#lines + 1] = "E-mail : " .. member.email
end

if istable(member.roles) and #member.roles > 0 then
lines[#lines + 1] = "Rôles : " .. table.concat(member.roles, ", ")
end

return table.concat(lines, "\n")
end

local function render(page, view)
local parent, u = page.parent, page.u
clearQueue(page)
page.syncWidgets = nil
local members, byID = roster(view, page.admin, page.command)
parent:Clear()
current = view
if view.selected and not page.localFocus then page.focus = view.selected end
local selected = byID[page.focus]
if not selected or (selected.dossier and view.selected ~= selected.id) then
selected, page.focus, page.localFocus = nil, nil, nil
end
page.selected = selected
if page.subject ~= page.focus then
page.subject, page.settings = page.focus, {}
end
local function selectMember(member)
if current ~= view or not IsValid(parent) then return end

clearQueue(page)

if member and not member.dossier then
page.focus, page.localFocus = member.id, true
render(page, view)
return
end
page.localFocus = nil
if not member then page.focus = nil end
request(view, member and member.id or 0, 0)
end
page.emailSelected = page.emailSelected or {}

for cid in pairs(page.emailSelected) do
if not byID[cid] then page.emailSelected[cid] = nil end
end

V.Label(parent, "MEMBRES", "heading", 0, 0, 128, 48)
local count = V.Label(parent, "", "meta", 136, 0, 60, 48, C.muted, 4)
local me = V.Button(parent, "MON DOSSIER", 236, 0, 172, 48, "ghost", function() selectMember() end)
me:SetEnabled(selected ~= nil)
V.Panel(parent, 460, 0, 1, 824, C.line)

local visibleMembers = {}
local checkBoxes = {}
local toggleAllBtn
local copyEmailsBtn

local function copyButtonLabel()
local _, selCount = collectUniqueEmails(members, page.emailSelected)

return selCount > 0 and ("COPIER E-MAILS (" .. selCount .. ")") or "COPIER E-MAILS"
end

local function refreshEmailBar()
local _, selCount = collectUniqueEmails(members, page.emailSelected)
local allVisible = #visibleMembers > 0

for _, member in ipairs(visibleMembers) do
if not page.emailSelected[member.id] then
allVisible = false

break
end
end

if IsValid(toggleAllBtn) then
toggleAllBtn:SetText(allVisible and "VIDER" or "TOUT SÉL.")
toggleAllBtn:SetEnabled(#visibleMembers > 0)
end

if IsValid(copyEmailsBtn) then
copyEmailsBtn:SetText(copyButtonLabel())
copyEmailsBtn:SetEnabled(selCount > 0)
copyEmailsBtn.paradoxVariant = selCount > 0 and "primary" or "secondary"
end
end

toggleAllBtn = V.Button(parent, "TOUT SÉL.", 0, 184, 128, 40, "secondary", function()
local allVisible = #visibleMembers > 0

for _, member in ipairs(visibleMembers) do
if not page.emailSelected[member.id] then
allVisible = false

break
end
end

for _, member in ipairs(visibleMembers) do
local nextState = not allVisible
page.emailSelected[member.id] = nextState or nil
local box = checkBoxes[member.id]

if IsValid(box) then box:SetChecked(nextState) end
end

refreshEmailBar()
end)

copyEmailsBtn = V.Button(parent, "COPIER E-MAILS", 136, 184, 272, 40, "secondary", function()
local emails = collectUniqueEmails(members, page.emailSelected)
copyToClipboardWithFeedback(table.concat(emails, ", "), #emails, copyEmailsBtn, copyButtonLabel)
end)

local scroll = ParadoxMRP.F4._cl.scroll(parent, 0, u(234), u(408), u(590))
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)
local options, seen = {{label = "Tous les régiments", value = "*"}}, {}

for _, member in ipairs(members) do
local id = member.regiment

if id and not seen[id] then
seen[id] = true
local unit = ParadoxMRP.JobRegiments[id]
options[#options + 1] = {label = unit and unit.short or id, value = id}
end
end

if not seen[page.filter] then page.filter = "*" end

local function buildMemberCard(member, rank, caption)
local button = MRPUI.LayoutButton(canvas)
button:Dock(TOP)
button:DockMargin(0, 0, 0, u(4))
button:SetTall(u(82))
button:SetText("")
button:SetTooltip(buildMemberTooltip(member, caption))
local name = MRPUI.FitText(member.name, MRPUI.Font("action"), u(220))
local hasRole = istable(member.roles) and #member.roles > 0
local metaText = member.matricule or ""

if hasRole then
metaText = (metaText ~= "" and (metaText .. " · ") or "") .. member.roles[1]
elseif isstring(member.email) and member.email ~= "" then
metaText = (metaText ~= "" and (metaText .. " · ") or "") .. member.email
end

local fittedMeta = MRPUI.FitText(metaText, MRPUI.Font("meta"), u(246))
local metaColor = hasRole and C.gold or C.muted
local box = V.Check(button, 10, 29, 24, page.emailSelected[member.id] == true, function(checked)
page.emailSelected[member.id] = checked or nil
refreshEmailBar()
end, true)
box:SetTooltip("Sélectionner pour copier les e-mails")
checkBoxes[member.id] = box
button.Paint = function(self, w, h)
local active = selected == member
R.Rect(0, 0, w, h, 0, self:IsHovered() and C.hover or C.rowSurface)

if active then
R.Gradient(0, 0, w, h, 0, C.selected, C.transparent, false)
R.Outline(0, 0, w, h, 0, C.gold, 1)
end

V.Crest(member.regiment, u(42), u(19), u(42))
MRPUI.DrawText(name, "action", u(94), u(22), C.text, 0, 1)
MRPUI.DrawText(caption, "meta", u(94), u(44), C.muted, 0, 1)

if fittedMeta ~= "" then
MRPUI.DrawText(fittedMeta, "meta", u(94), u(65), metaColor, 0, 1)
end

if rank then Ranks.DrawInsignia(member.group, rank.id, member.regiment, w - u(52), u(21), u(38)) end

return true
end
button.DoClick = function()
if member ~= selected then selectMember(member) end
end
end

local function populate()
canvas:Clear()
visibleMembers = {}
checkBoxes = {}
local upper = ParadoxMRP.F4._cl.upper
local q, n = upper(string.Trim(page.query or "")), 0

for _, member in ipairs(members) do
local rank = member.rank
local unit = ParadoxMRP.JobRegiments[member.regiment]
local caption = (rank and rank.short .. "   /   " or "") .. (unit and unit.short or "")

if (page.filter == "*" or page.filter == member.regiment)
and memberMatches(member, rank, caption, q, upper) then
n = n + 1
visibleMembers[n] = member
buildMemberCard(member, rank, caption)
end
end

count:SetText(string.format("%02d", n))
refreshEmailBar()

if n == 0 then UI.EmptyNotice(scroll, "Aucun membre") end
end

local syncingSearch = false
local search = V.Search(parent, 0, 58, 408, 52, "Nom, matricule, e-mail, grade", function(value)
if syncingSearch then return end

page.query = value
populate()
end)

if page.query and page.query ~= "" then
syncingSearch = true
search:SetValue(page.query)
syncingSearch = false
end
V.Select(parent, 0, 122, 408, 52, options, page.filter, function(value)
page.filter = value
populate()
end)
populate()
local content = V.Panel(parent, 512, 0, 1264, 824)
if not selected then
if not view.profile then return end
V.Label(content, "MON DOSSIER", "headline", 0, 0, 1040, 92)
content.Body = V.Panel(content, 0, 104, 1264, 720, C.window)
content.Close = function()
if IsValid(CL.overlay) then CL.overlay:Remove() end
end
personal(content, view)
return
end
local function submitImmediate(entry)
if current ~= view or not IsValid(content) or selected.id ~= view.selected then return end

if entry.power == "manager" and entry.remove then
return V.Confirm("RETIRER LE MANDAT ?", selected.name, "Les délégations associées seront retirées.", function()
if IsValid(content) then
clearQueue(page)
request(view, selected.id, entry.index)
end
end)
end

clearQueue(page)
request(view, selected.id, entry.index)
end

local function queueToggle(entry)
if current ~= view or not IsValid(content) or selected.id ~= view.selected then return end
if not istable(entry) or not isnumber(entry.index) or entry.index <= 0 then return end

entry.remove = not entry.remove

if page.queue[entry.index] then
page.queue[entry.index] = nil
else
page.queue[entry.index] = true
end

if page.syncWidgets then
page.syncWidgets(entry.index)
end

if next(page.queue) then
timer.Create(FLUSH_TIMER, FLUSH_DELAY, 1, function()
flushQueue(page)
end)
else
timer.Remove(FLUSH_TIMER)
end
end

local function queueBatch(entries)
if current ~= view or not IsValid(content) or selected.id ~= view.selected then return end
if not istable(entries) or #entries == 0 then return end

local seenIndices = {}
local changed = false

for _, entry in ipairs(entries) do
local idx = istable(entry) and entry.index or nil

if isnumber(idx) and idx > 0 and not seenIndices[idx] then
seenIndices[idx] = true
entry.remove = not entry.remove

if page.queue[idx] then
page.queue[idx] = nil
else
page.queue[idx] = true
end

changed = true
end
end

if not changed then return end

if page.syncWidgets then
page.syncWidgets()
end

timer.Remove(FLUSH_TIMER)

if next(page.queue) then
flushQueue(page)
end
end

local helpers = {
submitImmediate = submitImmediate,
queueToggle = queueToggle,
queueBatch = queueBatch,
bindWidgets = function(fn) page.syncWidgets = fn end,
}


local dossier = selected.dossier and view or {character = view.character, rows = {}}
CL.RenderDossier(content, u, selected, dossier, page.settings, submitImmediate, selectMember, page.admin, queueBatch, helpers)
end

function CL.RefreshMembers()
local page = session
if not page or not IsValid(page.parent) or not current then return end
local item = page.selected
if not item or not item.player then return end
if not IsValid(item.player) or item.player:GetCharID() ~= item.id then
return request(current, 0, 0)
end
local rank, group = Ranks.GetPlayerRank(item.player)
if item.rank ~= rank or item.group ~= group then return render(page, current) end
if CL.refreshMemberProgress then CL.refreshMemberProgress() end
end

function CL.BuildMembers(parent, u, admin, command)
local page = {parent = parent, u = u, admin = admin, command = command, settings = {}}
session = page
parent.OnRemove = function()
if session ~= page then return end

clearQueue(page)

if current then request(current, 0, 65535) end

session, current = nil, nil
end
if incoming then
local view = incoming
incoming = nil
render(page, view)
return
end
local function refresh()
open(nil, page)
end
V.Label(parent, "DOSSIER PERSONNEL", "heading", 0, 0, 880, 68)
V.Button(parent, "ACTUALISER", 0, 88, 232, 52, "secondary", refresh)
refresh()
end

function CL.ShowTraining(view)
if IsValid(window) then window:Remove() end
window = nil
if session and IsValid(session.parent) then
if view.open then session.localFocus, session.focus = nil, nil end
render(session, view)
elseif view.open then
if not view.selected and #view.members == 0 then
return personalWindow(view)
end
incoming = view
Ranks.OpenMenu("members")
incoming = nil
end
end

net.Receive(channel, function()
local id, revision = net.ReadUInt(32), net.ReadUInt(32)
local size = net.ReadUInt(16)
if size > 60000 or not IsValid(LocalPlayer()) or LocalPlayer():GetCharID() ~= id then return end
if size == 0 then
if current and current.character == id and current.revision == revision then
clearQueue(session)
current = nil
if IsValid(window) then window:Remove() end
window = nil
if session and IsValid(session.parent) then
session.parent:Clear()
V.Label(session.parent, "Dossier indisponible", "heading", 0, 0, 620, 60, C.muted)
V.Button(session.parent, "ACTUALISER", 0, 84, 232, 52, "secondary", function() open(nil, session) end)
end
end
return
end
local raw = util.Decompress(net.ReadData(size))
local view = raw and util.JSONToTable(raw)
if not istable(view) or (not view.open and not IsValid(window) and not session) then return end
if IsValid(window) and not view.open and not view.selected and #view.members == 0 then
view.character, view.revision = id, revision
return personalWindow(view)
end
if view.open and opening then
local page = opening
opening = nil
if (page ~= session or not IsValid(page.parent)) and RealTime() - page.opened < 2 then return end
end
view.character, view.revision = id, revision
CL.ShowTraining(view)
end)

local function whitelistRowLabel(rowEntry)
if rowEntry.area == "regiment" then
local reg = rowEntry.subject and ParadoxMRP.JobRegiments[rowEntry.subject]

return "Régiment · " .. (reg and reg.name or rowEntry.title)
end

if rowEntry.area == "job" then
local reg = rowEntry.regiment and ParadoxMRP.JobRegiments[rowEntry.regiment]
local suffix = reg and (" · " .. (reg.short or reg.name)) or ""

return rowEntry.title .. suffix
end
end

local function mergeDetailsList(existingList, knownStates)
local out, seen = {}, {}

for _, label in ipairs(existingList or {}) do
if knownStates[label] == nil and not seen[label] then
seen[label] = true
out[#out + 1] = label
end
end

for label, active in pairs(knownStates) do
if active and not seen[label] then
seen[label] = true
out[#out + 1] = label
end
end

table.sort(out)

return out
end

local function syncMemberDetailsFromRows(view)
if not istable(view) or not istable(view.memberDetails) or not istable(view.rows) then return end

local knownWh, knownCert = {}, {}

for _, rowEntry in ipairs(view.rows) do
if rowEntry.power == "wh" then
local lbl = whitelistRowLabel(rowEntry)

if lbl then knownWh[lbl] = rowEntry.remove == true end
elseif rowEntry.power == "earned" and isstring(rowEntry.title) then
knownCert[rowEntry.title] = rowEntry.remove == true
end
end

view.memberDetails.whitelists = mergeDetailsList(view.memberDetails.whitelists, knownWh)
view.memberDetails.certificates = mergeDetailsList(view.memberDetails.certificates, knownCert)
end

net.Receive(deltaChannel, function()
local actorID = net.ReadUInt(32)
local revision = net.ReadUInt(32)
local targetID = net.ReadUInt(32)
local count = net.ReadUInt(16)

if count == 0 or count > MAX_BATCH_OPS then return end

local ply = LocalPlayer()

if not IsValid(ply) or ply:GetCharID() ~= actorID then return end
if not current or current.character ~= actorID or current.revision ~= revision
or current.selected ~= targetID then return end

local page = session

if not page or not IsValid(page.parent) then return end

page.inflight = nil

for _ = 1, count do
local idx = net.ReadUInt(16)
local removedState = net.ReadBool()
local rowEntry = current.rows[idx]

if rowEntry then
if page.queue and page.queue[idx] then
rowEntry.remove = not removedState
else
rowEntry.remove = removedState
end
end
end

syncMemberDetailsFromRows(current)

if page.syncWidgets then
page.syncWidgets()
end

if page.queue and next(page.queue) then
flushQueue(page)
end
end)

