-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_theme_utils.lua
Paradox.UI = Paradox.UI or {}


local iconNames = {
"plus", "close", "chevron_down", "chevron_right", "back", "forward", "search", "check",
"folder", "file", "grip", "refresh", "model", "star", "link", "globe", "minus", "chevron_up",
"chevron_left", "arrow_up", "arrow_down", "menu", "more_horizontal", "settings", "user", "group",
"home", "lock", "unlock", "key", "eye", "eye_off", "trash", "edit", "copy", "paste", "save",
"download", "upload", "logout", "login", "power", "info", "help", "warning", "error", "clock",
"calendar", "heart", "shield", "briefcase", "wallet", "money", "bag", "box", "door", "car", "gun",
"tool", "wrench", "hammer", "brick", "material", "palette", "color_picker", "flag", "map", "pin",
"crosshair", "microphone", "volume", "mute", "headphones", "chat", "bell", "mail", "phone",
"keyboard", "mouse", "controller", "monitor", "camera", "image", "film", "music", "play", "pause",
"stop", "rewind", "fast_forward", "repeat", "equalizer", "wifi", "network", "server", "database",
"external_link", "filter", "sort", "grid", "list", "fullscreen", "minimize", "maximize", "resize",
"undo", "redo", "drag", "loading", "more_vertical", "sliders", "select_all",
}
local icons = {}
for index, name in ipairs(iconNames) do
icons[name] = utf8.char(0xDFFF + index)
end

local iconMaterialPaths = {
paragon_logo = "paradoxrp/firstlight/paragon/logo.png",
paragon_bans = "paradoxrp/firstlight/paragon/bans.png",
paragon_armory = "paradoxrp/firstlight/paragon/armory.png",
paragon_points = "paradoxrp/firstlight/paragon/points.png",
}
local iconMaterials = {}
for name, path in pairs(iconMaterialPaths) do
icons[name] = name
if isfunction(Material) then
iconMaterials[name] = Material(path, "smooth mips")
end
end

local iconFonts = {}
function Paradox.UI.InstallThemeUtilities(UI)
UI.Icons = icons

function UI.Scale(value)
return math.floor(value * UI.Options.scale + 0.5)
end

local function SampleColor(transition, now)
local fraction = transition.duration > 0 and math.Clamp((now - transition.started) / transition.duration, 0, 1) or 1
local color, target = transition.color, transition.target
color.r = transition.fromR + (target.r - transition.fromR) * fraction
color.g = transition.fromG + (target.g - transition.fromG) * fraction
color.b = transition.fromB + (target.b - transition.fromB) * fraction
color.a = transition.fromA + (target.a - transition.fromA) * fraction
end

function UI.TransitionColor(panel, key, target, duration)
local transitions = panel.paradoxColorTransitions
if not transitions or panel.paradoxThemeRevision ~= UI.ThemeRevision then
transitions = {}
panel.paradoxColorTransitions = transitions
panel.paradoxThemeRevision = UI.ThemeRevision
end
local transition, now = transitions[key], SysTime()
if not transition then
transition = {
color = Color(target.r, target.g, target.b, target.a), target = target,
fromR = target.r, fromG = target.g, fromB = target.b, fromA = target.a, started = now, duration = 0,
}
transitions[key] = transition
else
SampleColor(transition, now)
end
if transition.target ~= target then
local color = transition.color
transition.fromR, transition.fromG, transition.fromB, transition.fromA = color.r, color.g, color.b, color.a
transition.target, transition.started, transition.duration = target, now, duration
end
if UI.Options.reducedMotion then transition.duration = 0 end
SampleColor(transition, now)
return transition.color
end

function UI.Icon(name, x, y, size, color)
local glyph = icons[name]

if not glyph then error("Unknown Paradox icon: " .. tostring(name), 2) end

size = math.Clamp(math.floor(size + 0.5), 8, 96)

local mat = iconMaterials[name]

if mat and (not isfunction(mat.IsError) or not mat:IsError())
and surface and surface.SetMaterial and surface.DrawTexturedRect then
local c = color or UI.Theme.colors.text
surface.SetDrawColor(c.r, c.g, c.b, c.a or 255)
surface.SetMaterial(mat)
surface.DrawTexturedRect(x, y, size, size)

return size, size
end

if iconMaterialPaths[name] then
return 0, 0
end

local font = iconFonts[size]

if not font then
font = "Paradox.UI.Icon." .. size
iconFonts[size] = font
surface.CreateFont(font, {
font = "Paradox Icons",
size = size,
weight = 500,
antialias = true,
extended = true,
})
end

return draw.SimpleText(glyph, font, x, y, color or UI.Theme.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

function UI.State(panel)
if not panel:IsEnabled() then return "disabled" end
if panel.Depressed or (panel.IsDown and panel:IsDown()) then return "pressed" end
if panel.m_bSelected or (panel.IsSelected and panel:IsSelected()) or (panel.GetToggle and panel:GetToggle()) then
return "selected"
end
if panel.HasFocus and panel:HasFocus() then return "focus" end
if panel.Hovered then return "hover" end
return "default"
end
end

