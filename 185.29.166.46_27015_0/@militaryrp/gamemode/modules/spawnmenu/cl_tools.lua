-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spawnmenu/cl_tools.lua
local UI = Paradox.UI
local R, C = UI.Renderer, UI.Theme.colors

local function paintNothing() end

local function getFont(role, fallback)
if UI.Theme and UI.Theme.fonts and UI.Theme.fonts[role] then
return UI.GetFont(role)
end

return UI.GetFont(fallback)
end

local function styleCompound(control)
if control.paradoxSpawnCompound then return end
local class = control.ClassName
if class == "ControlPresets" then
control.PerformLayout = function(self, w)
local size, gap, rowH = UI.Scale(34), UI.Scale(8), UI.Scale(40)
self:SetTall(rowH)
self.DropDown:Dock(NODOCK)
self.DropDown:SetPos(0, 0)
self.DropDown:SetSize(math.max(w - (size + gap) * 2, 1), rowH)
local by = math.floor((rowH - size) * 0.5)
for index, button in ipairs({ self.AddButton, self.Button }) do
button:Dock(NODOCK)
button:SetPos(w - (size + gap) * (3 - index) + gap, by)
button:SetSize(size, size)
end
end
control.AddButton.paradoxIcon = "save"
control.Button.paradoxIcon = "settings"
control.AddButton:SetImageVisible(false)
control.Button:SetImageVisible(false)
control.AddButton:SetPaintBackground(true)
control.Button:SetPaintBackground(true)
local function ensurePresetLabel(self)
if not IsValid(self.DropDown) then return end
local txt = self.DropDown:GetText()
if not isstring(txt) or txt == "" or txt == "Presets" then
self.DropDown:SetValue("Défaut")
end
end
local reloadPresets = control.ReloadPresets
if isfunction(reloadPresets) then
control.ReloadPresets = function(self, ...)
local result = reloadPresets(self, ...)
ensurePresetLabel(self)
return result
end
end
ensurePresetLabel(control)
elseif class == "CtrlNumPad" then
control.PerformLayout = function(self, w)
local second = self:GetConVar2() ~= nil
local width = second and math.floor((w - UI.Scale(12)) / 2) or w
self:SetTall(UI.Scale(64))
self.NumPad2:SetVisible(second)
self.Label2:SetVisible(second)
for index = 1, second and 2 or 1 do
local x = (index - 1) * (width + UI.Scale(12))
self["Label" .. index]:SetPos(x, 0)
self["Label" .. index]:SetSize(width, UI.Scale(20))
self["NumPad" .. index]:SetPos(x, UI.Scale(24))
self["NumPad" .. index]:SetSize(width, UI.Scale(40))
end
end
else
return
end
control.paradoxSpawnCompound = true
control:InvalidateLayout()
end

local function controlHelp(control, text)
if control.paradoxSpawnHelpText ~= text then
if not control.paradoxSpawnHelpText then control.paradoxSpawnBaseTooltip = control:GetTooltip() end
control.paradoxSpawnHelpText = text
local previous = control.paradoxSpawnBaseTooltip and language.GetPhrase(control.paradoxSpawnBaseTooltip)
control:SetTooltip(previous and previous ~= "" and previous .. "\n\n" .. text or text)
end
for _, child in ipairs(control:GetChildren()) do controlHelp(child, text) end
end

local function titleTooltip(title, form)
local text = title:GetText()
if IsValid(form) and form.paradoxSpawnHelp and form.paradoxSpawnHelp ~= "" then
text = text .. "\n\n" .. form.paradoxSpawnHelp
end
title:SetTooltip(text)
end

local function styleForm(form, title)
if not IsValid(form) or form.paradoxSpawnForm then return end
form.paradoxSpawnForm = true
if not IsValid(form.Header) or not istable(form.Items) then UI.Style(form) return end
form.Paint = paintNothing
UI.Style(form)
form:SetExpanded(true)
form.Header:SetVisible(false)
local layout = form.PerformLayout
form.PerformLayout = function(self, ...)
self:SetHeaderHeight(0)
self:DockPadding(0, 0, 0, 0)
local intro, help, previous = {}, {}, nil
for _, row in ipairs(self.Items) do
local children = row:GetChildren()
local label = children[1]
if #children == 1 and label.ClassName == "DLabel" and label:GetAutoStretchVertical() then
local text = language.GetPhrase(label:GetText())
if previous and previous:IsMouseInputEnabled() then
help[previous] = help[previous] and help[previous] .. "\n\n" .. text or text
else
intro[#intro + 1] = text
end
row:SetVisible(false)
row:SetSizeY(false)
row:Dock(NODOCK)
row:SetPos(0, 0)
row:SetTall(0)
row:DockMargin(0, 0, 0, 0)
else
if #children == 1 then row:DockPadding(0, 0, 0, 0) end
row:DockMargin(0, 0, 0, UI.Scale(8))
for _, control in ipairs(children) do styleCompound(control) end
previous = children[#children]
end
end
self.paradoxSpawnHelp = table.concat(intro, "\n\n")
for control, text in pairs(help) do controlHelp(control, text) end
if title.paradoxSpawnForm == self then titleTooltip(title, self) end
return layout(self, ...)
end
form:InvalidateLayout(true)
end

local function updateTitle(panel, form)
local text = IsValid(form) and form.Name or (panel.IsToolTab and "Sélectionnez un outil" or "Sélectionnez une option")
if IsValid(form) and IsValid(form.Header) then text = form.Header:GetText() end
for _, category in ipairs(panel.List:GetCanvas():GetChildren()) do
for _, item in ipairs(category:GetChildren()) do
if item ~= category.Header and item.Name and item.Name == panel.ActiveCPName then
text = language.GetPhrase(category.Header:GetText()) .. " / " .. language.GetPhrase(item.Text or item:GetText())
break
end
end
end
panel.paradoxToolTitle:SetText(text)
titleTooltip(panel.paradoxToolTitle, form)
end

local function paintToolCategoryHeader(self, w, h)
local hot = self:IsHovered()

if hot then R.Rect(0, 0, w, h, 0, C.hover) end

self:SetTextStyleColor(hot and C.text or C.muted)
self:UpdateFGColor()
end

local function paintToolItem(self, w, h)
local enabled = self:IsEnabled()
local selected = enabled and (self.m_bSelected or (isfunction(self.IsSelected) and self:IsSelected()))
local hovered = enabled and self:IsHovered()

if selected then
R.Rect(0, 0, w, h, 0, C.selected)
R.Outline(0, 0, w, h, 0, C.gold, 1)
elseif hovered then
R.Rect(0, 0, w, h, 0, C.hover)
end

local fg = not enabled and C.disabled or (selected and C.white or (hovered and C.text or C.muted))
self:SetTextStyleColor(fg)
self:UpdateFGColor()
end

local function paintEntryFrame(self, w, h)
local focused = IsValid(self.Entry) and isfunction(self.Entry.HasFocus) and self.Entry:HasFocus()
local rad = UI.Scale(2)
R.Rect(0, 0, w, h, rad, C.input)
R.Outline(0, 0, w, h, rad, focused and C.gold or C.border, 1)
end

local function paintToolTitleDivider(_, w, h)
R.Rect(0, h - 1, w, 1, 0, C.border)
end

local function styleToolCategory(category)
if category.paradoxSpawnCategory then return end
category.paradoxSpawnCategory = true
category.paradoxSurface = "none"
category.paradoxClipRadius = 0
UI.Style(category)

if IsValid(category.Header) then
category.Header:SetFont(UI.GetFont("label14"))
category.Header.Paint = paintToolCategoryHeader
end

local layout = category.PerformLayout
category.PerformLayout = function(self, ...)
self:SetHeaderHeight(UI.Scale(32))

if IsValid(self.Header) then
self.Header:SetFont(UI.GetFont("label14"))
self.Header:SetTextInset(UI.Scale(8), 0)
end

self:DockMargin(0, 0, 0, 0)

for _, item in ipairs(self:GetChildren()) do
if item ~= self.Header and item.ClassName == "DButton" then
if not item.paradoxMrpToolBtn then
item.paradoxMrpToolBtn = true
item:SetFont(UI.GetFont("body14"))
item.Paint = paintToolItem
end

item.paradoxCategoryRadius = 0
item:SetTall(UI.Scale(30))
item:SetTextInset(UI.Scale(24), 0)
item:DockMargin(0, 0, 0, 0)

if item:IsEnabled() then item:SetTooltip(language.GetPhrase(item:GetText())) end
end
end

return layout(self, ...)
end
end

function UI.StyleSpawnToolPanel(panel)
if panel.paradoxSpawnTools then return panel end
panel.paradoxSpawnTools = true
panel:SetSkin(UI.GetSkinName())

local divider = panel.HorizontalDivider
local holder = divider:GetLeft()
panel.paradoxToolSidebar = holder
divider:Dock(NODOCK)
divider._iLeftWidthPct, divider._OldCookiePct = nil, nil
divider.m_DragBar:SetMouseInputEnabled(false)
divider.m_DragBar:SetVisible(false)

panel.List.paradoxSurface = "none"
panel.List.paradoxCanvasPadding = 0
panel.List.paradoxClipRadius = 0
UI.Style(holder)
holder:DockPadding(0, 0, 0, 0)
local listLayout = panel.List.PerformLayout
panel.List.PerformLayout = function(self, ...)
for _, category in ipairs(self:GetCanvas():GetChildren()) do styleToolCategory(category) end
return listLayout(self, ...)
end
local searchRow = panel.SearchBar:GetParent()
panel.SearchBar:Dock(NODOCK)
local entryFrame = UI.TextEntry(searchRow, panel.SearchBar)
entryFrame:Dock(NODOCK)
entryFrame.paradoxEntryPadding = 12
entryFrame.Paint = paintEntryFrame
panel.SearchBar:SetPlaceholderText("Filtrer")
local checkbox = panel.IsToolTab and panel.HideDeactivated or nil
if IsValid(checkbox) then
checkbox:SetParent(searchRow)
checkbox:Dock(NODOCK)
checkbox:SetTooltip("Masquer les outils désactivés")
end
searchRow.PerformLayout = function(_, w, h)
local gap = UI.Scale(8)
if IsValid(checkbox) then
local box = UI.Scale(20)
local slot = UI.Scale(24)
entryFrame:SetPos(0, 0)
entryFrame:SetSize(math.max(w - slot - gap, 1), h)
checkbox:SetSize(box, box)
checkbox:SetPos(w - math.floor((slot + box) * 0.5), math.floor((h - box) * 0.5))
else
entryFrame:SetPos(0, 0)
entryFrame:SetSize(w, h)
end
end

local details = vgui.Create("Panel", divider)
panel.paradoxToolDetails = details
divider:SetRight(details)
panel.Content:SetParent(details)
panel.Content:Dock(NODOCK)
panel.Content.Paint = paintNothing
panel.Content.paradoxClipRadius = 0
panel.Content.paradoxCanvasPadding = 0
UI.Style(panel.Content)
panel.Content:GetCanvas():DockPadding(0, 0, 0, 0)

local title = UI.Create("DLabel", details)
panel.paradoxToolTitle = title
title:SetFont(getFont("section", "title"))
title:SetTextColor(C.text)
title:SetContentAlignment(4)
title:SetMouseInputEnabled(true)
title.Paint = paintToolTitleDivider
panel.WarningLabel:SetParent(details)
panel.WarningLabel:Dock(NODOCK)
panel.WarningLabel:SetText("")
panel.WarningLabel.Paint = function(_, _, h)
local noToolgun = IsValid(LocalPlayer()) and not LocalPlayer():HasWeapon("gmod_tool")
draw.SimpleText(noToolgun and "Toolgun requis" or "Outil indisponible", UI.GetFont("caption"),
0, h / 2, C.warning, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
details.PerformLayout = function(_, w, h)
local warningHeight = panel.WarningLabel:IsVisible() and UI.Scale(28) or 0
title:SetPos(0, 0)
title:SetSize(w, UI.Scale(32))
panel.Content:SetPos(0, UI.Scale(42))
panel.Content:SetSize(w, math.max(h - UI.Scale(42) - warningHeight, 1))
panel.WarningLabel:SetPos(0, h - warningHeight)
panel.WarningLabel:SetSize(w, warningHeight)
end

local active = panel.SetActive
panel.SetActive = function(self, form)
local switched = title.paradoxSpawnForm ~= form
title.paradoxSpawnForm = form
styleForm(form, title)
active(self, form)
if switched then self.Content:GetVBar():SetScroll(0) end
updateTitle(self, form)
end
panel.PerformLayout = function(_, w, h)
searchRow:SetTall(UI.Scale(40))
searchRow:DockMargin(0, 0, 0, UI.Scale(12))
local compact = IsValid(g_SpawnMenu) and g_SpawnMenu.paradoxCompact
local nav = math.max(1, math.min(UI.Scale(compact and 136 or 184), math.floor(w * 0.44)))
divider:SetDividerWidth(UI.Scale(12))
divider:SetLeftMin(nav)
divider:SetRightMin(1)
divider:SetLeftWidth(nav)
divider:SetPos(0, 0)
divider:SetSize(w, h)
divider:InvalidateLayout(true)
end
local selected
for _, form in ipairs(panel.Content:GetCanvas():GetChildren()) do
styleForm(form, title)
if form:IsVisible() then selected = form end
end
title.paradoxSpawnForm = selected
updateTitle(panel, selected)
panel:InvalidateLayout()
return panel
end

