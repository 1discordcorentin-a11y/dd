-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_icons.lua

local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local G = include((GM or GAMEMODE).FolderName .. "/gamemode/modules/ui/cl_icon_glyphs.lua")
local filename = "MRPReworkIcons.ttf"
local available = file.Exists("resource/fonts/" .. filename, "GAME")
local fonts = {}
local aliases = {
close = G.Close, search = G.Search, chevron_down = G.Down, chevron_up = G.Up,
chevron_left = G.Back, chevron_right = G.Next, check = G.Check, more_horizontal = G.More,
volume = G.Audio, mute = G.Mute, user = G.Profile, group = G.Profile,
bag = G.Loadout, briefcase = G.Loadout, shield = G.Shield, star = G.Star, flag = G.Flag,
warning = G.Alert, error = G.Alert, refresh = G.Rotate, filter = G.Filter, box = G.Box,
wifi = G.Signal, clock = G.Clock, pin = G.Location, info = G.Info, lock = G.Lock,
plus = G.Plus, crosshair = G.Focus, copy = G.Copy, headphones = G.Headset, logout = G.Exit,
forward = G.Forward, back = G.Back,
}
local extra = {
regiment = "shield", rank = "chevron_up", medic = "plus", truck = "car",
energy = "power", zoom = "search", radio = "microphone", enter = "forward",
advance = "forward", leave = "logout", rotate = "refresh",
}
aliases.regiment, aliases.rank, aliases.medic, aliases.truck = G.Regiment, G.Rank, G.Cross, G.Truck
aliases.energy, aliases.zoom, aliases.radio = G.Energy, G.Zoom, G.Radio
aliases.enter, aliases.advance, aliases.leave, aliases.rotate = G.Enter, G.Advance, G.Leave, G.Rotate

local function font(size)
if fonts[size] then return fonts[size] end
local id = "MilitaryRP.ReworkIcons." .. size
surface.CreateFont(id, {
font = system.IsWindows() and "MRP Rework Icons" or filename,
size = size, weight = 400, antialias = true, extended = true,
})
fonts[size] = id
return id
end



local checked = false
local function canRender()
if not available or checked then return available end
checked = true
surface.SetFont(font(24))
available = surface.GetTextSize(G.Close) == 24 and surface.GetTextSize(G.Forward) == 24
return available
end


if UI.Icon ~= MRPUI.Icon then MRPUI.BaseIcon = UI.Icon end
function MRPUI.Icon(name, x, y, size, color)
local glyph = aliases[name]
if not glyph or UI.GetSkinName() ~= "MilitaryRP" or not canRender() then
return MRPUI.BaseIcon(extra[name] or name, x, y, size, color)
end
size = math.Clamp(math.floor(size + 0.5), 8, 96)
return draw.SimpleText(glyph, font(size), math.floor(x + 0.5), math.floor(y + 0.5),
color or UI.Theme.colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
UI.Icon = MRPUI.Icon

local subjects = {contact = G.ToastContact, sector = G.ToastSector, access = G.ToastAccess, payment = G.ToastPayment}
local symbols = {info = "info", success = "check", warning = "warning", danger = "error"}
local illustrations = {voice = "microphone", undo = "rotate"}
local left = MRPUI.ThemeSwatch("raised", 248, 0, 1, 2)
local right = MRPUI.ThemeSwatch("input", 232, 0, -1, -2)
local edge = Color(0, 0, 0)
function MRPUI.DrawToastSurface(x, y, w, h, alpha)
local border = UI.Theme.colors.border
left.a, right.a = math.floor(248 * alpha), math.floor(232 * alpha)
edge.r, edge.g, edge.b, edge.a = border.r, border.g, border.b, math.floor(border.a * alpha)
UI.Renderer.Gradient(x, y, w, h, 0, left, right, false)
UI.Renderer.Outline(x, y, w, h, 0, edge, 1)
end

local function paintToast(panel, w, h)
local S, colors = UI.Scale, UI.Theme.colors
local size = math.Clamp(S(32), 8, 96)
local x, y = S(18), math.floor((h - size) / 2)
MRPUI.DrawToastSurface(0, 0, w, h, 1)
if panel.mrpLayers then
local face = font(size)
for _, layer in ipairs(panel.mrpLayers) do
draw.SimpleText(layer[1], face, x, y, layer[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
elseif panel.icon and not panel.icon:IsError() then
UI.Renderer.Texture(x, y, size, size, 0, color_white, panel.icon)
else
local icon = panel.mrpIcon or symbols[panel.kind]
UI.Icon(icon, x + S(3), y + S(3), S(26), colors[panel.kind])
end
end

function MRPUI.Toast(kind, title, message, duration, illustration)
local panel = UI.Toast(kind, title, message, duration, illustration)
if not IsValid(panel) or UI.GetSkinName() ~= "MilitaryRP" then return panel end
panel.mrpIcon = illustrations[illustration]
panel.mrpLayers = canRender() and subjects[illustration]
panel.Paint = paintToast
if panel.title then MRPUI.StyleLabel(panel.title, "action", 4) end
if panel.body then MRPUI.StyleLabel(panel.body, "body", 4) end
return panel
end

