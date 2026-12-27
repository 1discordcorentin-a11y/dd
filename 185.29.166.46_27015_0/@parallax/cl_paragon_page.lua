-- oink.industries
-- lua source: @parallax/cl_paragon_page.lua



if not CLIENT then return end

local bitBand   = bit.band
local mathFloor = math.floor
local mathCeil  = math.ceil
local mathAbs   = math.abs
local mathMax   = math.max
local mathMin   = math.min

local AUTO_REFRESH_TIMER = "Parallax.DashAutoRefresh"

local FLAG_ALIVE          = 1
local FLAG_EXEMPT         = 2
local FLAG_NOCLIP         = 4
local FLAG_VEHICLE        = 8
local FLAG_REMOTE_VIEW    = 16
local FLAG_THIRD_PERSON   = 32
local FLAG_RECENTLY_FIRED = 64

local dashData = {
loaded         = false,
version        = "2.0.0",
antiesp        = false,
hideTeams      = false,
exemptAdmins   = false,
traceReady     = false,
traceBackend   = "",
demoActive     = false,
demoScenario   = 0,
hz             = 15,
proximity      = 280,
maxRange       = 4500,
fov            = 68,
peekLead       = 0.14,
spottedGrace   = 0.70,
firedGrace     = 1.25,
padding        = 4,
maxPairs       = 384,
espSteps       = 0,
espPairs       = 0,
espRays        = 0,
espDeltas      = 0,
espHidden      = 0,
espLastUs      = 0,
espAvgUs       = 0,
espMaxUs       = 0,
players        = {},
playersByIndex = {},
}

local activeRefreshFn = nil
local lastActionAt = 0


local function buildGraphitePalette(source)
local p = istable(source) and source or {}
local srcTones = istable(p.tones) and p.tones or {}
local function toneOf(name, bg, fg, border)
local t = istable(srcTones[name]) and srcTones[name] or {}
return {
bg     = t.bg or bg,
fg     = t.fg or fg,
border = t.border or border,
}
end

return {
window         = p.window or Color(24, 26, 29, 240),
sidebar        = p.sidebar or Color(16, 17, 19, 255),
content        = p.content or Color(26, 28, 31, 255),
tableBg        = p.tableBg or Color(22, 24, 27, 255),
tableHeader    = p.tableHeader or Color(34, 37, 41, 255),
panel          = p.panel or Color(33, 36, 40, 255),
panelRaised    = p.panelRaised or Color(41, 44, 48, 255),
panelSubtle    = p.panelSubtle or Color(30, 33, 37, 255),
input          = p.input or Color(20, 22, 24, 245),
accent         = p.accent or Color(209, 210, 208, 255),
accentHover    = p.accentHover or Color(230, 231, 229, 255),
onAccent       = p.onAccent or Color(16, 17, 19, 255),
selectedBg     = p.selectedBg or Color(46, 50, 56, 235),
selectedBorder = p.selectedBorder or Color(122, 126, 132, 165),
hoverBg        = p.hoverBg or Color(255, 255, 255, 12),
pressedBg      = p.pressedBg or Color(0, 0, 0, 56),
border         = p.border or Color(235, 240, 255, 22),
divider        = p.divider or Color(255, 255, 255, 16),
pillBg         = p.pillBg or Color(38, 41, 46, 255),
dim            = p.dim or Color(118, 122, 128, 255),
dangerHover    = p.dangerHover or Color(82, 50, 52, 240),
text           = p.text or Color(241, 240, 234, 255),
muted          = p.muted or Color(166, 169, 174, 255),
disabled       = p.disabled or Color(104, 109, 112, 255),
transparent    = p.transparent or Color(0, 0, 0, 0),
tones          = {
neutral = toneOf("neutral", Color(45, 49, 55, 220), Color(188, 191, 196, 255), Color(255, 255, 255, 28)),
info    = toneOf("info", Color(42, 52, 62, 220), Color(155, 181, 204, 255), Color(155, 181, 204, 62)),
warning = toneOf("warning", Color(64, 54, 34, 220), Color(231, 197, 114, 255), Color(231, 197, 114, 64)),
danger  = toneOf("danger", Color(63, 41, 42, 230), Color(237, 143, 131, 255), Color(237, 143, 131, 68)),
success = toneOf("success", Color(36, 52, 42, 220), Color(165, 197, 172, 255), Color(165, 197, 172, 64)),
},
}
end

local function makeFontResolver(Controls, UI)
return function(role)
local key = role or "body14"
if istable(Controls) and isfunction(Controls.Font) then
return Controls.Font(key)
end
if istable(UI) and isfunction(UI.GetFont) then
return UI.GetFont(key)
end
return "DermaDefault"
end
end

local function hasIcon(UI, name)
return istable(UI) and isfunction(UI.Icon) and istable(UI.Icons) and UI.Icons[name] ~= nil
end

local function drawIconSafe(UI, name, x, y, size, color)
if hasIcon(UI, name) then
UI.Icon(name, x, y, size, color)
return true
end
return false
end

local function makeSurface(parent, radius, fillColor, ctx)
local Controls, UI, S, G = ctx.Controls, ctx.UI, ctx.S, ctx.G
local rad = radius or 8
local bg = fillColor or G.panelSubtle
if isfunction(Controls.Surface) then
return Controls.Surface(parent, rad, bg)
end
local panel = vgui.Create("DPanel", parent)
panel.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(rad), bg)
UI.Renderer.Outline(0, 0, w, h, S(rad), G.border)
end
return panel
end

local function makeSectionHeading(parent, text, topMargin, bottomMargin, ctx)
local lbl = ctx.Controls.Label(parent, string.upper(text), "metaStrong12")
lbl:SetTextColor(ctx.G.dim)
lbl:SetWrap(false)
lbl:SetTall(ctx.S(20))
lbl:Dock(TOP)
lbl:DockMargin(ctx.S(2), ctx.S(topMargin or 0), 0, ctx.S(bottomMargin or 6))
return lbl
end

local function truncateText(text, font, maxW)
local s = tostring(text or "")
if maxW <= 8 or not surface or not isfunction(surface.SetFont) or not isfunction(surface.GetTextSize) then
return s
end
surface.SetFont(font)
if surface.GetTextSize(s) <= maxW then return s end
local ellipsis = "..."
local ellW = surface.GetTextSize(ellipsis)
if ellW >= maxW then return ellipsis end
local lo, hi = 0, #s
while lo < hi do
local mid = mathCeil((lo + hi) / 2)
if surface.GetTextSize(string.sub(s, 1, mid)) + ellW <= maxW then
lo = mid
else
hi = mid - 1
end
end
return string.sub(s, 1, lo) .. ellipsis
end

local function hasFlag(flags, mask)
return bitBand(flags or 0, mask) ~= 0
end

local function formatCompactInt(n)
local v = mathFloor(tonumber(n) or 0)
if v >= 1000000 then
return string.format("%.1fM", v / 1000000)
end
if v >= 100000 then
return string.format("%.0fk", v / 1000)
end
if v >= 1000 then
return string.format("%d %03d", mathFloor(v / 1000), v % 1000)
end
return tostring(v)
end

local function formatPerfValue(us)
local v = tonumber(us) or 0
if v >= 1000 then
return string.format("%.2f ms", v / 1000)
end
return string.format("%.1f µs", v)
end

local function resolvePlayerLabel(entIndex)
local cached = dashData.playersByIndex[entIndex]
if cached then
return cached.nick, cached.steamId, true
end
local ent = Entity(entIndex)
if IsValid(ent) and ent:IsPlayer() then
local sid = ent:IsBot() and "BOT" or (ent:SteamID() or "")
return ent:Nick(), sid, false
end
return "Joueur #" .. tostring(entIndex), "#" .. tostring(entIndex), false
end

local function notifyUser(ok, message)
if istable(Paragon) and isfunction(Paragon.Notify) then
Paragon.Notify(ok, message)
return
end
if istable(chat) and isfunction(chat.AddText) then
chat.AddText(Color(209, 210, 208), "[Parallax] ", Color(241, 240, 234), tostring(message or ""))
end
end



local function canViewParallaxPage(state)
if not istable(state) then return false end
if state.canViewParallax ~= nil then
return state.canViewParallax == true
end
if state.configure ~= true then return false end

local lp = isfunction(LocalPlayer) and LocalPlayer() or nil
if istable(Paragon) and isfunction(Paragon.CanViewParallax) then
return Paragon.CanViewParallax(lp) == true
end
if IsValid(lp) and istable(CAMI) and isfunction(CAMI.GetPrivilege)
and isfunction(CAMI.PlayerHasAccess) and CAMI.GetPrivilege("parallax.manage") ~= nil then
local allowed = false
CAMI.PlayerHasAccess(lp, "parallax.manage", function(hasAccess)
allowed = hasAccess == true
end)
return allowed
end
if IsValid(lp) and isfunction(lp.GetUserGroup) and istable(state.permissions) then
local grp = lp:GetUserGroup()
if isstring(grp) and grp ~= "" and grp ~= "superadmin" then
for i = 1, #state.permissions do
local perm = state.permissions[i]
if istable(perm) and perm.id == "cami:parallax.manage" and istable(perm.ranks) then
return perm.ranks[grp] == true
end
end
end
end
if IsValid(lp) and isfunction(lp.IsSuperAdmin) then
return lp:IsSuperAdmin() == true
end
return true
end

local function requestRefresh()
if util.NetworkStringToID("Parallax.DashReq") == 0 then return end
net.Start("Parallax.DashReq")
net.SendToServer()
end

local function sendAction(action, writer)
if util.NetworkStringToID("Parallax.DashAction") == 0 then return end
lastActionAt = RealTime()
net.Start("Parallax.DashAction")
net.WriteString(action)
if isfunction(writer) then writer() end
net.SendToServer()
end

net.Receive("Parallax.DashData", function()
dashData.loaded       = true
dashData.version      = net.ReadString()
dashData.antiesp      = net.ReadBool()
dashData.hideTeams    = net.ReadBool()
dashData.exemptAdmins = net.ReadBool()
dashData.traceReady   = net.ReadBool()
dashData.traceBackend = net.ReadString()

dashData.demoActive   = net.ReadBool()
dashData.demoScenario = net.ReadUInt(8)

dashData.hz           = net.ReadFloat()
dashData.proximity    = net.ReadFloat()
dashData.maxRange     = net.ReadFloat()
dashData.fov          = net.ReadFloat()
dashData.peekLead     = net.ReadFloat()
dashData.spottedGrace = net.ReadFloat()
dashData.firedGrace   = net.ReadFloat()
dashData.padding      = net.ReadFloat()
dashData.maxPairs     = net.ReadUInt(16)

dashData.espSteps     = net.ReadUInt(32)
dashData.espPairs     = net.ReadUInt(32)
dashData.espRays      = net.ReadUInt(32)
dashData.espDeltas    = net.ReadUInt(32)
dashData.espHidden    = net.ReadUInt(16)
dashData.espLastUs    = net.ReadFloat()
dashData.espAvgUs     = net.ReadFloat()
dashData.espMaxUs     = net.ReadFloat()

local pCount = net.ReadUInt(8)
local players = {}
local byIndex = {}
for i = 1, pCount do
local p = {
entIndex        = net.ReadUInt(16),
nick            = net.ReadString(),
steamId         = net.ReadString(),
teamId          = net.ReadUInt(16),
stateFlags      = net.ReadUInt(8),
hidingCount     = net.ReadUInt(16),
hiddenFromCount = net.ReadUInt(16),
hidingList      = {},
hiddenFromList  = {},
}
local hCount = net.ReadUInt(8)
for j = 1, hCount do
p.hidingList[j] = net.ReadUInt(16)
end
local hfCount = net.ReadUInt(8)
for j = 1, hfCount do
p.hiddenFromList[j] = net.ReadUInt(16)
end
players[i] = p
byIndex[p.entIndex] = p
end

table.sort(players, function(a, b)
local sa = a.hidingCount + a.hiddenFromCount
local sb = b.hidingCount + b.hiddenFromCount
if sa ~= sb then return sa > sb end
return a.nick < b.nick
end)

dashData.players = players
dashData.playersByIndex = byIndex

if isfunction(activeRefreshFn) then
activeRefreshFn()
end
end)

local SETTING_GROUPS = {
{
title = "Cadence & Budget",
items = {
{
key = "hz",
field = "hz",
label = "Fréquence Hz",
hint = "Cadence d'évaluation Anti-ESP serveur (5 à 30 Hz).",
min = 5,
max = 30,
step = 1,
isInt = false,
format = function(v) return string.format("%.0f Hz", v) end,
presets = {
{ label = "10", value = 10 },
{ label = "15", value = 15 },
{ label = "20", value = 20 },
{ label = "30", value = 30 },
},
},
{
key = "max_pairs",
field = "maxPairs",
label = "Budget paires / step",
hint = "Paires max tracées par itération (scheduler 3 niveaux).",
min = 32,
max = 2048,
step = 64,
isInt = true,
format = function(v) return string.format("%d", mathFloor(v + 0.5)) end,
presets = {
{ label = "192", value = 192 },
{ label = "384", value = 384 },
{ label = "768", value = 768 },
},
},
},
},
{
title = "Portées & Champ de vision",
items = {
{
key = "proximity",
field = "proximity",
label = "Proximité CQC (u)",
hint = "Rayon toujours transmis (bruits de pas et CQC).",
min = 0,
max = 1000,
step = 20,
isInt = false,
format = function(v) return string.format("%.0f u", v) end,
presets = {
{ label = "180", value = 180 },
{ label = "280", value = 280 },
{ label = "400", value = 400 },
},
},
{
key = "max_range",
field = "maxRange",
label = "Portée max PVS (u)",
hint = "Au-delà, le PVS moteur reste prioritaire (snipers).",
min = 500,
max = 16000,
step = 500,
isInt = false,
format = function(v) return string.format("%.0f u", v) end,
presets = {
{ label = "2500", value = 2500 },
{ label = "4500", value = 4500 },
{ label = "8000", value = 8000 },
},
},
{
key = "fov",
field = "fov",
label = "Cône FOV (°)",
hint = "Demi-angle horizontal (cône total = 2 × demi-angle).",
min = 45,
max = 179,
step = 2,
isInt = false,
format = function(v) return string.format("%.0f° (cône %.0f°)", v, v * 2) end,
presets = {
{ label = "60°", value = 60 },
{ label = "68°", value = 68 },
{ label = "90°", value = 90 },
},
},
{
key = "padding",
field = "padding",
label = "Marge playermodel (u)",
hint = "Marge de sécurité autour de la boîte visuelle.",
min = 0,
max = 16,
step = 1,
isInt = false,
format = function(v) return string.format("%.0f u", v) end,
presets = {
{ label = "2", value = 2 },
{ label = "4", value = 4 },
{ label = "8", value = 8 },
},
},
},
},
{
title = "Prédiction & Fenêtres de grâce",
items = {
{
key = "peek_lead",
field = "peekLead",
label = "Prédiction peek (ms)",
hint = "Anticipation de la vélocité cible en sortie de coin.",
min = 0,
max = 0.5,
step = 0.02,
isInt = false,
format = function(v) return string.format("%.0f ms", v * 1000) end,
presets = {
{ label = "80", value = 0.08 },
{ label = "140", value = 0.14 },
{ label = "220", value = 0.22 },
},
},
{
key = "spotted_grace",
field = "spottedGrace",
label = "Grâce perte de vue (ms)",
hint = "Maintien de visibilité après passage à couvert.",
min = 0,
max = 3.0,
step = 0.05,
isInt = false,
format = function(v) return string.format("%.0f ms", v * 1000) end,
presets = {
{ label = "400", value = 0.40 },
{ label = "700", value = 0.70 },
{ label = "1200", value = 1.20 },
},
},
{
key = "fired_grace",
field = "firedGrace",
label = "Révélation tir (ms)",
hint = "Révélation après coup de feu, lampe ou projectile.",
min = 0,
max = 5.0,
step = 0.10,
isInt = false,
format = function(v) return string.format("%.0f ms", v * 1000) end,
presets = {
{ label = "750", value = 0.75 },
{ label = "1250", value = 1.25 },
{ label = "2000", value = 2.00 },
},
},
},
},
}

local LAB_SCENARIOS = {
{
id = 1,
title = "Mur solide",
desc = "Bot derrière un mur plein : vérifie l'occultation pure (entité DORMANT).",
},
{
id = 2,
title = "Peek coin (140 ms)",
desc = "Allers-retours au coin de mur : révélation anticipée et zéro clignotement.",
},
{
id = 3,
title = "Proximité CQC (< 280 u)",
desc = "Approche puis recul derrière le mur : transmis sous 280 u, occulté au-delà.",
},
{
id = 4,
title = "Tir armé (1,25 s)",
desc = "Bot armé masqué au silence (arme incluse), révélé exactement 1,25 s au tir.",
},
{
id = 5,
title = "Frustum dans le dos",
desc = "Un bot visible devant, un second derrière le cône FOV occulté jusqu'à rotation.",
},
{
id = 6,
title = "Accroupi vs debout",
desc = "Hitbox dynamique face à un muret : debout (64 u) visible, accroupi (28 u) caché.",
},
{
id = 7,
title = "Sniper longue portée",
desc = "Cible en champ libre au-delà de max_range : laissée au PVS moteur.",
},
}

local function makePresetChip(parent, labelText, active, ctx, onClick)
local UI, S, G, F = ctx.UI, ctx.S, ctx.G, ctx.Font
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn.m_bSelected = active
btn.Paint = function(self, w, h)
local st = UI.State(self)
local bg = G.pillBg
local bd = G.border
local fg = G.muted
if active then
bg = G.selectedBg
bd = G.selectedBorder
fg = G.text
elseif st == "pressed" then
bg = G.pressedBg
fg = G.text
elseif st == "hover" then
bg = G.panelRaised
fg = G.text
end
UI.Renderer.Rect(0, 0, w, h, S(6), bg)
UI.Renderer.Outline(0, 0, w, h, S(6), bd)
draw.SimpleText(labelText, F("metaStrong12"), w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
btn.DoClick = onClick
return btn
end

local function makeStepButton(parent, tooltip, iconName, fallbackGlyph, enabled, ctx, onClick)
local Controls, UI, S, G, F = ctx.Controls, ctx.UI, ctx.S, ctx.G, ctx.Font
local btn
if isfunction(Controls.IconButton) and hasIcon(UI, iconName) then
btn = Controls.IconButton(parent, tooltip, iconName, function()
if enabled and isfunction(onClick) then onClick() end
end)
if isfunction(btn.SetEnabled) then btn:SetEnabled(enabled) end
btn.Paint = function(self, w, h)
local st = UI.State(self)
local fill = G.panelRaised
local outline = G.border
if st == "disabled" or not enabled then
fill = G.input
outline = G.divider
elseif st == "pressed" then
fill = G.pressedBg
elseif st == "hover" then
fill = G.selectedBg
outline = G.selectedBorder
end
UI.Renderer.Rect(0, 0, w, h, S(8), fill)
UI.Renderer.Outline(0, 0, w, h, S(8), outline)
end
btn.PaintOver = function(self, w, h)
local st = UI.State(self)
local col = (st == "disabled" or not enabled) and G.disabled or (st == "hover" and G.text or G.muted)
local sz = mathMax(1, mathMin(S(14), h - S(10)))
UI.Icon(iconName, mathFloor((w - sz) / 2), mathFloor((h - sz) / 2), sz, col)
end
return btn
end

btn = vgui.Create("DButton", parent)
btn:SetText("")
if isfunction(btn.SetTooltip) then btn:SetTooltip(tooltip) end
if isfunction(btn.SetEnabled) then btn:SetEnabled(enabled) end
btn.Paint = function(self, w, h)
local st = UI.State(self)
local bg = (st == "disabled" or not enabled) and G.input
or (st == "pressed" and G.pressedBg or (st == "hover" and G.selectedBg or G.panelRaised))
local bd = (st == "disabled" or not enabled) and G.divider
or (st == "hover" and G.selectedBorder or G.border)
local fg = (st == "disabled" or not enabled) and G.disabled or G.text
UI.Renderer.Rect(0, 0, w, h, S(8), bg)
UI.Renderer.Outline(0, 0, w, h, S(8), bd)
draw.SimpleText(fallbackGlyph, F("metaStrong12"), w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
btn.DoClick = function()
if enabled and isfunction(onClick) then onClick() end
end
return btn
end

local function makeMetricCard(parent, titleText, valueText, subText, iconName, valueColor, ctx)
local Controls, UI, S, G = ctx.Controls, ctx.UI, ctx.S, ctx.G
local cell = makeSurface(parent, 8, G.panelSubtle, ctx)
cell:DockPadding(S(14), S(10), S(14), S(10))

local top = vgui.Create("DPanel", cell)
top:Dock(TOP)
top:SetTall(S(18))
top:SetPaintBackground(false)
local iconPad = hasIcon(UI, iconName) and S(18) or 0
top.Paint = function(_, _, h)
if iconPad > 0 then
local sz = S(13)
drawIconSafe(UI, iconName, 0, mathFloor((h - sz) / 2), sz, G.dim)
end
end

local cap = Controls.Label(top, titleText, "meta12")
cap:SetTextColor(G.muted)
cap:SetWrap(false)
cap:Dock(FILL)
cap:DockMargin(iconPad, 0, 0, 0)

local val = Controls.Label(cell, valueText, "title")
val:SetTextColor(valueColor or G.text)
val:SetWrap(false)
val:SetTall(S(26))
val:Dock(TOP)
val:DockMargin(0, S(2), 0, 0)

local sub = Controls.Label(cell, subText, "meta12")
sub:SetTextColor(G.dim)
sub:SetWrap(false)
sub:SetTall(S(16))
sub:Dock(TOP)
return cell
end

local function emptyOcclusionReason(target, isHidingList)
if not dashData.antiesp then
return "L'Anti-ESP est désactivé — toutes les entités sont transmises par le PVS moteur."
end
if not dashData.traceReady then
return "Traceur natif indisponible — mode fail-open actif (aucune occultation)."
end
if #dashData.players < 2 then
return "Moins de 2 joueurs connectés — aucune paire à évaluer."
end
local f = target.stateFlags
if not hasFlag(f, FLAG_ALIVE) then
return isHidingList
and "Joueur mort / spectateur — aucune cible n'est masquée pour lui."
or "Joueur mort — non occulté pour les autres joueurs."
end
if isHidingList then
if hasFlag(f, FLAG_EXEMPT) then
return "Joueur exempté — toutes les cibles restent visibles pour lui."
end
if hasFlag(f, FLAG_NOCLIP) then
return "En noclip / observateur — aucune cible n'est masquée pour lui."
end
if hasFlag(f, FLAG_VEHICLE) then
return "Dans un véhicule — toutes les cibles restent visibles ou exemptées."
end
return "Aucune cible masquée : joueurs en ligne de vue, à portée CQC ou hors portée max."
end
if hasFlag(f, FLAG_RECENTLY_FIRED) then
return "Tir / lampe / projectile récent — révélé temporairement (grâce tir active)."
end
if hasFlag(f, FLAG_EXEMPT) then
return "Joueur exempté — actuellement visible par les autres joueurs."
end
return "Visible par tous les joueurs (ligne de vue dégagée, CQC, coéquipiers ou grâce active)."
end

local function renderOcclusionTable(body, opts, ctx)
local Controls, UI, S, G, F = ctx.Controls, ctx.UI, ctx.S, ctx.G, ctx.Font
local totalCount = opts.totalCount
local idList = opts.idList
local infoStyle = G.tones.info

local frame = makeSurface(body, 8, G.tableBg, ctx)
frame:Dock(TOP)
frame:DockMargin(0, S(6), 0, S(10))


local hdr = vgui.Create("DPanel", frame)
hdr:Dock(TOP)
hdr:SetTall(S(30))
hdr.Paint = function(_, w, h)
UI.Renderer.Rect(1, 1, mathMax(1, w - 2), mathMax(1, h - 1), S(7), G.tableHeader)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, h - 1, w, 1)

local tx = S(12)
if drawIconSafe(UI, opts.icon, S(12), mathFloor((h - S(13)) / 2), S(13), G.dim) then
tx = S(30)
end
draw.SimpleText(string.upper(opts.header), F("metaStrong12"), tx, h / 2,
G.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local cntTxt = tostring(totalCount)
local pw, ph = S(28), S(18)
local px, py = w - pw - S(10), mathFloor((h - ph) / 2)
local pBg = totalCount > 0 and infoStyle.bg or G.pillBg
local pFg = totalCount > 0 and infoStyle.fg or G.muted
UI.Renderer.Rect(px, py, pw, ph, S(5), pBg)
draw.SimpleText(cntTxt, F("metaStrong12"), px + pw / 2, py + ph / 2,
pFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

if totalCount == 0 then
local emptyWrap = vgui.Create("DPanel", frame)
emptyWrap:Dock(TOP)
emptyWrap:DockPadding(S(14), S(12), S(14), S(12))
emptyWrap:SetPaintBackground(false)

local lbl = Controls.Label(emptyWrap, opts.emptyMsg, "meta12")
lbl:SetTextColor(G.muted)
lbl:SetWrap(true)
lbl:SetAutoStretchVertical(true)
lbl:Dock(TOP)

emptyWrap.PerformLayout = function(self)
lbl:SizeToContentsY()
local eh = S(24) + lbl:GetTall()
self:SetTall(eh)
frame:SetTall(S(30) + eh)
end
emptyWrap:SetTall(S(44))
frame:SetTall(S(74))
return
end

local rowH = S(42)
local totalH = S(30)
for i = 1, #idList do
local entIdx = idList[i]
local nick, sid, inSnapshot = resolvePlayerLabel(entIdx)
local isLast = (i == #idList) and (totalCount <= #idList)
local row = vgui.Create("DButton", frame)
row:Dock(TOP)
row:SetTall(rowH)
row:SetText("")
if isfunction(row.SetTooltip) then
row:SetTooltip(string.format("%s (%s · #%d)", nick, sid, entIdx))
end
local metaText = string.format("%s · #%d", sid, entIdx)
row.Paint = function(self, w, h)
local st = UI.State(self)
if inSnapshot and st == "pressed" then
UI.Renderer.Rect(S(4), S(2), mathMax(1, w - S(8)), mathMax(1, h - S(4)), S(6), G.pressedBg)
elseif inSnapshot and st == "hover" then
UI.Renderer.Rect(S(4), S(2), mathMax(1, w - S(8)), mathMax(1, h - S(4)), S(6), G.hoverBg)
end
if not isLast then
surface.SetDrawColor(G.divider)
surface.DrawRect(S(12), h - 1, mathMax(1, w - S(24)), 1)
end

local bw, bh = S(78), S(22)
local bx, by = w - bw - S(12), mathFloor((h - bh) / 2)
UI.Renderer.Rect(bx, by, bw, bh, S(6), infoStyle.bg)
draw.SimpleText(opts.pillText, F("metaStrong12"), bx + bw / 2, by + bh / 2,
infoStyle.fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local maxTextW = mathMax(40, bx - S(22))
local bodyFont = F("body14")
local metaFont = F("meta12")
draw.SimpleText(truncateText(nick, bodyFont, maxTextW), bodyFont, S(12), mathFloor(h / 2) - S(8),
G.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(truncateText(metaText, metaFont, maxTextW),
metaFont, S(12), mathFloor(h / 2) + S(8), G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
row.DoClick = function()
if inSnapshot and isfunction(opts.onPick) then
opts.onPick(entIdx)
end
end
totalH = totalH + rowH
end

if totalCount > #idList then
local hiddenMore = totalCount - #idList
local foot = vgui.Create("DPanel", frame)
foot:Dock(TOP)
foot:SetTall(S(28))
foot:DockPadding(S(12), S(4), S(12), S(4))
foot:SetPaintBackground(false)
local note = Controls.Label(foot,
string.format("+ %d autre(s) entrée(s) tronquée(s) (budget réseau 58 Ko).", hiddenMore), "meta12")
note:SetTextColor(G.dim)
note:SetWrap(false)
note:Dock(FILL)
totalH = totalH + S(28)
end

frame:SetTall(totalH + S(2))
end

local function renderSettingRow(card, spec, showDivider, ctx, onStep)
local Controls, UI, S, G, F = ctx.Controls, ctx.UI, ctx.S, ctx.G, ctx.Font
local curVal = tonumber(dashData[spec.field]) or spec.min
local rowH = spec.presets and S(72) or S(52)
local eps = spec.isInt and 0.1 or (spec.step * 0.05)

local row = vgui.Create("DPanel", card)
row:Dock(TOP)
row:SetTall(rowH)
row:DockPadding(0, S(9), 0, S(9))
row.Paint = function(_, w, h)
if showDivider then
surface.SetDrawColor(G.divider)
surface.DrawRect(0, h - 1, w, 1)
end
end


local stepper = vgui.Create("DPanel", row)
stepper:Dock(RIGHT)
stepper:SetWide(S(194))
stepper:SetPaintBackground(false)

local canDec = curVal > (spec.min + eps)
local canInc = curVal < (spec.max - eps)
local btnMinus = makeStepButton(stepper, "Diminuer " .. spec.label, "minus", "-", canDec, ctx, function()
onStep(spec, curVal - spec.step)
end)
local btnPlus = makeStepButton(stepper, "Augmenter " .. spec.label, "plus", "+", canInc, ctx, function()
onStep(spec, curVal + spec.step)
end)
local valBox = vgui.Create("DPanel", stepper)
valBox.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)
draw.SimpleText(spec.format(curVal), F("metaStrong12"),
w / 2, h / 2, G.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
stepper.PerformLayout = function(_, w, h)
local bw, bh = S(30), S(30)
local y = mathFloor((h - bh) / 2)
local gap = S(5)
btnMinus:SetPos(0, y)
btnMinus:SetSize(bw, bh)
btnPlus:SetPos(w - bw, y)
btnPlus:SetSize(bw, bh)
valBox:SetPos(bw + gap, y)
valBox:SetSize(mathMax(1, w - (bw + gap) * 2), bh)
end


local info = vgui.Create("DPanel", row)
info:Dock(FILL)
info:DockMargin(0, 0, S(12), 0)
info:SetPaintBackground(false)

local nameLbl = Controls.Label(info, spec.label, "label14")
nameLbl:SetTextColor(G.text)
nameLbl:SetWrap(false)
nameLbl:SetTall(S(18))
nameLbl:Dock(TOP)

local hintLbl = Controls.Label(info, spec.hint, "meta12")
hintLbl:SetTextColor(G.muted)
hintLbl:SetWrap(false)
hintLbl:SetTall(S(16))
hintLbl:Dock(TOP)

if spec.presets then
local pRow = vgui.Create("DPanel", info)
pRow:Dock(TOP)
pRow:SetTall(S(20))
pRow:DockMargin(0, S(4), 0, 0)
pRow:SetPaintBackground(false)
for pIdx = 1, #spec.presets do
local pr = spec.presets[pIdx]
local isActive = mathAbs(curVal - pr.value) <= eps
local pb = makePresetChip(pRow, pr.label, isActive, ctx, function()
onStep(spec, pr.value)
end)
pb:Dock(LEFT)
pb:SetWide(S(46))
pb:DockMargin(0, 0, S(4), 0)
end
end

return rowH
end

local function buildPlayerRowSubtitle(p)
local f = p.stateFlags
local tag = nil
if hasFlag(f, FLAG_EXEMPT) then
tag = "Exempt"
elseif not hasFlag(f, FLAG_ALIVE) then
tag = "Mort"
elseif hasFlag(f, FLAG_NOCLIP) then
tag = "Noclip"
elseif hasFlag(f, FLAG_VEHICLE) then
tag = "Véhicule"
elseif hasFlag(f, FLAG_RECENTLY_FIRED) then
tag = "Tir récent"
end
if tag then
return string.format("%s · C:%d · M:%d", tag, p.hidingCount, p.hiddenFromCount)
end
return string.format("C:%d · M:%d", p.hidingCount, p.hiddenFromCount)
end

local function makeAvatarBox(parent, entIndex, sizePx, ctx)
local UI, S, G = ctx.UI, ctx.S, ctx.G
local plyEnt = Entity(entIndex)
if IsValid(plyEnt) and plyEnt:IsPlayer() and not plyEnt:IsBot() then
local av = vgui.Create("AvatarImage", parent)
av:SetSize(S(sizePx), S(sizePx))
av:SetPlayer(plyEnt, 64)
av:SetMouseInputEnabled(false)
return av
end

local botAv = vgui.Create("DPanel", parent)
botAv:SetSize(S(sizePx), S(sizePx))
botAv:SetMouseInputEnabled(false)
botAv.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(6), G.panelSubtle)
UI.Renderer.Outline(0, 0, w, h, S(6), G.border)
local isz = mathMax(S(12), mathFloor(sizePx * 0.45))
drawIconSafe(UI, "user", mathFloor((w - isz) / 2), mathFloor((h - isz) / 2), isz, G.dim)
end
return botAv
end

local function makePlayerRow(canvas, p, isSelected, isLast, ctx, onPick)
local UI, S, G, F = ctx.UI, ctx.S, ctx.G, ctx.Font
local row = vgui.Create("DButton", canvas)
row:Dock(TOP)
row:SetTall(S(50))
row:DockMargin(0, 0, 0, S(3))
row:SetText("")
row.m_bSelected = isSelected
if isfunction(row.SetTooltip) then
row:SetTooltip(string.format("%s\n%s\nCachés pour lui : %d · Invisible pour : %d",
p.nick, p.steamId, p.hidingCount, p.hiddenFromCount))
end

local av = makeAvatarBox(row, p.entIndex, 30, ctx)
av:SetPos(S(10), S(10))

local totalHidden = p.hidingCount + p.hiddenFromCount
local pillText = string.format("%d masq.", totalHidden)
local pillBg, pillFg = G.pillBg, G.muted
if hasFlag(p.stateFlags, FLAG_EXEMPT) then
pillBg, pillFg = G.tones.warning.bg, G.tones.warning.fg
elseif dashData.antiesp and totalHidden > 0 then
pillBg, pillFg = G.tones.info.bg, G.tones.info.fg
end
local subText = buildPlayerRowSubtitle(p)

row.Paint = function(self, w, h)
local st = UI.State(self)
if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "pressed" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.pressedBg)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.hoverBg)
end

if not self.m_bSelected and not isLast then
surface.SetDrawColor(G.divider)
surface.DrawRect(S(10), h - 1, mathMax(1, w - S(20)), 1)
end

local bw, bh = S(62), S(22)
local bx, by = w - bw - S(8), mathFloor((h - bh) / 2)
UI.Renderer.Rect(bx, by, bw, bh, S(6), pillBg)
draw.SimpleText(pillText, F("metaStrong12"), bx + bw / 2, by + bh / 2,
pillFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local tx = S(48)
local maxTextW = mathMax(32, bx - tx - S(8))
local bodyFont = F("body14")
local metaFont = F("meta12")
draw.SimpleText(truncateText(p.nick, bodyFont, maxTextW), bodyFont, tx, S(17),
self.m_bSelected and G.text or G.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(truncateText(subText, metaFont, maxTextW), metaFont, tx, S(34),
G.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
row.DoClick = function() onPick(p.entIndex) end
return row
end

local function makeStateBadges(body, flags, ctx)
local Controls, S = ctx.Controls, ctx.S
local defs = {
hasFlag(flags, FLAG_ALIVE)
and { text = "Vivant", tone = "success", minW = 64 }
or  { text = "Mort", tone = "danger", minW = 54 },
}
if hasFlag(flags, FLAG_EXEMPT) then defs[#defs + 1] = { text = "Exempt", tone = "warning", minW = 68 } end
if hasFlag(flags, FLAG_NOCLIP) then defs[#defs + 1] = { text = "Noclip / Obs.", tone = "info", minW = 96 } end
if hasFlag(flags, FLAG_VEHICLE) then defs[#defs + 1] = { text = "Véhicule", tone = "info", minW = 74 } end
if hasFlag(flags, FLAG_REMOTE_VIEW) then defs[#defs + 1] = { text = "Caméra distante", tone = "info", minW = 114 } end
if hasFlag(flags, FLAG_THIRD_PERSON) then defs[#defs + 1] = { text = "3e pers.", tone = "info", minW = 70 } end
if hasFlag(flags, FLAG_RECENTLY_FIRED) then defs[#defs + 1] = { text = "Tir récent", tone = "warning", minW = 80 } end

local wrap = vgui.Create("DPanel", body)
wrap:Dock(TOP)
wrap:SetTall(S(24))
wrap:DockMargin(0, 0, 0, S(14))
wrap:SetPaintBackground(false)

local panels = {}
for i = 1, #defs do
local def = defs[i]
local bp = Controls.Badge(wrap, def.text, def.tone)
local measured = isfunction(bp.GetWide) and bp:GetWide() or 0
bp._targetW = measured > 0 and measured or S(def.minW)
panels[i] = bp
end
wrap.PerformLayout = function(self, w)
local x, y = 0, 0
local gap = S(6)
local bh = S(24)
for i = 1, #panels do
local bp = panels[i]
local bw = bp._targetW
if x > 0 and x + bw > w then
x = 0
y = y + bh + gap
end
bp:SetPos(x, y)
bp:SetSize(bw, bh)
x = x + bw + gap
end
self:SetTall(y + bh)
end
end

local function renderOcclusionTab(body, target, ctx, onPick)
local Controls, UI, S, G = ctx.Controls, ctx.UI, ctx.S, ctx.G
if not target then
Controls.EmptyState(body, "Aucun joueur à inspecter",
"Les joueurs connectés apparaîtront automatiquement ici.", "Actualiser", requestRefresh)
return
end


local idBar = vgui.Create("DPanel", body)
idBar:Dock(TOP)
idBar:SetTall(S(52))
idBar:DockMargin(0, 0, 0, S(10))
idBar:SetPaintBackground(false)

local av = makeAvatarBox(idBar, target.entIndex, 44, ctx)
av:Dock(LEFT)
av:SetWide(S(44))
av:DockMargin(0, S(4), S(12), S(4))

if target.steamId ~= "" and target.steamId ~= "BOT" then
local copyFn = function()
if isfunction(SetClipboardText) then SetClipboardText(target.steamId) end
notifyUser(true, "SteamID copié : " .. target.steamId)
end
if isfunction(Controls.IconButton) and hasIcon(UI, "copy") then
local copyBtn = Controls.IconButton(idBar, "Copier SteamID", "copy", copyFn)
copyBtn:Dock(RIGHT)
copyBtn:SetWide(S(34))
copyBtn:DockMargin(S(8), S(9), 0, S(9))
end
end

local nameWrap = vgui.Create("DPanel", idBar)
nameWrap:Dock(FILL)
nameWrap:SetPaintBackground(false)

local nickLbl = Controls.Label(nameWrap, target.nick, "title")
nickLbl:SetTextColor(G.text)
nickLbl:SetWrap(false)
nickLbl:SetTall(S(28))
nickLbl:Dock(TOP)

local teamName = (istable(team) and isfunction(team.GetName)) and team.GetName(target.teamId) or ""
local teamPart = teamName ~= ""
and string.format(" · %s", teamName)
or string.format(" · Équipe %d", target.teamId)
local metaLbl = Controls.Label(nameWrap,
string.format("%s · #%d%s", target.steamId, target.entIndex, teamPart), "meta12")
metaLbl:SetTextColor(G.muted)
metaLbl:SetWrap(false)
metaLbl:SetTall(S(18))
metaLbl:Dock(TOP)

makeStateBadges(body, target.stateFlags, ctx)

local div = Controls.Divider(body)
div:DockMargin(0, 0, 0, S(14))


local infoFg = G.tones.info.fg
local metricsRow = vgui.Create("DPanel", body)
metricsRow:Dock(TOP)
metricsRow:SetTall(S(82))
metricsRow:DockMargin(0, 0, 0, S(10))
metricsRow:SetPaintBackground(false)

local mHiding = makeMetricCard(
metricsRow,
"Masqués pour lui",
tostring(target.hidingCount),
"Cibles occultées de sa vue",
"eye_off",
target.hidingCount > 0 and infoFg or G.text,
ctx
)
local mHiddenFrom = makeMetricCard(
metricsRow,
"Invisible pour",
tostring(target.hiddenFromCount),
"Joueurs ne le voyant pas",
"eye",
target.hiddenFromCount > 0 and infoFg or G.text,
ctx
)
metricsRow.PerformLayout = function(_, w, h)
local gap = S(10)
local half = mathFloor((w - gap) / 2)
mHiding:SetPos(0, 0)
mHiding:SetSize(mathMax(1, half), h)
mHiddenFrom:SetPos(half + gap, 0)
mHiddenFrom:SetSize(mathMax(1, w - half - gap), h)
end


renderOcclusionTable(body, {
header     = "Cibles masquées pour lui",
icon       = "eye_off",
totalCount = target.hidingCount,
idList     = target.hidingList,
emptyMsg   = emptyOcclusionReason(target, true),
pillText   = "MASQUÉ",
onPick     = onPick,
}, ctx)

renderOcclusionTable(body, {
header     = "Joueurs ne pouvant pas le voir",
icon       = "eye",
totalCount = target.hiddenFromCount,
idList     = target.hiddenFromList,
emptyMsg   = emptyOcclusionReason(target, false),
pillText   = "INVISIBLE",
onPick     = onPick,
}, ctx)
end

local function renderLabScenarioCard(body, sc, isRunning, ctx)
local Controls, UI, S, G = ctx.Controls, ctx.UI, ctx.S, ctx.G
local card = vgui.Create("DPanel", body)
card:Dock(TOP)
card:SetTall(S(60))
card:DockMargin(0, 0, 0, S(6))
card:DockPadding(S(12), S(10), S(12), S(10))
card.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), isRunning and G.selectedBg or G.panelSubtle)
UI.Renderer.Outline(0, 0, w, h, S(8), isRunning and G.selectedBorder or G.border)
end

local numPill = Controls.Badge(card, string.format("%d/7", sc.id), isRunning and "success" or "neutral")
numPill:Dock(LEFT)
numPill:SetWide(S(50))
numPill:DockMargin(0, S(8), S(12), S(8))

local runBtn = Controls.AdminButton(card, isRunning and "Relancer" or "Lancer")
if isRunning then runBtn.paradoxVariant = "primary" end
runBtn:Dock(RIGHT)
runBtn:SetWide(S(96))
runBtn:SetTall(S(32))
runBtn:DockMargin(S(10), S(4), 0, S(4))
runBtn.DoClick = function()
sendAction("demo_cmd", function() net.WriteString(tostring(sc.id)) end)
end

local textWrap = vgui.Create("DPanel", card)
textWrap:Dock(FILL)
textWrap:SetPaintBackground(false)

local tLbl = Controls.Label(textWrap, sc.title, "label14")
tLbl:SetTextColor(G.text)
tLbl:SetWrap(false)
tLbl:SetTall(S(19))
tLbl:Dock(TOP)

local dLbl = Controls.Label(textWrap, sc.desc, "meta12")
dLbl:SetTextColor(G.muted)
dLbl:SetWrap(false)
dLbl:SetTall(S(17))
dLbl:Dock(TOP)
dLbl:DockMargin(0, S(2), 0, 0)
end

local function renderLabTab(body, ctx)
local Controls, UI, S, G = ctx.Controls, ctx.UI, ctx.S, ctx.G
local activeTone = dashData.demoActive and "success" or "neutral"
local activeBorder = dashData.demoActive and G.tones.success.border or G.border

local banner = vgui.Create("DPanel", body)
banner:Dock(TOP)
banner:SetTall(S(102))
banner:DockMargin(0, 0, 0, S(12))
banner:DockPadding(S(16), S(12), S(16), S(12))
banner.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(10), G.panelSubtle)
UI.Renderer.Outline(0, 0, w, h, S(10), activeBorder)
end

local topRow = vgui.Create("DPanel", banner)
topRow:Dock(TOP)
topRow:SetTall(S(24))
topRow:SetPaintBackground(false)

local badgeLabel = dashData.demoActive
and string.format("Actif — Scénario %d/7", dashData.demoScenario)
or "Inactif"
local statusBadge = Controls.Badge(topRow, badgeLabel, activeTone)
statusBadge:Dock(RIGHT)
local measuredW = isfunction(statusBadge.GetWide) and statusBadge:GetWide() or 0
if measuredW <= 0 then
statusBadge:SetWide(dashData.demoActive and S(162) or S(76))
end

local bannerTitle = Controls.Label(topRow, "Laboratoire de test Anti-ESP", "label14")
bannerTitle:SetTextColor(G.text)
bannerTitle:SetWrap(false)
bannerTitle:Dock(FILL)

local bannerSub = Controls.Label(banner,
"Fait apparaître des bots de validation (chat : !esp 1..7, !esp toggle, !esp stop).", "meta12")
bannerSub:SetTextColor(G.muted)
bannerSub:SetWrap(false)
bannerSub:SetTall(S(16))
bannerSub:Dock(TOP)
bannerSub:DockMargin(0, S(3), 0, S(10))

local btnRow = vgui.Create("DPanel", banner)
btnRow:Dock(TOP)
btnRow:SetTall(S(32))
btnRow:SetPaintBackground(false)

if not dashData.demoActive then
local btnStart = Controls.AdminButton(btnRow, "Démarrer (1/7)")
btnStart.paradoxVariant = "primary"
btnStart:Dock(LEFT)
btnStart:SetWide(S(136))
btnStart:SetTall(S(32))
btnStart:DockMargin(0, 0, S(8), 0)
btnStart.DoClick = function()
sendAction("demo_cmd", function() net.WriteString("start") end)
end
end

local toggleLbl = dashData.antiesp and "Basculer Anti-ESP (ON)" or "Basculer Anti-ESP (OFF)"
local btnToggle = Controls.AdminButton(btnRow, toggleLbl)
btnToggle:Dock(LEFT)
btnToggle:SetWide(S(184))
btnToggle:SetTall(S(32))
btnToggle:DockMargin(0, 0, S(8), 0)
btnToggle.DoClick = function()
sendAction("demo_cmd", function() net.WriteString("toggle") end)
end

local btnStop = Controls.AdminButton(btnRow, "Arrêter le labo")
btnStop.paradoxVariant = "danger"
btnStop:Dock(RIGHT)
btnStop:SetWide(S(136))
btnStop:SetTall(S(32))
btnStop.DoClick = function()
sendAction("demo_cmd", function() net.WriteString("stop") end)
end

makeSectionHeading(body, "Scénarios disponibles (1 à 7)", 2, 6, ctx)

for i = 1, #LAB_SCENARIOS do
local sc = LAB_SCENARIOS[i]
renderLabScenarioCard(body, sc, dashData.demoActive and dashData.demoScenario == sc.id, ctx)
end
end

local function buildParallaxPage(parent, state)
local UI, Controls = Paradox.UI, Paragon.Controls
local S = UI.Scale
local G = buildGraphitePalette(Controls.Palette)
local ctx = {
UI       = UI,
Controls = Controls,
S        = S,
G        = G,
Font     = makeFontResolver(Controls, UI),
}

local host = Controls.TemplateKPIInspector(parent, 4)


local kpiEsp    = Controls.KPICard(host.KPIRow, "Anti-ESP", "OFF", "En attente...")
local kpiHidden = Controls.KPICard(host.KPIRow, "Paires masquées", "0", "0 deltas")
local kpiPerf   = Controls.KPICard(host.KPIRow, "Performance C++", "0.0 µs", "max 0 µs · 15 Hz")
local kpiRays   = Controls.KPICard(host.KPIRow, "Rayons natifs", "0", "0 steps · budget 384")


local ctrlTitle = Controls.Label(host.Left, "Contrôles Anti-ESP", "title")
ctrlTitle:SetTextColor(G.text)
ctrlTitle:SetWrap(false)
ctrlTitle:SetTall(S(26))
ctrlTitle:Dock(TOP)
ctrlTitle:DockMargin(0, 0, 0, S(8))

local togEsp = Controls.Toggle(host.Left, "Activer l'Anti-ESP", dashData.antiesp, function(v)
dashData.antiesp = v
sendAction("set_antiesp", function() net.WriteBool(v) end)
end)
Controls.Divider(host.Left)

local togTeams = Controls.Toggle(host.Left, "Occulter les coéquipiers", dashData.hideTeams, function(v)
dashData.hideTeams = v
sendAction("set_hide_teams", function() net.WriteBool(v) end)
end)
Controls.Divider(host.Left)

local togExempt = Controls.Toggle(host.Left, "Exempter les admins", dashData.exemptAdmins, function(v)
dashData.exemptAdmins = v
sendAction("set_exempt_admins", function() net.WriteBool(v) end)
end)

local btnReveal = Controls.AdminButton(host.Left, "Tout révéler")
btnReveal:Dock(TOP)
btnReveal:SetTall(S(34))
btnReveal:DockMargin(0, S(10), 0, S(4))
btnReveal.DoClick = function()
sendAction("reveal_all")
end

local divLeft = Controls.Divider(host.Left)
divLeft:DockMargin(0, S(10), 0, S(12))

local listHdrBar = vgui.Create("DPanel", host.Left)
listHdrBar:SetPaintBackground(false)
listHdrBar:Dock(TOP)
listHdrBar:SetTall(S(26))
listHdrBar:DockMargin(0, 0, 0, S(8))

local sortHint = Controls.Label(listHdrBar, "Occ. ↓", "meta12")
sortHint:SetTextColor(G.dim)
sortHint:SetWrap(false)
sortHint:SetContentAlignment(6)
sortHint:Dock(RIGHT)
sortHint:SetWide(S(48))

local listHdr = Controls.Label(listHdrBar, "Joueurs connectés", "title")
listHdr:SetTextColor(G.text)
listHdr:SetWrap(false)
listHdr:Dock(FILL)

local playerScroll = Controls.Scroll(host.Left)
playerScroll.paradoxCanvasPadding = 0

local searchQuery = ""
local rebuildPlayerList
local renderInspector
if state and isfunction(state.setTopSearch) then
state.setTopSearch("Rechercher un joueur", function(val)
searchQuery = string.lower(string.Trim(val or ""))
if rebuildPlayerList then rebuildPlayerList() end
end, "")
end
if state then state.pageRefresh = requestRefresh end
parent.RefreshState = requestRefresh


local selectedIdx = state and state.parallaxSelectedIdx or nil
local activeTab = state and state.parallaxTab or "occlusion"
if activeTab ~= "occlusion" and activeTab ~= "settings" and activeTab ~= "lab" then
activeTab = "occlusion"
end
local resetConfirmUntil = 0
local rightScroll = nil
local savedScrollByTab = {}

local function updateKPIs()
local backendSub = dashData.traceBackend
if backendSub == "" then
backendSub = dashData.loaded
and (dashData.traceReady and "Trace natif prêt" or "Trace indisponible")
or "En attente..."
end
local espTone = nil
if dashData.antiesp then
espTone = dashData.traceReady and "success" or "warning"
end
kpiEsp:SetKPI(dashData.antiesp and "ON" or "OFF", backendSub, espTone)

kpiHidden:SetKPI(
tostring(dashData.espHidden),
string.format("%s deltas", formatCompactInt(dashData.espDeltas)),
(dashData.antiesp and dashData.espHidden > 0) and "info" or nil
)

local perfTone = nil
if dashData.espAvgUs >= 1500 then
perfTone = "danger"
elseif dashData.espAvgUs >= 500 then
perfTone = "warning"
end
kpiPerf:SetKPI(
formatPerfValue(dashData.espAvgUs),
string.format("max %.0f µs · %.0f Hz", dashData.espMaxUs, dashData.hz),
perfTone
)

kpiRays:SetKPI(
formatCompactInt(dashData.espRays),
string.format("%s steps · budget %d", formatCompactInt(dashData.espSteps), dashData.maxPairs),
nil
)

togEsp:SetValue(dashData.antiesp)
togTeams:SetValue(dashData.hideTeams)
togExempt:SetValue(dashData.exemptAdmins)

if state and isfunction(state.setSubtitle) then
state.setSubtitle(string.format("Anti-Wallhack serveur v%s (EngineTraceServer003)", dashData.version))
end
end

local function findSelectedPlayer()
if selectedIdx then
local found = dashData.playersByIndex[selectedIdx]
if found then return found end
end
if dashData.players[1] then
selectedIdx = dashData.players[1].entIndex
if state then state.parallaxSelectedIdx = selectedIdx end
return dashData.players[1]
end
return nil
end

local function selectPlayer(entIdx)
selectedIdx = entIdx
if state then state.parallaxSelectedIdx = entIdx end
if activeTab ~= "occlusion" then
activeTab = "occlusion"
if state then state.parallaxTab = "occlusion" end
resetConfirmUntil = 0
end
rebuildPlayerList()
renderInspector()
end

local function applyParamStep(spec, newValue)
local clamped = math.Clamp(newValue, spec.min, spec.max)
if spec.isInt then
clamped = mathFloor(clamped + 0.5)
else
clamped = mathFloor(clamped * 10000 + 0.5) / 10000
end
dashData[spec.field] = clamped
sendAction("set_param", function()
net.WriteString(spec.key)
net.WriteFloat(clamped)
end)
updateKPIs()
renderInspector()
end

local function renderSettingsTab(body)
for gIdx = 1, #SETTING_GROUPS do
local grp = SETTING_GROUPS[gIdx]
makeSectionHeading(body, grp.title, gIdx == 1 and 0 or 10, 6, ctx)

local card = makeSurface(body, 10, G.panelSubtle, ctx)
card:Dock(TOP)
card:DockMargin(0, 0, 0, S(6))
card:DockPadding(S(14), S(4), S(14), S(4))

local totalH = S(8)
for i = 1, #grp.items do
local spec = grp.items[i]
totalH = totalH + renderSettingRow(card, spec, i < #grp.items, ctx, applyParamStep)
end
card:SetTall(totalH)
end


local resetCard = makeSurface(body, 10, G.panelSubtle, ctx)
resetCard:Dock(TOP)
resetCard:SetTall(S(66))
resetCard:DockMargin(0, S(12), 0, S(4))
resetCard:DockPadding(S(16), S(12), S(16), S(12))

local inConfirm = RealTime() < resetConfirmUntil
local btnReset = Controls.AdminButton(
resetCard,
inConfirm and "Confirmer ?" or "Réinitialiser les réglages"
)
btnReset.paradoxVariant = "danger"
btnReset:Dock(RIGHT)
btnReset:SetWide(S(194))
btnReset:SetTall(S(34))
btnReset:DockMargin(S(12), S(4), 0, S(4))
btnReset.DoClick = function()
if RealTime() < resetConfirmUntil then
resetConfirmUntil = 0
btnReset:SetText("Réinitialiser les réglages")
sendAction("reset_defaults")
return
end
resetConfirmUntil = RealTime() + 4
btnReset:SetText("Confirmer ?")
end
btnReset.Think = function()
if resetConfirmUntil > 0 and RealTime() >= resetConfirmUntil then
resetConfirmUntil = 0
btnReset:SetText("Réinitialiser les réglages")
end
end

local rInfo = vgui.Create("DPanel", resetCard)
rInfo:Dock(FILL)
rInfo:SetPaintBackground(false)

local rTitle = Controls.Label(rInfo, "Valeurs par défaut recommandées", "label14")
rTitle:SetTextColor(G.text)
rTitle:SetWrap(false)
rTitle:SetTall(S(20))
rTitle:Dock(TOP)

local rSub = Controls.Label(rInfo,
"Restaure les 9 réglages, coéquipiers et exemption sans couper l'Anti-ESP.", "meta12")
rSub:SetTextColor(G.muted)
rSub:SetWrap(false)
rSub:SetTall(S(16))
rSub:Dock(TOP)
end

renderInspector = function()
if not IsValid(host.Right) then return end

if IsValid(rightScroll) and isfunction(rightScroll.GetVBar) then
local prevBar = rightScroll:GetVBar()
if IsValid(prevBar) and isfunction(prevBar.GetScroll) then
savedScrollByTab[activeTab] = prevBar:GetScroll()
end
end

host.Right:Clear()

local labLabel = dashData.demoActive
and string.format("Laboratoire (%d/7)", dashData.demoScenario)
or "Laboratoire"
local tabs = Controls.Segmented(host.Right, {
{ value = "occlusion", label = "Occlusion" },
{ value = "settings",  label = "Réglages" },
{ value = "lab",       label = labLabel },
}, activeTab, function(tab)
if activeTab == "settings" and tab ~= "settings" then
resetConfirmUntil = 0
end
activeTab = tab
if state then state.parallaxTab = tab end
renderInspector()
end)
tabs:Dock(TOP)
tabs:DockMargin(0, 0, 0, S(14))

local scroll = Controls.Scroll(host.Right)
scroll.paradoxCanvasPadding = 0
rightScroll = scroll
local body = scroll:GetCanvas()

if activeTab == "occlusion" then
renderOcclusionTab(body, findSelectedPlayer(), ctx, selectPlayer)
elseif activeTab == "settings" then
renderSettingsTab(body)
else
renderLabTab(body, ctx)
end

local restoreY = savedScrollByTab[activeTab]
if restoreY and restoreY > 0 and isfunction(scroll.GetVBar) then
timer.Simple(0, function()
if not IsValid(scroll) then return end
local vbar = scroll:GetVBar()
if IsValid(vbar) and isfunction(vbar.SetScroll) then
vbar:SetScroll(restoreY)
end
end)
end
end

rebuildPlayerList = function()
if not IsValid(playerScroll) then return end
local canvas = playerScroll:GetCanvas()
canvas:Clear()

local visible = {}
for i = 1, #dashData.players do
local p = dashData.players[i]
if searchQuery == ""
or string.find(string.lower(p.nick), searchQuery, 1, true)
or string.find(string.lower(p.steamId), searchQuery, 1, true) then
visible[#visible + 1] = p
end
end

if #visible == 0 then
local msg = #dashData.players == 0
and "Aucun joueur connecté."
or "Aucun joueur correspondant."
local empty = Controls.Label(canvas, msg, "meta12")
empty:SetTextColor(G.muted)
empty:Dock(TOP)
empty:SetTall(S(28))
return
end

findSelectedPlayer()
for i = 1, #visible do
local p = visible[i]
makePlayerRow(canvas, p, selectedIdx == p.entIndex, i == #visible, ctx, selectPlayer)
end
end

activeRefreshFn = function()
if not IsValid(host) then
activeRefreshFn = nil
timer.Remove(AUTO_REFRESH_TIMER)
return
end
updateKPIs()
rebuildPlayerList()
renderInspector()
end

host.OnRemove = function()
activeRefreshFn = nil
timer.Remove(AUTO_REFRESH_TIMER)
end

timer.Create(AUTO_REFRESH_TIMER, 2, 0, function()
if not IsValid(host) then
timer.Remove(AUTO_REFRESH_TIMER)
return
end
if RealTime() - lastActionAt < 0.35 then return end
requestRefresh()
end)

updateKPIs()
rebuildPlayerList()
renderInspector()
requestRefresh()
return host
end

local function registerParagonPage()
if not istable(Paragon) or not isfunction(Paragon.RegisterPage) then return end
Paragon.RegisterPage("parallax", {
label = "Parallax Anti-ESP",
subtitle = "Anti-Wallhack serveur (EngineTraceServer003)",
icon = "crosshair",
section = "security",
order = 10,
badge = function()
return dashData.antiesp and dashData.espHidden or 0
end,
configure = true,
visible = canViewParallaxPage,
build = buildParallaxPage,
})
end

registerParagonPage()
hook.Add("PostGamemodeLoaded", "Parallax.RegisterParagonPage", registerParagonPage)
hook.Add("InitPostEntity", "Parallax.RegisterParagonPageInit", registerParagonPage)

local function routeToParallax(frame)
if not IsValid(frame) or not istable(frame.State) or not isfunction(frame.State.route) then return false end
if frame.PageID == "parallax" then return true end
frame.State.route("parallax")
return frame.PageID == "parallax"
end

local function openParallaxDashboard()
registerParagonPage()
if istable(Paragon) and isfunction(Paragon.OpenMenu) then
local frame = Paragon.OpenMenu()
if not (IsValid(frame) and istable(frame.State) and frame.State.configure == true
and routeToParallax(frame)) then
timer.Simple(0.25, function()
if not routeToParallax(frame) then
timer.Simple(0.5, function()
routeToParallax(frame)
end)
end
end)
end
requestRefresh()
else
chat.AddText(
Color(209, 210, 208), "[Parallax] ",
Color(241, 240, 234), "PARAGON indisponible ; utilise 'parallax_status' en console."
)
end
end

concommand.Add("parallax_menu", openParallaxDashboard)
net.Receive("Parallax.OpenDash", openParallaxDashboard)

