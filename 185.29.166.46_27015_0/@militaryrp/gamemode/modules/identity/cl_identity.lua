-- oink.industries
-- lua source: @militaryrp/gamemode/modules/identity/cl_identity.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local Identity = ParadoxMRP.Identity
local Config = Identity.Config

local promptCard
local menuWindow
local menuToggleCooldown = 0
local inspectState = { active = false, target = nil, startedAt = 0, duration = 0 }
local holdingInspectKey = false

local INSPECT_PRESS_COOLDOWN = 0.4
local inspectPressAfter = 0

local ESCAPE_HOOK = "ParadoxMRP:IdentityMenuEscape"
local escWasDown = false
local wasGameUIOpen = false
local escSuppressUntil = 0

local MENU_PALETTE_FR = {
cardBg = Color(23, 30, 37, 255),
cardBorder = Color(56, 71, 84, 255),
accent = Color(85, 173, 255, 255),
accentHover = Color(121, 193, 255, 255),
accentPress = Color(64, 142, 218, 255),
btnBg = Color(32, 43, 53, 255),
btnHover = Color(41, 57, 71, 255),
btnPress = Color(24, 34, 43, 255),
btnBorder = Color(72, 90, 104, 255),
zoneBg = Color(26, 40, 52, 255),
zoneHover = Color(35, 55, 72, 255),
disabledBg = Color(24, 31, 38, 255),
disabledBorder = Color(48, 60, 71, 255),
text = Color(242, 246, 249, 255),
muted = Color(175, 191, 204, 255),
disabledText = Color(137, 155, 170, 255),
darkInk = Color(16, 20, 25, 255),
divider = Color(64, 80, 94, 200),
}

local MENU_PALETTE_RU = {
cardBg = Color(26, 32, 24, 255),
cardBorder = Color(64, 77, 58, 255),
accent = Color(196, 223, 153, 255),
accentHover = Color(216, 239, 175, 255),
accentPress = Color(157, 190, 110, 255),
btnBg = Color(37, 47, 32, 255),
btnHover = Color(50, 62, 41, 255),
btnPress = Color(29, 38, 25, 255),
btnBorder = Color(84, 98, 74, 255),
zoneBg = Color(34, 46, 28, 255),
zoneHover = Color(46, 61, 37, 255),
disabledBg = Color(26, 33, 23, 255),
disabledBorder = Color(55, 67, 49, 255),
text = Color(244, 247, 241, 255),
muted = Color(185, 196, 177, 255),
disabledText = Color(147, 162, 140, 255),
darkInk = Color(17, 21, 16, 255),
divider = Color(76, 90, 67, 200),
}

local colCardBg = C.window or Color(11, 20, 35, 214)
local colCardBorder = C.border or Color(235, 240, 255, 42)
local colTrack = C.hover or Color(255, 255, 255, 24)
local vecHeadOffset = Vector(0, 0, 74)
local drawDistSqr = (Config.drawDistance or 420) * (Config.drawDistance or 420)

local function getMenuPalette()
local palettes = ParadoxMRP and ParadoxMRP.Palettes
if palettes and isfunction(palettes.GetActiveID) and palettes.GetActiveID() == "green" then
return MENU_PALETTE_RU
end

return MENU_PALETTE_FR
end

local function computeMenuMetrics(scaleFn)
local S = scaleFn or UI.Scale
local headerH = S(64)
local bodyMargin = S(24)
local cardH = S(48)
local cardGap = S(14)
local sectionH = S(18)
local sectionGap = S(6)
local btnH = S(40)
local btnGap = S(8)
local sepTop = S(12)
local sepH = S(26)
local sepGap = S(6)
local zoneBtnH = S(42)

local targetButtonsH = 5 * btnH + 4 * btnGap
local bodyH = cardH + cardGap + sectionH + sectionGap + targetButtonsH + sepTop + sepH + sepGap + zoneBtnH
local chromeH = headerH + bodyMargin * 2

return {
winW = S(448),
winH = chromeH + bodyH,
chromeH = chromeH,
bodyH = bodyH,
cardH = cardH,
cardGap = cardGap,
sectionH = sectionH,
sectionGap = sectionGap,
btnH = btnH,
btnGap = btnGap,
sepTop = sepTop,
sepH = sepH,
sepGap = sepGap,
zoneBtnH = zoneBtnH,
}
end

Identity._computeMenuMetrics = computeMenuMetrics

local function isOtherMenuOpen()
local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl
if charUI and IsValid(charUI.overlay) then return true end

local board = ParadoxMRP.Scoreboard and ParadoxMRP.Scoreboard._cl
if board and IsValid(board.rootOverlay) then return true end

if ParadoxMRP.F4 and ParadoxMRP.F4.IsOpen and ParadoxMRP.F4.IsOpen() then return true end
if ParadoxMRP.Computer and ParadoxMRP.Computer.IsOpen and ParadoxMRP.Computer.IsOpen() then return true end
if ParadoxMRP.CarDealer and ParadoxMRP.CarDealer.IsOpen and ParadoxMRP.CarDealer.IsOpen() then return true end
if ParadoxMRP.Armory and ParadoxMRP.Armory.IsOpen and ParadoxMRP.Armory.IsOpen() then return true end
if vgui and isfunction(vgui.CursorVisible) and vgui.CursorVisible() then return true end

return false
end

local function detachMenuEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function closeIdentityMenu(suppressGameUI)
if suppressGameUI then
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = SysTime() + 0.25
if gui and isfunction(gui.HideGameUI) then gui.HideGameUI() end
end

if IsValid(menuWindow) then
menuWindow:Close()
end

menuWindow = nil
menuToggleCooldown = CurTime() + 0.15
end

local function attachMenuEscapeHook()
escWasDown = input and isfunction(input.IsKeyDown) and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and isfunction(gui.IsGameUIVisible) and gui.IsGameUIVisible() or false
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = SysTime()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local gameUIOpen = gui.IsGameUIVisible()
local prevGameUIOpen = wasGameUIOpen
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not prevGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(menuWindow) then
if escRising or now >= escSuppressUntil then
detachMenuEscapeHook()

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
closeIdentityMenu(true)
wasGameUIOpen = false
end
end)
end

local function paintTargetCard(self, w, h)
local pal = getMenuPalette()
local S = UI.Scale
local barW = S(3)
local active = self._mrpCloseEnough == true
local accentCol = active and pal.accent or pal.cardBorder

R.Rect(0, 0, w, h, 0, pal.cardBg)
R.Outline(0, 0, w, h, 0, pal.cardBorder, 1)
R.Rect(0, 0, barW, h, 0, accentCol)

local iconSz = S(18)
local iconX = S(14)
local iconY = math.floor((h - iconSz) * 0.5)
if UI.Icon and UI.Icons and UI.Icons.user then
UI.Icon("user", iconX, iconY, iconSz, active and pal.accent or pal.muted)
end

local tx = S(42)
draw.SimpleText(self._mrpTitle or "", UI.GetFont("label14"), tx, S(7),
active and pal.text or pal.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(self._mrpSub or "", UI.GetFont("meta12"), tx, S(25),
active and pal.accent or pal.disabledText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function paintSectionDivider(self, w, h)
local pal = getMenuPalette()
R.Rect(0, 0, w, 1, 0, pal.divider)
draw.SimpleText(self._mrpLabel or "", UI.GetFont("meta12"), 0, h, pal.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

local function paintSectionHeader(self, _, h)
local pal = getMenuPalette()
draw.SimpleText(self._mrpLabel or "", UI.GetFont("meta12"), 0, h, pal.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

local function paintActionButton(self, w, h)
local pal = getMenuPalette()
local S = UI.Scale
local enabled = self:IsEnabled()
local hovered = enabled and self:IsHovered()
local down = enabled and self:IsDown()
local kind = self._mrpKind

local bg = pal.btnBg
local border = pal.btnBorder
local textCol = pal.text
local showBar = false

if not enabled then
bg = pal.disabledBg
border = pal.disabledBorder
textCol = pal.disabledText
elseif kind == "primary" then
bg = down and pal.accentPress or (hovered and pal.accentHover or pal.accent)
border = bg
textCol = pal.darkInk
elseif kind == "zone" then
bg = down and pal.btnPress or (hovered and pal.zoneHover or pal.zoneBg)
border = hovered and pal.accentHover or pal.accent
showBar = true
else
bg = down and pal.btnPress or (hovered and pal.btnHover or pal.btnBg)
border = hovered and pal.accent or pal.btnBorder
showBar = hovered
end

R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, border, 1)

if showBar then
R.Rect(0, 0, S(3), h, 0, pal.accent)
end

local tx = S(14)
local iconName = self._mrpIcon
if iconName and UI.Icon and UI.Icons and UI.Icons[iconName] then
local iconSz = S(16)
UI.Icon(iconName, tx, math.floor((h - iconSz) * 0.5), iconSz, textCol)
tx = tx + S(24)
end

draw.SimpleText(self._mrpLabel or "", UI.GetFont("body14"), tx, math.floor(h * 0.5),
textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return true
end

local function lookedAtPlayer()
local ply = LocalPlayer()

if not IsValid(ply) or not ply:Alive() or not ply:GetChar() then return nil end

local tr = ParadoxMRP.UI.GetEyeTrace(ply)
local target = tr and tr.Entity

if not IsValid(target) or not target:IsPlayer() or target == ply or not target:Alive() then return nil end

if ParadoxMRP.Cloak and ParadoxMRP.Cloak.IsHidden(target) then return nil end

return target
end

local function sendIntroduction(target)
target = target or lookedAtPlayer()
if not IsValid(target) then
chat.AddText(C.warning, "[Identité] Regardez un joueur à proximité pour vous présenter.")
return
end
net.Start("ParadoxMRP:IdentityRequest")
net.WriteEntity(target)
net.SendToServer()
end

local function sendPassport(level, areaMode, target)
net.Start("ParadoxMRP:IdentityPassport")
net.WriteUInt(level, 3)
net.WriteBool(areaMode == true)
if not areaMode then
net.WriteEntity(target or NULL)
end
net.SendToServer()
end

local function openIdentityMenu()
if IsValid(menuWindow) then
closeIdentityMenu(false)

return
end

if CurTime() < menuToggleCooldown then return end
if isOtherMenuOpen() then return end

local ply = LocalPlayer()
if not IsValid(ply) or not ply:Alive() or not ply:GetChar() then return end

local target = lookedAtPlayer()
local viewerID = ply:GetCharID()
local targetID = IsValid(target) and target:GetCharID() or nil
local rangeSqr = Config.introduceRange * Config.introduceRange
local closeEnough = IsValid(target) and ply:GetPos():DistToSqr(target:GetPos()) <= rangeSqr
local S = UI.Scale
local m = computeMenuMetrics(S)

menuWindow = UI.Window("Identité & Papiers", m.winW, m.winH, true)
menuToggleCooldown = CurTime() + 0.15
local win = menuWindow
local function cleanupMenuWindow()
if menuWindow == win then
menuWindow = nil
menuToggleCooldown = CurTime() + 0.15
end

if SysTime() >= escSuppressUntil then detachMenuEscapeHook() end
end

win.OnClose = cleanupMenuWindow
win.OnRemove = cleanupMenuWindow

local Binds = ParadoxMRP.Binds
local idKey = Binds and Binds.GetKey("identity") or KEY_F2
win.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then
closeIdentityMenu(true)
elseif key == idKey and CurTime() >= menuToggleCooldown then
closeIdentityMenu(false)
end
end

win.Think = function()
if not IsValid(ply) or not ply:Alive() or ply:GetCharID() ~= viewerID then
closeIdentityMenu(false)
end
end

local body = win.Body
body:DockPadding(0, 0, 0, 0)

local targetCard = vgui.Create("DPanel", body)
targetCard:Dock(TOP)
targetCard:DockMargin(0, 0, 0, m.cardGap)
targetCard:SetTall(m.cardH)
targetCard._mrpCloseEnough = closeEnough
targetCard._mrpTitle = closeEnough and Identity.GetDisplayName(target, ply) or "Aucune cible à portée"
targetCard._mrpSub = closeEnough
and "Joueur regardé à portée — actions ciblées actives"
or "Approchez-vous (≤ 120u) ou utilisez la diffusion de zone"
targetCard.Paint = paintTargetCard

local targetSection = vgui.Create("DPanel", body)
targetSection:Dock(TOP)
targetSection:DockMargin(0, 0, 0, m.sectionGap)
targetSection:SetTall(m.sectionH)
targetSection._mrpLabel = "ACTIONS SUR LA CIBLE REGARDÉE"
targetSection.Paint = paintSectionHeader

local function addAction(label, kind, iconName, enabled, height, bottomMargin, onClick, areaMode)
local btn = UI.Create("DButton", body)
btn.paradoxDirect = false
btn:Dock(TOP)
btn:DockMargin(0, 0, 0, bottomMargin)
btn:SetTall(height)
btn:SetText("")
btn:SetEnabled(enabled)
btn._mrpLabel = label
btn._mrpKind = kind
btn._mrpIcon = iconName
btn.Paint = paintActionButton
btn.DoClick = function()
if ply:GetCharID() == viewerID
and (areaMode or (IsValid(target) and target:GetCharID() == targetID)) then
onClick()
end

closeIdentityMenu(false)
end
end

addAction("Se présenter mutuellement", "primary", "user", closeEnough, m.btnH, m.btnGap, function()
sendIntroduction(target)
end)
addAction("Montrer son passeport complet", "normal", "file", closeEnough, m.btnH, m.btnGap, function()
sendPassport(Identity.RevealLevel.FULL, false, target)
end)
addAction("Donner uniquement son prénom", "normal", "info", closeEnough, m.btnH, m.btnGap, function()
sendPassport(Identity.RevealLevel.FIRST_NAME, false, target)
end)
addAction("Donner son nom complet", "normal", "info", closeEnough, m.btnH, m.btnGap, function()
sendPassport(Identity.RevealLevel.FULL_NAME, false, target)
end)
addAction("Annoncer grade & régiment", "normal", "shield", closeEnough, m.btnH, 0, function()
sendPassport(Identity.RevealLevel.RANK_REGIMENT, false, target)
end)

local zoneDivider = vgui.Create("DPanel", body)
zoneDivider:Dock(TOP)
zoneDivider:DockMargin(0, m.sepTop, 0, m.sepGap)
zoneDivider:SetTall(m.sepH)
zoneDivider._mrpLabel = "DIFFUSION DE ZONE"
zoneDivider.Paint = paintSectionDivider

addAction("Présenter son passeport à proximité (zone)", "zone", "group", true, m.zoneBtnH, 0, function()
sendPassport(Identity.RevealLevel.FULL, true)
end, true)

attachMenuEscapeHook()
end

net.Receive("ParadoxMRP:IdentitySync", function()
local charID = net.ReadUInt(32)
local count = net.ReadUInt(12)
local map = {}
for _ = 1, count do
local id = net.ReadUInt(32)
local level = net.ReadUInt(3)
map[id] = level > 0 and level or Identity.RevealLevel.FULL
end
Identity._permanent[charID] = map
if net.ReadBool() then Identity._temporary[charID] = {} end
end)

net.Receive("ParadoxMRP:IdentityDelta", function()
local viewerCharID = net.ReadUInt(32)
local targetCharID = net.ReadUInt(32)
local temporarySeconds = net.ReadUInt(16)
local level = net.ReadUInt(3)
if level <= 0 then level = Identity.RevealLevel.FULL end

if temporarySeconds > 0 then
Identity._temporary[viewerCharID] = Identity._temporary[viewerCharID] or {}
Identity._temporary[viewerCharID][targetCharID] = {
expiresAt = CurTime() + temporarySeconds,
level = level,
}
return
end

Identity._permanent[viewerCharID] = Identity._permanent[viewerCharID] or {}
Identity._permanent[viewerCharID][targetCharID] = level
end)

net.Receive("ParadoxMRP:IdentityInspectHold", function()
local active = net.ReadBool()
local target = net.ReadEntity()
local duration = net.ReadFloat()
inspectState.active = active
inspectState.target = active and target or nil
inspectState.startedAt = CurTime()
inspectState.duration = duration
end)

net.Receive("ParadoxMRP:IdentityPrompt", function()
local requester = net.ReadEntity()
local ticket = net.ReadUInt(32)
if not IsValid(requester) or not requester:IsPlayer() then
if IsValid(promptCard) and promptCard.ticket == ticket then promptCard:Close() end
return
end

if IsValid(promptCard) then promptCard:Close() end

local reqChar = requester:GetChar()
local reqFaction = reqChar and ParadoxMRP.GetFaction(reqChar:GetFaction())
local headingText = reqFaction and ("Soldat inconnu (" .. reqFaction.country .. ")") or "Soldat inconnu"

local S = UI.Scale
local cardW, cardH = S(400), S(186)
promptCard = UI.Window(headingText, cardW, cardH, false)
local card = promptCard
card.ticket = ticket
timer.Simple(Config.requestTimeout, function()
if IsValid(card) then card:Close() end
end)
local function answer(accept)
if not IsValid(card) or card ~= promptCard then return end
net.Start("ParadoxMRP:IdentityRespond")
net.WriteBool(accept)
net.WriteUInt(ticket, 32)
net.SendToServer()
card:Close()
end
promptCard:SetPos(ScrW() - cardW - S(36), ScrH() - cardH - S(36))

local body = promptCard.Body
body:DockPadding(0, 0, 0, 0)

local desc = UI.Create("DLabel", body)
desc:Dock(TOP)
desc:SetFont(UI.GetFont("body14"))
desc:SetTextColor(C.muted)
desc:SetText("Souhaite se présenter à vous.")
desc:SizeToContentsY()

local actions = vgui.Create("EditablePanel", body)
actions:Dock(BOTTOM)
actions:SetTall(S(42))

local denyBtn = UI.Create("DButton", actions)
denyBtn:Dock(RIGHT)
denyBtn:SetWide(S(116))
denyBtn:SetText("Ignorer")
denyBtn.DoClick = function() answer(false) end

local acceptBtn = UI.Create("DButton", actions)
acceptBtn.paradoxVariant = "primary"
acceptBtn:Dock(FILL)
acceptBtn:DockMargin(0, 0, S(10), 0)
acceptBtn:SetText("Accepter")
acceptBtn.DoClick = function() answer(true) end
end)


hook.Add("PlayerButtonDown", "ParadoxMRP:IdentityKeysDown", function(_, button)
local Binds = ParadoxMRP.Binds
if not IsFirstTimePredicted() then return end

local idKey = Binds and Binds.GetKey("identity") or KEY_F2
if button == idKey and IsValid(menuWindow) then
closeIdentityMenu(false)

return
end

if Binds and not Binds.CanTriggerShortcut() then return end
if not Binds and (gui.IsGameUIVisible() or vgui.GetKeyboardFocus()) then return end

local inspectKey = Binds and Binds.GetKey("inspect") or KEY_G

if button == idKey then
openIdentityMenu()

return
end

if button == inspectKey and not holdingInspectKey and CurTime() >= inspectPressAfter then
local ply = LocalPlayer()

if not IsValid(ply) or not Identity.CanInspect(ply) then return end

local target = lookedAtPlayer()

if not IsValid(target) then return end

if ply:GetPos():DistToSqr(target:GetPos()) > Config.introduceRange * Config.introduceRange then return end

holdingInspectKey = true
inspectPressAfter = CurTime() + INSPECT_PRESS_COOLDOWN
net.Start("ParadoxMRP:IdentityInspectHold")
net.WriteBool(true)
net.WriteEntity(target)
net.SendToServer()
end
end)

hook.Add("PlayerButtonUp", "ParadoxMRP:IdentityKeysUp", function(_, button)
local Binds = ParadoxMRP.Binds
local inspectKey = Binds and Binds.GetKey("inspect") or KEY_G
if button ~= inspectKey or not holdingInspectKey then return end
holdingInspectKey = false
inspectState.active = false
net.Start("ParadoxMRP:IdentityInspectHold")
net.WriteBool(false)
net.SendToServer()
end)

local colProxShadow = Color(8, 10, 12, 190)
local colProxText = Color(241, 240, 234, 255)
local colProxMuted = Color(196, 200, 206, 230)


local lastFullName, lastShortName
local function shortProximityName(name)
if name == lastFullName then return lastShortName end

local clean = name:gsub("%s+\"[^\"]+\"%s+", " ")
local first, family = ParadoxMRP.Computer.SplitCharacterName(clean)
local initials = {}
first = first:gsub("‐", "-"):gsub("‑", "-")
for part in first:gmatch("[^-]+") do
local letter = part:match("^[%z\1-\127\194-\244][\128-\191]*")
if letter then initials[#initials + 1] = letter end
end

local prefix = #initials > 0 and table.concat(initials, "-") .. ". " or ""
lastFullName = name
lastShortName = ParadoxMRP.UI.Upper(prefix .. family)
return lastShortName
end

local function proximityIdentity(viewer, target, character)
local name = Identity.GetDisplayName(target, viewer, true)
if name == Config.strangerName then return name end

local level = Identity.GetRevealLevel(viewer, target)
local reveal = Identity.RevealLevel
if level == reveal.FULL or level == reveal.FULL_NAME then
name = shortProximityName(name)
end

local ranks = ParadoxMRP.Ranks
if not ranks or level < reveal.RANK_REGIMENT or character:GetHideInsignia() then return name end

local rank, groupID, group = ranks.GetPlayerRank(target)
if not rank or rank.hidden or not group then return name end

if not group.canSeeOtherFactions then
local viewerGroup, viewerID = ranks.GetPlayerGroup(viewer)
local allied = viewerGroup and group.faction ~= "" and viewerGroup.faction == group.faction
if viewerID ~= groupID and not allied then return name end
end


if level == reveal.FULL then name = rank.short .. " " .. name end
return name, rank, groupID
end


local function drawProximityInsignia(rank, groupID, character, name, font, cx, cy)
local ranks = ParadoxMRP.Ranks
if not rank or not ranks.DrawInsignia then return 0 end

local unit = character:GetRegimentID()
local catalog = ParadoxMRP.UI.UnitCatalog
if catalog and not catalog.units[unit] then
local job = Paradox.Jobs[character:GetJob()]
if job then unit = catalog.UnitKey(job) end
end

surface.SetFont(font)
local w, h = surface.GetTextSize(name)
local size = math.max(16, UI.Scale(23))
local advance = size + UI.Scale(6)
local x = cx - math.floor((w + advance) / 2)
local y = cy + math.floor((h - size) / 2)
if not ranks.DrawInsignia(groupID, rank, unit, x, y, size) then return 0 end
return math.ceil(advance / 2)
end


hook.Add("HUDPaint", "ParadoxMRP:IdentityProximityHUD", function()
local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl

if charUI and IsValid(charUI.overlay) then return end

local ply = LocalPlayer()

if not IsValid(ply) or not ply:Alive() or not ply:GetChar() then return end

if ParadoxMRP.Spectate and ParadoxMRP.Spectate.IsActive() then return end

local S = UI.Scale

if inspectState.active and inspectState.duration > 0 then
local theme = ParadoxMRP.HUD and ParadoxMRP.HUD.GetTheme and ParadoxMRP.HUD.GetTheme(ply) or nil
local frac = math.Clamp((CurTime() - inspectState.startedAt) / inspectState.duration, 0, 1)
local bw, bh = S(340), S(54)
local bx, by = math.floor((ScrW() - bw) * 0.5), ScrH() - S(178)
local bgCol = theme and theme.surface or colCardBg
local bdrCol = theme and theme.border or colCardBorder
R.Rect(bx, by, bw, bh, S(8), bgCol)
R.Outline(bx, by, bw, bh, S(8), bdrCol, 1)
local tx = bx + S(14)

if UI.Icon and UI.Icons and UI.Icons.user then
UI.Icon("user", tx, by + S(11), S(14), colProxText)
tx = tx + S(22)
end

draw.SimpleText("Contrôle d'identité en cours…", UI.GetFont("label14"), tx, by + S(10),
colProxText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
R.Rect(bx + S(14), by + S(36), bw - S(28), S(5), S(2.5), colTrack)
R.Rect(bx + S(14), by + S(36), math.floor((bw - S(28)) * frac), S(5), S(2.5), colProxText)
end

local target = lookedAtPlayer()

if not IsValid(target) then return end
local character = target:GetChar()
if not character then return end


local worldPos = target:GetPos()
local distSqr = ply:GetPos():DistToSqr(worldPos)

if distSqr > drawDistSqr then return end

local spectate = ParadoxMRP.Spectate
local marker = spectate and spectate.GetStaffMarkerPosition and spectate.GetStaffMarkerPosition(target)
if not marker then worldPos:Add(vecHeadOffset) end
local screen = (marker or worldPos):ToScreen()

if not screen.visible then return end

local healthState = Identity.GetHealthState(target)
local canInteract = distSqr <= Config.introduceRange * Config.introduceRange
if marker and not canInteract and not healthState then return end
local hint

if canInteract then
local Binds = ParadoxMRP.Binds
local idLbl = Binds and Binds.GetKeyLabel("identity") or "F2"

if Identity.CanInspect(ply) then
local inspLbl = Binds and Binds.GetKeyLabel("inspect") or "G"
hint = "[" .. idLbl .. "] Identité · [" .. inspLbl .. "] Contrôler"
else
hint = "[" .. idLbl .. "] Identité"
end
elseif not marker then
local meters = math.floor(math.sqrt(distSqr) / 52.5 + 0.5)
hint = meters .. " m"
end

local cx = math.floor(screen.x)
local cy = math.floor(screen.y - S(healthState and 62 or 44))
if marker then

cy = math.floor(screen.y) - S(14)
else
local name, rank, groupID = proximityIdentity(ply, target, character)
local font = UI.GetFont("caption16")
local nameY = cy - S(3)
local nameX = cx + drawProximityInsignia(rank, groupID, character, name, font, cx, nameY)
draw.SimpleText(name, font, nameX + 1, nameY + 1, colProxShadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
draw.SimpleText(name, font, nameX, nameY, colProxText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

if healthState then
local hText = "• " .. healthState.label
draw.SimpleText(hText, UI.GetFont("metaStrong12"), cx + 1, cy + S(19), colProxShadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
draw.SimpleText(hText, UI.GetFont("metaStrong12"), cx, cy + S(18), healthState.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
if hint then
draw.SimpleText(hint, UI.GetFont("meta12"), cx + 1, cy + S(37), colProxShadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
draw.SimpleText(hint, UI.GetFont("meta12"), cx, cy + S(36), colProxMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end
else
draw.SimpleText(hint, UI.GetFont("meta12"), cx + 1, cy + S(21), colProxShadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
draw.SimpleText(hint, UI.GetFont("meta12"), cx, cy + S(20), colProxMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end
end)

concommand.Add("paradoxmrp_introduce", function() sendIntroduction() end)
concommand.Add("paradoxmrp_identity_menu", openIdentityMenu)


local function disableDefaultShowTeam()
local target = GAMEMODE or GM

if not target then return end

target.ShowTeam = function() end
end

disableDefaultShowTeam()
hook.Add("PostGamemodeLoaded", "ParadoxMRP:DisableDefaultShowTeamCL", disableDefaultShowTeam)

