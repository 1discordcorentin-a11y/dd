-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spawns/cl_spawns.lua

local Spawns = ParadoxMRP.Spawns
local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI

local SYNC_HOOK_ID = "ParadoxMRP:SpawnsMenuSync"
local ESCAPE_HOOK_ID = "ParadoxMRP:SpawnsMenuEscape"
local ESCAPE_SUPPRESS_SECONDS = 0.25
local NET_DEBOUNCE = 0.40
local SYNC_DEBOUNCE = 0.50

local colPanelBg = Color(14, 20, 27, 246)
local colBorder = Color(54, 68, 82, 240)
local colCardBg = Color(20, 27, 34, 236)
local colRowBg = Color(20, 27, 34, 230)
local colRowHover = Color(30, 40, 50, 238)
local colRowSel = Color(38, 50, 62, 246)
local colCountBg = Color(14, 20, 27, 220)
local colCloseBg = Color(168, 48, 48, 52)
local colCloseHover = Color(208, 62, 62, 195)
local colCloseBorder = Color(214, 78, 78, 170)
local colCloseText = Color(246, 220, 220, 255)

local function syncMenuPalette()
local colors = UI and UI.Theme and UI.Theme.colors
if not istable(colors) then return end

if colors.window then
colPanelBg.r, colPanelBg.g, colPanelBg.b = colors.window.r, colors.window.g, colors.window.b
colCountBg.r, colCountBg.g, colCountBg.b = colors.window.r, colors.window.g, colors.window.b
end

if colors.border then
colBorder.r, colBorder.g, colBorder.b = colors.border.r, colors.border.g, colors.border.b
end

if colors.surface then
colCardBg.r, colCardBg.g, colCardBg.b = colors.surface.r, colors.surface.g, colors.surface.b
colRowBg.r, colRowBg.g, colRowBg.b = colors.surface.r, colors.surface.g, colors.surface.b
end

if colors.raised then
colRowHover.r, colRowHover.g, colRowHover.b = colors.raised.r, colors.raised.g, colors.raised.b
end

if colors.selected then
colRowSel.r, colRowSel.g, colRowSel.b = colors.selected.r, colors.selected.g, colors.selected.b
end
end

syncMenuPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:SpawnsMenuPalette", syncMenuPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:SpawnsMenuTheme", syncMenuPalette)

Spawns.Points = Spawns.Points or {}
Spawns.ById = Spawns.ById or {}
Spawns.CountsByScope = Spawns.CountsByScope or {
[Spawns.SCOPE_FACTION] = {},
[Spawns.SCOPE_REGIMENT] = {},
[Spawns.SCOPE_JOB] = {},
}
Spawns.Version = Spawns.Version or 0

Spawns.ToolState = Spawns.ToolState or {
scopeType = Spawns.SCOPE_FACTION,
scopeKey = "",
yaw = 0,
usePlayerYaw = true,
label = "",
filterScopeOnly = false,
nextSendAt = 0,
nextSyncAt = 0,
}

local activeMenu = nil
local activeConfirm = nil
local escWasDown = false
local wasGameUIOpen = false
local escHandledFrame = -1
local escSuppressUntil = 0
local confirmClosedFrame = -1

local function showFeedback(ok, message)
if not isstring(message) or message == "" then return end

if ParadoxMRP.Toast then
ParadoxMRP.Toast(message, ok and "success" or "error", 4, "Outil Spawns", "spawn_tool")

return
end

chat.AddText(ok and C.ok or C.danger, "[OUTIL SPAWNS] ", C.text, message)
end

function Spawns.GetCountForScope(scopeType, scopeKey)
local bucket = Spawns.CountsByScope[scopeType]
if not bucket then return 0 end

return bucket[scopeKey] or 0
end

function Spawns.GetTotalCountForScopeType(scopeType)
local bucket = Spawns.CountsByScope[scopeType]
if not bucket then return 0 end

local total = 0

for _, n in pairs(bucket) do
total = total + n
end

return total
end

function Spawns.EnsureSelectedScope()
local st = Spawns.ToolState

if not Spawns.IsValidScopeType(st.scopeType) then
st.scopeType = Spawns.SCOPE_FACTION
end

if Spawns.IsValidScope(st.scopeType, st.scopeKey) then return true end

local entries = Spawns.GetScopeEntries(st.scopeType)

if entries[1] then
st.scopeKey = entries[1].key

return true
end

st.scopeKey = ""

return false
end

local function canSendAction()
local st = Spawns.ToolState
local now = CurTime()

if now < st.nextSendAt then
showFeedback(false, "Patientez un instant avant la prochaine action.")

return false
end

st.nextSendAt = now + NET_DEBOUNCE

return true
end

function Spawns.RequestSync(force)
local ply = LocalPlayer()
if not Spawns.CanManage(ply) then return end

local st = Spawns.ToolState
local now = CurTime()

if not force and now < st.nextSyncAt then return end

st.nextSyncAt = now + SYNC_DEBOUNCE
net.Start(Spawns.NET_CHANNEL)
net.WriteUInt(Spawns.ACTION_SYNC, Spawns.ACTION_BITS)
net.SendToServer()
end

function Spawns.SendAdd(scopeType, scopeKey, pos, yaw, label)
if not Spawns.CanManage(LocalPlayer()) then
showFeedback(false, "Permission " .. Spawns.PRIVILEGE .. " requise.")

return false
end

if not canSendAction() then return false end

local cleanLabel = Spawns.CleanLabel(label)
local hasLabel = cleanLabel ~= ""

net.Start(Spawns.NET_CHANNEL)
net.WriteUInt(Spawns.ACTION_ADD, Spawns.ACTION_BITS)
net.WriteUInt(scopeType, 2)
net.WriteString(scopeKey)
net.WriteVector(pos)
net.WriteFloat(yaw)
net.WriteBool(hasLabel)

if hasLabel then
net.WriteString(cleanLabel)
end

net.SendToServer()

return true
end

function Spawns.SendDelete(spawnID)
if not Spawns.CanManage(LocalPlayer()) then
showFeedback(false, "Permission " .. Spawns.PRIVILEGE .. " requise.")

return false
end

if not isnumber(spawnID) or spawnID <= 0 then return false end
if not canSendAction() then return false end

net.Start(Spawns.NET_CHANNEL)
net.WriteUInt(Spawns.ACTION_DELETE, Spawns.ACTION_BITS)
net.WriteUInt(math.floor(spawnID), 24)
net.SendToServer()

return true
end

function Spawns.SendTeleport(spawnID)
if not Spawns.CanManage(LocalPlayer()) then
showFeedback(false, "Permission " .. Spawns.PRIVILEGE .. " requise.")

return false
end

if not isnumber(spawnID) or spawnID <= 0 then return false end
if not canSendAction() then return false end

net.Start(Spawns.NET_CHANNEL)
net.WriteUInt(Spawns.ACTION_TELEPORT, Spawns.ACTION_BITS)
net.WriteUInt(math.floor(spawnID), 24)
net.SendToServer()

return true
end

local function readSyncSnapshot()
local count = net.ReadUInt(9)
local list = {}
local byId = {}
local counts = {
[Spawns.SCOPE_FACTION] = {},
[Spawns.SCOPE_REGIMENT] = {},
[Spawns.SCOPE_JOB] = {},
}

for i = 1, count do
local id = net.ReadUInt(24)
local scopeType = net.ReadUInt(2)
local scopeKey = net.ReadString()
local pos = net.ReadVector()
local yaw = net.ReadFloat()
local hasLabel = net.ReadBool()
local label = hasLabel and net.ReadString() or ""

local point = {
id = id,
scopeType = scopeType,
scopeKey = scopeKey,
pos = pos,
yaw = Spawns.NormalizeYaw(yaw) or 0,
label = label,
}

list[i] = point
byId[id] = point

local bucket = counts[scopeType]

if bucket then
bucket[scopeKey] = (bucket[scopeKey] or 0) + 1
end
end

Spawns.Points = list
Spawns.ById = byId
Spawns.CountsByScope = counts
Spawns.Version = Spawns.Version + 1

hook.Run("ParadoxMRP:SpawnsSynced")
end

net.Receive(Spawns.NET_CHANNEL, function()
local action = net.ReadUInt(Spawns.ACTION_BITS)

if action == Spawns.ACTION_SYNC then
readSyncSnapshot()
end
end)

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK_ID)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function closeActiveConfirm()
local modal = activeConfirm
activeConfirm = nil

if not IsValid(modal) then return end

if not modal.paradoxClosing and isfunction(modal.Close) then
modal:Close()
elseif not modal.paradoxClosing then
modal:Remove()
end
end

function Spawns.IsMenuOpen()
return IsValid(activeMenu)
end

function Spawns.CloseMenu(suppressGameUI)
closeActiveConfirm()

if IsValid(activeMenu) then
activeMenu:Remove()
end

activeMenu = nil

if suppressGameUI then
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = SysTime() + ESCAPE_SUPPRESS_SECONDS
elseif SysTime() >= escSuppressUntil then
detachEscapeHook()
end
end

local function handleEscapePress()
local frameNum = FrameNumber()
if frameNum == escHandledFrame then return end

escHandledFrame = frameNum
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = SysTime() + ESCAPE_SUPPRESS_SECONDS

if IsValid(activeConfirm) or frameNum == confirmClosedFrame then
closeActiveConfirm()
gui.HideGameUI()

return
end

Spawns.CloseMenu(true)
gui.HideGameUI()
end

local function attachEscapeHook()
escWasDown = input.IsKeyDown(KEY_ESCAPE)
wasGameUIOpen = gui.IsGameUIVisible()
escHandledFrame = -1
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK_ID, function()
local now = SysTime()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local gameUIOpen = gui.IsGameUIVisible()
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(activeMenu) then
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

local function bindEntryEscape(entry)
if not IsValid(entry) then return end

local prevTyped = entry.OnKeyCodeTyped
entry.OnKeyCodeTyped = function(self, key)
if key == KEY_ESCAPE then
handleEscapePress()

return true
end

if prevTyped then
return prevTyped(self, key)
end
end
end

local function openConfirmModal(title, detail, onConfirm)
closeActiveConfirm()

local modal = MRPUI.Confirm(title, detail, onConfirm)
activeConfirm = modal

if IsValid(modal) then
local prevRemove = modal.OnRemove
modal.OnRemove = function(self)
if activeConfirm == self then
activeConfirm = nil
end

confirmClosedFrame = FrameNumber()
escSuppressUntil = math.max(escSuppressUntil, SysTime() + ESCAPE_SUPPRESS_SECONDS)

if prevRemove then
prevRemove(self)
end
end
end
end

local function makeSectionLabel(parent, text, topMargin)
local u = UI.Scale
local lbl = UI.Create("DLabel", parent)
lbl:Dock(TOP)
lbl:DockMargin(0, u(topMargin or 8), 0, u(4))
lbl:SetTall(u(18))
lbl:SetFont(MRPUI.Font("meta"))
lbl:SetTextColor(C.muted)
lbl:SetText(text)

return lbl
end

local function styleBtn(btn, label, variant, fontKey)
btn.paradoxVariant = variant
btn:SetFont(MRPUI.Font(fontKey or "section"))
btn:SetText(label)

return btn
end

local function buildCloseButton(frame, fw)
local u = UI.Scale
local btn = vgui.Create("DButton", frame)
btn:SetPos(fw - u(52), u(12))
btn:SetSize(u(32), u(32))
btn:SetText("")
btn:SetTooltip("Fermer (Échap)")

btn.Paint = function(self, w, h)
local bg = self:IsHovered() and colCloseHover or colCloseBg
R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, colCloseBorder, 1)
draw.SimpleText("×", MRPUI.Font("heading"), w * 0.5, h * 0.5 - 1,
colCloseText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

btn.DoClick = function()
if IsValid(frame) then
frame:Remove()
end
end

return btn
end

local function addTargetRow(parent, entry, scopeType, onSelect)
local u = UI.Scale
local st = Spawns.ToolState
local count = Spawns.GetCountForScope(scopeType, entry.key)
local isSelected = st.scopeType == scopeType and st.scopeKey == entry.key
local countText = "[" .. count .. "]"
local accent = entry.color or C.gold

local row = vgui.Create("DButton", parent)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(5))
row:SetTall(u(54))
row:SetText("")

local lastFitW = -1
local fittedLabel = entry.label
local fittedSub = entry.subtitle

row.Paint = function(self, w, h)
local bg = isSelected and colRowSel or (self:IsHovered() and colRowHover or colRowBg)
R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, isSelected and C.gold or C.border, 1)
R.Rect(0, 0, u(4), h, 0, accent)

if lastFitW ~= w then
lastFitW = w
local maxW = math.max(u(80), w - u(82))
fittedLabel = MRPUI.FitText(entry.label, MRPUI.Font("action"), maxW)
fittedSub = MRPUI.FitText(entry.subtitle, MRPUI.Font("meta12"), maxW)
end

draw.SimpleText(fittedLabel, MRPUI.Font("action"), u(14), u(9),
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(fittedSub, MRPUI.Font("meta12"), u(14), u(31),
C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

local bw = u(46)
local bx = w - bw - u(10)
local by = math.floor((h - u(24)) * 0.5)
R.Rect(bx, by, bw, u(24), 0, colCountBg)
R.Outline(bx, by, bw, u(24), 0, count > 0 and C.gold or C.border, 1)
draw.SimpleText(countText, MRPUI.Font("meta12"), bx + bw * 0.5, by + u(12),
count > 0 and C.gold or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

row.DoClick = function()
onSelect(entry.key)
end
end

local function addPlacedSpawnRow(parent, pt)
local u = UI.Scale
local meta = Spawns.ResolveScopeMeta(pt.scopeType, pt.scopeKey)
local titleLine = "#" .. pt.id .. " · [" .. meta.badge .. "] " .. meta.label
local labelSuffix = pt.label ~= "" and (" · " .. pt.label) or ""
local coordLine = string.format(
"X %d · Y %d · Z %d · %d°%s",
math.floor(pt.pos.x + 0.5),
math.floor(pt.pos.y + 0.5),
math.floor(pt.pos.z + 0.5),
Spawns.FormatYawDeg(pt.yaw),
labelSuffix
)
local stripeCol = meta.color or C.gold
local badgeCol = meta.scopeColor or C.gold

local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(6))
row:SetTall(u(68))
row:DockPadding(u(12), u(8), u(10), u(8))

local lastFitW = -1
local fittedTitle = titleLine
local fittedCoord = coordLine

row.Paint = function(self, w, h)
local bg = self:IsHovered() and colRowHover or colRowBg
R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, C.border, 1)
R.Rect(0, 0, u(4), h, 0, stripeCol)

if lastFitW ~= w then
lastFitW = w
local maxW = math.max(u(80), w - u(194))
fittedTitle = MRPUI.FitText(titleLine, MRPUI.Font("section"), maxW)
fittedCoord = MRPUI.FitText(coordLine, MRPUI.Font("meta12"), maxW)
end

draw.SimpleText(fittedTitle, MRPUI.Font("section"), u(14), u(10),
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(fittedCoord, MRPUI.Font("meta12"), u(14), u(38),
badgeCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local btnWrap = vgui.Create("EditablePanel", row)
btnWrap:Dock(RIGHT)
btnWrap:SetWide(u(156))
btnWrap:DockMargin(u(8), u(10), 0, u(10))

local delBtn = styleBtn(MRPUI.LayoutButton(btnWrap), "SUPPRIMER", "danger", "meta12")
delBtn:Dock(RIGHT)
delBtn:SetWide(u(96))
delBtn.DoClick = function()
local detail = string.format("Supprimer définitivement le spawn #%d (%s · %s) ?",
pt.id, meta.badge, meta.label)

openConfirmModal("Supprimer le point d'apparition", detail, function()
Spawns.SendDelete(pt.id)
end)
end

local tpBtn = styleBtn(MRPUI.LayoutButton(btnWrap), "TP", "secondary", "meta12")
tpBtn:Dock(RIGHT)
tpBtn:DockMargin(0, 0, u(6), 0)
tpBtn:SetWide(u(52))
tpBtn:SetTooltip("Téléporter sur ce point d'apparition")
tpBtn.DoClick = function()
Spawns.SendTeleport(pt.id)
end
end

local function buildYawControls(parent, u)
local st = Spawns.ToolState

makeSectionLabel(parent, "ORIENTATION À L'APPARITION", 8)

local modeRow = vgui.Create("EditablePanel", parent)
modeRow:Dock(TOP)
modeRow:SetTall(u(34))

local lookBtn = MRPUI.LayoutButton(modeRow)
local manualBtn = MRPUI.LayoutButton(modeRow)

local yawRow = vgui.Create("EditablePanel", parent)
yawRow:Dock(TOP)
yawRow:DockMargin(0, u(6), 0, 0)
yawRow:SetTall(u(34))

local minusBtn = styleBtn(MRPUI.LayoutButton(yawRow), "-15°", "ghost", "meta")
minusBtn:Dock(LEFT)
minusBtn:SetWide(u(66))

local plusBtn = styleBtn(MRPUI.LayoutButton(yawRow), "+15°", "ghost", "meta")
plusBtn:Dock(RIGHT)
plusBtn:SetWide(u(66))

local yawReadout = vgui.Create("DPanel", yawRow)
yawReadout:Dock(FILL)
yawReadout:DockMargin(u(6), 0, u(6), 0)

local yawDisplayText = ""

local function refreshYawUI()
lookBtn.paradoxVariant = st.usePlayerYaw and "primary" or "ghost"
manualBtn.paradoxVariant = (not st.usePlayerYaw) and "primary" or "ghost"

if st.usePlayerYaw then
yawDisplayText = "Mode auto : suit votre regard"
else
yawDisplayText = "Angle manuel : " .. Spawns.FormatYawDeg(st.yaw) .. "°"
end
end

yawReadout.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colCountBg)
R.Outline(0, 0, w, h, 0, C.border, 1)
draw.SimpleText(yawDisplayText, MRPUI.Font("meta"), w * 0.5, h * 0.5,
st.usePlayerYaw and C.muted or C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

lookBtn:Dock(LEFT)
styleBtn(lookBtn, "DIRECTION DU REGARD", "primary", "meta12")
lookBtn.DoClick = function()
st.usePlayerYaw = true
refreshYawUI()
end

manualBtn:Dock(FILL)
manualBtn:DockMargin(u(6), 0, 0, 0)
styleBtn(manualBtn, "YAW MANUEL", "ghost", "meta12")
manualBtn.DoClick = function()
st.usePlayerYaw = false
refreshYawUI()
end

modeRow.PerformLayout = function(_, w)
lookBtn:SetWide(math.floor((w - u(6)) * 0.54))
end

local function stepManualYaw(delta)
st.usePlayerYaw = false
st.yaw = Spawns.NormalizeYaw((st.yaw or 0) + delta) or 0
refreshYawUI()
end

minusBtn.DoClick = function()
stepManualYaw(-Spawns.YAW_STEP)
end

plusBtn.DoClick = function()
stepManualYaw(Spawns.YAW_STEP)
end

refreshYawUI()
end

local function buildLeftColumn(leftCol, u, onSelectionChanged)
local st = Spawns.ToolState

local tabRow = vgui.Create("EditablePanel", leftCol)
tabRow:Dock(TOP)
tabRow:SetTall(u(38))
tabRow:DockMargin(0, 0, 0, u(8))

local tabDefs = {
{scope = Spawns.SCOPE_FACTION, title = "FACTION"},
{scope = Spawns.SCOPE_REGIMENT, title = "RÉGIMENT"},
{scope = Spawns.SCOPE_JOB, title = "MÉTIER"},
}
local tabButtons = {}

local searchEntry = UI.SearchEntry(leftCol, "Filtrer faction, régiment ou métier...", true)
local searchFrame = searchEntry:GetParent()
searchFrame:Dock(TOP)
searchFrame:SetTall(u(40))
searchFrame:DockMargin(0, 0, 0, u(8))
MRPUI.StyleSearch(searchFrame, u)
bindEntryEscape(searchEntry)

local bottomCard = vgui.Create("DPanel", leftCol)
bottomCard:Dock(BOTTOM)
bottomCard:SetTall(u(190))
bottomCard:DockMargin(0, u(8), 0, 0)
bottomCard:DockPadding(u(12), u(8), u(12), u(12))
bottomCard.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colCardBg)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

makeSectionLabel(bottomCard, "LIBELLÉ OPTIONNEL (EX : CASERNE NORD)", 2)
local labelFrame = UI.TextEntry(bottomCard)
labelFrame:Dock(TOP)
labelFrame:SetTall(u(36))
labelFrame.Entry:SetFont(MRPUI.Font("meta"))
labelFrame.Entry:SetPlaceholderText("Optionnel (max 48 caractères)...")
labelFrame.Entry:SetUpdateOnType(true)
labelFrame.Entry:SetValue(st.label or "")
labelFrame.Entry.OnValueChange = function(_, val)
st.label = Spawns.CleanLabel(val or "")
end
bindEntryEscape(labelFrame.Entry)

buildYawControls(bottomCard, u)

local targetScroll = UI.Scroll(leftCol)
targetScroll.paradoxCanvasPadding = 0
local targetCanvas = targetScroll:GetCanvas()

local function refreshTabs()
for i = 1, #tabButtons do
local item = tabButtons[i]
local cnt = Spawns.GetTotalCountForScopeType(item.scope)
item.btn.paradoxVariant = st.scopeType == item.scope and "primary" or "ghost"
item.btn:SetText(item.title .. " (" .. cnt .. ")")
end
end

local function populateTargets()
if not IsValid(targetCanvas) then return end

targetCanvas:Clear()
refreshTabs()

local entries = Spawns.GetScopeEntries(st.scopeType)
local query = string.lower(string.Trim(searchEntry:GetValue() or ""))
local shown = 0

for i = 1, #entries do
local entry = entries[i]

if query == "" or string.find(entry.searchText, query, 1, true) then
shown = shown + 1
addTargetRow(targetCanvas, entry, st.scopeType, function(key)
st.scopeKey = key
populateTargets()
onSelectionChanged()
end)
end
end

if shown == 0 then
UI.EmptyNotice(targetScroll, "Aucune cible enregistrée ne correspond.")
end
end

for i = 1, #tabDefs do
local def = tabDefs[i]
local btn = styleBtn(MRPUI.LayoutButton(tabRow), def.title, "ghost", "meta12")
btn:Dock(LEFT)

if i > 1 then
btn:DockMargin(u(6), 0, 0, 0)
end

btn.DoClick = function()
if st.scopeType == def.scope then return end

st.scopeType = def.scope
st.scopeKey = ""
Spawns.EnsureSelectedScope()
populateTargets()
onSelectionChanged()
end

tabButtons[i] = {scope = def.scope, title = def.title, btn = btn}
end

tabRow.PerformLayout = function(_, w)
local gap = u(6)
local tabW = math.floor((w - gap * 2) / 3)

for i = 1, #tabButtons do
local btn = tabButtons[i].btn
btn:SetWide(i == 3 and (w - gap * 2 - tabW * 2) or tabW)
end
end

searchEntry.OnValueChange = function()
populateTargets()
end

return populateTargets
end

local function buildRightColumn(rightCol, u)
local st = Spawns.ToolState

local topBar = vgui.Create("EditablePanel", rightCol)
topBar:Dock(TOP)
topBar:SetTall(u(38))
topBar:DockMargin(0, 0, 0, u(8))

local countTitle = ""
local headerLbl = vgui.Create("DPanel", topBar)
headerLbl:Dock(FILL)
headerLbl.Paint = function(_, _, h)
draw.SimpleText(countTitle, MRPUI.Font("action"), 0, h * 0.5,
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local refreshBtn = styleBtn(MRPUI.LayoutButton(topBar), "SYNC", "ghost", "meta12")
refreshBtn:Dock(RIGHT)
refreshBtn:SetWide(u(64))
refreshBtn:DockMargin(u(6), 0, 0, 0)
refreshBtn.DoClick = function()
Spawns.RequestSync(true)
end

local filterBtn = styleBtn(MRPUI.LayoutButton(topBar), "TOUS LES SPAWNS", "secondary", "meta12")
filterBtn:Dock(RIGHT)
filterBtn:SetWide(u(148))

local listScroll = UI.Scroll(rightCol)
listScroll.paradoxCanvasPadding = 0
local listCanvas = listScroll:GetCanvas()

local function populatePlacedSpawns()
if not IsValid(listCanvas) then return end

listCanvas:Clear()
filterBtn:SetText(st.filterScopeOnly and "CIBLE ACTIVE" or "TOUS LES SPAWNS")
filterBtn.paradoxVariant = st.filterScopeOnly and "primary" or "secondary"

local total = #Spawns.Points
local shown = 0

for i = 1, total do
local pt = Spawns.Points[i]
local match = not st.filterScopeOnly
or (pt.scopeType == st.scopeType and pt.scopeKey == st.scopeKey)

if match then
shown = shown + 1
addPlacedSpawnRow(listCanvas, pt)
end
end

countTitle = string.format("POINTS POSÉS · %d / %d", shown, Spawns.MAX_SPAWNS_PER_MAP)

if shown == 0 then
local emptyMsg = st.filterScopeOnly
and "Aucun point posé pour la cible sélectionnée."
or "Aucun point d'apparition défini sur cette carte."
UI.EmptyNotice(listScroll, emptyMsg)
end
end

filterBtn.DoClick = function()
st.filterScopeOnly = not st.filterScopeOnly
populatePlacedSpawns()
end

return populatePlacedSpawns
end

function Spawns.OpenMenu()
if not Spawns.CanManage(LocalPlayer()) then
showFeedback(false, "Permission " .. Spawns.PRIVILEGE .. " requise.")

return
end

Spawns.CloseMenu(false)
detachEscapeHook()
Spawns.EnsureSelectedScope()
Spawns.RequestSync(false)

local u = UI.Scale
local fw = math.min(ScrW() - u(64), u(1040))
local fh = math.min(ScrH() - u(64), u(690))
local mapLabel = game.GetMap()

local frame = vgui.Create("DFrame")
activeMenu = frame
frame:SetSize(fw, fh)
frame:Center()
frame:SetTitle("")
frame:ShowCloseButton(false)
frame:SetDraggable(true)
frame:MakePopup()
frame:SetKeyboardInputEnabled(true)
frame:DockPadding(u(20), u(62), u(20), u(18))

frame.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colPanelBg)
R.Outline(0, 0, w, h, 0, colBorder, 1)
R.Rect(0, 0, w, u(3), 0, C.gold)
R.Rect(u(20), u(54), w - u(40), 1, 0, C.border)
draw.SimpleText("OUTIL SPAWNS · POINTS D'APPARITION JOUEURS", MRPUI.Font("heading"),
u(20), u(16), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(mapLabel, MRPUI.Font("meta"),
w - u(68), u(20), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

frame.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then
handleEscapePress()
end
end

attachEscapeHook()

buildCloseButton(frame, fw)

local body = vgui.Create("EditablePanel", frame)
body:Dock(FILL)

local leftCol = vgui.Create("EditablePanel", body)
leftCol:Dock(LEFT)
leftCol:SetWide(math.floor((fw - u(56)) * 0.46))
leftCol:DockMargin(0, 0, u(16), 0)

local rightCol = vgui.Create("EditablePanel", body)
rightCol:Dock(FILL)

local refreshPlaced = buildRightColumn(rightCol, u)
local refreshTargets = buildLeftColumn(leftCol, u, refreshPlaced)

refreshTargets()
refreshPlaced()

hook.Add("ParadoxMRP:SpawnsSynced", SYNC_HOOK_ID, function()
if not IsValid(frame) then return end

refreshTargets()
refreshPlaced()
end)

frame.OnRemove = function()
hook.Remove("ParadoxMRP:SpawnsSynced", SYNC_HOOK_ID)
closeActiveConfirm()

if activeMenu == frame then
activeMenu = nil
end

if SysTime() >= escSuppressUntil then
detachEscapeHook()
end
end
end

