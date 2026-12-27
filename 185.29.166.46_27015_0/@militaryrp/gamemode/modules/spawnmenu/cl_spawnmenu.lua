-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spawnmenu/cl_spawnmenu.lua
local UI = Paradox.UI
local R, C = UI.Renderer, UI.Theme.colors

local QUOTA_REFRESH_INTERVAL = 0.25
local sboxMaxProps = GetConVar("sbox_maxprops")
local quotaText = ""
local quotaAtLimit = false
local quotaWidth = 0
local quotaNextRefresh = 0

local categories = {
["#spawnmenu.content_tab"] = { "Props", "box" },
["#spawnmenu.category.weapons"] = { "Armes", "gun" },
["#spawnmenu.category.entities"] = { "Entités", "model" },
["#spawnmenu.category.npcs"] = { "PNJ", "user" },
["#spawnmenu.category.vehicles"] = { "Véhicules", "car" },
["#spawnmenu.category.postprocess"] = { "Post-traitement", "sliders" },
["#spawnmenu.category.dupes"] = { "Dupes", "copy" },
["#spawnmenu.category.saves"] = { "Sauvegardes", "save" },
}
local tools = {
["#spawnmenu.tools_tab"] = { "Outils" },
["#spawnmenu.utilities_tab"] = { "Utilitaires" },
}

local function getFont(role, fallback)
if UI.Theme and UI.Theme.fonts and UI.Theme.fonts[role] then
return UI.GetFont(role)
end

return UI.GetFont(fallback)
end

local function refreshQuota(force, menu)
local now = CurTime()

if not force and now < quotaNextRefresh then return end

quotaNextRefresh = now + QUOTA_REFRESH_INTERVAL

if not sboxMaxProps then sboxMaxProps = GetConVar("sbox_maxprops") end

local limit = sboxMaxProps and sboxMaxProps:GetInt() or 0
local ply = LocalPlayer()
local nextText = ""
local nextAtLimit = false

if limit > 0 and IsValid(ply) and isfunction(ply.GetCount) then
local count = ply:GetCount("props") or 0
nextAtLimit = count >= limit
nextText = nextAtLimit
and (count .. " / " .. limit .. " · Limite atteinte")
or (count .. " / " .. limit)
end

if nextText == quotaText and nextAtLimit == quotaAtLimit and not force then return end

local prevWidth = quotaWidth
quotaText = nextText
quotaAtLimit = nextAtLimit

if quotaText ~= "" then
surface.SetFont(getFont("meta", "meta12"))
quotaWidth = math.ceil(surface.GetTextSize(quotaText))
else
quotaWidth = 0
end

if IsValid(menu) and IsValid(menu.CreateMenu) and quotaWidth ~= prevWidth then
menu.CreateMenu:InvalidateLayout()
end
end

local function styleTab(tab, descriptor, compact, creation)
if descriptor then tab:SetText(descriptor[1]) end

tab:SetSkin(UI.GetSkinName())
tab:SetFont(getFont("section", "label14"))

local iconName = descriptor and descriptor[2] or nil

tab.ApplySchemeSettings = function(self)
local small = compact()
local pad = UI.Scale(small and 10 or 14)
local icon = UI.Scale(small and 16 or 18)
local gap = UI.Scale(8)
local hasIcon = iconName ~= nil or (not descriptor and IsValid(self.Image))
local tabFont = getFont("section", "label14")

if self:GetFont() ~= tabFont then
self:SetFontInternal(tabFont)
end
surface.SetFont(tabFont)

local textWidth = surface.GetTextSize(self:GetText())
local minW = UI.Scale(iconName and 72 or 84)
local totalW = math.ceil(textWidth) + pad * 2 + (hasIcon and icon + gap or 0)
self:SetSize(math.max(minW, totalW), UI.Scale(small and 34 or 40))
self:SetTextInset(hasIcon and (pad + icon + gap) or 0, 0)
self:SetContentAlignment(hasIcon and 4 or 5)

if IsValid(self.Image) then
self.Image:SetVisible(not descriptor)
self.Image:SetPos(pad, math.floor((self:GetTall() - icon) * 0.5))
self.Image:SetSize(icon, icon)
end
end

tab.PerformLayout = tab.ApplySchemeSettings
tab.Paint = function(self, w, h)
local active = self:IsActive()
local hov = self:IsHovered()
local restBg = creation and C.raised or C.input
local bg = active and C.selected or (hov and C.hover or restBg)
local border = active and C.gold or (hov and C.line or C.border)

R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, border, 1)

local fg = active and C.white or (hov and C.text or C.muted)
self:SetTextStyleColor(fg)
self:UpdateFGColor()

if iconName then
local small = compact()
local icon = UI.Scale(small and 16 or 18)
UI.Icon(iconName, UI.Scale(small and 10 or 14), math.floor((h - icon) * 0.5), icon, fg)
end
end

tab:InvalidateLayout(true)
end

local function styleSheet(sheet, menu, creation)
sheet:SetSkin(UI.GetSkinName())
sheet:SetFadeTime(0)
sheet.Paint = function() end
sheet.tabScroller:Dock(NODOCK)

local function compact()
return creation and menu.paradoxCompact
end

for _, item in ipairs(sheet.Items) do
styleTab(item.Tab, creation and categories[item.Name] or tools[item.Name], compact, creation)
end

sheet.PerformLayout = function(self, w, h)
local isCompact = creation and menu.paradoxCompact
local pad = UI.Scale(creation and 0 or 16)
local gap = UI.Scale(isCompact and 4 or 8)
local barH = UI.Scale(isCompact and 34 or 40)
local quotaSpace = quotaWidth > 0 and (quotaWidth + UI.Scale(28)) or 0
local rightReserve = creation and (UI.Scale(52) + quotaSpace) or 0
local scrollerW = math.max(w - pad * 2 - rightReserve, UI.Scale(120))
local panelTop = creation and (UI.Scale(32) + barH) or UI.Scale(68)
local panelBottomPad = creation and 0 or UI.Scale(16)

self.tabScroller:SetOverlap(-gap)
self.tabScroller:SetPos(pad, UI.Scale(16))
self.tabScroller:SetSize(scrollerW, barH)

for _, item in ipairs(self.Items) do
item.Tab:InvalidateLayout(true)
item.Panel:Dock(NODOCK)
item.Panel:SetPos(creation and 0 or pad, panelTop)
item.Panel:SetSize(
creation and menu.paradoxCreationWidth or (w - pad * 2),
math.max(h - panelTop - panelBottomPad, 1)
)
item.Panel:SetVisible(item.Tab == self:GetActiveTab())
end
end
end

local function styleMenuBar(bar)
if not IsValid(bar) then return end

bar.paradoxFullWidthBar = true
bar:Dock(TOP)
bar:SetVisible(true)
UI.Style(bar)
bar:SetTall(UI.Scale(40))
bar:InvalidateLayout(true)
end

function UI.StyleContextMenu(menu)
if not IsValid(menu) then return end

if IsValid(menubar.Control) and menubar.IsParent(menu) then
styleMenuBar(menubar.Control)
end

local canvas = menu.Canvas

if not IsValid(canvas) then return end

if not menu.paradoxContextMenu then
menu.paradoxContextMenu = true
canvas.paradoxSurface = "none"
canvas.paradoxCanvasPadding = 12
canvas.paradoxClipRadius = 2
canvas.paradoxGlassOptions = { root = true, radius = UI.Scale(2), color = C.window }
UI.Style(canvas)

local basePaint = canvas.Paint
canvas.Paint = function(self, w, h)
local rad = UI.Scale(2)
self.paradoxGlassOptions.radius = rad
R.Glass(self, w, h, self.paradoxGlassOptions)
R.Outline(0, 0, w, h, rad, C.border, 1)

if basePaint then return basePaint(self, w, h) end
end

menu.PerformLayout = function(self)
local active = spawnmenu.ActiveControlPanel()

if not IsValid(active) or not IsValid(self.Canvas) then return end

active:InvalidateLayout(true)

local topOffset = IsValid(menubar.Control) and menubar.Control:IsVisible()
and menubar.Control:GetTall() or 0
local margin = UI.Scale(28)
local maxH = math.max(UI.Scale(200), ScrH() - topOffset - margin * 2)
local width = UI.Scale(348)
local tall = math.min(active:GetTall() + UI.Scale(32), maxH)

if self.Canvas:GetWide() ~= width then self.Canvas:SetWide(width) end
if self.Canvas:GetTall() ~= tall then self.Canvas:SetTall(tall) end

self.Canvas:SetPos(ScrW() - width - margin, ScrH() - margin - tall)
self.Canvas:InvalidateLayout(true)
end
end

local active = spawnmenu.ActiveControlPanel()

if IsValid(active) then
UI.Style(active)
active:InvalidateLayout(true)
end

menu:InvalidateLayout(true)
end

local function styleCreationTab(menu, item)
if not IsValid(menu) or not istable(item) then return end

local content = item.ContentPanel

if not IsValid(content) then return end

UI.StyleSpawnContent(content)

if IsValid(content.ContentNavBar) and IsValid(content.ContentNavBar.Search)
and IsValid(content.ContentNavBar.Search.Search) and IsValid(item.Tab) then
content.ContentNavBar.Search.Search:SetPlaceholderText("Rechercher " .. string.lower(item.Tab:GetText()))
end
end

function UI.StyleSpawnMenu(menu)
if not IsValid(menu) or menu.paradoxSpawnMenu then return end

menu.paradoxSpawnMenu = true

local window = vgui.Create("DPanel", menu)
window:SetSkin(UI.GetSkinName())
window.paradoxGlassOptions = { root = true, radius = UI.Scale(2), color = C.window }
window.Paint = function(self, w, h)
refreshQuota(false, menu)

local rad = UI.Scale(2)
self.paradoxGlassOptions.radius = rad
R.Glass(self, w, h, self.paradoxGlassOptions)
R.Outline(0, 0, w, h, rad, C.border, 1)

if quotaText ~= "" then
local pad = UI.Scale(20)
local barH = UI.Scale(menu.paradoxCompact and 34 or 40)
local qx = w - pad - UI.Scale(54)
local qy = UI.Scale(16) + math.floor(barH * 0.5)
draw.SimpleText(quotaText, getFont("meta", "meta12"), qx, qy,
quotaAtLimit and C.warning or C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end

menu.paradoxSurface = window
menu.HorizontalDivider:SetLeft(nil)
menu.HorizontalDivider:SetRight(nil)
menu.HorizontalDivider:SetVisible(false)
menu.CreateMenu:SetParent(window)
menu.CreateMenu:Dock(NODOCK)
menu.ToolMenu:SetParent(window)
menu.ToolMenu:Dock(NODOCK)

styleSheet(menu.CreateMenu, menu, true)
styleSheet(menu.ToolMenu, menu, false)

menu.ToolMenu.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, C.surface)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

local toggle = menu.ToolToggle
toggle:SetParent(window)
toggle:SetText("")
toggle:SetImageVisible(false)
toggle.Paint = function(self, w, h)
local visible = menu.ToolMenu:IsVisible()
local hov = self:IsHovered()
local bg = visible and C.selected or (hov and C.hover or C.raised)
local border = visible and C.gold or (hov and C.line or C.border)

R.Rect(0, 0, w, h, 0, bg)
R.Outline(0, 0, w, h, 0, border, 1)

local iconSize = UI.Scale(20)
local fg = visible and C.white or (hov and C.text or C.muted)
UI.Icon("wrench", math.floor((w - iconSize) * 0.5), math.floor((h - iconSize) * 0.5), iconSize, fg)
end
toggle.DoClick = function()
menu.ToolMenu:SetVisible(not menu.ToolMenu:IsVisible())
menu:InvalidateLayout(true)
end

menu.OnSizeChanged = function(self) self:InvalidateLayout() end
menu.PerformLayout = function(self, w, h)
local width = math.min(w - UI.Scale(36), UI.Scale(1860))
local height = math.min(h - UI.Scale(60), UI.Scale(1008))
width, height = math.max(width, 320), math.max(height, 240)
self.paradoxCompact = width < UI.Scale(1500)

local pad = UI.Scale(20)
local gap = UI.Scale(self.paradoxCompact and 16 or 20)
local barH = UI.Scale(self.paradoxCompact and 34 or 40)
local contentTop = UI.Scale(32) + barH
local right = math.min(UI.Scale(self.paradoxCompact and 416 or 512), math.floor((width - pad * 2) * 0.44))

window:SetPos(math.floor((w - width) * 0.5), math.floor((h - height) * 0.5))
window:SetSize(width, height)

self.paradoxCreationWidth = width - pad * 2 - (self.ToolMenu:IsVisible() and right + gap or 0)
self.CreateMenu:SetPos(pad, 0)
self.CreateMenu:SetSize(width - pad * 2, height - pad)
self.ToolMenu:SetPos(width - pad - right, contentTop)
self.ToolMenu:SetSize(right, math.max(height - contentTop - pad, 1))
self.CreateMenu:InvalidateLayout(true)
self.ToolMenu:InvalidateLayout(true)

toggle:SetPos(width - pad - UI.Scale(40), UI.Scale(16))
toggle:SetSize(UI.Scale(40), barH)
end

for _, panel in pairs(menu.ToolMenu.ToolPanels) do
UI.StyleSpawnToolPanel(panel)
end

timer.Simple(0, function()
if not IsValid(menu) then return end

for _, item in pairs(menu.CreateMenu.CreationTabs) do
styleCreationTab(menu, item)
end

refreshQuota(true, menu)
menu:InvalidateLayout(true)
end)

refreshQuota(true, menu)
menu:InvalidateLayout(true)
end

hook.Add("Paradox.SpawnMenuTabPopulated", "ParadoxMRP.SpawnMenu.LazyTab", function(createMenu, item)
if not IsValid(g_SpawnMenu) or not g_SpawnMenu.paradoxSpawnMenu then return end
if g_SpawnMenu.CreateMenu ~= createMenu then return end

styleCreationTab(g_SpawnMenu, item)
g_SpawnMenu:InvalidateLayout(true)
end)

hook.Add("SpawnMenuCreated", "ParadoxMRP.SpawnMenu", UI.StyleSpawnMenu)
hook.Add("SpawnMenuOpened", "ParadoxMRP.SpawnMenu", function()
UI.StyleSpawnMenu(g_SpawnMenu)
refreshQuota(true, g_SpawnMenu)

if IsValid(menubar.Control) and menubar.IsParent(g_SpawnMenu) then
menubar.Control:Dock(NODOCK)
menubar.Control:SetVisible(false)
end
end)
hook.Add("ContextMenuCreated", "ParadoxMRP.ContextMenu", UI.StyleContextMenu)
hook.Add("ContextMenuOpened", "ParadoxMRP.ContextMenu", function()
UI.StyleContextMenu(g_ContextMenu)
end)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP.SpawnMenu", function()
refreshQuota(true, g_SpawnMenu)

if IsValid(g_SpawnMenu) then g_SpawnMenu:InvalidateLayout(true) end
if IsValid(g_ContextMenu) then UI.StyleContextMenu(g_ContextMenu) end
end)

local function refreshSpawnTheme()
if IsValid(g_SpawnMenu) then g_SpawnMenu:InvalidateLayout(true) end
if IsValid(g_ContextMenu) then g_ContextMenu:InvalidateLayout(true) end
if IsValid(menubar.Control) then menubar.Control:InvalidateLayout(true) end
end

hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP.SpawnMenu", refreshSpawnTheme)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP.SpawnMenu.Theme", refreshSpawnTheme)

if IsValid(g_SpawnMenu) then UI.StyleSpawnMenu(g_SpawnMenu) end
if IsValid(g_ContextMenu) then UI.StyleContextMenu(g_ContextMenu) end

