-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_typography.lua

local UI, MRPUI = Paradox.UI, ParadoxMRP.UI
local styles = {

display = {"MRPTitle", 85, 700},
headline = {"MRPTitle", 59, 700},
heading = {"MRPAction", 43, 600},
action = {"MRPAction", 30, 600},
section = {"MRPAction", 24, 600},
number = {"MRPAction", 113, 600},
body = {"MRPText", 22, 500},
text18 = {"MRPText", 25, 500},
}

local scaled = {
f4Unit = {"action", 26}, f4Post = {"action", 23}, f4Long = {"action", 20},
f4Crest = {"heading", 30}, f4Title60 = {"display", 60},
f4Title46 = {"headline", 46}, f4Title40 = {"headline", 40},
}
local mono = {
meta = {"JetBrains Mono Medium", 22, 500, "JetBrainsMono-Medium"},
data = {"JetBrains Mono", 28, 700, "JetBrainsMono-Bold"},
}
local fonts, lastScale = {}



local faces = include((GM or GAMEMODE).FolderName .. "/gamemode/modules/ui/cl_glyphs.lua")
local atlas = Material("paradox_mrp/type/rework_v1.png", "smooth")
local controls = include((GM or GAMEMODE).FolderName .. "/gamemode/modules/ui/cl_control_glyphs.lua")
local controlAtlas = Material("paradox_mrp/type/controls_v1.png", "smooth")
local fallbackRoles = {caption16 = "body", actionInk = "action", footerKey = "meta", footerLabel = "body"}

local MAX_LAYOUT_CACHE = 512
local layouts, previousLayouts, layoutCount = {}, {}, 0

local function resetLayouts()
layouts, previousLayouts, layoutCount = {}, {}, 0
end

local function layout(text, role, centered)
local control = controls[role]
local variant = scaled[role]
local face = control or faces[variant and variant[1] or role]
local texture = control and controlAtlas or atlas

if not face or not isstring(text) or texture:IsError() or #text > 256 or not lastScale then return end

local centerInk = centered and role == "actionInk"
local cacheKey = centerInk and "centeredInk" or role
local cache = layouts[cacheKey]

if cache and cache[text] ~= nil then return cache[text] end

if layoutCount >= MAX_LAYOUT_CACHE then
previousLayouts, layouts, layoutCount = layouts, {}, 0
cache = nil
end

if not cache then
cache = {}
layouts[cacheKey] = cache
end

layoutCount = layoutCount + 1
local old = previousLayouts[cacheKey]

if old and old[text] ~= nil then
cache[text] = old[text]

return old[text]
end

cache[text] = false
local scale = variant and lastScale * variant[2] / face.size or lastScale
local large = scale > 1.2 or (variant and scale > 1)
local run = {baseline = face.baseline * scale, texture = texture}
local span = control and 1023 or 2047
local pen, previous = 0, nil

local origin = 0
if role == "data" then
local advance = (utf8.len(text) or 0) * face.size * 0.6
local rounded = math.ceil(advance * scale / 2 - 0.5)
origin = rounded / scale - (math.ceil(advance) + 1) / 2
elseif centerInk then

local left = layout(text, role, false)
if not left then return end
origin = (math.ceil(left.width / 2 - 0.5) - left.width / 2) / scale
end

local value = text:gsub("(%d+)e ", "%1ᵉ ")
for _, code in utf8.codes(value) do
local glyph = face.glyphs[code]
if not glyph then return end
local pairsForLeft = face.kern[previous]
if pairsForLeft then pen = pen + (pairsForLeft[code] or 0) end
if code ~= 32 then
local x = pen * face.size / face.units + origin
local w, h = glyph[4], glyph[5]
local u, v, factor
if large then
u, v, factor = glyph[8], glyph[9], 2
else
local phase = math.floor(x * 4 + 0.5)
u, v, factor = glyph[6] + phase % 4 * w, glyph[7], 1
x = math.floor(phase / 4)
end


local top = math.floor(glyph[3] * scale + 0.5)
local bottom = math.floor((glyph[3] + h) * scale + 0.5)
local baselineV = v - glyph[3] * factor
local texels = factor / scale

run[#run + 1] = {
math.floor((x + glyph[2]) * scale + 0.5), top,
math.floor(w * scale + 0.5), bottom - top,
(u - 0.5) / span, (baselineV + top * texels - 0.5) / span,
(u + factor * w - 0.5) / span, (baselineV + bottom * texels - 0.5) / span,
}
end
pen, previous = pen + glyph[1], code
end
run.width = pen * face.size * scale / face.units
cache[text] = run
return run
end

local function paintRun(run, x, y, color, ax)
x = math.floor(x - run.width * (ax or 0) * 0.5 + 0.5)
y = math.floor(y + run.baseline + 0.5)
surface.SetMaterial(run.texture)
surface.SetDrawColor(color)
for i = 1, #run do
local g = run[i]
surface.DrawTexturedRectUV(x + g[1], y + g[2], g[3], g[4], g[5], g[6], g[7], g[8])
end
end

function MRPUI.TextWidth(text, role)
local run = layout(text, role)
if run then return math.ceil(run.width) end
surface.SetFont(MRPUI.Font(role))
return (surface.GetTextSize(text))
end

function MRPUI.DrawText(text, role, x, y, color, ax, ay)
local run = ay == TEXT_ALIGN_CENTER and layout(text, role, ax == TEXT_ALIGN_CENTER)
if run then
paintRun(run, x, y, color, ax)
return
end
draw.SimpleText(text, MRPUI.Font(role), x, y, color, ax, ay)
end


function MRPUI.StyleLabel(label, role, alignment)
if not faces[role] or (alignment ~= 4 and alignment ~= 6) then return end
label.Paint = function(self, w, h)
local run = layout(self:GetText(), role)
if not run or run.width > w then return end
local right = alignment == 6
paintRun(run, right and w or 0, h * 0.5 - lastScale, self:GetTextColor(), right and 2 or 0)
return true
end
end

local function register(role, style, scale)
local filename = (style[4] or style[1]) .. ".ttf"
if not file.Exists("resource/fonts/" .. filename, "GAME") then
fonts[role] = nil
return
end

local name = "MilitaryRP.Rework." .. role
surface.CreateFont(name, {
font = system.IsWindows() and style[1] or filename,
size = math.Clamp(math.floor(style[2] * scale + 0.5), 1, 255),
weight = style[3],
extended = true,
antialias = true,
})
fonts[role] = name
end

function MRPUI.ConfigureFonts(scale)
if lastScale == scale then return end
lastScale = scale
resetLayouts()
for role, style in pairs(styles) do register(role, style, scale) end
for role, variant in pairs(scaled) do
local base = variant[1]
register(role, styles[base], scale * variant[2] / faces[base].size)
end

for role, style in pairs(mono) do
if UI.Options.scale == scale then
fonts[role] = nil
else
register(role, style, scale)
end
end
end

function MRPUI.Font(role)
role = fallbackRoles[role] or role
return fonts[role] or UI.GetFont(role)
end



function MRPUI.MetaCaption(text)
local run = layout(text, "meta")
if run then
return function(x, y, color) paintRun(run, x, y, color, 0) end, math.ceil(run.width)
end
local font = MRPUI.Font("meta")
surface.SetFont(font)
local width, height = surface.GetTextSize(text)
local cell = surface.GetTextSize("0")
local count = utf8.len(text) or 0
local advance = 8.4 * lastScale
local runs = {}
if count > 0 and width == cell * count and advance >= cell then
local first, offset, correction = 1, 0, 0
local i = 0
for nextByte in utf8.codes(text) do
local x = math.floor(i * advance + 0.5)
if x - i * cell ~= correction then
runs[#runs + 1] = {offset, text:sub(first, nextByte - 1)}
first, offset, correction = nextByte, x, x - i * cell
end
i = i + 1
end
runs[#runs + 1] = {offset, text:sub(first)}
width = math.floor(count * advance + 0.5)
else
runs[1] = {0, text}
end

local function paint(x, y, color)
surface.SetFont(font)
surface.SetTextColor(color.r, color.g, color.b, color.a)
local top = math.ceil(y - height * 0.5)
for _, segment in ipairs(runs) do
surface.SetTextPos(math.ceil(x) + segment[1], top)
surface.DrawText(segment[2])
end
end

return paint, width
end

