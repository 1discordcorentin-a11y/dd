-- oink.industries
-- lua source: @aphone/apps/settings/cl_main.lua
local APP = {}

APP.name = aphone.L("Options")
APP.icon = "akulla/aphone/app_settings.png"
APP.Default = true

local scale = aphone.GUI.ScaledSize
local frosted = aphone.GUI.Frosted
local editThemeColors = false

local text = aphone.LanguageTable.SettingsUI or {
general = "General", preferences = "Preferences", wallpapers = "Wallpaper",
mode2D = "2D mode", flatMode = "Flat mode (compact)",
defaultWallpaper = "Faction wallpaper (Auto)", wallpaperFR = "Official · France",
wallpaperRU = "Official · Russia", addWallpaper = "Add wallpaper",
wallpaperID = "Image ID", cancel = "Cancel", add = "Add",
invalidID = "Enter a valid image ID.", duplicate = "This wallpaper is already in the list."
}

local background = Color(239, 244, 246)
local card = Color(250, 253, 254, 234)
local solid = Color(250, 253, 254)
local rim = Color(255, 255, 255, 224)
local shadow = Color(27, 62, 70, 27)
local ink = Color(21, 39, 50)
local muted = Color(74, 94, 105)
local line = Color(216, 228, 231)
local soft = Color(223, 235, 237)
local accent = Color(12, 104, 109)
local accentFill = Color(210, 235, 233)
local danger = Color(149, 45, 59)
local transparent = Color(0, 0, 0, 0)
local defaultWallpaper = Material("akulla/aphone/phone_bg.jpg", "smooth")
local colorChannels = {"r", "g", "b"}
local editedColors = {}

local function panelCard(w, h, radius)
local edge = math.max(1, scale(1))
draw.RoundedBox(radius, 0, edge * 2, w, h - edge * 2, shadow)
draw.RoundedBox(radius, 0, 0, w, h - edge, rim)
draw.RoundedBox(radius - edge, edge, edge, w - edge * 2, h - edge * 3,
frosted.ReduceTransparency() and solid or card)
end

local function mark(x, y, color)
local size = scale(5)
surface.SetDrawColor(color)
surface.DrawLine(x - size, y, x - size * 0.3, y + size * 0.7)
surface.DrawLine(x - size * 0.3, y + size * 0.7, x + size, y - size * 0.8)
end

local function colorControls(parent, key)
local sliders = {}
local panel = vgui.Create("DPanel", parent)
panel:Dock(TOP)
panel:SetTall(scale(38))
panel:SetPaintBackground(false)

local current = aphone:Color(key)
local targetColor = editedColors[key]

if not targetColor then
targetColor = Color(current.r, current.g, current.b, current.a or 255)
editedColors[key] = targetColor
else
targetColor.r = current.r
targetColor.g = current.g
targetColor.b = current.b
targetColor.a = current.a or 255
end

for _, channel in ipairs(colorChannels) do
local slider = vgui.Create("DSlider", panel)
slider:SetSlideX(targetColor[channel] / 255)
sliders[#sliders + 1] = slider

function slider:Paint(w, h)
draw.RoundedBox(scale(3), 0, h / 2 - scale(3), w, scale(6), line)
draw.RoundedBox(scale(3), 0, h / 2 - scale(3), w * self:GetSlideX(), scale(6), accent)
end

slider.Knob.Paint = function() end

function slider:Think()
if not self:IsEditing() then return end

local nextVal = math.floor(self:GetSlideX() * 255)

if targetColor[channel] == nextVal then return end

targetColor[channel] = nextVal
aphone.Clientside.SaveSetting(key, targetColor)
end
end

local reset = vgui.Create("DButton", panel)
reset:SetFont(aphone:GetFont("SVG_25"))
reset:SetText("j")
reset:SetTextColor(accent)
reset:SetPaintBackground(false)

function reset:DoClick()
local color = aphone:DefaultClr(key)
targetColor.r = color.r
targetColor.g = color.g
targetColor.b = color.b
targetColor.a = color.a or 255
aphone.Clientside.SaveSetting(key, targetColor)
sliders[1]:SetSlideX(color.r / 255)
sliders[2]:SetSlideX(color.g / 255)
sliders[3]:SetSlideX(color.b / 255)
end

function panel:PerformLayout(w, h)
local gap = scale(12)
local width = (w - h - gap * 4) / 3
for i, slider in ipairs(sliders) do
slider:SetPos(gap + (i - 1) * (width + gap), 0)
slider:SetSize(width, h)
end
reset:SetPos(w - h, 0)
reset:SetSize(h, h)
end

return panel:GetTall()
end

function APP:Open(main, mainX, mainY, landscape)
local margin = scale(22)
local titleFont = aphone:GetFont("Roboto40_700")
local nameFont = aphone:GetFont("Small")
local labelFont = aphone:GetFont("Roboto18_500")
local boldFont = aphone:GetFont("Little2")
local iconFont = aphone:GetFont("SVG_20")
local player = LocalPlayer()

function main:Paint(w, h)
surface.SetDrawColor(background)
surface.DrawRect(0, 0, w, h)
local blurred = frosted.BlurredWallpaper()
if blurred then
surface.SetMaterial(blurred)
surface.SetDrawColor(255, 255, 255, 41)
surface.DrawTexturedRectRotated(w / 2, h / 2, math.min(w, h), math.max(w, h), w > h and 90 or 0)
end
end
main:Phone_DrawTop(mainX, mainY, true)

local header = vgui.Create("DPanel", main)
header:Dock(TOP)
header:DockMargin(margin, scale(43), margin, scale(12))
header:SetTall(scale(51))

function header:Paint(_, h)
draw.SimpleText(APP.name, titleFont, 0, h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local content = vgui.Create("DPanel", main)
content:Dock(FILL)
content:DockMargin(margin, 0, margin, 0)
content:SetPaintBackground(false)

local profile = vgui.Create("DPanel", content)
local profileHeight = scale(75)
if landscape then
profile:Dock(LEFT)
profile:SetWide(scale(285))
profile:DockMargin(0, 0, scale(15), 0)
else
profile:Dock(TOP)
profile:SetTall(profileHeight)
profile:DockMargin(0, 0, 0, scale(13))
end

local avatar = vgui.Create("aphone_CircleAvatar", profile)
avatar:SetPos(scale(14), scale(15))
avatar:SetSize(scale(44, 44))
avatar:SetPlayer(player, 64)

local profileNickRaw = player:Nick()
local profileNickFit = profileNickRaw
local profileNumber = player.aphone_number and player:aphone_GetNumber() or aphone.L("No_Number")

function profile:PerformLayout(w)
local x = scale(70)
profileNickRaw = player:Nick()
profileNickFit = frosted.FitText(profileNickRaw, nameFont, w - x - scale(12))
profileNumber = player.aphone_number and player:aphone_GetNumber() or aphone.L("No_Number")
end

function profile:Paint(w)
panelCard(w, profileHeight, scale(18))
local x = scale(70)
draw.SimpleText(profileNickFit, nameFont, x, scale(28), ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(profileNumber, labelFont, x, scale(50), muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local tabs = vgui.Create("DPanel", content)
tabs:Dock(BOTTOM)
tabs:SetTall(scale(landscape and 49 or 59))
tabs:DockMargin(0, scale(9), 0, scale(8))
tabs:SetPaintBackground(false)

local general = vgui.Create("DScrollPanel", content)
general:Dock(FILL)
general:aphone_PaintScroll()

local wallpapers = vgui.Create("DPanel", content)
wallpapers:Dock(FILL)
wallpapers:SetPaintBackground(false)
wallpapers:SetVisible(false)

local activeTab = general
local tabsByIndex = {}
local function tab(label, glyph, view)
local button = vgui.Create("DButton", tabs)
button:SetText("")
button:SetTooltip(label)
tabsByIndex[#tabsByIndex + 1] = button

function button:DoClick()
if activeTab == view then return end
activeTab:SetVisible(false)
view:SetVisible(true)
activeTab = view
end

function button:Paint(w, h)
local selected = activeTab == view
local color = selected and accent or (self:IsHovered() and ink or muted)
draw.SimpleText(glyph, iconFont, w / 2, h * 0.25, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(label, labelFont, w / 2, h * 0.63, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
if selected then
local inset, height = scale(7), math.max(1, scale(2))
draw.RoundedBox(height / 2, inset, h - height, w - inset * 2, height, accent)
end
end
end
tab(text.general, "C", general)
tab(text.wallpapers, "Y", wallpapers)

function tabs:PerformLayout(w, h)
local navWidth = math.min(w, scale(435))
local left = (w - navWidth) / 2
local width = navWidth / #tabsByIndex
for i, button in ipairs(tabsByIndex) do
button:SetSize(width, h)
button:SetPos(left + (i - 1) * width, 0)
end
end

for category, options in SortedPairs(aphone.Params) do
if category == "Colors" and not editThemeColors then continue end

local heading = vgui.Create("DLabel", general)
heading:Dock(TOP)
heading:DockMargin(scale(7), 0, 0, scale(4))
heading:SetTall(scale(25))
heading:SetFont(boldFont)
heading:SetTextColor(muted)
heading:SetText(category == "Core" and text.preferences or aphone.L(category))

local group = vgui.Create("DPanel", general)
group:Dock(TOP)
group:DockMargin(0, 0, 0, scale(12))
group:DockPadding(0, scale(3), 0, scale(4))

function group:Paint(w, h)
panelCard(w, h, scale(15))
end

local height = 0
for key, setting in SortedPairs(options) do
local kind = setting.var_type
if kind == "color" and not editThemeColors then continue end

local title = kind == "color" and aphone.L(key) or setting.full_name
if category == "Core" and key == "2D" then title = text.mode2D end
if category == "Core" and key == "FlatMode" then title = text.flatMode or title end

local row = vgui.Create(kind == "color" and "DPanel" or "DButton", group)
row:Dock(TOP)
row:SetTall(scale(50))
local separated = height > 0
height = height + row:GetTall()

local thumb = aphone:GetParameters(category, key, setting.def) and 1 or 0
local scalar = kind == "string" or kind == "num"
local label
local scalarRaw
local scalarFit = ""

local function refreshScalarFit()
if not scalar then return end

local editing = row:GetText()
local value = aphone:GetParameters(category, key, setting.def)
local shown = editing ~= "" and editing or tostring(value or "")

if shown == scalarRaw then return end

scalarRaw = shown
scalarFit = frosted.FitText(shown, labelFont, scale(128))
end

function row:PerformLayout(w)
label = frosted.FitText(title, labelFont, w - scale(scalar and 169 or 82))
scalarRaw = nil
refreshScalarFit()
end

if scalar then
function row:Think()
refreshScalarFit()
end
end

function row:Paint(w, h)
if self:IsHovered() and kind ~= "color" then
draw.RoundedBox(scale(10), scale(4), 0, w - scale(8), h, soft)
end

if separated then
surface.SetDrawColor(line)
surface.DrawRect(scale(14), 0, w - scale(28), math.max(1, scale(1)))
end

draw.SimpleText(label or title, labelFont, scale(14), h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
local x = w - scale(15)
local value = aphone:GetParameters(category, key, setting.def)

if kind == "bool" then
local trackW, trackH = scale(42, 24)
thumb = math.Approach(thumb, value and 1 or 0, RealFrameTime() * 12)
local trackX = x - trackW
draw.RoundedBox(trackH / 2, trackX, (h - trackH) / 2, trackW, trackH, value and accent or line)
local diameter = scale(18)
local thumbX = trackX + scale(3) + thumb * (trackW - trackH)
draw.RoundedBox(diameter / 2, thumbX, (h - diameter) / 2, diameter, diameter, color_white)
elseif kind == "sound" and value then
mark(x - scale(6), h / 2, accent)
elseif scalar then
draw.SimpleText(scalarFit, labelFont, x, h / 2, muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end

if kind == "color" then
height = height + colorControls(group, key)
continue
end

row:SetText("")
row:SetFont(labelFont)
row:SetTextColor(transparent)
row:SetTooltip(title)

local function clearOtherSounds()
for otherKey, other in pairs(options) do
if otherKey ~= key and other.var_type == "sound"
and aphone:GetParameters(category, otherKey, false) then
aphone:ChangeParameters(category, otherKey, false, true)
end
end
end

function row:DoClick()
local value = aphone:GetParameters(category, key, setting.def)
if scalar then
local entry = self:Phone_AskTextEntry(tostring(value or ""), 64)
if IsValid(entry) then entry:SetNumeric(kind == "num") end
return
end
if kind == "sound" and not value then
clearOtherSounds()
end
aphone:ChangeParameters(category, key, not value)
end

if scalar then
function row:textEnd(value)
self:SetText("")
if kind == "num" then value = tonumber(value) end
if value ~= nil then aphone:ChangeParameters(category, key, value) end
end
end
end

group:SetTall(height + scale(7))
heading:SetVisible(height > 0)
group:SetVisible(height > 0)
end

local function button(parent, label, action, primary)
local control = vgui.Create("DButton", parent)
control:SetText("")
control:SetTooltip(label)
control.DoClick = action

function control:Paint(w, h)
local hovered = self:IsHovered()
local fill = primary and (hovered and accent or accentFill) or (hovered and line or soft)
local foreground = primary and (hovered and color_white or accent) or ink
draw.RoundedBox(h / 2, 0, 0, w, h, fill)
draw.SimpleText(label, labelFont, w / 2, h / 2, foreground, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
return control
end

local wallpaperList = vgui.Create("DScrollPanel", wallpapers)
wallpaperList:Dock(FILL)
wallpaperList:aphone_PaintScroll()

local grid = vgui.Create("DPanel", wallpaperList)
grid:Dock(TOP)
grid:SetPaintBackground(false)

local activeWallpaper = aphone.Clientside.GetSetting("Background")
local tiles, knownIDs = {}, {}

local function addWallpaper(id, customLabel, customMat)
if id and knownIDs[id] then return end
if id then knownIDs[id] = true end
local tile = vgui.Create("DButton", grid)
tile:SetText("")
tile:SetTooltip(customLabel or id or text.defaultWallpaper)
tiles[#tiles + 1] = tile

function tile:PerformLayout(w, h)
local edge = scale(2)
if w > edge * 2 and h > edge * 2 then
self.mask = aphone.GUI.RoundedBox(edge, edge, w - edge * 2, h - edge * 2, scale(11))
end
end

function tile:Paint(w, h)
local selected = id == activeWallpaper
draw.RoundedBox(scale(13), 0, 0, w, h, selected and accent or (self:IsHovered() and line or soft))
local picture = customMat
if not picture then
if id then
picture = aphone.GetImgurMat(id)
elseif aphone.GUI.GetFactionWallpaper then
picture = aphone.GUI.GetFactionWallpaper()
else
picture = defaultWallpaper
end
end
local imageW, imageH = 0, 0
if picture and not picture:IsError() then
imageW, imageH = picture:Width(), picture:Height()
end

if self.mask and imageW > 0 and imageH > 0 then
local cover = math.max(w / imageW, h / imageH)
local u = (1 - w / (imageW * cover)) / 2
local v = (1 - h / (imageH * cover)) / 2
aphone.Stencils.Start()
draw.NoTexture()
surface.SetDrawColor(color_white)
surface.DrawPoly(self.mask)
aphone.Stencils.AfterMask(false)
surface.SetDrawColor(color_white)
surface.SetMaterial(picture)
surface.DrawTexturedRectUV(0, 0, w, h, u, v, 1 - u, 1 - v)
aphone.Stencils.End()
elseif id then
draw.SimpleText("Y", iconFont, w / 2, h / 2, muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
if selected then
local x, y = w - scale(15), h - scale(15)
draw.RoundedBox(scale(10), x - scale(10), y - scale(10), scale(20), scale(20), accent)
mark(x, y, color_white)
end
end

function tile:DoClick()
activeWallpaper = activeWallpaper ~= id and id or nil
aphone.Clientside.SaveSetting("Background", activeWallpaper, true)
hook.Run("APhone_ChangedBackground")
end
end

function grid:PerformLayout(w)
local columns = landscape and 5 or 3
local gap = scale(8)
local width = math.floor((w - gap * (columns - 1)) / columns)
if width <= 0 then return end
local height = math.floor(width * 1.53)
for i, tile in ipairs(tiles) do
tile:SetSize(width, height)
tile:SetPos((i - 1) % columns * (width + gap), math.floor((i - 1) / columns) * (height + gap))
end
local total = math.ceil(#tiles / columns) * (height + gap) - gap
if self:GetTall() ~= total then self:SetTall(total) end
end

addWallpaper(nil, text.defaultWallpaper)
if aphone.GUI.GetWallpaperPresets then
for _, preset in ipairs(aphone.GUI.GetWallpaperPresets()) do
addWallpaper(preset.id, text[preset.labelKey] or preset.fallback, preset.mat)
end
end
if aphone.URLUpload then
for _, id in ipairs(aphone.backgrounds_imgur or {}) do addWallpaper(id) end
for _, id in ipairs(aphone.Clientside.GetSetting("userbg", {})) do addWallpaper(id) end

local addButton
local function openWallpaperEditor()
wallpaperList:SetVisible(false)
addButton:SetVisible(false)

local editor = vgui.Create("DPanel", wallpapers)
editor:Dock(TOP)
editor:SetTall(scale(132))
editor:DockPadding(scale(12, 12, 12, 11))

function editor:Paint(w, h)
panelCard(w, h, scale(16))
end

local field = vgui.Create("DButton", editor)
field:Dock(TOP)
field:SetTall(scale(40))
field:SetText(text.wallpaperID)
field:SetFont(labelFont)
field:SetTextColor(ink)
field:SetTooltip(text.wallpaperID)
field.value = ""

function field:Paint(w, h)
draw.RoundedBox(scale(11), 0, 0, w, h, self:IsHovered() and line or soft)
end

function field:DoClick()
self:Phone_AskTextEntry(self.value, 32)
end

function field:textEnd(value)
self.value = string.Trim(value)
self:SetText(self.value == "" and text.wallpaperID or self.value)
end

local feedback = vgui.Create("DLabel", editor)
feedback:Dock(TOP)
feedback:SetTall(scale(27))
feedback:SetFont(labelFont)
feedback:SetTextColor(danger)
feedback:SetText("")

local actions = vgui.Create("DPanel", editor)
actions:Dock(FILL)
actions:SetPaintBackground(false)

local function closeEditor()
editor:Remove()
addButton:SetVisible(true)
wallpaperList:SetVisible(true)
end

local cancel = button(actions, text.cancel, closeEditor)
local save = button(actions, text.add, function()
local id = field.value
if #id > 32 or not id:match("^[%w_]+$") then
feedback:SetText(text.invalidID)
return
end
if knownIDs[id] then
feedback:SetText(text.duplicate)
return
end
local backgrounds = aphone.Clientside.GetSetting("userbg", {})
backgrounds[#backgrounds + 1] = id
aphone.Clientside.SaveSetting("userbg", backgrounds)
addWallpaper(id)
closeEditor()
grid:InvalidateLayout(true)
grid:aphone_RemoveCursor()
end, true)

function actions:PerformLayout(w, h)
local gap = scale(7)
local width = (w - gap) / 2
cancel:SetSize(width, h)
save:SetSize(width, h)
save:SetPos(width + gap, 0)
end
editor:aphone_RemoveCursor()
end

addButton = vgui.Create("DButton", wallpapers)
addButton:SetZPos(-1)
addButton:Dock(TOP)
addButton:SetTall(scale(44))
addButton:DockMargin(0, 0, 0, scale(10))
addButton:SetText("")
addButton:SetTooltip(text.addWallpaper)
addButton.DoClick = openWallpaperEditor

function addButton:Paint(w, h)
local inset = scale(14)
draw.RoundedBox(scale(10), 0, 0, w, h, self:IsHovered() and soft or solid)
draw.SimpleText(text.addWallpaper, labelFont, inset, h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local x, y = w - inset, h / 2
surface.SetDrawColor(muted)
surface.DrawLine(x - scale(5), y - scale(4), x, y)
surface.DrawLine(x, y, x - scale(5), y + scale(4))
end
end

main:aphone_RemoveCursor()
end

function APP:Open2D(main, mainX, mainY)
self:Open(main, mainX, mainY, true)
end

aphone.RegisterApp(APP)

