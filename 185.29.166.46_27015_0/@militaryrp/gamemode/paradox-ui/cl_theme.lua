-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_theme.lua
Paradox.UI = Paradox.UI or {}
local UI = Paradox.UI

UI.Options = UI.Options or {}
UI.Options.blur = true
UI.Options.noise = true
UI.Options.reducedMotion = false
UI.Options.scale = UI.Options.scale or 1

local firstlight = {
canvas = Color(12, 13, 14),
surface = Color(25, 27, 30),
raised = Color(38, 41, 45),
text = Color(241, 240, 234),
white = Color(255, 255, 255),
muted = Color(179, 181, 182),
line = Color(98, 105, 110),
gold = Color(222, 197, 139),
goldHover = Color(242, 219, 170),
danger = Color(237, 143, 131),
success = Color(165, 197, 172),
info = Color(155, 181, 204),
warning = Color(231, 197, 114),
disabled = Color(104, 109, 112),
window = Color(11, 20, 35, 224),
popup = Color(15, 24, 37),
glass = Color(19, 22, 26, 168),
border = Color(235, 240, 255, 46),
input = Color(4, 5, 6, 59),
hover = Color(255, 255, 255, 20),
pressed = Color(4, 5, 6, 59),
selected = Color(222, 197, 139, 36),
rowSelected = Color(222, 197, 139, 64),
card = Color(22, 29, 36, 97),
rowSurface = Color(25, 35, 48, 184),
grid = Color(255, 255, 255, 36),
tableBorder = Color(255, 255, 255, 31),
divider = Color(255, 255, 255, 17),
blueLight = Color(155, 181, 204, 61),
goldLight = Color(222, 197, 139, 41),
transparent = Color(0, 0, 0, 0),
}
firstlight.onGold = Color(12, 13, 14)
firstlight.goldDown = Color(222, 197, 139)
firstlight.dangerHover = Color(237, 143, 131)
firstlight.armour = Color(155, 181, 204)


local endpoints = {
controlTop = "glass", controlBot = "glass",
controlHoverTop = "hover", controlHoverBot = "hover",
controlPressedTop = "pressed", controlPressedBot = "pressed",
dangerTop = "danger", dangerBot = "danger",
disabledTop = "disabled", disabledBot = "disabled",
goldBot = "gold", goldDownBot = "goldDown", goldHoverBot = "goldHover",
inputTop = "input", inputBot = "input", rowAlt = "transparent",
rowHoverTop = "hover", rowHoverBot = "hover",
selectedTop = "selected", selectedBot = "selected",
surfaceTop = "surface", surfaceBot = "surface", topSpecular = "transparent",
focus = "goldHover", errorTint = "input"
}

local tactical = {
canvas = Color(16, 20, 25), surface = Color(23, 30, 37), raised = Color(32, 42, 52),
text = Color(242, 246, 249), muted = Color(175, 191, 204), disabled = Color(125, 141, 154),
line = Color(82, 99, 113), border = Color(48, 61, 72), onGold = Color(16, 20, 25),
window = Color(16, 22, 29, 236), popup = Color(23, 30, 37), glass = Color(23, 30, 37, 220),
input = Color(17, 24, 32), hover = Color(43, 56, 68), pressed = Color(16, 20, 25),
card = Color(23, 30, 37, 230), rowSurface = Color(32, 42, 52),
grid = Color(48, 61, 72), tableBorder = Color(48, 61, 72), divider = Color(48, 61, 72),
success = Color(87, 220, 171), warning = Color(255, 202, 100), info = Color(154, 204, 248),
danger = Color(255, 86, 142), errorTint = Color(68, 31, 49),
dangerTop = Color(181, 67, 56), dangerBot = Color(150, 46, 40), dangerHover = Color(201, 74, 62),
controlTop = Color(38, 50, 61), controlBot = Color(28, 37, 46), controlHoverBot = Color(35, 46, 57),
disabledTop = Color(32, 42, 52), disabledBot = Color(30, 39, 48),
rowAlt = Color(255, 255, 255, 4), surfaceBot = Color(20, 27, 34)
}


local palettes = {
firstlight = firstlight,
blue = {
armour = Color(154, 204, 248),
gold = Color(85, 173, 255), goldHover = Color(134, 201, 255), goldDown = Color(68, 149, 228),
goldBot = Color(73, 158, 238), goldHoverBot = Color(121, 193, 255), goldDownBot = Color(59, 140, 212),
focus = Color(180, 221, 255), selected = Color(25, 51, 74), selectedBot = Color(23, 42, 58),
rowSelected = Color(85, 173, 255, 44), goldLight = Color(85, 173, 255, 41),
blueLight = Color(85, 173, 255, 61)
},
green = {
armour = Color(205, 233, 173),
gold = Color(196, 223, 153), goldHover = Color(216, 239, 175), goldDown = Color(157, 190, 110),
goldBot = Color(179, 215, 124), goldHoverBot = Color(204, 231, 162), goldDownBot = Color(143, 177, 95),
focus = Color(229, 248, 199), selected = Color(61, 82, 46), selectedBot = Color(41, 54, 35),
rowSelected = Color(196, 223, 153, 44), goldLight = Color(196, 223, 153, 41),
blueLight = Color(196, 223, 153, 61)
}
}

UI.Theme = UI.Theme or {colors = {}, radius = {}, fonts = {}}
UI.Theme.colors = UI.Theme.colors or {}
UI.Theme.radius = UI.Theme.radius or {}
UI.Theme.fonts = UI.Theme.fonts or {}
local colors = UI.Theme.colors
local radius = UI.Theme.radius
local activePalette
UI.SkinName = UI.SkinName or "Paradox"
UI.ThemeRevision = UI.ThemeRevision or 0

function UI.GetSkinName()
return UI.SkinName
end

function UI.SetSkin(name)
assert(isstring(name) and derma.GetNamedSkin(name), "Unknown Derma skin: " .. tostring(name))
local previous = UI.SkinName

if name == previous then return end

UI.SkinName = name
hook.Run("Paradox.UISkinChanged", name, previous)
end

function UI.GetActivePalette()
return activePalette
end

function UI.IsTactical()
return activePalette ~= "firstlight" and not (UI.IsCarbon and UI.IsCarbon())
end

local function setColor(key, value)
local target = colors[key]

if not target then
colors[key] = Color(value.r, value.g, value.b, value.a)

return
end

target.r, target.g, target.b, target.a = value.r, value.g, value.b, value.a
end

local function applyPalette(name)
local accent = palettes[name]
local classic = name == "firstlight"
local base = classic and firstlight or tactical
activePalette = name
radius.window, radius.card, radius.media = classic and 20 or 4, classic and 12 or 4, classic and 12 or 2
radius.control, radius.checkbox = classic and 8 or 2, classic and 6 or 2

for key, value in pairs(firstlight) do
setColor(key, accent[key] or base[key] or value)
end

for key, source in pairs(endpoints) do
setColor(key, accent[key] or base[key] or colors[source])
end
end

function UI.SetPalette(overrides)
if isstring(overrides) and palettes[overrides] then
applyPalette(overrides)
elseif istable(overrides) then
for key, value in pairs(overrides) do
if colors[key] and IsColor(value) then setColor(key, value) end
end

for key, source in pairs(endpoints) do
if IsColor(overrides[source]) and not IsColor(overrides[key]) then
setColor(key, colors[source])
end
end
else
return false
end

UI.ThemeRevision = UI.ThemeRevision + 1
derma.RefreshSkins()
hook.Run("Paradox.UIPaletteChanged", activePalette)
hook.Run("Paradox.UIThemeChanged", activePalette)

return true
end

applyPalette("blue")


local fontStyles = {
display = {"Barlow Condensed", 64, 700, 1.349},
heading = {"Barlow Condensed SemiBold", 32, 600, 1.349},
action = {"Barlow Condensed SemiBold", 22, 600, 1.349},
section = {"Barlow Condensed SemiBold", 18, 600, 1.349},
headline = {"Barlow Condensed", 44, 700, 1.349},
number = {"Barlow Condensed SemiBold", 84, 600, 1.349},
data = {"JetBrains Mono", 18, 700, 1.565},
meta = {"JetBrains Mono Medium", 14, 500, 1.565},
body = {"Manrope Medium", 16, 500},
label = {"Manrope Medium", 12, 500},
body14 = {"Manrope", 14, 400},
label14 = {"Manrope Medium", 14, 500},
meta12 = {"Manrope", 12, 400},
metaStrong12 = {"Manrope Medium", 12, 500},
text18 = {"Manrope Medium", 18, 500},
title = {"Manrope SemiBold", 20, 600},
caption16 = {"Manrope Medium", 16, 500}
}
local fontAliases = {button = "label14", caption = "meta12", title20 = "title"}

UI.InstallThemeUtilities(UI)

local function createFonts()
for role, style in pairs(fontStyles) do
local name = "Paradox.UI." .. role
UI.Theme.fonts[role] = name
surface.CreateFont(name, {
font = style[1],
size = UI.Scale(style[2] * (style[4] or 1.366)),
weight = style[3],
extended = true,
antialias = true
})
end
end

function UI.GetFont(role)
local font = UI.Theme.fonts[fontAliases[role] or role]

if not font then error("Unknown Paradox font: " .. tostring(role), 2) end

return font
end

function UI.SetScale(value)
value = math.Clamp(value, 0.75, 1.5)

if value == UI.Options.scale then return value end

UI.Options.scale = value
createFonts()
hook.Run("Paradox.UIScaleChanged", value)

return value
end

createFonts()

