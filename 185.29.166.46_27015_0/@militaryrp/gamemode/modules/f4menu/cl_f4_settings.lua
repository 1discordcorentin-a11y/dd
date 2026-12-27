-- oink.industries
-- lua source: @militaryrp/gamemode/modules/f4menu/cl_f4_settings.lua
local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local R = UI.Renderer
local C = UI.Theme.colors
local F4 = ParadoxMRP.F4
local S = F4._cl
local stopCapture = S.stopCapture


local swatch = MRPUI.Swatch
local tableHeader = MRPUI.ThemeSwatch("input", 241, -5, -7, -9)
local rowEven, rowOdd = MRPUI.ThemeSwatch("controlBot", 236, 0, 0, 1), MRPUI.ThemeSwatch("surfaceBot", 245, 0, 1, 2)
local raised, hover = MRPUI.ThemeSwatch("raised"), MRPUI.ThemeSwatch("hover")
local accents = {
blue = {text = Color(121, 193, 255), keyBase = Color(52, 104, 144)},
green = {text = Color(179, 215, 124), keyBase = Color(118, 148, 82)},
}
local categories = {
{id = "keys", name = "Touches", title = "RACCOURCIS CLAVIER"},
{id = "appearance", name = "Apparence", title = "APPARENCE"},
{id = "graphics", name = "Graphismes", title = "GRAPHISMES"},
{id = "commands", name = "Commandes & chat", title = "COMMANDES ET CHAT"},
}

function S.buildSettingsView(body, u)
local Binds = ParadoxMRP.Binds
local Settings = ParadoxMRP.ClientSettings
local bw, bh = body:GetSize()
local leftW, gap = u(420), u(64)
local cw, ch = bw - leftW - gap, bh
local contentPanel = vgui.Create("EditablePanel", body)
contentPanel:SetPos(leftW + gap, 0)
contentPanel:SetSize(cw, ch)
local accent = accents[ParadoxMRP.Palettes.GetActiveID()]
local activeText = accent and accent.text or C.gold
local activeBase = accent and accent.keyBase or C.line
local tint = C.selected
local selectedStart = swatch(tint.r, tint.g, tint.b)

local selectedEnd = swatch(Lerp(0.44, tint.r, C.canvas.r), Lerp(0.44, tint.g, C.canvas.g), Lerp(0.44, tint.b, C.canvas.b))
S.label(body, "RÉGLAGES", "headline", 0, u(35), leftW, u(68))


local function paintAction(button, w, h)
derma.SkinHook("Paint", "Button", button, w, h)
local primary = button.paradoxVariant == "primary"
local ink = button:GetTextColor() or button:GetTextStyleColor() or C.text
local x, align = primary and u(16) or w / 2, primary and TEXT_ALIGN_LEFT or TEXT_ALIGN_CENTER
local role = ink.r < 64 and ink.g < 64 and ink.b < 64 and "actionInk" or "action"
MRPUI.DrawText(button:GetText(), role, x, h / 2, ink, align, TEXT_ALIGN_CENTER)
return true
end

local function paintOption(w, h, even, label, description, selected)
if selected then
R.Gradient(0, 0, w, h, 0, selectedStart, selectedEnd, false)
else
R.Rect(0, 0, w, h, 0, even and rowEven or rowOdd)
end
MRPUI.DrawText(label, "action", u(24), u(29), selected and activeText or C.text, 0, 1)
MRPUI.DrawText(description, "body", u(24), u(58), C.muted, 0, 1)
end

local function addToggle(index, top, label, description, checked, onChange)
local row = vgui.Create("DPanel", contentPanel)
row:SetPos(0, u(top + (index - 1) * 88))
row:SetSize(cw, u(84))
row.Paint = function(_, w, h)
paintOption(w, h, index % 2 == 0, label, description)
end
local cb = UI.Create("DCheckBox", row)
cb:SetPos(cw - u(48), u(30))
cb:SetSize(u(24), u(24))
cb:SetValue(checked == true)
cb.OnChange = function(_, value) onChange(value == true) end
end

local function renderSettingsContent()
contentPanel:Clear()
for _, cat in ipairs(categories) do
if cat.id == S.activeSettingsCat then
S.label(contentPanel, cat.title, "heading", 0, u(35), cw, u(68))
end
end
if S.activeSettingsCat == "keys" then
local conflict = S.bindConflictInfo
local highlighted = S.capturingActionID or (conflict and conflict.actionID) or "f4"
if conflict then
local warn = vgui.Create("DPanel", contentPanel)
warn:SetPos(0, u(104))
warn:SetSize(cw, u(64))
warn.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, tableHeader)
UI.Icon("warning", u(24), h / 2 - u(12), u(24), C.warning)
MRPUI.DrawText(conflict.message, "body", u(60), h / 2, C.warning, 0, 1)
end
if conflict.canSwap then
local swapBtn = MRPUI.LayoutButton(warn)
swapBtn.paradoxVariant = "primary"
swapBtn:SetPos(cw - u(206), u(8))
swapBtn:SetSize(u(182), u(48))
swapBtn:SetContentAlignment(4)
swapBtn:SetTextInset(u(16), 0)
swapBtn:SetText("ÉCHANGER")
swapBtn.Paint = paintAction
swapBtn.DoClick = function()
stopCapture()
Binds.SetKey(conflict.actionID, conflict.keyCode, true)
renderSettingsContent()
end
end
end

local startY = conflict and u(176) or u(104)
local header = vgui.Create("DPanel", contentPanel)
header:SetPos(0, startY)
header:SetSize(cw, u(40))
local actionTitle = MRPUI.MetaCaption("ACTION")
local keyTitle, keyTitleWidth = MRPUI.MetaCaption("TOUCHE")
local editTitle, editWidth = MRPUI.MetaCaption("MODIFIER")
header.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, tableHeader)
actionTitle(u(24), h / 2, C.muted)
keyTitle(w - u(290) - keyTitleWidth / 2, h / 2, C.muted)
editTitle(w - u(106) - editWidth / 2, h / 2, C.muted)
end
local scroll = S.scroll(contentPanel, 0, startY + u(40), cw, ch - startY - u(72))
local canvas = scroll:GetCanvas()
local visibleActions = {}

for _, action in ipairs(Binds.Actions) do
if Binds.IsActionEnabled(action.id) then
visibleActions[#visibleActions + 1] = action
end
end

for i, action in ipairs(visibleActions) do
local isCap = S.capturingActionID == action.id
local selected = highlighted == action.id
local key = isCap and "TOUCHE…" or S.upper(Binds.GetKeyLabel(action.id))
local font = MRPUI.Font("data")
local name = MRPUI.FitText(key, font, u(142))

local count = utf8.len(name) or 0
local padding = count > 3 and 48 or 42
local width = u(math.floor((count * 10.8 + padding) / 2 + 0.5) * 2)
local keyWidth = math.Clamp(math.max(width, MRPUI.TextWidth(name, "data") + u(28)), u(52), u(184))
local row = vgui.Create("DPanel", canvas)
local top = (i - 1) * 88
row:Dock(TOP)
row:DockMargin(0, 0, 0, i < #visibleActions and u(top + 88) - u(top + 84) or 0)
row:SetTall(u(top + 84) - u(top))
if name ~= key then row:SetTooltip(key) end
row.Paint = function(_, w, h)
paintOption(w, h, i % 2 == 0, action.label, action.desc, selected)
local center = w - u(310)
local keyX = math.floor(center - keyWidth / 2 + 0.5)
R.Rect(keyX, u(20), keyWidth, u(44), u(4), selected and activeBase or C.line)
R.Rect(keyX, u(20), keyWidth, u(41), u(4), selected and C.selected or C.raised)
R.Outline(keyX, u(20), keyWidth, u(41), u(4), selected and C.gold or C.line, 1)
MRPUI.DrawText(name, "data", center, h / 2 - u(2), selected and C.focus or C.text, 1, 1)
end

local modBtn = MRPUI.LayoutButton(row)
modBtn:Dock(RIGHT)
modBtn:DockMargin(0, u(18), u(24), u(18))
modBtn:SetWide(u(182))
modBtn.Paint = paintAction
modBtn:SetText(isCap and "ANNULER" or "MODIFIER")
modBtn.paradoxVariant = selected and "primary" or "ghost"
if selected then
modBtn:SetContentAlignment(4)
modBtn:SetTextInset(u(16), 0)
end
modBtn.DoClick = function()
if isCap then
stopCapture()
else
S.bindConflictInfo = nil
S.capturingActionID = action.id
Binds.SetCapturing(true)
end
renderSettingsContent()
if IsValid(S.overlay) then
S.overlay:RequestFocus()
end
end
end

elseif S.activeSettingsCat == "appearance" then
local app = Settings.State.appearance
addToggle(1, 104, "Atténuer le flou de l’interface", "Réduit l’effet de verre derrière les menus.", app.reduceBlur, function(value)
Settings.SetAppearanceOption("reduceBlur", value)
end)
addToggle(2, 104, "Réduire les animations", "Limite les mouvements des menus.", app.reducedMotion, function(value)
Settings.SetAppearanceOption("reducedMotion", value)
end)

elseif S.activeSettingsCat == "graphics" then
local g = Settings.State.graphics
local presets = {
{id = "performance", label = "PERFORMANCE"},
{id = "balanced", label = "ÉQUILIBRÉ"},
}
S.label(contentPanel, "Préréglage", "action", u(24), u(104), u(240), u(56))
for i, preset in ipairs(presets) do
local button = MRPUI.LayoutButton(contentPanel)
button:SetPos(cw - u(452) + u((i - 1) * 220), u(108))
button:SetSize(u(208), u(48))
button:SetText(preset.label)
button.paradoxVariant = g.preset == preset.id and "primary" or "secondary"
button.Paint = paintAction
button.DoClick = function()
Settings.ApplyGraphicsPreset(preset.id)
renderSettingsContent()
end
end

local toggles = {
{ field = "shadows", title = "Ombres", desc = "Afficher les ombres dans le monde." },
{ field = "particles", title = "Effets de particules", desc = "Effets visuels d'ambiance et de jeu." },
{ field = "postprocess", title = "Effets de post-traitement", desc = "Rendu du bloom et des effets plein écran." },
{ field = "decals", title = "Marques et impacts", desc = "Affichage des marques temporaires sur les surfaces." },
}

for idx, item in ipairs(toggles) do
addToggle(idx, 172, item.title, item.desc, g[item.field], function(value)
Settings.SetGraphicToggle(item.field, value)
renderSettingsContent()
end)
end
elseif S.activeSettingsCat == "commands" then
local scroll = S.scroll(contentPanel, 0, u(104), cw, ch - u(136))
local canvas = scroll:GetCanvas()
local moduleCmds = {
{ cmd = "/mrbs", name = "MRBS", desc = "Médailles, grades et brevets" },
{ cmd = "/promote · /demote", name = "Promotion ou rétrogradation", desc = "Soldat actuellement regardé" },
{ cmd = "/niveau · /xp", name = "Progression & Missions", desc = "Niveaux, XP, objectifs quotidiens et hebdomadaires" },
{ cmd = "/logistique", name = "Logistique & Trésorerie", desc = "Trésorerie régimentaire, prêts et budgets" },
{ cmd = "/tenue", name = "Vestiaire", desc = "Uniformes et bodygroups" },
{ cmd = "/pb", name = "Points Boutique", desc = "Solde et historique" },
{ cmd = "/warns", name = "Avertissements", desc = "Consulter ses propres avertissements" },
{ cmd = "/minimap", name = "Carte tactique", desc = "Ouvrir ou basculer la carte" },
}

local det = ParadoxMRP.Detention

if not det or not det.Config or det.Config.surrenderEnabled then
moduleCmds[#moduleCmds + 1] = { cmd = "/surrender", name = "Reddition", desc = "Lever les mains" }
end

local chatCmds = {
{ cmd = "/me", name = "Action RP", desc = "Décrire une action du personnage" },
{ cmd = "/do", name = "Situation RP", desc = "Décrire une situation ou un détail" },
{ cmd = "/w", name = "Chuchoter", desc = "Portée courte" },
{ cmd = "/y", name = "Crier", desc = "Portée longue" },
{ cmd = "/radio · /r", name = "Radio", desc = "Canal de faction" },
{ cmd = "/advert", name = "Annonce RP", desc = "Diffusion globale" },
{ cmd = "/pm", name = "Message privé", desc = "Destinataire individuel" },
{ cmd = "/looc", name = "HRP local", desc = "À proximité" },
{ cmd = "/ooc · //", name = "HRP global", desc = "Canal hors rôle du serveur" },
}

local function section(title, commands)
local label = S.label(canvas, title, "action", 0, 0, cw, u(60))
label:Dock(TOP)
for index, item in ipairs(commands) do
local row = vgui.Create("DPanel", canvas)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(4))
row:SetTall(u(64))
row.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, index % 2 == 0 and rowEven or rowOdd)
MRPUI.DrawText(item.cmd, "meta", u(24), h / 2, activeText, 0, 1)
MRPUI.DrawText(item.name, "action", w * 0.22, h / 2, C.text, 0, 1)
MRPUI.DrawText(item.desc, "body", w * 0.51, h / 2, C.muted, 0, 1)
end
end
end
section("Modules", moduleCmds)
section("Canaux du chat", chatCmds)
end
end

for i, cat in ipairs(categories) do
local btn = MRPUI.LayoutButton(body)
btn:SetPos(0, u(120 + (i - 1) * 72))
btn:SetSize(leftW, u(64))
btn:SetText("")
btn.Paint = function(self, w, h)
local active = cat.id == S.activeSettingsCat
local hot = self:IsHovered() or self:HasFocus()
R.Rect(0, 0, w, h, 0, active and selectedStart or hot and hover or raised)
MRPUI.DrawText(cat.name, "body", u(16), h / 2, active and activeText or C.text, 0, 1)
if active then UI.Icon("check", w - u(40), h / 2 - u(12), u(24), C.text) end
end
btn.DoClick = function()
stopCapture()
S.activeSettingsCat = cat.id
renderSettingsContent()
end
end
local reset = MRPUI.LayoutButton(body)
reset.paradoxVariant = "secondary"
reset:SetPos(0, bh - u(88))
reset:SetSize(leftW, u(56))
reset.Paint = paintAction
reset:SetText("RÉINITIALISER")
reset.DoClick = function()
stopCapture()
renderSettingsContent()
S.openConfirmModal(u, "Réinitialiser les réglages ?", {
"Les touches, l’apparence et les graphismes retrouveront",
"leurs valeurs par défaut.",
}, "Réinitialiser", "danger", function()
Settings.ResetAll()
renderSettingsContent()
end)
end
renderSettingsContent()

hook.Add("ParadoxMRP:CaptureBindKey", body, function(_, keyCode)
if not S.capturingActionID then return end
if keyCode == KEY_ESCAPE then
stopCapture()
renderSettingsContent()
return
end
local actionID = S.capturingActionID
local ok, err, conflict = Binds.SetKey(actionID, keyCode, false)
if ok then
stopCapture()
else
S.bindConflictInfo = {
actionID = actionID,
keyCode = keyCode,
message = err or "Touche indisponible.",
canSwap = conflict ~= nil,
}
S.capturingActionID = nil
Binds.SetCapturing(false)
end
renderSettingsContent()
end)
end

