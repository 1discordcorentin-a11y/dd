-- oink.industries
-- lua source: @militaryrp/gamemode/modules/tickets/cl_tickets_dispatch.lua
ParadoxMRP.Tickets = ParadoxMRP.Tickets or {}

local Tickets = ParadoxMRP.Tickets
local UI = Paradox.UI
local MRPUI = ParadoxMRP.UI
local R = UI.Renderer
local C = UI.Theme.colors

local ACT_STAFF_SYNC_REQ = Tickets.ACT_STAFF_SYNC_REQ or 5
local ACT_STAFF_CLAIM = Tickets.ACT_STAFF_CLAIM or 6
local ACT_STAFF_UNCLAIM = Tickets.ACT_STAFF_UNCLAIM or 7
local ACT_STAFF_CLOSE = Tickets.ACT_STAFF_CLOSE or 8
local ACT_STAFF_QUICK = Tickets.ACT_STAFF_QUICK or 9
local ACT_STAFF_LOGS_CTX = Tickets.ACT_STAFF_LOGS_CTX or 10

local STATUS_CLAIMED = Tickets.STATUS_CLAIMED or 2
local STATUS_RESOLVED = Tickets.STATUS_RESOLVED or 3
local STATUS_CANCELLED = Tickets.STATUS_CANCELLED or 4
local STATUS_DUPLICATE = Tickets.STATUS_DUPLICATE or 5

local QUICK_GOTO = 1
local QUICK_BRING = 2
local QUICK_SPECTATE = 3
local QUICK_RETURN = 4

local FILTER_ALL = 1
local FILTER_UNCLAIMED = 2
local FILTER_MINE = 3

local FILTERS = {
{id = FILTER_ALL, label = "Tous ouverts"},
{id = FILTER_UNCLAIMED, label = "Non pris"},
{id = FILTER_MINE, label = "Mes tickets"},
}

local QUICK_ACTIONS = {
{op = QUICK_GOTO, label = "Goto"},
{op = QUICK_BRING, label = "Bring"},
{op = QUICK_SPECTATE, label = "Spectate"},
{op = QUICK_RETURN, label = "Return"},
}

local CLOSE_ACTIONS = {
{status = STATUS_RESOLVED, label = "Résolu", primary = true},
{status = STATUS_CANCELLED, label = "Annulé", danger = true},
{status = STATUS_DUPLICATE, label = "Doublon"},
}

local CORNER_RADIUS = 2
local MAX_REASON_LEN = 160
local colModalDim = Color(8, 12, 16, 175)

local dispatchOverlay
local activeView = nil
local logsByTicket = {}
local logsPending = {}

local function sortTickets(a, b)
if a.priority ~= b.priority then return a.priority < b.priority end
if a.createdAt ~= b.createdAt then return a.createdAt < b.createdAt end

return a.id < b.id
end

local function filterTickets(source, mode)
local out = {}
local ply = LocalPlayer()
local mySid = IsValid(ply) and ply:SteamID64() or ""

for _, t in ipairs(source or {}) do
local keep = mode == FILTER_ALL
or (mode == FILTER_UNCLAIMED and t.status ~= STATUS_CLAIMED)
or (mode == FILTER_MINE and t.status == STATUS_CLAIMED and t.claimedBySid64 == mySid)

if keep then
out[#out + 1] = t
end
end

table.sort(out, sortTickets)

return out
end

local function requestLogsIfNeeded(ticketId, force)
if not isnumber(ticketId) or ticketId <= 0 then return end
if not force and (logsByTicket[ticketId] or logsPending[ticketId]) then return end

logsPending[ticketId] = true
Tickets.SendNet(ACT_STAFF_LOGS_CTX, function()
net.WriteUInt(ticketId, 32)
end)
end

local function makeActionBtn(parent, labelText, opts, onClick)
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn.mrpLabel = labelText
btn.mrpSelected = opts and opts.selected == true
btn.mrpPrimary = opts and opts.primary == true
btn.mrpDanger = opts and opts.danger == true
btn.mrpFont = opts and opts.font or Tickets.Font("metaStrong12", "DermaDefaultBold")

btn.Paint = function(self, w, h)
local hovered = self:IsEnabled() and self:IsHovered()
local bg = C.raised
local border = C.border
local ink = C.text

if not self:IsEnabled() then
bg = C.surface
ink = C.disabled
elseif self.mrpPrimary then
bg = hovered and C.goldHover or C.gold
border = C.gold
ink = C.onGold
elseif self.mrpSelected then
bg = C.selected
border = C.gold
elseif self.mrpDanger then
bg = hovered and C.hover or C.raised
border = C.danger
ink = C.danger
elseif hovered then
bg = C.hover
border = C.line
end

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

local function formatLogDelta(createdAt, ticketCreatedAt)
local diff = math.floor((createdAt or 0) - (ticketCreatedAt or 0))
local prefix = diff >= 0 and "+" or "-"

return prefix .. Tickets.FormatDuration(math.abs(diff))
end

local function buildLogsSection(parent, ticket)
local S = UI.Scale

local hdr = vgui.Create("DPanel", parent)
hdr:Dock(TOP)
hdr:SetTall(S(28))
hdr:DockMargin(0, S(12), 0, S(6))
hdr.Paint = function(_, w, h)
draw.SimpleText("LOGS ±2 MIN", Tickets.Font("metaStrong12", "DermaDefaultBold"),
0, math.floor(h * 0.5), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
R.Rect(0, h - 1, w, 1, 0, C.line)
end

local reloadBtn = makeActionBtn(hdr, "Actualiser", {}, function()
logsByTicket[ticket.id] = nil
logsPending[ticket.id] = nil
requestLogsIfNeeded(ticket.id, true)

if activeView and activeView.refreshDetails then activeView.refreshDetails() end
end)
reloadBtn:Dock(RIGHT)
reloadBtn:SetWide(S(88))
reloadBtn:DockMargin(0, S(2), 0, S(4))

local box = vgui.Create("DPanel", parent)
box:Dock(FILL)
box:DockPadding(S(8), S(8), S(8), S(8))
box.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.input)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

local rows = logsByTicket[ticket.id]

if not rows then
local lbl = vgui.Create("DLabel", box)
lbl:Dock(TOP)
lbl:SetTall(S(26))
lbl:SetFont(Tickets.Font("meta12", "DermaDefault"))
lbl:SetTextColor(C.muted)
lbl:SetText(logsPending[ticket.id] and "Chargement des logs contextuels…" or "Aucun log chargé.")

return
end

if #rows == 0 then
local lbl = vgui.Create("DLabel", box)
lbl:Dock(TOP)
lbl:SetTall(S(26))
lbl:SetFont(Tickets.Font("meta12", "DermaDefault"))
lbl:SetTextColor(C.muted)
lbl:SetText("Aucun log dans la fenêtre ±2 min.")

return
end

local sc = makeScroll(box)
local canvas = sc:GetCanvas()

for _, entry in ipairs(rows) do
local delta = formatLogDelta(entry.createdAt, ticket.createdAt)
local domain = entry.domain ~= "" and string.upper(entry.domain) or "LOG"
local actors = entry.actorName or ""

if entry.targetName and entry.targetName ~= "" then
actors = actors .. " → " .. entry.targetName
end

local line = vgui.Create("DPanel", canvas)
line:Dock(TOP)
line:SetTall(S(42))
line:DockMargin(0, 0, 0, S(4))
line.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)

draw.SimpleText(delta, Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(8), S(12), C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(domain, Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(64), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(actors, Tickets.Font("meta12", "DermaDefault"),
w - S(8), S(12), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

local sumText = MRPUI and MRPUI.FitText
and MRPUI.FitText(entry.summary or "", Tickets.Font("meta12", "DermaDefault"), w - S(16))
or (entry.summary or "")
draw.SimpleText(sumText, Tickets.Font("meta12", "DermaDefault"),
S(8), S(30), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end
end

local function buildDetailDrawer(drawer, ticket, viewState)
local S = UI.Scale
drawer:Clear()

if not ticket then
local empty = vgui.Create("DLabel", drawer)
empty:Dock(FILL)
empty:SetContentAlignment(5)
empty:SetFont(Tickets.Font("body14", "DermaDefault"))
empty:SetTextColor(C.muted)
empty:SetText("Sélectionnez un ticket dans la file.")

return
end

requestLogsIfNeeded(ticket.id, false)

local ply = LocalPlayer()
local mySid = IsValid(ply) and ply:SteamID64() or ""
local isMine = ticket.status == STATUS_CLAIMED and ticket.claimedBySid64 == mySid
local prioCode = Tickets.PriorityCode(ticket.priority)
local prioCol = Tickets.PriorityColor(ticket.priority)
local slaSec = Tickets.PrioritySla(ticket.priority)
local catLabel = Tickets.CategoryLabel(ticket.categoryId)

local header = vgui.Create("DPanel", drawer)
header:Dock(TOP)
header:SetTall(S(78))
header:DockMargin(0, 0, 0, S(10))
header.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)

R.Rect(S(12), S(12), S(34), S(20), CORNER_RADIUS, C.input)
R.Outline(S(12), S(12), S(34), S(20), CORNER_RADIUS, prioCol, 1)
draw.SimpleText(prioCode, Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(29), S(22), prioCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

draw.SimpleText("#" .. ticket.id .. " · " .. (ticket.requesterName or "Inconnu"),
Tickets.Font("label14", "DermaDefaultBold"),
S(54), S(22), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local elapsed = math.max(0, Tickets.ServerNow() - (ticket.createdAt or 0))
local slaCol = Tickets.SlaColor(elapsed, slaSec)
local slaText = Tickets.FormatDuration(elapsed) .. " / " .. Tickets.FormatDuration(slaSec)
draw.SimpleText(slaText, Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(12), S(22), slaCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

draw.SimpleText(catLabel .. " · " .. (ticket.requesterSid64 or ""),
Tickets.Font("meta12", "DermaDefault"),
S(12), S(54), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local stText = ticket.status == STATUS_CLAIMED
and ("Pris par " .. (ticket.claimedByName ~= "" and ticket.claimedByName or "Staff"))
or "Non pris"
draw.SimpleText(stText, Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(12), S(54), ticket.status == STATUS_CLAIMED and C.gold or C.warning,
TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local descBox = vgui.Create("DPanel", drawer)
descBox:Dock(TOP)
descBox:SetTall(S(88))
descBox:DockMargin(0, 0, 0, S(10))
descBox:DockPadding(S(12), S(10), S(12), S(10))
descBox.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.input)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

local descLbl = vgui.Create("DLabel", descBox)
descLbl:Dock(FILL)
descLbl:SetFont(Tickets.Font("body14", "DermaDefault"))
descLbl:SetTextColor(C.text)
descLbl:SetWrap(true)
descLbl:SetContentAlignment(7)
descLbl:SetText(ticket.description or "")

local actRow = vgui.Create("DPanel", drawer)
actRow:Dock(TOP)
actRow:SetTall(S(34))
actRow:DockMargin(0, 0, 0, S(8))
actRow.Paint = function() end

local claimLabel = isMine and "Libérer" or (ticket.status == STATUS_CLAIMED and "Reprendre" or "Prendre")
local claimBtn = makeActionBtn(actRow, claimLabel, {primary = not isMine}, function()
Tickets.SendNet(isMine and ACT_STAFF_UNCLAIM or ACT_STAFF_CLAIM, function()
net.WriteUInt(ticket.id, 32)
end)
end)
claimBtn:Dock(LEFT)
claimBtn:SetWide(S(94))
claimBtn:DockMargin(0, 0, S(6), 0)

for _, qa in ipairs(QUICK_ACTIONS) do
local qBtn = makeActionBtn(actRow, qa.label, {}, function()
Tickets.SendNet(ACT_STAFF_QUICK, function()
net.WriteUInt(ticket.id, 32)
net.WriteUInt(qa.op, 3)
end)
end)
qBtn:Dock(LEFT)
qBtn:SetWide(S(74))
qBtn:DockMargin(0, 0, S(6), 0)
end

local recBtn = makeActionBtn(actRow, "Recommander (+RP)", {selected = true}, function()
local karma = ParadoxMRP.Karma

if karma and isfunction(karma.OpenRecommendModal) then
karma.OpenRecommendModal(ticket.requesterSid64, ticket.requesterName)
else
Tickets.Notify(false, "Module Karma indisponible.")
end
end)
recBtn:Dock(FILL)

local closeRow = vgui.Create("DPanel", drawer)
closeRow:Dock(TOP)
closeRow:SetTall(S(34))
closeRow.Paint = function() end

local reasonFrame = vgui.Create("EditablePanel", closeRow)
reasonFrame:Dock(FILL)
reasonFrame:DockPadding(S(8), S(4), S(8), S(4))
reasonFrame:DockMargin(0, 0, S(8), 0)

local reasonEntry = vgui.Create("DTextEntry", reasonFrame)
reasonEntry:Dock(FILL)
reasonEntry:SetFont(Tickets.Font("meta12", "DermaDefault"))
reasonEntry:SetTextColor(C.text)
reasonEntry:SetCursorColor(C.gold)
reasonEntry:SetHighlightColor(C.selected)
reasonEntry:SetPaintBackground(false)
reasonEntry:SetPlaceholderText("Motif de clôture (optionnel)…")
reasonEntry:SetPlaceholderColor(C.muted)
reasonEntry:SetText(viewState.reasonDraft or "")
reasonEntry:SetUpdateOnType(true)
reasonEntry.OnValueChange = function(_, val)
viewState.reasonDraft = string.sub(val or "", 1, MAX_REASON_LEN)
end

reasonFrame.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.input)
R.Outline(0, 0, w, h, 0, reasonEntry:HasFocus() and C.gold or C.border, 1)
end

for i = #CLOSE_ACTIONS, 1, -1 do
local ca = CLOSE_ACTIONS[i]
local cBtn = makeActionBtn(closeRow, ca.label, {
primary = ca.primary,
danger = ca.danger,
}, function()
local reason = string.Trim(string.sub(reasonEntry:GetValue() or "", 1, MAX_REASON_LEN))

if Tickets.SendNet(ACT_STAFF_CLOSE, function()
net.WriteUInt(ticket.id, 32)
net.WriteUInt(ca.status, 4)
net.WriteString(reason)
end) then
viewState.reasonDraft = ""
end
end)
cBtn:Dock(RIGHT)
cBtn:SetWide(S(78))
cBtn:DockMargin(S(6), 0, 0, 0)
end

buildLogsSection(drawer, ticket)
end

local function buildTicketRow(canvas, ticket, selectedId, onSelect)
local S = UI.Scale
local prioCode = Tickets.PriorityCode(ticket.priority)
local prioCol = Tickets.PriorityColor(ticket.priority)
local slaSec = Tickets.PrioritySla(ticket.priority)
local catName = Tickets.CategoryLabel(ticket.categoryId)
local isClaimed = ticket.status == STATUS_CLAIMED
local statusTxt = isClaimed
and ("Pris · " .. (ticket.claimedByName ~= "" and ticket.claimedByName or "Staff"))
or "En attente"

local btn = vgui.Create("DButton", canvas)
btn:SetText("")
btn:Dock(TOP)
btn:SetTall(S(66))
btn:DockMargin(0, 0, 0, S(6))

btn.Paint = function(self, w, h)
local sel = ticket.id == selectedId
local hot = self:IsHovered()
local bg = sel and C.selected or (hot and C.hover or C.raised)
local border = sel and C.gold or (hot and C.line or C.border)

R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, border, 1)

R.Rect(S(10), S(10), S(32), S(18), CORNER_RADIUS, C.input)
R.Outline(S(10), S(10), S(32), S(18), CORNER_RADIUS, prioCol, 1)
draw.SimpleText(prioCode, Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(26), S(19), prioCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local title = "#" .. ticket.id .. " · " .. (ticket.requesterName or "Inconnu")
local fitTitle = MRPUI and MRPUI.FitText
and MRPUI.FitText(title, Tickets.Font("label14", "DermaDefaultBold"), w - S(124))
or title
draw.SimpleText(fitTitle, Tickets.Font("label14", "DermaDefaultBold"),
S(50), S(19), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local elapsed = math.max(0, Tickets.ServerNow() - (ticket.createdAt or 0))
local slaCol = Tickets.SlaColor(elapsed, slaSec)
draw.SimpleText(Tickets.FormatDuration(elapsed), Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(10), S(19), slaCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

draw.SimpleText(catName, Tickets.Font("meta12", "DermaDefault"),
S(10), S(46), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(statusTxt, Tickets.Font("meta12", "DermaDefault"),
w - S(10), S(46), isClaimed and C.gold or C.warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

btn.DoClick = function()
onSelect(ticket.id)
end
end

local function buildDispatchView(parent)
local S = UI.Scale

local viewState = {
filter = FILTER_ALL,
selectedId = 0,
reasonDraft = "",
}

local root = vgui.Create("EditablePanel", parent)
root:Dock(FILL)
root:DockPadding(S(14), S(12), S(14), S(12))
root.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.canvas)
end

local left = vgui.Create("EditablePanel", root)
left:Dock(LEFT)
left:SetWide(S(380))
left:DockMargin(0, 0, S(14), 0)
left.Paint = function() end

local right = vgui.Create("EditablePanel", root)
right:Dock(FILL)
right.Paint = function() end

local filterBar = vgui.Create("DPanel", left)
filterBar:Dock(TOP)
filterBar:SetTall(S(34))
filterBar:DockMargin(0, 0, 0, S(10))
filterBar.Paint = function() end

local filterButtons = {}
local refreshQueue, refreshDetails

local function findSelected(filtered)
for _, t in ipairs(filtered) do
if t.id == viewState.selectedId then return t end
end

if filtered[1] then
viewState.selectedId = filtered[1].id

return filtered[1]
end

viewState.selectedId = 0

return nil
end

for i, f in ipairs(FILTERS) do
local btn = makeActionBtn(filterBar, f.label, {selected = f.id == viewState.filter}, function()
if viewState.filter == f.id then return end

viewState.filter = f.id

for _, other in ipairs(filterButtons) do
other.mrpSelected = other.mrpFilterId == viewState.filter
end

refreshQueue()
end)
btn.mrpFilterId = f.id
btn:Dock(LEFT)
btn:SetWide(S(104))
btn:DockMargin(i > 1 and S(4) or 0, 0, 0, 0)
filterButtons[#filterButtons + 1] = btn
end

local syncBtn = makeActionBtn(filterBar, "↻", {}, function()
Tickets.SendNet(ACT_STAFF_SYNC_REQ)
end)
syncBtn:Dock(RIGHT)
syncBtn:SetWide(S(34))
syncBtn:SetTooltip("Actualiser la file")

local listScroll = makeScroll(left)

refreshDetails = function()
if not IsValid(right) then return end

local filtered = filterTickets(Tickets.ActiveList, viewState.filter)
local selected = findSelected(filtered)
buildDetailDrawer(right, selected, viewState)
end

refreshQueue = function()
if not IsValid(listScroll) then return end

listScroll:Clear()
local canvas = listScroll:GetCanvas()
local filtered = filterTickets(Tickets.ActiveList, viewState.filter)
local selected = findSelected(filtered)

if #filtered == 0 then
local empty = vgui.Create("DLabel", canvas)
empty:Dock(TOP)
empty:SetTall(S(48))
empty:SetContentAlignment(5)
empty:SetFont(Tickets.Font("body14", "DermaDefault"))
empty:SetTextColor(C.muted)
empty:SetText("Aucun ticket dans cette file.")
else
for _, ticket in ipairs(filtered) do
buildTicketRow(canvas, ticket, viewState.selectedId, function(id)
if viewState.selectedId == id then return end

viewState.selectedId = id
viewState.reasonDraft = ""
refreshQueue()
end)
end
end

buildDetailDrawer(right, selected, viewState)
end

local viewHandle = {
root = root,
refreshQueue = refreshQueue,
refreshDetails = refreshDetails,
getSelectedId = function() return viewState.selectedId end,
}
activeView = viewHandle

root.OnRemove = function()
if activeView == viewHandle then activeView = nil end
end

Tickets.SendNet(ACT_STAFF_SYNC_REQ)
refreshQueue()
end

function Tickets.IsDispatchOpen()
return IsValid(dispatchOverlay)
end

function Tickets.OpenDispatch(forceOpen)
if not Tickets.HasStaffAccess() then
Tickets.Notify(false, "Accès réservé au staff.")

return
end

if IsValid(dispatchOverlay) then
if forceOpen == true then
dispatchOverlay:MakePopup()
dispatchOverlay:MoveToFront()

return
end

MRPUI.CloseOverlay(dispatchOverlay)

return
end

local S = UI.Scale
dispatchOverlay = MRPUI.CreateOverlay("ParadoxMRPTicketDispatch", function(w, h)
R.Rect(0, 0, w, h, 0, colModalDim)
end, true)
dispatchOverlay:MakePopup()
dispatchOverlay:MoveToFront()

local function closeFn()
if IsValid(dispatchOverlay) then MRPUI.CloseOverlay(dispatchOverlay) end
end

Tickets.BindEscape(dispatchOverlay, closeFn)

local w = math.min(S(1180), ScrW() - S(48))
local h = math.min(S(740), ScrH() - S(48))
local box = vgui.Create("EditablePanel", dispatchOverlay)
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
draw.SimpleText("DISPATCH TICKETS STAFF", Tickets.Font("heading", "DermaLarge"),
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

buildDispatchView(body)
end

Tickets._onStaffSync = function()
if activeView and IsValid(activeView.root) then
activeView.refreshQueue()
end
end

Tickets._onLogsCtx = function(ticketId, rows)
logsByTicket[ticketId] = rows or {}
logsPending[ticketId] = nil

if activeView and IsValid(activeView.root) and activeView.getSelectedId() == ticketId then
activeView.refreshDetails()
end
end

if Paragon and Paragon.RegisterPage then
Paragon.RegisterPage("tickets", {
label = "Tickets",
icon = "list",
section = "moderation",
order = 15,
badge = function() return #(Tickets.ActiveList or {}) end,
visible = function() return Tickets.HasStaffAccess() end,
isOpen = function() return ParadoxMRP.Tickets.IsDispatchOpen() end,
onClick = function()
ParadoxMRP.Tickets.OpenDispatch(true)
end,
})
end

concommand.Add("paradoxmrp_tickets", function()
Tickets.OpenDispatch()
end)

