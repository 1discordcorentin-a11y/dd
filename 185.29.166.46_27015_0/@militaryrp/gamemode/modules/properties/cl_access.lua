-- oink.industries
-- lua source: @militaryrp/gamemode/modules/properties/cl_access.lua

local P = Paradox.Properties

if not P then return end

local MRP, UI = ParadoxMRP, Paradox.UI
local M, C, R = MRP.UI, UI.Theme.colors, UI.Renderer
local A, property, DP = P.Action, MRP.Compat.doorProperty, MRP.DoorProtection

local KEY_SEARCH_TIMER = "ParadoxMRP:PropKeySearch"
local PENDING_TIMEOUT = 1.5
local ACTION_COOLDOWN = 0.25
local MAX_VISIBLE_KEY_ROWS = 6
local OWNER_REFRESH_INTERVAL = 1.0

local glassOpts = { radius = 4, color = C.window, root = true }
local revokeHoverBg = M.ThemeColor("danger", 36)
local colHintShadow = Color(0, 0, 0, 185)

local pending
local savedDefID
local savedFilter = ""
local savedScroll = 0

local hintDefRef, hintFaction, hintOwnerEnt, hintReinforced, hintKeyCode, hintScale
local hintTitle, hintStatusText, hintKeyName, hintKeyWidth, hintTotalWidth, hintOwnerText
local hintMapReinforced, hintMapText
local nextOwnerCheck = 0

local function active(ply)
return IsValid(ply) and ply:Alive() and ply:InChar() and ply:GetChar()
end

local function nearby(ply, door)
local eye = ply:EyePos()

return eye:DistToSqr(door:NearestPoint(eye)) <= P.Config.distance ^ 2
end

local function occupant(door)
local owner = door:CPPIGetOwner()

return IsValid(owner) and owner or nil
end

local function current(ctx)
local ply = LocalPlayer()

return ply == ctx.ply and active(ply) == ctx.character and ply:GetCharID() == ctx.id
and ply:Team() == ctx.team and ctx.character:GetFaction() == ctx.faction
and property(ctx.door) == ctx.definition and nearby(ply, ctx.door)
end

local function doorCountLabel(definition)
local count = istable(definition.doors) and #definition.doors or 0

return count == 1 and "1 porte" or (count .. " portes")
end

local function removePanel(resetSaved)
timer.Remove(KEY_SEARCH_TIMER)

if IsValid(P.Panel) then
if P.Panel.mrpSaveState and not resetSaved then
P.Panel.mrpSaveState()
end

P.Panel:Remove()
end

P.Panel = nil

if resetSaved then
savedDefID = nil
savedFilter = ""
savedScroll = 0
end
end

local function resetHintCache()
hintDefRef = nil
hintOwnerEnt = nil
hintScale = nil
hintMapReinforced = nil
nextOwnerCheck = 0
end


removePanel(true)

if P.Request ~= M.PropertyRequest then
M.CorePropertyRequest = P.Request
end

function M.PropertyRequest(action, door, target)
local ply = LocalPlayer()
local definition = property(door)
local character = active(ply)

if not character or not definition or not nearby(ply, door) then return false end

if pending and CurTime() <= pending.untilTime then return false end

if not Paradox.CooldownPassed("Paradox:PropertyAction", ply, ACTION_COOLDOWN) then
return false
end

M.CorePropertyRequest(action, door, target)
pending = {
ply = ply,
character = character,
id = ply:GetCharID(),
faction = character:GetFaction(),
team = ply:Team(),
door = door,
definition = definition,
action = action,
untilTime = CurTime() + PENDING_TIMEOUT,
}

return true
end

P.Request = M.PropertyRequest

local function collectRecipients(ply, keys)
local recipients = {}

for _, target in player.Iterator() do
if target ~= ply and not target:IsBot() and target:InChar() then
local profile = target:GetChar()

if profile then
local display = MRP.Identity.GetDisplayName(target, ply, true)
recipients[#recipients + 1] = {
ply = target,
profile = profile,
charID = target:GetCharID(),
hasKey = keys[target] == true,
name = display,
lowerName = string.lower(display),
}
end
end
end

table.sort(recipients, function(a, b)
if a.hasKey ~= b.hasKey then return a.hasKey end

if a.lowerName ~= b.lowerName then return a.lowerName < b.lowerName end

return a.charID < b.charID
end)

return recipients
end

local function styleRevokeButton(btn, u)
local radius = u(2)
btn.paradoxVariant = "ghost"
btn:SetText("RETIRER")
btn:SetFont(M.Font("section"))
btn.Paint = function(self, w, h)
local enabled = self:IsEnabled()
local hovered = enabled and self:IsHovered()
local fill = not enabled and C.raised or hovered and revokeHoverBg or C.surface
local edge = not enabled and C.border or hovered and C.danger or C.line
local ink = not enabled and C.disabled or hovered and C.danger or C.text
R.Rect(0, 0, w, h, radius, fill)
R.Outline(0, 0, w, h, radius, edge, 1)
self:SetTextStyleColor(ink)
self:UpdateFGColor()
end
end

local function buildRecipientRow(canvas, entry, send, registerBtn, u)
local target, profile, charID = entry.ply, entry.profile, entry.charID
local hasKey = entry.hasKey
local radius = u(2)
local iconSize = u(14)
local btnW = u(108)
local keyBadgeW = hasKey and u(112) or 0

local function present()
return IsValid(target) and target:GetCharID() == charID and target:GetChar() == profile
end

local row = vgui.Create("DPanel", canvas)
row:Dock(TOP)
row:SetTall(u(44))
row:DockMargin(0, 0, 0, u(4))
row:DockPadding(u(12), u(4), u(6), u(4))

local fittedName = entry.name
local nameX = u(12)
local badgeX = 0
local badgeTextX = 0

row.PerformLayout = function(_, w)
local rightUsed = btnW + u(16) + keyBadgeW
local nameMaxW = math.max(u(60), w - rightUsed - nameX)
fittedName = M.FitText(entry.name, M.Font("body"), nameMaxW)
badgeX = w - btnW - u(14) - keyBadgeW
badgeTextX = badgeX + iconSize + u(6)
end

row.Think = function(self)
if not present() then self:Remove() end
end

row.Paint = function(self, w, h)
local fill = hasKey and C.selected or (self:IsHovered() and C.raised or C.surface)
R.Rect(0, 0, w, h, radius, fill)
R.Outline(0, 0, w, h, radius, hasKey and C.goldLight or C.border, 1)
M.DrawText(fittedName, "body", nameX, h * 0.5, C.text, 0, 1)

if hasKey then
UI.Icon("check", badgeX, (h - iconSize) * 0.5, iconSize, C.success)
M.DrawText("Clé active", "meta", badgeTextX, h * 0.5, C.success, 0, 1)
end
end

local btn = M.LayoutButton(row)
btn:Dock(RIGHT)
btn:SetWide(btnW)

if hasKey then
styleRevokeButton(btn, u)
else
btn.paradoxVariant = "secondary"
btn:SetFont(M.Font("section"))
btn:SetText("DONNER")
end

registerBtn(btn)

btn.DoClick = function()
if not IsValid(row) or not present() then return end

send(hasKey and A.RevokeKeys or A.GiveKeys, target, btn)
end
end

local function buildHeader(sheet, definition, door, locked, subtitleText, onClose, u)
local header = vgui.Create("DPanel", sheet)
header:Dock(TOP)
header:SetTall(u(108))
header.Paint = function() end

local titleRow = vgui.Create("DPanel", header)
titleRow:Dock(TOP)
titleRow:SetTall(u(44))
titleRow.Paint = function() end

local closeBtn = M.LayoutButton(titleRow)
closeBtn:Dock(RIGHT)
closeBtn:SetSize(u(40), u(40))
closeBtn:DockMargin(u(8), u(2), 0, u(2))
closeBtn:SetText("")
closeBtn.paradoxVariant = "icon"
closeBtn.paradoxIcon = "close"
closeBtn.DoClick = onClose

local titlePanel = vgui.Create("DPanel", titleRow)
titlePanel:Dock(FILL)
local fittedTitle = definition.name
titlePanel.PerformLayout = function(_, w)
fittedTitle = M.FitText(definition.name, M.Font("heading"), math.max(1, w - u(4)))
end

titlePanel.Paint = function(_, _, h)
M.DrawText(fittedTitle, "heading", 0, h * 0.5, C.text, 0, 1)
end

local badgeRow = vgui.Create("DPanel", header)
badgeRow:Dock(TOP)
badgeRow:SetTall(u(26))
badgeRow:DockMargin(0, u(6), 0, 0)

local badgePadX = u(10)
local badgeGap = u(8)
local badgeIcon = u(14)
local badgeIconGap = u(6)
local badgeRadius = u(2)

local lockLabel = locked and "VERROUILLÉE" or "DÉVERROUILLÉE"
local lockGlyph = locked and "lock" or "unlock"
local lockInk = locked and C.text or C.success
local lockW = badgePadX * 2 + badgeIcon + badgeIconGap + M.TextWidth(lockLabel, "meta")

local reinfLabel = "RENFORCÉE"
local reinfW = badgePadX * 2 + badgeIcon + badgeIconGap + M.TextWidth(reinfLabel, "meta")
local showReinforced = DP and DP.IsProtected(door, locked) == true

local function refreshBadge()
showReinforced = DP and DP.IsProtected(door, locked) == true
end

badgeRow.Paint = function(_, _, h)
R.Rect(0, 0, lockW, h, badgeRadius, C.raised)
R.Outline(0, 0, lockW, h, badgeRadius, C.border, 1)
UI.Icon(lockGlyph, badgePadX, (h - badgeIcon) * 0.5, badgeIcon, lockInk)
M.DrawText(lockLabel, "meta", badgePadX + badgeIcon + badgeIconGap, h * 0.5, lockInk, 0, 1)

if showReinforced then
local rx = lockW + badgeGap
R.Rect(rx, 0, reinfW, h, badgeRadius, C.selected)
R.Outline(rx, 0, reinfW, h, badgeRadius, C.gold, 1)
UI.Icon("shield", rx + badgePadX, (h - badgeIcon) * 0.5, badgeIcon, C.gold)
M.DrawText(reinfLabel, "meta", rx + badgePadX + badgeIcon + badgeIconGap, h * 0.5, C.gold, 0, 1)
end
end

local subPanel = vgui.Create("DPanel", header)
subPanel:Dock(TOP)
subPanel:SetTall(u(22))
subPanel:DockMargin(0, u(6), 0, 0)
subPanel.Paint = function(_, _, h)
M.DrawText(subtitleText, "body", 0, h * 0.5, C.muted, 0, 1)
end

return refreshBadge
end

local function buildActionsSection(sheet, opts, send, registerBtn, u)
local hasLock = opts.access
local hasBuy = opts.available
local hasSell = opts.owner

if not hasLock and not hasBuy and not hasSell then return 0, nil end

local lockLabel = opts.locked and "DÉVERROUILLER" or "VERROUILLER"
local lockAction = opts.locked and A.Unlock or A.Lock
local moneyText = opts.money or ""
local sellLabel = hasSell and ("REVENDRE — " .. moneyText) or nil
local buyLabel = hasBuy and ("ACHETER — " .. moneyText) or nil

local twoCols = hasLock and hasSell
local halfW = math.floor((opts.innerW - u(12)) * 0.5)
local stacked = twoCols and (M.TextWidth(sellLabel, "action") + u(36) > halfW)
local barH = stacked and (u(52) * 2 + u(8)) or u(52)

local wrap = vgui.Create("DPanel", sheet)
wrap:Dock(TOP)
wrap:SetTall(barH)
wrap:DockMargin(0, u(12), 0, 0)
wrap.Paint = function() end

local sellBtn

if twoCols and not stacked then
local lockBtn = M.LayoutButton(wrap)
lockBtn:Dock(LEFT)
lockBtn:SetWide(halfW)
lockBtn:SetText(lockLabel)
lockBtn.paradoxVariant = "primary"
lockBtn.DoClick = function() send(lockAction, nil, lockBtn) end
registerBtn(lockBtn)

sellBtn = M.LayoutButton(wrap)
sellBtn:Dock(FILL)
sellBtn:DockMargin(u(12), 0, 0, 0)
sellBtn:SetText(sellLabel)
sellBtn.paradoxVariant = "secondary"
registerBtn(sellBtn)
elseif twoCols then
local lockBtn = M.LayoutButton(wrap)
lockBtn:Dock(TOP)
lockBtn:SetTall(u(52))
lockBtn:SetText(lockLabel)
lockBtn.paradoxVariant = "primary"
lockBtn.DoClick = function() send(lockAction, nil, lockBtn) end
registerBtn(lockBtn)

sellBtn = M.LayoutButton(wrap)
sellBtn:Dock(TOP)
sellBtn:SetTall(u(52))
sellBtn:DockMargin(0, u(8), 0, 0)
sellBtn:SetText(sellLabel)
sellBtn.paradoxVariant = "secondary"
registerBtn(sellBtn)
elseif hasBuy then
local buyBtn = M.LayoutButton(wrap)
buyBtn:Dock(FILL)
buyBtn:SetText(buyLabel)
buyBtn.paradoxVariant = "primary"
buyBtn.DoClick = function() send(A.Buy, nil, buyBtn) end
registerBtn(buyBtn)
elseif hasLock then
local lockBtn = M.LayoutButton(wrap)
lockBtn:Dock(FILL)
lockBtn:SetText(lockLabel)
lockBtn.paradoxVariant = "primary"
lockBtn.DoClick = function() send(lockAction, nil, lockBtn) end
registerBtn(lockBtn)
end

if not hasSell then return barH + u(12), nil end

local confirmH = u(78)
local confirmPrompt = "Revendre ce bien pour " .. moneyText .. " ?"
local confirmRadius = u(2)

local confirmBar = vgui.Create("DPanel", sheet)
confirmBar:Dock(TOP)
confirmBar:SetTall(confirmH)
confirmBar:DockMargin(0, u(8), 0, 0)
confirmBar:DockPadding(u(12), u(8), u(12), u(8))
confirmBar:SetVisible(false)
confirmBar.Paint = function(_, w, h)
R.Rect(0, 0, w, h, confirmRadius, C.raised)
R.Outline(0, 0, w, h, confirmRadius, C.danger, 1)
end

local msgPanel = vgui.Create("DPanel", confirmBar)
msgPanel:Dock(TOP)
msgPanel:SetTall(u(22))
msgPanel.Paint = function(_, _, h)
M.DrawText(confirmPrompt, "body", 0, h * 0.5, C.text, 0, 1)
end

local btnRow = vgui.Create("DPanel", confirmBar)
btnRow:Dock(TOP)
btnRow:SetTall(u(34))
btnRow:DockMargin(0, u(6), 0, 0)
btnRow.Paint = function() end

local confirmBtn = M.LayoutButton(btnRow)
confirmBtn:Dock(LEFT)
confirmBtn:SetWide(u(220))
confirmBtn:SetFont(M.Font("section"))
confirmBtn:SetText("CONFIRMER LA REVENTE")
confirmBtn.paradoxVariant = "danger"
confirmBtn.DoClick = function() send(A.Sell, nil, confirmBtn) end
registerBtn(confirmBtn)

local cancelBtn = M.LayoutButton(btnRow)
cancelBtn:Dock(LEFT)
cancelBtn:SetWide(u(116))
cancelBtn:DockMargin(u(8), 0, 0, 0)
cancelBtn:SetFont(M.Font("section"))
cancelBtn:SetText("ANNULER")
cancelBtn.paradoxVariant = "ghost"
registerBtn(cancelBtn)

local function setConfirmVisible(visible)
if confirmBar:IsVisible() == visible then return end

confirmBar:SetVisible(visible)
opts.onConfirmToggle(visible, confirmH + u(8))
end

sellBtn.DoClick = function()
setConfirmVisible(not confirmBar:IsVisible())
end

cancelBtn.DoClick = function()
setConfirmVisible(false)
end

return barH + u(12), {
isOpen = function() return IsValid(confirmBar) and confirmBar:IsVisible() end,
close = function() setConfirmVisible(false) end,
}
end

local function buildKeysSection(sheet, recipients, keys, send, registerBtn, restoreQuery, restoreScroll, u)
local section = vgui.Create("DPanel", sheet)
section:Dock(FILL)
section:DockMargin(0, u(16), 0, 0)
section.Paint = function(_, w)
R.Rect(0, 0, w, 1, 0, C.line)
end

local activeKeysCount = 0

for _ in pairs(keys) do
activeKeysCount = activeKeysCount + 1
end

local countText = tostring(activeKeysCount)
local countCol = activeKeysCount > 0 and C.gold or C.muted

local head = vgui.Create("DPanel", section)
head:Dock(TOP)
head:SetTall(u(28))
head:DockMargin(0, u(10), 0, u(6))
head.Paint = function(_, w, h)
M.DrawText("GESTION DES CLÉS", "section", 0, h * 0.5, C.text, 0, 1)
M.DrawText(countText, "meta", w, h * 0.5, countCol, 2, 1)
end

local searchEntry
local currentQuery = restoreQuery or ""

if #recipients > MAX_VISIBLE_KEY_ROWS then
local searchFrame = UI.TextEntry(section)
searchFrame:Dock(TOP)
searchFrame:SetTall(u(40))
searchFrame:DockMargin(0, 0, 0, u(8))
M.StyleSearch(searchFrame, u)
searchEntry = searchFrame.Entry
searchEntry:SetDrawLanguageID(false)
searchEntry:SetPlaceholderText("Rechercher un joueur")
searchEntry:SetUpdateOnType(true)

if currentQuery ~= "" then
searchEntry:SetText(currentQuery)
end
end

local scroll = UI.Scroll(section)
scroll.paradoxCanvasPadding = 0

local function populate(query)
if not IsValid(scroll) then return end

scroll:Clear()
local needle = string.lower(string.Trim(query or ""))
local shown = 0
local canvas = scroll:GetCanvas()

for i = 1, #recipients do
local entry = recipients[i]

if needle == "" or string.find(entry.lowerName, needle, 1, true) ~= nil then
buildRecipientRow(canvas, entry, send, registerBtn, u)
shown = shown + 1
end
end

if shown == 0 then
local emptyLabel = #recipients == 0 and "Aucun joueur disponible" or "Aucun résultat"
local empty = vgui.Create("DPanel", canvas)
empty:Dock(TOP)
empty:SetTall(u(44))
empty.Paint = function(_, _, h)
M.DrawText(emptyLabel, "body", u(8), h * 0.5, C.muted, 0, 1)
end
end
end

if IsValid(searchEntry) then
searchEntry.OnChange = function(self)
currentQuery = self:GetValue() or ""
timer.Create(KEY_SEARCH_TIMER, 0.08, 1, function()
if IsValid(scroll) then
populate(currentQuery)
end
end)
end
end

populate(currentQuery)

if restoreScroll and restoreScroll > 0 and IsValid(scroll.VBar) then
timer.Simple(0, function()
if IsValid(scroll) and IsValid(scroll.VBar) then
scroll.VBar:SetScroll(restoreScroll)
end
end)
end

return function()
savedFilter = currentQuery
savedScroll = IsValid(scroll) and IsValid(scroll.VBar) and scroll.VBar:GetScroll() or 0
end
end

local function buildAdminBanner(sheet, door, definition, locked, innerW, valid, refreshBadge, u)
local banner = vgui.Create("DPanel", sheet)
banner:Dock(BOTTOM)
banner:SetTall(u(124))
banner:DockMargin(0, u(16), 0, 0)

local protectStatus = ""
local protectColor = C.muted
local adminLabelX = 0
local tfaLabelX = M.TextWidth("ADMIN", "section") + u(14)

banner.Paint = function(_, w)
R.Rect(0, 0, w, 1, 0, C.line)
end

local infoRow = vgui.Create("DPanel", banner)
infoRow:Dock(TOP)
infoRow:SetTall(u(24))
infoRow:DockMargin(0, u(10), 0, u(6))
infoRow.Paint = function(_, w, h)
M.DrawText("ADMIN", "section", adminLabelX, h * 0.5, C.gold, 0, 1)
M.DrawText("Protection TFA", "body", tfaLabelX, h * 0.5, C.muted, 0, 1)
M.DrawText(protectStatus, "body", w, h * 0.5, protectColor, 2, 1)
end

local btnRow = vgui.Create("DPanel", banner)
btnRow:Dock(TOP)
btnRow:SetTall(u(40))
btnRow.Paint = function() end

local halfW = math.floor((innerW - u(12)) * 0.5)

local doorBtn = M.LayoutButton(btnRow)
doorBtn:Dock(LEFT)
doorBtn:SetWide(halfW)
doorBtn:SetFont(M.Font("section"))

local propBtn = M.LayoutButton(btnRow)
propBtn:Dock(FILL)
propBtn:DockMargin(u(12), 0, 0, 0)
propBtn:SetFont(M.Font("section"))

local managerBtn = M.LayoutButton(banner)
managerBtn:Dock(TOP)
managerBtn:SetTall(u(34))
managerBtn:DockMargin(0, u(8), 0, 0)
managerBtn:SetFont(M.Font("section"))
managerBtn:SetText("GESTIONNAIRE PORTES (ADMIN)")
managerBtn.paradoxVariant = "ghost"

managerBtn.DoClick = function()
local admin = MRP.DoorAdmin

if not admin or not admin.Open then return end

local propID = definition.id
local mapID = IsValid(door) and door:MapCreationID() or nil
removePanel(true)
admin.Open(propID, mapID)
end

local function refreshProtection()
if not IsValid(banner) or not IsValid(door) then return end

local override = DP.GetOverride(door)
local doorProtected = DP.IsDoorProtectedForToggle(door)
local protCount, totalCount = DP.GetPropertyProtectionStats(definition)
local propProtected = totalCount > 0 and protCount == totalCount
local propMixed = protCount > 0 and protCount < totalCount

if override == true then
protectStatus, protectColor = "Renforcée", C.gold
elseif override == false then
protectStatus, protectColor = "Forçable", C.text
elseif DP.IsProtected(door, locked) then
protectStatus, protectColor = "Défaut · Renforcée", C.gold
else
protectStatus, protectColor = "Défaut · Forçable", C.muted
end

doorBtn:SetText(doorProtected and "CETTE PORTE · RENFORCÉE" or "CETTE PORTE · FORÇABLE")
doorBtn.paradoxVariant = doorProtected and "secondary" or "ghost"
doorBtn.m_bSelected = doorProtected
doorBtn:SetTooltip(doorProtected
and "Cliquer pour autoriser le forçage TFA sur cette porte"
or "Cliquer pour renforcer cette porte contre le forçage TFA")

if propMixed then
propBtn:SetText("PROPRIÉTÉ · MIXTE (" .. protCount .. "/" .. totalCount .. ")")
propBtn.paradoxVariant = "ghost"
propBtn.m_bSelected = false
propBtn:SetTooltip("Cliquer pour renforcer toutes les portes de la propriété")
elseif propProtected then
propBtn:SetText("PROPRIÉTÉ · RENFORCÉE")
propBtn.paradoxVariant = "secondary"
propBtn.m_bSelected = true
propBtn:SetTooltip("Cliquer pour autoriser le forçage sur toute la propriété")
else
propBtn:SetText("PROPRIÉTÉ · FORÇABLE")
propBtn.paradoxVariant = "ghost"
propBtn.m_bSelected = false
propBtn:SetTooltip("Cliquer pour renforcer toutes les portes de la propriété")
end

refreshBadge()
end

doorBtn.DoClick = function()
if not valid() then return end

DP.Request(DP.Action.SetDoor, door, not DP.IsDoorProtectedForToggle(door))
end

propBtn.DoClick = function()
if not valid() then return end

DP.Request(DP.Action.SetProperty, door, not DP.IsPropertyProtected(definition))
end

refreshProtection()
hook.Add("ParadoxMRP:DoorProtectionChanged", banner, refreshProtection)
end

local function open(ctx, access, locked, owner, refund, keys)
local door, definition, ply = ctx.door, ctx.definition, ctx.ply
local sameProp = savedDefID == definition.id
local restoreQuery = sameProp and savedFilter or ""
local restoreScroll = sameProp and savedScroll or 0

removePanel(false)
savedDefID = definition.id

local u = UI.Scale
glassOpts.radius = u(4)

local occupied = occupant(door)
local professional = #definition.jobs > 0
owner = owner == true and not professional
local available = not professional and not owner and not access and not occupied
local money, statusLead

if professional then
statusLead = access and "Accès métier" or "Accès réservé"
elseif owner then
statusLead = "Votre propriété"
money = MRP.FormatMoney(refund, ctx.faction)
elseif available then
statusLead = "Bien achetable"
money = MRP.FormatMoney(definition.price, ctx.faction)
else
statusLead = access and "Clés reçues" or "Occupée"
end

local subtitleText = statusLead .. " · " .. doorCountLabel(definition)
local canProtect = DP and DP.CanManage(ply) and DP.IsDoorEntity(door)
local recipients = owner and collectRecipients(ply, keys) or nil

local root = M.CreateOverlay("ParadoxMRPPropertyAccess", nil, true)
P.Panel = root

local function valid()
if P.Panel ~= root or not IsValid(root) then return false end


if current(ctx) then
local now = occupant(door)

if owner and now == ply then occupied = ply end

if now == occupied then return true end
end

removePanel(true)

return false
end

local actionButtons = {}
local pendingBtn, pendingOrigText, pendingRestoreAt

local function registerBtn(btn)
actionButtons[#actionButtons + 1] = btn
end

local function clearPendingVisual()
if not pendingBtn then return end

if IsValid(pendingBtn) and pendingOrigText then
pendingBtn:SetText(pendingOrigText)
end

for i = 1, #actionButtons do
local btn = actionButtons[i]

if IsValid(btn) then btn:SetEnabled(true) end
end

pendingBtn, pendingOrigText, pendingRestoreAt = nil, nil, nil
end

local function send(action, target, triggerBtn)
if not valid() then return end

if not P.Request(action, door, target) then return end

if IsValid(triggerBtn) then
pendingBtn = triggerBtn
pendingOrigText = triggerBtn:GetText()
pendingRestoreAt = CurTime() + PENDING_TIMEOUT
triggerBtn:SetText("EN COURS…")

for i = 1, #actionButtons do
local btn = actionButtons[i]

if IsValid(btn) then btn:SetEnabled(false) end
end
end
end

root.Think = function()
if not valid() then return end

if pendingRestoreAt and CurTime() >= pendingRestoreAt then
clearPendingVisual()
end
end

local sheet = vgui.Create("EditablePanel", root)
sheet.paradoxRoot = true
sheet:DockPadding(u(24), u(20), u(24), u(20))
sheet.Paint = function(self, w, h)
R.Glass(self, w, h, glassOpts)
R.Outline(0, 0, w, h, glassOpts.radius, C.line, 1)
end

local sheetW = math.min(u(600), ScrW() - u(48))
local innerW = sheetW - u(48)
local maxSheetH = ScrH() - u(48)
local baseHeight = u(40) + u(108)

local function applySheetHeight(extraH)
local finalH = math.min(baseHeight + (extraH or 0), maxSheetH)
sheet:SetSize(sheetW, finalH)
sheet:Center()
end

local refreshBadge = buildHeader(sheet, definition, door, locked, subtitleText, function()
removePanel(true)
end, u)

local actionsH, sellConfirm = buildActionsSection(sheet, {
access = access,
locked = locked,
owner = owner,
available = available,
money = money,
innerW = innerW,
onConfirmToggle = function(visible, deltaH)
applySheetHeight(visible and deltaH or 0)
end,
}, send, registerBtn, u)

baseHeight = baseHeight + actionsH

if canProtect then
buildAdminBanner(sheet, door, definition, locked, innerW, valid, refreshBadge, u)
baseHeight = baseHeight + u(140)
end

if owner then
local saveKeysState = buildKeysSection(
sheet, recipients, keys, send, registerBtn, restoreQuery, restoreScroll, u
)
root.mrpSaveState = saveKeysState
local searchH = #recipients > MAX_VISIBLE_KEY_ROWS and u(48) or 0
local listRows = math.min(MAX_VISIBLE_KEY_ROWS, math.max(1, #recipients))
baseHeight = baseHeight + u(60) + searchH + listRows * u(48)
end

applySheetHeight(0)

root.OnMousePressed = function(self, code)
if code ~= MOUSE_LEFT then return end

local mx, my = self:LocalCursorPos()
local sx, sy = sheet:GetPos()

if mx < sx or my < sy or mx > sx + sheet:GetWide() or my > sy + sheet:GetTall() then
removePanel(true)
end
end

root.OnKeyCodePressed = function(_, key)
if key ~= KEY_ESCAPE then return end

if sellConfirm and sellConfirm.isOpen() then
sellConfirm.close()
gui.HideGameUI()

return
end

removePanel(true)
gui.HideGameUI()
end
end

net.Receive("Paradox:PropertyMenu", function()
local door = net.ReadEntity()
local access = net.ReadBool()
local locked = net.ReadBool()
local owner = net.ReadBool()
local refund = 0
local keys = {}

if owner then
refund = net.ReadUInt(32)
local count = net.ReadUInt(8)

for _ = 1, count do
local holder = net.ReadEntity()

if IsValid(holder) then
keys[holder] = true
end
end
end

pending = nil

if not IsValid(door) then return end

local definition = property(door)

if not definition then return end

local ply = LocalPlayer()
local character = active(ply)

if not character or not nearby(ply, door) then return end

local ctx = {
ply = ply,
character = character,
id = ply:GetCharID(),
faction = character:GetFaction(),
team = ply:Team(),
door = door,
definition = definition,
}

open(ctx, access, locked, owner, refund, keys)
end)

MRP.PropertiesUI = {
Close = function() removePanel(true) end,
IsOpen = function() return IsValid(P.Panel) end,
OpenForDoor = function(door, access, locked, owner, refund, keys)
local definition = property(door)
local ply = LocalPlayer()
local character = active(ply)

if not definition or not character then return false end

local ctx = {
ply = ply,
character = character,
id = ply:GetCharID(),
faction = character:GetFaction(),
team = ply:Team(),
door = door,
definition = definition,
}

open(ctx, access == true, locked == true, owner == true, refund or 0, keys or {})

return true
end,
}

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:PropertyAccessScale", function()
resetHintCache()
removePanel(false)
end)

hook.Add("OnScreenSizeChanged", "ParadoxMRP:PropertyAccessScreen", function()
resetHintCache()
removePanel(false)
end)

local function buildJobOwnershipLabel(definition, u)
local jobs = definition.jobs
local jobCount = #jobs
local seenFactions = {}
local factionNames = {}
local firstJobName

for i = 1, jobCount do
local job = Paradox.Jobs and Paradox.Jobs[jobs[i]] or nil

if job then
if not firstJobName and isstring(job.name) then
firstJobName = job.name
end

local facID = isstring(job.faction) and job.faction ~= "" and job.faction or nil

if facID and not seenFactions[facID] then
seenFactions[facID] = true
local facDef = MRP.GetFaction and MRP.GetFaction(facID) or nil
factionNames[#factionNames + 1] = facDef and facDef.country or facID
end
end
end

local raw

if jobCount == 1 and firstJobName then
raw = factionNames[1] and ("Faction : " .. factionNames[1] .. " · " .. firstJobName)
or ("Réservée · " .. firstJobName)
elseif #factionNames == 1 then
raw = "Faction : " .. factionNames[1] .. " (" .. jobCount .. " métiers)"
elseif #factionNames > 1 then
table.sort(factionNames)
raw = "Factions : " .. table.concat(factionNames, " / ")
else
raw = "Réservée aux métiers"
end

return M.FitText(raw, M.Font("meta"), math.min(u(520), ScrW() - u(64)))
end

local function buildOwnershipLabel(definition, ownerEnt, ply, u)
if #definition.jobs > 0 then
return buildJobOwnershipLabel(definition, u)
end

if ownerEnt then
if ownerEnt == ply then return "Appartient à : Vous" end

local displayName = MRP.Identity.GetDisplayName(ownerEnt, ply, true)

return M.FitText("Appartient à : " .. displayName, M.Font("meta"), math.min(u(520), ScrW() - u(64)))
end

return "Propriété disponible (achetable)"
end

local function drawSubtleHintText(text, cx, cy)
M.DrawText(text, "meta", cx + 1, cy + 1, colHintShadow, 1, 1)
M.DrawText(text, "meta", cx, cy, C.muted, 1, 1)
end

hook.Add("HUDPaint", "Paradox:PropertyHint", function()
if IsValid(P.Panel) or vgui.CursorVisible() or not MRP.Binds.CanTriggerShortcut() then return end

local admin = MRP.DoorAdmin

if admin and (admin.IsOpen() or admin.IsIn3DMode()) then return end

if MRP.F4.IsOpen() or IsValid(MRP.Characters._cl.overlay)
or IsValid(MRP.Scoreboard._cl.rootOverlay) then
return
end

local ply = LocalPlayer()

if not active(ply) then return end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

local trace = M.GetEyeTrace(ply)
local ent = trace and trace.Entity or nil

if not IsValid(ent) then return end

local maxDist = P.Config.distance

if ply:EyePos():DistToSqr(trace.HitPos) > maxDist * maxDist then return end

local definition = property(ent)
local cx = math.floor(ScrW() * 0.5)
local y = math.floor(ScrH() * 0.57)

if not definition then
if not DP or not DP.IsDoorEntity(ent) then return end

local mapReinforced = DP.IsProtected(ent, false) == true

if mapReinforced ~= hintMapReinforced then
hintMapReinforced = mapReinforced
hintMapText = mapReinforced and "Porte de la carte · Renforcée" or "Porte de la carte"
end

drawSubtleHintText(hintMapText, cx, y)

return
end

local keyCode = Paradox.Keybinds.GetKey("Paradox:interact_menu")

if not keyCode or keyCode <= 0 then return end

local ownerEnt = occupant(ent)
local reinforced = DP and DP.IsProtected(ent, false) == true
local curScale = UI.Options.scale
local curChar = ply:GetChar()
local curFaction = curChar and curChar:GetFaction() or ""
local u = UI.Scale
local now = CurTime()

if definition ~= hintDefRef or curFaction ~= hintFaction
or ownerEnt ~= hintOwnerEnt or reinforced ~= hintReinforced
or keyCode ~= hintKeyCode or curScale ~= hintScale then
hintDefRef = definition
hintFaction = curFaction
hintOwnerEnt = ownerEnt
hintReinforced = reinforced
hintKeyCode = keyCode
hintScale = curScale
nextOwnerCheck = now + OWNER_REFRESH_INTERVAL

local baseStatus = #definition.jobs > 0 and "Accès métier"
or ownerEnt and "Occupée"
or MRP.FormatMoney(definition.price, ply)

hintStatusText = reinforced and (baseStatus .. " · Renforcée") or baseStatus
hintKeyName = MRP.Binds.GetKeyName(keyCode)
hintTitle = M.FitText(definition.name, M.Font("body"), u(264))
hintKeyWidth = math.max(u(42), M.TextWidth(hintKeyName, "meta") + u(14))
hintTotalWidth = u(56) + hintKeyWidth
+ M.TextWidth(hintTitle, "body")
+ M.TextWidth(hintStatusText, "body")
hintOwnerText = buildOwnershipLabel(definition, ownerEnt, ply, u)
elseif ownerEnt and ownerEnt ~= ply and now >= nextOwnerCheck then
nextOwnerCheck = now + OWNER_REFRESH_INTERVAL
hintOwnerText = buildOwnershipLabel(definition, ownerEnt, ply, u)
end

local x = math.floor((ScrW() - hintTotalWidth) * 0.5)
R.Rect(x, y - u(26), hintTotalWidth, u(52), u(2), C.surface)
R.Outline(x, y - u(26), hintTotalWidth, u(52), u(2), C.line, 1)
R.Rect(x + u(12), y - u(14), hintKeyWidth, u(28), u(2), C.line)
M.DrawText(hintKeyName, "meta", x + u(12) + hintKeyWidth * 0.5, y, C.text, 1, 1)
M.DrawText(hintTitle, "body", x + hintKeyWidth + u(24), y, C.text, 0, 1)
M.DrawText(hintStatusText, "body", x + hintTotalWidth - u(16), y, C.muted, 2, 1)
drawSubtleHintText(hintOwnerText, cx, y + u(38))
end)

