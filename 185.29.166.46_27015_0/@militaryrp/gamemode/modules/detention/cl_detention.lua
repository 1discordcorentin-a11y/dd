-- oink.industries
-- lua source: @militaryrp/gamemode/modules/detention/cl_detention.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local Detention = ParadoxMRP.Detention

local colBlackout = Color(14, 15, 17, 246)
local colText = Color(241, 240, 234, 255)
local colMuted = Color(166, 169, 174, 255)
local colAmber = Color(231, 197, 114, 255)
local colDanger = Color(255, 107, 97, 255)
local colKeyBg = Color(16, 17, 19, 210)
local colKeyBorder = Color(241, 240, 234, 48)
local keyCooldown = 0
local struggleCooldown = 0
local searchWindow

local function sendAction(action, target, extra)
net.Start("ParadoxMRP:DetentionAction")
net.WriteString(action)
if target then net.WriteEntity(target) end
if extra then net.WriteString(extra) end
net.SendToServer()
end

hook.Add("PlayerButtonDown", "ParadoxMRP:DetentionKeys", function(_, button)
local Binds = ParadoxMRP.Binds
if not IsFirstTimePredicted() then return end
if Binds and not Binds.CanTriggerShortcut() then return end
if not Binds and (gui.IsGameUIVisible() or vgui.GetKeyboardFocus()) then return end
local ply = LocalPlayer()
if not IsValid(ply) or not ply:Alive() or not ply:GetChar() then return end

local struggleKey = Binds and Binds.GetKey("struggle") or KEY_SPACE

if Detention.Config.surrenderEnabled then
local surrenderKey = Binds and Binds.GetKey("surrender") or KEY_T

if button == surrenderKey and CurTime() >= keyCooldown then
keyCooldown = CurTime() + 0.5
sendAction("surrender")

return
end
end

if button == struggleKey and Detention.GetCuffType(ply) == "zipties" and CurTime() >= struggleCooldown then
struggleCooldown = CurTime() + 0.25
sendAction("struggle")
end
end)

net.Receive("ParadoxMRP:DetentionSearchResult", function()
local target = net.ReadEntity()
local count = net.ReadUInt(5)
local weps = {}
for _ = 1, count do
weps[#weps + 1] = net.ReadString()
end
if not IsValid(target) then return end
if IsValid(searchWindow) then searchWindow:Close() end

local S = UI.Scale
local name = ParadoxMRP.Identity and ParadoxMRP.Identity.GetDisplayName(target, LocalPlayer()) or "Inconnu"
searchWindow = UI.Window("Fouille — " .. name, S(420), S(380), true)
local scroll = UI.Scroll(searchWindow.Body)
if #weps == 0 then
UI.EmptyNotice(scroll, "Aucune arme confiscable sur ce prisonnier.")
return
end
for _, cls in ipairs(weps) do
local row = UI.Create("DPanel", scroll:GetCanvas())
row:Dock(TOP)
row:DockMargin(0, 0, 0, S(6))
row:SetTall(S(46))
row:DockPadding(S(10), S(6), S(10), S(6))

local take = UI.Create("DButton", row)
take.paradoxVariant = "danger"
take:Dock(RIGHT)
take:SetWide(S(110))
take:SetText("Confisquer")
take.DoClick = function()
sendAction("confiscate", target, cls)
row:Remove()
end

local lbl = UI.Create("DLabel", row)
lbl:Dock(FILL)
lbl:SetFont(UI.GetFont("body14"))
lbl:SetTextColor(C.text)
lbl:SetText(cls)
end
end)

function Detention.OpenInteractMenu(target)
if not IsValid(target) or not Detention.IsCuffed(target) then return end
local menu = UI.Create("DMenu")
menu:AddOption("Traîner / Lâcher", function() sendAction("toggle_drag", target) end)
menu:AddOption("Attacher ici", function() sendAction("tie_here", target) end)
menu:AddOption("Bandeau sur les yeux", function() sendAction("toggle_blindfold", target) end)
menu:AddOption("Bâillonner / Retirer bâillon", function() sendAction("toggle_gag", target) end)
menu:AddOption("Fouiller", function() sendAction("search", target) end)
menu:AddOption("Embarquer dans le véhicule visé", function() sendAction("put_in_vehicle", target) end)
menu:AddOption("Libérer", function() sendAction("release", target) end)
menu:Open()
end

hook.Add("HUDPaint", "ParadoxMRP:DetentionOverlays", function()
local ply = LocalPlayer()

if not IsValid(ply) or not ply:Alive() then return end

local sw, sh = ScrW(), ScrH()
local S = UI.Scale
local knocked = Detention.IsKnockedOut(ply)

if knocked or Detention.IsBlindfolded(ply) then
surface.SetDrawColor(colBlackout.r, colBlackout.g, colBlackout.b, colBlackout.a)
surface.DrawRect(0, 0, sw, sh)
local cx, cy = sw * 0.5, sh * 0.48
local iconName = knocked and "heart" or "eye_off"

if UI.Icon and UI.Icons and UI.Icons[iconName] then
UI.Icon(iconName, cx - S(14), cy - S(56), S(28), colMuted)
end

draw.SimpleText(
knocked and "INCONSCIENT" or "BANDEAU SUR LES YEUX",
UI.GetFont("heading"),
cx,
cy,
colText,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
draw.SimpleText(
knocked and "En attente d'assistance" or "Vision obstruée",
UI.GetFont("body14"),
cx,
cy + S(34),
colMuted,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

local iconName, label, keyHint, actionHint, rightValue, accentCol

if Detention.IsJailed(ply) then
local rem = math.max(0, math.ceil(ply:GetNWFloat("ParadoxMRP:JailedUntil", 0) - CurTime()))
iconName, label, accentCol = "clock", "CELLULE", colAmber
actionHint = "Peine restante"
rightValue = string.format("%02d:%02d", math.floor(rem / 60), rem % 60)
elseif Detention.IsCuffed(ply) then
local struggleLbl = ParadoxMRP.Binds and ParadoxMRP.Binds.GetKeyLabel("struggle") or "Espace"
local isZipties = Detention.GetCuffType(ply) == "zipties"
iconName = isZipties and "link" or "lock"
label = isZipties and "SERFLEX" or "MENOTTÉ"

if Detention.IsGagged(ply) then label = label .. " · BÂILLONNÉ" end

accentCol = isZipties and colAmber or colDanger

if isZipties then
keyHint = struggleLbl
actionHint = "Lutter"
end
elseif Detention.IsGagged(ply) then
iconName, label, accentCol = "mute", "BÂILLONNÉ", colAmber
elseif Detention.Config.surrenderEnabled and Detention.IsSurrendering(ply) then
local surrenderLbl = ParadoxMRP.Binds and ParadoxMRP.Binds.GetKeyLabel("surrender") or "T"
iconName, label, accentCol = "chevron_up", "REDDITION", colAmber
keyHint, actionHint = surrenderLbl, "Baisser"
end

if not label then return end

local theme = ParadoxMRP.HUD and ParadoxMRP.HUD.GetTheme and ParadoxMRP.HUD.GetTheme(ply) or nil
local bgCol = theme and theme.surface or colKeyBg
local borderCol = theme and theme.border or colKeyBorder
local bw, bh = S(360), S(40)
local bx = math.floor((sw - bw) * 0.5)
local by = sh - S(116)
R.Rect(bx, by, bw, bh, S(8), bgCol)
R.Outline(bx, by, bw, bh, S(8), borderCol, 1)
R.Rect(bx, by + S(6), S(3), bh - S(12), S(1.5), accentCol)

local tx = bx + S(14)

if UI.Icon and UI.Icons and UI.Icons[iconName] then
UI.Icon(iconName, tx, by + math.floor((bh - S(15)) * 0.5), S(15), colText)
tx = tx + S(24)
end

draw.SimpleText(label, UI.GetFont("label14"), tx, by + bh * 0.5, colText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local rx = bx + bw - S(14)

if rightValue then
draw.SimpleText(
rightValue,
UI.GetFont("label14"),
rx,
by + bh * 0.5,
colText,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
surface.SetFont(UI.GetFont("label14"))
local rw = surface.GetTextSize(rightValue)

if actionHint then
draw.SimpleText(
actionHint,
UI.GetFont("meta12"),
rx - rw - S(12),
by + bh * 0.5,
colMuted,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
end
elseif keyHint and actionHint then
draw.SimpleText(
actionHint,
UI.GetFont("meta12"),
rx,
by + bh * 0.5,
colMuted,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
surface.SetFont(UI.GetFont("meta12"))
local aw = surface.GetTextSize(actionHint)
surface.SetFont(UI.GetFont("metaStrong12"))
local kw = math.max(S(24), surface.GetTextSize(keyHint) + S(12))
local kx = rx - aw - S(8) - kw
local ky = by + math.floor((bh - S(22)) * 0.5)
R.Rect(kx, ky, kw, S(22), S(5), colKeyBg)
R.Outline(kx, ky, kw, S(22), S(5), colKeyBorder, 1)
draw.SimpleText(
keyHint,
UI.GetFont("metaStrong12"),
kx + kw * 0.5,
ky + S(11),
colText,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end
end)

