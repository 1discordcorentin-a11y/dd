-- oink.industries
-- lua source: @militaryrp/gamemode/modules/tickets/cl_tickets_player.lua
ParadoxMRP.Tickets = ParadoxMRP.Tickets or {}

local Tickets = ParadoxMRP.Tickets
local UI = Paradox.UI
local MRPUI = ParadoxMRP.UI
local R = UI.Renderer
local C = UI.Theme.colors

local NET_TICKET = Tickets.NET_TICKET or "ParadoxMRP:TicketNet"

local ACT_CREATE = Tickets.ACT_CREATE or 1
local ACT_FAQ_HELPED = Tickets.ACT_FAQ_HELPED or 2
local ACT_CANCEL_OWN = Tickets.ACT_CANCEL_OWN or 3
local ACT_SUBMIT_RATING = Tickets.ACT_SUBMIT_RATING or 4

local NET_OWN_STATE = Tickets.NET_OWN_STATE or 1
local NET_STAFF_SYNC = Tickets.NET_STAFF_SYNC or 2
local NET_PROMPT_RATING = Tickets.NET_PROMPT_RATING or 3
local NET_RATING_ACK = Tickets.NET_RATING_ACK or 4
local NET_STAFF_LOGS_CTX = Tickets.NET_STAFF_LOGS_CTX or 5
local NET_FEEDBACK = Tickets.NET_FEEDBACK or 6

local STATUS_CLAIMED = Tickets.STATUS_CLAIMED or 2

local OPINION_USEFUL = Tickets.OPINION_USEFUL or 1
local OPINION_NEUTRAL = Tickets.OPINION_NEUTRAL or 2
local OPINION_UNSATISFIED = Tickets.OPINION_UNSATISFIED or 3

local TAG_NONE = Tickets.TAG_NONE or 0
local TAG_SPEED = Tickets.TAG_SPEED or 1
local TAG_CLARITY = Tickets.TAG_CLARITY or 2
local TAG_LISTEN = Tickets.TAG_LISTEN or 3

local MIN_DESC_LEN = 10
local MAX_DESC_LEN = 400
local SEND_COOLDOWN = 0.25
local ESC_SUPPRESS_GRACE = 0.15
local CORNER_RADIUS = 2

local FALLBACK_CATEGORIES = {
{
id = 1,
label = "Conflit RP / Règlement",
priority = 1,
faq = {
{q = "Règle du FreeKill / NLR", a = "Rassemblez le nom du joueur, le lieu et l'heure avant d'appeler un staff."},
{q = "Scène RP en cours", a = "Terminez l'action si possible puis ouvrez un ticket avec le contexte précis."},
},
},
{
id = 2,
label = "Bug / Bloqué",
priority = 2,
faq = {
{
q = "Personnage bloqué",
a = "Essayez de vous accroupir, sauter ou quitter un véhicule avant de contacter le staff.",
},
{q = "Interface figée", a = "Appuyez sur Échap deux fois ou vérifiez qu'aucune fenêtre n'est ouverte."},
},
},
{
id = 3,
label = "Achat / Inventaire",
priority = 2,
faq = {
{q = "Armurerie & équipement", a = "Validez votre dotation via le bouton dédié avant de quitter l'armurerie."},
{q = "Objet manquant", a = "Précisez l'objet exact, l'heure de l'achat et votre personnage concerné."},
},
},
{
id = 4,
label = "Question / Aide",
priority = 3,
faq = {
{q = "Raccourcis utiles", a = "Utilisez F4 pour les métiers/carte et F2 pour les actions d'identité."},
{q = "Progression & grades", a = "Consultez l'onglet Progression du menu F4 pour vos objectifs et grades."},
},
},
{
id = 5,
label = "Autre demande",
priority = 3,
faq = {
{q = "Demande générale", a = "Décrivez clairement votre besoin afin d'accélérer la prise en charge."},
},
},
}

local FALLBACK_PRIORITIES = {
[1] = {id = 1, code = "P1", label = "Critique", slaSec = 120},
[2] = {id = 2, code = "P2", label = "Haute", slaSec = 300},
[3] = {id = 3, code = "P3", label = "Normale", slaSec = 600},
}

local OPINIONS = {
{id = OPINION_USEFUL, label = "Utile"},
{id = OPINION_NEUTRAL, label = "Neutre"},
{id = OPINION_UNSATISFIED, label = "Insatisfait"},
}

local RATING_TAGS = {
{id = TAG_SPEED, label = "Rapidité"},
{id = TAG_CLARITY, label = "Clarté"},
{id = TAG_LISTEN, label = "Écoute"},
}

local colModalDim = Color(8, 12, 16, 175)

Tickets.OwnTicket = Tickets.OwnTicket or nil
Tickets.ActiveList = Tickets.ActiveList or {}
Tickets.ServerTimeOffset = Tickets.ServerTimeOffset or 0

local sendTimestamps = {}
local playerOverlay
local ratingOverlay
local ratingState = {ticketId = 0, submitting = false, setSubmitting = nil}
local escSuppressUntil = 0

hook.Add("OnPauseMenuShow", "ParadoxMRP:TicketsPauseGuard", function()
if RealTime() < escSuppressUntil then return false end
end)

function Tickets.ServerNow()
return math.floor(CurTime() + (Tickets.ServerTimeOffset or 0))
end

function Tickets.FormatDuration(seconds)
local secs = math.max(0, math.floor(tonumber(seconds) or 0))

if secs >= 3600 then
local h = math.floor(secs / 3600)
local m = math.floor((secs % 3600) / 60)

return string.format("%dh %02dm", h, m)
end

local m = math.floor(secs / 60)
local s = secs % 60

if m > 0 then
return string.format("%dm %02ds", m, s)
end

return string.format("0:%02d", s)
end

function Tickets.GetCategories()
if istable(Tickets.Categories) and #Tickets.Categories > 0 then
return Tickets.Categories
end

return FALLBACK_CATEGORIES
end

function Tickets.GetCategorySafe(catId)
local cat = isfunction(Tickets.GetCategory) and Tickets.GetCategory(catId) or nil

if istable(cat) then return cat end

local cats = Tickets.GetCategories()

for _, entry in ipairs(cats) do
if entry.id == catId then return entry end
end

return cats[catId] or cats[1]
end

function Tickets.CategoryLabel(catId)
local cat = Tickets.GetCategorySafe(catId)

return cat and (cat.name or cat.label) or "Assistance"
end

function Tickets.GetPrioritySafe(prioId)
local prio = isfunction(Tickets.GetPriority) and Tickets.GetPriority(prioId) or nil

if istable(prio) then return prio end

local list = istable(Tickets.Priorities) and Tickets.Priorities or FALLBACK_PRIORITIES

return list[prioId] or FALLBACK_PRIORITIES[prioId] or FALLBACK_PRIORITIES[3]
end

function Tickets.PriorityCode(prioId)
local prio = Tickets.GetPrioritySafe(prioId)

return prio.label or prio.code or prio.short or ("P" .. (prioId or 3))
end

function Tickets.PrioritySla(prioId)
local prio = Tickets.GetPrioritySafe(prioId)

return prio.sla or prio.slaSec or 300
end

function Tickets.PriorityColor(prioId)
if prioId == 1 then return C.danger end
if prioId == 2 then return C.warning end

return C.gold
end

function Tickets.SlaColor(elapsedSec, slaSec)
local limit = math.max(1, slaSec or 300)

if elapsedSec >= limit then return C.danger end
if elapsedSec >= limit * 0.7 then return C.warning end

return C.success
end

function Tickets.HasStaffAccess()
local access = ParadoxMRP.Access

if not access or not access.HasPrivilege then return false end

return access.HasPrivilege(LocalPlayer(), "paradoxmrp.tickets_staff") == true
end

function Tickets.Font(role, fallback)
if UI and UI.GetFont then
local name = UI.GetFont(role)

if isstring(name) and name ~= "" then return name end
end

return fallback or "DermaDefault"
end

function Tickets.Notify(ok, msg)
if not isstring(msg) or msg == "" then return end

if MRPUI and MRPUI.Toast then
MRPUI.Toast(ok and "success" or "warning", "Tickets", msg, 4)

return
end

notification.AddLegacy(msg, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 4)
end

function Tickets.SendNet(action, writer)
local now = SysTime()
local last = sendTimestamps[action] or 0

if now - last < SEND_COOLDOWN then return false end

sendTimestamps[action] = now
net.Start(NET_TICKET)
net.WriteUInt(action, 4)

if isfunction(writer) then
writer()
end

net.SendToServer()

return true
end

function Tickets.BindEscape(overlay, closeFn)
local hookName = "ParadoxMRP:TicketEsc_" .. tostring(overlay)
local escWasDown = input.IsKeyDown(KEY_ESCAPE)
local uiWasOpen = gui.IsGameUIVisible()
local closed = false

local function closeNow()
if closed then return end

closed = true
escWasDown = true
uiWasOpen = false
escSuppressUntil = RealTime() + ESC_SUPPRESS_GRACE
gui.HideGameUI()

if isfunction(closeFn) then
closeFn()
elseif IsValid(overlay) then
MRPUI.CloseOverlay(overlay)
end
end

overlay.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then closeNow() end
end

hook.Add("PreRender", hookName, function()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local uiOpen = gui.IsGameUIVisible()
local escRising = escDown and not escWasDown
local uiRising = uiOpen and not uiWasOpen
escWasDown = escDown
uiWasOpen = uiOpen

if closed or not IsValid(overlay) or overlay.mrpClosing then
if escRising or RealTime() >= escSuppressUntil then
hook.Remove("PreRender", hookName)

return
end

if uiOpen then
gui.HideGameUI()
uiWasOpen = false
end

return
end

if escRising or uiRising then
closeNow()
end
end)

local prevRemove = overlay.OnRemove
overlay.OnRemove = function(self)
if RealTime() >= escSuppressUntil then
hook.Remove("PreRender", hookName)
end

if prevRemove then prevRemove(self) end
end
end

local function makeButton(parent, labelText, opts, onClick)
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn.mrpLabel = labelText
btn.mrpSelected = opts and opts.selected == true
btn.mrpPrimary = opts and opts.primary == true
btn.mrpDanger = opts and opts.danger == true
btn.mrpFont = opts and opts.font or Tickets.Font("label14", "DermaDefaultBold")
btn.mrpAlign = opts and opts.align or TEXT_ALIGN_CENTER

btn.Paint = function(self, w, h)
local enabled = self:IsEnabled()
local hovered = enabled and self:IsHovered()
local bg = C.raised
local border = C.border
local ink = C.text

if not enabled then
bg = C.surface
border = C.border
ink = C.disabled
elseif self.mrpPrimary then
bg = hovered and C.goldHover or C.gold
border = C.gold
ink = C.onGold
elseif self.mrpSelected then
bg = C.selected
border = C.gold
ink = C.text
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

local tx = self.mrpAlign == TEXT_ALIGN_LEFT and UI.Scale(12) or math.floor(w * 0.5)
draw.SimpleText(self.mrpLabel, self.mrpFont, tx, math.floor(h * 0.5),
ink, self.mrpAlign, TEXT_ALIGN_CENTER)
end

btn.DoClick = function(self)
if not self:IsEnabled() then return end
if isfunction(onClick) then onClick(self) end
end

return btn
end

local function makeCloseButton(parent, onClick)
local S = UI.Scale
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetSize(S(32), S(32))
btn.Paint = function(self, w, h)
local hot = self:IsHovered()
R.Rect(0, 0, w, h, 0, hot and C.hover or C.raised)
R.Outline(0, 0, w, h, 0, hot and C.gold or C.border, 1)
local sz = S(14)
UI.Icon("close", math.floor((w - sz) * 0.5), math.floor((h - sz) * 0.5), sz, hot and C.text or C.muted)
end
btn.DoClick = onClick

return btn
end

local function makeFrameBox(overlay, width, height, titleText, onClose)
local S = UI.Scale
local box = vgui.Create("EditablePanel", overlay)
box:SetSize(width, height)
box:Center()
box.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.canvas)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

local hdr = vgui.Create("DPanel", box)
hdr:Dock(TOP)
hdr:SetTall(S(50))
hdr.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.surface)
R.Rect(0, h - 1, w, 1, 0, C.line)
draw.SimpleText(titleText, Tickets.Font("heading", "DermaLarge"), S(18), math.floor(h * 0.5),
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local closeBtn = makeCloseButton(hdr, onClose)
closeBtn:Dock(RIGHT)
closeBtn:DockMargin(0, S(9), S(12), S(9))

local body = vgui.Create("EditablePanel", box)
body:Dock(FILL)
body:DockPadding(S(18), S(16), S(18), S(16))
body.Paint = function() end

return box, hdr, body
end

local function makeScroll(parent)
local sc = UI.Scroll and UI.Scroll(parent) or vgui.Create("DScrollPanel", parent)
sc:Dock(FILL)
sc.paradoxCanvasPadding = 0

return sc
end

local function buildActiveTicketView(body, closeFn)
local S = UI.Scale
local t = Tickets.OwnTicket
local prioCode = Tickets.PriorityCode(t.priority)
local prioCol = Tickets.PriorityColor(t.priority)
local catName = Tickets.CategoryLabel(t.categoryId)
local isClaimed = t.status == STATUS_CLAIMED
local statusLabel = isClaimed and "PRIS EN CHARGE" or "EN ATTENTE"
local staffLine = isClaimed and t.claimedByName ~= ""
and ("Staff en charge : " .. t.claimedByName)
or "En attente d'un membre du staff"

local card = vgui.Create("DPanel", body)
card:Dock(TOP)
card:SetTall(S(112))
card:DockMargin(0, 0, 0, S(14))

local elapsedText = Tickets.FormatDuration(Tickets.ServerNow() - (t.createdAt or 0))
local nextTick = 0

card.Think = function()
local now = CurTime()

if now < nextTick then return end

nextTick = now + 1
elapsedText = Tickets.FormatDuration(Tickets.ServerNow() - (t.createdAt or 0))
end

card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)

local bx = S(16)
local by = S(14)
R.Rect(bx, by, S(36), S(22), CORNER_RADIUS, C.input)
R.Outline(bx, by, S(36), S(22), CORNER_RADIUS, prioCol, 1)
draw.SimpleText(prioCode, Tickets.Font("metaStrong12", "DermaDefaultBold"),
bx + S(18), by + S(11), prioCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

draw.SimpleText("Ticket #" .. t.id .. " · " .. catName, Tickets.Font("label14", "DermaDefaultBold"),
bx + S(46), by + S(11), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local stCol = isClaimed and C.gold or C.warning
draw.SimpleText(statusLabel, Tickets.Font("metaStrong12", "DermaDefaultBold"),
w - S(16), by + S(11), stCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

draw.SimpleText(staffLine, Tickets.Font("body14", "DermaDefault"),
bx, S(56), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText("Temps écoulé : " .. elapsedText, Tickets.Font("meta12", "DermaDefault"),
bx, S(84), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local descBox = vgui.Create("DPanel", body)
descBox:Dock(FILL)
descBox:DockMargin(0, 0, 0, S(14))
descBox:DockPadding(S(14), S(12), S(14), S(12))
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
descLbl:SetText(t.description or "")

local footer = vgui.Create("DPanel", body)
footer:Dock(BOTTOM)
footer:SetTall(S(40))
footer.Paint = function() end

local cancelBtn = makeButton(footer, "Annuler mon ticket", {danger = true}, function()
Tickets.SendNet(ACT_CANCEL_OWN, function()
net.WriteUInt(t.id, 32)
end)
end)
cancelBtn:Dock(LEFT)
cancelBtn:SetWide(S(190))

local closeBtn = makeButton(footer, "Fermer", {}, closeFn)
closeBtn:Dock(RIGHT)
closeBtn:SetWide(S(120))
end

local function addFaqItemCard(canvas, entry)
local S = UI.Scale
local qText = istable(entry) and (entry.q or entry.question or entry.title or "") or ""
local aText = istable(entry) and (entry.a or entry.answer or entry.text or entry.body or "")
or (isstring(entry) and entry or "")

local card = vgui.Create("DPanel", canvas)
card:Dock(TOP)
card:DockMargin(0, 0, 0, S(8))
card:DockPadding(S(12), S(10), S(12), S(10))
card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

if qText ~= "" then
local ql = vgui.Create("DLabel", card)
ql:Dock(TOP)
ql:SetFont(Tickets.Font("label14", "DermaDefaultBold"))
ql:SetTextColor(C.gold)
ql:SetWrap(true)
ql:SetAutoStretchVertical(true)
ql:SetText(qText)
ql:DockMargin(0, 0, 0, S(4))
end

local al = vgui.Create("DLabel", card)
al:Dock(TOP)
al:SetFont(Tickets.Font("body14", "DermaDefault"))
al:SetTextColor(C.text)
al:SetWrap(true)
al:SetAutoStretchVertical(true)
al:SetText(aText)

card.PerformLayout = function(self)
self:SizeToChildren(false, true)
self:SetTall(self:GetTall() + S(10))
end
end

local function buildCreateTicketView(body, initialCat, closeFn)
local S = UI.Scale
local cats = Tickets.GetCategories()
local selectedCat = isnumber(initialCat) and initialCat or cats[1].id
local showForm = false
local draftText = ""

local left = vgui.Create("DPanel", body)
left:Dock(LEFT)
left:SetWide(S(244))
left:DockMargin(0, 0, S(16), 0)
left.Paint = function() end

local right = vgui.Create("EditablePanel", body)
right:Dock(FILL)
right.Paint = function() end

local catButtons = {}
local renderRight

local function refreshCatButtons()
for _, btn in ipairs(catButtons) do
btn.mrpSelected = btn.mrpCatId == selectedCat
end
end

for _, cat in ipairs(cats) do
local labelText = cat.label or cat.name or ("Catégorie " .. cat.id)
local btn = makeButton(left, labelText, {
selected = cat.id == selectedCat,
align = TEXT_ALIGN_LEFT,
}, function()
if selectedCat == cat.id then return end

selectedCat = cat.id
showForm = false
refreshCatButtons()
renderRight()
end)
btn.mrpCatId = cat.id
btn:Dock(TOP)
btn:SetTall(S(44))
btn:DockMargin(0, 0, 0, S(6))
catButtons[#catButtons + 1] = btn
end

local function buildFaqStep(cat)
local header = vgui.Create("DPanel", right)
header:Dock(TOP)
header:SetTall(S(32))
header:DockMargin(0, 0, 0, S(10))
header.Paint = function(_, w, h)
local title = (cat.label or cat.name or "Aide") .. " · Réponses rapides"
draw.SimpleText(title, Tickets.Font("label14", "DermaDefaultBold"),
0, math.floor(h * 0.5), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
R.Rect(0, h - 1, w, 1, 0, C.line)
end

local actions = vgui.Create("DPanel", right)
actions:Dock(BOTTOM)
actions:SetTall(S(42))
actions:DockMargin(0, S(12), 0, 0)
actions.Paint = function() end

local helpedBtn = makeButton(actions, "Ça m'a aidé (fermer)", {selected = true}, function()
Tickets.SendNet(ACT_FAQ_HELPED, function()
net.WriteUInt(cat.id, 4)
end)
closeFn()
end)
helpedBtn:Dock(LEFT)
helpedBtn:SetWide(S(210))

local needStaffBtn = makeButton(actions, "J'ai toujours besoin d'un staff", {primary = true}, function()
showForm = true
renderRight()
end)
needStaffBtn:Dock(FILL)
needStaffBtn:DockMargin(S(10), 0, 0, 0)

local sc = makeScroll(right)
local canvas = sc:GetCanvas()
local faqList = istable(cat.faq) and cat.faq or {}

if #faqList == 0 then
addFaqItemCard(canvas, "Consultez le règlement ou décrivez précisément votre demande au staff.")
else
for _, item in ipairs(faqList) do
addFaqItemCard(canvas, item)
end
end
end

local function buildFormStep(cat)
local header = vgui.Create("DPanel", right)
header:Dock(TOP)
header:SetTall(S(32))
header:DockMargin(0, 0, 0, S(10))
header.Paint = function(_, w, h)
local title = "Nouveau ticket · " .. (cat.label or cat.name or "")
draw.SimpleText(title, Tickets.Font("label14", "DermaDefaultBold"),
0, math.floor(h * 0.5), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
R.Rect(0, h - 1, w, 1, 0, C.line)
end

local footer = vgui.Create("DPanel", right)
footer:Dock(BOTTOM)
footer:SetTall(S(42))
footer:DockMargin(0, S(12), 0, 0)
footer.Paint = function() end

local counter = vgui.Create("DPanel", right)
counter:Dock(BOTTOM)
counter:SetTall(S(22))
counter:DockMargin(0, S(6), 0, 0)

local entryFrame = vgui.Create("EditablePanel", right)
entryFrame:Dock(FILL)
entryFrame:DockPadding(S(10), S(10), S(10), S(10))

local entry = vgui.Create("DTextEntry", entryFrame)
entry:Dock(FILL)
entry:SetMultiline(true)
entry:SetFont(Tickets.Font("body14", "DermaDefault"))
entry:SetTextColor(C.text)
entry:SetCursorColor(C.gold)
entry:SetHighlightColor(C.selected)
entry:SetPaintBackground(false)
entry:SetPlaceholderText("Décrivez précisément votre situation (10 à 400 caractères)…")
entry:SetPlaceholderColor(C.muted)
entry:SetText(draftText)
entry:SetUpdateOnType(true)

entryFrame.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.input)
R.Outline(0, 0, w, h, 0, entry:HasFocus() and C.gold or C.border, 1)
end

local backBtn = makeButton(footer, "Retour FAQ", {}, function()
draftText = entry:GetValue()
showForm = false
renderRight()
end)
backBtn:Dock(LEFT)
backBtn:SetWide(S(136))

local sendBtn = makeButton(footer, "Envoyer le ticket", {primary = true}, function()
local trimmed = string.Trim(entry:GetValue() or "")

if #trimmed < MIN_DESC_LEN or #trimmed > MAX_DESC_LEN then return end

if Tickets.SendNet(ACT_CREATE, function()
net.WriteUInt(cat.id, 4)
net.WriteString(trimmed)
net.WriteBool(true)
end) then
closeFn()
end
end)
sendBtn:Dock(FILL)
sendBtn:DockMargin(S(10), 0, 0, 0)

local function updateCounter()
draftText = entry:GetValue() or ""
local len = #string.Trim(draftText)
sendBtn:SetEnabled(len >= MIN_DESC_LEN and len <= MAX_DESC_LEN)
end

counter.Paint = function(_, w, h)
local len = #string.Trim(draftText)
local col = C.muted

if len > MAX_DESC_LEN then
col = C.danger
elseif len >= MIN_DESC_LEN then
col = C.success
end

local info = "Minimum " .. MIN_DESC_LEN .. " caractères"
draw.SimpleText(info, Tickets.Font("meta12", "DermaDefault"),
0, math.floor(h * 0.5), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(len .. " / " .. MAX_DESC_LEN, Tickets.Font("metaStrong12", "DermaDefaultBold"),
w, math.floor(h * 0.5), col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

entry.OnValueChange = updateCounter
updateCounter()
entry:RequestFocus()
end

renderRight = function()
right:Clear()
local cat = Tickets.GetCategorySafe(selectedCat)

if showForm then
buildFormStep(cat)
else
buildFaqStep(cat)
end
end

renderRight()
end

local function rebuildPlayerMenu(initialCat)
if not IsValid(playerOverlay) then return end

local S = UI.Scale
playerOverlay:Clear()

local function closeFn()
if IsValid(playerOverlay) then MRPUI.CloseOverlay(playerOverlay) end
end

local w = math.min(S(820), ScrW() - S(40))
local h = math.min(S(540), ScrH() - S(40))
local _, _, body = makeFrameBox(playerOverlay, w, h, "ASSISTANCE STAFF", closeFn)

if Tickets.OwnTicket then
buildActiveTicketView(body, closeFn)
else
buildCreateTicketView(body, initialCat, closeFn)
end
end

function Tickets.OpenPlayerMenu(initialCategory)
if IsValid(playerOverlay) then
rebuildPlayerMenu(initialCategory)

return
end

playerOverlay = MRPUI.CreateOverlay("ParadoxMRPTicketPlayer", function(w, h)
R.Rect(0, 0, w, h, 0, colModalDim)
end, true)

Tickets.BindEscape(playerOverlay, function()
if IsValid(playerOverlay) then MRPUI.CloseOverlay(playerOverlay) end
end)

rebuildPlayerMenu(initialCategory)
end

function Tickets.OpenRatingModal(ticketId, staffName)
if IsValid(ratingOverlay) then ratingOverlay:Remove() end

local S = UI.Scale
local chosenOpinion = 0
local chosenStars = 0
local chosenTag = TAG_NONE
local hoveredStar = 0

ratingState.ticketId = ticketId
ratingState.submitting = false
ratingState.setSubmitting = nil

ratingOverlay = MRPUI.CreateOverlay("ParadoxMRPTicketRating", function(w, h)
R.Rect(0, 0, w, h, 0, colModalDim)
end, true)

local function closeFn()
ratingState.ticketId = 0
ratingState.submitting = false
ratingState.setSubmitting = nil

if IsValid(ratingOverlay) then MRPUI.CloseOverlay(ratingOverlay) end
end

Tickets.BindEscape(ratingOverlay, closeFn)

local _, _, body = makeFrameBox(ratingOverlay, S(560), S(412), "AVIS SUR L'ASSISTANCE", closeFn)

local ctxRow = vgui.Create("DPanel", body)
ctxRow:Dock(TOP)
ctxRow:SetTall(S(24))
ctxRow:DockMargin(0, 0, 0, S(14))
ctxRow.Paint = function(_, _, h)
local txt = "Ticket #" .. ticketId .. " · Pris en charge par " .. (staffName ~= "" and staffName or "Staff")
draw.SimpleText(txt, Tickets.Font("body14", "DermaDefault"),
0, math.floor(h * 0.5), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local opinionRow = vgui.Create("DPanel", body)
opinionRow:Dock(TOP)
opinionRow:SetTall(S(44))
opinionRow:DockMargin(0, 0, 0, S(18))
opinionRow.Paint = function() end

local opinionButtons = {}
local sendBtn

local function refreshSubmitState()
if not IsValid(sendBtn) then return end

local ready = chosenOpinion > 0 and chosenStars >= 1 and not ratingState.submitting
sendBtn:SetEnabled(ready)
sendBtn.mrpLabel = ratingState.submitting and "Envoi…" or "Envoyer l'avis"
end

ratingState.setSubmitting = function(flag)
ratingState.submitting = flag == true
refreshSubmitState()
end

for i, opt in ipairs(OPINIONS) do
local btn = makeButton(opinionRow, opt.label, {}, function()
chosenOpinion = opt.id

for _, other in ipairs(opinionButtons) do
other.mrpSelected = other.mrpOpinionId == chosenOpinion
end

refreshSubmitState()
end)
btn.mrpOpinionId = opt.id
btn:Dock(LEFT)
btn:SetWide(S(168))
btn:DockMargin(i > 1 and S(10) or 0, 0, 0, 0)
opinionButtons[#opinionButtons + 1] = btn
end

local starSection = vgui.Create("DPanel", body)
starSection:Dock(TOP)
starSection:SetTall(S(78))
starSection:DockMargin(0, 0, 0, S(16))
starSection.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText("NOTE GLOBALE", Tickets.Font("metaStrong12", "DermaDefaultBold"),
S(14), S(16), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local score = chosenStars > 0 and (chosenStars .. " / 5") or "— / 5"
draw.SimpleText(score, Tickets.Font("label14", "DermaDefaultBold"),
w - S(14), S(16), chosenStars > 0 and C.gold or C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local starBar = vgui.Create("DPanel", starSection)
starBar:SetPos(S(14), S(32))
starBar:SetSize(S(240), S(38))
starBar.Paint = function() end

for s = 1, 5 do
local sBtn = vgui.Create("DButton", starBar)
sBtn:SetText("")
sBtn:Dock(LEFT)
sBtn:SetWide(S(42))
sBtn:DockMargin(0, 0, S(6), 0)
sBtn.OnCursorEntered = function() hoveredStar = s end
sBtn.OnCursorExited = function()
if hoveredStar == s then hoveredStar = 0 end
end
sBtn.Paint = function(_, w, h)
local active = (hoveredStar > 0 and s <= hoveredStar) or (hoveredStar == 0 and s <= chosenStars)
local sz = S(24)
UI.Icon("star", math.floor((w - sz) * 0.5), math.floor((h - sz) * 0.5),
sz, active and C.gold or C.disabled)
end
sBtn.DoClick = function()
chosenStars = s
refreshSubmitState()
end
end

local tagLabel = vgui.Create("DLabel", body)
tagLabel:Dock(TOP)
tagLabel:SetTall(S(20))
tagLabel:DockMargin(0, 0, 0, S(6))
tagLabel:SetFont(Tickets.Font("metaStrong12", "DermaDefaultBold"))
tagLabel:SetTextColor(C.muted)
tagLabel:SetText("POINT FORT (FACULTATIF)")

local tagRow = vgui.Create("DPanel", body)
tagRow:Dock(TOP)
tagRow:SetTall(S(38))
tagRow:DockMargin(0, 0, 0, S(18))
tagRow.Paint = function() end

local tagButtons = {}

for i, tag in ipairs(RATING_TAGS) do
local btn = makeButton(tagRow, tag.label, {}, function()
chosenTag = chosenTag == tag.id and TAG_NONE or tag.id

for _, other in ipairs(tagButtons) do
other.mrpSelected = other.mrpTagId == chosenTag
end
end)
btn.mrpTagId = tag.id
btn:Dock(LEFT)
btn:SetWide(S(168))
btn:DockMargin(i > 1 and S(10) or 0, 0, 0, 0)
tagButtons[#tagButtons + 1] = btn
end

local footer = vgui.Create("DPanel", body)
footer:Dock(BOTTOM)
footer:SetTall(S(42))
footer.Paint = function() end

local skipBtn = makeButton(footer, "Passer", {}, closeFn)
skipBtn:Dock(LEFT)
skipBtn:SetWide(S(140))

sendBtn = makeButton(footer, "Envoyer l'avis", {primary = true}, function()
if ratingState.submitting or chosenOpinion == 0 or chosenStars < 1 then return end

if Tickets.SendNet(ACT_SUBMIT_RATING, function()
net.WriteUInt(ticketId, 32)
net.WriteUInt(chosenOpinion, 2)
net.WriteUInt(chosenStars, 3)
net.WriteUInt(chosenTag, 2)
end) then
ratingState.setSubmitting(true)
end
end)
sendBtn:Dock(FILL)
sendBtn:DockMargin(S(12), 0, 0, 0)
refreshSubmitState()
end

local function handleOwnState()
local has = net.ReadBool()

if has then
local id = net.ReadUInt(32)
local catId = net.ReadUInt(4)
local prio = net.ReadUInt(2)
local status = net.ReadUInt(4)
local desc = net.ReadString()
local claimedByName = net.ReadString()
local createdAt = net.ReadUInt(32)
local serverNow = net.ReadUInt(32)

Tickets.ServerTimeOffset = serverNow - CurTime()
Tickets.OwnTicket = {
id = id,
categoryId = catId,
priority = prio,
status = status,
description = desc,
claimedByName = claimedByName,
createdAt = createdAt,
}
else
Tickets.OwnTicket = nil
end

if IsValid(playerOverlay) then
rebuildPlayerMenu()
end
end

local function handleStaffSync()
local serverNow = net.ReadUInt(32)
local count = net.ReadUInt(8)
local list = {}

Tickets.ServerTimeOffset = serverNow - CurTime()

for i = 1, count do
list[i] = {
id = net.ReadUInt(32),
requesterSid64 = net.ReadString(),
requesterName = net.ReadString(),
categoryId = net.ReadUInt(4),
priority = net.ReadUInt(2),
status = net.ReadUInt(4),
description = net.ReadString(),
claimedBySid64 = net.ReadString(),
claimedByName = net.ReadString(),
createdAt = net.ReadUInt(32),
firstClaimedAt = net.ReadUInt(32),
}
end

Tickets.ActiveList = list

if isfunction(Tickets._onHudSync) then Tickets._onHudSync(list) end
if isfunction(Tickets._onStaffSync) then Tickets._onStaffSync(list) end
end

local function handleRatingAck()
local id = net.ReadUInt(32)
local ok = net.ReadBool()
local msg = net.ReadString()

if ratingState.ticketId == id then
if ok then
ratingState.ticketId = 0
ratingState.submitting = false
ratingState.setSubmitting = nil

if IsValid(ratingOverlay) then MRPUI.CloseOverlay(ratingOverlay) end
elseif isfunction(ratingState.setSubmitting) then
ratingState.setSubmitting(false)
end
end

Tickets.Notify(ok, msg)
end

local function handleLogsCtx()
local id = net.ReadUInt(32)
local count = net.ReadUInt(6)
local rows = {}

for i = 1, count do
rows[i] = {
createdAt = net.ReadUInt(32),
domain = net.ReadString(),
actorName = net.ReadString(),
targetName = net.ReadString(),
summary = net.ReadString(),
}
end

if isfunction(Tickets._onLogsCtx) then Tickets._onLogsCtx(id, rows) end
end

net.Receive(NET_TICKET, function()
local msgType = net.ReadUInt(4)

if msgType == NET_OWN_STATE then
handleOwnState()
elseif msgType == NET_STAFF_SYNC then
handleStaffSync()
elseif msgType == NET_PROMPT_RATING then
local id = net.ReadUInt(32)
local staffName = net.ReadString()
Tickets.OpenRatingModal(id, staffName)
elseif msgType == NET_RATING_ACK then
handleRatingAck()
elseif msgType == NET_STAFF_LOGS_CTX then
handleLogsCtx()
elseif msgType == NET_FEEDBACK then
local ok = net.ReadBool()
local msg = net.ReadString()
Tickets.Notify(ok, msg)
end
end)

concommand.Add("paradoxmrp_ticket", function(_, _, args)
local catId = args and tonumber(args[1]) or nil
Tickets.OpenPlayerMenu(catId)
end)

