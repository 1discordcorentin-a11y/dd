-- oink.industries
-- lua source: @militaryrp/gamemode/modules/f4menu/cl_f4menu.lua
local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local R, C = UI.Renderer, UI.Theme.colors
local F4, Binds = ParadoxMRP.F4, ParadoxMRP.Binds
local S = F4._cl
local function canManageBase()
return IsValid(LocalPlayer()) and LocalPlayer():IsSuperAdmin() and MarnalMiradors ~= nil
end
local function buildBases(body,u)
if not canManageBase() then return end
local w,h=body:GetWide(),body:GetTall()
local width=math.min(w-u(50),u(910))
local left,top=math.floor((w-width)/2),math.floor((h-u(320))/2)
S.label(body,"FORTIFICATIONS","headline",left,top,width,u(64))
for i,base in ipairs({{"france","Base française"},{"russie","Base russe"}}) do
local y=top+u(80+(i-1)*114)
local row=vgui.Create("EditablePanel",body)
row:SetPos(left,y)
row:SetSize(width,u(102))
row.Paint=function(_,rw,rh)
R.Rect(0,0,rw,rh,0,Color(25,34,41,220))
R.Rect(0,rh-1,rw,1,0,C.line)
MRPUI.DrawText(base[2],"action",u(30),rh/2,C.text,0,1)
end
for n,state in ipairs({"on","off"}) do
local btn=MRPUI.LayoutButton(row)
btn:SetPos(width-u(n==1 and 290 or 150),u(20))
btn:SetSize(u(128),u(62))
btn:SetText("")
btn.Paint=function(self,bw,bh)
local selected=GetGlobalBool("MRP_Miradors_"..base[1],false)==(n==1)
local color=n==1 and Color(57,115,91) or Color(144,64,60)
R.Rect(0,0,bw,bh,u(4),selected and color or (self:IsHovered() and Color(83,102,117,60) or C.transparent))
MRPUI.DrawText(string.upper(state),"action",bw/2,bh/2,selected and C.text or C.muted,1,1)
return true
end
btn.DoClick=function()
if canManageBase() then RunConsoleCommand("mrp_fortification",base[1],state) end
end
end
end
end

local tabs = {
{id = "jobs", name = "MÉTIERS", width = 164, build = S.buildJobsView},
{id = "map", name = "CARTE", width = 142, build = ParadoxMRP.CapturePoints.BuildTacticalMapView},
{id = "progression", name = "PROGRESSION", width = 190, build = S.buildProgressionView},
{id = "settings", name = "RÉGLAGES", width = 176, build = S.buildSettingsView},
}
table.insert(tabs,{id="base",name="BASE",width=112,build=buildBases})
local byID = {}
for _, tab in ipairs(tabs) do byID[tab.id] = tab end


local activeBlue, activeGreen = Color(83, 102, 117, 48), Color(98, 116, 83, 48)
local hoverBlue, hoverGreen = Color(83, 102, 117, 27), Color(98, 116, 83, 27)

local keyEdge = MRPUI.Swatch(99, 105, 113)
local function drawKey(x, y, key, label, width, u)

local half = u(15)
R.Rect(x + 1, y - half, width - 2, 2, 0, keyEdge)
R.Rect(x + 1, y + half - 1, width - 2, 2, 0, keyEdge)
R.Rect(x, y - half + 1, 1, half * 2 - 1, 0, C.muted)
R.Rect(x + width - 1, y - half + 1, 1, half * 2 - 1, 0, C.muted)
MRPUI.DrawText(key, "footerKey", x + width / 2 - u(1), y, C.text, 1, 1)
MRPUI.DrawText(label, "footerLabel", x + width + u(14), y, C.text, 0, 1)
end

S.drawKey = drawKey

local function buildHeader(root, u, pad, w, h)
local ply = LocalPlayer()
local char = ply:GetChar()
local rank = ParadoxMRP.Ranks.GetPlayerRank(ply)
local grade = rank and (rank.short or rank.name) or ""
local regiment = ParadoxMRP.JobRegiments[char:GetRegimentID()]
local side = regiment and regiment.short or S.regimentName(S.currentJob(ply))
local russian = char:GetFaction() == "russie"
local activeTint = russian and activeGreen or activeBlue
local hovered = russian and hoverGreen or hoverBlue
local x = pad + u(263)
local header = u(116)
local close = MRPUI.LayoutButton(root)

local clearance = header - 1 - u(48)
close.mrpHalfEdge = clearance % 2 == 1
close:SetPos(w - pad - u(48), math.floor(clearance / 2))
close:SetSize(u(48), u(48) + clearance % 2)
close:SetText("")
close.paradoxVariant, close.paradoxIcon = "icon", "close"
close.DoClick = F4.Close

S.label(root, "QG", "headline", pad + u(100), 0, u(94), header)
for _, tab in ipairs(tabs) do
if tab.id ~= "base" or canManageBase() then
local button = MRPUI.LayoutButton(root)
button:SetPos(x, 0)
button:SetSize(u(tab.width), header)
button:SetText(tab.name)
button:SetFont(MRPUI.Font("action"))
button.Paint = function(self, bw, bh)
local active = tab.id == S.activeView
local hot = self:IsHovered() or self:HasFocus()
if active or hot then R.Gradient(0, 0, bw, bh - 1, 0, C.transparent, active and activeTint or hovered, true) end
if active then R.Rect(0, bh - u(4) - 1, bw, u(4), 0, C.gold) end
MRPUI.DrawText(tab.name, "action", bw / 2, bh / 2, (active or hot) and C.text or C.muted, 1, 1)
return true
end
button.DoClick = function()
if S.activeView ~= tab.id then F4.Open(tab.id) end
end
x = x + u(tab.width + 20)
end
end

local switchLabel = "PERSONNAGES"
local switchW = math.max(u(160), MRPUI.TextWidth(switchLabel, "action") + u(56))
local switchGap = u(24)
local maxWidth = math.max(u(140), w - pad - u(188) - x - switchW - switchGap)
local name = MRPUI.FitText(S.upper(char:GetName()), MRPUI.Font("action"), maxWidth)
local unit = MRPUI.FitText(grade .. "  /  " .. side, MRPUI.Font("meta"), maxWidth)
local nameWidth = MRPUI.TextWidth(name, "action")
local unitWidth = MRPUI.TextWidth(unit, "meta")
local space = math.min(maxWidth, math.max(u(152), nameWidth, unitWidth) + u(4))
local start = w - pad - u(184) - space

local switchBtn = MRPUI.LayoutButton(root)
switchBtn:SetPos(start - switchGap - switchW, math.floor(clearance / 2))
switchBtn:SetSize(switchW, u(48))
switchBtn:SetContentAlignment(4)
switchBtn:SetTextInset(u(40), 0)
switchBtn:SetText(switchLabel)

local det = ParadoxMRP.Detention
local med = MarnalMedical
local inVehicle = ply:InVehicle()
local detained = det and det.IsIncapacitated and det.IsIncapacitated(ply)
local medBlocked = med and med.BlockCharacterChange and med.BlockCharacterChange(ply)

if detained or medBlocked or inVehicle then
switchBtn:SetEnabled(false)
switchBtn:SetTooltip(
(detained or medBlocked) and "Impossible de changer de personnage dans cet état."
or "Sortez du véhicule avant de changer de personnage."
)
else
switchBtn:SetTooltip("Revenir à l'écran de sélection des personnages")
end

switchBtn.PaintOver = function(self, _, bh)
UI.Icon("group", u(14), math.floor((bh - u(18)) / 2), u(18), self:IsEnabled() and C.text or C.disabled)
end

switchBtn.DoClick = function()
S.stopCapture()
S.openConfirmModal(
u,
"Changer de personnage ?",
{"Quitter le personnage actif pour revenir à la sélection ?"},
"Changer",
"primary",
function()
F4.Close()
RunConsoleCommand("paradoxmrp_leave")
end
)
end

S.label(root, name, "action", start, u(30), space, u(32))
S.label(root, unit, "meta", start, u(60), space, u(25), C.muted)
local portrait = MRPUI.ModelPreview(root, ply:GetModel(), w - pad - u(160), u(30), u(56), u(56), {head = true})
S.dressPreview(portrait, ply)
portrait.PaintOver = function(_, pw, ph)
R.Outline(0, 0, pw, ph, u(3), C.goldLight)
end

local time = S.label(root, os.date("%H:%M"), "meta", w - pad - u(80), h - u(88), u(70), u(88), C.muted, 6)
local channels = {}
for i, scope in ipairs(ParadoxMRP.Radio.Scopes) do channels[i] = S.upper(scope) end
local key = Binds.GetKeyLabel("f4")
local function keyWidth()
return math.max(u(40), MRPUI.TextWidth(key, "meta") + u(22))
end
local width = keyWidth()
local nextClock = RealTime() + 1
time.Think = function(self)
if RealTime() < nextClock then return end
nextClock = RealTime() + 1
local current = Binds.GetKeyLabel("f4")
if current ~= key then
key = current
width = keyWidth()
end
self:SetText(os.date("%H:%M"))
end
root.Paint = function(self, rw, rh)
MRPUI.DrawBrand(pad + u(40), u(58), u(56))
R.Rect(pad + u(202), u(38), 1, u(39), 0, C.line)
R.Rect(pad, header - 1, rw - 2 * pad, 1, 0, C.line)
R.Rect(pad, rh - u(88), rw - 2 * pad, 1, 0, C.line)
drawKey(pad, rh - u(44), "ÉCHAP", "Retour", u(68), u)
drawKey(pad + u(176), rh - u(44), key, "Fermer", width, u)
local radio = ParadoxMRP.Radio
local state = radio and radio.Client
if state and state.available then
local channel = state.power and (channels[state.scope] or "HORS CANAL") or "ÉTEINTE"
UI.Icon("radio", rw - pad - u(329), rh - u(56), u(24), C.text)
MRPUI.DrawText(channel, "meta", rw - pad - u(291), rh - u(44), C.muted, 0, 1)
R.Rect(rw - pad - u(105), rh - u(56), 1, u(24), 0, C.line)
end
UI.Icon("clock", rw - pad - u(90), rh - u(56), u(24), C.text)
end
end

local function renderCurrentView()
local root = S.overlay
if not IsValid(root) then return end
if not IsValid(LocalPlayer()) or not LocalPlayer():GetChar() then F4.Close(true) return end

S.closeModal()
S.stopCapture()
root:Clear()
local w, h = ScrW(), ScrH()
root:SetSize(w, h)
local scale = math.min(w / 1920, h / 1080)
local function u(n) return math.floor(n * scale + 0.5) end
local pad = math.max(u(72), math.floor((w - u(1776)) / 2))
buildHeader(root, u, pad, w, h)
local map = S.activeView == "map"
local inset = map and 0 or pad
local body = vgui.Create("EditablePanel", root)
body:SetPos(inset, u(116))
body:SetSize(w - inset * 2, h - u(116) - u(88))
byID[S.activeView].build(body, u, map)
root:RequestFocus()
end

local ESCAPE_HOOK = "ParadoxMRP:F4Escape"
local ESCAPE_SUPPRESS_SECONDS = 0.12
local SHORTCUT_COOLDOWN = 0.3
local escWasDown = false
local wasGameUIOpen = false
local escHandledFrame = -1
local escSuppressUntil = 0
local lastMapKey = 0
local mapKeyWasDown = false
local lastF4Key = 0
local f4KeyWasDown = false
local shortcutHandledFrame = -1

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
lastMapKey = 0
mapKeyWasDown = false
lastF4Key = 0
f4KeyWasDown = false
shortcutHandledFrame = -1
end

local function handleEscapePress()
local frame = FrameNumber()

if frame == escHandledFrame then return end

escHandledFrame = frame
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = SysTime() + ESCAPE_SUPPRESS_SECONDS

if S.capturingActionID then
hook.Run("ParadoxMRP:CaptureBindKey", KEY_ESCAPE)
gui.HideGameUI()

return
end

if IsValid(S.activeModal) then
S.closeModal()
gui.HideGameUI()

return
end

F4.Close()
gui.HideGameUI()
end

local function handleShortcutKey(key)
local frame = FrameNumber()

if frame == shortcutHandledFrame then return end
if CurTime() < (S.toggleCooldown or 0) then return end
if S.capturingActionID or gui.IsConsoleVisible() or gui.IsGameUIVisible() then return end

local focus = vgui.GetKeyboardFocus()

if IsValid(focus) and focus.ClassName == "DTextEntry" then return end

local f4Key = Binds.GetKey("f4") or 0
local mapKey = Binds.GetKey("map") or 0

if f4Key > 0 and key == f4Key then
shortcutHandledFrame = frame
S.toggleCooldown = CurTime() + SHORTCUT_COOLDOWN
F4.Close()
elseif mapKey > 0 and key == mapKey and not IsValid(S.activeModal) then
shortcutHandledFrame = frame
S.toggleCooldown = CurTime() + SHORTCUT_COOLDOWN

if S.activeView == "map" then
F4.Close()
else
F4.Open("map")
end
end
end

local function pollShortcutKeys(gameUIOpen)
local curMapKey = Binds.GetKey("map") or 0
local curF4Key = Binds.GetKey("f4") or 0

if curMapKey ~= lastMapKey then
lastMapKey = curMapKey
mapKeyWasDown = curMapKey > 0 and input.IsKeyDown(curMapKey) or false
end

if curF4Key ~= lastF4Key then
lastF4Key = curF4Key
f4KeyWasDown = curF4Key > 0 and input.IsKeyDown(curF4Key) or false
end

local mapDown = curMapKey > 0 and input.IsKeyDown(curMapKey) or false
local f4Down = curF4Key > 0 and input.IsKeyDown(curF4Key) or false
local mapRising = curMapKey > 0 and mapDown and not mapKeyWasDown
local f4Rising = curF4Key > 0 and f4Down and not f4KeyWasDown
mapKeyWasDown = mapDown
f4KeyWasDown = f4Down

if S.capturingActionID or gameUIOpen or gui.IsConsoleVisible() then return end

if mapRising then
handleShortcutKey(curMapKey)
elseif f4Rising then
handleShortcutKey(curF4Key)
end
end

local function attachEscapeHook()
escWasDown = input.IsKeyDown(KEY_ESCAPE)
wasGameUIOpen = gui.IsGameUIVisible()
escHandledFrame = -1
escSuppressUntil = 0
lastMapKey = Binds.GetKey("map") or 0
mapKeyWasDown = lastMapKey > 0 and input.IsKeyDown(lastMapKey) or false
lastF4Key = Binds.GetKey("f4") or 0
f4KeyWasDown = lastF4Key > 0 and input.IsKeyDown(lastF4Key) or false
shortcutHandledFrame = FrameNumber()

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = SysTime()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local gameUIOpen = gui.IsGameUIVisible()
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(S.overlay) then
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

return
end

pollShortcutKeys(gameUIOpen)
end)
end

function F4.Open(targetView)
local ply = LocalPlayer()
if not IsValid(ply) or not ply:GetChar() then return end
if targetView == "base" and not canManageBase() then return end
S.activeView = byID[targetView] and targetView or "jobs"
if IsValid(S.overlay) then return renderCurrentView() end

S.overlay = MRPUI.CreateOverlay("ParadoxMRPF4Menu")
local character = ply:GetChar()
local adminAtOpen = canManageBase()
S.overlay.Think = function()
if adminAtOpen ~= canManageBase() then F4.Close(true) return end
if not IsValid(ply) or ply:GetChar() ~= character then F4.Close(true) end
end
S.overlay.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then
handleEscapePress()

return
end

if S.capturingActionID then
hook.Run("ParadoxMRP:CaptureBindKey", key)

return
end


if key == lastMapKey then
if mapKeyWasDown then return end
mapKeyWasDown = true
end
handleShortcutKey(key)
end
S.overlay.OnRemove = function(self)
if S.overlay ~= self then return end
S.stopCapture()
S.closeModal()
S.toggleCooldown = math.max(S.toggleCooldown or 0, CurTime() + 0.25)
S.overlay = nil

if SysTime() >= escSuppressUntil then
detachEscapeHook()
end
end
attachEscapeHook()
renderCurrentView()
end

function F4.Toggle()
if F4.IsOpen() then F4.Close() else F4.Open("jobs") end
end

hook.Add("OnScreenSizeChanged", "ParadoxMRP:F4Size", renderCurrentView)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:F4Scale", renderCurrentView)
hook.Add("PlayerButtonDown", "ParadoxMRP:ToggleF4Key", function(_, key)
if key ~= Binds.GetKey("f4") or not IsFirstTimePredicted() or not Binds.CanTriggerShortcut() then return end
if CurTime() < S.toggleCooldown then return end
S.toggleCooldown = CurTime() + 0.3
F4.Toggle()
end)

concommand.Add("paradoxmrp_f4", F4.Toggle)


