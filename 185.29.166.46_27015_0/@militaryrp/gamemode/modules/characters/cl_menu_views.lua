-- oink.industries
-- lua source: @militaryrp/gamemode/modules/characters/cl_menu_views.lua

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local M = ParadoxMRP.Characters._cl
local draft = M.draft
local font = M.font
local label = M.label
local cameraTip = "Vue visage · Glisser pour tourner, molette pour zoomer"
local fieldStart = MRPUI.ThemeSwatch("raised")
local fieldIdle = MRPUI.ThemeSwatch("input")
local arrowTop, arrowBottom = Color(50, 54, 57, 161), Color(20, 23, 25, 214)

local arrowEdge, arrowHover = Color(223, 228, 225, 16), Color(223, 228, 225, 44)
local colWarnBg = Color(231, 176, 110, 28)
local colWarnBorder = Color(231, 176, 110, 140)
local RENAME_DEBOUNCE = 0.6

function M.closeRenameModal()
if IsValid(M.renameModal) then
M.renameModal:Close()
end

M.renameModal = nil
M.renameErrorLbl = nil
M.renameSubmitBtn = nil
M.renameCancelBtn = nil
M.renameCharID = nil
M.renameSubmitting = false
end

local function makeModalField(parent, captionText, placeholder, tooltip, S)
local col = vgui.Create("EditablePanel", parent)
col:SetPaintBackgroundEnabled(false)

local lbl = UI.Create("DLabel", col)
lbl:Dock(TOP)
lbl:DockMargin(0, 0, 0, S(4))
lbl:SetTall(S(18))
lbl:SetFont(UI.GetFont("metaStrong12"))
lbl:SetTextColor(C.muted)
lbl:SetText(captionText)

local box = UI.TextEntry(col)
box:Dock(TOP)
box:SetTall(S(44))
local entry = box.Entry
entry.paradoxDirect = false
box.paradoxEntryPadding = math.max(4, math.floor(S(12) / UI.Options.scale))
entry:SetFont(font("text18"))
entry:SetPlaceholderText(placeholder)
entry:SetTooltip(tooltip)
entry:SetUpdateOnType(true)

return col, entry
end

function M.openRenameModal(charID, currentName, isVIPOverride)
M.closeRenameModal()

if M.closeUnlockModal then M.closeUnlockModal() end

if M.closeDeleteModal then M.closeDeleteModal() end

local S = UI.Scale
local isVIP = isVIPOverride ~= nil and (isVIPOverride == true) or (M.state.isVIP == true)
local inMenu = IsValid(M.overlay)
local winW = S(560)
local winH = S(isVIP and 588 or 504)
local win = UI.Window("Nom de personnage invalide", winW, winH, true)
win:SetZPos(120)
win:MoveToFront()
win:DoModal()

M.renameModal = win
M.renameCharID = charID
M.renameSubmitting = false

local submitLabel = inMenu and "Valider et déployer" or "Valider le renommage"
local lastSubmitAt = 0

win.OnClose = function()
if M.renameModal == win then
M.renameModal = nil
M.renameErrorLbl = nil
M.renameSubmitBtn = nil
M.renameCancelBtn = nil
M.renameCharID = nil
M.renameSubmitting = false
end
end

win.CloseButton:SetVisible(inMenu)
win.CloseButton:SetEnabled(inMenu)
win.CloseButton.DoClick = function()
if inMenu and not M.renameSubmitting then
win:Close()
end
end

win.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
if inMenu and not M.renameSubmitting then
self:Close()
end

gui.HideGameUI()
end
end

local body = win.Body
body:DockPadding(0, 0, 0, 0)

local footer = vgui.Create("EditablePanel", body)
footer:Dock(BOTTOM)
footer:SetTall(S(44))

local cancelBtn = UI.Create("DButton", footer)
cancelBtn:Dock(LEFT)
cancelBtn:SetWide(S(136))
cancelBtn:SetText("Annuler")
cancelBtn:SetVisible(inMenu)
cancelBtn:SetEnabled(inMenu)
cancelBtn.DoClick = function()
if inMenu and not M.renameSubmitting then
win:Close()
end
end

local submitBtn = UI.Create("DButton", footer)
submitBtn.paradoxVariant = "primary"
submitBtn:Dock(RIGHT)
submitBtn:SetWide(S(224))
submitBtn:SetText(submitLabel)
submitBtn:SetEnabled(false)

local div = vgui.Create("DPanel", body)
div:Dock(BOTTOM)
div:DockMargin(0, S(8), 0, S(12))
div:SetTall(1)
div.Paint = function(_, w, h)
surface.SetDrawColor(C.divider)
surface.DrawRect(0, 0, w, h)
end

local rawDisplay = isstring(currentName) and currentName ~= "" and currentName or "—"
local warnHeaderText = MRPUI.FitText("Nom actuel refusé : " .. rawDisplay, UI.GetFont("action"), winW - S(76))
local warnBox = vgui.Create("DPanel", body)
warnBox:Dock(TOP)
warnBox:DockMargin(0, 0, 0, S(12))
warnBox:SetTall(S(102))
warnBox:DockPadding(S(14), S(10), S(14), S(10))
warnBox.Paint = function(_, w, h)
R.Rect(0, 0, w, h, S(2), colWarnBg)
R.Outline(0, 0, w, h, S(2), colWarnBorder, 1)
end

local warnTitle = UI.Create("DLabel", warnBox)
warnTitle:Dock(TOP)
warnTitle:SetTall(S(22))
warnTitle:SetFont(font("action"))
warnTitle:SetTextColor(C.warning)
warnTitle:SetText(warnHeaderText)

local warnDesc = UI.Create("DLabel", warnBox)
warnDesc:Dock(FILL)
warnDesc:DockMargin(0, S(4), 0, 0)
warnDesc:SetFont(font("body"))
warnDesc:SetTextColor(C.text)
warnDesc:SetWrap(true)
warnDesc:SetContentAlignment(7)
warnDesc:SetText(
"Le règlement RP impose un Prénom et un Nom valides (2 à 32 lettres, accents français, "
.. "tiret - et apostrophe ', sans espaces, chiffres ni guillemets). "
.. "Les surnoms (« Surnom ») sont réservés aux joueurs VIP."
)

local nameTip = "2 à 32 caractères : lettres, accents français, - et ' (sans espaces, chiffres ni guillemets)"
local nameRow = vgui.Create("EditablePanel", body)
nameRow:Dock(TOP)
nameRow:DockMargin(0, 0, 0, S(10))
nameRow:SetTall(S(68))

local firstCol, firstEntry = makeModalField(nameRow, "PRÉNOM", "Ex: Jean-Luc", nameTip, S)
local lastCol, lastEntry = makeModalField(nameRow, "NOM", "Ex: Mercier", nameTip, S)

nameRow.PerformLayout = function(_, w, h)
local gap = S(12)
local halfW = math.floor((w - gap) * 0.5)
firstCol:SetPos(0, 0)
firstCol:SetSize(halfW, h)
lastCol:SetPos(halfW + gap, 0)
lastCol:SetSize(w - halfW - gap, h)
end

local nickEntry

if isVIP then
local nickTip = "Optionnel (VIP) : 2 à 20 caractères, lettres, accents et - uniquement (sans espaces)"
local nickCol, entry = makeModalField(
body,
"SURNOM (VIP · OPTIONNEL)",
"Ex: Bayonne (optionnel, VIP)",
nickTip,
S
)
nickCol:Dock(TOP)
nickCol:DockMargin(0, 0, 0, S(10))
nickCol:SetTall(S(68))
nickEntry = entry
end

local previewText = "Renseignez un prénom et un nom RP valides"
local previewValid = false
local previewFont = font("action")
local previewMetaFont = UI.GetFont("meta12")

local previewBox = vgui.Create("DPanel", body)
previewBox:Dock(TOP)
previewBox:DockMargin(0, 0, 0, S(10))
previewBox:SetTall(S(54))
previewBox.Paint = function(_, w, h)
R.Rect(0, 0, w, h, S(2), C.raised)
R.Outline(0, 0, w, h, S(2), C.border, 1)
draw.SimpleText("APERÇU EN JEU", previewMetaFont, S(14), S(16), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(
previewText,
previewFont,
S(14),
S(37),
previewValid and C.text or C.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

local errLbl = UI.Create("DLabel", body)
errLbl:Dock(TOP)
errLbl:DockMargin(0, 0, 0, S(4))
errLbl:SetTall(S(40))
errLbl:SetFont(font("body"))
errLbl:SetTextColor(C.danger)
errLbl:SetWrap(true)
errLbl:SetContentAlignment(7)
errLbl:SetVisible(false)

local function evaluateInputs(showEmptyErrors)
local rawFirst = IsValid(firstEntry) and firstEntry:GetValue() or ""
local rawLast = IsValid(lastEntry) and lastEntry:GetValue() or ""
local rawNick = isVIP and IsValid(nickEntry) and nickEntry:GetValue() or ""
local firstTrim = string.Trim(rawFirst)
local lastTrim = string.Trim(rawLast)
local nickTrim = string.Trim(rawNick)

local okFirst, cleanFirst = ParadoxMRP.IsValidNamePart(firstTrim)
local okLast, cleanLast = ParadoxMRP.IsValidLastName(lastTrim)
local okNick, cleanNick = true, ""

if nickTrim ~= "" then
okNick, cleanNick = ParadoxMRP.IsValidNickname(nickTrim)
end

local errMsg = ""

if firstTrim ~= "" and not okFirst then
errMsg = "Prénom invalide : " .. cleanFirst
elseif lastTrim ~= "" and not okLast then
errMsg = "Nom invalide : " .. cleanLast
elseif nickTrim ~= "" and not okNick then
errMsg = "Surnom invalide : " .. cleanNick
elseif showEmptyErrors then
if not okFirst then
errMsg = "Prénom invalide : " .. cleanFirst
elseif not okLast then
errMsg = "Nom invalide : " .. cleanLast
end
end

local valid = okFirst and okLast and okNick
previewValid = valid

if valid then
local full = ParadoxMRP.FormatCharacterDisplayName(cleanFirst .. " " .. cleanLast, cleanNick)
previewText = MRPUI.FitText("Aperçu : " .. full, previewFont, winW - S(80))
else
previewText = "Renseignez un prénom et un nom RP valides"
end

if IsValid(errLbl) then
errLbl:SetText(errMsg)
errLbl:SetVisible(errMsg ~= "")
end

if IsValid(submitBtn) and not M.renameSubmitting then
submitBtn:SetEnabled(valid)
end

return valid, cleanFirst, cleanLast, cleanNick
end

local function submitRename()
if M.renameSubmitting or (CurTime() - lastSubmitAt) < RENAME_DEBOUNCE then return end

local valid, cleanFirst, cleanLast, cleanNick = evaluateInputs(true)

if not valid then return end

lastSubmitAt = CurTime()
M.renameSubmitting = true

if IsValid(submitBtn) then
submitBtn:SetEnabled(false)
submitBtn:SetText("VALIDATION…")
end

if IsValid(cancelBtn) then
cancelBtn:SetEnabled(false)
end

if IsValid(M.overlay) then
M.overlay.PendingCharacter = charID
end

local hasNick = cleanNick ~= ""
net.Start("ParadoxMRP:RenameCharacter")
net.WriteUInt(charID, 32)
net.WriteString(cleanFirst)
net.WriteString(cleanLast)
net.WriteBool(hasNick)

if hasNick then
net.WriteString(cleanNick)
end

net.WriteBool(inMenu)
net.SendToServer()
end

submitBtn.DoClick = submitRename

local function bindEntry(entry)
entry.OnValueChange = function()
evaluateInputs(false)
end
entry.OnEnter = submitRename
entry.OnKeyCodeTyped = function(_, key)
if key == KEY_ESCAPE then
if inMenu and not M.renameSubmitting then
win:Close()
end

gui.HideGameUI()

return true
end
end
end

bindEntry(firstEntry)
bindEntry(lastEntry)

if IsValid(nickEntry) then
bindEntry(nickEntry)
end

M.renameErrorLbl = errLbl
M.renameSubmitBtn = submitBtn
M.renameCancelBtn = inMenu and cancelBtn or nil

evaluateInputs(false)
firstEntry:RequestFocus()
end

local function fixedValue(root, x, y, width, text, u, place)
local bg = place(vgui.Create("DPanel", root), x, y, width, 56)
local fitted = MRPUI.FitText(text, font("action"), u(width - 32))
if fitted ~= text then bg:SetTooltip(text) end
bg.Paint = function(_, w, h)
R.Gradient(0, 0, w, h, 0, C.raised, C.surface, false)
MRPUI.DrawText(fitted, "action", u(16), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
return bg
end

local function selection(root, x, y, width, height, u, place)
local combo = place(UI.Create("DComboBox", root), x, y, width, height)

return MRPUI.StyleSelection(combo, u)
end

function M.renderDossier(root, width, height, u, place)
local char = M.state.characters[M.activeSlot]
local faction = ParadoxMRP.GetFaction(char.faction)
local unit = ParadoxMRP.JobRegiments[char.regiment]
local corps = unit and ParadoxMRP.JobCorps[unit.corps]
local rank = faction and faction.ranks[char.rankID]
local x, top = width - 588, (height - 1080) * 0.5
local _, camera = M.addPreview(root, width, height, u, place, char.model, char.skin)
place(M.makeIconButton(root, "camera", camera, cameraTip), width * 0.5 - 24, height - 146, 48, 48)

local displayName = ParadoxMRP.FormatCharacterDisplayName(char.name, char.nickname)
local name = MRPUI.FitText(displayName, font("headline"), u(500))
local nameLbl = place(label(root, name, "headline"), x, top + 132, 500, 60)

if name ~= displayName then
nameLbl:SetMouseInputEnabled(true)
nameLbl:SetTooltip(displayName)
end

if char.forceRename then
local warnPill = place(vgui.Create("DPanel", root), x, top + 92, 500, 32)
warnPill:SetMouseInputEnabled(false)
warnPill.Paint = function(_, w, h)
R.Rect(0, 0, w, h, u(2), colWarnBg)
R.Outline(0, 0, w, h, u(2), colWarnBorder, 1)
UI.Icon("warning", u(10), math.floor((h - u(16)) * 0.5), u(16), C.warning)
MRPUI.DrawText(
"RENOMMAGE REQUIS  ·  Nom RP non conforme",
"metaStrong12",
u(34),
h * 0.5,
C.warning,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end
end

if faction then
local army = faction.country .. "   ·   " .. (corps and corps.name or faction.army)
place(label(root, army, "text18", C.muted), x, top + 204, 500, 34)
end

local function field(offset, y, w, title, value)
place(label(root, title, "action"), x + offset, top + y, w, 36)
fixedValue(root, x + offset, top + y + 42, w, value, u, place)
end
field(0, 258, 244, "ÂGE", char.age .. " ans")
field(256, 258, 244, "NIVEAU", tostring(char.level))
field(0, 370, 500, "GRADE", rank and (rank.short .. "   ·   " .. rank.name) or tostring(char.rankID))
field(0, 482, 500, "RÉGIMENT", unit and unit.name or (faction and faction.regiment or char.regiment))

place(label(root, "ANTÉCÉDENTS", "action"), x, top + 602, 500, 36)
local scroll = place(UI.Create("DScrollPanel", root), x, top + 648, 500, 96)
local hasBio = string.Trim(char.description or "") ~= ""
local bio = label(
scroll,
hasBio and char.description or "Aucun antécédent renseigné.",
"body",
hasBio and C.text or C.muted
)
bio:Dock(TOP)
bio:DockMargin(0, 0, u(16), 0)
bio:SetWrap(true)
bio:SetAutoStretchVertical(true)

local deployLabel = char.forceRename and "RENOMMER ET DÉPLOYER" or "DÉPLOYER CE PERSONNAGE"
local deploy = M.primary(root, deployLabel, function()
if not IsValid(M.overlay) then return end

if char.forceRename then
M.openRenameModal(char.id, char.name, M.state.isVIP)

return
end

M.overlay.PendingCharacter = char.id
net.Start("ParadoxMRP:SelectCharacter")
net.WriteUInt(char.id, 32)
net.SendToServer()
end, u)
place(deploy, x, top + 766, 500, 58)

local deleteBtn = M.makeButton(root, "SUPPRIMER CE PERSONNAGE", "danger", function()
M.openDeleteModal(char)
end)
place(deleteBtn, x, top + 834, 500, 44)
end

function M.setEditorError(message)
M.editorErrorText = message or ""
if IsValid(M.editorErrorLbl) then
M.editorErrorLbl:SetText(M.editorErrorText)
M.editorErrorLbl:SetVisible(M.editorErrorText ~= "")
end
end


local WORKSHOP_TENUES = { france = "3854095512", russie = "3854098868" }
M.workshopTried = M.workshopTried or {}

M.missingModelStatus = M.missingModelStatus or {}

local function missingModelText(factionID)
return M.missingModelStatus[factionID] or ("Tenues absentes de votre jeu (page Workshop "
.. tostring(WORKSHOP_TENUES[factionID] or "?") .. "). Vous pouvez créer votre personnage quand même.")
end



local function fetchMissingModels(faction)
local wsid = WORKSHOP_TENUES[faction.id]
if not wsid or M.workshopTried[wsid] or not steamworks or not isfunction(steamworks.DownloadUGC) then return end

M.workshopTried[wsid] = true
M.missingModelStatus[faction.id] = "Tenues absentes de votre jeu : téléchargement en cours (page Workshop "
.. wsid .. "). Vous pouvez déjà créer votre personnage."

steamworks.DownloadUGC(wsid, function(gmaPath)
if gmaPath then game.MountGMA(gmaPath) end



if M.editorErrorText == missingModelText(faction.id) then M.editorErrorText = "" end

local mounted = #M.availableFaces(faction.maleModels) > 0 or #M.availableFaces(faction.femaleModels) > 0
M.missingModelStatus[faction.id] = not mounted and ("Tenues non téléchargées. Créez votre personnage, puis "
.. "abonnez-vous à la page Workshop " .. wsid .. " et relancez le jeu.") or nil

if draft.faction ~= faction.id or M.editorSubmitting or M.currentPage ~= "editor"
or not IsValid(M.editorSubmitBtn) then
return
end

if not mounted then return M.setEditorError(missingModelText(faction.id)) end



local focusedKey, caret
for key, entry in pairs(M.editorEntries or {}) do
if IsValid(entry) and entry:HasFocus() then focusedKey, caret = key, entry:GetCaretPos() end
end

M.editorErrorText = ""
M.renderPage("editor")

local entry = focusedKey and M.editorEntries[focusedKey]
if IsValid(entry) then
entry:RequestFocus()
entry:SetCaretPos(caret)
end
end)
end

local submit
function submit(btn)
if M.editorSubmitting or not M.state.ready or M.getSlotKind(M.activeSlot) ~= "free" then return end

local isVIP = M.state.isVIP == true
local rawNick = isVIP and (draft.nickname or "") or ""
local profile, err = ParadoxMRP.ValidateCharacterProfile({
faction = draft.faction,
sex = draft.sex,
face = draft.face,
firstName = draft.first,
lastName = draft.last,
nickname = rawNick,
age = tonumber(draft.age),
description = draft.description,
}, isVIP)

if not profile then return M.setEditorError(err or "Formulaire invalide.") end


local hasNick = profile.nickname ~= ""
local bytes = #profile.faction + #profile.sex + #profile.firstName + #profile.lastName
+ #profile.description + (hasNick and (#profile.nickname + 1) or 0) + 5

if bytes * 8 + 14 > 8192 then
return M.setEditorError("Le profil est trop volumineux. Raccourcissez les antécédents.")
end

M.setEditorError()
M.editorSubmitting = true
btn:SetEnabled(false)
btn:SetText("CRÉATION…")
net.Start("ParadoxMRP:CreateCharacter")
net.WriteString(profile.faction)
net.WriteString(profile.sex)
net.WriteUInt(profile.face, 6)
net.WriteString(profile.firstName)
net.WriteString(profile.lastName)
net.WriteUInt(profile.age, 7)
net.WriteString(profile.description)
net.WriteBool(hasNick)

if hasNick then
net.WriteString(profile.nickname)
end

net.SendToServer()
end

local function addFactionChoice(root, faction, x, y, u, place)
local selected = draft.faction == faction.id
local caption = string.upper(faction.country)
local accent = ParadoxMRP.Palettes.GetFactionPreviewColors(faction.id)
local selectedFill = M.slotTint[ParadoxMRP.Palettes.GetDefaultForFaction(faction.id)] or accent.selected
local button = M.makeButton(root, "", nil, function()
if selected or M.editorSubmitting then return end
draft.faction, draft.face = faction.id, 1
M.setEditorError()
M.renderPage("editor")
end)
local width, inset = selected and 245 or 243, selected and 16 or 21
if faction.id == "russie" then x = x + 500 - width end
place(button, x, y, width, 78)
local initialBonus = ParadoxMRP.Balance and ParadoxMRP.Balance.GetFactionBonus(faction.id)
local tip = initialBonus and (faction.description .. "\n" .. initialBonus.hudSummary) or faction.description
button:SetTooltip(tip)
place(MRPUI.Flag(button, faction.id, u(48), u(32)), inset, 23, 48, 32)
button.Paint = function(self, w, h)
local hot = self:IsHovered() or self:HasFocus()
local fill = selected and selectedFill or (hot and fieldStart or fieldIdle)
local bonus = ParadoxMRP.Balance and ParadoxMRP.Balance.GetFactionBonus(faction.id)
R.Rect(0, 0, w, h, 0, UI.TransitionColor(self, "background", fill, 0.14))
R.Outline(0, 0, w, h, 0, selected and accent.gold or (hot and C.muted or C.line),
selected and math.max(1, u(2)) or 1)
if bonus then
MRPUI.DrawText(caption, "heading", u(inset + 64), h * 0.36,
selected and accent.goldBot or (hot and C.text or C.muted), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(bonus.menuLabel, UI.GetFont("meta12"), u(inset + 64), h * 0.72,
C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
else
MRPUI.DrawText(caption, "heading", u(inset + 64), h * 0.5,
selected and accent.goldBot or (hot and C.text or C.muted), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
if selected then UI.Icon("check", w - u(46), u(27), u(24), C.text) end
end
end

local function appearance(root, width, height, u, place, faces)
local current = 1
for i, face in ipairs(faces) do
if face.index == draft.face then current = i end
end
draft.face = faces[current] and faces[current].index or 1
local show, camera = M.addPreview(root, width, height, u, place, faces[current] and faces[current].path)
if #faces == 0 then return end

local x, y = width * 0.5 - 191, height - 146
local count = place(label(root, "", "data", C.gold), x + 226, y, 88, 48)
count:SetContentAlignment(5)
local function updateCount()
count:SetText(string.format("%02d / %02d", current, #faces))
end
updateCount()

local function step(delta)
if M.editorSubmitting then return end
current = (current - 1 + delta) % #faces + 1
draft.face = faces[current].index
show(faces[current].path)
updateCount()
end
local prev = M.makeIconButton(root, "chevron_left", function() step(-1) end, "Apparence précédente")
local nextFace = M.makeIconButton(root, "chevron_right", function() step(1) end, "Apparence suivante")
local paintButton = prev.Paint
local function paintArrow(self, w, h)
local state = UI.State(self)
if state ~= "default" and state ~= "hover" then return paintButton(self, w, h) end
local hot = state == "hover"
R.Gradient(0, 0, w, h, 0, hot and C.line or arrowTop, hot and C.hover or arrowBottom, true)
R.Outline(0, 0, w, h, 0, hot and arrowHover or arrowEdge, 1)
local size = u(24)
UI.Icon(self.paradoxIcon, (w - size) * 0.5, (h - size) * 0.5, size, C.text)
end
prev.Paint, nextFace.Paint = paintArrow, paintArrow
place(prev, x, y, 48, 48)
place(nextFace, x + 334, y, 48, 48)
prev:SetEnabled(#faces > 1)
nextFace:SetEnabled(#faces > 1)
local toggle = place(M.makeButton(root, "", "ghost", camera), x + 58, y, 164, 48)
toggle:SetTooltip(cameraTip)
toggle.Paint = function(self, _, h)
local color = (self:IsHovered() or self:HasFocus()) and C.gold or C.text
UI.Icon("rotate", u(10), u(12), u(24), color)
MRPUI.DrawText("APPARENCE", "action", u(54), h * 0.5, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

function M.renderEditor(root, width, height, u, place)
local x, top = width - 588, (height - 1080) * 0.5
local faction = ParadoxMRP.GetFaction(draft.faction)

if not faction then return end

draft.nickname = draft.nickname or ""

local isVIP = M.state.isVIP == true
local pools = { homme = M.availableFaces(faction.maleModels), femme = M.availableFaces(faction.femaleModels) }



local modelsMissing = #pools.homme == 0 and #pools.femme == 0
local choices = modelsMissing and { homme = faction.maleModels, femme = faction.femaleModels } or pools

if not choices[draft.sex] or #choices[draft.sex] == 0 then
draft.sex, draft.face = #choices.homme > 0 and "homme" or "femme", 1
end

local faces = pools[draft.sex]
appearance(root, width, height, u, place, faces)

local capH = isVIP and 30 or 36
local fieldH = isVIP and 52 or 56
local yHead = isVIP and 96 or 132
local yFacCap = isVIP and 158 or 204
local yFacCard = isVIP and 190 or 247
local yNameCap = isVIP and 278 or 340
local yNameBox = isVIP and 312 or 383
local yNickCap = 374
local yNickBox = 408
local ySexCap = isVIP and 470 or 452
local ySexBox = isVIP and 504 or 495
local yRegCap = isVIP and 566 or 566
local yRegBox = isVIP and 600 or 609
local yBioBox = isVIP and 664 or 675
local yBioCount = yBioBox + fieldH
local yRankLine = isVIP and 740 or 752
local ySubmit = isVIP and 796 or 805
local submitH = isVIP and 60 or 64
local yErr = isVIP and 864 or 878
local errH = isVIP and 66 or 76

local function caption(text, dx, y, w)
place(label(root, text, "action"), x + dx, top + y, w, capH)
end

place(label(root, "NOUVELLE RECRUE", "headline"), x, top + yHead, 500, isVIP and 56 or 60)
caption("FACTION", 0, yFacCap, 500)

for _, id in ipairs({ "france", "russie" }) do
local choice = ParadoxMRP.GetFaction(id)

if choice then addFactionChoice(root, choice, x, top + yFacCard, u, place) end
end

local function validateIdentityFields()
local firstTrim = string.Trim(draft.first or "")
local lastTrim = string.Trim(draft.last or "")
local nickTrim = isVIP and string.Trim(draft.nickname or "") or ""

if firstTrim ~= "" then
local okFirst, errFirst = ParadoxMRP.IsValidNamePart(firstTrim)

if not okFirst then return M.setEditorError("Prénom invalide : " .. errFirst) end
end

if lastTrim ~= "" then
local okLast, errLast = ParadoxMRP.IsValidLastName(lastTrim)

if not okLast then return M.setEditorError("Nom invalide : " .. errLast) end
end

if nickTrim ~= "" then
local okNick, errNick = ParadoxMRP.IsValidNickname(nickTrim)

if not okNick then return M.setEditorError("Surnom invalide : " .. errNick) end
end



M.setEditorError(modelsMissing and missingModelText(faction.id) or "")
end

M.editorEntries = {}

local function field(key, hint, dx, y, w, help, validateIdentity)
local box = place(UI.TextEntry(root), x + dx, top + y, w, fieldH)
local entry = box.Entry
M.editorEntries[key] = entry
entry.paradoxDirect = false
box.paradoxEntryPadding = math.max(4, math.floor(u(16) / UI.Options.scale))
entry:SetFont(font("text18"))
entry:SetPlaceholderText(hint)
entry:SetTooltip(help)
entry:SetUpdateOnType(true)

if key == "description" then entry:SetMultiline(true) end

entry:SetValue(draft[key] or "")
entry.OnValueChange = function(_, value)
draft[key] = value

if validateIdentity then validateIdentityFields() end
end

return box
end

caption("PRÉNOM", 0, yNameCap, 244)
caption("NOM", 256, yNameCap, 244)
local nameHelp = "2 à 32 caractères : lettres, accents français, - et ' (sans espaces, chiffres ni guillemets)"
field("first", "Prénom", 0, yNameBox, 244, nameHelp, true)
field("last", "Nom", 256, yNameBox, 244, nameHelp, true)

if isVIP then
local nickHelp = "Optionnel (VIP) : 2 à 20 caractères, lettres, accents et - uniquement (sans espaces)"
caption("SURNOM (VIP)", 0, yNickCap, 500)
field("nickname", "Ex: Bayonne (optionnel, VIP)", 0, yNickBox, 500, nickHelp, true)
end

caption("SEXE", 0, ySexCap, 244)
caption("ÂGE", 256, ySexCap, 244)

if #choices.homme == 0 and #choices.femme == 0 then
fixedValue(root, x, top + ySexBox, 244, "Indisponible", u, place)
else
local sex = selection(root, x, top + ySexBox, 244, fieldH, u, place)

if #choices.homme > 0 then sex:AddChoice("Homme", "homme", draft.sex == "homme") end

if #choices.femme > 0 then sex:AddChoice("Femme", "femme", draft.sex == "femme") end

if #choices.homme == 0 or #choices.femme == 0 then
sex:SetTooltip("Seuls les modèles disponibles pour cette faction sont proposés.")
end

sex.OnSelect = function(_, _, _, id)
if draft.sex == id or M.editorSubmitting then return end

draft.sex, draft.face = id, 1
M.setEditorError()
M.renderPage("editor")
end
end

field("age", "18 à 99", 256, ySexBox, 244, "De 18 à 99 ans").Entry:SetNumeric(true)

caption("RÉGIMENT", 0, yRegCap, 500)
local unit = ParadoxMRP.JobRegiments[faction.initialRegiment]

local fullName = unit and unit.name or faction.regiment
local regiment = faction.id == "russie" and unit and unit.short
or fullName:gsub("^(%d+e )Régiment ", "%1régiment ")
local assignment = selection(root, x, top + yRegBox, 500, fieldH, u, place)
assignment:AddChoice(regiment, faction.initialRegiment, true)
assignment:SetTooltip("Affectation de départ · " .. fullName)

local bio = field("description", "Antécédents  (facultatif)", 0, yBioBox, 500, "500 caractères maximum")
local nativeEntry = bio.Entry.Paint
bio.Entry.Paint = function(self, w, h)
if self:GetText() ~= "" or self:HasFocus() then return nativeEntry(self, w, h) end

MRPUI.DrawText(self:GetPlaceholderText(), "text18", self.paradoxTextInset + u(1), h * 0.5, C.text, 0, 1)

return true
end

local insetX = math.max(0, u(16) - bio.Entry.paradoxTextInset)
local insetY = math.max(0, u(15) - 1)
bio.PerformLayout = function(self, w, h)
self.Entry:SetPos(insetX, insetY)
self.Entry:SetSize(w - 2 * insetX, h - 2 * insetY)
end
local count = place(label(root, "", "meta12", C.muted), x + 364, top + yBioCount, 136, 24)
count:SetContentAlignment(6)
local function updateBio(_, text)
draft.description = text
local length = utf8.len(text) or #text
count:SetVisible(length > 0)
count:SetTextColor(length > 500 and C.danger or C.muted)
count:SetText(length .. " / 500")
end
bio.Entry.OnValueChange = updateBio
updateBio(nil, draft.description)

local rank, line = faction.ranks[1], nil

if rank then
line = place(vgui.Create("DPanel", root), x, top + yRankLine, 500, 42)
local face = font("body")
local text = MRPUI.FitText("Grade de départ   ·   " .. rank.name, face, u(464))
line.Paint = function(_, _, h)
UI.Icon("rank", 0, u(9), u(24), C.text)
MRPUI.DrawText(text, "body", u(36), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end


local expandedBioH = isVIP and 100 or 104
local gain, lose = bio.Entry.OnGetFocus, bio.Entry.OnLoseFocus
bio.Entry.OnGetFocus = function(self)
if gain then gain(self) end

bio:SetTall(u(expandedBioH))
count:SetY(u(top + yBioBox + expandedBioH))

if IsValid(line) then line:SetVisible(false) end
end
bio.Entry.OnLoseFocus = function(self)
if lose then lose(self) end

if not IsValid(bio) or not IsValid(count) then return end

bio:SetTall(u(fieldH))
count:SetY(u(top + yBioCount))

if IsValid(line) then line:SetVisible(true) end
end

local button = M.primary(root, M.editorSubmitting and "CRÉATION…" or "CRÉER LE PERSONNAGE", submit, u)
M.editorSubmitBtn = place(button, x, top + ySubmit, 500, submitH)
button:SetEnabled(not M.editorSubmitting and #choices[draft.sex] > 0 and M.getSlotKind(M.activeSlot) == "free")
M.editorErrorLbl = place(label(root, "", "body", C.danger), x, top + yErr, 500, errH)
M.editorErrorLbl:SetContentAlignment(7)
M.editorErrorLbl:SetWrap(true)
if modelsMissing then fetchMissingModels(faction) end
M.setEditorError(modelsMissing and M.editorErrorText == "" and missingModelText(faction.id) or M.editorErrorText)
end

