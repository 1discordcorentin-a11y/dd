-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_rndx.lua
function Paradox.UI.InstallRenderer(UI, prefix)
local RNDX = assert(Paradox.RNDX, "Paradox.RNDX must load before the Firstlight renderer")
local Renderer = {}
UI.Renderer = Renderer

local lightMaterial = Material("paradoxrp/firstlight/surface-light.png", "smooth")
local grainMaterial = Material("paradoxrp/firstlight/grain.png", "smooth noclamp")
local whiteMaterial = Material("vgui/white")
local grainColor = Color(255, 255, 255, 16)
local defaultGlass = {}
local blurFrames = setmetatable({}, {__mode = "k"})
local grainQuads = setmetatable({}, {__mode = "k"})
local maskCache = setmetatable({}, {__mode = "k"})
local masks = {}
local textureMask, gradientMask = {}, {}
local ROUNDED_VERTEX_COUNT = 36
local RECT_VERTEX_COUNT = 4
local GRAIN_TILE_SIZE = 128

local function clearAllBlurFrames()
for panel in pairs(blurFrames) do
blurFrames[panel] = nil
end
end

if hook and isfunction(hook.Add) then
hook.Add(prefix .. ".UIThemeChanged", prefix .. ".UI.Renderer.Theme", clearAllBlurFrames)
end

local function drawable(w, h, color)
return w > 0 and h > 0 and color.a > 0
end

function Renderer.Rect(x, y, w, h, radius, color)
if not drawable(w, h, color) then return end

if radius == 0 and surface and surface.DrawRect then
surface.SetDrawColor(color)
surface.DrawRect(x, y, w, h)

return
end

RNDX.Rect(x, y, w, h):Rad(radius):Color(color):Draw()
end

function Renderer.Outline(x, y, w, h, radius, color, thickness)
if not drawable(w, h, color) then return end

if radius == 0 and surface and surface.DrawOutlinedRect then
surface.SetDrawColor(color)
surface.DrawOutlinedRect(x, y, w, h, thickness or 1)

return
end

RNDX.Rect(x, y, w, h):Rad(radius):Color(color):Outline(thickness or 1):Draw()
end

function Renderer.Shadow(x, y, w, h, radius, color, blur, spread, offsetX, offsetY)
if not drawable(w, h, color) then return end
RNDX.Rect(x, y, w, h):Rad(radius):Color(color):Shadow(blur, spread, offsetX, offsetY):Draw()
end

local cornerCos, cornerSin = {}, {}
for corner = 0, 3 do
local baseIndex = corner * 9
for step = 0, 8 do
local angle = math.rad(-90 + corner * 90 + step * 90 / 8)
cornerCos[baseIndex + step + 1] = math.cos(angle)
cornerSin[baseIndex + step + 1] = math.sin(angle)
end
end

local function setVertex(vertices, i, x, y)
local vertex = vertices[i]

if vertex then
vertex.x, vertex.y = x, y
else
vertices[i] = {x = x, y = y}
end
end

local function polygon(owner, x, y, w, h, radius)
radius = math.max(0, math.min(radius, w * 0.5, h * 0.5))
local cached = maskCache[owner]

if cached and cached.w == w and cached.h == h and cached.radius == radius then
local dx, dy = x - cached.x, y - cached.y

if dx ~= 0 or dy ~= 0 then
for _, vertex in ipairs(cached.vertices) do
vertex.x, vertex.y = vertex.x + dx, vertex.y + dy
end

cached.x, cached.y = x, y
end

return cached
end

if not cached then
cached = {vertices = {}}
maskCache[owner] = cached
end

cached.x, cached.y, cached.w, cached.h, cached.radius = x, y, w, h, radius
local vertices = cached.vertices
local count = ROUNDED_VERTEX_COUNT

if radius == 0 then
setVertex(vertices, 1, x, y)
setVertex(vertices, 2, x + w, y)
setVertex(vertices, 3, x + w, y + h)
setVertex(vertices, 4, x, y + h)
count = RECT_VERTEX_COUNT
else
for corner = 0, 3 do
local cx = corner < 2 and (x + w - radius) or (x + radius)
local cy = (corner == 0 or corner == 3) and (y + radius) or (y + h - radius)
local baseIndex = corner * 9

for step = 1, 9 do
local idx = baseIndex + step
setVertex(vertices, idx, cx + cornerCos[idx] * radius, cy + cornerSin[idx] * radius)
end
end
end

for i = #vertices, count + 1, -1 do
vertices[i] = nil
end

return cached
end

local function stamp(entry)
render.OverrideColorWriteEnable(true, false)
render.OverrideAlphaWriteEnable(true, false)
draw.NoTexture()
surface.SetDrawColor(255, 255, 255, 255)
surface.DrawPoly(entry.vertices)
render.OverrideAlphaWriteEnable(false)
render.OverrideColorWriteEnable(false)
end

local function beginMask(owner, x, y, w, h, radius)
local entry = polygon(owner, x, y, w, h, radius)
local depth = #masks
if depth == 0 then
render.ClearStencil()
render.SetStencilEnable(true)
render.SetStencilWriteMask(255)
render.SetStencilTestMask(255)
render.SetStencilFailOperation(STENCILOPERATION_KEEP)
render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
end
render.SetStencilReferenceValue(depth)
render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
render.SetStencilPassOperation(STENCILOPERATION_INCRSAT)
stamp(entry)
entry.active, entry.owner = true, owner
masks[depth + 1] = entry
render.SetStencilReferenceValue(depth + 1)
render.SetStencilPassOperation(STENCILOPERATION_KEEP)
end

function Renderer.BeginMask(panel, w, h, radius)
beginMask(panel, 0, 0, w, h, radius)
end

function Renderer.EndMask(panel)
local depth = #masks
local entry = masks[depth]
assert(entry and entry.owner == panel, "Rounded masks must end in reverse begin order")
render.SetStencilReferenceValue(depth)
render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
render.SetStencilPassOperation(STENCILOPERATION_DECRSAT)
stamp(entry)
masks[depth] = nil
entry.active, entry.owner = false, nil
render.SetStencilPassOperation(STENCILOPERATION_KEEP)
render.SetStencilReferenceValue(depth - 1)
if depth == 1 then
render.SetStencilEnable(false)
render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
end
end

function Renderer.Texture(x, y, w, h, radius, color, material, u0, v0, u1, v1)
if not drawable(w, h, color) then return end

if radius ~= 0 and u0 == nil then
RNDX.Rect(x, y, w, h):Rad(radius):Color(color):Material(material):Draw()

return
end

if radius ~= 0 then beginMask(textureMask, x, y, w, h, radius) end

surface.SetDrawColor(color)
surface.SetMaterial(material)

if u0 == nil then
surface.DrawTexturedRect(x, y, w, h)
else
surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

if radius ~= 0 then Renderer.EndMask(textureMask) end
end

local gradientPosition = Vector()
local borderTopBuf, borderBotBuf = Color(255, 255, 255, 255), Color(255, 255, 255, 255)
local innerTopBuf, innerBotBuf = Color(255, 255, 255, 38), Color(255, 255, 255, 0)

local function gradientVertex(x, y, u, v, color, alpha)
gradientPosition:SetUnpacked(x, y, 0)
mesh.Position(gradientPosition)
if mesh.TexCoord then mesh.TexCoord(0, u, v) end
mesh.Color(color.r, color.g, color.b, color.a * alpha)
mesh.AdvanceVertex()
end

local function gradientOffset(first, last, panel)
if first.r == last.r and first.g == last.g and first.b == last.b and first.a == last.a then return end

if not (mesh and mesh.Begin and mesh.End and mesh.Position
and mesh.Color and mesh.AdvanceVertex and render and render.SetMaterial) then
return
end

if panel and panel.LocalToScreen then
return panel:LocalToScreen(0, 0)
end

if not (surface and surface.GetPanelPaintState) then return end

local state = surface.GetPanelPaintState()

if state and state.translate_x and state.translate_y then
return state.translate_x, state.translate_y
end
end

local function gradientQuad(sx, sy, rw, rh, first, last, vertical, alpha)
gradientVertex(sx, sy, 0, 0, first, alpha)
gradientVertex(sx + rw, sy, 1, 0, vertical and first or last, alpha)
gradientVertex(sx + rw, sy + rh, 1, 1, last, alpha)
gradientVertex(sx, sy + rh, 0, 1, vertical and last or first, alpha)
end

local function drawGradient(tx, ty, mat, x, y, w, h, first, last, vertical, stroke)

local sx, sy = x + tx, y + ty
local alpha = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
local hollow = stroke and w > 2 * stroke and h > 2 * stroke
render.SetMaterial(mat)
mesh.Begin(MATERIAL_QUADS, hollow and 4 or 1)

if hollow then

gradientQuad(sx, sy, w, stroke, first, first, true, alpha)
gradientQuad(sx, sy + h - stroke, w, stroke, last, last, true, alpha)
gradientQuad(sx, sy + stroke, stroke, h - 2 * stroke, first, last, true, alpha)
gradientQuad(sx + w - stroke, sy + stroke, stroke, h - 2 * stroke, first, last, true, alpha)
else
gradientQuad(sx, sy, w, h, first, last, vertical, alpha)
end

mesh.End()
end

function Renderer.Gradient(x, y, w, h, radius, first, last, vertical, panel)
if w <= 0 or h <= 0 or (first.a == 0 and last.a == 0) then return end

local tx, ty = gradientOffset(first, last, panel)

if not tx then
return Renderer.Rect(x, y, w, h, radius, first.a > 0 and first or last)
end

if radius == 0 then
return drawGradient(tx, ty, whiteMaterial, x, y, w, h, first, last, vertical)
end

local rect = RNDX.Rect(x, y, w, h):Rad(radius)

if rect.GetMaterial and rect.ManualColor and mesh.TexCoord then
local mat, rx, ry, rw, rh = rect:ManualColor():GetMaterial()

return drawGradient(tx, ty, mat, rx, ry, rw, rh, first, last, vertical)
end

beginMask(gradientMask, x, y, w, h, radius)
drawGradient(tx, ty, whiteMaterial, x, y, w, h, first, last, vertical)
Renderer.EndMask(gradientMask)
end

function Renderer.GradientOutline(x, y, w, h, radius, topCol, botCol, thickness, panel)
if w <= 0 or h <= 0 or (topCol.a == 0 and botCol.a == 0) then return end

thickness = thickness or 1

if thickness <= 0 then return end

local tx, ty = gradientOffset(topCol, botCol, panel)

if not tx then
return Renderer.Outline(x, y, w, h, radius, topCol.a > 0 and topCol or botCol, thickness)
end

if radius == 0 then
return drawGradient(tx, ty, whiteMaterial, x, y, w, h, topCol, botCol, true, thickness)
end

local rect = RNDX.Rect(x, y, w, h):Rad(radius):Outline(thickness)

if rect.GetMaterial and rect.ManualColor and mesh.TexCoord then
local mat, rx, ry, rw, rh = rect:ManualColor():GetMaterial()

return drawGradient(tx, ty, mat, rx, ry, rw, rh, topCol, botCol, true)
end

Renderer.Outline(x, y, w, h, radius, topCol, thickness)
end

local function grain(panel, w, h, radius)
local quad = grainQuads[panel]

if not quad then
local u, v = w / GRAIN_TILE_SIZE, h / GRAIN_TILE_SIZE
quad = {
{x = 0, y = 0, u = 0, v = 0},
{x = w, y = 0, u = u, v = 0},
{x = w, y = h, u = u, v = v},
{x = 0, y = h, u = 0, v = v},
}
grainQuads[panel] = quad
elseif quad[3].x ~= w or quad[3].y ~= h then

local u, v = w / GRAIN_TILE_SIZE, h / GRAIN_TILE_SIZE
quad[2].x, quad[2].u = w, u
quad[3].x, quad[3].y, quad[3].u, quad[3].v = w, h, u, v
quad[4].y, quad[4].v = h, v
end

beginMask(quad, 0, 0, w, h, radius)
render.PushFilterMag(TEXFILTER.POINT)
render.PushFilterMin(TEXFILTER.POINT)
surface.SetDrawColor(grainColor)
surface.SetMaterial(grainMaterial)

surface.DrawPoly(quad)
render.PopFilterMin()
render.PopFilterMag()
Renderer.EndMask(quad)
end

function Renderer.CarbonGradient(x, y, w, h, radius, topCol, botCol, borderCol, topSpec, panel)
if w <= 0 or h <= 0 then return end

local hasOffset = (panel and panel.LocalToScreen) or (surface and surface.GetPanelPaintState)

if topCol ~= botCol and mesh and mesh.Begin and hasOffset then
Renderer.Gradient(x, y, w, h, radius, topCol, botCol, true, panel)
else
Renderer.Rect(x, y, w, h, radius, topCol)
end

if topSpec and topSpec.a > 0 and w > 4 and h > 4 then
innerTopBuf.r, innerTopBuf.g, innerTopBuf.b = topSpec.r, topSpec.g, topSpec.b
innerTopBuf.a = math.min(255, math.floor(topSpec.a * 1.65 + 0.5))
Renderer.GradientOutline(
x + 1, y + 1, w - 2, h - 2, math.max(0, radius - 1), innerTopBuf, innerBotBuf, 1, panel
)
end

if borderCol and borderCol.a > 0 then
if topSpec and topSpec.a > 0 then
borderTopBuf.r, borderTopBuf.g, borderTopBuf.b = borderCol.r, borderCol.g, borderCol.b
borderTopBuf.a = math.min(255, math.floor(borderCol.a * 1.45 + 0.5))
borderBotBuf.r, borderBotBuf.g, borderBotBuf.b = borderCol.r, borderCol.g, borderCol.b
borderBotBuf.a = math.max(12, math.floor(borderCol.a * 0.48 + 0.5))
Renderer.GradientOutline(x, y, w, h, radius, borderTopBuf, borderBotBuf, 1, panel)
else
Renderer.Outline(x, y, w, h, radius, borderCol, 1)
end
end
end

local function isPanelClosing(panel)
local current = panel
while IsValid(current) do
if current.paradoxClosing or current.paradoxFadingOut then return true end
if current.IsMarkedForDeletion and current:IsMarkedForDeletion() then return true end
if current.IsVisible and not current:IsVisible() then return true end
current = current.GetParent and current:GetParent() or nil
end
return false
end

function Renderer.ClearBlur(panel)
if panel then blurFrames[panel] = nil end
end

function Renderer.Glass(panel, w, h, options)
options = options or defaultGlass
local radius = options.radius or UI.Scale(UI.Theme.radius.window)
local color = options.color
if w <= 0 or h <= 0 then return end
if panel.paradoxClosing or (panel.IsMarkedForDeletion and panel:IsMarkedForDeletion()) then return end

local alphaMul = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
if alphaMul <= 0.004 then return end

if (panel.paradoxRoot or options.root) and UI.Options.blur and not isPanelClosing(panel) and alphaMul > 0.02 then
local frame = FrameNumber()
if blurFrames[panel] ~= frame then
local baseIntensity = options.blurIntensity or 2
if baseIntensity > 0.01 then
RNDX.Rect(0, 0, w, h):Rad(radius):Blur(baseIntensity):Draw()
blurFrames[panel] = frame
end
end
end
local C = UI.Theme.colors
local hasOffset = (panel and panel.LocalToScreen) or (surface and surface.GetPanelPaintState)

if (UI.IsCarbon and UI.IsCarbon()) and (not color or color == C.window) and C.surfaceTop and C.surfaceBot
and mesh and mesh.Begin and hasOffset then
Renderer.Gradient(0, 0, w, h, radius, C.surfaceTop, C.surfaceBot, true, panel)
else
Renderer.Rect(0, 0, w, h, radius, color or C.window)
end

Renderer.Texture(0, 0, w, h, radius, color_white, lightMaterial)

if UI.Options.noise then
grain(panel, w, h, radius)
end

if (panel.paradoxRoot or options.root) and C.border and C.border.a > 0 then
borderTopBuf.r, borderTopBuf.g, borderTopBuf.b = C.border.r, C.border.g, C.border.b
borderTopBuf.a = math.min(255, math.floor(C.border.a * 1.38 + 0.5))
borderBotBuf.r, borderBotBuf.g, borderBotBuf.b = C.border.r, C.border.g, C.border.b
borderBotBuf.a = math.max(8, math.floor(C.border.a * 0.54 + 0.5))
Renderer.GradientOutline(0, 0, w, h, radius, borderTopBuf, borderBotBuf, 1, panel)
end
end
end

Paradox.UI.InstallRenderer(Paradox.UI, "Paradox")

