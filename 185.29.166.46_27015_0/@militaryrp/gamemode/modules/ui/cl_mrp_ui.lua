-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_mrp_ui.lua


ParadoxMRP.UI = ParadoxMRP.UI or {}

local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI

local silhouetteMat = Material("models/debug/debugwhite")

local brand = Material("paradox_mrp/f4/anomalie_v1.png", "smooth mips")
function MRPUI.DrawBrand(cx, cy, size)
if brand:IsError() then return end
surface.SetMaterial(brand)
surface.SetDrawColor(255, 255, 255)
local side = math.floor(size * 1254 / 820 + 0.5)
surface.DrawTexturedRect(math.floor(cx - side * 0.498), math.floor(cy - side * 0.5), side, side)
end

local barTrack = Color(255, 255, 255, 22)
MRPUI.Colors = {
windowGlass = C.window,
glassBorder = C.border,
glassInset = C.input,
glassLayer = C.card,
selectionTint = C.selected,
divider = C.divider,
rowTint = (UI.Theme.shared and UI.Theme.shared.rowTint) or Color(255, 255, 255, 6),
}



local function channel(value)
local srgb = value / 255
local linear = srgb <= 0.04045 and srgb / 12.92 or ((srgb + 0.055) / 1.055) ^ 2.4
return math.floor(linear ^ (1 / 2.2) * 255 + 0.5)
end

function MRPUI.Swatch(r, g, b, alpha)
return Color(channel(r), channel(g), channel(b), alpha or 255)
end


local stops = {}
local function updateStop(stop)
local c, out = C[stop.role], stop.color
if stop.raw then
out.r, out.g, out.b = c.r + stop.dr, c.g + stop.dg, c.b + stop.db
return
end
out.r = channel(c.r + stop.dr)
out.g = channel(c.g + stop.dg)
out.b = channel(c.b + stop.db)
end

local function themeStop(raw, role, alpha, dr, dg, db)
local stop = {
raw = raw, role = role, color = Color(0, 0, 0, alpha or 255),
dr = dr or 0, dg = dg or 0, db = db or 0,
}
updateStop(stop)
stops[#stops + 1] = stop
return stop.color
end

function MRPUI.ThemeSwatch(...)
return themeStop(false, ...)
end

function MRPUI.ThemeColor(...)
return themeStop(true, ...)
end

hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:GradientStops", function()
for _, stop in ipairs(stops) do updateStop(stop) end
end)

local flagColors = {
france = { Color(41, 91, 199), Color(241, 244, 247), Color(228, 74, 74) },
russie = { Color(241, 244, 247), Color(41, 91, 199), Color(228, 74, 74) },
}

local shadowDisc = {}
for i = 0, 27 do
local angle = i * math.pi * 2 / 28
shadowDisc[#shadowDisc + 1] = { math.cos(angle), math.sin(angle) }
end

local previewShadowCol = Color(4, 7, 11, 20)

local upperAccents = {
["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["è"] = "È", ["é"] = "É",
["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
}

local MAX_UPPER_CACHE = 256
local upperCache, upperCount = {}, 0

function MRPUI.Upper(value)
local key = tostring(value or "")
local hit = upperCache[key]

if hit then return hit end

if upperCount >= MAX_UPPER_CACHE then
upperCache, upperCount = {}, 0
end

hit = string.upper(key):gsub("[\195\197][\128-\191]", upperAccents)
upperCache[key], upperCount = hit, upperCount + 1

return hit
end


local EYE_TRACE_DIST = 32768
local eyeTraceResult = {}
local eyeTraceEnd = Vector()
local eyeTraceInput = {output = eyeTraceResult}
local eyeTraceFrame = -1
local eyeTraceOwner

function MRPUI.GetEyeTrace(ply)
ply = ply or LocalPlayer()

if not IsValid(ply) then return nil end

local frame = FrameNumber()

if eyeTraceFrame == frame and eyeTraceOwner == ply then
return eyeTraceResult
end

local startPos = ply:EyePos()
local aimVec = ply:GetAimVector()
eyeTraceEnd:SetUnpacked(
startPos.x + aimVec.x * EYE_TRACE_DIST,
startPos.y + aimVec.y * EYE_TRACE_DIST,
startPos.z + aimVec.z * EYE_TRACE_DIST
)
eyeTraceInput.start = startPos
eyeTraceInput.endpos = eyeTraceEnd
eyeTraceInput.filter = ply
util.TraceLine(eyeTraceInput)

eyeTraceFrame = frame
eyeTraceOwner = ply

return eyeTraceResult
end

function MRPUI.BuildPreviewShadow(cx, cy, rx, ry, layers, stepRatio)
local ringCount = layers or 6
local shrink = stepRatio or 0.13
local rings = {}
for layer = 1, ringCount do
local ring = {}
local ratio = 1 - (layer - 1) * shrink
for i, pt in ipairs(shadowDisc) do
ring[i] = { x = cx + pt[1] * rx * ratio, y = cy + pt[2] * ry * ratio }
end
rings[layer] = ring
end
return rings
end

function MRPUI.DrawPreviewShadow(rings, alphaScale, baseAlpha, stepAlpha)
if not rings then return end
local mul = alphaScale or 1
local base = baseAlpha or 11
local step = stepAlpha or 4
draw.NoTexture()
for layer = 1, #rings do
previewShadowCol.a = math.floor((base + layer * step) * mul)
surface.SetDrawColor(previewShadowCol)
surface.DrawPoly(rings[layer])
end
end

local fieldStart = MRPUI.ThemeSwatch("raised")
local fieldEnd = MRPUI.ThemeSwatch("surface", 255, 0, 1, 3)
local fieldButton = MRPUI.ThemeSwatch("hover", 255, 1, 0, 0)
function MRPUI.StyleSelection(combo, u)
combo.paradoxDirect = false
combo:SetFont(MRPUI.Font("action"))
combo:SetSortItems(false)
combo.DropButton:SetVisible(false)
combo.Paint = function(self, w, h)
local enabled = self:IsEnabled()
local open = enabled and self:IsMenuOpen()
local edge = not enabled and C.divider or open and C.gold or self:HasFocus() and C.focus or C.border
R.Gradient(0, 0, w, h, 0, fieldStart, fieldEnd, false)
R.Rect(0, 0, u(open and 4 or 2), h, 0, edge)
local btnFill = open and C.gold or (enabled and self:IsHovered() and C.line) or fieldButton
R.Rect(w - h, 0, h, h, 0, btnFill)
local size = u(24)
local ink = not enabled and C.muted or open and C.onGold or C.text
UI.Icon(open and "chevron_up" or "chevron_down", w - (h + size) * 0.5, (h - size) * 0.5,
size, ink)
MRPUI.DrawText(self:GetText(), "action", u(16), h * 0.5, enabled and C.text or C.muted, 0, 1)
return true
end
return combo
end


local searchTop, searchBottom = MRPUI.ThemeSwatch("input", 255, -2, -2, -2), MRPUI.ThemeSwatch("input", 255, 2, 3, 3)
local searchBorder = MRPUI.ThemeSwatch("border")
function MRPUI.StyleSearch(frame, u)
local entry = frame.Entry
entry:SetFont(MRPUI.Font("text18"))
frame.PerformLayout = function(_, w, h)
local left = u(52) - entry.paradoxTextInset
entry:SetPos(left, 0)
entry:SetSize(math.max(1, w - left - u(16)), h)
end
frame.Paint = function(_, w, h)
local focused = entry:HasFocus()
R.Gradient(0, 0, w, h, 0, searchTop, searchBottom, true)
R.Outline(0, 0, w, h, 0, focused and C.gold or searchBorder, focused and 2 or 1)
UI.Icon("search", u(16), (h - u(24)) / 2, u(24), focused and C.gold or C.muted)
end
end


function MRPUI.LayoutButton(parent)
local button = UI.Create("DButton", parent)
button.paradoxDirect = false
button:SetFont(MRPUI.Font("action"))
return button
end

function MRPUI.FitText(text, font, maxWidth)
local value = tostring(text or "")
if maxWidth <= 0 or value == "" then return "" end
surface.SetFont(font)
if surface.GetTextSize(value) <= maxWidth then return value end

if surface.GetTextSize("…") > maxWidth then return "" end
local low, high = 0, utf8.len(value) or 0
while low < high do
local mid = math.ceil((low + high) / 2)

local pos = utf8.offset(value, mid) or (#value + 1)
if surface.GetTextSize(value:sub(1, pos - 1) .. "…") <= maxWidth then
low = mid
else
high = mid - 1
end
end
local pos = utf8.offset(value, low) or (#value + 1)
return value:sub(1, pos - 1) .. "…"
end



local backdrop
local white = Material("vgui/white")



local blurMaterial
local function blurScene(w, h, alpha)
local target = render.GetBloomTex0()
local radius = 4.25 * alpha / 255
render.CopyRenderTargetToTexture(target)
render.PushRenderTarget(target)
render.BlurRenderTarget(target, radius, radius, 1)
render.PopRenderTarget()

if alpha == 255 then return render.DrawTextureToScreen(target) end


if not blurMaterial then
blurMaterial = CreateMaterial("paradoxmrp_backdrop_blur", "UnlitGeneric", {
["$basetexture"] = target:GetName(),
["$vertexcolor"] = 1,
["$vertexalpha"] = 1,
})
end
surface.SetMaterial(blurMaterial)
surface.SetDrawColor(255, 255, 255, alpha)
surface.DrawTexturedRect(0, 0, w, h)
end



local blueRim, greenRim = MRPUI.Swatch(11, 15, 19), MRPUI.Swatch(11, 16, 12)
local centerAlpha, edgeAlpha = 204, 252
local vignette, maskWidth, maskHeight, maskRim
local function drawVignette(w, h, amount)
local rim = ParadoxMRP.Palettes.GetActiveID() == "green" and greenRim or blueRim
if not vignette or maskWidth ~= w or maskHeight ~= h or maskRim ~= rim then
if vignette then vignette:Destroy() end
vignette, maskWidth, maskHeight, maskRim = Mesh(), w, h, rim
local steps, pos = 32, Vector()
local function vertex(i, j)
local u, v = i / steps, j / steps
local x, y = 2 * u - 1, 2 * v - 1
local light = (1 - x * x) * (1 - y * y)
pos:SetUnpacked(u * w, v * h, 0)
mesh.Position(pos)
mesh.Color(rim.r, rim.g, rim.b, edgeAlpha - (edgeAlpha - centerAlpha) * light ^ 6)
mesh.AdvanceVertex()
end
mesh.Begin(vignette, MATERIAL_TRIANGLES, steps * steps * 2)
for j = 0, steps - 1 do
for i = 0, steps - 1 do
vertex(i, j)
vertex(i + 1, j)
vertex(i + 1, j + 1)
vertex(i, j)
vertex(i + 1, j + 1)
vertex(i, j + 1)
end
end
mesh.End()
end
local blend = render.GetBlend()
render.SetMaterial(white)
render.SetBlend(blend * amount)
vignette:Draw()
render.SetBlend(blend)
end

local function visibleOwner(owner)
return IsValid(owner) and not owner:IsMarkedForDeletion() and owner:IsVisible()
end

local function backdropAlpha(layer)
local alpha = 0
for owner in pairs(layer.owners) do
if visibleOwner(owner) then
alpha = math.max(alpha, owner:GetAlpha())
end
end
return alpha
end

local function paintBackdrop(self, w, h)
local alpha = backdropAlpha(self)
if alpha <= 0 or w <= 0 or h <= 0 then return end
if UI.Options.blur then blurScene(w, h, alpha) end
drawVignette(w, h, alpha / 255)
end

local function watchBackdrop(self)
for owner in pairs(self.owners) do
if not visibleOwner(owner) then
self.owners[owner] = nil
end
end
if not next(self.owners) then return self:Remove() end
local w, h = ScrW(), ScrH()
if self:GetWide() ~= w or self:GetTall() ~= h then self:SetSize(w, h) end
end

local function attachBackdrop(overlay)
if not IsValid(backdrop) or backdrop:IsMarkedForDeletion() then
backdrop = vgui.Create("EditablePanel")
backdrop:SetName("MilitaryRPBackdrop")
backdrop:SetKeyboardInputEnabled(false)
backdrop:SetMouseInputEnabled(false)
backdrop:SetSize(ScrW(), ScrH())
backdrop.owners = {}
backdrop.Paint, backdrop.Think = paintBackdrop, watchBackdrop
end
local alpha = backdropAlpha(backdrop)
for other in pairs(backdrop.owners) do
if IsValid(other) and other.mrpClosing then other:Remove() end
end
backdrop.owners[overlay] = true
overlay.mrpBackdrop = backdrop
if UI.Options.reducedMotion or alpha >= 255 then return end
overlay:SetAlpha(alpha)
UI.FadeTo(overlay, 255, 0.18 * (1 - alpha / 255))
end


function MRPUI.CloseOverlay(overlay)
if not IsValid(overlay) or overlay.mrpClosing then return end
if not IsValid(overlay.mrpBackdrop) or UI.Options.reducedMotion then return overlay:Remove() end
overlay.mrpClosing = true
overlay:SetMouseInputEnabled(false)
overlay:SetKeyboardInputEnabled(false)
UI.FadeTo(overlay, 0, 0.12 * overlay:GetAlpha() / 255, function(self) self:Remove() end)
end

function MRPUI.CreateOverlay(name, paintFn, noBackdrop)
local overlay = vgui.Create("EditablePanel")
overlay:SetName(name or "ParadoxMRPOverlay")
overlay:SetPos(0, 0)
overlay:SetSize(ScrW(), ScrH())
if not noBackdrop then attachBackdrop(overlay) end
overlay:MakePopup()
overlay:SetKeyboardInputEnabled(true)
overlay:SetMouseInputEnabled(true)
if paintFn then overlay.Paint = function(_, w, h) paintFn(w, h) end end
overlay.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
MRPUI.CloseOverlay(self)
gui.HideGameUI()
end
end
return overlay
end

function MRPUI.ProgressBar(x, y, w, h, fraction, accentColor)
local rad = 0
R.Rect(x, y, w, h, rad, barTrack)
local filled = math.Clamp(fraction or 0, 0, 1) * w
if filled >= 2 then
R.Rect(x, y, filled, h, rad, accentColor or C.gold)
end
end

function MRPUI.Flag(parent, factionID, w, h)
local panel = vgui.Create("DPanel", parent)
panel:SetSize(w, h)
panel:SetMouseInputEnabled(false)
panel.Paint = function(_, pw, ph)
local stripes = flagColors[factionID]
if not stripes then return end
for i, col in ipairs(stripes) do
surface.SetDrawColor(col)
if factionID == "france" then
surface.DrawRect((i - 1) * pw / 3, 0, pw / 3 + 1, ph)
else
surface.DrawRect(0, (i - 1) * ph / 3, pw, ph / 3 + 1)
end
end
end
return panel
end


function MRPUI.SetPreviewIdle(ent)
local idle = ent:LookupSequence("idle_all_01")
local yaw = 0
if idle < 0 then
idle = ent:LookupSequence("idle")

if idle >= 0 and ent:GetSequenceCount() == 2 and string.StartWith(ent:GetModel(), "models/marnal/") then
yaw = 90

local left = ent:LookupBone("ValveBiped.Bip01_L_UpperArm")
local right = ent:LookupBone("ValveBiped.Bip01_R_UpperArm")
if left and right then
ent:ManipulateBoneAngles(left, Angle(27, -6, 0))
ent:ManipulateBoneAngles(right, Angle(-27, 6, 0))
end
end
end
if idle >= 0 then
ent:ResetSequence(idle)
ent:SetCycle(0)
end
return idle, yaw
end

function MRPUI.ModelPreview(parent, modelPath, x, y, w, h, options)
options = options or {}

if options.grounded then
local sw, sh = math.floor(w * 0.48), math.floor(h * 0.07)
local shadow = vgui.Create("DPanel", parent)
shadow:SetPos(x + math.floor(w * 0.26), y + math.floor(h * 0.84))
shadow:SetSize(sw, sh)
shadow:SetMouseInputEnabled(false)
local rings = MRPUI.BuildPreviewShadow(sw * 0.5, sh * 0.5, sw * 0.5, sh * 0.5, 7, 0.11)
shadow.Paint = function()
MRPUI.DrawPreviewShadow(rings, 1, 10, 2)
end
end

local panel = vgui.Create("DModelPanel", parent)
panel:SetPos(x, y)
panel:SetSize(w, h)
panel:SetMouseInputEnabled(options.interactive == true)
local safeModel = (isstring(modelPath) and modelPath ~= "" and (not util.IsValidModel or util.IsValidModel(modelPath)))
and modelPath or "models/player/Group01/male_07.mdl"
panel:SetModel(safeModel)
panel:SetFOV(options.head and 35 or 33)

local drawModel = panel.DrawModel
panel.DrawModel = function(self)

local ranks = ParadoxMRP.Ranks
if ranks and ranks.SyncKepi then ranks.SyncKepi(self:GetEntity()) end
local alpha = surface.GetAlphaMultiplier()
if alpha >= 1 then return drawModel(self) end
local blend = render.GetBlend()
render.SetBlend(blend * alpha)
drawModel(self)
render.SetBlend(blend)
end
panel:SetAmbientLight(options.shadow and Color(17, 22, 32) or Color(92, 102, 118))
panel:SetDirectionalLight(BOX_FRONT, options.shadow and Color(42, 53, 72) or Color(218, 214, 206))
panel:SetDirectionalLight(BOX_TOP, options.shadow and Color(43, 54, 70) or C.gold)
panel:SetDirectionalLight(BOX_RIGHT, Color(110, 126, 148))

local ent = panel:GetEntity()
if not IsValid(ent) then return panel end

if isnumber(options.skin) then ent:SetSkin(options.skin) end
local idle, yaw = MRPUI.SetPreviewIdle(ent)
ent:SetupBones()

local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
local headPos = bone and select(1, ent:GetBonePosition(bone))
local z = (headPos and headPos.z > 30) and headPos.z or 64

if bone then ent:SetEyeTarget(Vector(160, 0, z)) end

local tanHalfFov = math.tan(math.rad(16.5))

local function computeCameraMode(mode)
if h <= 0 then
return Vector(0, 0, z - 16), Vector(80, 0, 0)
end

if mode == "body" then
local span = 86
local above = 10 + (options.headroom or 0.06) * span
local dist = span * w / h / (2 * tanHalfFov)

return Vector(0, 0, z + above - span * 0.5), Vector(dist, 0, 2)
end

if mode == "head" then
local span = 26
local above = 9 + 0.08 * span
local dist = span * w / h / (2 * tanHalfFov)

return Vector(0, 0, z + above - span * 0.5), Vector(dist, 0, 0)
end

local span = 54
local above = 10 + (options.headroom or 0.045) * span
local dist = span * w / h / (2 * tanHalfFov)

return Vector(0, 0, z + above - span * 0.5), Vector(dist, 0, 0)
end

local function computeView(isPortrait)
if options.bust and not isPortrait and h > 0 then
return computeCameraMode("bust")
end

local look = Vector(0, 0, options.head and (z + 1) or (z - (isPortrait and 4 or 27)))
local dist = options.head and 34 or (isPortrait and 52 or 116)

if not options.head and h > 0 then
dist = dist * math.Clamp((w / h) * 1.55, 0.72, 1.35)
end

return look, Vector(dist, -dist * 0.10, options.head and 0 or 3)
end

local portraitMode = options.portrait == true
local cameraMode = options.cameraMode
local look, camera

if cameraMode then
look, camera = computeCameraMode(cameraMode)
else
look, camera = computeView(portraitMode)
end

local curLook = Vector(look.x, look.y, look.z)
local curCam = Vector(camera.x, camera.y, camera.z)
local fromLook = Vector(look.x, look.y, look.z)
local fromCam = Vector(camera.x, camera.y, camera.z)
local toLook = Vector(look.x, look.y, look.z)
local toCam = Vector(camera.x, camera.y, camera.z)
local camPosScratch = Vector(look.x + camera.x, look.y + camera.y, look.z + camera.z)
local camAnimStart, camAnimDur = 0, 0

local function applyCamera(self, zoomFactor)
camPosScratch:SetUnpacked(
curLook.x + curCam.x * zoomFactor,
curLook.y + curCam.y * zoomFactor,
curLook.z + curCam.z * zoomFactor
)
self:SetLookAt(curLook)
self:SetCamPos(camPosScratch)
end

applyCamera(panel, 1)

if options.shadow then
panel.PreDrawModel = function()
if not silhouetteMat:IsError() then render.MaterialOverride(silhouetteMat) end
render.SetColorModulation(0.22 * options.shadow, 0.34 * options.shadow, 0.50 * options.shadow)
end
panel.PostDrawModel = function()
render.MaterialOverride(nil)
render.SetColorModulation(1, 1, 1)
end
end

local angle = yaw + (options.angle or (options.bust and -13 or 0))
local entAngle = Angle(0, angle, 0)
local targetZoom, zoom = 1, 1

panel.SetPortraitMode = function(self, enabled)
portraitMode = enabled == true
cameraMode = nil
camAnimDur = 0
look, camera = computeView(portraitMode)
curLook:SetUnpacked(look.x, look.y, look.z)
curCam:SetUnpacked(camera.x, camera.y, camera.z)
toLook:SetUnpacked(look.x, look.y, look.z)
toCam:SetUnpacked(camera.x, camera.y, camera.z)
applyCamera(self, zoom)
end

panel.SetCameraMode = function(self, mode, instant)
if mode ~= "body" and mode ~= "bust" and mode ~= "head" then return end

cameraMode = mode
targetZoom = 1
local nextLook, nextCam = computeCameraMode(mode)

if instant or UI.Options.reducedMotion then
zoom = 1
camAnimDur = 0
curLook:SetUnpacked(nextLook.x, nextLook.y, nextLook.z)
curCam:SetUnpacked(nextCam.x, nextCam.y, nextCam.z)
toLook:SetUnpacked(nextLook.x, nextLook.y, nextLook.z)
toCam:SetUnpacked(nextCam.x, nextCam.y, nextCam.z)
applyCamera(self, zoom)

return
end

fromLook:SetUnpacked(curLook.x, curLook.y, curLook.z)
fromCam:SetUnpacked(curCam.x, curCam.y, curCam.z)
toLook:SetUnpacked(nextLook.x, nextLook.y, nextLook.z)
toCam:SetUnpacked(nextCam.x, nextCam.y, nextCam.z)
camAnimStart = RealTime()
camAnimDur = 0.22
end

panel.GetCameraMode = function()
return cameraMode
end

if options.interactive then
panel.OnMousePressed = function(self, key)
if key ~= MOUSE_LEFT then return end
self.dragX = gui.MouseX()
self.rotated = true
self:MouseCapture(true)
end
panel.OnMouseReleased = function(self)
self.dragX = nil
self:MouseCapture(false)
end

if not options.noWheelZoom then
panel.OnMouseWheeled = function(_, scroll)
targetZoom = math.Clamp(targetZoom - scroll * 0.065, 0.84, 1.20)

return true
end
end
end

panel.LayoutEntity = function(self, entity)
if self.dragX then
local xNow = gui.MouseX()
angle = angle + (xNow - self.dragX) * 0.55
self.dragX = xNow
end

entAngle.y = angle
entity:SetAngles(entAngle)
local camDirty = false

if camAnimDur > 0 then
local frac = math.Clamp((RealTime() - camAnimStart) / camAnimDur, 0, 1)
local ease = 1 - (1 - frac) ^ 3
curLook:SetUnpacked(
Lerp(ease, fromLook.x, toLook.x),
Lerp(ease, fromLook.y, toLook.y),
Lerp(ease, fromLook.z, toLook.z)
)
curCam:SetUnpacked(
Lerp(ease, fromCam.x, toCam.x),
Lerp(ease, fromCam.y, toCam.y),
Lerp(ease, fromCam.z, toCam.z)
)

if frac >= 1 then camAnimDur = 0 end

camDirty = true
end

if zoom ~= targetZoom then
zoom = Lerp(1 - math.exp(-RealFrameTime() * 12), zoom, targetZoom)

if math.abs(zoom - targetZoom) < 0.002 then zoom = targetZoom end

camDirty = true
end

if camDirty then
applyCamera(self, zoom)
end

if not options.head and not options.shadow and idle >= 0 then
entity:FrameAdvance()
end
end

return panel
end



local function fitConfirmation(window, scroll, label)
label:SetAutoStretchVertical(true)
local layout = label.PerformLayout
label.PerformLayout = function(self, ...)
layout(self, ...)
if not IsValid(window) or not IsValid(scroll) then return end
local excess = scroll:GetTall() - self:GetTall()
if self:GetTall() <= 0 or excess <= UI.Scale(8) then return end
local height = math.max(UI.Scale(232), window:GetTall() - excess + UI.Scale(8))
if height >= window:GetTall() then return end
window:SetTall(height)
window:Center()
end
label:InvalidateLayout()
end

local function applyConfirmPanelTweaks(window, panel)
for _, button in ipairs(panel:GetChildren()) do
if button.paradoxVariant == "secondary" and button:GetText() == "Cancel" then
button:SetText("Annuler")
end
end

if not panel.GetCanvas then return end

for _, label in ipairs(panel:GetCanvas():GetChildren()) do
if label.SetAutoStretchVertical then fitConfirmation(window, panel, label) end
end
end

function MRPUI.Confirm(title, message, onConfirm)
local window = UI.Confirm(title or "Confirmation", message or "", "Confirmer", onConfirm or function() end)


for _, panel in ipairs(window.Body:GetChildren()) do
applyConfirmPanelTweaks(window, panel)
end

return window
end

