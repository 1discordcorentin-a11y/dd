-- oink.industries
-- lua source: @militaryrp/gamemode/modules/tickets/cl_tickets_hud.lua
ParadoxMRP.Tickets = ParadoxMRP.Tickets or {}

local Tickets = ParadoxMRP.Tickets
local UI = Paradox.UI
local MRPUI = ParadoxMRP.UI
local R = UI.Renderer
local C = UI.Theme.colors

local STATUS_CLAIMED = Tickets.STATUS_CLAIMED or 2

local HUD_HOOK = "ParadoxMRP:StaffTicketsHUD"
local MAX_HUD_CARDS = 4
local CARD_W = 268
local CARD_H = 44
local CARD_GAP = 4
local HEADER_H = 24
local FOOTER_H = 20
local TOP_OFFSET_Y = 108
local RIGHT_MARGIN_X = 20
local CORNER_RADIUS = 2
local ACCESS_CHECK_INTERVAL = 1
local SCALE_PROBE_REF = 1000

local hudConVar = CreateClientConVar("paradoxmrp_ticket_hud", "1", true, false,
"Affiche le HUD discret des tickets staff (0/1)")

local hudCards = {}
local hudCount = 0
local totalCount = 0
local headerTitle = "TICKETS (0)"
local overflowText = ""
local layoutDirty = true
local lastScaleProbe = 0
local cachedStaffAccess = false
local nextAccessCheck = 0

local function sortHudTickets(a, b)
if a.priority ~= b.priority then return a.priority < b.priority end
if a.createdAt ~= b.createdAt then return a.createdAt < b.createdAt end

return a.id < b.id
end

local function rebuildHudCards(list)
local sorted = {}

for i = 1, #(list or {}) do
sorted[i] = list[i]
end

table.sort(sorted, sortHudTickets)

totalCount = #sorted
hudCount = math.min(totalCount, MAX_HUD_CARDS)
headerTitle = "TICKETS (" .. totalCount .. ")"
overflowText = totalCount > MAX_HUD_CARDS
and ("+ " .. (totalCount - MAX_HUD_CARDS) .. " autre(s) · !tickets")
or ""

for i = 1, hudCount do
local src = sorted[i]
local card = hudCards[i]

if not card then
card = {}
hudCards[i] = card
end

card.id = src.id
card.priority = src.priority
card.prioCode = Tickets.PriorityCode(src.priority)
card.slaSec = Tickets.PrioritySla(src.priority)
card.createdAt = src.createdAt or 0
card.rawName = src.requesterName ~= "" and src.requesterName or ("Ticket #" .. src.id)
card.rawCat = Tickets.CategoryLabel(src.categoryId)
card.isClaimed = src.status == STATUS_CLAIMED
card.statusText = card.isClaimed and "Pris" or "En attente"
card.fitName = card.rawName
card.fitCat = card.rawCat
card.lastSec = -1
card.timeStr = "0:00"
end

for i = hudCount + 1, #hudCards do
hudCards[i] = nil
end

layoutDirty = true
nextAccessCheck = 0
end

local function refreshCardMetrics(S, nameFont, metaFont)
local nameMaxW = S(CARD_W - 108)
local catMaxW = S(CARD_W - 96)
local fitFn = MRPUI and MRPUI.FitText

for i = 1, hudCount do
local card = hudCards[i]

if fitFn then
card.fitName = fitFn(card.rawName, nameFont, nameMaxW)
card.fitCat = fitFn(card.rawCat, metaFont, catMaxW)
else
card.fitName = card.rawName
card.fitCat = card.rawCat
end
end

layoutDirty = false
end

local function isStaffAllowed()
local now = CurTime()

if now >= nextAccessCheck then
nextAccessCheck = now + ACCESS_CHECK_INTERVAL
cachedStaffAccess = Tickets.HasStaffAccess()
end

return cachedStaffAccess
end

local function drawHudCard(card, x, y, w, h, S, nameFont, metaFont, strongFont, serverNow)
local prioCol = Tickets.PriorityColor(card.priority)
local elapsed = math.max(0, serverNow - card.createdAt)

if card.lastSec ~= elapsed then
card.lastSec = elapsed
card.timeStr = Tickets.FormatDuration(elapsed)
end

local slaCol = Tickets.SlaColor(elapsed, card.slaSec)

R.Rect(x, y, w, h, 0, C.card)
R.Outline(x, y, w, h, 0, C.border, 1)

local badgeX = x + S(8)
local badgeY = y + S(6)
local badgeW = S(28)
local badgeH = S(16)
R.Rect(badgeX, badgeY, badgeW, badgeH, CORNER_RADIUS, C.input)
R.Outline(badgeX, badgeY, badgeW, badgeH, CORNER_RADIUS, prioCol, 1)
draw.SimpleText(card.prioCode, strongFont,
badgeX + math.floor(badgeW * 0.5), badgeY + math.floor(badgeH * 0.5),
prioCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

draw.SimpleText(card.fitName, nameFont,
badgeX + badgeW + S(6), badgeY + math.floor(badgeH * 0.5),
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

draw.SimpleText(card.timeStr, strongFont,
x + w - S(8), badgeY + math.floor(badgeH * 0.5),
slaCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

local row2Y = y + S(32)
draw.SimpleText(card.fitCat, metaFont,
x + S(8), row2Y, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(card.statusText, metaFont,
x + w - S(8), row2Y, card.isClaimed and C.gold or C.warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function onHUDPaint()
if hudCount == 0 or not hudConVar:GetBool() then return end

local ply = LocalPlayer()

if not IsValid(ply) then return end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end
if not isStaffAllowed() then return end

local S = UI.Scale
local strongFont = Tickets.Font("metaStrong12", "DermaDefaultBold")
local metaFont = Tickets.Font("meta12", "DermaDefault")
local scaleProbe = S(SCALE_PROBE_REF)

if layoutDirty or scaleProbe ~= lastScaleProbe then
lastScaleProbe = scaleProbe
refreshCardMetrics(S, strongFont, metaFont)
end

local sw = ScrW()
local w = S(CARD_W)
local x = sw - w - S(RIGHT_MARGIN_X)
local y = S(TOP_OFFSET_Y)
local headerH = S(HEADER_H)

R.Rect(x, y, w, headerH, 0, C.surface)
R.Outline(x, y, w, headerH, 0, C.border, 1)
draw.SimpleText(headerTitle, strongFont,
x + S(8), y + math.floor(headerH * 0.5), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText("!tickets", strongFont,
x + w - S(8), y + math.floor(headerH * 0.5), C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

local curY = y + headerH + S(CARD_GAP)
local cardH = S(CARD_H)
local gap = S(CARD_GAP)
local serverNow = Tickets.ServerNow()

for i = 1, hudCount do
drawHudCard(hudCards[i], x, curY, w, cardH, S, strongFont, metaFont, strongFont, serverNow)
curY = curY + cardH + gap
end

if overflowText ~= "" then
local footH = S(FOOTER_H)
R.Rect(x, curY, w, footH, 0, C.surface)
R.Outline(x, curY, w, footH, 0, C.border, 1)
draw.SimpleText(overflowText, metaFont,
x + math.floor(w * 0.5), curY + math.floor(footH * 0.5),
C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

Tickets._onHudSync = rebuildHudCards

hook.Add("HUDPaint", HUD_HOOK, onHUDPaint)

if istable(Tickets.ActiveList) and #Tickets.ActiveList > 0 then
rebuildHudCards(Tickets.ActiveList)
end

