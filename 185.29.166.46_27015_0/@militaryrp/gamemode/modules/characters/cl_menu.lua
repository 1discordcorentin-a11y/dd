-- oink.industries
-- lua source: @militaryrp/gamemode/modules/characters/cl_menu.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local M = ParadoxMRP.Characters._cl

local colTrackBg = M.colTrackBg
local colSyncShimmer = M.colSyncShimmer
local colRenameBadgeBg = Color(32, 24, 14, 232)
local colRenameBadgeBorder = Color(231, 176, 110, 175)
local syncState = M.syncState
local syncStepDefs = M.syncStepDefs
local syncStageTargets = M.syncStageTargets
local draft = M.draft
local state = M.state
local requestCharacters = M.requestCharacters
local stopStage = M.stopStage
local startStage = M.startStage
local makeScaler = M.makeScaler
local makeGlassPanel = M.makeGlassPanel
local makeButton = M.makeButton
local addDivider = M.addDivider
local rotateCarousel = M.rotateCarousel
local closeUnlockModal = M.closeUnlockModal
local closeDeleteModal = M.closeDeleteModal
local renderHome = M.renderHome
local renderDossier = M.renderDossier
local renderEditor = M.renderEditor


local function easeOutCubic(t)
if math.ease and math.ease.OutCubic then return math.ease.OutCubic(t) end
local inv = 1 - t
return 1 - inv * inv * inv
end

local function syncSelectionPalette()
local pal = ParadoxMRP.Palettes
if not pal or not pal.SetSelectionPreviewFaction then return end
if syncState.active then
pal.SetSelectionPreviewFaction(nil)
elseif M.currentPage == "editor" or M.currentPage == "faction" then
pal.SetSelectionPreviewFaction(draft.faction)
else
local char = state.characters[M.activeSlot]
pal.SetSelectionPreviewFaction(char and char.faction or nil)
end
end
M.syncSelectionPalette = syncSelectionPalette



local LOADING_BUDGET = 0.012
local LOADING_LIMIT = 25
local FACTION_NATIONS = {france = "fr", russie = "ru"}

local function loadWeapons(now)
if syncState.stage >= 6 then return end

local preload = MarnalPreload

if preload and not syncState.loadingSince then
syncState.loadingSince = now

for _, char in ipairs(state.characters) do
local nation = FACTION_NATIONS[char.faction]

if nation then preload.Nations[nation] = true end
end
end

if preload and now - syncState.loadingSince < LOADING_LIMIT and preload.Work(LOADING_BUDGET) then
local start = syncStageTargets[5]
syncState.label = "Préparation des armes et de l'armurerie…"
syncState.targetFrac = math.max(syncState.targetFrac, start + (0.99 - start) * preload.Progress())

return
end

syncState.stage = 6
syncState.targetFrac = 1
end

local function createSyncVeil(parent)
if IsValid(M.syncVeil) then M.syncVeil:Remove() end

syncState.active = true
syncSelectionPalette()
syncState.transitioning = false
syncState.transitionStart = 0
syncState.readyAt = nil
syncState.failed = false
syncState.openedAt = RealTime()
syncState.retried = false
if MarnalPreload then MarnalPreload.Held = true end
if syncState.stage < 1 then
syncState.stage = 1
syncState.targetFrac = syncStageTargets[1]
syncState.label = "Connexion au serveur…"
end
syncState.displayFrac = math.min(syncState.displayFrac, syncState.targetFrac)

local width, height, u, place = makeScaler()

local veil = vgui.Create("EditablePanel", parent)
veil:Dock(FILL)
veil:SetSize(ScrW(), ScrH())
veil:SetZPos(100)
veil.Paint = function(_, w, h)
surface.SetDrawColor(M.colModalVeil)
surface.DrawRect(0, 0, w, h)
end

local cardW, cardH = 832, 551
local cardBaseX = u(math.floor((width - cardW) * 0.5))
local cardBaseY = u(math.floor((height - cardH) * 0.5))
local card = place(makeGlassPanel(veil, u), math.floor((width - cardW) * 0.5), math.floor((height - cardH) * 0.5), cardW, cardH)
card:DockPadding(u(32), u(30), u(32), u(30))

veil.PerformLayout = function(_, vw, vh)
cardBaseX = math.floor((vw - card:GetWide()) * 0.5)
cardBaseY = math.floor((vh - card:GetTall()) * 0.5)
if not syncState.transitioning and IsValid(card) then
card:SetPos(cardBaseX, cardBaseY)
end
end


local brand = vgui.Create("DPanel", card)
brand:Dock(TOP)
brand:DockMargin(0, 0, 0, u(16))
brand:SetTall(u(32))
brand.Paint = function(_, _, h)
MRPUI.DrawBrand(u(12), h / 2, u(22))
draw.SimpleText(GAMEMODE.Name, UI.GetFont("caption16"), u(32), h * 0.5, C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


local titleLbl = UI.Create("DLabel", card)
titleLbl:Dock(TOP)
titleLbl:DockMargin(0, 0, 0, u(16))
titleLbl:SetTall(u(40))
titleLbl:SetFont(UI.GetFont("heading"))
titleLbl:SetTextColor(C.text)
titleLbl:SetText("Synchronisation de la session")


local progPanel = vgui.Create("DPanel", card)
progPanel:Dock(TOP)
progPanel:DockMargin(0, 0, 0, u(16))
progPanel:SetTall(u(52))
progPanel:SetMouseInputEnabled(false)
progPanel.Paint = function(_, pw)
local failed = syncState.failed == true
local pct = math.floor(math.Clamp(syncState.displayFrac, 0, 1) * 100 + 0.5)
draw.SimpleText(MRPUI.FitText(syncState.label, UI.GetFont("caption16"), pw - u(72)),
UI.GetFont("caption16"), 0, u(2), failed and C.danger or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(tostring(pct) .. " %", UI.GetFont("title"),
pw, 0, failed and C.danger or C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

local barY, barH = u(40), u(8)
local rad = u(4)
R.Rect(0, barY, pw, barH, rad, colTrackBg)
local fillW = math.Clamp(syncState.displayFrac, 0, 1) * pw
if fillW >= 2 then
R.Rect(0, barY, fillW, barH, rad, failed and C.danger or C.gold)
end
if not failed and syncState.displayFrac > 0.05 and syncState.displayFrac < 1 then
local sweep = ((RealTime() * 1.1) % 1) * fillW
local sw = math.min(u(54), fillW)
local sx = math.Clamp(sweep - sw * 0.5, 0, math.max(0, fillW - sw))
R.Rect(sx, barY, sw, barH, rad, colSyncShimmer)
end
end

addDivider(card, 0, 16, u)


local retryRow = vgui.Create("EditablePanel", card)
retryRow:Dock(BOTTOM)
retryRow:SetTall(u(48))
retryRow:SetVisible(false)

local retryBtn = makeButton(retryRow, "Réessayer la synchronisation", "primary", function()
syncState.failed = false
syncState.stage = 1
syncState.targetFrac = syncStageTargets[1]
syncState.label = "Nouvelle tentative de synchronisation…"
syncState.openedAt = RealTime()
syncState.retried = true
requestCharacters()
end)
retryBtn:Dock(RIGHT)
retryBtn:SetWide(u(268))


local stepsPanel = vgui.Create("DPanel", card)
stepsPanel:Dock(FILL)
stepsPanel:SetMouseInputEnabled(false)
stepsPanel.Paint = function(_, pw)
local rowH = u(40)
local rowGap = u(3)
local iconSz = u(18)
local badgeIconSz = u(16)

for i, step in ipairs(syncStepDefs) do
local ry = (i - 1) * (rowH + rowGap)
local done = syncState.stage >= step.minStage
local isCurrent = (syncState.stage == step.minStage - 1)
local interrupted = syncState.failed and isCurrent

local labelCol = C.muted
local badgeText, badgeIcon, badgeCol, badgeBg
if done then
labelCol = C.text
badgeText, badgeIcon, badgeCol, badgeBg = "Validé", "check", C.success, C.card
elseif interrupted then
labelCol = C.danger
badgeText, badgeIcon, badgeCol, badgeBg = "Interrompu", "warning", C.danger, C.input
elseif isCurrent then
labelCol = C.text
badgeText, badgeIcon, badgeCol, badgeBg = "En cours", "loading", C.info, C.card
else
badgeText, badgeIcon, badgeCol, badgeBg = "En attente", "clock", C.muted, C.input
end

UI.Icon(step.icon, 0, ry + math.floor((rowH - iconSz) * 0.5), iconSz, labelCol)
draw.SimpleText(step.label, UI.GetFont("caption16"), u(28), ry + rowH * 0.5, labelCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

surface.SetFont(UI.GetFont("metaStrong12"))
local tw = surface.GetTextSize(badgeText)
local bw = u(10) + badgeIconSz + u(7) + tw + u(10)
local bh = u(34)
local bx = pw - bw
local by = ry + math.floor((rowH - bh) * 0.5)

if R.CarbonGradient then
R.CarbonGradient(bx, by, bw, bh, u(2), C.controlTop, C.controlBot, C.border, C.topSpecular)
else
R.Rect(bx, by, bw, bh, u(8), badgeBg)
R.Outline(bx, by, bw, bh, u(2), C.border, 1)
end
UI.Icon(badgeIcon, bx + u(10), by + math.floor((bh - badgeIconSz) * 0.5), badgeIconSz, badgeCol)
draw.SimpleText(badgeText, UI.GetFont("metaStrong12"),
bx + u(10) + badgeIconSz + u(7), by + bh * 0.5, badgeCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

veil.Think = function(self)
local dt = RealFrameTime()
local now = RealTime()

if not state.ready and not syncState.failed and not syncState.retried and (now - syncState.openedAt) > 2.5 then
syncState.retried = true
requestCharacters()
end

if state.ready then loadWeapons(now) end

titleLbl:SetText(syncState.failed and "Délai de synchronisation dépassé" or "Synchronisation de la session")
retryRow:SetVisible(syncState.failed == true)

if not syncState.failed then
local speed = state.ready and 10 or 5.5
syncState.displayFrac = Lerp(1 - math.exp(-dt * speed), syncState.displayFrac, syncState.targetFrac)
if math.abs(syncState.displayFrac - syncState.targetFrac) < 0.004 then
syncState.displayFrac = syncState.targetFrac
end
end

if state.ready and not syncState.transitioning and syncState.displayFrac >= 0.992 then
if not syncState.readyAt then
syncState.readyAt = now
syncState.label = "Prêt — ouverture de vos personnages…"
if IsValid(M.pageHost) then
M.pageHost:SetAlpha(0)
M.renderPage("home")
end
elseif (now - syncState.readyAt) >= 0.22 then
syncState.transitioning = true
syncState.transitionStart = now
end
end

if syncState.transitioning then
local frac = math.Clamp((now - syncState.transitionStart) / syncState.transitionDuration, 0, 1)
local eased = easeOutCubic(frac)
self:SetAlpha(math.floor((1 - eased) * 255))
if IsValid(card) then
card:SetPos(cardBaseX, math.floor(cardBaseY - eased * u(24)))
end
if IsValid(M.pageHost) then
M.pageHost:SetAlpha(math.floor(eased * 255))
end
if frac >= 1 then
syncState.active = false
syncState.transitioning = false
syncSelectionPalette()
if IsValid(M.pageHost) then M.pageHost:SetAlpha(255) end
self:Remove()
end
end
end

veil.OnRemove = function()
if MarnalPreload then MarnalPreload.Held = false end
end

M.syncVeil = veil
return veil
end

local function addRenameBadges(root, height, u, place)
local top = (height - 1080) * 0.5
local badgeFont = UI.GetFont("metaStrong12")

for index = 1, ParadoxMRP.Settings.maxCharacterSlots do
local char = state.characters[index]

if char and char.forceRename then
local badge = place(
vgui.Create("DPanel", root),
88 + 480 - 184,
top + 280 + (index - 1) * 124 + 8,
174,
22
)
badge:SetMouseInputEnabled(false)
badge.Paint = function(_, w, h)
R.Rect(0, 0, w, h, u(2), colRenameBadgeBg)
R.Outline(0, 0, w, h, u(2), colRenameBadgeBorder, 1)
UI.Icon("warning", u(6), math.floor((h - u(12)) * 0.5), u(12), C.warning)
draw.SimpleText(
"RENOMMAGE REQUIS",
badgeFont,
u(22),
h * 0.5,
C.warning,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end
end
end
end

M.renderPage = function(page)
if not IsValid(M.overlay) or not IsValid(M.pageHost) then return end
closeUnlockModal()
closeDeleteModal()
local kind = M.getSlotKind(M.activeSlot)
if kind == "free" then
M.currentPage = page == "faction" and "faction" or "editor"
elseif kind == "occupied" then
M.currentPage = "dossier"
else
M.currentPage = "home"
end
syncSelectionPalette()
M.pageHost:Clear()
local width, height, u, place = makeScaler()
renderHome(M.pageHost, width, height, u, place)
addRenameBadges(M.pageHost, height, u, place)
if kind == "free" then
renderEditor(M.pageHost, width, height, u, place)
elseif kind == "occupied" then
renderDossier(M.pageHost, width, height, u, place)
end
end

local function openCharacters()
if IsValid(M.overlay) then
if ParadoxMRP.Palettes then ParadoxMRP.Palettes.SetSelectionScreenActive(true) end
syncSelectionPalette()
M.overlay:MakePopup()
requestCharacters()
return
end

if ParadoxMRP.Palettes then ParadoxMRP.Palettes.SetSelectionScreenActive(true) end
M.overlay = MRPUI.CreateOverlay("ParadoxMRPCharacters")

startStage()
M.pageHost = vgui.Create("EditablePanel", M.overlay)
M.pageHost:Dock(FILL)
M.pageHost:SetPaintBackgroundEnabled(false)

M.overlay.OnRemove = function()
closeUnlockModal()
closeDeleteModal()

if M.closeRenameModal then M.closeRenameModal() end

syncState.active = false
syncState.transitioning = false
M.syncVeil = nil
M.pageHost = nil
stopStage()
if ParadoxMRP.Palettes then ParadoxMRP.Palettes.SetSelectionScreenActive(false) end
end

local baseKey = M.overlay.OnKeyCodePressed
M.overlay.OnKeyCodePressed = function(self, key)
if syncState.active then return end
if key == KEY_ESCAPE then
if IsValid(M.renameModal) then
if not M.renameSubmitting and M.closeRenameModal then M.closeRenameModal() end
gui.HideGameUI()
return
end
if IsValid(M.deleteModal) then
if not M.deleteSubmitting then closeDeleteModal() end
gui.HideGameUI()
return
end
if IsValid(M.unlockModal) then
closeUnlockModal()
gui.HideGameUI()
return
end
local ply = LocalPlayer()
if not IsValid(ply) or not ply:GetChar() then
gui.HideGameUI()
return
end
end
local focus = vgui.GetKeyboardFocus()
local typing = IsValid(focus) and (focus.paradoxClass == "DTextEntry" or focus.paradoxClass == "DComboBox")
if not typing and not IsValid(M.unlockModal) and not IsValid(M.deleteModal) and not IsValid(M.renameModal) then
if key == KEY_LEFT or key == KEY_A or key == KEY_Q then
rotateCarousel(-1)
return
end
if key == KEY_RIGHT or key == KEY_D then
rotateCarousel(1)
return
end
end
if baseKey then baseKey(self, key) end
end

local baseThink = M.overlay.Think
M.overlay.Think = function(self)
if baseThink then baseThink(self) end
local ply = LocalPlayer()
if self.PendingCharacter and IsValid(ply) and ply:GetCharID() == self.PendingCharacter and ply:GetChar() then
self:Remove()
end
end

if state.ready then
M.renderPage("home")
requestCharacters()
else
M.pageHost:SetAlpha(0)
createSyncVeil(M.overlay)
requestCharacters()
end
end

net.Receive("ParadoxMRP:SyncStage", function()
local stageIdx = net.ReadUInt(4)
local total = math.max(1, net.ReadUInt(4))
local label = net.ReadString()

if stageIdx == 0 then
syncState.failed = true
syncState.label = label ~= "" and label or "Échec de synchronisation."
return
end

syncState.failed = false
syncState.stage = math.max(syncState.stage, stageIdx)
syncState.total = total
if label ~= "" then syncState.label = label end

local nextTarget = syncStageTargets[stageIdx] or syncStageTargets[5]
syncState.targetFrac = math.max(syncState.targetFrac, nextTarget)
end)

net.Receive("ParadoxMRP:Characters", function()
state.ready = net.ReadBool()
state.maxSlots = net.ReadUInt(4)
state.hasShopSlot = net.ReadBool()
state.isVIP = net.ReadBool()
state.boutiquePoints = net.ReadUInt(32)
state.characters = {}

local count = net.ReadUInt(5)
for index = 1, count do
state.characters[index] = {
id = net.ReadUInt(32),
name = net.ReadString(),
nickname = net.ReadString(),
forceRename = net.ReadBool(),
job = net.ReadString(),
faction = net.ReadString(),
regiment = net.ReadString(),
rankID = net.ReadUInt(8),
level = net.ReadUInt(8),
model = net.ReadString(),
sex = net.ReadString(),
age = net.ReadUInt(7),
description = net.ReadString(),
skin = net.ReadUInt(8),
}
end

if state.ready then
syncState.failed = false
syncState.stage = math.max(syncState.stage, 5)
syncState.targetFrac = math.max(syncState.targetFrac, syncStageTargets[5])
if IsValid(M.overlay) and not syncState.active then
if M.createdSlot then
M.activeSlot = math.Clamp(M.createdSlot, 1, math.max(1, #state.characters))
M.createdSlot = nil
end
M.renderPage(M.currentPage)
end
end
end)

net.Receive("ParadoxMRP:CreateCharacterResult", function()
local success = net.ReadBool()
local message = net.ReadString()
M.editorSubmitting = false
if success then


M.createdSlot = #state.characters + 1
M.setEditorError()
draft.first, draft.last, draft.nickname, draft.age, draft.description = "", "", "", "22", ""
return
end
M.setEditorError(message ~= "" and message or "Création impossible.")
if IsValid(M.editorSubmitBtn) then
M.editorSubmitBtn:SetEnabled(true)
M.editorSubmitBtn:SetText("CRÉER LE PERSONNAGE")
end
end)

net.Receive("ParadoxMRP:DeleteCharacterResult", function()
local ok = net.ReadBool()
local deletedID = net.ReadUInt(32)
local message = net.ReadString()
local text = message ~= "" and message or (ok and "Personnage supprimé définitivement." or "Suppression refusée.")

M.deleteSubmitting = false

if ok then
local ply = LocalPlayer()

if IsValid(ply) and ply.paradoxCharacters then
ply.paradoxCharacters[deletedID] = nil
end

if state.activeID == deletedID then
state.activeID = 0
end

closeDeleteModal()

if MRPUI and MRPUI.Toast then
MRPUI.Toast("success", "Personnages", text, 5)
else
chat.AddText(C.success, "[Personnages] ", C.text, text)
end

return
end

if IsValid(M.deleteModal) then
if IsValid(M.deleteErrorLbl) then
M.deleteErrorLbl:SetText(text)
M.deleteErrorLbl:SetVisible(true)
end

if IsValid(M.deleteCancelBtn) then
M.deleteCancelBtn:SetEnabled(true)
end

if IsValid(M.deleteConfirmBtn) then
local raw = IsValid(M.deleteConfirmEntry) and M.deleteConfirmEntry:GetValue() or ""
local ready = string.lower(string.Trim(raw)) == "supprimer"
M.deleteConfirmBtn:SetText("Supprimer définitivement")
M.deleteConfirmBtn:SetEnabled(ready)
end

return
end

if MRPUI and MRPUI.Toast then
MRPUI.Toast("warning", "Personnages", text, 5)
else
chat.AddText(C.danger, "[Personnages] ", C.text, text)
end
end)

net.Receive("ParadoxMRP:RequireRename", function()
local charID = net.ReadUInt(32)
local currentName = net.ReadString()
local isVIP = net.ReadBool()

if IsValid(M.overlay) then
M.overlay.PendingCharacter = nil
end

if M.openRenameModal then
M.openRenameModal(charID, currentName, isVIP)
end
end)

net.Receive("ParadoxMRP:RenameCharacterResult", function()
local ok = net.ReadBool()
local renamedID = net.ReadUInt(32)
local message = net.ReadString()
local text = message ~= "" and message
or (ok and "Nom RP mis à jour." or "Renommage refusé.")

M.renameSubmitting = false

if ok then
if M.closeRenameModal then M.closeRenameModal() end

if IsValid(M.overlay) and renamedID > 0 then
M.overlay.PendingCharacter = renamedID
end

if MRPUI and MRPUI.Toast then
MRPUI.Toast("success", "Personnages", text, 5)
else
chat.AddText(C.success, "[Personnages] ", C.text, text)
end

return
end

if IsValid(M.overlay) then
M.overlay.PendingCharacter = nil
end

if IsValid(M.renameModal) then
if IsValid(M.renameErrorLbl) then
M.renameErrorLbl:SetText(text)
M.renameErrorLbl:SetVisible(true)
end

if IsValid(M.renameCancelBtn) then
M.renameCancelBtn:SetEnabled(true)
end

if IsValid(M.renameSubmitBtn) then
local labelText = IsValid(M.overlay) and "Valider et déployer" or "Valider le renommage"
M.renameSubmitBtn:SetText(labelText)
M.renameSubmitBtn:SetEnabled(true)
end

return
end

if MRPUI and MRPUI.Toast then
MRPUI.Toast("warning", "Personnages", text, 5)
else
chat.AddText(C.danger, "[Personnages] ", C.text, text)
end
end)



hook.Add("OnScreenSizeChanged", "ParadoxMRP:CharacterLayout", function()
if not IsValid(M.overlay) then return end
timer.Simple(0, function()
if not IsValid(M.overlay) then return end
M.overlay:SetSize(ScrW(), ScrH())
if state.ready then
M.renderPage(M.currentPage)
end
end)
end)

hook.Add("ShutDown", "ParadoxMRP:CharCarouselCleanup", stopStage)
net.Receive("ParadoxMRP:OpenCharacters", openCharacters)
concommand.Add("paradoxmrp_characters", openCharacters)
hook.Add("InitPostEntity", "ParadoxMRP:OpenCharacters", openCharacters)

