-- oink.industries
-- lua source: @militaryrp/gamemode/modules/vehicles/cl_vehicles.lua

local UI, M, V = Paradox.UI, ParadoxMRP.UI, ParadoxMRP.Vehicles
local R, C, S = UI.Renderer, UI.Theme.colors, ParadoxMRP.F4._cl

local SHEET_TOP = M.ThemeSwatch("surface", 242)
local SHEET_BOT = M.ThemeSwatch("input", 246)
local CARD_BG = M.ThemeSwatch("raised", 198)
local CARD_BG_HOVER = M.ThemeSwatch("hover", 224)
local ROW_HEADER_BG = M.ThemeSwatch("input", 232)
local ROW_ALT_BG = M.ThemeSwatch("surface", 210)
local GLOW_COL = M.ThemeSwatch("selected", 0)
local THUMB_TOP = M.ThemeSwatch("raised", 110)
local THUMB_BOT = M.ThemeSwatch("input", 180)
local NAV_TOP = M.ThemeSwatch("canvas", 156)
local NAV_BOT = M.ThemeSwatch("surface", 24)
local BADGE_WARN_BG = Color(58, 52, 34, 215)
local BADGE_OK_BG = Color(24, 58, 48, 220)
local MODEL_AMBIENT = Color(107, 117, 133)
local MODEL_KEY = Color(245, 240, 230)
local MODEL_TOP = Color(224, 232, 245)
local MODEL_FILL = Color(107, 128, 153)

local WALLPAPER_FR = Material("paradox_mrp/computer/wallpaper_fr.png", "smooth")
local WALLPAPER_RU = Material("paradox_mrp/computer/wallpaper_ru.png", "smooth")
local MAT_WHITE = Material("vgui/white")
local BACKDROP_WHITE = Color(255, 255, 255)
local BACKDROP_FALLBACK = Color(10, 15, 20)
local BACKDROP_VEIL = Color(10, 15, 20, 198)
local VIGNETTE_R, VIGNETTE_G, VIGNETTE_B = 6, 10, 14
local VIGNETTE_EDGE_ALPHA = 115
local VIGNETTE_STEPS = 20
local VIGNETTE_CENTER_U = 0.48
local VIGNETTE_CENTER_V = 0.46

local STAGE_FOV = 32
local STAGE_PITCH = 8
local SOURCE_FOV_ASPECT = 0.75
local MAX_BODY_HEIGHT_RATIO = 0.56
local LOOK_Z_BIAS = -0.10
local STAGE_FILL_W = 0.80
local ORDER_FILL_W = 0.84
local STAGE_FILL_H = 0.83
local DEPTH_WEIGHT = 0.22
local SHADOW_EXPAND_X = 1.15
local SHADOW_EXPAND_Y = 1.25
local LVS_WHEEL_BASE_YAW = -90
local LVS_WHEEL_BASE_ANG = Angle(0, LVS_WHEEL_BASE_YAW, 0)

local backdropVignette
local vignetteW = 0
local vignetteH = 0

local LABELS = {
Request = "DEMANDER AU RÉGIMENT",
Spawn = "SORTIR LE VÉHICULE",
Store = "RANGER LE VÉHICULE",
Buy = "ACHETER SUR MES FONDS",
Repair = "RÉPARER SUR MES FONDS",
RepairUnit = "RÉPARER VIA LE RÉGIMENT",
}

local STATUSES = {
sale = "À ACQUÉRIR",
ready = "DISPONIBLE",
spawned = "DÉPLOYÉ",
destroyed = "DÉTRUIT",
deploying = "EN SORTIE",
}

local ORDER_STATUSES = {
pending = "EN ATTENTE",
rejected = "REFUSÉE",
approved = "APPROUVÉE",
cancelled = "ANNULÉE",
}

local CATEGORY_USAGE = {
light = "Patrouille",
armored = "Blindé",
heavy = "Blindé lourd",
air = "Aérien",
artillery = "Artillerie",
}

local CATEGORY_SHORT = {
light = "Véhicule léger",
armored = "Blindé léger",
heavy = "Char lourd",
air = "Aéronef",
artillery = "Artillerie",
}

local CATEGORY_ICON = {
light = "truck",
armored = "shield",
heavy = "shield",
air = "crosshair",
artillery = "crosshair",
}

local CATEGORY_TAG = {
light = "LÉGER",
armored = "BLINDÉ",
heavy = "LOURD",
air = "AÉRIEN",
artillery = "ARTILL.",
}

local ACTIONS = {sale = "Request", ready = "Spawn", spawned = "Store", destroyed = "Repair"}
local ALTERNATIVES = {sale = "Buy", destroyed = "RepairUnit"}

local PROMPTS = {
Request = {"Demande au régiment", "Transmettre la demande au régiment ? Aucun débit immédiat."},
Buy = {"Achat personnel", "Débiter mon portefeuille et annuler toute demande en cours pour ce véhicule ?"},
Repair = {"Réparation personnelle", "Débiter mon portefeuille pour remettre ce véhicule en service ?"},
RepairUnit = {"Réparation régimentaire", "Débiter la trésorerie du régiment pour cette réparation ?"},
}

local window
local ordersWindow

local ESCAPE_HOOK = "ParadoxMRP:VehiclesEscape"
local ESCAPE_SUPPRESS_SECONDS = 0.30
local escWasDown = false
local wasGameUIOpen = false
local escSuppressUntil = 0
local escHookActive = false

local function currentSysTime()
return isfunction(SysTime) and SysTime() or RealTime()
end

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escHookActive = false
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function activeEscapeWindow()
if IsValid(ordersWindow) then return ordersWindow end

if IsValid(window) then return window end

return nil
end

local function closeModalRef(root, field)
local modal = root[field]

if not IsValid(modal) then return false end

root[field] = nil

if modal.Close then
modal:Close()
else
modal:Remove()
end

return true
end

local function handleEscape(root)
if not IsValid(root) or root.mrpClosing then return end

local frame = isfunction(FrameNumber) and FrameNumber() or nil

if frame ~= nil and root.lastEscFrame == frame then
if gui and gui.HideGameUI then gui.HideGameUI() end

return
end

if frame ~= nil then root.lastEscFrame = frame end

escWasDown = true
wasGameUIOpen = false
escSuppressUntil = currentSysTime() + ESCAPE_SUPPRESS_SECONDS

if gui and gui.HideGameUI then gui.HideGameUI() end

if closeModalRef(root, "menu") then return end

if closeModalRef(root, "confirm") then return end

M.CloseOverlay(root)
end

local function attachEscapeHook()
if escHookActive then return end

escHookActive = true
escWasDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = currentSysTime()
local escDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
local gameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

local active = activeEscapeWindow()

if not active or active.mrpClosing then
if escRising or now >= escSuppressUntil then
detachEscapeHook()

return
end

if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if now < escSuppressUntil then
if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleEscape(active)
end
end)
end

local function isPending(item)
return item.status == "sale" and item.pending
end

local function mounted(path)
return isstring(path) and path:lower():match("^models/.+%.mdl$")
and not path:find("..", 1, true) and util.IsValidModel(path)
end

local function action(item, secondary)
if not item.action or item.action ~= ACTIONS[item.status] then return end

if item.status == "sale" or item.status == "destroyed" then
local price = item.status == "sale" and item.price or item.fee

if not isnumber(price) or price < 0 or price % 1 ~= 0 then return end
end

if secondary then
if item.alternate == ALTERNATIVES[item.status] then return item.alternate end
elseif not isPending(item) then
return item.action
end
end

local function availableAction(item)
return action(item) or action(item, true)
end

local function owner(data)
local ply = LocalPlayer()
local char = IsValid(ply) and ply:GetChar()

if char and ply:Alive() and ply:GetCharID() == data.characterID and char:GetFaction() == data.faction then
return char
end
end

local function regimentShort(char)
if not char or not char.GetRegimentID then return "" end

local unit = ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[char:GetRegimentID()]

if unit and unit.short then return unit.short end

local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(char:GetFaction())

return faction and faction.regimentShort or ""
end

local function deriveUsage(item)
local lower = string.lower(item.class or "")

if lower:find("vabm", 1, true) or lower:find("med", 1, true) then
return "Secours"
end

if lower:find("cargo", 1, true) or lower:find("troop", 1, true)
or lower:find("fuel", 1, true) or lower:find("vbmr", 1, true) then
return "Transport"
end

if lower:find("bearcat", 1, true) or lower:find("falcatus", 1, true) then
return "Intervention"
end

if lower:find("vbl", 1, true) or lower:find("brdm", 1, true) or lower:find("jaguar", 1, true) then
return "Reconnaissance"
end

if item.category and CATEGORY_USAGE[item.category] then
return CATEGORY_USAGE[item.category]
end

return "Patrouille"
end

local function itemBadgeInfo(item)
if isPending(item) then
return "EN ATTENTE", BADGE_WARN_BG, C.warning
end

if item.reason == "Permis requis." then
return "PERMIS REQUIS", BADGE_WARN_BG, C.warning
end

if item.status == "destroyed" then
return "DÉTRUIT", C.errorTint, C.danger
end

if item.status == "spawned" or item.status == "deploying" then
return STATUSES[item.status], BADGE_WARN_BG, C.warning
end

if item.status == "ready" then
return "DISPONIBLE", BADGE_OK_BG, C.success
end

if availableAction(item) then
return STATUSES[item.status] or "À ACQUÉRIR", C.selected, C.goldHover
end

return STATUSES[item.status] or "INDISPONIBLE", C.raised, C.muted
end

local function orderBadgeInfo(status)
local label = ORDER_STATUSES[status] or S.upper(tostring(status or ""))

if status == "pending" then
return label, BADGE_WARN_BG, C.warning
end

if status == "rejected" then
return label, C.errorTint, C.danger
end

if status == "approved" then
return label, BADGE_OK_BG, C.success
end

return label, C.raised, C.muted
end

local function measureBadge(text, u)
return math.max(u(86), M.TextWidth(text, "meta") + u(22))
end

local function drawBadge(x, y, text, bgColor, textColor, u, precomputedW, badgeH)
local bw = precomputedW or measureBadge(text, u)
local bh = badgeH or u(32)
R.Rect(x, y, bw, bh, 0, bgColor)
M.DrawText(text, "meta", x + u(11), y + bh * 0.5, textColor, 0, 1)

return bw
end

local function drawTacticalTile(x, y, w, h, iconName, tagText, accentCol, isSelected, u)
R.Gradient(x, y, w, h, 0, THUMB_TOP, THUMB_BOT, true)
R.Outline(x, y, w, h, 0, isSelected and C.gold or C.border, 1)
R.Rect(x, y, u(3), h, 0, accentCol)

local iconSize = math.floor(math.min(w, h) * 0.36)
local iconY = tagText ~= "" and (y + math.floor((h - iconSize) * 0.36)) or (y + math.floor((h - iconSize) * 0.5))
UI.Icon(iconName, x + math.floor((w - iconSize) * 0.5), iconY, iconSize, isSelected and C.text or accentCol)

if tagText ~= "" then
M.DrawText(tagText, "meta", x + w * 0.5, y + h - u(14), C.muted, 1, 1)
end
end

local function drawFicheSurface(w, h)
R.Gradient(0, 0, w, h, 0, SHEET_TOP, SHEET_BOT, true)
R.Outline(0, 0, w, h, 0, C.border, 1)
end

local function getFactionWallpaper(factionID)
local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(factionID)
local key = faction and faction.flagKey or factionID

if key == "ru" or key == "russie" then
return WALLPAPER_RU
end

return WALLPAPER_FR
end

local function ensureBackdropVignette(w, h)
if not Mesh or not mesh or w <= 0 or h <= 0 then return end

if backdropVignette and vignetteW == w and vignetteH == h then return end

if backdropVignette then
backdropVignette:Destroy()
end

backdropVignette = Mesh()
vignetteW, vignetteH = w, h

local pos = Vector(0, 0, 0)

local function pushVertex(i, j)
local u = i / VIGNETTE_STEPS
local v = j / VIGNETTE_STEPS
local dx = (u - VIGNETTE_CENTER_U) / 0.62
local dy = (v - VIGNETTE_CENTER_V) / 0.62
local radial = math.min(1, math.sqrt(dx * dx + dy * dy))
local alpha = math.floor(VIGNETTE_EDGE_ALPHA * radial * radial)
pos:SetUnpacked(u * w, v * h, 0)
mesh.Position(pos)
mesh.Color(VIGNETTE_R, VIGNETTE_G, VIGNETTE_B, alpha)
mesh.AdvanceVertex()
end

mesh.Begin(backdropVignette, MATERIAL_TRIANGLES, VIGNETTE_STEPS * VIGNETTE_STEPS * 2)

for j = 0, VIGNETTE_STEPS - 1 do
for i = 0, VIGNETTE_STEPS - 1 do
pushVertex(i, j)
pushVertex(i + 1, j)
pushVertex(i + 1, j + 1)
pushVertex(i, j)
pushVertex(i + 1, j + 1)
pushVertex(i, j + 1)
end
end

mesh.End()
end

local function paintAtmosphericBackdrop(mat, w, h)
if w <= 0 or h <= 0 then return end

if not mat or mat:IsError() then
surface.SetDrawColor(BACKDROP_FALLBACK)
surface.DrawRect(0, 0, w, h)
else
local mw, mh = mat:Width(), mat:Height()

if mw <= 0 or mh <= 0 then
mw, mh = 1920, 1080
end

local coverScale = math.max(w / mw, h / mh)
local dw = math.ceil(mw * coverScale)
local dh = math.ceil(mh * coverScale)
local dx = math.floor((w - dw) * 0.5)
local dy = math.floor((h - dh) * 0.5)

surface.SetMaterial(mat)
surface.SetDrawColor(BACKDROP_WHITE)
surface.DrawTexturedRect(dx, dy, dw, dh)
end

surface.SetDrawColor(BACKDROP_VEIL)
surface.DrawRect(0, 0, w, h)

if backdropVignette then
local prevBlend = render.GetBlend()
render.SetMaterial(MAT_WHITE)
render.SetBlend(prevBlend * surface.GetAlphaMultiplier())
backdropVignette:Draw()
render.SetBlend(prevBlend)
end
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

local function expandBoundsWithWheel(lo, hi, wLo, wHi, pose)
local span = wHi - wLo

if span:LengthSqr() <= 0.01 then return end

local lc = (wLo + wHi) * 0.5
local wc = LocalToWorld(lc, angle_zero, pose.pos, pose.ang)
local hx = math.abs(span.x) * 0.5
local hy = math.abs(span.y) * 0.5
local hz = math.abs(span.z) * 0.5
local fwd = pose.ang:Forward()
local right = pose.ang:Right()
local up = pose.ang:Up()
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

local function computeModelFraming(ent, wheel, poses, w, h, fillW)
local lo = Vector(-64, -36, 0)
local hi = Vector(64, 36, 56)

if IsValid(ent) then
local rawLo, rawHi = ent:GetRenderBounds()

if rawLo and rawHi then
local bx = (rawHi.x or 0) - (rawLo.x or 0)
local by = (rawHi.y or 0) - (rawLo.y or 0)
local bz = (rawHi.z or 0) - (rawLo.z or 0)

if bx * bx + by * by + bz * bz > 0.01 then
lo = Vector(rawLo.x or 0, rawLo.y or 0, rawLo.z or 0)
hi = Vector(rawHi.x or 0, rawHi.y or 0, rawHi.z or 0)
end
end
end

if IsValid(wheel) and wheel.GetRenderBounds and LocalToWorld and istable(poses) then
local wLo, wHi = wheel:GetRenderBounds()

if wLo and wHi then
for i = 1, #poses do
expandBoundsWithWheel(lo, hi, wLo, wHi, poses[i])
end
end
end

local spanX = (hi.x or 0) - (lo.x or 0)
local spanY = (hi.y or 0) - (lo.y or 0)
local spanZ = (hi.z or 0) - (lo.z or 0)
local horizMax = math.max(spanX, spanY)
local bodySpanZ = math.min(spanZ, horizMax * MAX_BODY_HEIGHT_RATIO)
local center = Vector(
((lo.x or 0) + (hi.x or 0)) * 0.5,
((lo.y or 0) + (hi.y or 0)) * 0.5,
(lo.z or 0) + bodySpanZ * (0.5 + LOOK_Z_BIAS)
)
local defaultYaw = spanY > spanX and 134 or 42

local safeW = math.max(w or 1, 1)
local safeH = math.max(h or 1, 1)
local tanHalfV = math.tan(math.rad(STAGE_FOV * 0.5)) * SOURCE_FOV_ASPECT
local tanHalfH = tanHalfV * (safeW / safeH)

local pitchRad = math.rad(STAGE_PITCH)
local yawRad = math.rad(defaultYaw)
local cosP = math.cos(pitchRad)
local sinP = math.sin(pitchRad)
local cosY = math.cos(yawRad)
local sinY = math.sin(yawRad)

local fx = cosP * cosY
local fy = cosP * sinY
local fz = -sinP
local rx = sinY
local ry = -cosY
local ux = sinP * cosY
local uy = sinP * sinY
local uz = cosP

local hx = spanX * 0.5
local hy = spanY * 0.5
local hz = bodySpanZ * 0.5

local projW = math.abs(rx) * hx + math.abs(ry) * hy
local projH = math.abs(ux) * hx + math.abs(uy) * hy + math.abs(uz) * hz
local projD = math.abs(fx) * hx + math.abs(fy) * hy + math.abs(fz) * hz

local distW = projW / (tanHalfH * fillW) + projD * DEPTH_WEIGHT
local distH = projH / (tanHalfV * STAGE_FILL_H) + projD * DEPTH_WEIGHT
local baseDistance = math.max(distW, distH, 32)

local camX = (center.x or 0) - fx * baseDistance
local camY = (center.y or 0) - fy * baseDistance
local camZ = (center.z or 0) - fz * baseDistance
local wx = hx * 0.84
local wy = hy * 0.92
local gz = lo.z or 0
local minX, maxX, minY, maxY

local function projectGroundCorner(sx, sy)
local dx = (center.x or 0) + sx * wx - camX
local dy = (center.y or 0) + sy * wy - camY
local dz = gz - camZ
local zc = dx * fx + dy * fy + dz * fz

if zc <= 1 then return end

local xc = dx * rx + dy * ry
local yc = dx * ux + dy * uy + dz * uz
local px = safeW * 0.5 + (xc / (zc * tanHalfH)) * (safeW * 0.5)
local py = safeH * 0.5 - (yc / (zc * tanHalfV)) * (safeH * 0.5)

if not minX or px < minX then minX = px end

if not maxX or px > maxX then maxX = px end

if not minY or py < minY then minY = py end

if not maxY or py > maxY then maxY = py end
end

projectGroundCorner(-1, -1)
projectGroundCorner(1, -1)
projectGroundCorner(-1, 1)
projectGroundCorner(1, 1)

local shadowMetrics = {
cx = minX and ((minX + maxX) * 0.5) or (safeW * 0.5),
cy = minY and math.Clamp((minY + maxY) * 0.5, safeH * 0.45, safeH * 0.92) or (safeH * 0.74),
rx = minX and math.Clamp((maxX - minX) * 0.5 * SHADOW_EXPAND_X, safeW * 0.16, safeW * 0.44)
or (safeW * 0.34),
ry = minY and math.Clamp((maxY - minY) * 0.5 * SHADOW_EXPAND_Y, safeH * 0.06, safeH * 0.22)
or (safeH * 0.12),
}

return center, baseDistance, defaultYaw, shadowMetrics
end

local function resolveWheelSpec(className, modelPath)
local spec = className and V.WheelPreviews and V.WheelPreviews[className] or nil

if not spec or spec.model ~= modelPath or not mounted(spec.wheel) then
return nil
end

return spec
end

local function resolveLvsWheelAngle(pt)
if isfunction(LocalToWorld) then
local rawAng = Angle(pt[4], pt[5], pt[6])

return select(2, LocalToWorld(vector_origin, rawAng, vector_origin, LVS_WHEEL_BASE_ANG))
end

return Angle(pt[4], pt[5] + LVS_WHEEL_BASE_YAW, pt[6])
end

local function createModelPanel(parent, x, y, w, h, modelPath, spec, interactive)
local panel = vgui.Create("DModelPanel", parent)
UI.Place(panel, x, y, w, h)
panel:SetFOV(STAGE_FOV)
panel:SetAmbientLight(MODEL_AMBIENT)
panel:SetDirectionalLight(BOX_FRONT, MODEL_KEY)
panel:SetDirectionalLight(BOX_TOP, MODEL_TOP)
panel:SetDirectionalLight(BOX_RIGHT, MODEL_FILL)
panel:SetDirectionalLight(BOX_LEFT, MODEL_FILL)

if interactive then
panel:SetCursor("sizewe")
else
panel:SetMouseInputEnabled(false)
end

panel:SetModel(modelPath)
panel.LayoutEntity = function() end

local wheel
local poses

if spec then
wheel = ClientsideModel(spec.wheel, RENDERGROUP_OPAQUE)

if IsValid(wheel) then
wheel:SetNoDraw(true)
poses = {}

for i, pt in ipairs(spec.points) do
poses[i] = {
pos = Vector(pt[1], pt[2], pt[3]),
ang = resolveLvsWheelAngle(pt),
}
end

panel.PostDrawModel = function()
if not IsValid(wheel) then return end

for i = 1, #poses do
local pose = poses[i]
wheel:SetPos(pose.pos)
wheel:SetAngles(pose.ang)
wheel:SetupBones()
wheel:DrawModel()
end
end

local baseOnRemove = panel.OnRemove

panel.OnRemove = function(self)
if IsValid(wheel) then wheel:Remove() end

if isfunction(baseOnRemove) then
baseOnRemove(self)
end
end
end
end

local fillW = interactive and STAGE_FILL_W or ORDER_FILL_W
local center, baseDistance, defaultYaw, shadowMetrics = computeModelFraming(
panel:GetEntity(),
wheel,
poses,
w,
h,
fillW
)
panel.mrpShadowMetrics = shadowMetrics

local yaw, pitch, zoom = defaultYaw, STAGE_PITCH, 1

local function updateCamera()
if not IsValid(panel) then return end

local dist = baseDistance * zoom
local pRad = math.rad(pitch)
local yRad = math.rad(yaw)
local cosP = math.cos(pRad)
local camPos = Vector(
(center.x or 0) - cosP * math.cos(yRad) * dist,
(center.y or 0) - cosP * math.sin(yRad) * dist,
(center.z or 0) + math.sin(pRad) * dist
)
panel:SetLookAt(center)
panel:SetCamPos(camPos)
end

if interactive then
local dragX, dragY

panel.OnMousePressed = function(self, key)
if key ~= MOUSE_LEFT then return end

dragX, dragY = gui.MouseX(), gui.MouseY()
self:MouseCapture(true)
end

panel.OnCursorMoved = function()
if not dragX then return end

local mx, my = gui.MouseX(), gui.MouseY()
yaw = yaw + (mx - dragX) * 0.55
pitch = math.Clamp(pitch + (my - dragY) * 0.22, -4, 36)
dragX, dragY = mx, my
updateCamera()
end

panel.OnMouseReleased = function(self)
dragX, dragY = nil, nil
self:MouseCapture(false)
end

panel.OnMouseWheeled = function(_, delta)
zoom = math.Clamp(zoom - delta * 0.08, 0.62, 1.55)
updateCamera()

return true
end
end

updateCamera()

return panel
end

local function submit(root, data, item, secondary)
local suffix = action(item, secondary)

if not suffix or not IsValid(root) or root ~= window or root.data ~= data
or root.selected ~= item or root.busy or not owner(data) then return end

root.busy = true
root.waitSince = RealTime()
root.updateAction()
net.Start("ParadoxMRP:Garage" .. suffix)
net.WriteString(data.garageID)
net.WriteString(item.class)
net.WriteUInt(data.characterID, 32)
net.WriteUInt(data.token, 32)
net.WriteUInt(data.sequence, 32)
net.SendToServer()
end

local function activate(root, secondary)
local data, item = root.data, root.selected

if not item or root.busy or IsValid(root.confirm) or not owner(root.data) then return end

local suffix = action(item, secondary)

if not suffix then return end

local prompt = PROMPTS[suffix]

if not prompt then return submit(root, data, item, secondary) end

local amount = ParadoxMRP.FormatMoney(item.fee or item.price, data.faction)
root.confirm = M.Confirm(prompt[1], item.name .. " · " .. amount .. "\n" .. prompt[2], function()
submit(root, data, item, secondary)
end)
end

local function paintShellChrome(body, w, u, titleText, charName, clockText)
R.Gradient(0, 0, w, u(115), 0, NAV_TOP, NAV_BOT, true)
M.DrawBrand(u(40), u(58), u(56))
R.Rect(u(104), u(36), 1, u(44), 0, C.line)
R.Rect(0, u(115), w, 1, 0, C.line)
M.DrawText(titleText, "heading", u(129), u(58), C.text, 0, 1)
M.DrawText(charName, "action", u(1656), u(58), C.text, 2, 1)
UI.Icon("user", u(1674), u(46), u(24), C.text)

R.Rect(0, u(992), w, 1, 0, C.line)
R.Outline(0, u(1021), u(74), u(30), 0, C.muted, 1)
M.DrawText("ÉCHAP", "footerKey", u(37), u(1036), C.text, 1, 1)
M.DrawText("Terminer la conversation", "footerLabel", u(90), u(1036), C.muted, 0, 1)
UI.Icon("clock", u(1686), u(1024), u(24), C.text)
M.DrawText(clockText, "meta", u(1776), u(1036), C.muted, 2, 1)
end

local function setupShellHeader(root, body, u, char, titleText, extraPaint)
local name = M.FitText(S.upper(char:GetName()), M.Font("action"), u(420))
local close = M.LayoutButton(body)
local clearance = u(115) - u(48)
close.mrpHalfEdge = clearance % 2 == 1
UI.Place(close, u(1728), math.floor(clearance * 0.5), u(48), u(48) + clearance % 2)
close:SetText("")
close.paradoxVariant, close.paradoxIcon = "icon", "close"
close.DoClick = function() M.CloseOverlay(root) end

local footerBack = vgui.Create("DButton", body)
UI.Place(footerBack, 0, u(1008), u(310), u(58))
footerBack:SetText("")
footerBack.Paint = function() end
footerBack.DoClick = function() M.CloseOverlay(root) end

local timeText, nextClock = os.date("%H:%M"), RealTime() + 1

body.Paint = function(self, w, h)
if RealTime() >= nextClock then
timeText, nextClock = os.date("%H:%M"), RealTime() + 1
end

paintShellChrome(self, w, u, titleText, name, timeText)

if extraPaint then
extraPaint(w, h)
end
end
end

local function buildStagePreview(body, u)
local host = vgui.Create("EditablePanel", body)
UI.Place(host, u(440), u(176), u(811), u(722))

local modelPanel
local currentModel
local currentSpec
local glowRings
local shadowRings
local ringW = 0
local viewH = u(664)

local function rebuildStageShadows(w, metrics)
if not M.BuildPreviewShadow or w <= 0 or viewH <= 0 then return end

ringW = w
glowRings = M.BuildPreviewShadow(w * 0.5, viewH * 0.46, w * 0.44, viewH * 0.42, 8, 0.105)

if metrics then
shadowRings = M.BuildPreviewShadow(metrics.cx, metrics.cy, metrics.rx, metrics.ry, 6, 0.13)
else
shadowRings = M.BuildPreviewShadow(w * 0.5, viewH * 0.74, w * 0.34, viewH * 0.12, 6, 0.13)
end
end

local function clearModel()
if IsValid(modelPanel) then
modelPanel:Remove()
end

modelPanel = nil
currentModel = nil
currentSpec = nil
end

host.PerformLayout = function(_, w)
if ringW ~= w then
rebuildStageShadows(w, IsValid(modelPanel) and modelPanel.mrpShadowMetrics or nil)
end
end

host.OnRemove = clearModel
rebuildStageShadows(u(811), nil)

host.Paint = function(_, w)
local alphaMul = surface.GetAlphaMultiplier()
drawAmbientGlow(glowRings, alphaMul)

if shadowRings then
M.DrawPreviewShadow(shadowRings, alphaMul, 14, 6)
end

if not IsValid(modelPanel) then
M.DrawText("Aperçu indisponible", "text18", w * 0.5, viewH * 0.5, C.muted, 1, 1)

return
end

local hintY = u(692)
local startX = math.floor((w - u(238)) * 0.5)
UI.Icon("rotate", startX, hintY - u(11), u(22), C.muted)
M.DrawText("Rotation", "body", startX + u(32), hintY, C.muted, 0, 1)
UI.Icon("zoom", startX + u(156), hintY - u(11), u(22), C.muted)
M.DrawText("Zoom", "body", startX + u(188), hintY, C.muted, 0, 1)
end

return function(item)
host:SetVisible(item ~= nil)
local path = item and item.model
local className = item and item.class

if not mounted(path) then
clearModel()

return
end

local spec = resolveWheelSpec(className, path)

if path == currentModel and spec == currentSpec and IsValid(modelPanel) then
return
end

clearModel()
modelPanel = createModelPanel(host, 0, 0, u(811), viewH, path, spec, true)
currentModel = path
currentSpec = spec
rebuildStageShadows(host.GetWide and host:GetWide() or u(811), modelPanel.mrpShadowMetrics)
end
end

local function styleActionButton(btn, variant, u)
btn.paradoxVariant = variant

if variant == "primary" or variant == "danger" then
if btn.SetContentAlignment then btn:SetContentAlignment(4) end

if btn.SetTextInset then btn:SetTextInset(u(16), 0) end
else
if btn.SetContentAlignment then btn:SetContentAlignment(5) end

if btn.SetTextInset then btn:SetTextInset(0, 0) end
end
end

local function buildDepotDetails(root, body, u, char)
local fiche = vgui.Create("EditablePanel", body)
UI.Place(fiche, u(1268), u(163), u(508), u(782))

local topBtn = M.LayoutButton(fiche)
UI.Place(topBtn, u(32), u(610), u(444), u(56))
styleActionButton(topBtn, "secondary", u)

local mainBtn = M.LayoutButton(fiche)
UI.Place(mainBtn, u(32), u(684), u(444), u(66))
styleActionButton(mainBtn, "primary", u)

local desc = UI.Create("DLabel", fiche)
UI.Place(desc, u(32), u(170), u(444), u(64))
desc:SetFont(M.Font("body"))
desc:SetTextColor(C.muted)
desc:SetWrap(true)
desc:SetContentAlignment(7)

local topSecondaryFlag = false
local mainSecondaryFlag = false

topBtn.DoClick = function() activate(root, topSecondaryFlag) end
mainBtn.DoClick = function() activate(root, mainSecondaryFlag) end

root.updateAction = function()
local item = root.selected
topBtn:SetVisible(false)
mainBtn:SetVisible(item ~= nil)

if not item then return end

local primaryAct = action(item, false)
local altAct = action(item, true)

if item.status == "sale" then
local reqPending = isPending(item)
local reqEnabled = not root.busy and primaryAct ~= nil
local buyEnabled = not root.busy and altAct ~= nil

if altAct then
topSecondaryFlag = false
mainSecondaryFlag = true
topBtn:SetVisible(true)
topBtn:SetEnabled(reqEnabled)
topBtn:SetText(root.busy and "ENVOI…" or (reqPending and "DEMANDE EN COURS" or LABELS.Request))
mainBtn:SetEnabled(buyEnabled)
mainBtn:SetText(root.busy and "ENVOI…" or LABELS.Buy)
else
mainSecondaryFlag = false
mainBtn:SetEnabled(reqEnabled)
mainBtn:SetText(root.busy and "ENVOI…" or (reqPending and "DEMANDE EN COURS"
or (primaryAct and LABELS[primaryAct] or "INDISPONIBLE")))
end

return
end

if item.status == "destroyed" then
topSecondaryFlag = true
mainSecondaryFlag = false
topBtn:SetVisible(altAct ~= nil)
topBtn:SetEnabled(not root.busy and altAct ~= nil)
topBtn:SetText(LABELS[altAct] or "")
mainBtn:SetEnabled(not root.busy and primaryAct ~= nil)
mainBtn:SetText(root.busy and "ENVOI…" or (LABELS[primaryAct] or "INDISPONIBLE"))

return
end

mainSecondaryFlag = false
mainBtn:SetEnabled(not root.busy and primaryAct ~= nil)
mainBtn:SetText(root.busy and "ENVOI…" or (LABELS[primaryAct] or "INDISPONIBLE"))
end

local unitCode = regimentShort(char)

return function(item)
root.selected = item
root.updateAction()
fiche:SetVisible(item ~= nil)

if not item then return end

local tagText, tagBg, tagInk = itemBadgeInfo(item)
local upperName = S.upper(item.name)
local nameFont = M.TextWidth(upperName, "display") <= u(444) and "display"
or M.TextWidth(upperName, "headline") <= u(444) and "headline" or "heading"
local fittedName = M.FitText(upperName, M.Font(nameFont), u(444))

local summaryText

if isstring(item.reason) and item.reason ~= "" then
summaryText = item.reason
elseif isPending(item) then
summaryText = "Votre demande est en attente de validation par le commandement du régiment."
elseif item.status == "sale" then
summaryText = "Achetez ce véhicule ou demandez sa prise en charge par votre régiment."
elseif item.status == "ready" then
summaryText = "Véhicule disponible dans votre parc et prêt au déploiement."
elseif item.status == "spawned" then
summaryText = "Ramenez ce véhicule à proximité du dépôt, vide et à l'arrêt, pour le ranger."
elseif item.status == "destroyed" then
summaryText = "Ce véhicule est détruit. Réglez sa remise en état pour le redéployer."
else
summaryText = "Opération en cours sur ce véhicule."
end

desc:SetText(summaryText)

local catLabel = item.category and CATEGORY_SHORT[item.category] or "Véhicule léger"
local usageLabel = deriveUsage(item)

if item.minRank and item.minRank > 1 then
usageLabel = usageLabel .. " · Rang " .. item.minRank
end

local priceLabel, priceText

if item.status == "sale" and isnumber(item.price) then
priceLabel = "PRIX D'ACQUISITION"
priceText = item.price == 0 and "Gratuit" or ParadoxMRP.FormatMoney(item.price, root.data.faction)
elseif item.status == "destroyed" and isnumber(item.fee) then
priceLabel = "COÛT DE RÉPARATION"
priceText = item.fee == 0 and "Gratuit" or ParadoxMRP.FormatMoney(item.fee, root.data.faction)
end

local tagW = measureBadge(tagText, u)
local rowValMaxW = u(444) - u(168)
local rows = {
{"regiment", "Régiment", M.FitText(unitCode ~= "" and unitCode or "—", M.Font("action"), rowValMaxW)},
{"shield", "Permis", M.FitText(catLabel, M.Font("action"), rowValMaxW)},
{"truck", "Usage", M.FitText(usageLabel, M.Font("action"), rowValMaxW)},
}

fiche.Paint = function(_, fw, fh)
drawFicheSurface(fw, fh)
local px = u(32)
local cw = fw - u(64)

drawBadge(px, u(32), tagText, tagBg, tagInk, u, tagW)
M.DrawText(fittedName, nameFont, px, u(116), C.text, 0, 1)

local sy = u(276)
R.Rect(px, sy, cw, 1, 0, C.border)

for i, row in ipairs(rows) do
local ry = sy + (i - 1) * u(60)
local mid = ry + u(30)
UI.Icon(row[1], px, mid - u(11), u(22), C.muted)
M.DrawText(row[2], "body", px + u(36), mid, C.muted, 0, 1)
M.DrawText(row[3], "action", px + cw, mid, C.text, 2, 1)
R.Rect(px, ry + u(60), cw, 1, 0, C.border)
end

if priceLabel and priceText then
M.DrawText(priceLabel, "meta", px, u(504), C.muted, 0, 1)
M.DrawText(priceText, "headline", px, u(546), C.text, 0, 1)
end
end
end
end

local function buildDepotList(root, body, u, char)
local showDetails = buildDepotDetails(root, body, u, char)
local inspectModel = buildStagePreview(body, u)

local function selectItem(item)
showDetails(item)
inspectModel(item)
end

local entry = UI.SearchEntry(body, "Rechercher un véhicule", true)
local frame = entry:GetParent()
frame:Dock(NODOCK)
UI.Place(frame, 0, u(255), u(364), u(52))
M.StyleSearch(frame, u)

local filter = M.LayoutButton(body)
UI.Place(filter, u(380), u(257), u(48), u(48))
filter:SetText("")
filter:SetTooltip("Filtrer par état")
filter.paradoxVariant, filter.paradoxIcon = "icon", "filter"

local only = UI.CheckBox(body, "Véhicules disponibles uniquement", false)
only.paradoxDirect = false
only:SetFont(M.Font("body"))

if IsValid(only.Label) then
only.Label:SetContentAlignment(4)
end

only.PerformLayout = function(self, w, h)
local side = u(24)
local labelX = u(38)

if IsValid(self.Button) then
self.Button:SetSize(side, side)
self.Button:SetPos(0, math.floor((h - side) * 0.5))
end

if IsValid(self.Label) then
self.Label:SetPos(labelX, 0)
self.Label:SetSize(math.max(1, w - labelX), h)
end
end

UI.Place(only, 0, u(322), u(428), u(40))

if only.InvalidateLayout then
only:InvalidateLayout(true)
end

local scroll = S.scroll(body, 0, u(386), u(428), u(474))
local canvas = scroll:GetCanvas()
canvas:DockPadding(0, 0, 0, 0)

local statusFilter = root.statusFilter

if isstring(root.searchQuery) and root.searchQuery ~= "" then
entry:SetText(root.searchQuery)
end

if root.onlyAvail then
only:SetChecked(true)
end

if statusFilter then
filter:SetToggle(true)
filter:SetTooltip(STATUSES[statusFilter] or "Filtrer par état")
end

local function addCard(item)
local row = M.LayoutButton(canvas)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(13))
row:SetTall(u(116))
row:SetText("")
row:SetTooltip(item.name)

local enabled = availableAction(item) ~= nil
local tagText, _, tagInk = itemBadgeInfo(item)
local catIcon = CATEGORY_ICON[item.category] or "truck"
local catTag = CATEGORY_TAG[item.category] or "PARC"
local eyebrow = M.FitText(S.upper(deriveUsage(item)), M.Font("meta"), u(246))
local title = M.FitText(S.upper(item.name), M.Font("heading"), u(246))
local statusLine = M.FitText(tagText, M.Font("meta"), u(246))

row.Paint = function(self, w, h)
local isSelected = root.selected == item
local hot = self:IsHovered() or self:HasFocus()

if isSelected then
R.Gradient(0, 0, w, h, 0, C.selectedTop, C.selectedBot, false)
R.Outline(0, 0, w, h, 0, C.gold, 1)
else
R.Rect(0, 0, w, h, 0, hot and CARD_BG_HOVER or CARD_BG)

if hot then
R.Outline(0, 0, w, h, 0, C.line, 1)
end
end

drawTacticalTile(u(12), u(12), u(92), h - u(24), catIcon, catTag, tagInk, isSelected, u)

M.DrawText(eyebrow, "meta", u(122), u(30), tagInk, 0, 1)
M.DrawText(title, "heading", u(122), u(58), enabled and C.text or C.muted, 0, 1)
M.DrawText(statusLine, "meta", u(122), u(88), tagInk, 0, 1)

if isSelected then
UI.Icon("check", w - u(40), math.floor((h - u(24)) * 0.5), u(24), C.text)
elseif not enabled then
UI.Icon("lock", w - u(38), math.floor((h - u(20)) * 0.5), u(20), C.muted)
end

return true
end

row.DoClick = function()
root.selectedClass = item.class
selectItem(item)
end
end

local function rebuild()
local rawQuery = entry:GetValue()
local query = S.upper(string.Trim(rawQuery))
local onlyAvail = only:GetChecked()
local previous = (root.selected and root.selected.class) or root.selectedClass
root.searchQuery = rawQuery
root.onlyAvail = onlyAvail
root.statusFilter = statusFilter
scroll:Clear()
local choice

for _, item in ipairs(root.data.vehicles) do
local matchesStatus = not statusFilter or item.status == statusFilter
local matchesAvail = not onlyAvail or availableAction(item) ~= nil
local matchesQuery = query == "" or S.upper(item.name):find(query, 1, true)
or S.upper(deriveUsage(item)):find(query, 1, true)

if matchesStatus and matchesAvail and matchesQuery then
if not choice or item.class == previous then choice = item end

addCard(item)
end
end

if not choice then
local empty = #root.data.vehicles == 0 and "Aucun véhicule dans ce dépôt."
or "Aucun véhicule correspondant."
S.label(canvas, empty, "text18", 0, 0, u(416), u(76), C.muted)
end

root.selectedClass = choice and choice.class or nil
selectItem(choice)
end

local refreshBtn = M.LayoutButton(body)
UI.Place(refreshBtn, 0, u(897), u(48), u(48))
refreshBtn:SetText("")
refreshBtn.paradoxVariant, refreshBtn.paradoxIcon = "icon", "rotate"
refreshBtn:SetTooltip("Actualiser la liste")

local refreshLabelBtn = vgui.Create("DButton", body)
UI.Place(refreshLabelBtn, u(56), u(897), u(160), u(48))
refreshLabelBtn:SetText("")
refreshLabelBtn.Paint = function(self, _, h)
M.DrawText("Actualiser", "action", u(8), h * 0.5, self:IsHovered() and C.text or C.muted, 0, 1)
end

local function doRefresh()
statusFilter = nil
entry:SetText("")
only:SetChecked(false)
filter:SetToggle(false)
filter:SetTooltip("Filtrer par état")
rebuild()
end

refreshBtn.DoClick = doRefresh
refreshLabelBtn.DoClick = doRefresh

entry.OnValueChange, only.OnChange = rebuild, rebuild

filter.DoClick = function()
local menu = DermaMenu()
root.menu = menu

local function option(key, text)
local button = menu:AddOption(text, function()
statusFilter = key
filter:SetToggle(statusFilter ~= nil)
filter:SetTooltip(statusFilter and text or "Filtrer par état")
rebuild()
end)
button:SetChecked(statusFilter == key)
end

option(nil, "Tous les états")

for _, key in ipairs({"sale", "ready", "spawned", "deploying", "destroyed"}) do
option(key, STATUSES[key])
end

menu:Open()
end

return rebuild
end

local function layoutDepot(root, char)
if not IsValid(root) then return end

if IsValid(root.menu) then root.menu:Remove() end

root:Clear()
local scrW, scrH = ScrW(), ScrH()
root:SetSize(scrW, scrH)
root.backdropMat = getFactionWallpaper((root.data and root.data.faction) or char:GetFaction())
ensureBackdropVignette(scrW, scrH)

local scale = math.min(scrW / 1920, scrH / 1080)

local function u(n)
return math.floor(n * scale + 0.5)
end

local body = vgui.Create("EditablePanel", root)
body:SetSize(u(1776), u(1080))
body:Center()

local unitCode = regimentShort(char)

setupShellHeader(root, body, u, char, "RESPONSABLE DU PARC", function()
M.DrawText("VÉHICULES", "headline", 0, u(196), C.text, 0, 1)

if unitCode ~= "" then
M.DrawText(unitCode, "data", u(428), u(198), C.muted, 2, 1)
end

R.Rect(0, u(876), u(428), 1, 0, C.border)
end)

root.refresh = buildDepotList(root, body, u, char)
root.refresh()
end

local function openDepot(data, char)
local root = M.CreateOverlay("ParadoxMRPGarage", nil, true)
window = root
root.data, root.team = data, LocalPlayer():Team()
root.backdropMat = getFactionWallpaper(data.faction or char:GetFaction())
root.Paint = function(self, w, h)
paintAtmosphericBackdrop(self.backdropMat, w, h)
end

root.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
handleEscape(self)
end
end

root.OnRemove = function(self)
if IsValid(self.confirm) then self.confirm:Remove() end

if IsValid(self.menu) then self.menu:Remove() end

if window == self then window = nil end

if not IsValid(ordersWindow) and currentSysTime() >= escSuppressUntil then
detachEscapeHook()
end

net.Start("ParadoxMRP:GarageClose")
net.WriteUInt(self.data.token, 32)
net.SendToServer()
end

root.Think = function(self)
if owner(self.data) ~= char or self.team ~= LocalPlayer():Team() then
self:Remove()

return
end

if self.busy and self.waitSince and RealTime() - self.waitSince > 10 then
self.waitSince = nil
M.Toast("warning", "Parc", "Réponse en attente. Rouvrez le dépôt pour vérifier le statut.", 5)
end
end

attachEscapeHook()
layoutDepot(root, char)
end


local function resolveOrderVisual(order)
if isstring(order.model) and mounted(order.model) then
return order.model, order.class
end

if isstring(order.class) then
local avail = V.Available and V.Available[order.class]

if avail and mounted(avail.model) then
return avail.model, order.class
end

local spec = V.WheelPreviews and V.WheelPreviews[order.class]

if spec and mounted(spec.model) then
return spec.model, order.class
end
end

if not next(V.Available or {}) and V.DiscoverMountedLVS then
V.DiscoverMountedLVS()
end

local targetName = S.upper(order.vehicle or "")

for className, info in pairs(V.Available or {}) do
if S.upper(info.name or "") == targetName or S.upper(className) == targetName then
return info.model, className
end
end

return nil, order.class
end

local function submitOrderDecision(stateData, order, accept, guardPanel, onSubmitted)
if not isnumber(stateData.ticket) then return end

local recipient = order.requester or "Personnage indisponible"
local amount = ParadoxMRP.FormatMoney(order.price, stateData.faction)
local title = accept and "Autoriser l'achat" or "Refuser la demande"
local detail = (order.vehicle or "Véhicule") .. " · " .. recipient .. "\n"
.. (accept and ("Débit du régiment de " .. amount) or "Aucun débit.")

local modal = M.Confirm(title, detail, function()
if IsValid(guardPanel) and LocalPlayer():GetCharID() == stateData.characterID then
net.Start("ParadoxMRP:LogisticsAction")
net.WriteString("vehicle_decision")
net.WriteUInt(stateData.characterID, 32)
net.WriteUInt(stateData.ticket, 32)
net.WriteUInt(order.id, 32)
net.WriteBool(accept)
net.SendToServer()

if onSubmitted then onSubmitted() end
end
end)

if IsValid(ordersWindow) then
ordersWindow.confirm = modal
end
end

function V.BuildOrdersContent(parent, stateData, u, onDecide)
local orders = istable(stateData) and stateData.vehicleOrders or {}
local faction = stateData and stateData.faction or ""
local payroll = stateData and stateData.payroll
local unit = payroll and payroll.regiment and ParadoxMRP.JobRegiments[payroll.regiment]
local unitCode = unit and unit.short or regimentShort(LocalPlayer():GetChar())

local parentW = parent.GetWide and parent:GetWide() or 0
local parentH = parent.GetTall and parent:GetTall() or 0
local standalone = parentW >= u(1400) and parentH >= u(900)

local selectedOrder = orders[1]

if isnumber(parent.selectedOrderID) then
for _, ord in ipairs(orders) do
if ord.id == parent.selectedOrderID then
selectedOrder = ord
break
end
end
end

local leftW = standalone and u(1192) or u(616)
local headerY = standalone and u(304) or 0
local headerH = standalone and u(54) or u(40)
local scrollY = standalone and u(362) or u(44)
local scrollH = standalone and u(568) or math.max(u(200), (parentH > 0 and parentH or u(418)) - u(44))
local ficheX = standalone and u(1268) or u(632)
local ficheY = standalone and u(163) or 0
local ficheW = standalone and u(508) or u(344)
local ficheH = standalone and u(782) or (parentH > 0 and parentH or u(418))

local colVehX = standalone and u(28) or u(12)
local colReqX = standalone and u(401) or u(208)
local colPriceX = standalone and u(696) or u(352)
local colStatusX = standalone and u(946) or u(468)

local headerBar = vgui.Create("EditablePanel", parent)
UI.Place(headerBar, 0, headerY, leftW, headerH)
headerBar.Paint = function(_, hw, hh)
R.Rect(0, 0, hw, hh, 0, ROW_HEADER_BG)
M.DrawText("VÉHICULE", "meta", colVehX, hh * 0.5, C.muted, 0, 1)
M.DrawText("DEMANDEUR", "meta", colReqX, hh * 0.5, C.muted, 0, 1)
M.DrawText("PRIX", "meta", colPriceX, hh * 0.5, C.muted, 0, 1)
M.DrawText("ÉTAT", "meta", colStatusX, hh * 0.5, C.muted, 0, 1)
end

local scrollHost = vgui.Create("EditablePanel", parent)
UI.Place(scrollHost, 0, scrollY, leftW, scrollH)
local tableScroll = UI.Scroll(scrollHost)
tableScroll.paradoxCanvasPadding = 0
local tableCanvas = tableScroll:GetCanvas()
tableCanvas:DockPadding(0, 0, 0, 0)

local fiche = vgui.Create("EditablePanel", parent)
UI.Place(fiche, ficheX, ficheY, ficheW, ficheH)

local detailNodes = {}

local function clearDetailNodes()
for i = 1, #detailNodes do
local node = detailNodes[i]

if IsValid(node) then node:Remove() end
end

detailNodes = {}
end

local function trackDetail(node)
detailNodes[#detailNodes + 1] = node

return node
end

local function renderOrderDetail(order)
clearDetailNodes()
selectedOrder = order
parent.selectedOrderID = order and order.id or nil

if parent.onOrderSelected then
parent.onOrderSelected(parent.selectedOrderID)
end

if not order then
fiche.Paint = function(_, fw, fh)
drawFicheSurface(fw, fh)
M.DrawText("Sélectionnez une demande.", "body", fw * 0.5, fh * 0.5, C.muted, 1, 1)
end

return
end

local padX = standalone and u(32) or u(20)
local innerW = ficheW - padX * 2
local badgeH = standalone and u(32) or u(24)
local previewY = standalone and u(126) or u(72)
local previewH = standalone and u(228) or u(98)
local tableStartY = standalone and u(382) or u(178)
local rowStep = standalone and u(60) or u(36)
local noteY = standalone and u(578) or u(294)
local noteH = standalone and u(64) or u(52)
local btnY = standalone and u(683) or u(358)
local btnH = standalone and u(66) or u(46)

local modelPath, className = resolveOrderVisual(order)
local badgeText, badgeBg, badgeInk = orderBadgeInfo(order.status)
local badgeW = measureBadge(badgeText, u)
local titleFont = standalone and "headline" or "heading"
local upperName = M.FitText(S.upper(order.vehicle or "Véhicule"), M.Font(titleFont), innerW)
local recipient = order.requester or "Personnage indisponible"
local priceStr = ParadoxMRP.FormatMoney(order.price or 0, faction)

local previewBox = trackDetail(vgui.Create("EditablePanel", fiche))
UI.Place(previewBox, padX, previewY, innerW, previewH)
previewBox:SetMouseInputEnabled(false)

local hasPreview = mounted(modelPath)

if hasPreview then
local spec = resolveWheelSpec(className, modelPath)
createModelPanel(previewBox, 0, 0, innerW, previewH, modelPath, spec, false)
end

previewBox.Paint = function(_, pw, ph)
R.Gradient(0, 0, pw, ph, 0, THUMB_TOP, THUMB_BOT, true)
R.Outline(0, 0, pw, ph, 0, C.border, 1)

if not hasPreview then
local iconSize = math.floor(math.min(pw, ph) * 0.42)
UI.Icon("truck", (pw - iconSize) * 0.5, (ph - iconSize) * 0.5, iconSize, C.muted)
end
end

local note = trackDetail(UI.Create("DLabel", fiche))
UI.Place(note, padX, noteY, innerW, noteH)
note:SetFont(M.Font("body"))
note:SetTextColor(C.muted)

if note.SetWrap then note:SetWrap(true) end

if note.SetContentAlignment then note:SetContentAlignment(7) end

note:SetText("Seule l'approbation débite la trésorerie du régiment.")

if order.canDecide then
local rejectBtn = trackDetail(M.LayoutButton(fiche))
local approveBtn = trackDetail(M.LayoutButton(fiche))

local function lockButtons()
order.canDecide = false

if IsValid(rejectBtn) then rejectBtn:SetEnabled(false) end

if IsValid(approveBtn) then approveBtn:SetEnabled(false) end
end

local gap = u(12)
local rejectW = standalone and u(186) or math.floor((innerW - gap) * 0.44)
local approveW = innerW - rejectW - gap

UI.Place(rejectBtn, padX, btnY, rejectW, btnH)
styleActionButton(rejectBtn, "danger", u)
rejectBtn:SetText("REFUSER")
rejectBtn.DoClick = function()
if onDecide then
onDecide(order, false, lockButtons)
else
submitOrderDecision(stateData, order, false, fiche, lockButtons)
end
end

UI.Place(approveBtn, padX + rejectW + gap, btnY, approveW, btnH)
styleActionButton(approveBtn, "primary", u)
approveBtn:SetText("APPROUVER")
approveBtn.DoClick = function()
if onDecide then
onDecide(order, true, lockButtons)
else
submitOrderDecision(stateData, order, true, fiche, lockButtons)
end
end
end

local labelReserve = standalone and u(168) or u(132)
local valMaxW = math.max(u(80), innerW - labelReserve)
local rows = {
{"user", "Demandeur", M.FitText(recipient, M.Font("action"), valMaxW)},
{"regiment", "Régiment", M.FitText(unitCode ~= "" and unitCode or "—", M.Font("action"), valMaxW)},
{"box", "Prix demandé", M.FitText(priceStr, M.Font("action"), valMaxW)},
}

local badgeY = standalone and u(32) or u(14)
local titleY = standalone and u(98) or u(54)

fiche.Paint = function(_, fw, fh)
drawFicheSurface(fw, fh)
local cw = fw - padX * 2

drawBadge(padX, badgeY, badgeText, badgeBg, badgeInk, u, badgeW, badgeH)
M.DrawText(upperName, titleFont, padX, titleY, C.text, 0, 1)

R.Rect(padX, tableStartY, cw, 1, 0, C.border)

for i, row in ipairs(rows) do
local ry = tableStartY + (i - 1) * rowStep
local mid = ry + rowStep * 0.5
UI.Icon(row[1], padX, mid - u(10), u(20), C.muted)
M.DrawText(row[2], "body", padX + u(32), mid, C.muted, 0, 1)
M.DrawText(row[3], "action", padX + cw, mid, C.text, 2, 1)
R.Rect(padX, ry + rowStep, cw, 1, 0, C.border)
end
end
end

if #orders == 0 then
UI.EmptyNotice(tableScroll, "Aucune demande de véhicule enregistrée.")
renderOrderDetail(nil)

return
end

local rowH = standalone and u(98) or u(68)
local tileX = standalone and u(20) or u(10)
local tileY = standalone and u(12) or u(10)
local tileW = standalone and u(88) or u(42)
local tileH = rowH - tileY * 2
local vehTextX = standalone and u(126) or u(62)
local vehTextW = math.max(u(80), colReqX - vehTextX - u(10))
local reqTextW = math.max(u(80), colPriceX - colReqX - u(10))
local priceTextW = math.max(u(72), colStatusX - colPriceX - u(10))
local priceFont = standalone and "data" or "body"
local maxBadgeW = math.max(u(86), leftW - colStatusX - u(20))
local rowBadgeH = standalone and u(32) or u(26)

for i, order in ipairs(orders) do
local row = M.LayoutButton(tableCanvas)
row:Dock(TOP)
row:DockMargin(0, 0, 0, u(6))
row:SetTall(rowH)
row:SetText("")

local avail = isstring(order.class) and V.Available and V.Available[order.class]
local catIcon = avail and CATEGORY_ICON[avail.category] or "truck"
local catTag = standalone and (avail and CATEGORY_TAG[avail.category] or "PARC") or ""
local upperVehicle = M.FitText(S.upper(order.vehicle or "Véhicule"), M.Font("action"), vehTextW)
local requester = M.FitText(order.requester or "Personnage indisponible", M.Font("body"), reqTextW)
local priceStr = M.FitText(ParadoxMRP.FormatMoney(order.price or 0, faction), M.Font(priceFont), priceTextW)
local badgeText, badgeBg, badgeInk = orderBadgeInfo(order.status)
local badgeW = math.min(measureBadge(badgeText, u), maxBadgeW)
local fittedBadge = M.FitText(badgeText, M.Font("meta"), math.max(u(48), badgeW - u(22)))
local isAlt = i % 2 == 0

row.Paint = function(self, rw, rh)
local isSel = selectedOrder == order
local hot = self:IsHovered() or self:HasFocus()

if isSel then
R.Gradient(0, 0, rw, rh, 0, C.selectedTop, C.selectedBot, false)
R.Outline(0, 0, rw, rh, 0, C.gold, 1)
else
R.Rect(0, 0, rw, rh, 0, hot and CARD_BG_HOVER or (isAlt and ROW_ALT_BG or CARD_BG))
end

drawTacticalTile(tileX, tileY, tileW, tileH, catIcon, catTag, badgeInk, isSel, u)

M.DrawText(upperVehicle, "action", vehTextX, rh * 0.5, C.text, 0, 1)
M.DrawText(requester, "body", colReqX, rh * 0.5, C.text, 0, 1)
M.DrawText(priceStr, priceFont, colPriceX, rh * 0.5, C.text, 0, 1)
local badgeY = math.floor((rh - rowBadgeH) * 0.5)
drawBadge(colStatusX, badgeY, fittedBadge, badgeBg, badgeInk, u, badgeW, rowBadgeH)

return true
end

row.DoClick = function()
renderOrderDetail(order)
end
end

renderOrderDetail(selectedOrder)
end

local function layoutOrders(root, stateData)
if not IsValid(root) then return end

local ply = LocalPlayer()
local char = IsValid(ply) and ply:GetChar()

if not char or not istable(stateData) then
root:Remove()

return
end

local prevSelectedOrderID = IsValid(root.body) and root.body.selectedOrderID or root.selectedOrderID

root:Clear()
local scrW, scrH = ScrW(), ScrH()
root:SetSize(scrW, scrH)
root.backdropMat = getFactionWallpaper((root.data and root.data.faction) or char:GetFaction())
ensureBackdropVignette(scrW, scrH)

local scale = math.min(scrW / 1920, scrH / 1080)

local function u(n)
return math.floor(n * scale + 0.5)
end

local body = vgui.Create("EditablePanel", root)
root.body = body
body:SetSize(u(1776), u(1080))
body:Center()
body.selectedOrderID = prevSelectedOrderID
body.onOrderSelected = function(orderID)
root.selectedOrderID = orderID
end

local payroll = stateData.payroll
local unit = payroll and payroll.regiment and ParadoxMRP.JobRegiments[payroll.regiment]
local unitCode = unit and unit.short or regimentShort(char)

setupShellHeader(root, body, u, char, "TERMINAL LOGISTIQUE", function()
M.DrawText("DEMANDES DE VÉHICULES", "headline", 0, u(190), C.text, 0, 1)

if unitCode ~= "" then
M.DrawText(unitCode, "data", u(2), u(234), C.gold, 0, 1)
end
end)

V.BuildOrdersContent(body, stateData, u)
root.selectedOrderID = body.selectedOrderID
end

function V.OpenOrders(stateData)
local ply = LocalPlayer()
local char = IsValid(ply) and ply:GetChar()

if not char or not istable(stateData) then return end

if IsValid(ordersWindow) then
ordersWindow.stateData = stateData
ordersWindow.characterID = stateData.characterID
layoutOrders(ordersWindow, stateData)

return
end

local root = M.CreateOverlay("ParadoxMRPVehicleOrders")
ordersWindow = root
root.characterID = stateData.characterID
root.stateData = stateData

root.OnKeyCodePressed = function(self, key)
if key == KEY_ESCAPE then
handleEscape(self)
end
end

root.OnRemove = function(self)
if IsValid(self.confirm) then self.confirm:Remove() end

if ordersWindow == self then ordersWindow = nil end

if not IsValid(window) and currentSysTime() >= escSuppressUntil then
detachEscapeHook()
end
end

root.Think = function(self)
local lp = LocalPlayer()

if not IsValid(lp) or lp:GetChar() ~= char or lp:GetCharID() ~= self.characterID then
self:Remove()
end
end

attachEscapeHook()
layoutOrders(root, stateData)
end

hook.Add("ParadoxMRP:OpenVehicleOrders", "ParadoxMRP:VehicleOrdersOverlay", V.OpenOrders)

hook.Add("ParadoxMRP:LogisticsSync", "ParadoxMRP:VehicleOrdersSync", function(decoded)
if not IsValid(ordersWindow) or not istable(decoded) or decoded.bankSession then return end

if decoded.characterID ~= ordersWindow.characterID then return end

ordersWindow.stateData = decoded
layoutOrders(ordersWindow, decoded)
end)

local function handleResize()
if IsValid(window) then
local char = owner(window.data)

if char then
layoutDepot(window, char)
else
window:Remove()
end
end

if IsValid(ordersWindow) and ordersWindow.stateData then
layoutOrders(ordersWindow, ordersWindow.stateData)
end
end

hook.Add("OnScreenSizeChanged", "ParadoxMRP:VehiclesSize", handleResize)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:VehiclesScale", handleResize)

net.Receive("ParadoxMRP:GarageSync", function()
local len = net.ReadUInt(16)

if len <= 0 or len > 60000 then return end

local raw = util.Decompress(net.ReadData(len), 1024 * 1024)
local data = isstring(raw) and util.JSONToTable(raw)

if not istable(data) or not isstring(data.garageID) or data.garageID == "" or not istable(data.vehicles)
or not isnumber(data.token) or not isnumber(data.sequence) or not isbool(data.opening) then return end

local char = owner(data)

if not char then return end

for _, item in ipairs(data.vehicles) do
if not istable(item) or not STATUSES[item.status] or not isstring(item.class)
or not isstring(item.name) then return end
end

if IsValid(window) and window.data.token == data.token then
local current = window.data

if data.garageID ~= current.garageID or data.characterID ~= current.characterID
or data.sequence <= current.sequence then return end

if IsValid(window.confirm) then window.confirm:Remove() end

window.data, window.busy = data, false
window.refresh()
elseif data.opening then
if IsValid(window) then window:Remove() end

openDepot(data, char)
end
end)

