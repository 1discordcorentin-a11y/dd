-- oink.industries
-- lua source: @militaryrp/gamemode/modules/characters/cl_menu_home.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local M = ParadoxMRP.Characters._cl
local colModalVeil = M.colModalVeil
local state = M.state
local formatPB = M.formatPB

local font = MRPUI.Font

local slotStart = MRPUI.ThemeSwatch("raised", 217)
local slotEnd = MRPUI.ThemeSwatch("raised", 31)
local slotHover = MRPUI.ThemeSwatch("raised", 115)
M.slotTint = {
blue = MRPUI.Swatch(25, 51, 74),
green = MRPUI.Swatch(43, 59, 36),
}

local function makeScaler()
local sw, sh = ScrW(), ScrH()
local sc = math.min(sw / 1920, sh / 1080)
local width, height = sw / sc, sh / sc
local function u(v) return math.floor(v * sc + 0.5) end
local function place(panel, x, y, w, h)
panel:SetPos(u(x), u(y))
panel:SetSize(u(w), u(h))
return panel
end
return width, height, u, place
end

local function makeGlassPanel(parent)
local panel = UI.Create("DPanel", parent)
panel.paradoxRoot = true
return panel
end

local function makeButton(parent, label, variant, onClick)
local btn = MRPUI.LayoutButton(parent)
btn:SetText(label or "")
btn:SetFont(font("action"))
btn.paradoxVariant = variant
btn.DoClick = function(self)
if onClick and self:IsEnabled() then onClick(self) end
end
return btn
end

local function makeIconButton(parent, iconName, onClick, tooltip)
local button = makeButton(parent, "", "icon", onClick)
button.paradoxIcon = iconName
if tooltip then button:SetTooltip(tooltip) end
return button
end

function M.primary(parent, label, onClick, u)
local button = makeButton(parent, label, "primary", onClick)
button:SetContentAlignment(4)
button:SetTextInset(u(16), 0)
return button
end

local function label(parent, text, role, color)
local panel = UI.Create("DLabel", parent)
panel:SetFont(font(role))
panel:SetTextColor(color or C.text)
panel:SetText(text)
if role ~= "body" then MRPUI.StyleLabel(panel, role, 4) end
panel:SetMouseInputEnabled(false)
return panel
end

local function rotateCarousel(delta)
if M.editorSubmitting then return end
M.activeSlot = ((M.activeSlot - 1 + delta) % ParadoxMRP.Settings.maxCharacterSlots) + 1
M.renderPage("home")
end

local function addDivider(parent, marginTop, marginBottom, u)
local div = vgui.Create("DPanel", parent)
div:Dock(TOP)
div:DockMargin(0, u(marginTop or 0), 0, u(marginBottom or 0))
div:SetTall(1)
div.Paint = function(_, w, h)
surface.SetDrawColor(C.divider)
surface.DrawRect(0, 0, w, h)
end
return div
end


local function closeUnlockModal()
if IsValid(M.unlockModal) then
M.unlockModal:Remove()
M.unlockModal = nil
end
end

local function openUnlockModal()
closeUnlockModal()
if not IsValid(M.overlay) then return end

local width, height, u, place = makeScaler()
local cost = ParadoxMRP.Settings.extraSlotCostPB
local remaining = math.max(0, state.boutiquePoints - cost)

local veil = vgui.Create("EditablePanel", M.overlay)
veil:Dock(FILL)
veil:SetZPos(90)
veil.Paint = function(_, w, h)
surface.SetDrawColor(colModalVeil)
surface.DrawRect(0, 0, w, h)
end
veil.OnMousePressed = function(_, code)
if code == MOUSE_LEFT then closeUnlockModal() end
end

local cardW, cardH = 628, 406
local card = place(makeGlassPanel(veil, u), math.floor((width - cardW) * 0.5), math.floor((height - cardH) * 0.5), cardW, cardH)
card:DockPadding(u(26), u(24), u(26), u(28))


local footer = vgui.Create("EditablePanel", card)
footer:Dock(BOTTOM)
footer:SetTall(u(48))

local cancelBtn = makeButton(footer, "Annuler", nil, closeUnlockModal)
cancelBtn:Dock(LEFT)
cancelBtn:SetWide(u(122))

local confirmBtn = makeButton(footer, "Confirmer", "primary", function()
net.Start("ParadoxMRP:UnlockExtraSlot")
net.WriteUInt(cost, 31)
net.SendToServer()
closeUnlockModal()
end)
confirmBtn:Dock(RIGHT)
confirmBtn:SetWide(u(170))


local hdr = vgui.Create("EditablePanel", card)
hdr:Dock(TOP)
hdr:DockMargin(0, 0, 0, u(16))
hdr:SetTall(u(44))

local closeBtn = makeIconButton(hdr, "close", closeUnlockModal)
closeBtn:Dock(RIGHT)
closeBtn:DockMargin(0, u(6), 0, u(6))
closeBtn:SetWide(u(32))

local title = UI.Create("DLabel", hdr)
title:Dock(FILL)
title:SetFont(font("heading"))
title:SetTextColor(C.text)
title:SetText("Débloquer l'emplacement " .. M.activeSlot)

local desc = UI.Create("DLabel", card)
desc:Dock(TOP)
desc:DockMargin(0, 0, 0, u(16))
desc:SetTall(u(24))
desc:SetFont(font("body"))
desc:SetTextColor(C.muted)
desc:SetText("Le déblocage de cet emplacement est permanent.")


local costBox = vgui.Create("DPanel", card)
costBox:Dock(TOP)
costBox:DockMargin(0, 0, 0, u(16))
costBox:SetTall(u(64))
costBox.Paint = function(_, w, h)
if R.CarbonGradient then
R.CarbonGradient(0, 0, w, h, u(2), C.inputTop, C.inputBot, C.border, nil)
else
R.Rect(0, 0, w, h, u(2), C.input)
end
draw.SimpleText("Coût du déblocage", font("body"), u(16), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(formatPB(cost), font("heading"), w - u(16), h * 0.5, C.gold, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local remLbl = UI.Create("DLabel", card)
remLbl:Dock(TOP)
remLbl:DockMargin(0, 0, 0, u(16))
remLbl:SetTall(u(24))
remLbl:SetFont(font("body"))
remLbl:SetTextColor(C.muted)
remLbl:SetText("Solde après déblocage · " .. formatPB(remaining))

addDivider(card, 0, 0, u)

M.unlockModal = veil
end

local function renderLocked(root, width, top, u, place, kind)
local x = width - 588
local isShop = kind == "shop"
place(label(root, "EMPLACEMENT " .. M.activeSlot, "headline"), x, top + 316, 500, 60)
if not isShop then
place(label(root, "RÉSERVÉ AUX MEMBRES VIP", "heading", C.muted), x, top + 398, 500, 54)
return
end

local cost = ParadoxMRP.Settings.extraSlotCostPB
local missing = cost - state.boutiquePoints
place(label(root, "DÉBLOCAGE PERMANENT", "heading"), x, top + 390, 500, 48)
place(label(root, "Solde boutique   ·   " .. formatPB(state.boutiquePoints), "text18", C.muted),
x, top + 452, 500, 36)
local PB = ParadoxMRP.BoutiquePoints
if PB and PB.EstOuverte and not PB.EstOuverte() then
place(label(root, PB.MessageFermee, "body", C.warning), x, top + 494, 500, 32)
local closed = M.primary(root, "BOUTIQUE FERMÉE", function() end, u)
place(closed, x, top + 550, 500, 64)
closed:SetEnabled(false)
return
end
if missing > 0 then
place(label(root, "Il manque " .. formatPB(missing) .. " pour cet emplacement.", "body", C.warning),
x, top + 494, 500, 32)
end
local button = M.primary(root, "DÉBLOQUER   ·   " .. formatPB(cost), openUnlockModal, u)
place(button, x, top + 550, 500, 64)
button:SetEnabled(missing <= 0)
end

local function slotCopy(index, kind, char, activeID)
if char then
local faction = ParadoxMRP.GetFaction(char.faction)
local regiment = ParadoxMRP.JobRegiments[char.regiment]
local rank = faction and faction.ranks[char.rankID]
local unit = regiment and regiment.short or (faction and faction.regimentShort)
local status = char.id == activeID and "En jeu" or (rank and rank.name or char.job)
local displayName = ParadoxMRP.FormatCharacterDisplayName(char.name, char.nickname)

return displayName, unit and (status .. "   ·   " .. unit) or status
end
if kind == "free" then
local detail = "Emplacement " .. index
if index == 1 then
detail = "Premier emplacement"
elseif index == state.maxSlots and state.isVIP then
detail = "Emplacement VIP"
elseif index == state.maxSlots and state.hasShopSlot then
detail = "Emplacement boutique"
end
return "NOUVELLE RECRUE", detail
end
if kind == "shop" then return "EMPLACEMENT " .. index, "Débloquer   ·   " .. formatPB(ParadoxMRP.Settings.extraSlotCostPB) end
return "EMPLACEMENT VIP", "Réservé aux membres VIP"
end

local function addSlot(root, index, activeID, top, u, place)
local kind = M.getSlotKind(index)
local char = state.characters[index]
local selected = index == M.activeSlot
local locked = kind == "shop" or kind == "vip"
local title, detail = slotCopy(index, kind, char, activeID)
local heading, body = font("heading"), font("body")
local fullTitle = title
title = MRPUI.FitText(title, heading, u(332))
detail = MRPUI.FitText(detail, body, u(332))

local row = makeButton(root, "", nil, function()
if not selected then rotateCarousel(index - M.activeSlot) end
end)
place(row, 88, top + 280 + (index - 1) * 124, 480, 112)
if title ~= fullTitle then row:SetTooltip(fullTitle) end
if char then place(MRPUI.Flag(row, char.faction, u(48), u(32)), 24, 40, 48, 32) end
row.Paint = function(self, w, h)
local hot = self:IsHovered() or self:HasFocus()
if selected then
local side = ParadoxMRP.Palettes.GetActiveID()
local fill = M.slotTint[side] or C.selected
R.Rect(0, 0, w, h, 0, fill)
else
local edge = UI.TransitionColor(self, "edge", hot and slotHover or slotEnd, 0.14)
R.Gradient(0, 0, w, h, 0, slotStart, edge, false)
end
local ink = selected and C.goldHover or (locked and not hot and C.muted or C.text)
if not char then
R.Outline(u(24), u(32), u(48), u(48), 0, selected and C.blueLight or C.line, 1)
UI.Icon(locked and "lock" or "plus", u(36), u(44), u(24), locked and ink or C.text)
end
MRPUI.DrawText(title, "heading", u(96), u(43), ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
MRPUI.DrawText(detail, "body", u(96), u(76), selected and C.text or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
UI.Icon(selected and "check" or "chevron_right", u(436), u(44), u(24), selected and C.text or ink)
end
end

local function renderHome(root, width, height, u, place)
local top = (height - 1080) * 0.5
local ply = LocalPlayer()
local activeID = IsValid(ply) and ply:GetChar() and ply:GetCharID()
place(label(root, "PERSONNAGES", "display"), 88, top + 87, 540, 88)

for index = 1, ParadoxMRP.Settings.maxCharacterSlots do
addSlot(root, index, activeID, top, u, place)
end

local function accountAction(x, symbol, text, callback, tooltip)
local button = makeIconButton(root, symbol, callback, tooltip or text)
place(button, x, height - 144, 48, 48)
local caption = makeButton(root, text, "ghost", callback)
if tooltip then caption:SetTooltip(tooltip) end
caption:SetContentAlignment(4)
caption:SetTextInset(u(16), 0)
place(caption, x + 48, height - 144, 168, 48)
end
local account = string.format("%d / %d emplacements occupés   ·   %s   ·   %s",
#state.characters, state.maxSlots, state.isVIP and "VIP" or "Standard", formatPB(state.boutiquePoints))
accountAction(88, "refresh", "ACTUALISER", M.requestCharacters, account)
if activeID then
accountAction(328, "back", "REPRENDRE", function() MRPUI.CloseOverlay(M.overlay) end)
end

local links = istable(ParadoxMRP.Settings.links) and ParadoxMRP.Settings.links or {}
local x = width - 88
local PB = ParadoxMRP.BoutiquePoints
for _, name in ipairs({ "Boutique", "Règlement", "Workshop", "Discord" }) do
local url = links[name]

local closedShop = name == "Boutique" and PB and PB.EstOuverte and not PB.EstOuverte()
if closedShop or (isstring(url) and url:match("^https?://")) then
x = x - 134
place(makeButton(root, name, "ghost", function()
if closedShop then return PB.OpenBoutique() end
gui.OpenURL(url)
end), x, height - 144, 126, 48)
end
end

local kind = M.getSlotKind(M.activeSlot)
if kind == "shop" or kind == "vip" then
renderLocked(root, width, top, u, place, kind)
end
end

local colDangerBg = Color(92, 24, 24, 150)

local function closeDeleteModal()
if IsValid(M.deleteModal) then
M.deleteModal:Remove()
end

M.deleteModal = nil
M.deleteErrorLbl = nil
M.deleteConfirmBtn = nil
M.deleteCancelBtn = nil
M.deleteConfirmEntry = nil
end

local function isDeleteWordValid(text)
return string.lower(string.Trim(text or "")) == "supprimer"
end

local function openDeleteModal(char)
closeDeleteModal()
closeUnlockModal()

if not IsValid(M.overlay) or not istable(char) then return end

local width, height, u, place = makeScaler()
local faction = ParadoxMRP.GetFaction(char.faction)
local rank = faction and faction.ranks[char.rankID]
local country = faction and faction.country or char.faction or "—"
local rankName = rank and rank.name or tostring(char.rankID or 1)
local metaLine = string.format("%s  ·  %s  ·  Niv. %d", country, rankName, tonumber(char.level) or 1)

local veil = vgui.Create("EditablePanel", M.overlay)
veil:Dock(FILL)
veil:SetZPos(92)
veil.Paint = function(_, w, h)
surface.SetDrawColor(colModalVeil)
surface.DrawRect(0, 0, w, h)
end
veil.OnMousePressed = function(_, code)
if code == MOUSE_LEFT and not M.deleteSubmitting then
closeDeleteModal()
end
end

local cardW, cardH = 640, 486
local card = place(
makeGlassPanel(veil, u),
math.floor((width - cardW) * 0.5),
math.floor((height - cardH) * 0.5),
cardW,
cardH
)
card:DockPadding(u(26), u(24), u(26), u(26))

local footer = vgui.Create("EditablePanel", card)
footer:Dock(BOTTOM)
footer:SetTall(u(48))

local cancelBtn = makeButton(footer, "Annuler", nil, function()
if not M.deleteSubmitting then
closeDeleteModal()
end
end)
cancelBtn:Dock(LEFT)
cancelBtn:SetWide(u(130))
cancelBtn:SetEnabled(not M.deleteSubmitting)

local confirmBtn = makeButton(footer, "Supprimer définitivement", "danger", function()
if M.deleteSubmitting then return end

local raw = IsValid(M.deleteConfirmEntry) and M.deleteConfirmEntry:GetValue() or ""

if not isDeleteWordValid(raw) then return end

M.deleteSubmitting = true

if IsValid(M.deleteErrorLbl) then
M.deleteErrorLbl:SetText("")
M.deleteErrorLbl:SetVisible(false)
end

if IsValid(M.deleteConfirmBtn) then
M.deleteConfirmBtn:SetEnabled(false)
M.deleteConfirmBtn:SetText("SUPPRESSION…")
end

if IsValid(M.deleteCancelBtn) then
M.deleteCancelBtn:SetEnabled(false)
end

net.Start("ParadoxMRP:DeleteCharacter")
net.WriteUInt(char.id, 32)
net.WriteString(string.Trim(raw))
net.SendToServer()
end)
confirmBtn:Dock(RIGHT)
confirmBtn:SetWide(u(248))
confirmBtn:SetEnabled(false)

local div = vgui.Create("DPanel", card)
div:Dock(BOTTOM)
div:DockMargin(0, u(10), 0, u(12))
div:SetTall(1)
div.Paint = function(_, w, h)
surface.SetDrawColor(C.divider)
surface.DrawRect(0, 0, w, h)
end

local hdr = vgui.Create("EditablePanel", card)
hdr:Dock(TOP)
hdr:DockMargin(0, 0, 0, u(12))
hdr:SetTall(u(42))

local closeBtn = makeIconButton(hdr, "close", function()
if not M.deleteSubmitting then
closeDeleteModal()
end
end)
closeBtn:Dock(RIGHT)
closeBtn:DockMargin(0, u(5), 0, u(5))
closeBtn:SetWide(u(32))

local title = UI.Create("DLabel", hdr)
title:Dock(FILL)
title:SetFont(font("heading"))
title:SetTextColor(C.text)
title:SetText("Supprimer le personnage")

local deleteDisplayName = ParadoxMRP.FormatCharacterDisplayName(char.name, char.nickname)
local idBox = vgui.Create("DPanel", card)
idBox:Dock(TOP)
idBox:DockMargin(0, 0, 0, u(12))
idBox:SetTall(u(56))
idBox.Paint = function(_, w, h)
R.Rect(0, 0, w, h, u(2), C.raised)
R.Outline(0, 0, w, h, u(2), C.border, 1)
draw.SimpleText(
MRPUI.FitText(deleteDisplayName, font("action"), w - u(32)),
font("action"),
u(16),
u(20),
C.text,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
draw.SimpleText(
MRPUI.FitText(metaLine, font("meta12"), w - u(32)),
font("meta12"),
u(16),
u(40),
C.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

local warnBox = vgui.Create("DPanel", card)
warnBox:Dock(TOP)
warnBox:DockMargin(0, 0, 0, u(14))
warnBox:SetTall(u(104))
warnBox:DockPadding(u(14), u(10), u(14), u(10))
warnBox.Paint = function(_, w, h)
R.Rect(0, 0, w, h, u(2), colDangerBg)
R.Outline(0, 0, w, h, u(2), C.danger, 1)
end

local warnTitle = UI.Create("DLabel", warnBox)
warnTitle:Dock(TOP)
warnTitle:SetTall(u(22))
warnTitle:SetFont(font("action"))
warnTitle:SetTextColor(C.danger)
warnTitle:SetText("ATTENTION — ACTION IRRÉVERSIBLE")

local warnDesc = UI.Create("DLabel", warnBox)
warnDesc:Dock(FILL)
warnDesc:DockMargin(0, u(4), 0, 0)
warnDesc:SetFont(font("body"))
warnDesc:SetTextColor(C.text)
warnDesc:SetWrap(true)
warnDesc:SetContentAlignment(7)
warnDesc:SetText(
"En supprimant ce personnage, vous allez TOUT perdre définitivement : "
.. "argent, compte bancaire, grade, armes, accessoires, véhicules, "
.. "whitelists, brevets, médailles et progression."
)

local promptLbl = UI.Create("DLabel", card)
promptLbl:Dock(TOP)
promptLbl:DockMargin(0, 0, 0, u(6))
promptLbl:SetTall(u(22))
promptLbl:SetFont(font("body"))
promptLbl:SetTextColor(C.muted)
promptLbl:SetText("Tapez « supprimer » pour confirmer la suppression définitive :")

local entryBox = UI.TextEntry(card)
entryBox:Dock(TOP)
entryBox:DockMargin(0, 0, 0, u(6))
entryBox:SetTall(u(48))
local entry = entryBox.Entry
entry.paradoxDirect = false
entryBox.paradoxEntryPadding = math.max(4, math.floor(u(14) / UI.Options.scale))
entry:SetFont(font("text18"))
entry:SetPlaceholderText("supprimer")
entry:SetUpdateOnType(true)
entry.OnValueChange = function(_, value)
if IsValid(confirmBtn) then
confirmBtn:SetEnabled(not M.deleteSubmitting and isDeleteWordValid(value))
end
end

local errLbl = UI.Create("DLabel", card)
errLbl:Dock(TOP)
errLbl:DockMargin(0, 0, 0, u(4))
errLbl:SetTall(u(34))
errLbl:SetFont(font("body"))
errLbl:SetTextColor(C.danger)
errLbl:SetWrap(true)
errLbl:SetVisible(false)

M.deleteModal = veil
M.deleteErrorLbl = errLbl
M.deleteConfirmBtn = confirmBtn
M.deleteCancelBtn = cancelBtn
M.deleteConfirmEntry = entry

entry:RequestFocus()
end

M.font = font
M.label = label
M.makeScaler = makeScaler
M.makeGlassPanel = makeGlassPanel
M.makeButton = makeButton
M.makeIconButton = makeIconButton
M.addDivider = addDivider
M.rotateCarousel = rotateCarousel
M.closeUnlockModal = closeUnlockModal
M.closeDeleteModal = closeDeleteModal
M.openDeleteModal = openDeleteModal
M.renderHome = renderHome

