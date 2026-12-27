-- oink.industries
-- lua source: @militaryrp/gamemode/modules/karma/cl_karma.lua


local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local Karma = ParadoxMRP.Karma

local colFallbackDanger = Color(237, 143, 131, 255)
local colFallbackSuccess = Color(165, 197, 172, 255)
local colFallbackWarning = Color(231, 197, 114, 255)
local colAlertFill = Color(231, 197, 114, 26)
local colAlertBorder = Color(231, 197, 114, 170)
local colDangerFill = Color(237, 143, 131, 26)
local colDangerBorder = Color(237, 143, 131, 170)
local colOverlayVeil = Color(4, 7, 11, 165)

local ESCAPE_HOOK = "ParadoxMRP:KarmaModalEscape"
local ESCAPE_SUPPRESS_SECONDS = 0.25

local recModal
local escWasDown = false
local wasGameUIOpen = false
local escSuppressUntil = 0
local lastEscFrame = -1

local activeKarmaView
local activePerksView
local activeAuditView

local STATUS_LABELS = {
[Karma.STATUS_VALIDATED] = "Validée",
[Karma.STATUS_PENDING_AUDIT] = "Audit",
[Karma.STATUS_REJECTED] = "Refusée",
}

local function isSuperAdmin()
local ply = LocalPlayer()

if not IsValid(ply) then return false end

return ParadoxMRP.Access and ParadoxMRP.Access.HasPrivilege(ply, "paradoxmrp.karma_superadmin") == true
end

local function tierColor(tier)
if tier == 0 then return C.danger or colFallbackDanger end

if tier == 1 then return C.warning or colFallbackWarning end

if tier >= 4 then return C.gold end

if tier == 3 then return C.success or colFallbackSuccess end

return C.text
end

local function statusColor(status)
if status == Karma.STATUS_VALIDATED then return C.success or colFallbackSuccess end

if status == Karma.STATUS_PENDING_AUDIT then return C.warning or colFallbackWarning end

return C.danger or colFallbackDanger
end

local function formatWeight(val)
return "×" .. string.gsub(string.format("%.2f", tonumber(val) or 1), "%.", ",")
end

local function formatDate(ts)
if not isnumber(ts) or ts <= 0 then return "—" end

return os.date("%d/%m/%Y %H:%M", ts)
end

local function makeEmptyLockedPanel(parent)
local panel = vgui.Create("DPanel", parent)
panel:Dock(FILL)
panel:SetPaintBackground(false)

return panel
end

local function makeFlatButton(parent, label, onClick, variant)
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetCursor("hand")
btn.karmaLabel = label
btn.karmaVariant = variant or "default"
btn.Paint = function(self, w, h)
local enabled = self:IsEnabled()
local hovered = enabled and self:IsHovered()
local pressed = enabled and self:IsDown()
local bg = C.raised
local border = C.border
local ink = C.text

if not enabled then
bg = C.input
border = C.divider
ink = C.disabled
elseif self.karmaVariant == "primary" then
bg = pressed and C.goldDown or (hovered and C.goldHover or C.gold)
border = bg
ink = C.onGold
elseif self.karmaVariant == "danger" then
bg = hovered and colDangerFill or C.raised
border = colDangerBorder
ink = C.danger or colFallbackDanger
elseif self.karmaVariant == "selected" then
bg = C.selected
border = C.gold
ink = C.text
else
bg = hovered and C.hover or C.raised
border = hovered and C.gold or C.border
end

R.Rect(0, 0, w, h, 2, bg)
R.Outline(0, 0, w, h, 2, border, 1)
MRPUI.DrawText(self.karmaLabel, "body", math.floor(w * 0.5), math.floor(h * 0.5), ink, 1, 1)

return true
end
btn.DoClick = function(self)
if self:IsEnabled() and onClick then onClick(self) end
end

return btn
end

local function styleScroll(scroll, S)
local bar = scroll:GetVBar()
bar:SetWide(math.max(4, S(6)))
bar:SetHideButtons(true)
bar.Paint = function() end
bar.btnGrip.Paint = function(_, gw, gh)
R.Rect(0, 0, gw, gh, 0, C.line)
end
end

local function detachModalEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
lastEscFrame = -1
end

local function closeRecommendModal(suppressGameUI)
if suppressGameUI then
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = SysTime() + ESCAPE_SUPPRESS_SECONDS
gui.HideGameUI()
end

if IsValid(recModal) then
MRPUI.CloseOverlay(recModal)
end

recModal = nil
end

local function attachModalEscapeHook()
escWasDown = input.IsKeyDown(KEY_ESCAPE)
wasGameUIOpen = gui.IsGameUIVisible()
escSuppressUntil = 0
lastEscFrame = -1

hook.Add("PreRender", ESCAPE_HOOK, function()
local frame = FrameNumber()

if frame == lastEscFrame then return end

lastEscFrame = frame
local now = SysTime()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local gameUIOpen = gui.IsGameUIVisible()
local prevGameUIOpen = wasGameUIOpen
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not prevGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(recModal) then
if escRising or now >= escSuppressUntil then
detachModalEscapeHook()
return
end

if gameUIOpen then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if prevGameUIOpen then return end

if escRising or uiRising then
closeRecommendModal(true)
wasGameUIOpen = false
end
end)
end


function Karma.OpenRecommendModal(targetSid64, targetName)
if not isstring(targetSid64) or targetSid64 == "" then return end

if IsValid(recModal) then recModal:Remove() end

local S = UI.Scale
local mw, mh = math.min(S(560), ScrW() - S(32)), math.min(S(412), ScrH() - S(32))
local safeName = (isstring(targetName) and targetName ~= "") and targetName or targetSid64
local selectedReason
local submitting = false

local overlay = MRPUI.CreateOverlay("ParadoxMRP:KarmaRecommend", function(w, h)
R.Rect(0, 0, w, h, 0, colOverlayVeil)
end, true)
recModal = overlay
overlay.OnRemove = function(self)
if recModal == self then recModal = nil end

if SysTime() >= escSuppressUntil then detachModalEscapeHook() end
end
overlay.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then
closeRecommendModal(true)
end
end

local card = vgui.Create("EditablePanel", overlay)
card:SetSize(mw, mh)
card:Center()
card:DockPadding(S(24), S(20), S(24), S(20))
card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, C.surface)
R.Outline(0, 0, w, h, 2, C.border, 1)
end

local header = vgui.Create("DPanel", card)
header:Dock(TOP)
header:SetTall(S(46))
header:SetPaintBackground(false)
header.Paint = function(_, _, h)
MRPUI.DrawText("RECOMMANDER (+RP)", "section", 0, S(10), C.gold, 0, 1)
MRPUI.DrawText(safeName, "action", 0, h - S(12), C.text, 0, 1)
end

local closeBtn = makeFlatButton(header, "✕", function()
closeRecommendModal(false)
end)
closeBtn:Dock(RIGHT)
closeBtn:SetWide(S(36))
closeBtn:DockMargin(0, 0, 0, S(10))

local reasonTitle = vgui.Create("DPanel", card)
reasonTitle:Dock(TOP)
reasonTitle:DockMargin(0, S(12), 0, S(6))
reasonTitle:SetTall(S(18))
reasonTitle:SetPaintBackground(false)
reasonTitle.Paint = function(_, _, h)
MRPUI.DrawText("MOTIF OBLIGATOIRE", "meta", 0, math.floor(h * 0.5), C.muted, 0, 1)
end

local grid = vgui.Create("DPanel", card)
grid:Dock(TOP)
grid:SetTall(S(88))
grid:SetPaintBackground(false)

local reasonButtons = {}
local submitBtn

local function updateSubmitState()
if not IsValid(submitBtn) then return end

submitBtn:SetEnabled(selectedReason ~= nil and not submitting)
submitBtn.karmaLabel = submitting and "Envoi…" or "Recommander (+RP)"
end

local function selectReason(id)
selectedReason = id

for btnId, btn in pairs(reasonButtons) do
if IsValid(btn) then
btn.karmaVariant = (btnId == id) and "selected" or "default"
end
end

updateSubmitState()
end

grid.PerformLayout = function(_, w, h)
local gap = S(8)
local cw = math.floor((w - gap) * 0.5)
local ch = math.floor((h - gap) * 0.5)

for i = 1, Karma.ReasonCount do
local btn = reasonButtons[i]

if IsValid(btn) then
local col = (i - 1) % 2
local row = math.floor((i - 1) / 2)
btn:SetPos(col * (cw + gap), row * (ch + gap))
btn:SetSize(cw, ch)
end
end
end

for i = 1, Karma.ReasonCount do
local reasonId = i
local btn = makeFlatButton(grid, Karma.Reasons[i], function()
if not submitting then selectReason(reasonId) end
end)
reasonButtons[i] = btn
end

local noteHead = vgui.Create("DPanel", card)
noteHead:Dock(TOP)
noteHead:DockMargin(0, S(14), 0, S(6))
noteHead:SetTall(S(18))
noteHead:SetPaintBackground(false)
local counterText = "0 / " .. Karma.MAX_NOTE_LEN
noteHead.Paint = function(_, w, h)
MRPUI.DrawText("NOTE PRIVÉE (FACULTATIVE)", "meta", 0, math.floor(h * 0.5), C.muted, 0, 1)
MRPUI.DrawText(counterText, "meta", w, math.floor(h * 0.5), C.muted, 2, 1)
end

local noteWrap = UI.TextEntry(card)
noteWrap:Dock(TOP)
noteWrap:SetTall(S(68))
local noteEntry = noteWrap.Entry
noteEntry:SetMultiline(true)
noteEntry:SetUpdateOnType(true)
noteEntry:SetPlaceholderText("Contexte succinct réservé à la supervision...")
noteEntry.AllowInput = function(self)
return #self:GetValue() >= Karma.MAX_NOTE_LEN
end
noteEntry.OnValueChange = function(_, val)
local len = #(val or "")

if len > Karma.MAX_NOTE_LEN then
local trimmed = string.sub(val, 1, Karma.MAX_NOTE_LEN)
noteEntry:SetText(trimmed)
len = #trimmed
end

counterText = len .. " / " .. Karma.MAX_NOTE_LEN
end

local footer = vgui.Create("DPanel", card)
footer:Dock(BOTTOM)
footer:SetTall(S(40))
footer:SetPaintBackground(false)

local cancelBtn = makeFlatButton(footer, "Annuler", function()
closeRecommendModal(false)
end)
cancelBtn:Dock(LEFT)
cancelBtn:SetWide(S(136))

submitBtn = makeFlatButton(footer, "Recommander (+RP)", function()
if submitting or not selectedReason then return end

local note = string.sub(string.Trim(noteEntry:GetValue() or ""), 1, Karma.MAX_NOTE_LEN)
submitting = true
updateSubmitState()

net.Start(Karma.NET_NAME)
net.WriteUInt(Karma.ACT_RECOMMEND, Karma.ACTION_BITS)
net.WriteString(targetSid64)
net.WriteUInt(selectedReason, 3)
net.WriteBool(note ~= "")

if note ~= "" then net.WriteString(note) end

net.SendToServer()
end, "primary")
submitBtn:Dock(RIGHT)
submitBtn:SetWide(S(216))
updateSubmitState()

local statusLine = vgui.Create("DPanel", card)
statusLine:Dock(BOTTOM)
statusLine:DockMargin(0, S(8), 0, S(12))
statusLine:SetTall(S(24))
statusLine:SetPaintBackground(false)
statusLine.msg = "Aucune notification envoyée au joueur"
statusLine.isError = false
statusLine.Paint = function(self, _, h)
local col = self.isError and (C.danger or colFallbackDanger) or C.muted
MRPUI.DrawText(self.msg, "meta", 0, math.floor(h * 0.5), col, 0, 1)
end

overlay.onRecommendReply = function(ok, msg)
submitting = false

if ok then
closeRecommendModal(false)
MRPUI.Toast("success", "Recommandation RP", msg, 4)
return
end

statusLine.msg = msg
statusLine.isError = true
updateSubmitState()
end

attachModalEscapeHook()
end

local function requestListPlayers(search, filterId)
net.Start(Karma.NET_NAME)
net.WriteUInt(Karma.ACT_LIST_PLAYERS, Karma.ACTION_BITS)
net.WriteBool(search ~= "")

if search ~= "" then net.WriteString(search) end

net.WriteUInt(filterId or Karma.FILTER_ALL, 2)
net.SendToServer()
end

local function requestPlayerDetail(sid64)
net.Start(Karma.NET_NAME)
net.WriteUInt(Karma.ACT_PLAYER_DETAIL, Karma.ACTION_BITS)
net.WriteString(sid64)
net.SendToServer()
end

local function requestAuditList()
net.Start(Karma.NET_NAME)
net.WriteUInt(Karma.ACT_AUDIT_LIST, Karma.ACTION_BITS)
net.SendToServer()
end

local function requestPerksList()
net.Start(Karma.NET_NAME)
net.WriteUInt(Karma.ACT_PERKS_LIST, Karma.ACTION_BITS)
net.SendToServer()
end

local function drawTableColumns(S, w, cols, values, colorOverrides)
local x = S(10)

for i = 1, #cols do
local col = cols[i]
local cw = math.floor(col.frac * (w - S(20)))
local text = MRPUI.FitText(values[i], MRPUI.Font(col.font or "body"), cw - S(8))
local ink = (colorOverrides and colorOverrides[i]) or col.color or C.text
local tx = col.align == 2 and (x + cw - S(6)) or x
MRPUI.DrawText(text, col.font or "body", tx, math.floor(col.rowH * 0.5), ink, col.align or 0, 1)
x = x + cw
end
end


function Karma.BuildKarmaTab(parent, state)
if not isSuperAdmin() then return makeEmptyLockedPanel(parent) end

local S = UI.Scale
local root = vgui.Create("DPanel", parent)
root:Dock(FILL)
root:SetPaintBackground(false)
activeKarmaView = root

root.OnRemove = function(self)
if activeKarmaView == self then activeKarmaView = nil end
end

local viewState = {
search = (state and state.search) or "",
filterId = (state and state.filterId) or Karma.FILTER_ALL,
selectedSid = state and state.selectedSid or nil,
rows = {},
detail = nil,
totalPendingAudit = 0,
}

local drawer = vgui.Create("DPanel", root)
drawer:Dock(RIGHT)
drawer:SetWide(S(380))
drawer:DockMargin(S(12), 0, 0, 0)
drawer:DockPadding(S(16), S(16), S(16), S(16))
drawer.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, C.surface)
R.Outline(0, 0, w, h, 2, C.border, 1)
end

local drawerScroll = vgui.Create("DScrollPanel", drawer)
drawerScroll:Dock(FILL)
styleScroll(drawerScroll, S)

local left = vgui.Create("DPanel", root)
left:Dock(FILL)
left:SetPaintBackground(false)

local topBar = vgui.Create("DPanel", left)
topBar:Dock(TOP)
topBar:SetTall(S(40))
topBar:DockMargin(0, 0, 0, S(10))
topBar:SetPaintBackground(false)

local searchWrap = UI.TextEntry(topBar)
searchWrap:Dock(FILL)
searchWrap:DockMargin(0, 0, S(8), 0)
local searchEntry = searchWrap.Entry
searchEntry:SetPlaceholderText("Rechercher un nom ou SteamID64...")
searchEntry:SetValue(viewState.search)

local filterDefs = {
{ id = Karma.FILTER_ALL, label = "Tous" },
{ id = Karma.FILTER_HIGH_TIER, label = "H4–H5" },
{ id = Karma.FILTER_FLAGGED, label = "Casier chargé" },
}
local filterBtns = {}

local function syncFilterButtons()
for _, def in ipairs(filterDefs) do
local btn = filterBtns[def.id]

if IsValid(btn) then
btn.karmaVariant = (viewState.filterId == def.id) and "selected" or "default"
end
end
end

for i = #filterDefs, 1, -1 do
local def = filterDefs[i]
local btn = makeFlatButton(topBar, def.label, function()
viewState.filterId = def.id
syncFilterButtons()
requestListPlayers(viewState.search, viewState.filterId)
end)
btn:Dock(RIGHT)
btn:SetWide(def.id == Karma.FILTER_FLAGGED and S(124) or S(84))
btn:DockMargin(S(6), 0, 0, 0)
filterBtns[def.id] = btn
end

syncFilterButtons()

local function submitSearch()
viewState.search = string.Trim(searchEntry:GetValue() or "")
requestListPlayers(viewState.search, viewState.filterId)
end

local searchBtn = makeFlatButton(topBar, "Chercher", submitSearch, "primary")
searchBtn:Dock(RIGHT)
searchBtn:SetWide(S(96))
searchBtn:DockMargin(0, 0, S(4), 0)
searchEntry.OnEnter = submitSearch

local cols = {
{ title = "JOUEUR", frac = 0.28, font = "body", align = 0, rowH = S(42) },
{ title = "HONNEUR", frac = 0.22, font = "meta", align = 0, rowH = S(42) },
{ title = "CASIER 90J (W/B)", frac = 0.16, font = "meta", align = 1, rowH = S(42) },
{ title = "POIDS VOTE", frac = 0.13, font = "meta", align = 1, rowH = S(42) },
{ title = "RECOMMANDATIONS 90J", frac = 0.21, font = "meta", align = 2, rowH = S(42) },
}

local tableFrame = vgui.Create("DPanel", left)
tableFrame:Dock(FILL)
tableFrame.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, C.surface)
R.Outline(0, 0, w, h, 2, C.border, 1)
end

local headerRow = vgui.Create("DPanel", tableFrame)
headerRow:Dock(TOP)
headerRow:SetTall(S(34))
headerRow.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.raised)
R.Rect(0, h - 1, w, 1, 0, C.divider)
local x = S(10)

for i = 1, #cols do
local col = cols[i]
local cw = math.floor(col.frac * (w - S(20)))
local tx = col.align == 2 and (x + cw - S(6)) or x
local label = MRPUI.FitText(col.title, MRPUI.Font("meta"), cw - S(8))
MRPUI.DrawText(label, "meta", tx, math.floor(h * 0.5), C.muted, col.align or 0, 1)
x = x + cw
end
end

local listScroll = vgui.Create("DScrollPanel", tableFrame)
listScroll:Dock(FILL)
styleScroll(listScroll, S)

local function renderDrawer()
drawerScroll:Clear()
local d = viewState.detail

if not d then
local empty = drawerScroll:Add("DPanel")
empty:Dock(TOP)
empty:SetTall(S(120))
empty:SetPaintBackground(false)
empty.Paint = function(_, w, h)
local cx = math.floor(w * 0.5)
MRPUI.DrawText("Sélectionnez un joueur", "section", cx, S(48), C.muted, 1, 1)
MRPUI.DrawText("pour inspecter son dossier privé.", "meta", cx, h - S(42), C.muted, 1, 1)
end

return
end

local idBlock = drawerScroll:Add("DPanel")
idBlock:Dock(TOP)
idBlock:SetTall(S(74))
idBlock:DockMargin(0, 0, 0, S(10))
idBlock:SetPaintBackground(false)
idBlock.Paint = function(_, w, _)
local statusStr = d.isOnline and "EN LIGNE" or "HORS LIGNE"
local statusCol = d.isOnline and (C.success or colFallbackSuccess) or C.muted
MRPUI.DrawText(statusStr, "meta", 0, S(10), statusCol, 0, 1)
MRPUI.DrawText(MRPUI.FitText(d.name, MRPUI.Font("action"), w), "action", 0, S(34), C.text, 0, 1)
MRPUI.DrawText(d.sid64, "meta", 0, S(60), C.muted, 0, 1)
end

local statsBlock = drawerScroll:Add("DPanel")
statsBlock:Dock(TOP)
statsBlock:SetTall(S(64))
statsBlock:DockMargin(0, 0, 0, S(10))
statsBlock.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, C.input)
R.Outline(0, 0, w, h, 2, C.divider, 1)
local tierLabel = Karma.TierNames[d.tier] or ("H" .. d.tier)
MRPUI.DrawText(tierLabel, "body", S(12), S(20), tierColor(d.tier), 0, 1)
MRPUI.DrawText(formatWeight(d.voteWeight), "section", w - S(12), S(20), C.gold, 2, 1)
local casier = string.format("W: %d  ·  B: %d  ·  Actifs: %d  ·  Staffs 90j: %d",
d.warns90d, d.bans90d, d.activeBans, d.distinctStaff90d)
MRPUI.DrawText(casier, "meta", S(12), S(46), C.muted, 0, 1)
end

local recBtn = makeFlatButton(drawerScroll, "+ Recommander (+RP)", function()
Karma.OpenRecommendModal(d.sid64, d.name)
end, "primary")
recBtn:Dock(TOP)
recBtn:SetTall(S(36))
recBtn:DockMargin(0, 0, 0, S(12))

if d.antiCronyPairs and #d.antiCronyPairs > 0 then
local alert = drawerScroll:Add("DPanel")
alert:Dock(TOP)
alert:SetTall(S(28 + #d.antiCronyPairs * 20))
alert:DockMargin(0, 0, 0, S(12))
alert.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, colAlertFill)
R.Outline(0, 0, w, h, 2, colAlertBorder, 1)
MRPUI.DrawText("ALERTE ANTI-COPINAGE", "meta", S(10), S(14), C.warning or colFallbackWarning, 0, 1)

for i = 1, #d.antiCronyPairs do
local pair = d.antiCronyPairs[i]
local suffix = pair.hasPending and " · audit en attente" or ""
local line = pair.staffName .. " (" .. pair.count .. "×)" .. suffix
local fitted = MRPUI.FitText(line, MRPUI.Font("meta"), w - S(20))
MRPUI.DrawText(fitted, "meta", S(10), S(14 + i * 20), C.text, 0, 1)
end
end
end

local histHead = drawerScroll:Add("DPanel")
histHead:Dock(TOP)
histHead:SetTall(S(22))
histHead:SetPaintBackground(false)
histHead.Paint = function()
MRPUI.DrawText("HISTORIQUE 90 JOURS (" .. #d.recs .. ")", "meta", 0, S(10), C.muted, 0, 1)
end

if #d.recs == 0 then
local none = drawerScroll:Add("DPanel")
none:Dock(TOP)
none:SetTall(S(30))
none:SetPaintBackground(false)
none.Paint = function()
MRPUI.DrawText("Aucune recommandation sur 90 jours.", "meta", 0, S(14), C.muted, 0, 1)
end
else
for i = 1, #d.recs do
local rec = d.recs[i]
local row = drawerScroll:Add("DPanel")
local hasNote = rec.note ~= ""
row:Dock(TOP)
row:SetTall(hasNote and S(64) or S(44))
row:DockMargin(0, 0, 0, S(6))
row.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, C.input)
R.Outline(0, 0, w, h, 2, C.divider, 1)
local stText = STATUS_LABELS[rec.status] or "?"
MRPUI.DrawText(Karma.Reasons[rec.reasonId] or "?", "body", S(10), S(14), C.text, 0, 1)
MRPUI.DrawText(stText, "meta", w - S(10), S(14), statusColor(rec.status), 2, 1)
local meta = rec.staffName .. " · " .. formatDate(rec.createdAt)
local metaFit = MRPUI.FitText(meta, MRPUI.Font("meta"), w - S(20))
MRPUI.DrawText(metaFit, "meta", S(10), S(32), C.muted, 0, 1)

if hasNote then
local noteFit = MRPUI.FitText(rec.note, MRPUI.Font("meta"), w - S(20))
MRPUI.DrawText(noteFit, "meta", S(10), S(50), C.text, 0, 1)
end
end
end
end

local perksHead = drawerScroll:Add("DPanel")
perksHead:Dock(TOP)
perksHead:DockMargin(0, S(12), 0, S(4))
perksHead:SetTall(S(22))
perksHead:SetPaintBackground(false)
perksHead.Paint = function()
MRPUI.DrawText("AVANTAGES CACHÉS (H5 → H0)", "meta", 0, S(10), C.muted, 0, 1)
end

for tier = 5, 0, -1 do
local perk = d.perksByTier[tier]

if perk then
local isActive = tier == d.tier
local card = drawerScroll:Add("DPanel")
card:Dock(TOP)
card:SetTall(S(50))
card:DockMargin(0, 0, 0, S(5))
card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, isActive and C.selected or C.input)
R.Outline(0, 0, w, h, 2, isActive and C.gold or C.divider, 1)
MRPUI.DrawText(perk.name, "meta", S(10), S(15), tierColor(tier), 0, 1)
MRPUI.DrawText(perk.base, "meta", w - S(10), S(15), C.muted, 2, 1)
local perkFit = MRPUI.FitText(perk.perk, MRPUI.Font("meta"), w - S(20))
MRPUI.DrawText(perkFit, "meta", S(10), S(35), C.text, 0, 1)
end
end
end
end

local function renderRows()
listScroll:Clear()

if #viewState.rows == 0 then
local empty = listScroll:Add("DPanel")
empty:Dock(TOP)
empty:SetTall(S(80))
empty:SetPaintBackground(false)
empty.Paint = function(_, w, h)
local cx, cy = math.floor(w * 0.5), math.floor(h * 0.5)
MRPUI.DrawText("Aucun dossier trouvé.", "body", cx, cy, C.muted, 1, 1)
end

return
end

for i = 1, #viewState.rows do
local rowData = viewState.rows[i]
local row = listScroll:Add("DButton")
row:SetText("")
row:SetCursor("hand")
row:Dock(TOP)
row:SetTall(S(42))
row:DockMargin(0, 0, 0, S(2))
row.Paint = function(self, w, h)
local selected = viewState.selectedSid == rowData.sid64
local bg = selected and C.selected or (self:IsHovered() and C.hover or C.surface)
local border = selected and C.gold or C.divider
R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, border, 1)

local casier = string.format("%d / %d", rowData.warns90d, rowData.bans90d)

if rowData.activeBans > 0 then casier = casier .. " *" end

local recsStr = string.format("%d (%d staff)", rowData.totalRecs90d, rowData.distinctStaff90d)

if rowData.pendingAuditCount > 0 then
recsStr = recsStr .. " · " .. rowData.pendingAuditCount .. " audit"
end

local vals = {
rowData.name,
Karma.TierNames[rowData.tier] or ("H" .. rowData.tier),
casier,
formatWeight(rowData.voteWeight),
recsStr,
}
local tints = {
[2] = tierColor(rowData.tier),
[3] = rowData.activeBans > 0 and (C.danger or colFallbackDanger) or C.text,
[4] = C.gold,
[5] = rowData.pendingAuditCount > 0 and (C.warning or colFallbackWarning) or C.muted,
}
drawTableColumns(S, w, cols, vals, tints)

return true
end
row.DoClick = function()
viewState.selectedSid = rowData.sid64
requestPlayerDetail(rowData.sid64)
end
end
end

root.onPlayersList = function(totalPending, rows)
viewState.totalPendingAudit = totalPending
viewState.rows = rows
renderRows()

if viewState.selectedSid then
requestPlayerDetail(viewState.selectedSid)
elseif rows[1] then
viewState.selectedSid = rows[1].sid64
requestPlayerDetail(rows[1].sid64)
else
viewState.detail = nil
renderDrawer()
end
end

root.onPlayerDetail = function(detail)
viewState.detail = detail
viewState.selectedSid = detail.sid64
renderDrawer()
end

renderDrawer()
requestListPlayers(viewState.search, viewState.filterId)

return root
end


function Karma.BuildPerksTab(parent)
if not isSuperAdmin() then return makeEmptyLockedPanel(parent) end

local S = UI.Scale
local root = vgui.Create("DPanel", parent)
root:Dock(FILL)
root:SetPaintBackground(false)
activePerksView = root

root.OnRemove = function(self)
if activePerksView == self then activePerksView = nil end
end

local header = vgui.Create("DPanel", root)
header:Dock(TOP)
header:SetTall(S(46))
header:SetPaintBackground(false)
header.Paint = function()
MRPUI.DrawText("PALIERS D'HONNEUR CACHÉ (H5 → H0)", "section", 0, S(14), C.gold, 0, 1)
local sub = "Avantages non cumulatifs — visibles uniquement par la direction."
MRPUI.DrawText(sub, "meta", 0, S(34), C.muted, 0, 1)
end

local scroll = vgui.Create("DScrollPanel", root)
scroll:Dock(FILL)
scroll:DockMargin(0, S(8), 0, 0)
styleScroll(scroll, S)

root.onPerksList = function(perksByTier)
scroll:Clear()

for tier = 5, 0, -1 do
local perk = perksByTier[tier]

if perk then
local card = scroll:Add("DPanel")
card:Dock(TOP)
card:SetTall(S(84))
card:DockMargin(0, 0, 0, S(8))
card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, C.surface)
R.Outline(0, 0, w, h, 2, C.border, 1)
MRPUI.DrawText(perk.name, "action", S(16), S(24), tierColor(tier), 0, 1)
MRPUI.DrawText("Poids de base : " .. perk.base, "meta", w - S(16), S(24), C.gold, 2, 1)
MRPUI.DrawText("Condition : " .. perk.condition, "meta", S(16), S(48), C.muted, 0, 1)
MRPUI.DrawText("Avantage : " .. perk.perk, "body", S(16), S(68), C.text, 0, 1)
end
end
end
end

requestPerksList()

return root
end


function Karma.BuildAuditTab(parent)
if not isSuperAdmin() then return makeEmptyLockedPanel(parent) end

local S = UI.Scale
local root = vgui.Create("DPanel", parent)
root:Dock(FILL)
root:SetPaintBackground(false)
activeAuditView = root

root.OnRemove = function(self)
if activeAuditView == self then activeAuditView = nil end
end

local header = vgui.Create("DPanel", root)
header:Dock(TOP)
header:SetTall(S(46))
header:SetPaintBackground(false)
local countText = "Chargement…"
header.Paint = function(_, w, _)
MRPUI.DrawText("FILE D'AUDIT ANTI-COPINAGE", "section", 0, S(14), C.gold, 0, 1)
MRPUI.DrawText(countText, "meta", w, S(14), C.muted, 2, 1)
local sub = "Recommandations répétées sous 7 jours : validation par un superadmin distinct."
MRPUI.DrawText(sub, "meta", 0, S(34), C.muted, 0, 1)
end

local scroll = vgui.Create("DScrollPanel", root)
scroll:Dock(FILL)
scroll:DockMargin(0, S(8), 0, 0)
styleScroll(scroll, S)

local submittingId = nil

local function renderAudit(items)
scroll:Clear()
countText = #items .. " en attente"

if #items == 0 then
local empty = scroll:Add("DPanel")
empty:Dock(TOP)
empty:SetTall(S(96))
empty:SetPaintBackground(false)
empty.Paint = function(_, w, h)
local cx, cy = math.floor(w * 0.5), math.floor(h * 0.5)
MRPUI.DrawText("Aucune recommandation en attente d'audit.", "body", cx, cy, C.muted, 1, 1)
end

return
end

for i = 1, #items do
local rec = items[i]
local card = scroll:Add("DPanel")
card:Dock(TOP)
card:SetTall(S(168))
card:DockMargin(0, 0, 0, S(10))
card:DockPadding(S(16), S(12), S(16), S(12))
card.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 2, C.surface)
R.Outline(0, 0, w, h, 2, colAlertBorder, 1)
end

local titleText = string.format("%s  →  %s", rec.staffName, rec.targetName)
local dateText = formatDate(rec.createdAt)
local reason = "Motif : " .. (Karma.Reasons[rec.reasonId] or "?")
local detailText = rec.note ~= "" and (reason .. "  ·  " .. rec.note) or reason
local datesStr = "Historique binôme (30 j) : "

for j = 1, #rec.pairDates do
local d = rec.pairDates[j]
local sep = j > 1 and ", " or ""
datesStr = datesStr .. sep .. os.date("%d/%m %H:%M", d.createdAt)
.. " (" .. (STATUS_LABELS[d.status] or "?") .. ")"
end

local info = vgui.Create("DPanel", card)
info:Dock(TOP)
info:SetTall(S(78))
info:SetPaintBackground(false)
info.Paint = function(_, w, _)
local titleFit = MRPUI.FitText(titleText, MRPUI.Font("action"), w - S(180))
local detailFit = MRPUI.FitText(detailText, MRPUI.Font("meta"), w)
local datesFit = MRPUI.FitText(datesStr, MRPUI.Font("meta"), w)
MRPUI.DrawText(titleFit, "action", 0, S(14), C.text, 0, 1)
MRPUI.DrawText(dateText, "meta", w, S(14), C.muted, 2, 1)
MRPUI.DrawText(detailFit, "meta", 0, S(38), C.text, 0, 1)
MRPUI.DrawText(datesFit, "meta", 0, S(60), C.warning or colFallbackWarning, 0, 1)
end

local actionBar = vgui.Create("DPanel", card)
actionBar:Dock(BOTTOM)
actionBar:SetTall(S(40))
actionBar:SetPaintBackground(false)

if not rec.canDecide then
local lockLbl = vgui.Create("DPanel", actionBar)
lockLbl:Dock(FILL)
lockLbl:SetPaintBackground(false)
lockLbl.Paint = function(_, _, h)
local msg = "Validation impossible par l'émetteur (superadmin distinct requis)."
MRPUI.DrawText(msg, "meta", 0, math.floor(h * 0.5), C.danger or colFallbackDanger, 0, 1)
end
else
local justWrap = UI.TextEntry(actionBar)
justWrap:Dock(FILL)
justWrap:DockMargin(0, 0, S(8), 0)
local justEntry = justWrap.Entry
justEntry:SetPlaceholderText("Justification obligatoire (2 à 160 car.)...")

local function sendDecision(approve)
if submittingId ~= nil then return end

local text = string.sub(string.Trim(justEntry:GetValue() or ""), 1, Karma.MAX_NOTE_LEN)

if #text < 2 then
MRPUI.Toast("warning", "Audit Karma", "Saisissez une justification (2 à 160 car.).", 4)
return
end

submittingId = rec.id
net.Start(Karma.NET_NAME)
net.WriteUInt(Karma.ACT_AUDIT_DECIDE, Karma.ACTION_BITS)
net.WriteUInt(rec.id, 32)
net.WriteBool(approve)
net.WriteString(text)
net.SendToServer()
end

local rejectBtn = makeFlatButton(actionBar, "Refuser", function()
sendDecision(false)
end, "danger")
rejectBtn:Dock(RIGHT)
rejectBtn:SetWide(S(110))
rejectBtn:DockMargin(S(8), 0, 0, 0)

local approveBtn = makeFlatButton(actionBar, "Valider", function()
sendDecision(true)
end, "primary")
approveBtn:Dock(RIGHT)
approveBtn:SetWide(S(110))
end
end
end

root.onAuditList = function(items)
submittingId = nil
renderAudit(items)
end

root.onAuditDecide = function(ok, _, message)
submittingId = nil
MRPUI.Toast(ok and "success" or "warning", "Audit Karma", message, 4)

if ok then requestAuditList() end
end

requestAuditList()

return root
end

local function readPerksPayload()
local count = net.ReadUInt(4)
local byTier = {}

for _ = 1, count do
local tier = net.ReadUInt(3)
byTier[tier] = {
tier = tier,
name = net.ReadString(),
condition = net.ReadString(),
base = net.ReadString(),
perk = net.ReadString(),
}
end

return byTier
end

local NET_HANDLERS = {
[Karma.ACT_RECOMMEND] = function()
local ok = net.ReadBool()
local msg = net.ReadString()

if IsValid(recModal) and recModal.onRecommendReply then
recModal.onRecommendReply(ok, msg)
end
end,

[Karma.ACT_LIST_PLAYERS] = function()
local totalPending = net.ReadUInt(16)
local count = net.ReadUInt(8)
local rows = {}

for i = 1, count do
rows[i] = {
sid64 = net.ReadString(),
name = net.ReadString(),
isOnline = net.ReadBool(),
tier = net.ReadUInt(3),
voteWeight = net.ReadFloat(),
warns90d = net.ReadUInt(16),
bans90d = net.ReadUInt(16),
activeBans = net.ReadUInt(8),
distinctStaff90d = net.ReadUInt(16),
totalRecs90d = net.ReadUInt(16),
pendingAuditCount = net.ReadUInt(16),
}
end

if IsValid(activeKarmaView) and activeKarmaView.onPlayersList then
activeKarmaView.onPlayersList(totalPending, rows)
end
end,

[Karma.ACT_PLAYER_DETAIL] = function()
local detail = {
sid64 = net.ReadString(),
name = net.ReadString(),
isOnline = net.ReadBool(),
tier = net.ReadUInt(3),
voteWeight = net.ReadFloat(),
warns90d = net.ReadUInt(16),
bans90d = net.ReadUInt(16),
activeBans = net.ReadUInt(8),
distinctStaff90d = net.ReadUInt(16),
pendingAuditCount = net.ReadUInt(16),
antiCronyPairs = {},
recs = {},
}
local pairCount = net.ReadUInt(4)

for i = 1, pairCount do
detail.antiCronyPairs[i] = {
staffName = net.ReadString(),
count = net.ReadUInt(8),
hasPending = net.ReadBool(),
}
end

local recCount = net.ReadUInt(8)

for i = 1, recCount do
detail.recs[i] = {
id = net.ReadUInt(32),
staffSid64 = net.ReadString(),
staffName = net.ReadString(),
reasonId = net.ReadUInt(3),
note = net.ReadString(),
status = net.ReadUInt(2),
createdAt = net.ReadUInt(32),
auditByName = net.ReadString(),
auditNote = net.ReadString(),
auditedAt = net.ReadUInt(32),
}
end

detail.perksByTier = readPerksPayload()

if IsValid(activeKarmaView) and activeKarmaView.onPlayerDetail then
activeKarmaView.onPlayerDetail(detail)
end
end,

[Karma.ACT_AUDIT_LIST] = function()
local count = net.ReadUInt(8)
local items = {}

for i = 1, count do
local item = {
id = net.ReadUInt(32),
targetSid64 = net.ReadString(),
targetName = net.ReadString(),
staffSid64 = net.ReadString(),
staffName = net.ReadString(),
reasonId = net.ReadUInt(3),
note = net.ReadString(),
createdAt = net.ReadUInt(32),
canDecide = net.ReadBool(),
pairDates = {},
}
local dateCount = net.ReadUInt(3)

for j = 1, dateCount do
item.pairDates[j] = {
createdAt = net.ReadUInt(32),
status = net.ReadUInt(2),
}
end

items[i] = item
end

if IsValid(activeAuditView) and activeAuditView.onAuditList then
activeAuditView.onAuditList(items)
end
end,

[Karma.ACT_AUDIT_DECIDE] = function()
local ok = net.ReadBool()
local recId = net.ReadUInt(32)
local msg = net.ReadString()

if IsValid(activeAuditView) and activeAuditView.onAuditDecide then
activeAuditView.onAuditDecide(ok, recId, msg)
end
end,

[Karma.ACT_PERKS_LIST] = function()
local perksByTier = readPerksPayload()

if IsValid(activePerksView) and activePerksView.onPerksList then
activePerksView.onPerksList(perksByTier)
end
end,
}

net.Receive(Karma.NET_NAME, function()
local action = net.ReadUInt(Karma.ACTION_BITS)
local handler = NET_HANDLERS[action]

if not handler then return end

handler()
end)

