-- oink.industries
-- lua source: @militaryrp/gamemode/modules/cardealer/cl_cardealer_preview.lua
if not Paradox or not Paradox.CarDealer then return end

local Core = Paradox.CarDealer
local CD = ParadoxMRP.CarDealer
local UI = Paradox.UI
local C = UI.Theme.colors
local M = ParadoxMRP.UI

local AMBIENT_R, AMBIENT_G, AMBIENT_B = 0.42, 0.46, 0.52
local KEY_R, KEY_G, KEY_B = 0.96, 0.94, 0.90
local TOP_R, TOP_G, TOP_B = 0.88, 0.91, 0.96
local FILL_R, FILL_G, FILL_B = 0.42, 0.50, 0.60
local BACK_R, BACK_G, BACK_B = 0.34, 0.40, 0.48

local DEFAULT_PITCH = -8
local SOURCE_FOV_ASPECT = 0.75
local MAX_BODY_HEIGHT_RATIO = 0.56
local LOOK_Z_BIAS = -0.11
local STAGE_FILL_W = 0.70
local STAGE_FILL_H = 0.85
local DEPTH_WEIGHT = 0.22
local SHADOW_EXPAND_X = 1.15
local SHADOW_EXPAND_Y = 1.25
local LOADOUT_ZOOM = 0.36
local THUMB_FOV = 28
local THUMB_FILL_W = 0.88
local THUMB_FILL_H = 0.86
local GLOW_COL = M.ThemeSwatch("selected", 0)
local LVS_WHEEL_BASE_YAW = -90
local LVS_WHEEL_BASE_ANG = Angle(0, LVS_WHEEL_BASE_YAW, 0)

local WORK_CAM_POS = Vector(0, 0, 0)
local WORK_CAM_ANG = Angle(0, 0, 0)
local WORK_COLOR = Color(255, 255, 255)




local GRIFFON_BASE = "models/marnal/vehicules/mrp/griffon_hornet_t1_base.mdl"

local function griffonApi(ent)
local api = _G.MarnalGriffonTurretDetail

if not istable(api) or not isfunction(api.DrawParts) then return nil end
if not IsValid(ent) or ent:GetModel() ~= GRIFFON_BASE then return nil end

return api
end

local function clearLoadout(preview)
for _, part in ipairs(preview.loadoutParts or {}) do
if IsValid(part) then part:Remove() end
end

preview.loadoutParts = nil
end

local function removePreviewInstance(preview)
if not preview then return end

clearLoadout(preview)

local api = griffonApi(preview.entity)

if api and isfunction(api.Remove) then
api.Remove(preview.entity)
end

Core.RemovePreview(preview)
end

local function resolveModelFile(path)
if not isstring(path) or path == "" or path:find("..", 1, true) then return nil end

if file.Exists(path, "GAME") then return path end

local lower = string.lower(path)

if lower ~= path and file.Exists(lower, "GAME") then return lower end

return nil
end

local function findWheelSpec(className, modelPath)
local vehicles = ParadoxMRP.Vehicles
local specs = vehicles and vehicles.WheelPreviews

if not istable(specs) then return nil end

local lowerModel = isstring(modelPath) and modelPath ~= "" and string.lower(modelPath) or nil
local spec = isstring(className) and (specs[className] or specs[string.lower(className)]) or nil

if spec and (not lowerModel or (isstring(spec.model) and string.lower(spec.model) == lowerModel)) then
return spec
end

if not lowerModel then return nil end

for _, candidate in pairs(specs) do
if istable(candidate) and isstring(candidate.model) and string.lower(candidate.model) == lowerModel then
return candidate
end
end

return nil
end

local function resolveLvsWheelAngle(pt)
if isfunction(LocalToWorld) then
local rawAng = Angle(pt[4], pt[5], pt[6])

return select(2, LocalToWorld(vector_origin, rawAng, vector_origin, LVS_WHEEL_BASE_ANG))
end

return Angle(pt[4], pt[5] + LVS_WHEEL_BASE_YAW, pt[6])
end

local function buildWheelFallback(className, modelPath, override)
local spec = istable(override) and override or findWheelSpec(className, modelPath)

if not spec or not istable(spec.points) then return nil end

local wheelModel = resolveModelFile(spec.wheel)

if not wheelModel then return nil end

local wheels = {}

for i, pt in ipairs(spec.points) do
wheels[i] = {
model = wheelModel,
pos = Vector(pt[1], pt[2], pt[3]),
ang = resolveLvsWheelAngle(pt)
}
end

return wheels
end

local function prepareDefinition(definition)
if not istable(definition) then return nil end

if istable(definition.wheels) and #definition.wheels > 0 then
return definition
end

local resolved = Core.Resolve(definition)
local modelPath = resolved and resolved.model or definition.model
local fallbackWheels = buildWheelFallback(definition.class, modelPath, definition.previewWheels)

if not fallbackWheels then
return definition
end

local copy = {}

for k, v in pairs(definition) do
copy[k] = v
end

copy.wheels = fallbackWheels

return copy
end

local function syncWheelTransforms(preview)
if not preview or not IsValid(preview.entity) then return end

preview.entity:SetPos(vector_origin)
preview.entity:SetAngles(angle_zero)
preview.entity:SetupBones()

for i = 1, #preview.parts do
local part = preview.parts[i]

if IsValid(part) and isvector(part._wheelOffset) then
part:SetParent(nil)
part:SetPos(part._wheelOffset)
part:SetAngles(part._wheelAngle or angle_zero)
part:SetupBones()
end
end
end

local function createPreviewInstance(definition, appearance)
local prepared = prepareDefinition(definition)

if not prepared then return nil end

local resolved = Core.Resolve(prepared)

if not resolved then return nil end

local preview = Core.CreateModelPreview(resolved, appearance or prepared, vector_origin, angle_zero)

if not preview or not IsValid(preview.entity) then return nil end

preview.parts = preview.parts or {}
local wheels = resolved.wheels or prepared.wheels

if istable(wheels) then
for _, spec in ipairs(wheels) do
local wheelModel = istable(spec) and resolveModelFile(spec.model)

if wheelModel and isvector(spec.pos) then
local part = ClientsideModel(wheelModel, RENDERGROUP_OPAQUE)

if IsValid(part) then
part:SetNoDraw(true)
part:SetModelScale(spec.scale or 1, 0)
part._wheelOffset = spec.pos
part._wheelAngle = spec.ang or angle_zero
preview.parts[#preview.parts + 1] = part
end
end
end
end

if istable(prepared.previewParts) then
for _, spec in ipairs(prepared.previewParts) do
local partModel = istable(spec) and resolveModelFile(spec.model)

if partModel and isvector(spec.pos) then
local part = ClientsideModel(partModel, RENDERGROUP_OPAQUE)

if IsValid(part) then
part:SetNoDraw(true)
part:SetModelScale(spec.scale or 1, 0)
part._wheelOffset = spec.pos
part._wheelAngle = isangle(spec.ang) and spec.ang or angle_zero
preview.parts[#preview.parts + 1] = part
end
end
end
end

preview.previewBodygroups = istable(prepared.previewBodygroups) and prepared.previewBodygroups or nil

syncWheelTransforms(preview)
preview.class = prepared.class

return preview
end




local function setLoadout(preview, index)
clearLoadout(preview)

local stored = isstring(preview.class) and scripted_ents.GetStored(preview.class)
local class = stored and stored.t

if not class or not isfunction(class.LoadoutParts) then return end

preview.loadoutParts = {}


local sum = Vector(0, 0, 0)
for _, pos in ipairs(class.Pylons) do sum = sum + pos end
preview.loadoutFocus = sum * (1 / #class.Pylons)

for _, spec in ipairs(class:LoadoutParts(index)) do
local model = resolveModelFile(spec.model)
local part = model and ClientsideModel(model, RENDERGROUP_OPAQUE)

if IsValid(part) then
part:SetNoDraw(true)
part:SetPos(spec.pos)
part:SetAngles(angle_zero)

for id, value in pairs(spec.bodygroups or {}) do
part:SetBodygroup(id, value)
end

part:SetupBones()
preview.loadoutParts[#preview.loadoutParts + 1] = part
end
end
end

local function expandBoundsWithPart(lo, hi, part)
local pLo, pHi = part:GetRenderBounds()

if not pLo or not pHi then return end

local span = pHi - pLo

if span:LengthSqr() <= 0.01 then return end

local scale = part:GetModelScale() or 1
local offset = isvector(part._wheelOffset) and part._wheelOffset or part:GetPos()
local ang = part._wheelAngle or part:GetAngles() or angle_zero
local lc = (pLo + pHi) * (0.5 * scale)
local wc = LocalToWorld(lc, angle_zero, offset, ang)
local hx = math.abs(span.x) * (0.5 * scale)
local hy = math.abs(span.y) * (0.5 * scale)
local hz = math.abs(span.z) * (0.5 * scale)
local fwd = ang:Forward()
local right = ang:Right()
local up = ang:Up()
local ex = math.abs(fwd.x) * hx + math.abs(right.x) * hy + math.abs(up.x) * hz
local ey = math.abs(fwd.y) * hx + math.abs(right.y) * hy + math.abs(up.y) * hz
local ez = math.abs(fwd.z) * hx + math.abs(right.z) * hy + math.abs(up.z) * hz

lo.x = math.min(lo.x, wc.x - ex)
lo.y = math.min(lo.y, wc.y - ey)
lo.z = math.min(lo.z, wc.z - ez)
hi.x = math.max(hi.x, wc.x + ex)
hi.y = math.max(hi.y, wc.y + ey)
hi.z = math.max(hi.z, wc.z + ez)
end

local function computeBounds(entity, parts)
local rawLo, rawHi = entity:GetRenderBounds()
local lo = Vector(rawLo.x, rawLo.y, rawLo.z)
local hi = Vector(rawHi.x, rawHi.y, rawHi.z)

if istable(parts) and isfunction(LocalToWorld) then
for i = 1, #parts do
local part = parts[i]

if IsValid(part) then
expandBoundsWithPart(lo, hi, part)
end
end
end

local span = hi - lo
local radius = span:Length() * 0.5

if radius <= 0.1 then
lo = Vector(-64, -36, 0)
hi = Vector(64, 36, 56)
span = hi - lo
end

local horizMax = math.max(span.x, span.y)
local bodySpanZ = math.min(span.z, horizMax * MAX_BODY_HEIGHT_RATIO)
local center = Vector(
(lo.x + hi.x) * 0.5,
(lo.y + hi.y) * 0.5,
lo.z + bodySpanZ * (0.5 + LOOK_Z_BIAS)
)
local defaultYaw = span.y > span.x and 134 or 42

return {
center = center,
halfX = span.x * 0.5,
halfY = span.y * 0.5,
halfZ = bodySpanZ * 0.5,
groundZ = lo.z,
defaultYaw = defaultYaw
}
end

local function computeFitDistance(bounds, w, h, fov, yaw, pitch, fillW, fillH)
local tanHalfV = math.tan(math.rad(fov * 0.5)) * SOURCE_FOV_ASPECT
local tanHalfH = tanHalfV * (w / h)
local pitchRad = math.rad(pitch)
local yawRad = math.rad(yaw)
local cosP = math.cos(pitchRad)
local sinP = math.sin(pitchRad)
local cosY = math.cos(yawRad)
local sinY = math.sin(yawRad)

local fx = -cosP * cosY
local fy = -cosP * sinY
local fz = sinP
local rx = -sinY
local ry = cosY
local ux = sinP * cosY
local uy = sinP * sinY
local uz = cosP

local hx = bounds.halfX
local hy = bounds.halfY
local hz = bounds.halfZ
local projW = math.abs(rx) * hx + math.abs(ry) * hy
local projH = math.abs(ux) * hx + math.abs(uy) * hy + math.abs(uz) * hz
local projD = math.abs(fx) * hx + math.abs(fy) * hy + math.abs(fz) * hz

local distW = projW / (tanHalfH * fillW) + projD * DEPTH_WEIGHT
local distH = projH / (tanHalfV * fillH) + projD * DEPTH_WEIGHT

return math.max(distW, distH, 32)
end

local function computeGroundShadowMetrics(bounds, w, h, fov, fillW, fillH)
if not bounds or w <= 0 or h <= 0 then
return w * 0.5, h * 0.76, w * 0.30, h * 0.13
end

local distance = computeFitDistance(bounds, w, h, fov, bounds.defaultYaw, DEFAULT_PITCH, fillW, fillH)
local tanHalfV = math.tan(math.rad(fov * 0.5)) * SOURCE_FOV_ASPECT
local tanHalfH = tanHalfV * (w / h)
local pitchRad = math.rad(DEFAULT_PITCH)
local yawRad = math.rad(bounds.defaultYaw)
local cosP = math.cos(pitchRad)
local sinP = math.sin(pitchRad)
local cosY = math.cos(yawRad)
local sinY = math.sin(yawRad)

local fx = -cosP * cosY
local fy = -cosP * sinY
local fz = sinP
local rx = -sinY
local ry = cosY
local ux = sinP * cosY
local uy = sinP * sinY
local uz = cosP

local center = bounds.center
local camX = center.x - fx * distance
local camY = center.y - fy * distance
local camZ = center.z - fz * distance
local wx = bounds.halfX * 0.84
local wy = bounds.halfY * 0.92
local gz = bounds.groundZ

local minX, maxX, minY, maxY

local function projectCorner(sx, sy)
local dx = center.x + sx * wx - camX
local dy = center.y + sy * wy - camY
local dz = gz - camZ
local zc = dx * fx + dy * fy + dz * fz

if zc <= 1 then return end

local xc = dx * rx + dy * ry
local yc = dx * ux + dy * uy + dz * uz
local px = w * 0.5 + (xc / (zc * tanHalfH)) * (w * 0.5)
local py = h * 0.5 - (yc / (zc * tanHalfV)) * (h * 0.5)

if not minX or px < minX then minX = px end

if not maxX or px > maxX then maxX = px end

if not minY or py < minY then minY = py end

if not maxY or py > maxY then maxY = py end
end

projectCorner(-1, -1)
projectCorner(1, -1)
projectCorner(-1, 1)
projectCorner(1, 1)

if not minX then
return w * 0.5, h * 0.76, w * 0.30, h * 0.13
end

local cx = (minX + maxX) * 0.5
local cy = math.Clamp((minY + maxY) * 0.5, h * 0.45, h * 0.92)
local shRX = math.Clamp((maxX - minX) * 0.5 * SHADOW_EXPAND_X, w * 0.14, w * 0.44)
local shRY = math.Clamp((maxY - minY) * 0.5 * SHADOW_EXPAND_Y, h * 0.06, h * 0.22)

return cx, cy, shRX, shRY
end

local function drawAmbientGlow(rings, alphaScale)
if not rings then return end

draw.NoTexture()
GLOW_COL.a = math.floor(4 * alphaScale)
surface.SetDrawColor(GLOW_COL)

for layer = 1, #rings do
surface.DrawPoly(rings[layer])
end
end


local function viewCenter(preview, center, zoom)
local focus = preview.loadoutFocus

if not focus or zoom >= 1 then return center end

return center + (focus - center) * math.min((1 - zoom) / (1 - LOADOUT_ZOOM), 1)
end

local function renderPreview3D(preview, sx, sy, w, h, bounds, yaw, pitch, zoom, fov, fillW, fillH, tint, clipHost)
local scrW, scrH = ScrW(), ScrH()
local x1, y1 = sx, sy
local x2, y2 = sx + w, sy + h

if IsValid(clipHost) then
local cx, cy = clipHost:LocalToScreen(0, 0)
x1 = math.max(x1, cx)
y1 = math.max(y1, cy)
x2 = math.min(x2, cx + clipHost:GetWide())
y2 = math.min(y2, cy + clipHost:GetTall())
end

x1 = math.max(x1, 0)
y1 = math.max(y1, 0)
x2 = math.min(x2, scrW)
y2 = math.min(y2, scrH)

if w <= 0 or h <= 0 or x2 <= x1 or y2 <= y1 then return end

local center = viewCenter(preview, bounds.center, zoom)
local baseDist = computeFitDistance(bounds, w, h, fov, bounds.defaultYaw, DEFAULT_PITCH, fillW, fillH)
local distance = baseDist * zoom
local pitchRad = math.rad(pitch)
local yawRad = math.rad(yaw)
local cosPitch = math.cos(pitchRad)
WORK_CAM_POS.x = center.x + cosPitch * math.cos(yawRad) * distance
WORK_CAM_POS.y = center.y + cosPitch * math.sin(yawRad) * distance
WORK_CAM_POS.z = center.z - math.sin(pitchRad) * distance

WORK_CAM_ANG.p = -pitch
WORK_CAM_ANG.y = yaw + 180
WORK_CAM_ANG.r = 0

local alpha = surface.GetAlphaMultiplier()
local r = tint and (tint.r / 255) or 1
local g = tint and (tint.g / 255) or 1
local b = tint and (tint.b / 255) or 1

render.SetScissorRect(x1, y1, x2, y2, true)
cam.Start3D(WORK_CAM_POS, WORK_CAM_ANG, fov, sx, sy, w, h, 4, 8192)
render.ClearDepth(false)
render.SuppressEngineLighting(true)
render.SetLightingOrigin(center)
render.ResetModelLighting(AMBIENT_R, AMBIENT_G, AMBIENT_B)
render.SetModelLighting(BOX_FRONT, KEY_R, KEY_G, KEY_B)
render.SetModelLighting(BOX_TOP, TOP_R, TOP_G, TOP_B)
render.SetModelLighting(BOX_RIGHT, FILL_R, FILL_G, FILL_B)
render.SetModelLighting(BOX_LEFT, FILL_R, FILL_G, FILL_B)
render.SetModelLighting(BOX_BACK, BACK_R, BACK_G, BACK_B)
render.SetBlend(alpha)
render.SetColorModulation(r, g, b)
preview.entity:DrawModel()

local griffon = griffonApi(preview.entity)

if griffon then
griffon.DrawParts(preview.entity, false)
end

render.SetColorModulation(1, 1, 1)

for i = 1, #preview.parts do
local part = preview.parts[i]

if IsValid(part) then
part:DrawModel()
end
end

for _, part in ipairs(preview.loadoutParts or {}) do
if IsValid(part) then part:DrawModel() end
end

render.SetBlend(1)
render.SuppressEngineLighting(false)
cam.End3D()
render.SetScissorRect(0, 0, 0, 0, false)
end

local function applyAppearanceToPreview(preview, tint, appearance)
if not preview or not IsValid(preview.entity) or not istable(appearance) then return end

local ent = preview.entity

if isnumber(appearance.skin) then
local maxSkin = math.max((ent:SkinCount() or 1) - 1, 0)
ent:SetSkin(math.Clamp(math.floor(appearance.skin), 0, maxSkin))
end

if istable(appearance.color) then
tint.r = math.Clamp(math.floor(appearance.color.r or 255), 0, 255)
tint.g = math.Clamp(math.floor(appearance.color.g or 255), 0, 255)
tint.b = math.Clamp(math.floor(appearance.color.b or 255), 0, 255)
WORK_COLOR.r, WORK_COLOR.g, WORK_COLOR.b = tint.r, tint.g, tint.b
ent:SetColor(WORK_COLOR)
else
tint.r, tint.g, tint.b = 255, 255, 255
end

if istable(appearance.bodygroups) then
for _, bg in ipairs(ent:GetBodyGroups() or {}) do
local val = appearance.bodygroups[bg.id]
ent:SetBodygroup(bg.id, isnumber(val) and val or 0)
end
end



if istable(preview.previewBodygroups) then
for id, val in pairs(preview.previewBodygroups) do
local chosen = istable(appearance.bodygroups) and appearance.bodygroups[id]

if not isnumber(chosen) and isnumber(id) and isnumber(val) then
ent:SetBodygroup(id, val)
end
end
end
end

function CD.CreatePreviewPanel(parent, options)
options = options or {}
local panel = vgui.Create("EditablePanel", parent)
panel:SetCursor("sizewe")

local state = {
preview = nil,
bounds = {
center = Vector(0, 0, 0),
halfX = 64,
halfY = 36,
halfZ = 28,
groundZ = 0,
defaultYaw = 42
},
yaw = 42,
pitch = DEFAULT_PITCH,
zoom = 1,
targetZoom = 1,
fov = options.fov or 32,
tint = {r = 255, g = 255, b = 255},
dragX = nil,
dragY = nil,
glowRings = nil,
shadowRings = nil,
shadowW = 0,
shadowH = 0
}

local function rebuildStageShadows(w, h)
if w <= 0 or h <= 0 then return end

state.shadowW, state.shadowH = w, h
state.glowRings = M.BuildPreviewShadow(w * 0.5, h * 0.46, w * 0.44, h * 0.42, 8, 0.105)
local cx, cy, rx, ry = computeGroundShadowMetrics(state.bounds, w, h, state.fov, STAGE_FILL_W, STAGE_FILL_H)
state.shadowRings = M.BuildPreviewShadow(cx, cy, rx, ry, 6, 0.13)
end

local function clearPreview()
if state.preview then
removePreviewInstance(state.preview)
state.preview = nil
end
end

function panel:SetVehicle(definition, appearance, keepCamera)
clearPreview()

if not definition then return false end

local instance = createPreviewInstance(definition, appearance)

if not instance then return false end

state.preview = instance
state.bounds = computeBounds(instance.entity, instance.parts)

if not keepCamera then
state.yaw = state.bounds.defaultYaw
state.pitch = DEFAULT_PITCH
state.zoom = 1
state.targetZoom = 1
end

applyAppearanceToPreview(instance, state.tint, appearance or definition)
rebuildStageShadows(self:GetWide(), self:GetTall())

return true
end

function panel:SetLoadout(index)
if state.preview then setLoadout(state.preview, index) end
end

function panel:UpdateAppearance(appearance)
applyAppearanceToPreview(state.preview, state.tint, appearance)
end


local function closest(default)
return state.preview and state.preview.loadoutFocus and LOADOUT_ZOOM or default
end

function panel:ToggleZoom()
state.targetZoom = state.targetZoom < 0.85 and 1 or closest(0.74)
end

function panel:SetZoom(value)
state.targetZoom = math.Clamp(value, 0.62, 1.55)
end

function panel:GetModelInfo()
local ent = state.preview and state.preview.entity

if not IsValid(ent) then
return {skinCount = 1, bodygroups = {}}
end

local configurable = {}

for _, bg in ipairs(ent:GetBodyGroups() or {}) do
if isnumber(bg.num) and bg.num > 1 then
configurable[#configurable + 1] = {
id = bg.id,
name = bg.name or ("Élément " .. bg.id),
num = bg.num
}
end
end

return {
skinCount = math.max(ent:SkinCount() or 1, 1),
bodygroups = configurable
}
end

panel.OnMousePressed = function(self, key)
if key ~= MOUSE_LEFT then return end

state.dragX, state.dragY = gui.MouseX(), gui.MouseY()
self:MouseCapture(true)
end

panel.OnCursorMoved = function()
if not state.dragX then return end

local mx, my = gui.MouseX(), gui.MouseY()
state.yaw = state.yaw + (mx - state.dragX) * 0.55
state.pitch = math.Clamp(state.pitch + (my - state.dragY) * 0.22, -24, 2)
state.dragX, state.dragY = mx, my
end

panel.OnMouseReleased = function(self)
state.dragX, state.dragY = nil, nil
self:MouseCapture(false)
end

panel.OnMouseWheeled = function(_, delta)
state.targetZoom = math.Clamp(state.targetZoom - delta * 0.08, closest(0.62), 1.55)

return true
end

panel.PerformLayout = function(_, w, h)
if state.shadowW ~= w or state.shadowH ~= h then
rebuildStageShadows(w, h)
end
end

panel.OnRemove = function()
clearPreview()
end

panel.Paint = function(self, w, h)
if state.zoom ~= state.targetZoom then
state.zoom = Lerp(1 - math.exp(-RealFrameTime() * 12), state.zoom, state.targetZoom)

if math.abs(state.zoom - state.targetZoom) < 0.002 then
state.zoom = state.targetZoom
end
end

local alphaMul = surface.GetAlphaMultiplier()
drawAmbientGlow(state.glowRings, alphaMul)

if state.shadowRings then
M.DrawPreviewShadow(state.shadowRings, alphaMul, 14, 6)
end

if not state.preview or not IsValid(state.preview.entity) then
M.DrawText("Aperçu indisponible", "text18", w * 0.5, h * 0.5, C.muted, 1, 1)

return
end

local sx, sy = self:LocalToScreen(0, 0)
renderPreview3D(
state.preview,
sx,
sy,
w,
h,
state.bounds,
state.yaw,
state.pitch,
state.zoom,
state.fov,
STAGE_FILL_W,
STAGE_FILL_H,
state.tint,
options.clipHost
)
end

return panel
end

function CD.CreateThumbPanel(parent, definition, appearance, x, y, w, h, clipHost)
local panel = vgui.Create("EditablePanel", parent)
panel:SetPos(x, y)
panel:SetSize(w, h)
panel:SetMouseInputEnabled(false)

local instance = definition and createPreviewInstance(definition, appearance)
local bounds = {
center = Vector(0, 0, 0),
halfX = 64,
halfY = 36,
halfZ = 28,
groundZ = 0,
defaultYaw = 42
}
local tint = {r = 255, g = 255, b = 255}

if instance then
bounds = computeBounds(instance.entity, instance.parts)
applyAppearanceToPreview(instance, tint, appearance or definition)
end

panel.OnRemove = function()
if instance then
removePreviewInstance(instance)
instance = nil
end
end

panel.Paint = function(self, pw, ph)
if not instance or not IsValid(instance.entity) then
local iconSize = math.floor(math.min(pw, ph) * 0.42)
UI.Icon("truck", (pw - iconSize) * 0.5, (ph - iconSize) * 0.5, iconSize, C.muted)

return
end

local sx, sy = self:LocalToScreen(0, 0)
renderPreview3D(
instance,
sx,
sy,
pw,
ph,
bounds,
bounds.defaultYaw,
DEFAULT_PITCH,
1,
THUMB_FOV,
THUMB_FILL_W,
THUMB_FILL_H,
tint,
clipHost
)
end

return panel
end

