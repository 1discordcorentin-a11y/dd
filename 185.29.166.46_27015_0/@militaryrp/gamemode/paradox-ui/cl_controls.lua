-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_controls.lua
function Paradox.UI.InstallControls(UI, prefix)
local R = UI.Renderer
local styled = setmetatable({}, {__mode = "k"})

local textClasses = {
DButton = "button", DImageButton = "button", DBinder = "button", DComboBox = "body14",
DLabel = "body14", DLabelEditable = "body14", DLabelURL = "body14", DTextEntry = "body14",
DNumberWang = "body14", DTab = "label14", DMenuOption = "body14", DMenuOptionCVar = "body14",
DCategoryHeader = "label14", DTree_Node_Button = "body14", DListViewHeaderLabel = "body14",
DListViewLabel = "body14",
}
local heights = {
DButton = 48, DImageButton = 48, DBinder = 40, DComboBox = 48, DTextEntry = 48,
DNumberWang = 40, DCheckBoxLabel = 32, DTab = 40, DMenuOption = 40,
DProgress = 8, DNumSlider = 88, DSlider = 32, DExpandButton = 24, DHTMLControls = 40,
}

local htmlButtons = {
BackButton = "back", ForwardButton = "forward", RefreshButton = "refresh",
HomeButton = "home", StopButton = "close",
}

local function menuBarLayout(panel)
panel:SetTall(UI.Scale(40))
panel:DockPadding(UI.Scale(4), UI.Scale(4), UI.Scale(4), UI.Scale(4))
for _, button in ipairs(panel:GetChildren()) do
if button.ClassName == "DButton" then
button:SetTall(UI.Scale(32))
button:DockMargin(0, 0, UI.Scale(4), 0)
surface.SetFont(button:GetFont())
local width = surface.GetTextSize(button:GetText())
button:SetWide(math.ceil(width) + UI.Scale(24))
end
end
end

local function refresh(panel)
local class = panel.paradoxClass
local role = textClasses[class]
if role and panel.SetFont then
local font = panel.paradoxFontInitialized and panel:GetFont() or UI.GetFont(role)
panel:SetFont(font)
panel.paradoxFontInitialized = true
end
if panel.paradoxDirect and heights[class] then panel:SetTall(UI.Scale(heights[class])) end

if panel.paradoxBadge then
panel:SizeToContentsX(UI.Scale(20))
panel:SetTall(UI.Scale(28))
end
if class == "DImageButton" and panel.paradoxDirect then panel:SetSize(UI.Scale(48), UI.Scale(48)) end
if class == "DCheckBox" then
local size = UI.Scale(panel.paradoxDirect and 32 or 20)
panel:SetSize(size, size)
end
if class == "DCheckBoxLabel" then panel:SetTall(UI.Scale(32)) end
if class == "DNumSlider" then
panel:SetTall(UI.Scale(88))
panel.TextArea:Dock(NODOCK)
panel.Slider:Dock(NODOCK)
panel.Label:Dock(NODOCK)
panel.TextArea:SetPaintBackground(not panel.TextArea.paradoxInEntryFrame)
end
if class == "DSlider" then
panel.Knob:SetSize(UI.Scale(16), UI.Scale(16))
panel:SetTrapInside(true)
end
if class == "DHTMLControls" then
local size, gap = UI.Scale(32), UI.Scale(4)
panel:SetTall(UI.Scale(40))
for field in pairs(htmlButtons) do
local button = panel[field]
button:SetSize(size, size)
button:DockMargin(field == "StopButton" and gap or 0, gap, field == "StopButton" and 0 or gap, gap)
end
panel.AddressBar:DockMargin(0, gap, 0, gap)
end
if panel.paradoxPropertyRow then
panel.Label:DockMargin(UI.Scale(16), 0, 0, 0)
panel.Container:DockPadding(UI.Scale(16), 0, UI.Scale(16), 0)
end
if panel.paradoxPropertyCategory then
panel.Header:SetTall(UI.Scale(44))
panel.Label:DockMargin(UI.Scale(12), 0, 0, 0)
end
if class == "DTextEntry" or class == "DNumberWang" then
panel.paradoxTextInset = 3
panel:SetTextInset(panel.paradoxTextInset, 0)
end
if class == "DListView" then
panel:SetHeaderHeight(UI.Scale(panel.paradoxHeaderHeight or 44))
panel:SetDataHeight(UI.Scale(panel.paradoxDataHeight or 40))
panel:SetDirty(true)
end
if class == "DVScrollBar" or class == "DHScrollBar" then panel:SetHideButtons(true) end
if class == "DListViewLabel" then panel:SetTextInset(UI.Scale(16), 0) end
if class == "DTree" then panel:SetLineHeight(UI.Scale(36)); panel:SetIndentSize(UI.Scale(20)) end
if class == "DFrame" then panel:DockPadding(UI.Scale(16), UI.Scale(56), UI.Scale(16), UI.Scale(16)) end
if class == "DCollapsibleCategory" or class == "DForm" then
panel:SetHeaderHeight(UI.Scale(44))
panel:SetAnimTime(UI.Options.reducedMotion and 0 or 0.18)
panel:DockPadding(0, 0, 0, 0)
panel:DockMargin(0, 0, 0, UI.Scale(8))
if class == "DForm" then panel:SetPadding(UI.Scale(12)); panel:SetSpacing(UI.Scale(8)) end
end
if panel.paradoxCategoryOption then
panel:SetTall(UI.Scale(40))
panel:SetTextInset(UI.Scale(16), 0)
panel:SetContentAlignment(4)
panel:DockMargin(UI.Scale(12), 0, UI.Scale(12), UI.Scale(8))
end
if class == "DPropertySheet" or class == "DColorCombo" then
panel:SetFadeTime(UI.Options.reducedMotion and 0 or 0.1)
end
if panel.paradoxMenuBarButton then panel:SetTall(UI.Scale(32)) end
if class == "DMenuBar" then menuBarLayout(panel) end
if panel.paradoxWindow then
panel.Header:SetTall(UI.Scale(64))
panel.Title:SetFont(UI.GetFont("heading"))
panel.Body:DockMargin(UI.Scale(24), UI.Scale(24), UI.Scale(24), UI.Scale(24))
end
end

local function afterLayout(panel, callback)
local previous = panel.PerformLayout
panel.PerformLayout = function(self, ...)
if previous then previous(self, ...) end
callback(self, self:GetWide(), self:GetTall())
end
end

local function mask(panel, radius, childrenOnly, tableOutline)
local paint, paintOver = panel.Paint, panel.PaintOver
panel.Paint = function(self, w, h)
local result
if childrenOnly and paint then result = paint(self, w, h) end
local clipRadius = radius

if UI.IsTactical and UI.IsTactical() then
clipRadius = childrenOnly and UI.Theme.radius.card or UI.Theme.radius.media
end

R.BeginMask(self, w, h, UI.Scale(self.paradoxClipRadius or clipRadius))
if not childrenOnly and paint then result = paint(self, w, h) end
return result
end
panel.PaintOver = function(self, w, h)
if paintOver then paintOver(self, w, h) end
R.EndMask(self)
if tableOutline then derma.SkinHook("Paint", "TableOutline", self, w, h) end
end
end

local function scrollbar(panel, header, nativeSlot)
if not IsValid(panel.VBar) then return end
local bar = panel.VBar
bar:SetHideButtons(true)
local width = nativeSlot or UI.Scale(16)
bar:SetPos(panel:GetWide() - width, header + UI.Scale(12))
bar:SetSize(width, math.max(panel:GetTall() - header - UI.Scale(28), 1))
end

local function scrollCanvas(panel, padding)
panel.pnlCanvas:DockPadding(UI.Scale(padding), UI.Scale(padding), UI.Scale(padding), UI.Scale(padding))
panel.VBar:DockMargin(0, UI.Scale(12), 0, UI.Scale(16))
panel.VBar:SetWide(UI.Scale(16))
panel.VBar:SetHideButtons(true)
end

local function styleMenu(menu, owner)
menu.paradoxComboMenu = true
UI.Style(menu)
menu.paradoxMenuWidth = IsValid(owner) and owner:GetWide() or nil
if menu.paradoxMenuWidth then menu:SetMinimumWidth(menu.paradoxMenuWidth) end
menu:InvalidateLayout(true)
end

local function propertyRow(row)
UI.Style(row)
if row.paradoxPropertyRow then return row end
row.paradoxPropertyRow = true
row.Label:DockMargin(UI.Scale(16), 0, 0, 0)
row.Container:DockPadding(UI.Scale(16), 0, UI.Scale(16), 0)
afterLayout(row, function(self, w)
self:SetTall(UI.Scale(40))
self.paradoxSplit = math.min(UI.Scale(200), math.floor(w * 0.55))
self.Label:SetWide(math.max(self.paradoxSplit - UI.Scale(16), 0))
end)
row.Paint = function(self, w, h)
local C = UI.Theme.colors
if IsValid(self.Inner) then
if not self.Inner:IsEnabled() then
self.Label:SetTextColor(C.disabled)
elseif self.Inner:IsEditing() then
self.Label:SetTextColor(C.text)
R.Rect(0, 0, w, h, 0, C.selected)
else
self.Label:SetTextColor(C.muted)
end
end
R.Rect(self.paradoxSplit or UI.Scale(200), 0, 1, h, 0, C.grid)
R.Rect(0, h - 1, w, 1, 0, C.grid)
end
local setup = row.Setup
row.Setup = function(self, ...)
local result = setup(self, ...)
UI.Style(self.Inner)
self:InvalidateLayout(true)
return result
end
row:InvalidateLayout(true)
return row
end

local function propertyCategory(category)
UI.Style(category)
if category.paradoxPropertyCategory then return category end
category.paradoxPropertyCategory = true
category.Header:SetTall(UI.Scale(44))
category.Label:DockMargin(UI.Scale(12), 0, 0, 0)
category.Container:DockMargin(0, 0, 0, 0)
category.Container.Paint = function() end
category.Paint = function() end
category.Header.Paint = function(self, w, h)
R.Rect(0, 0, w, h, 0, UI.Theme.colors.rowSurface)
R.Rect(0, h - 1, w, 1, 0, UI.Theme.colors.grid)
end
local getRow = category.GetRow
category.GetRow = function(self, ...)
local row = getRow(self, ...)
if IsValid(row) then propertyRow(row) end
return row
end
for _, row in pairs(category.Rows) do propertyRow(row) end
return category
end

local adapters = {}
local textEntryFrame

function adapters.DBinder(panel)
panel.DoRightClick = function(self)
CloseDermaMenus()
local menu = UI.Create("DMenu", self)
if self:GetDefaultNumber() ~= 0 then
menu:AddOption("#tool.reset_to_default", function() self:ResetToDefaultValue() end)
end
menu:AddOption("#tool.clear", function() self:SetValue(0) end)
UI.Style(menu)
menu:Open()
end
end

function adapters.DCheckBoxLabel(panel)
afterLayout(panel, function(self, _, h)
h = math.max(h, UI.Scale(32))
self:SetTall(h)
local indent, size = self:GetIndent() or 0, UI.Scale(20)
self.Button:SetSize(size, size)
self.Button:SetPos(indent, math.floor((h - size) / 2))
self.Label:SetPos(indent + size + UI.Scale(12), math.floor((h - self.Label:GetTall()) / 2))
end)
end

function adapters.DComboBox(panel)
local opened = panel.OnMenuOpened
panel.OnMenuOpened = function(self, menu)
local result = opened(self, menu)
styleMenu(menu, self)
local x, y = self:LocalToScreen(0, self:GetTall() + UI.Scale(4))
menu:Open(x, y, false, self)
return result
end
afterLayout(panel, function(self, _, h)
self.DropButton:SetSize(UI.Scale(20), UI.Scale(20))
self.DropButton:AlignRight(UI.Scale(12))
self.DropButton:SetY(math.floor((h - self.DropButton:GetTall()) / 2))
self:SetTextInset(UI.Scale(16), 0)
end)
end

function adapters.DMenu(panel)
local parent = panel:GetParent()
while IsValid(parent) do
if parent.paradoxMenuBarMenu then panel.paradoxMenuBarMenu = true; break end
parent = parent:GetParent()
end
if panel.paradoxMenuBarMenu then
panel.paradoxRoot = true
panel:SetMinimumWidth(math.max(panel:GetMinimumWidth(), UI.Scale(200)))
local addSubMenu = panel.AddSubMenu
panel.AddSubMenu = function(self, ...)
local menu, option = addSubMenu(self, ...)

menu:SetDeleteSelf(false)
menu.paradoxMenuBarMenu, menu.paradoxRoot = true, true
UI.Style(menu)
return menu, option
end
end
local open = panel.Open
panel.Open = function(self, x, y, skipAnimation, owner)
if self.paradoxMenuBarMenu and IsValid(owner) then
local bar = owner:GetParent()
if IsValid(bar) and bar.ClassName == "DMenuBar" then
local _, bottom = bar:LocalToScreen(0, bar:GetTall())
y = bottom + UI.Scale(4)
end
end
return open(self, x, y, skipAnimation, owner)
end
panel.VBar:DockMargin(0, UI.Scale(12), 0, UI.Scale(16))
local previous = panel.PerformLayout
panel.PerformLayout = function(self, w, h)
local canvas = self:GetCanvas()
local rows = canvas:GetChildren()

for _, item in ipairs(rows) do
if item.ClassName == "DMenuOption" or item.ClassName == "DMenuOptionCVar" then
item.paradoxMenuRow = true

if not styled[item] then UI.Style(item) end
end
end

previous(self, w, h)
local y, padding, gap = UI.Scale(8), UI.Scale(8), UI.Scale(4)
local contentWidth = 0

for i, item in ipairs(rows) do

if item.paradoxMenuRow then
local icon = IsValid(item.m_Image) or item:GetIsCheckable() or item:GetChecked()
local inset = UI.Scale(icon and 40 or 16) + UI.Scale(IsValid(item.SubMenuArrow) and 40 or 16)
contentWidth = math.max(contentWidth, item:GetContentSize() + inset)
end

item:SetPos(padding, y)
y = y + item:GetTall() + (i < #rows and gap or 0)
end


local height = math.min(y + padding, self:GetMaxHeight())
local barWidth = y > height and self.VBar:GetWide() or 0
local width = math.max(self:GetWide(), self.paradoxMenuWidth or 0, contentWidth + padding * 2 + barWidth)
self:SetSize(math.min(width, ScrW()), height)
vgui.GetControlTable("DScrollPanel").PerformLayout(self)
local rowWidth = math.max(canvas:GetWide() - padding * 2, 1)

for _, item in ipairs(rows) do item:SetWide(rowWidth) end

scrollbar(self, 0)
end
mask(panel, 12, true)
end

function adapters.DMenuBar(panel)
panel.paradoxMenuBar = true
local function configure(label, menu)
menu.paradoxMenuBarMenu = true
menu.paradoxRoot = true
menu:SetMinimumWidth(math.max(menu:GetMinimumWidth(), UI.Scale(200)))
UI.Style(menu)
for _, button in ipairs(panel:GetChildren()) do
if button.ClassName == "DButton" and button:GetText() == label then
button.paradoxMenuBarButton, button.paradoxMenu = true, menu
UI.Style(button)
end
end
menuBarLayout(panel)
end
local addMenu = panel.AddMenu
panel.AddMenu = function(self, label)
local menu = addMenu(self, label)
configure(label, menu)
return menu
end
for label, menu in pairs(panel.Menus) do configure(label, menu) end
afterLayout(panel, menuBarLayout)
end

function adapters.DMenuOption(panel)
afterLayout(panel, function(self, w)
self:SetTall(UI.Scale(40))
if self.paradoxMenuRow then
local canvas = self:GetParent()
self:SetWide(math.max(canvas:GetWide() - UI.Scale(16), 1))
end
self:SetContentAlignment(4)
vgui.GetControlTable("DButton").PerformLayout(self, w, self:GetTall())
local hasIcon = IsValid(self.m_Image)
local reserveIcon = hasIcon or self:GetIsCheckable() or self:GetChecked()
self:SetTextInset(UI.Scale(reserveIcon and 40 or 16), 0)
if hasIcon then
self.m_Image:SetSize(UI.Scale(16), UI.Scale(16))
self.m_Image:SetPos(UI.Scale(12), UI.Scale(12))
end
if IsValid(self.SubMenuArrow) then
self.SubMenuArrow:SetSize(UI.Scale(16), UI.Scale(16))
self.SubMenuArrow:SetPos(self:GetWide() - UI.Scale(28), UI.Scale(12))
end
end)
end
adapters.DMenuOptionCVar = adapters.DMenuOption

function adapters.DScrollPanel(panel)
scrollCanvas(panel, 12)
afterLayout(panel, function(self) scrollCanvas(self, self.paradoxCanvasPadding or 12) end)
mask(panel, 20, true)
end
adapters.DCategoryList = adapters.DScrollPanel

function adapters.DListView(panel)
local body = vgui.Create("Panel", panel)
body:SetMouseInputEnabled(true)
body.OnMouseWheeled = function(_, delta) return panel:OnMouseWheeled(delta) end
panel.paradoxBody = body
panel.pnlCanvas:SetParent(body)
afterLayout(panel, function(self)
local header = self:GetHideHeaders() and 0 or self:GetHeaderHeight()
body:SetPos(0, header)
body:SetSize(self.pnlCanvas:GetWide(), math.max(self:GetTall() - header, 0))
self.pnlCanvas:SetY(IsValid(self.VBar) and self.VBar:GetOffset() or 0)

scrollbar(self, header, 16)
end)
mask(panel, 12, true, true)
end

function adapters.DListView_Line(panel)
local layout = panel.DataLayout
panel.DataLayout = function(self, list)
self:SetX(0)
self:SetWide(list:GetCanvas():GetWide())
return layout(self, list)
end
end

function adapters.DTree(panel)
panel.paradoxCanvasPadding = panel.paradoxCanvasPadding or 8
scrollCanvas(panel, panel.paradoxCanvasPadding)
afterLayout(panel, function(self) scrollCanvas(self, self.paradoxCanvasPadding) end)
mask(panel, 12, true)
panel:SetIndentSize(UI.Scale(20))
panel.RootNode:DockMargin(0, 0, 0, 0)
end

function adapters.DTree_Node(panel)
panel.Expander.paradoxTreeExpander = true
afterLayout(panel, function(self)
if self:IsRootNode() or self.animSlide:Active() then return end
local line, button, icon = self:GetLineHeight(), UI.Scale(24), UI.Scale(16)
self.Expander:SetSize(button, button)
self.Expander:SetPos(0, math.floor((line - button) / 2))
self.Icon:SetSize(icon, icon)
self.Icon:SetPos(button + UI.Scale(4), math.floor((line - icon) / 2))
self.Label:SetContentAlignment(4)
self.Label:SetTextInset(self:ShowIcons() and button + icon + UI.Scale(12) or button + UI.Scale(8), 0)
if IsValid(self.ChildNodes) and self.ChildNodes:IsVisible() then
self.ChildNodes:StretchToParent(self:GetIndentSize(), line, 0, 0)
end
end)
local paint = panel.Icon.Paint
panel.Icon.Paint = function(self, w, h)
local image = self:GetImage()
if image == "icon16/folder.png" or image == "icon16/page_white.png" or image == "icon16/page.png" then
UI.Icon(image == "icon16/folder.png" and "folder" or "file", 0, 0, math.min(w, h), UI.Theme.colors.muted)
return
end
return paint(self, w, h)
end
end

local colorMixerRoles = {
txtR = "danger",
txtG = "success",
txtB = "info",
txtA = "text",
}

local function paintMixerSubBorder(_, w, h)
R.Outline(0, 0, w, h, UI.Scale(4), UI.Theme.colors.border, 1)
end

local function styleMixerSub(sub)
if not IsValid(sub) or sub.paradoxMixerSub then return end
sub.paradoxMixerSub = true
sub.PaintOver = paintMixerSubBorder
end

function adapters.DColorMixer(panel)
local function layoutMixer(self)
local C = UI.Theme.colors
if IsValid(self.label) then
self.label:SetDark(false)
self.label:SetFont(UI.GetFont("label14"))
self.label:SetTextColor(C.text)
self.label:SetTall(UI.Scale(22))
self.label:DockMargin(0, 0, 0, UI.Scale(10))
end
if IsValid(self.WangsPanel) then
self.WangsPanel:SetWide(UI.Scale(62))
self.WangsPanel:DockMargin(UI.Scale(8), 0, 0, 0)
end
if IsValid(self.RGB) then
self.RGB:SetWide(UI.Scale(22))
self.RGB:DockMargin(UI.Scale(8), 0, 0, 0)
styleMixerSub(self.RGB)
end
if IsValid(self.Alpha) then
self.Alpha:SetWide(UI.Scale(22))
self.Alpha:DockMargin(UI.Scale(8), 0, 0, 0)
styleMixerSub(self.Alpha)
end
styleMixerSub(self.HSV)
if IsValid(self.Palette) then
self.Palette:DockMargin(0, UI.Scale(10), 0, 0)
end
local first = true
for _, field in ipairs({"txtR", "txtG", "txtB", "txtA"}) do
local input = self[field]
if IsValid(input) then
if input.SetTall then input:SetTall(UI.Scale(26)) end
if input.DockMargin then input:DockMargin(0, first and 0 or UI.Scale(6), 0, 0) end
if input.SetFont then input:SetFont(UI.GetFont("meta12")) end
if input.SetTextColor then input:SetTextColor(C[colorMixerRoles[field]] or C.text) end
if input.SetTextInset then input:SetTextInset(UI.Scale(6), 0) end
first = false
end
end
end
layoutMixer(panel)
afterLayout(panel, layoutMixer)
end

function adapters.CtrlColor(panel)
panel:SetTall(UI.Scale(276))
panel:DockPadding(UI.Scale(12), UI.Scale(10), UI.Scale(12), UI.Scale(12))
panel.Paint = function(_, w, h)
local C = UI.Theme.colors
if UI.IsCarbon and UI.IsCarbon() and R.CarbonGradient then
R.CarbonGradient(0, 0, w, h, UI.Scale(12), C.inputTop, C.inputBot, C.border)
else
R.Rect(0, 0, w, h, UI.Scale(12), C.input)
R.Outline(0, 0, w, h, UI.Scale(12), C.border, 1)
end
end
if IsValid(panel.Mixer) then UI.Style(panel.Mixer) end
panel.PerformLayout = function(self, w)
if not IsValid(self.Mixer) then return end
self.Mixer:DockMargin(0, 0, 0, 0)
if IsValid(self.Mixer.Palette) then
local count = #self.Mixer.Palette:GetChildren()
if count > 0 then
local cols = math.max(1, math.ceil(count / 3))
local innerW = math.max(1, w - UI.Scale(24))
self.Mixer.Palette:SetButtonSize(math.max(12, math.min(math.floor(innerW / cols), UI.Scale(18))))
end
end
end
panel:InvalidateLayout(true)
end

function adapters.DNumSlider(panel)
local useDefaultSkin = prefix == "Paradox"
panel.paradoxValueFrame = textEntryFrame(panel, panel.TextArea)
panel.paradoxValueFrame.paradoxEntryPadding = useDefaultSkin and 8 or 6
panel.paradoxValueFrame.paradoxCenterEntry = not useDefaultSkin
panel.paradoxMinLabel = UI.Create("DLabel", panel)
panel.paradoxMaxLabel = UI.Create("DLabel", panel)
local onValChanged = panel.TextArea.OnValueChange
panel.TextArea.OnValueChange = function(self, val)
if onValChanged then onValChanged(self, val) end
if IsValid(panel.paradoxValueFrame) then panel.paradoxValueFrame:InvalidateLayout(true) end
end
local onFocus = panel.TextArea.OnGetFocus
panel.TextArea.OnGetFocus = function(self)
if onFocus then onFocus(self) end
if IsValid(panel.paradoxValueFrame) then panel.paradoxValueFrame:InvalidateLayout(true) end
end
local onBlur = panel.TextArea.OnLoseFocus
panel.TextArea.OnLoseFocus = function(self)
if onBlur then onBlur(self) end
if IsValid(panel.paradoxValueFrame) then panel.paradoxValueFrame:InvalidateLayout(true) end
end
local setText = panel.TextArea.SetText
if setText then
panel.TextArea.SetText = function(self, val)
setText(self, val)
if IsValid(panel.paradoxValueFrame) then panel.paradoxValueFrame:InvalidateLayout(true) end
end
end
afterLayout(panel, function(self, w)
local inset, field = UI.Scale(8), UI.Scale(useDefaultSkin and 56 or 72)
self.Label:SetPos(inset, UI.Scale(4))
self.Label:SetSize(math.max(w - field - inset * 3, 0), UI.Scale(20))
self.paradoxValueFrame:SetPos(math.max(w - field - inset, 0), 0)
self.paradoxValueFrame:SetSize(field, UI.Scale(28))
self.paradoxValueFrame:InvalidateLayout(true)
self.Slider:SetPos(0, UI.Scale(34))
self.Slider:SetSize(w, UI.Scale(32))
local width = math.max((w - inset * 2) / 2, 0)
self.paradoxMinLabel:SetPos(inset, UI.Scale(66))
self.paradoxMinLabel:SetSize(width, UI.Scale(18))
local minimum, maximum = tostring(self:GetMin()), tostring(self:GetMax())
if self.paradoxMinLabel:GetText() ~= minimum then self.paradoxMinLabel:SetText(minimum) end
self.paradoxMaxLabel:SetPos(w - width - inset, UI.Scale(66))
self.paradoxMaxLabel:SetSize(width, UI.Scale(18))
self.paradoxMaxLabel:SetContentAlignment(6)
if self.paradoxMaxLabel:GetText() ~= maximum then self.paradoxMaxLabel:SetText(maximum) end
self.paradoxMinLabel:SetFont(UI.GetFont("meta12"))
self.paradoxMaxLabel:SetFont(UI.GetFont("meta12"))
end)
end

function adapters.DTab(panel)
panel.GetTabHeight = function() return UI.Scale(40) end
local scheme = panel.ApplySchemeSettings
panel.ApplySchemeSettings = function(self)
scheme(self)
local image = IsValid(self.Image)
local inset = UI.Scale(image and 40 or 16)
self:SetContentAlignment(4)
self:SetTextInset(inset, 0)
surface.SetFont(self:GetFont())
local width = surface.GetTextSize(self:GetText())
self:SetSize(math.max(UI.Scale(88), width + inset + UI.Scale(16)), UI.Scale(40))
if image then
self.Image:SetSize(UI.Scale(16), UI.Scale(16))
end
end
afterLayout(panel, function(self)
if IsValid(self.Image) then self.Image:SetPos(UI.Scale(16), UI.Scale(12)) end
end)
end

function adapters.DPropertySheet(panel)
panel.tabScroller:SetOverlap(-UI.Scale(8))
panel.tabScroller:DockMargin(UI.Scale(16), UI.Scale(16), UI.Scale(16), 0)
afterLayout(panel, function(self, w, h)
self.tabScroller:SetOverlap(-UI.Scale(8))
self.tabScroller:DockMargin(UI.Scale(16), UI.Scale(16), UI.Scale(16), 0)
local x, y, padding = UI.Scale(28), UI.Scale(88), UI.Scale(28)
for _, sheet in ipairs(self.Items) do
local contents = sheet.Panel
if IsValid(contents) then
contents:Dock(NODOCK)
if not contents.NoStretchX then contents:SetWide(math.max(w - x - padding, 0)) end
if not contents.NoStretchY then contents:SetTall(math.max(h - y - padding, 0)) end
contents:SetPos(contents.NoStretchX and (w - contents:GetWide()) / 2 or x,
contents.NoStretchY and y + math.max(h - y - padding - contents:GetTall(), 0) / 2 or y)
end
end
end)
end

function adapters.DColorCombo(panel)
adapters.DPropertySheet(panel)
for _, sheet in ipairs(panel.Items) do
sheet.Tab:SetText(sheet.Panel == panel.Mixer and "Mixer" or "Palette")
end
end

function adapters.DColumnSheet(panel)
panel.Paint = function(self, w, h) derma.SkinHook("Paint", "ColumnSheet", self, w, h) end
panel.Navigation.paradoxCanvasPadding = 4
afterLayout(panel, function(self)
self.Navigation:SetWide(UI.Scale(160))
self.Navigation:DockMargin(UI.Scale(12), UI.Scale(12), UI.Scale(12), UI.Scale(12))
self.Content:DockMargin(0, UI.Scale(12), UI.Scale(12), UI.Scale(12))
self.Content:DockPadding(UI.Scale(16), UI.Scale(16), UI.Scale(16), UI.Scale(16))
for _, sheet in ipairs(self.Items) do
sheet.Button.paradoxColumnTab = true
sheet.Button.paradoxColumnOwner = self
sheet.Button:SetTall(UI.Scale(40))
sheet.Button:DockMargin(0, 0, 0, UI.Scale(8))
end
end)
local addSheet = panel.AddSheet
panel.AddSheet = function(self, ...)
local sheet = addSheet(self, ...)
if sheet then
sheet.Button.paradoxColumnTab = true
sheet.Button.paradoxColumnOwner = self
UI.Style(sheet.Button)
self:InvalidateLayout()
end
return sheet
end
end

function adapters.DBubbleContainer(panel)
panel:SetBackgroundColor(UI.Theme.colors.glass)
panel.Paint = function(self, w, h) derma.SkinHook("Paint", "BubbleContainer", self, w, h) end
panel:DockPadding(UI.Scale(16), UI.Scale(16), UI.Scale(16), UI.Scale(24))
end

local function selectorOverlay(self, w, h)
derma.SkinHook("Paint", "SelectorOverlay", self, w, h)
end

local function selectorTile(panel, owner)
UI.Style(panel)
panel.paradoxSelectorOwner = owner
if panel.paradoxSelectorTile then return panel end
panel.paradoxSelectorTile = true
panel.Paint = function(self, w, h) derma.SkinHook("Paint", "SelectorTile", self, w, h) end
panel.PaintOver = selectorOverlay
local image = panel.Icon or panel.m_Image
if IsValid(image) then
image.paradoxClipRadius = 8
mask(image, 8, false)
end
panel.paradoxTileLabel = UI.Create("DLabel", panel)
panel.paradoxTileLabel:SetContentAlignment(5)
panel.paradoxTileLabel:SetMouseInputEnabled(false)
afterLayout(panel, function(self, w, h)
local inset = UI.Scale(8)
local previewHeight = math.max(h - UI.Scale(40), 1)
if IsValid(image) then
local pressed = self:IsDown() and UI.Scale(2) or 0
image:SetPos(inset + pressed, inset + pressed)
image:SetSize(math.max(w - inset * 2 - pressed * 2, 1), math.max(previewHeight - pressed * 2, 1))
end
self.paradoxTileLabel:SetPos(inset, h - UI.Scale(28))
self.paradoxTileLabel:SetSize(math.max(w - inset * 2, 1), UI.Scale(20))
local label = self.paradoxLabel or ""
if self.paradoxTileLabel:GetText() ~= label then self.paradoxTileLabel:SetText(label) end
end)
return panel
end

function adapters.SpawnIcon(panel)

selectorTile(panel)
panel:SetSize(UI.Scale(112), UI.Scale(112))
end

local function selector(panel, methods)
panel.List:SetSpacing(UI.Scale(8))
panel.List:SetPadding(UI.Scale(8))
panel.List:SetPaintBackground(false)
afterLayout(panel.List, function(self) scrollbar(self, 0) end)
mask(panel.List, 12, true)
for _, method in ipairs(methods) do
local add = panel[method]
panel[method] = function(self, ...)
local tile = add(self, ...)
if IsValid(tile) then selectorTile(tile, self) end
return tile
end
end
for _, tile in ipairs(panel.Controls) do selectorTile(tile, panel) end
end

function adapters.MatSelect(panel)
selector(panel, {"AddMaterial", "AddMaterialEx"})
panel:SetItemWidth(UI.Scale(112))
panel:SetItemHeight(UI.Scale(112))
panel.SelectedItemPaintOver = selectorOverlay
end

function adapters.PropSelect(panel)
selector(panel, {"AddModel", "AddModelEx"})
local selectModel = panel.SelectModel
panel.SelectModel = function(self, icon)
local result = selectModel(self, icon)
icon.PaintOver = selectorOverlay
return result
end
panel.PerformLayout = function(self, w)
w = w or self:GetWide()
local header = self.Label:GetText() ~= "" and UI.Scale(36) or 0
self.Label:SetPos(UI.Scale(8), UI.Scale(8))
self.Label:SetSize(math.max(w - UI.Scale(16), 0), UI.Scale(20))
self.Label:SetVisible(header > 0)
self.List:SetPos(0, header)
self.List:SetWide(w)
if self.Height >= 1 then
local height = UI.Scale(112) * self.Height + UI.Scale(8) * (self.Height - 1) + UI.Scale(16)
self.List:SetTall(height)
else
self.List:SizeToChildren(false, true)
end
self:SetTall(header + self.List:GetTall())
end
end

function adapters.DFileBrowser(panel)
panel.paradoxSurface = "none"
local paint = panel.Paint
panel.Paint = function(self, w, h)
local result = paint(self, w, h)
derma.SkinHook("Paint", "FileBrowser", self, w, h)
return result
end
local setupFiles = panel.SetupFiles
panel.SetupFiles = function(self)
local result = setupFiles(self)
UI.Style(self.Files)
self.Files.paradoxFileList = true
if self.Files.paradoxClass == "DListView" then
self.Files.paradoxHeaderHeight, self.Files.paradoxDataHeight = 40, 36
refresh(self.Files)
end
return result
end
afterLayout(panel, function(self, w)
local width = math.min(UI.Scale(184), math.max(UI.Scale(100), math.floor((w - UI.Scale(36)) * 0.4)))
self.Divider:DockMargin(UI.Scale(12), UI.Scale(12), UI.Scale(12), UI.Scale(12))
self.Divider:SetLeftWidth(width)
self.Divider:SetDividerWidth(UI.Scale(12))
self.Tree.paradoxFileTree = true
end)
mask(panel, 12, true)
end

function adapters.DListView_Column(panel)
panel.Header.paradoxTableHeader = true
panel.Header:SetTextInset(UI.Scale(16), 0)
panel.Header:SetContentAlignment(4)
end
adapters.DListView_ColumnPlain = adapters.DListView_Column

function adapters.DProperties(panel)
panel.Paint = function(self, w, h) derma.SkinHook("Paint", "Properties", self, w, h) end
local getCategory = panel.GetCategory
panel.GetCategory = function(self, ...)
local category = getCategory(self, ...)
if IsValid(category) then propertyCategory(category) end
if IsValid(self.Canvas) then
UI.Style(self.Canvas)
self.Canvas.paradoxSurface = "none"
self.Canvas.paradoxCanvasPadding = 0
self.Canvas.paradoxClipRadius = 0
scrollCanvas(self.Canvas, 0)
end
return category
end
for _, category in pairs(panel.Categories) do propertyCategory(category) end
mask(panel, 12, true, true)
end

function adapters.DCollapsibleCategory(panel)
panel.Header:SetTextInset(UI.Scale(16), 0)
panel.Header:SetContentAlignment(4)
local function styleOption(button)
button.paradoxCategoryOption = true
UI.Style(button)
refresh(button)
end
local add = panel.Add
panel.Add = function(self, ...)
local button = add(self, ...)
if IsValid(button) then styleOption(button) end
return button
end
for _, child in ipairs(panel:GetChildren()) do
if child ~= panel.Header and child ~= panel.Contents and child.ClassName == "DButton" then styleOption(child) end
end
local setContents = panel.SetContents
panel.SetContents = function(self, contents)
local result = setContents(self, contents)
contents:DockMargin(UI.Scale(12), UI.Scale(8), UI.Scale(12), UI.Scale(12))
return result
end
if IsValid(panel.Contents) then panel.Contents:DockMargin(UI.Scale(12), UI.Scale(8), UI.Scale(12), UI.Scale(12)) end
mask(panel, 12, true)
end

function adapters.DForm(panel)
adapters.DCollapsibleCategory(panel)
panel.TextEntry = function(self, labelText, convar)
local label = UI.Create("DLabel", self)
label:SetText(labelText)
local frame = UI.TextEntry(self)
frame.Entry:SetConVar(convar)
self:AddItem(label, frame)
return frame.Entry, label
end
local addItem = panel.AddItem
panel.AddItem = function(self, left, right)
local result = addItem(self, left, right)
UI.Style(left)
if IsValid(right) then UI.Style(right) end
local item = self.Items[#self.Items]
UI.Style(item)
afterLayout(item, function(itemPanel, w)
itemPanel:DockPadding(UI.Scale(12), UI.Scale(12), UI.Scale(12), UI.Scale(12))
if IsValid(right) then
local labelWidth = math.min(UI.Scale(140), math.floor(w * 0.35))
local height = UI.Scale(48)
left:Dock(NODOCK)
right:Dock(NODOCK)
left:SetPos(UI.Scale(12), UI.Scale(12))
left:SetSize(labelWidth, height)
right:SetPos(labelWidth + UI.Scale(24), UI.Scale(12))
right:SetSize(math.max(w - labelWidth - UI.Scale(36), 0), height)
itemPanel:SetTall(height + UI.Scale(24))
end
end)
item:InvalidateLayout(true)
return result
end
end

function adapters.DHTMLControls(panel)
for field, icon in pairs(htmlButtons) do
local button = panel[field]
button.paradoxIcon = icon
button:SetImageVisible(false)
end
panel.BackgroundColor = UI.Theme.colors.transparent
end

function adapters.DFrame(panel)
afterLayout(panel, function(self, w)
self.btnClose:SetPos(w - UI.Scale(48), UI.Scale(8))
self.btnClose:SetSize(UI.Scale(32), UI.Scale(32))
self.btnMaxim:SetPos(w - UI.Scale(88), UI.Scale(8))
self.btnMaxim:SetSize(UI.Scale(32), UI.Scale(32))
self.btnMinim:SetPos(w - UI.Scale(128), UI.Scale(8))
self.btnMinim:SetSize(UI.Scale(32), UI.Scale(32))
self.lblTitle:SetPos(UI.Scale(16), UI.Scale(12))
self.lblTitle:SetSize(math.max(w - UI.Scale(160), 0), UI.Scale(24))
self.lblTitle:SetFont(UI.GetFont("body"))
end)
end

local media = {DImage = 12, DImageButton = 8, DModelPanel = 12, DAdjustableModelPanel = 12, DHTML = 12}

local function style(panel, className, direct)
if not IsValid(panel) then return panel end
if not styled[panel] then
styled[panel] = true
panel.paradoxClass = className or panel.ClassName or "Panel"
panel.paradoxDirect = direct
panel:SetSkin(UI.SkinName)
if panel.paradoxClass == "DPanel" and panel.paradoxSurface == nil then
panel.paradoxSurface = direct and "glass" or "none"
end
refresh(panel)
local adapter = adapters[panel.paradoxClass]
if adapter then adapter(panel) end
if direct and media[panel.paradoxClass] then mask(panel, media[panel.paradoxClass], false) end
local childAdded = panel.OnChildAdded
panel.OnChildAdded = function(self, child)

timer.Simple(0, function()
if styled[child] or not IsValid(self) or not self:IsOurChild(child) then return end

style(child, nil, false)
end)
if childAdded then return childAdded(self, child) end
end
elseif direct and not panel.paradoxDirect then
panel.paradoxDirect = true
refresh(panel)
if media[panel.paradoxClass] then mask(panel, media[panel.paradoxClass], false) end
end
for _, child in ipairs(panel:GetChildren()) do style(child, nil, false) end
panel:InvalidateLayout()
return panel
end

function UI.Style(panel, className)
return style(panel, className, true)
end

function UI.Create(className, parent)
local panel = vgui.Create(className, parent)
return UI.Style(panel, className)
end

textEntryFrame = function(parent, entry)
local frame = UI.Create("DPanel", parent)
frame.paradoxEntryPadding = 16
frame:SetTall(UI.Scale(48))
frame.Entry = entry or UI.Create("DTextEntry", frame)
if frame.Entry:GetParent() ~= frame then frame.Entry:SetParent(frame) end
frame.Entry:Dock(NODOCK)
frame.Entry.paradoxInEntryFrame = true
frame.Entry.paradoxTextInset = 3
frame.Entry:SetPaintBackground(false)
frame.Entry:SetPaintBorderEnabled(false)
frame.Entry:SetDrawLanguageID(false)
frame.Paint = function(self, w, h) derma.SkinHook("Paint", "TextEntryFrame", self, w, h) end
frame.OnMousePressed = function(self) self.Entry:RequestFocus() end
afterLayout(frame, function(self, w, h)
local padding = UI.Scale(self.paradoxEntryPadding)
local x = math.max(padding - 3, 0)
if self.paradoxCenterEntry and not (self.Entry.HasFocus and self.Entry:HasFocus()) then
local txt = self.Entry:GetText()
if isstring(txt) and txt ~= "" and surface and surface.SetFont and surface.GetTextSize then
surface.SetFont(self.Entry:GetFont() or UI.GetFont("body14"))
local tw = surface.GetTextSize(txt)
local centered = math.floor((w - tw) * 0.5) - (self.Entry.paradoxTextInset or 3)
if centered > x then x = centered end
end
end
local y = self.Entry:IsMultiline() and math.max(padding - 1, 0) or 0
self.Entry:SetPos(x, y)
self.Entry:SetSize(math.max(w - x * 2, 1), math.max(h - y * 2, 1))
end)
return frame
end

function UI.TextEntry(parent, entry)
return textEntryFrame(parent, entry)
end

function UI.EnableWindowDragging(panel, header)
header = header or panel.Header
local offsetX, offsetY
header:SetMouseInputEnabled(true)
header:SetCursor("sizeall")
panel.Title:SetMouseInputEnabled(false)

function panel:ConstrainToScreen()
local x, y = self:GetPos()
self:SetPos(math.Clamp(x, 0, math.max(0, ScrW() - self:GetWide())),
math.Clamp(y, 0, math.max(0, ScrH() - self:GetTall())))
end

function header:OnMousePressed(button)
if button ~= MOUSE_LEFT then return end
local mouseX, mouseY = input.GetCursorPos()
local x, y = panel:GetPos()
offsetX, offsetY = mouseX - x, mouseY - y
self:MouseCapture(true)
return true
end

function header:OnCursorMoved()
if not offsetX then return end
local mouseX, mouseY = input.GetCursorPos()
panel:SetPos(mouseX - offsetX, mouseY - offsetY)
panel:ConstrainToScreen()
end

function header:OnMouseReleased(button)
if button ~= MOUSE_LEFT or not offsetX then return end
offsetX, offsetY = nil, nil
self:MouseCapture(false)
end
end

function UI.Window(title, width, height, draggable)

local panel = UI.Create("EditablePanel")
panel.paradoxRoot = false
panel:SetFocusTopLevel(true)
panel:SetPaintBackgroundEnabled(false)
panel:SetPaintBorderEnabled(false)
panel:SetSize(width, height)
panel.Surface = UI.Create("DPanel", panel)
panel.Surface.paradoxRoot = true
panel.Surface:SetZPos(-1)
panel.Surface:SetPos(0, 0)
panel.Surface:SetSize(width, height)
panel.Header = UI.Create("DPanel", panel)
panel.Header.paradoxSurface = "none"
panel.Header:Dock(TOP)
panel.Header:SetTall(UI.Scale(64))
panel.Title = UI.Create("DLabel", panel.Header)
panel.Title:SetText(title)
panel.Title:SetFont(UI.GetFont("heading"))
panel.CloseButton = UI.Create("DButton", panel.Header)
panel.CloseButton.paradoxIcon = "close"
panel.CloseButton.paradoxVariant = "icon"
panel.CloseButton:SetText("")
panel.CloseButton.DoClick = function() panel:Close() end
panel.Body = UI.Create("EditablePanel", panel)
panel.Body:SetFocusTopLevel(true)
panel.Body:Dock(FILL)
panel.Body:DockMargin(UI.Scale(24), UI.Scale(24), UI.Scale(24), UI.Scale(24))
panel.Close = function(self)
if self.paradoxClosing then return end
self.paradoxClosing = true
self:SetVisible(false)
self:SetMouseInputEnabled(false)
self:SetKeyboardInputEnabled(false)
if IsValid(self.Surface) then
self.Surface.paradoxClosing = true
self.Surface:SetVisible(false)
if R.ClearBlur then R.ClearBlur(self.Surface) end
end
if self.OnClose then self:OnClose() end
self:Remove()
end
panel.paradoxWindow = true
afterLayout(panel, function(self, w, h)
self.Surface:SetSize(w, h)
self.Header:SetTall(UI.Scale(64))
self.Title:SetPos(UI.Scale(24), UI.Scale(16))
self.Title:SetSize(math.max(w - UI.Scale(104), 0), UI.Scale(40))
self.CloseButton:SetPos(w - UI.Scale(56), UI.Scale(24))
self.CloseButton:SetSize(UI.Scale(32), UI.Scale(32))
end)
panel:Center()
panel:MakePopup()
panel.Surface:SetMouseInputEnabled(false)
panel.Surface:SetKeyboardInputEnabled(false)
if draggable then UI.EnableWindowDragging(panel) end
return panel
end


function UI.Place(panel, x, y, w, h)
panel:SetPos(x, y)
panel:SetSize(math.max(1, w), math.max(1, h))
end

function UI.Column(parent)
local C, S = UI.Theme.colors, UI.Scale
local panel = vgui.Create("DPanel", parent)
panel.Paint = function(_, w, h)
local radius = S(UI.Theme.radius.card)
UI.Renderer.Rect(0, 0, w, h, radius, C.card)
UI.Renderer.Outline(0, 0, w, h, radius, C.border)
end
UI.Style(panel, "DPanel")
panel:DockPadding(S(12), S(12), S(12), S(12))
return panel
end

function UI.Scroll(parent)
local panel = UI.Create("DScrollPanel", parent)
panel.paradoxSurface = "none"
panel.paradoxClipRadius = 0
panel:Dock(FILL)
return panel
end

function UI.SearchEntry(parent, placeholder, search)
local C, S = UI.Theme.colors, UI.Scale
local panel = UI.TextEntry(parent)
panel:SetTall(S(search and 36 or 40))
panel:Dock(TOP)
panel:DockMargin(0, 0, 0, S(8))
panel.Entry:SetPlaceholderText(placeholder)
panel.Entry:SetUpdateOnType(true)
if search then
panel.Paint = function(_, w, h)
local focused = panel.Entry:HasFocus()
local radius = S(UI.Theme.radius.control)
UI.Renderer.Rect(0, 0, w, h, radius, C.rowSurface)
UI.Renderer.Outline(0, 0, w, h, radius, focused and C.gold or C.border)
UI.Icon("search", S(10), math.floor((h - S(15)) / 2), S(15), focused and C.gold or C.muted)
end
local baseLayout = panel.PerformLayout
panel.PerformLayout = function(self, w, h)
baseLayout(self, w, h)
self.Entry:SetPos(S(32), 0)
self.Entry:SetWide(math.max(1, w - S(42)))
end
end
return panel.Entry
end

function UI.ListRow(parent, title, icon, selected)
local C, S = UI.Theme.colors, UI.Scale
local button = UI.Create("DButton", parent)
button:Dock(TOP)
button:DockMargin(0, 0, 0, S(6))
button:SetTall(S(40))
button:SetText(title)
button:SetTextInset(S(38), 0)
button:SetContentAlignment(4)
button.m_bSelected = selected
if icon then
button.PaintOver = function(self, _, h)
local size = S(16)
local color = self.m_bSelected and C.gold or C.muted
UI.Icon(icon, S(11), math.floor((h - size) / 2), size, color)
end
end
return button
end

function UI.SplitColumns(parent, width, ratio)
local S = UI.Scale
local pane = vgui.Create("EditablePanel", parent)
pane:Dock(FILL)
pane.List, pane.Details = UI.Column(pane), UI.Column(pane)
pane.PerformLayout = function(self, w, h)
local left = math.min(S(width), math.floor(w * (ratio or 0.39)))
UI.Place(self.List, 0, 0, left, h)
UI.Place(self.Details, left + S(10), 0, w - left - S(10), h)
end
return pane
end

function UI.EmptyNotice(scrollPanel, text)
local C, S = UI.Theme.colors, UI.Scale
local label = UI.Create("DLabel", scrollPanel:GetCanvas())
label:SetFont(UI.GetFont("body14"))
label:SetText(text)
label:SetWrap(true)
label:Dock(TOP)
label:DockMargin(S(8), S(7), S(8), 0)
label:SetTall(S(58))
label:SetTextColor(C.muted)
return label
end

hook.Add(prefix .. ".UIScaleChanged", prefix .. ".UI.Controls", function()
for panel in pairs(styled) do
if IsValid(panel) then refresh(panel); panel:InvalidateLayout(true) end
end
end)

hook.Add(prefix .. ".UISkinChanged", prefix .. ".UI.Controls", function(name)
for panel in pairs(styled) do
if IsValid(panel) then
panel:SetSkin(name)

if panel.ApplySchemeSettings then panel:ApplySchemeSettings() end
end
end
end)

local function refreshThemeTree(panel)
if not IsValid(panel) then return end
panel.paradoxColorTransitions = nil
panel.paradoxThemeRevision = UI.ThemeRevision
if panel.paradoxClass == "DBubbleContainer" and panel.SetBackgroundColor then
panel:SetBackgroundColor(UI.Theme.colors.glass)
end
if panel.ApplySchemeSettings then
panel:ApplySchemeSettings()
end
for _, child in ipairs(panel:GetChildren()) do
refreshThemeTree(child)
end
end

hook.Add(prefix .. ".UIThemeChanged", prefix .. ".UI.Controls.Theme", function()
for panel in pairs(styled) do
if IsValid(panel) then
panel.paradoxColorTransitions = nil
panel.paradoxThemeRevision = UI.ThemeRevision
if panel.paradoxClass == "DBubbleContainer" and panel.SetBackgroundColor then
panel:SetBackgroundColor(UI.Theme.colors.glass)
end
refresh(panel)
if panel.ApplySchemeSettings then panel:ApplySchemeSettings() end
panel:InvalidateLayout(true)
end
end
if prefix == "Paradox" then return end
if vgui and vgui.GetWorldPanel then
refreshThemeTree(vgui.GetWorldPanel())
end
if GetHUDPanel then
refreshThemeTree(GetHUDPanel())
end
end)
end

Paradox.UI.InstallControls(Paradox.UI, "Paradox")

