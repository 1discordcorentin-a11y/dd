-- oink.industries
-- lua source: @militaryrp/gamemode/modules/scoreboard/cl_scoreboard.lua
local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local SB = ParadoxMRP.Scoreboard._cl

local runParagon = SB.runParagon
local getPlayerKey = SB.getPlayerKey
local findPlayerByKey = SB.findPlayerByKey
local hasParagonAccess = SB.hasParagonAccess
local isStaffViewer = SB.isStaffViewer
local resolvePlayerBadges = SB.resolvePlayerBadges
local resolvePlayerName = SB.resolvePlayerName
local resolveMilitaryInfo = SB.resolveMilitaryInfo
local formatPlaytime = SB.formatPlaytime
local getSessionSeconds = SB.getSessionSeconds
local getTotalPlaytimeSeconds = SB.getTotalPlaytimeSeconds
local layoutBadges = SB.layoutBadges
local drawPlacedBadges = SB.drawPlacedBadges
local createRoundedAvatar = SB.createRoundedAvatar
local createGlassPanel = SB.createGlassPanel
local openSanctionModal = SB.openSanctionModal
local buildActionGrid = SB.buildActionGrid

local Binds = ParadoxMRP.Binds
local ESCAPE_HOOK = "ParadoxMRP:ScoreboardEscape"
local ESCAPE_SUPPRESS_SECONDS = 0.12
local SEARCH_FOCUS_GRACE = 0.08
local SEARCH_DEBOUNCE_TIMER = "ParadoxMRP:SBSearch"
local SEARCH_DEBOUNCE_SECONDS = 0.15
local contextPanel
local shade
local pingValLabel
local sessValLabel
local totalValLabel
local selectedSID
local searchEntry
local searchFocusGrace = 0
local escWasDown = false
local wasGameUIOpen = false
local escHandledFrame = -1
local escSuppressUntil = 0
local hideScoreboard
local rebuildContext

local function releaseSearchKeyboard()
searchFocusGrace = 0

if IsValid(searchEntry) and searchEntry:HasFocus() then
searchEntry:KillFocus()
end

if IsValid(SB.rootOverlay) then
SB.rootOverlay:SetKeyboardInputEnabled(false)
end
end

local function enableSearchKeyboard()
if not IsValid(SB.rootOverlay) or not IsValid(searchEntry) then return end

searchFocusGrace = SysTime() + SEARCH_FOCUS_GRACE
SB.rootOverlay:SetKeyboardInputEnabled(true)
searchEntry:RequestFocus()
end

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function addDivider(parent, topM, botM, u)
local div = vgui.Create("DPanel", parent)
div:Dock(TOP)
div:DockMargin(0, u(topM or 0), 0, u(botM or 0))
div:SetTall(1)
div.Paint = function(_, w, h)
surface.SetDrawColor(C.divider)
surface.DrawRect(0, 0, w, h)
end
return div
end

local function makeMetricCell(parent, dockSide, width, caption, value, u)
local cell = vgui.Create("EditablePanel", parent)
cell:Dock(dockSide)
cell:SetWide(width)

local cap = UI.Create("DLabel", cell)
cap:Dock(TOP)
cap:DockMargin(0, 0, 0, u(3))
cap:SetTall(u(16))
cap:SetFont(MRPUI.Font("meta12"))
cap:SetTextColor(C.muted)
cap:SetText(caption)

local val = UI.Create("DLabel", cell)
val:Dock(TOP)
val:SetTall(u(22))
val:SetFont(MRPUI.Font("caption16"))
val:SetTextColor(C.text)
val:SetText(value)
return cell, val
end

local scrim = Color(5, 9, 15, 145)
local function closeContext()
if IsValid(shade) then shade:Remove() end
shade, contextPanel, selectedSID = nil, nil, nil
pingValLabel, sessValLabel, totalValLabel = nil, nil, nil
releaseSearchKeyboard()
end

local function handleEscapePress()
local frame = FrameNumber()

if frame == escHandledFrame then return end

escHandledFrame = frame
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = SysTime() + ESCAPE_SUPPRESS_SECONDS

if IsValid(searchEntry) and searchEntry:HasFocus() then
releaseSearchKeyboard()
gui.HideGameUI()

return
end

if selectedSID then
closeContext()
gui.HideGameUI()

return
end

hideScoreboard()
gui.HideGameUI()
end

local function attachEscapeHook()
escWasDown = input.IsKeyDown(KEY_ESCAPE)
wasGameUIOpen = gui.IsGameUIVisible()
escHandledFrame = -1
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = SysTime()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local gameUIOpen = gui.IsGameUIVisible()
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(SB.rootOverlay) then
if escRising or now >= escSuppressUntil then
detachEscapeHook()

return
end

if gameUIOpen then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if SB.modalOpen then return end

if now < escSuppressUntil then
if gameUIOpen then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleEscapePress()
end
end)
end

rebuildContext = function(targetPly, u)
closeContext()
if not IsValid(SB.rootOverlay) or not IsValid(targetPly) then return end

selectedSID = getPlayerKey(targetPly)
local me = LocalPlayer()
local showAdmin = isStaffViewer(me)
local displayName = resolvePlayerName(targetPly, me)
local badges = resolvePlayerBadges(targetPly)
local mil = resolveMilitaryInfo(targetPly)
local sid64 = targetPly:SteamID64()
local hasSteamTarget = not targetPly:IsBot() and Paragon.IsValidSteamID64(sid64)
local steamID = targetPly:SteamID()

local placedBadges, badgesH = layoutBadges(badges, u(268), u)
local extraBadgeH = math.max(0, badgesH - u(22))

local cardW = u(364)
local baseH = showAdmin and 619 or 418
local cardH = math.min(u(baseH) + extraBadgeH, ScrH() - u(48))
shade = MRPUI.LayoutButton(SB.rootOverlay)
shade:SetSize(ScrW(), ScrH())
shade:SetZPos(100)
shade:SetText("")
shade.Paint = function(_, w, h) R.Rect(0, 0, w, h, 0, scrim) end
shade.DoClick = closeContext
local x = ScrW() - u(100) - cardW
local y = math.floor((ScrH() - cardH) / 2)
contextPanel = createGlassPanel(shade, x, y, cardW, cardH, true)
contextPanel:DockPadding(u(20), u(20), u(20), u(20))


local identityH = math.max(u(60), u(36) + badgesH)
local identity = vgui.Create("EditablePanel", contextPanel)
identity:Dock(TOP)
identity:DockMargin(0, 0, 0, u(14))
identity:SetTall(identityH)

local avWrap = vgui.Create("EditablePanel", identity)
avWrap:Dock(LEFT)
avWrap:DockMargin(0, math.floor((identityH - u(40)) * 0.5), u(12), 0)
avWrap:SetWide(u(40))
createRoundedAvatar(avWrap, targetPly, u(40), u(12))

local idRight = vgui.Create("DPanel", identity)
idRight:Dock(FILL)

local fitW, fitFont, fitScale, fitName
idRight.Paint = function(_, pw)
local font = MRPUI.Font("title")
local scale = UI.Options.scale

if fitW ~= pw or fitFont ~= font or fitScale ~= scale then
fitW, fitFont, fitScale = pw, font, scale
fitName = MRPUI.FitText(displayName, font, pw)
end

draw.SimpleText(fitName, font, 0, 0, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
drawPlacedBadges(placedBadges, 0, u(32), u)
end

addDivider(contextPanel, 0, 14, u)


local milRow = vgui.Create("EditablePanel", contextPanel)
milRow:Dock(TOP)
milRow:DockMargin(0, 0, 0, u(14))
milRow:SetTall(u(61))

local gradeCol = vgui.Create("EditablePanel", milRow)
gradeCol:Dock(LEFT)
gradeCol:SetWide(u(155))

local gradeCap = UI.Create("DLabel", gradeCol)
gradeCap:Dock(TOP)
gradeCap:DockMargin(0, 0, 0, u(3))
gradeCap:SetTall(u(16))
gradeCap:SetFont(MRPUI.Font("meta12"))
gradeCap:SetTextColor(C.muted)
gradeCap:SetText("Grade")

local gradeVal = UI.Create("DLabel", gradeCol)
gradeVal:Dock(TOP)
gradeVal:DockMargin(0, 0, 0, u(3))
gradeVal:SetTall(u(22))
gradeVal:SetFont(MRPUI.Font("caption16"))
gradeVal:SetTextColor(mil.hasChar and C.text or C.muted)
gradeVal:SetText(MRPUI.FitText(mil.grade, MRPUI.Font("caption16"), u(155)))

if mil.regiment then
local regVal = UI.Create("DLabel", gradeCol)
regVal:Dock(TOP)
regVal:SetTall(u(16))
regVal:SetFont(MRPUI.Font("metaStrong12"))
regVal:SetTextColor(mil.regimentCol)
regVal:SetText(MRPUI.FitText(mil.regiment, MRPUI.Font("metaStrong12"), u(155)))
end

local funcCol = vgui.Create("EditablePanel", milRow)
funcCol:Dock(RIGHT)
funcCol:SetWide(u(155))

local funcCap = UI.Create("DLabel", funcCol)
funcCap:Dock(TOP)
funcCap:DockMargin(0, 0, 0, u(3))
funcCap:SetTall(u(16))
funcCap:SetFont(MRPUI.Font("meta12"))
funcCap:SetTextColor(C.muted)
funcCap:SetText("Fonction")

local funcVal = UI.Create("DLabel", funcCol)
funcVal:Dock(TOP)
funcVal:SetTall(u(22))
funcVal:SetFont(MRPUI.Font("caption16"))
funcVal:SetTextColor(mil.hasChar and C.text or C.muted)
funcVal:SetText(MRPUI.FitText(mil.func, MRPUI.Font("caption16"), u(155)))

addDivider(contextPanel, 0, 14, u)


local row1 = vgui.Create("EditablePanel", contextPanel)
row1:Dock(TOP)
row1:DockMargin(0, 0, 0, u(12))
row1:SetTall(u(41))

makeMetricCell(row1, LEFT, u(155), "Niveau", mil.level and tostring(mil.level) or "—", u)
local _, pVal = makeMetricCell(row1, RIGHT, u(155), "Ping", tostring(targetPly:Ping()) .. " ms", u)
pingValLabel = pVal

local row2 = vgui.Create("EditablePanel", contextPanel)
row2:Dock(TOP)
row2:DockMargin(0, 0, 0, u(14))
row2:SetTall(u(41))

local _, sVal = makeMetricCell(row2, LEFT, u(155), "Session", formatPlaytime(getSessionSeconds(targetPly)), u)
sessValLabel = sVal
local _, tVal = makeMetricCell(row2, RIGHT, u(155), "Temps de jeu", formatPlaytime(getTotalPlaytimeSeconds(targetPly)), u)
totalValLabel = tVal

addDivider(contextPanel, 0, 14, u)


local isSelf = targetPly == me
local muted = not isSelf and targetPly:IsMuted()
buildActionGrid(contextPanel, {
{
{
label = "Profil Steam",
enabled = not targetPly:IsBot(),
onClick = function()
if IsValid(targetPly) then targetPly:ShowProfile() end
end,
},
{
label = "Copier SteamID",
onClick = function()
SetClipboardText(steamID)
if ParadoxMRP.Toast then
ParadoxMRP.Toast("SteamID copié : " .. steamID, "info", 2)
end
end,
},
},
{
{
label = isSelf and "Changer de perso." or muted and "Rétablir le micro" or "Couper le micro",
enabled = not isSelf or not me:InVehicle(),
onClick = function()
if isSelf then
hideScoreboard()
MRPUI.Confirm("Changer de personnage ?", "Quitter le personnage actif ?", function()
RunConsoleCommand("paradoxmrp_leave")
end)
return
end
if not IsValid(targetPly) or targetPly == me then return end
targetPly:SetMuted(not targetPly:IsMuted())
rebuildContext(targetPly, u)
end,
},
{
label = "Message",
enabled = hasSteamTarget and not isSelf,
onClick = function()
hideScoreboard()
if hasSteamTarget and IsValid(targetPly) and targetPly:SteamID64() == sid64
and ParadoxMRP.Chat and ParadoxMRP.Chat.Open then
ParadoxMRP.Chat.Open(false, "/pm " .. sid64 .. " ")
end
end,
},
},
}, u)

if not showAdmin then return end


addDivider(contextPanel, 14, 7, u)

local adminTitle = UI.Create("DLabel", contextPanel)
adminTitle:Dock(TOP)
adminTitle:DockMargin(0, 0, 0, u(6))
adminTitle:SetTall(u(16))
adminTitle:SetFont(MRPUI.Font("metaStrong12"))
adminTitle:SetTextColor(C.muted)
adminTitle:SetText("Administration")

local targetFrozen = targetPly:GetNWBool("ParadoxMRP:Frozen", false)
local spectatingTarget = ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsSpectatingTarget(targetPly) or false

buildActionGrid(contextPanel, {
{
{
label = "Aller au joueur",
enabled = hasSteamTarget and not isSelf and hasParagonAccess(me, "goto"),
onClick = function() runParagon("goto", sid64) end,
},
{
label = "Amener",
enabled = hasSteamTarget and not isSelf and hasParagonAccess(me, "bring"),
onClick = function() runParagon("bring", sid64) end,
},
},
{
{
label = "Renvoyer",
enabled = hasSteamTarget and hasParagonAccess(me, "return"),
onClick = function() runParagon("return", sid64) end,
},
{
label = targetFrozen and "Libérer" or "Immobiliser",
enabled = hasSteamTarget and hasParagonAccess(me, "freeze"),
onClick = function()
runParagon("freeze", sid64)
timer.Simple(0.15, function()
if IsValid(targetPly) and IsValid(SB.rootOverlay) and selectedSID == sid64 then
rebuildContext(targetPly, u)
end
end)
end,
},
},
{
{
label = spectatingTarget and "Arrêter" or "Observer",
enabled = hasSteamTarget and not isSelf and hasParagonAccess(me, "spectate"),
onClick = function()
runParagon("spectate", sid64)
timer.Simple(0.15, function()
if IsValid(targetPly) and IsValid(SB.rootOverlay) and selectedSID == sid64 then
rebuildContext(targetPly, u)
end
end)
end,
},
{
label = "Faire réapparaître",
enabled = hasSteamTarget and hasParagonAccess(me, "respawn"),
onClick = function() runParagon("respawn", sid64) end,
},
},
{
{
label = "Expulser…",
danger = true,
enabled = hasSteamTarget and not isSelf and hasParagonAccess(me, "kick"),
onClick = function()
hideScoreboard()
if IsValid(targetPly) then
openSanctionModal("kick", targetPly, displayName)
end
end,
},
{
label = "Bannir…",
danger = true,
enabled = hasSteamTarget and not isSelf and hasParagonAccess(me, "ban"),
onClick = function()
hideScoreboard()
if IsValid(targetPly) then
openSanctionModal("ban", targetPly, displayName)
end
end,
},
},
}, u)
end


local fill = MRPUI.Swatch
local sides = {
{
id = "france", title = "FRANCE", color = Color(85, 173, 255),
tint = fill(25, 51, 74), banner = fill(26, 64, 92, 252), middle = fill(25, 48, 65, 250),
},
{
id = "russie", title = "RUSSIE", color = Color(196, 223, 153),
tint = fill(43, 59, 36), banner = fill(52, 71, 42, 252), middle = fill(38, 52, 41, 250),
},
}
local bannerMiddle, bannerEnd = fill(24, 33, 39, 247), fill(20, 27, 33, 252)
local inset = fill(17, 24, 32)
local rowDark, rowLight = fill(17, 23, 28, 240), fill(25, 34, 41, 236)
local strip = fill(32, 42, 52)
local iconTop, iconBottom = fill(50, 54, 57, 161), fill(20, 23, 25, 214)

local iconBorder = fill(223, 228, 225, 12)
local staffTagTint = Color(222, 197, 139, 34)
local staffTagBorder = Color(222, 197, 139, 108)
local staffTagText = Color(222, 197, 139, 255)
local columns = {
{"JOUEUR", 20}, {"GRADE", 310}, {"FONCTION", 466}, {"NIV.", 596}, {"PING", 656}, {"ACTIONS", 755},
}

local function paintQuickAction(button, w, h)
local state = UI.State(button)
local text = C.text

if state == "default" then
R.Gradient(0, 0, w, h, 0, iconTop, iconBottom, true, button)
R.Outline(0, 0, w, h, 0, iconBorder, 1)
else
text = UI.PaintButtonFace(button, w, h, state)
end

local size = math.floor(w * 0.6 + 0.5)
UI.Icon(button.paradoxIcon, (w - size) / 2, (h - size) / 2, size, text)
end

local function initials(name)
local first, last = name:match("^(%S+).-%s+(%S+)$")
if not first then first = name end
local pattern = "^[%z\1-\127\194-\244][\128-\191]*"
return string.upper((first:match(pattern) or "") .. (last and last:match(pattern) or ""))
end

local function addPlayer(canvas, u, side, member, even, offset)
local ply, mil = member.ply, member.info
local mine = ply == LocalPlayer()
local inStaffMode = member.inStaffMode == true
local font, body = MRPUI.Font("action"), MRPUI.Font("text18")
local small, data = MRPUI.Font("body"), MRPUI.Font("data")
local code = initials(member.name)
local nameMaxW = inStaffMode and (mine and 92 or 136) or (mine and 174 or 226)
local name = MRPUI.FitText(member.name, font, u(nameMaxW))
local grade = MRPUI.FitText(mil.grade, body, u(144))
local role = MRPUI.FitText(mil.func, small, u(118))
local level = tostring(mil.level or "—")
local bg = mine and side.tint or even and rowLight or rowDark
local row = MRPUI.LayoutButton(canvas)
row:Dock(TOP)

row:DockMargin(0, u(offset + 2) - u(offset), 0, 0)
row:SetTall(u(offset + 74) - u(offset + 2))
row:SetText("")
row:SetTooltip(mil.grade .. "  ·  " .. mil.func)
row.DoClick = function() rebuildContext(ply, u) end
row.DoRightClick = row.DoClick
row.Paint = function(self, w, h)
if not IsValid(ply) then return end
local y = h / 2
R.Rect(0, 0, w, h, 0, self:IsHovered() and C.hover or bg)
R.Rect(u(20), u(16), u(40), u(40), 0, side.tint)
draw.SimpleText(code, data, u(40), y, side.color, 1, 1)
MRPUI.DrawText(name, "action", u(72), y, C.text, 0, 1)

if inStaffMode then
local pillW, pillH = u(84), u(20)
local pillX = mine and u(168) or u(214)
local pillY = math.floor(y - pillH * 0.5)
R.Rect(pillX, pillY, pillW, pillH, u(4), staffTagTint)
R.Outline(pillX, pillY, pillW, pillH, u(4), staffTagBorder, 1)
MRPUI.DrawText("MODE STAFF", "meta", pillX + pillW * 0.5, y, staffTagText, 1, 1)
end

if mine then MRPUI.DrawText("VOUS", "meta", u(258), y, side.color, 0, 1) end
MRPUI.DrawText(grade, "text18", u(310), y, C.text, 0, 1)
MRPUI.DrawText(role, "body", u(466), y, C.muted, 0, 1)
draw.SimpleText(level, data, u(596), y, C.text, 0, 1)
MRPUI.DrawText(member.ping, "meta", u(656), y, member.color, 0, 1)
end
local function action(icon, callback, tip, margin)
local button = MRPUI.LayoutButton(row)
button:Dock(RIGHT)
button:SetWide(u(40))
button:DockMargin(0, u(16), u(margin), u(16))
button:SetText("")
button:SetTooltip(tip)
button.paradoxVariant, button.paradoxIcon = "icon", icon
button.Paint = paintQuickAction
button.DoClick = callback
return button
end
action("more_horizontal", row.DoClick, "Dossier du joueur", 20)
if not mine then
local function mute(button)
if not IsValid(ply) then return end
ply:SetMuted(not ply:IsMuted())
button.paradoxIcon = ply:IsMuted() and "mute" or "volume"
end
member.mute = action(ply:IsMuted() and "mute" or "volume", mute, "Couper ou rétablir la voix", 8)
end
end

local function compare(a, b)
if a.info.regiment ~= b.info.regiment then return a.info.regiment < b.info.regiment end
if a.info.rankID ~= b.info.rankID then return a.info.rankID > b.info.rankID end
return a.name < b.name
end

local function regimentHeader(canvas, u, side, unit, offset)
local header = vgui.Create("DPanel", canvas)
header:Dock(TOP)
header:SetTall(u(offset + 58) - u(offset))
header.count = 0

local title = unit:gsub("^(%d+e )Régiment ", "%1régiment ")
title = MRPUI.FitText(title, MRPUI.Font("heading"), u(712))
local data = MRPUI.Font("data")
header.Paint = function(self, w, h)
R.Rect(0, 0, w, h, 0, strip)
UI.Icon("regiment", u(20), u(16), u(26), C.text)
MRPUI.DrawText(title, "heading", u(60), h / 2, side.color, 0, 1)
draw.SimpleText(self.count, data, w - u(20), h / 2, C.muted, 2, 1)
end
return header
end

local function sameMembers(a, b)
if not a or #a ~= #b then return false end

for i = 1, #b do
if a[i] ~= b[i] then return false end
end

return true
end

local function drawMembers(column, u, side, query)
local members = column.members
table.sort(members, compare)
column.count = #members .. (#members > 1 and " joueurs" or " joueur")

local shown = {}
for _, member in ipairs(members) do
if string.find(string.lower(member.name), query, 1, true) then shown[#shown + 1] = member end
end


local emptyKind = #shown > 0 and "" or (query == "" and "none" or "nomatch")
local key = emptyKind .. "|" .. UI.Options.scale .. "|" .. ScrW() .. "x" .. ScrH()

if column.shownKey == key and sameMembers(column.shown, shown) then return end

column.shown, column.shownKey = shown, key

local list = column.list
list:Clear()
local canvas = list:GetCanvas()
local current, header
local offset = 0

for _, member in ipairs(shown) do
local unit = member.info.regiment

if unit ~= current then
current = unit
header = regimentHeader(canvas, u, side, unit, offset)
offset = offset + 58
end

header.count = header.count + 1
addPlayer(canvas, u, side, member, header.count % 2 == 0, offset)
offset = offset + 74
end

if not header then
local empty = vgui.Create("DPanel", canvas)
empty:Dock(TOP)
empty:SetTall(u(72))
local label = query == "" and "Aucun joueur connecté" or "Aucun résultat"
empty.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, rowDark)
MRPUI.DrawText(label, "body", u(20), h / 2, C.muted, 0, 1)
end
end
end

local function factionColumn(root, x, h, u, side)
local host = vgui.Create("EditablePanel", root)
host:SetPos(x, u(114))
host:SetSize(u(848), math.max(h - u(248), u(124) + u(708)))
local column = {members = {}, count = ""}
local top = vgui.Create("DPanel", host)
top:Dock(TOP)
top:SetTall(u(124))
local captions = {}
for i, col in ipairs(columns) do captions[i] = MRPUI.MetaCaption(col[1]) end
top.Paint = function(self, w, height)
local split = math.floor(w * 0.76 + 0.5)
local mid = math.floor(split * 0.5)
R.Gradient(0, 0, mid, u(80), 0, side.banner, side.middle, false, self)
R.Gradient(mid, 0, split - mid, u(80), 0, side.middle, bannerMiddle, false, self)
R.Gradient(split, 0, w - split, u(80), 0, bannerMiddle, bannerEnd, false, self)
R.Rect(0, u(80), w, height - u(80), 0, inset)
MRPUI.DrawText(side.title, "headline", u(92), u(40), C.text, 0, 1)
MRPUI.DrawText(column.count, "action", w - u(20), u(40), side.color, 2, 1)
for i, col in ipairs(columns) do
captions[i](u(col[2]), u(102), C.muted)
end
end
MRPUI.Flag(top, side.id, u(54), u(36)):SetPos(u(20), u(22))
column.list = UI.Scroll(host)
column.list.paradoxCanvasPadding = 0

return column
end

hideScoreboard = function(immediate)
timer.Remove(SEARCH_DEBOUNCE_TIMER)
releaseSearchKeyboard()
closeContext()
searchEntry = nil

if IsValid(SB.rootOverlay) then
if immediate == true then
SB.rootOverlay:Remove()
else
MRPUI.CloseOverlay(SB.rootOverlay)
end
end

SB.rootOverlay = nil

if SysTime() >= escSuppressUntil then
detachEscapeHook()
end
end

local function showScoreboard()
if IsValid(SB.rootOverlay) or SB.modalOpen or not Binds.CanTriggerShortcut() then return end

local me = LocalPlayer()

if not IsValid(me) or not me:GetChar() then return end

local w, h = ScrW(), ScrH()
local scale = math.min(w / 1920, h / 1080)
local function u(n) return math.floor(n * scale + 0.5) end
local x = math.floor((w - u(1720)) / 2)
local root = MRPUI.CreateOverlay("ParadoxMRPScoreboard")

root:SetKeyboardInputEnabled(false)
root:SetMouseInputEnabled(true)
SB.rootOverlay = root
attachEscapeHook()

local bound = Binds.GetKey("scoreboard")
local key = Binds.GetKeyLabel("scoreboard")
local keyWidth = math.max(u(58), MRPUI.TextWidth(key, "meta") + u(20))
local count = ""

root.Paint = function(_, _, height)
MRPUI.DrawText("EFFECTIFS", "headline", x, u(78), C.text, 0, 1)
MRPUI.DrawText(count, "text18", x + u(195), u(78), C.muted, 0, 1)
R.Outline(x, height - u(101), keyWidth, u(30), 0, C.muted, 1)
MRPUI.DrawText(key, "meta", x + keyWidth / 2, height - u(86), C.text, 1, 1)
MRPUI.DrawText("Relâcher pour fermer", "body", x + keyWidth + u(12), height - u(86), C.text, 0, 1)
end

root.OnMousePressed = function()
releaseSearchKeyboard()
end

local profile = MRPUI.LayoutButton(root)
profile.paradoxVariant = "primary"
profile:SetSize(u(188), u(48))
profile:SetPos(w - x - u(188), h - u(110))
profile:SetFont(MRPUI.Font("action"))
profile:SetContentAlignment(4)
profile:SetTextInset(u(16), 0)
profile:SetText("MON PROFIL")
profile.DoClick = function() rebuildContext(me, u) end

local panels = {}

for i, side in ipairs(sides) do
panels[side.id] = factionColumn(root, x + u((i - 1) * 872), h, u, side)
end

local frame = UI.TextEntry(root)
frame:SetPos(w - x - u(508), u(50))
frame:SetSize(u(508), u(56))
local search = frame.Entry
searchEntry = search
MRPUI.StyleSearch(frame, u)
search:SetPlaceholderText("Rechercher un joueur")
search:SetUpdateOnType(true)

local origFrameMousePressed = frame.OnMousePressed
frame.OnMousePressed = function(self, code)
enableSearchKeyboard()

if origFrameMousePressed then
origFrameMousePressed(self, code)
end
end

local origSearchMousePressed = search.OnMousePressed
search.OnMousePressed = function(self, code)
if IsValid(root) then
searchFocusGrace = SysTime() + SEARCH_FOCUS_GRACE
root:SetKeyboardInputEnabled(true)
end

if origSearchMousePressed then
origSearchMousePressed(self, code)
else
self:RequestFocus()
end
end

local origSearchGetFocus = search.OnGetFocus
search.OnGetFocus = function(self)
if IsValid(root) then
root:SetKeyboardInputEnabled(true)
end

if origSearchGetFocus then
origSearchGetFocus(self)
end
end

local origSearchLoseFocus = search.OnLoseFocus
search.OnLoseFocus = function(self)
if origSearchLoseFocus then
origSearchLoseFocus(self)
end

if IsValid(root) then
root:SetKeyboardInputEnabled(false)
end
end

local origSearchEnter = search.OnEnter
search.OnEnter = function(self, value)
if origSearchEnter then
origSearchEnter(self, value)
end

releaseSearchKeyboard()
end

local origSearchKeyTyped = search.OnKeyCodeTyped
search.OnKeyCodeTyped = function(self, code)
if code == KEY_ESCAPE then
handleEscapePress()

return true
end

if origSearchKeyTyped then
return origSearchKeyTyped(self, code)
end
end

local members = {}
local query = ""
local lastConnected = -1

local function update(force)
local updated, changed, connected = {}, false, 0

for _, ply in player.Iterator() do
local staff = ParadoxMRP.StaffMode
local inStaffMode = staff and isfunction(staff.IsInRoster) and staff.IsInRoster(ply) or false
local hidden = not inStaffMode and ParadoxMRP.Cloak and ParadoxMRP.Cloak.IsHidden(ply)

if not hidden then
connected = connected + 1
end

local info = not hidden and resolveMilitaryInfo(ply) or nil
local panel = info and panels[info.factionID] or nil

if panel then
local name = resolvePlayerName(ply, me)
local item = members[ply]
local old = item and item.info

if not old or item.name ~= name or item.inStaffMode ~= inStaffMode
or old.factionID ~= info.factionID or old.grade ~= info.grade
or old.regiment ~= info.regiment or old.func ~= info.func or old.level ~= info.level then
item = {ply = ply, name = name, info = info, inStaffMode = inStaffMode}
changed = true
end

local ping = ply:Ping()
local _, color = SB.getPingQuality(ping)
item.ping, item.color = ping .. " ms", color

if IsValid(item.mute) then item.mute.paradoxIcon = ply:IsMuted() and "mute" or "volume" end

updated[ply] = item
end
end

for ply in pairs(members) do
if not updated[ply] then
changed = true

break
end
end

local previous = members
members = updated

local shouldRebuild = force or changed or count == ""

if shouldRebuild or connected ~= lastConnected then
lastConnected = connected
count = connected .. (connected > 1 and " connectés" or " connecté")
end

if shouldRebuild then
for _, panel in pairs(panels) do panel.members = {} end

for _, member in pairs(members) do
local list = panels[member.info.factionID].members
list[#list + 1] = member
end

for _, side in ipairs(sides) do drawMembers(panels[side.id], u, side, query) end
end

if not selectedSID then return end

local target = findPlayerByKey(selectedSID)
local member = target and members[target]

if not IsValid(target) or (not member and target ~= me) then
closeContext()

return
end

if member and member ~= previous[target] then
rebuildContext(target, u)

return
end

if IsValid(pingValLabel) then pingValLabel:SetText(member and member.ping or (target:Ping() .. " ms")) end
if IsValid(sessValLabel) then sessValLabel:SetText(formatPlaytime(getSessionSeconds(target))) end
if IsValid(totalValLabel) then totalValLabel:SetText(formatPlaytime(getTotalPlaytimeSeconds(target))) end
end

search.OnValueChange = function(_, value)
query = string.lower(string.Trim(value))
timer.Create(SEARCH_DEBOUNCE_TIMER, SEARCH_DEBOUNCE_SECONDS, 1, function()
if not IsValid(root) or SB.rootOverlay ~= root then return end

for _, side in ipairs(sides) do
drawMembers(panels[side.id], u, side, query)
end
end)
end

update(true)


local held = input.IsKeyDown(bound)
local nextUpdate = RealTime() + 1

root.Think = function()
if SB.rootOverlay ~= root then return end

if held and not input.IsKeyDown(bound) then
hideScoreboard()

return
end

if root.IsKeyboardInputEnabled and root:IsKeyboardInputEnabled()
and SysTime() >= searchFocusGrace and not (IsValid(search) and search:HasFocus()) then
root:SetKeyboardInputEnabled(false)
end

if RealTime() < nextUpdate then return end

if not IsValid(me) or not me:GetChar() then
hideScoreboard(true)

return
end

nextUpdate = RealTime() + 1
update(false)
end

root.OnKeyCodePressed = function(_, code)
if code ~= KEY_ESCAPE then return end

handleEscapePress()
end

root.OnRemove = function(self)
if self == SB.rootOverlay then
timer.Remove(SEARCH_DEBOUNCE_TIMER)
selectedSID, contextPanel, shade, searchEntry, SB.rootOverlay = nil, nil, nil, nil, nil

if SysTime() >= escSuppressUntil then
detachEscapeHook()
end
end
end
end

hook.Add("ScoreboardShow", "ParadoxMRP:ScoreboardShow", function()
if Binds.GetKey("scoreboard") == KEY_TAB then showScoreboard() end

return true
end)

hook.Add("ScoreboardHide", "ParadoxMRP:ScoreboardHide", function()
if Binds.GetKey("scoreboard") == KEY_TAB then hideScoreboard() end

return true
end)

hook.Add("PlayerButtonDown", "ParadoxMRP:ScoreboardCustomKeyDown", function(_, key)
if not IsFirstTimePredicted() or key == KEY_TAB or key ~= Binds.GetKey("scoreboard") then return end

showScoreboard()
end)

hook.Add("PlayerButtonUp", "ParadoxMRP:ScoreboardCustomKeyUp", function(_, key)
if key ~= KEY_TAB and key == Binds.GetKey("scoreboard") then hideScoreboard() end
end)

hook.Add("OnScreenSizeChanged", "ParadoxMRP:ScoreboardResize", hideScoreboard)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:ScoreboardScale", hideScoreboard)
hook.Add("ShutDown", "ParadoxMRP:ScoreboardCleanup", hideScoreboard)

