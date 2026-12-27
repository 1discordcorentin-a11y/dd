-- oink.industries
-- lua source: @militaryrp/gamemode/modules/capture_points/cl_capture_points.lua

local UI = Paradox.UI
local R = UI.Renderer
local RNDX = Paradox.RNDX
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local CTF = ParadoxMRP.CapturePoints
local CL = CTF._cl

local topoCache = CL.topoCache
local playerArrowPoly = CL.playerArrowPoly
local colPanelBg = MRPUI.ThemeSwatch("window", 246)
local colPanelBorder = CL.colPanelBorder
local colBadgeBg = CL.colBadgeBg
local colRingTrack = CL.colRingTrack
local colContestedRing = CL.colContestedRing
local colTopoContrast = Color(10, 16, 22, 114)
local colVignetteTop = CL.colVignetteTop
local colGridLine = MRPUI.ThemeColor("disabled", 22)
local colZoneFill = CL.colZoneFill
local colKeyEdge = CL.colKeyEdge
local mapToggleCooldown = 0

local UNITS_PER_METER = 52.5
local DEFAULT_ZOOM = 1.4
local ZOOM_MIN = 0.6
local ZOOM_MAX = 4.0
local ZOOM_STEP = 0.2
local ZOOM_WHEEL_STEP = 0.2
local GRID_COLS = 10
local GRID_ROWS = 10

local GRID_COL_LABELS = {}
for i = 1, GRID_COLS do
GRID_COL_LABELS[i] = string.char(64 + i)
end

local GRID_ROW_LABELS = {}
for i = 1, GRID_ROWS do
GRID_ROW_LABELS[i] = tostring(i)
end

local SCALE_BAR_TARGET_PX = 124
local SCALE_BAR_MIN_PX = 88
local SCALE_BAR_MAX_PX = 126
local SCALE_STEPS = {5, 10, 15, 20, 25, 30, 40, 50, 60, 75, 100, 150, 200, 250, 300, 400, 500, 750, 1000}
local SCALE_LABELS = {}
for i = 1, #SCALE_STEPS do
SCALE_LABELS[i] = tostring(SCALE_STEPS[i]) .. " m"
end

local COUNTER_DEFS = {
{key = "france", label = "France", semKey = "france", x = 24},
{key = "russie", label = "Russie", semKey = "russie", x = 180},
{key = "free", label = "Libres", semKey = "neutral", x = 336},
{key = "contested", label = "Contestés", semKey = "contested", x = 488},
{key = "transition", label = "En transition", semKey = "transition", x = 673},
}

local chamferPoly = {{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}}
local legendTriPoly = {{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}}

local function drawChamferBox(x, y, side, cut, col)
chamferPoly[1].x, chamferPoly[1].y = x, y
chamferPoly[2].x, chamferPoly[2].y = x + side, y
chamferPoly[3].x, chamferPoly[3].y = x + side, y + side - cut
chamferPoly[4].x, chamferPoly[4].y = x + side - cut, y + side
chamferPoly[5].x, chamferPoly[5].y = x, y + side
draw.NoTexture()
surface.SetDrawColor(col)
surface.DrawPoly(chamferPoly)
end

local function drawCircleFill(cx, cy, r, col)
if RNDX and RNDX.Circle then
RNDX.Circle(cx, cy, r):Color(col):Draw()
else
R.Rect(cx - r, cy - r, r * 2, r * 2, r, col)
end
end

local function drawCircleOutline(cx, cy, r, thickness, col)
if RNDX and RNDX.Circle then
RNDX.Circle(cx, cy, r):Outline(thickness):Color(col):Draw()
else
R.Outline(cx - r, cy - r, r * 2, r * 2, r, col, thickness)
end
end

local function drawCircleArc(cx, cy, r, thickness, progress, col)
if progress <= 0.005 then return end

if RNDX and RNDX.Circle then
if progress >= 0.999 then
RNDX.Circle(cx, cy, r):Outline(thickness):Color(col):Draw()
else
RNDX.Circle(cx, cy, r):Outline(thickness):Angles(270, 270 + progress * 360):Color(col):Draw()
end
else
R.Outline(cx - r, cy - r, r * 2, r * 2, r, col, thickness)
end
end

local function drawKeyCapHint(x, y, keyText, labelText, keyW, u)
local half = u(15)
R.Rect(x + 1, y - half, keyW - 2, 2, 0, colKeyEdge)
R.Rect(x + 1, y + half - 1, keyW - 2, 2, 0, colKeyEdge)
R.Rect(x, y - half + 1, 1, half * 2 - 1, 0, C.muted)
R.Rect(x + keyW - 1, y - half + 1, 1, half * 2 - 1, 0, C.muted)
MRPUI.DrawText(keyText, "footerKey", x + keyW * 0.5 - u(1), y, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
MRPUI.DrawText(labelText, "footerLabel", x + keyW + u(14), y, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function isMapAdmin(ply)
if not IsValid(ply) then return false end

return istable(ParadoxMRP.Access)
and isfunction(ParadoxMRP.Access.HasPrivilege)
and ParadoxMRP.Access.HasPrivilege(ply, "paradoxmrp.ctf_manage") == true
end

local function resolveAllyLabel(ally, viewer)
if IsValid(ally.ent) and ParadoxMRP.Identity and ParadoxMRP.Identity.GetDisplayName then
local resolved = ParadoxMRP.Identity.GetDisplayName(ally.ent, viewer)
if resolved ~= "" and resolved ~= "Inconnu" then
return resolved
end
end

return "Allié"
end

local function pickScaleBar(upp, u)
local targetPx = u(SCALE_BAR_TARGET_PX)
local bestIdx = 1
local bestDiff = 99999

for i = 1, #SCALE_STEPS do
local px = (SCALE_STEPS[i] * UNITS_PER_METER) / upp
local diff = math.abs(px - targetPx)

if diff < bestDiff then
bestDiff = diff
bestIdx = i
end
end

local rawPx = math.floor((SCALE_STEPS[bestIdx] * UNITS_PER_METER) / upp + 0.5)
local barPx = math.Clamp(rawPx, u(SCALE_BAR_MIN_PX), u(SCALE_BAR_MAX_PX))

return barPx, SCALE_LABELS[bestIdx]
end

surface.CreateFont("MRP_PDA_Grid",{font="Tahoma",size=36,weight=800})
local function drawTacticalGrid(w, h, camX, camY, upp, u, pda)
local spanX = math.max(1, topoCache.maxX - topoCache.minX)
local spanY = math.max(1, topoCache.maxY - topoCache.minY)
local stepX = spanX / GRID_COLS
local stepY = spanY / GRID_ROWS
local mapLeft = math.floor(w * 0.5 + (topoCache.minX - camX) / upp)
local mapRight = math.floor(w * 0.5 + (topoCache.maxX - camX) / upp)
local mapTop = math.floor(h * 0.5 - (topoCache.maxY - camY) / upp)
local mapBot = math.floor(h * 0.5 - (topoCache.minY - camY) / upp)
local clipLeft = math.Clamp(mapLeft, 0, w)
local clipRight = math.Clamp(mapRight, 0, w)
local clipTop = math.Clamp(mapTop, 0, h)
local clipBot = math.Clamp(mapBot, 0, h)
local clipW = clipRight - clipLeft
local clipH = clipBot - clipTop

if clipW <= 0 or clipH <= 0 then return end

local fontMeta = pda and "MRP_PDA_Grid" or MRPUI.Font("meta")
local minCellPx = u(48)
local colLabelY = clipTop > u(120) and (clipTop - u(22)) or u(8)
local rowLabelX = clipLeft > u(40) and (clipLeft - u(20)) or u(22)

draw.NoTexture()
surface.SetDrawColor(colGridLine)

for col = 0, GRID_COLS do
local wx = topoCache.minX + col * stepX
local sx = math.floor(w * 0.5 + (wx - camX) / upp)

if sx > 0 and sx < w and sx >= clipLeft and sx <= clipRight then
surface.DrawRect(sx, clipTop, 1, clipH)
end
end

for row = 0, GRID_ROWS do
local wy = topoCache.maxY - row * stepY
local sy = math.floor(h * 0.5 - (wy - camY) / upp)

if sy > 0 and sy < h and sy >= clipTop and sy <= clipBot then
surface.DrawRect(clipLeft, sy, clipW, 1)
end
end

for col = 1, GRID_COLS do
local wx0 = topoCache.minX + (col - 1) * stepX
local sx0 = math.floor(w * 0.5 + (wx0 - camX) / upp)
local sx1 = math.floor(w * 0.5 + (wx0 + stepX - camX) / upp)
local visLeft = math.max(clipLeft, sx0)
local visRight = math.min(clipRight, sx1)
local midX = math.floor((visLeft + visRight) * 0.5)

if visRight - visLeft >= minCellPx and midX > u(36) and midX < w - u(12) then
draw.SimpleText(GRID_COL_LABELS[col], fontMeta, midX, colLabelY,
C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end
end

for row = 1, GRID_ROWS do
local wy0 = topoCache.maxY - (row - 1) * stepY
local sy0 = math.floor(h * 0.5 - (wy0 - camY) / upp)
local sy1 = math.floor(h * 0.5 - (wy0 - stepY - camY) / upp)
local visTop = math.max(clipTop, sy0)
local visBot = math.min(clipBot, sy1)
local midY = math.floor((visTop + visBot) * 0.5)

if visBot - visTop >= minCellPx and midY > u(28) and midY < h - u(12) then
draw.SimpleText(GRID_ROW_LABELS[row], fontMeta, rowLabelX, midY,
C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end
end

local function makeLayerCheckRow(parent, u, st, label, field)
local btn = UI.Create("DButton", parent)
btn:SetText("")
btn.Paint = function(self, w, h)
local on = st[field] == true
local hov = self:IsHovered()

if hov then
R.Rect(0, 0, w, h, 0, C.hover)
end

local side = u(24)
local bx = u(6)
local by = math.floor((h - side) * 0.5)
local cut = math.max(2, math.floor(side * 5 / 24 + 0.5))
local stroke = math.max(1, math.floor(side / 12 + 0.5))
local ink = on and (hov and C.goldHover or C.gold) or (hov and C.goldHover or C.muted)

drawChamferBox(bx, by, side, cut, ink)

if on then
local glyph = math.floor(side * 2 / 3 + 0.5)
UI.Icon("check", bx + (side - glyph) * 0.5, by + (side - glyph) * 0.5, glyph, C.onGold)
else
drawChamferBox(bx + stroke, by + stroke, side - stroke * 2, math.max(1, cut - 1), C.input)
end

draw.SimpleText(label, MRPUI.Font("body"), bx + side + u(16), h * 0.5,
on and C.text or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

btn.DoClick = function()
st[field] = not st[field]
end

return btn
end

local function makeZoomControlButton(parent, u, iconName, tip, onClick)
local btn = MRPUI.LayoutButton(parent)
btn:SetText("")
btn:SetTooltip(tip)
btn.Paint = function(self, w, h)
local hov = self:IsHovered()
local down = self:IsDown()
local fill = down and C.pressed or (hov and C.hover or C.raised)
local edge = hov and C.gold or C.border

R.Rect(0, 0, w, h, 0, fill)
R.Outline(0, 0, w, h, 0, edge, 1)

if iconName == "minus" then
local mw = u(12)
local mh = math.max(2, u(2))
R.Rect(math.floor((w - mw) * 0.5), math.floor((h - mh) * 0.5), mw, mh, 0, C.text)
else
local isz = u(18)
UI.Icon(iconName, math.floor((w - isz) * 0.5), math.floor((h - isz) * 0.5), isz, C.text)
end

return true
end

btn.DoClick = onClick

return btn
end

local function paintCountersBar(w, h, u)
R.Rect(0, 0, w, h, 0, colPanelBg)
R.Outline(0, 0, w, h, 0, colPanelBorder, 1)

local counts = CL.counts
local countStrings = CL.countStrings

if counts.total == 0 then
UI.Icon("flag", u(20), math.floor((h - u(18)) * 0.5), u(18), C.muted)
draw.SimpleText("Aucun secteur de conquête configuré sur cette carte",
MRPUI.Font("body"), u(48), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return
end

local sem = CTF.SemanticColors
local scaleX = w / 840
local dotR = u(4)
local midY = h * 0.5
local fontLabel = MRPUI.Font("body")
local fontNum = MRPUI.Font("meta")

for i = 1, #COUNTER_DEFS do
local def = COUNTER_DEFS[i]
local col = sem[def.semKey] or C.text
local ix = math.floor(def.x * scaleX)

drawCircleFill(ix + dotR, midY, dotR, col)
draw.SimpleText(def.label, fontLabel, ix + dotR * 2 + u(8), midY, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local nextX = i < #COUNTER_DEFS and math.floor(COUNTER_DEFS[i + 1].x * scaleX) - u(22) or (w - u(20))
local numX = math.min(nextX, ix + dotR * 2 + u(8) + MRPUI.TextWidth(def.label, "body") + u(10))
draw.SimpleText(countStrings[def.key], fontNum, numX, midY, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local function paintLegendCard(w, h, u)
R.Rect(0, 0, w, h, 0, colPanelBg)
R.Outline(0, 0, w, h, 0, colPanelBorder, 1)

draw.SimpleText("LÉGENDE", MRPUI.Font("action"), u(20), u(16), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

local sem = CTF.SemanticColors
local symX = u(27)
local txtX = u(48)
local step = u(30)
local y0 = u(64)
local fontRow = MRPUI.Font("body14")
local sq = u(14)


legendTriPoly[1].x, legendTriPoly[1].y = symX, y0 - u(5)
legendTriPoly[2].x, legendTriPoly[2].y = symX + u(5), y0 + u(4)
legendTriPoly[3].x, legendTriPoly[3].y = symX - u(5), y0 + u(4)
draw.NoTexture()
surface.SetDrawColor(C.text)
surface.DrawPoly(legendTriPoly)
draw.SimpleText("Ma position", fontRow, txtX, y0, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


local y1 = y0 + step
drawCircleFill(symX, y1, u(4.5), C.gold)
draw.SimpleText("Alliés", fontRow, txtX, y1, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


local y2 = y1 + step
colZoneFill.r, colZoneFill.g, colZoneFill.b, colZoneFill.a = sem.france.r, sem.france.g, sem.france.b, 48
R.Rect(symX - sq * 0.5, y2 - sq * 0.5, sq, sq, 0, colZoneFill)
R.Outline(symX - sq * 0.5, y2 - sq * 0.5, sq, sq, 0, sem.france, 1.5)
draw.SimpleText("Zone France", fontRow, txtX, y2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


local y3 = y2 + step
colZoneFill.r, colZoneFill.g, colZoneFill.b, colZoneFill.a = sem.russie.r, sem.russie.g, sem.russie.b, 48
R.Rect(symX - sq * 0.5, y3 - sq * 0.5, sq, sq, 0, colZoneFill)
R.Outline(symX - sq * 0.5, y3 - sq * 0.5, sq, sq, 0, sem.russie, 1.5)
draw.SimpleText("Zone Russie", fontRow, txtX, y3, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


local y4 = y3 + step
drawCircleOutline(symX, y4, u(6.5), 1.5, sem.contested)
draw.SimpleText("Secteur contesté", fontRow, txtX, y4, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawSingleZone(z, idx, w, h, upp, u, st, worldToScreen, pushHitZone)
local zx, zy = worldToScreen(z.pos.x, z.pos.y, w, h)
if zx <= -u(360) or zx >= w + u(360) or zy <= -u(360) or zy >= h + u(360) then return end

local cl = z._cl or CL.classifyZone(z)
local col = cl.color
local isSelected = st.selectedZoneID == z.id
local badgeR = u(33)
local ringR = badgeR - u(2)
local ringThick = math.max(2, u(3.5))
local fontBadge = MRPUI.Font("heading")
local fontName = MRPUI.Font("action")
local fontStatus = MRPUI.Font("meta")

colZoneFill.r, colZoneFill.g, colZoneFill.b, colZoneFill.a = col.r, col.g, col.b, isSelected and 52 or 34

if z.shape == "box" and z.minPos and z.maxPos then
local x1, y1 = worldToScreen(z.minPos.x, z.maxPos.y, w, h)
local x2, y2 = worldToScreen(z.maxPos.x, z.minPos.y, w, h)
local bx, by = math.min(x1, x2), math.min(y1, y2)
local bw = math.max(u(88), math.abs(x2 - x1))
local bh = math.max(u(88), math.abs(y2 - y1))
R.Rect(bx, by, bw, bh, 0, colZoneFill)
R.Outline(bx, by, bw, bh, 0, col, isSelected and 2 or 1.5)
else
local radPx = math.max(u(56), (z.radius or 260) / upp)
drawCircleFill(zx, zy, radPx, colZoneFill)
drawCircleOutline(zx, zy, radPx, isSelected and 2 or 1.5, col)
end

if cl.kind == "contested" then
drawCircleOutline(zx, zy, badgeR + u(11), 1.5, colContestedRing)
end

drawCircleFill(zx, zy, badgeR, colBadgeBg)
drawCircleOutline(zx, zy, ringR, ringThick, colRingTrack)

if cl.progress > 0.005 then
drawCircleArc(zx, zy, ringR, ringThick, cl.progress, col)
else
drawCircleOutline(zx, zy, ringR, math.max(1.5, u(2)), col)
end

local letter = CTF.GetZoneLetter(z, idx)
draw.SimpleText(letter, fontBadge, zx, zy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

if st.pdaPositionsOnly then return end
local upperName = z._upperName or CL.upper(z.name or z.id or "")
local curScaleKey = u(100)

if not z._cartoucheW or z._cartoucheScale ~= curScaleKey then
surface.SetFont(fontName)
local nameW = surface.GetTextSize(upperName)
surface.SetFont(fontStatus)
local statW = surface.GetTextSize(cl.mapStatus)
z._cartoucheW = math.Clamp(math.max(nameW, statW) + u(44), u(188), u(280))
z._cartoucheScale = curScaleKey
end

local cw, ch = z._cartoucheW, u(58)
local cx = math.floor(zx - cw * 0.5)
local cy = math.floor(zy + badgeR + u(8))
R.Rect(cx, cy, cw, ch, 0, colPanelBg)
R.Outline(cx, cy, cw, ch, 0, isSelected and C.gold or colPanelBorder, isSelected and 2 or 1)
draw.SimpleText(upperName, fontName, zx, cy + u(19), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(cl.mapStatus, fontStatus, zx, cy + u(43), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

pushHitZone(zx - badgeR, zy - badgeR, badgeR * 2, badgeR * 2, z)
pushHitZone(cx, cy, cw, ch, z)
end

local function drawSingleAlly(ally, me, w, h, u, showNames, worldToScreen)
if IsValid(ally.ent) and ally.ent == me then return end

local ax, ay = worldToScreen(ally.x, ally.y, w, h)
if ax <= -u(160) or ax >= w + u(160) or ay <= -u(60) or ay >= h + u(60) then return end

if not showNames then
drawCircleFill(ax, ay, u(7), colBadgeBg)
drawCircleFill(ax, ay, u(4.5), C.gold)

return
end

local allyFont = MRPUI.Font("meta")
local scaleTag = u(100)

if not ally._label or ally._labelScale ~= scaleTag then
ally._label = resolveAllyLabel(ally, me)
surface.SetFont(allyFont)
ally._labelW = surface.GetTextSize(ally._label)
ally._labelScale = scaleTag
end

local ph = u(28)
local pw = ally._labelW + u(34)
local px = math.floor(ax - u(13))
local py = math.floor(ay - ph * 0.5)
R.Rect(px, py, pw, ph, 0, colPanelBg)
R.Outline(px, py, pw, ph, 0, colPanelBorder, 1)
drawCircleFill(px + u(13), ay, u(4.5), C.gold)
draw.SimpleText(ally._label, allyFont, px + u(24), ay, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawLocalPlayerMarker(me, w, h, u, worldToScreen)
if not IsValid(me) then return end

local pPos = me:GetPos()
local px, py = worldToScreen(pPos.x, pPos.y, w, h)
local discR = u(18)

drawCircleFill(px, py, discR, colBadgeBg)
drawCircleOutline(px, py, discR, 1.5, C.text)

local yawRad = math.rad(me:EyeAngles().y or 0)
local dirX, dirY = math.cos(yawRad), -math.sin(yawRad)
local perpX, perpY = -dirY, dirX
playerArrowPoly[1].x = px + dirX * u(9)
playerArrowPoly[1].y = py + dirY * u(9)
playerArrowPoly[2].x = px - dirX * u(6) + perpX * u(6.5)
playerArrowPoly[2].y = py - dirY * u(6) + perpY * u(6.5)
playerArrowPoly[3].x = px - dirX * u(6) - perpX * u(6.5)
playerArrowPoly[3].y = py - dirY * u(6) - perpY * u(6.5)
draw.NoTexture()
surface.SetDrawColor(C.text)
surface.DrawPoly(playerArrowPoly)
end


function CTF.BuildTacticalMapView(parent, u, fullscreen, pda)
if not pda and CTF.CloseMapPDA then CTF.CloseMapPDA() end
local st = pda and table.Copy(CTF._mapState) or CTF._mapState
if pda then
st.pdaPositionsOnly = true
st._zoomInitialized, st.showGrid, st.showZones, st.showAllyNames = false, true, true, false
end
local ply = LocalPlayer()
local myChar = IsValid(ply) and ply:GetChar() or nil
local myFaction = myChar and myChar:GetFaction() or ""
local adminAllowed = isMapAdmin(ply)

st.tracking = true
st.drawerMode = nil
st.adminCreating = false

if not st._zoomInitialized then
st.zoom = DEFAULT_ZOOM
st._zoomInitialized = true
else
st.zoom = math.Clamp(st.zoom or DEFAULT_ZOOM, ZOOM_MIN, ZOOM_MAX)
end

if IsValid(ply) then
local p = ply:GetPos()
st.camX, st.camY = p.x, p.y
end

CL.refreshZoneCache()
CTF.RequestTopoBake()

if (not CTF._syncReceived or next(CTF.Zones) == nil) and CTF.RequestSync then
CTF.RequestSync(true)
end

local function requestAllies()
if not IsValid(parent) then return end

net.Start("ParadoxMRP:TacticalAlliesRequest")
net.SendToServer()
end

requestAllies()
timer.Create("ParadoxMRP:TacticalAlliesPoll", 1.2, 0, function()
if not IsValid(parent) then
timer.Remove("ParadoxMRP:TacticalAlliesPoll")

return
end

requestAllies()
end)

local root = vgui.Create("EditablePanel", parent)
root:Dock(FILL)
root:SetPaintBackgroundEnabled(false)


local viewport = vgui.Create("DPanel", root)
if pda then root.mapViewport = viewport end
viewport:SetCursor("sizeall")
viewport:SetZPos(1)

local hitZonePool = {}
local hitZoneCount = 0

local function pushHitZone(x, y, w, h, zone)
hitZoneCount = hitZoneCount + 1
local slot = hitZonePool[hitZoneCount]

if not slot then
slot = {}
hitZonePool[hitZoneCount] = slot
end

slot.x, slot.y, slot.w, slot.h, slot.zone = x, y, w, h, zone
end

local function worldUnitsPerPixel(vw, vh)
local spanX = math.max(2048, topoCache.maxX - topoCache.minX)
local spanY = math.max(2048, topoCache.maxY - topoCache.minY)
local coverUpp = math.min(spanX / math.max(1, vw), spanY / math.max(1, vh))

return (coverUpp * DEFAULT_ZOOM) / math.max(ZOOM_MIN, st.zoom)
end

local function clampCamera(vw, vh)
if vw <= 0 or vh <= 0 then return end

local upp = worldUnitsPerPixel(vw, vh)
local halfW = vw * 0.5 * upp
local halfH = vh * 0.5 * upp
local spanX = topoCache.maxX - topoCache.minX
local spanY = topoCache.maxY - topoCache.minY

if halfW * 2 >= spanX then
st.camX = (topoCache.minX + topoCache.maxX) * 0.5
else
st.camX = math.Clamp(st.camX, topoCache.minX + halfW, topoCache.maxX - halfW)
end

if halfH * 2 >= spanY then
st.camY = (topoCache.minY + topoCache.maxY) * 0.5
else
st.camY = math.Clamp(st.camY, topoCache.minY + halfH, topoCache.maxY - halfH)
end
end

local function worldToScreen(wx, wy, vw, vh)
local upp = worldUnitsPerPixel(vw, vh)
local sx = vw * 0.5 + (wx - st.camX) / upp
local sy = vh * 0.5 - (wy - st.camY) / upp

return sx, sy, upp
end

local layoutMetrics = {
w = 0,
h = 0,
drawerOpen = false,
pad = 0,
topY = 0,
drawerW = 0,
drawerH = 0,
rightBtnH = 0,
barX = 0,
barW = 0,
safeLeft = 0,
safeRight = 0,
safeTop = 0,
safeBot = 0,
safeCx = 0,
safeCy = 0,
}

local function syncLayoutMetrics(vw, vh)
local drawerOpen = st.drawerMode ~= nil

if layoutMetrics.w == vw and layoutMetrics.h == vh and layoutMetrics.drawerOpen == drawerOpen then
return layoutMetrics
end

local pad = fullscreen and math.max(u(72), math.floor((vw - u(1776)) * 0.5)) or u(16)
local topY = fullscreen and u(38) or u(16)
local drawerW = math.min(u(448), math.max(u(340), math.floor(vw * 0.28)))
local drawerH = math.min(u(800), math.max(u(260), vh - topY - u(22)))
local rightBtnH = adminAllowed and u(104) or u(48)
local leftEdge = pad + u(298) + u(20)
local rightEdge = drawerOpen and (vw - pad - drawerW - u(20)) or (vw - pad - u(240) - u(20))
local availW = math.max(u(320), rightEdge - leftEdge)
local barW = math.min(u(840), availW)
local targetX = fullscreen and (pad + u(408)) or math.floor(leftEdge + (availW - barW) * 0.5)
local barX = math.Clamp(targetX, leftEdge, math.max(leftEdge, rightEdge - barW))
local safeLeft = pad + u(298) + u(32)
local safeRight = drawerOpen and (vw - pad - drawerW - u(32)) or (vw - pad - u(240) - u(32))
local safeTop = topY + u(58) + u(28)
local safeBot = vh - u(44)

layoutMetrics.w = vw
layoutMetrics.h = vh
layoutMetrics.drawerOpen = drawerOpen
layoutMetrics.pad = pad
layoutMetrics.topY = topY
layoutMetrics.drawerW = drawerW
layoutMetrics.drawerH = drawerH
layoutMetrics.rightBtnH = rightBtnH
layoutMetrics.barX = barX
layoutMetrics.barW = barW
layoutMetrics.safeLeft = safeLeft
layoutMetrics.safeRight = math.max(safeLeft, safeRight)
layoutMetrics.safeTop = safeTop
layoutMetrics.safeBot = math.max(safeTop, safeBot)
layoutMetrics.safeCx = (layoutMetrics.safeLeft + layoutMetrics.safeRight) * 0.5
layoutMetrics.safeCy = (layoutMetrics.safeTop + layoutMetrics.safeBot) * 0.5

return layoutMetrics
end

local function isPointOccludedByOverlay(px, py, margin, vw, vh)
local lm = syncLayoutMetrics(vw, vh)
local pad = lm.pad
local topY = lm.topY

if px <= pad + u(298) + margin and py <= topY + u(368) + margin then
return true
end

if px <= pad + u(260) + margin and py >= vh - u(274) - margin then
return true
end

if px >= lm.barX - margin and px <= lm.barX + lm.barW + margin and py <= topY + u(58) + margin then
return true
end

if lm.drawerOpen then
return px >= vw - pad - lm.drawerW - margin and py <= topY + lm.drawerH + margin
end

return px >= vw - pad - u(240) - margin and py <= topY + lm.rightBtnH + margin
end

local function focusWorldInClearZone(wx, wy, vw, vh)
if vw <= 0 or vh <= 0 then
st.camX, st.camY = wx, wy

return
end

local lm = syncLayoutMetrics(vw, vh)
local upp = worldUnitsPerPixel(vw, vh)
st.camX = wx - (lm.safeCx - vw * 0.5) * upp
st.camY = wy + (lm.safeCy - vh * 0.5) * upp
clampCamera(vw, vh)
end

local function frameTrackingCamera(pos, vw, vh)
if vw <= 0 or vh <= 0 then return end

local lm = syncLayoutMetrics(vw, vh)
local upp = worldUnitsPerPixel(vw, vh)

focusWorldInClearZone(pos.x, pos.y, vw, vh)

local px, py = worldToScreen(pos.x, pos.y, vw, vh)
local margin = u(34)
local pad = lm.pad
local topY = lm.topY

if lm.drawerOpen then
local drawerLeft = vw - pad - lm.drawerW - margin

if px > drawerLeft and py < topY + lm.drawerH + margin then
st.camX = st.camX + math.min(px - drawerLeft, vw - drawerLeft) * upp
px, py = worldToScreen(pos.x, pos.y, vw, vh)
end
else
local btnLeft = vw - pad - u(240) - margin
local btnBot = topY + lm.rightBtnH + margin

if px > btnLeft and py < btnBot then
if btnLeft > lm.barX + lm.barW + margin then
st.camX = st.camX + math.min(px - btnLeft, vw - btnLeft) * upp
else
st.camY = st.camY + math.min(btnBot - py, btnBot) * upp
end

px, py = worldToScreen(pos.x, pos.y, vw, vh)
end
end

local leftClear = pad + u(298) + margin

if px < leftClear and (py < topY + u(368) + margin or py > vh - u(274) - margin) then
st.camX = st.camX - math.min(leftClear - px, leftClear) * upp
px, py = worldToScreen(pos.x, pos.y, vw, vh)
end

local barBot = topY + u(58) + margin

if px >= lm.barX - margin and px <= lm.barX + lm.barW + margin and py < barBot then
st.camY = st.camY + math.min(barBot - py, barBot) * upp
end
end


local countersPanel = vgui.Create("DPanel", root)
countersPanel:SetZPos(4)
countersPanel:SetMouseInputEnabled(false)
countersPanel.Paint = function(_, w, h)
paintCountersBar(w, h, u)
end

local ctrlPanel = vgui.Create("DPanel", root)
ctrlPanel:SetZPos(5)
ctrlPanel.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colPanelBg)
R.Outline(0, 0, w, h, 0, colPanelBorder, 1)
R.Rect(u(20), u(90), w - u(40), 1, 0, C.border)
R.Rect(u(20), u(241), w - u(40), 1, 0, C.border)
end

local mapTitleLbl = UI.Create("DLabel", ctrlPanel)
mapTitleLbl:SetFont(MRPUI.Font("heading"))
mapTitleLbl:SetTextColor(C.text)
mapTitleLbl:SetText("CARTE TACTIQUE")
mapTitleLbl:SetPos(u(20), u(14))
mapTitleLbl:SetSize(u(258), u(38))
MRPUI.StyleLabel(mapTitleLbl, "heading", 4)

local mapSubLbl = UI.Create("DLabel", ctrlPanel)
mapSubLbl:SetFont(MRPUI.Font("meta"))
mapSubLbl:SetTextColor(C.muted)
mapSubLbl:SetText(game and game.GetMap and game.GetMap() or "Carte")
mapSubLbl:SetPos(u(20), u(54))
mapSubLbl:SetSize(u(258), u(22))

local chkZones = makeLayerCheckRow(ctrlPanel, u, st, "Zones de conquête", "showZones")
chkZones:SetPos(u(16), u(104))
chkZones:SetSize(u(266), u(38))

local chkAllies = makeLayerCheckRow(ctrlPanel, u, st, "Noms alliés", "showAllyNames")
chkAllies:SetPos(u(16), u(146))
chkAllies:SetSize(u(266), u(38))

local chkGrid = makeLayerCheckRow(ctrlPanel, u, st, "Grille", "showGrid")
chkGrid:SetPos(u(16), u(188))
chkGrid:SetSize(u(266), u(38))

local zoomLbl = UI.Create("DLabel", ctrlPanel)
zoomLbl:SetFont(MRPUI.Font("meta"))
zoomLbl:SetTextColor(C.text)
zoomLbl:SetContentAlignment(5)
zoomLbl:SetPos(u(60), u(253))
zoomLbl:SetSize(u(78), u(40))

local function updateZoomText()
zoomLbl:SetText(string.gsub(string.format("%.1f ×", st.zoom), "%.", ","))
end

updateZoomText()

local btnZoomOut = makeZoomControlButton(ctrlPanel, u, "minus", "Zoom arrière", function()
st.zoom = math.Clamp(math.Round(st.zoom - ZOOM_STEP, 2), ZOOM_MIN, ZOOM_MAX)
clampCamera(viewport:GetWide(), viewport:GetTall())
updateZoomText()
end)
btnZoomOut:SetPos(u(20), u(253))
btnZoomOut:SetSize(u(40), u(40))

local btnZoomIn = makeZoomControlButton(ctrlPanel, u, "plus", "Zoom avant", function()
st.zoom = math.Clamp(math.Round(st.zoom + ZOOM_STEP, 2), ZOOM_MIN, ZOOM_MAX)
clampCamera(viewport:GetWide(), viewport:GetTall())
updateZoomText()
end)
btnZoomIn:SetPos(u(138), u(253))
btnZoomIn:SetSize(u(40), u(40))

local btnFit = makeZoomControlButton(ctrlPanel, u, "crosshair", "Recentrer et réinitialiser", function()
st.tracking = true
st.zoom = DEFAULT_ZOOM
updateZoomText()

local p = LocalPlayer()
local vw, vh = viewport:GetWide(), viewport:GetTall()

if IsValid(p) then
frameTrackingCamera(p:GetPos(), vw, vh)
else
clampCamera(vw, vh)
end
end)
btnFit:SetPos(u(190), u(253))
btnFit:SetSize(u(88), u(40))


local trackPanel = vgui.Create("DPanel", root)
trackPanel:SetZPos(5)
trackPanel.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colPanelBg)
R.Outline(0, 0, w, h, 0, colPanelBorder, 1)
R.Rect(u(148), u(15), 1, h - u(30), 0, C.border)
end

local btnTrackActive = UI.Create("DButton", trackPanel)
btnTrackActive:SetText("")
btnTrackActive:SetPos(0, 0)
btnTrackActive:SetSize(u(148), u(48))
btnTrackActive.Paint = function(self, w, h)
if self:IsHovered() then
R.Rect(1, 1, w - 2, h - 2, 0, C.hover)
end

local col = st.tracking and C.gold or C.muted
UI.Icon("pin", u(18), math.floor((h - u(22)) * 0.5), u(22), col)
draw.SimpleText("Suivi actif", MRPUI.Font("body14"), u(50), h * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

btnTrackActive.DoClick = function()
st.tracking = true

local p = LocalPlayer()
local vw, vh = viewport:GetWide(), viewport:GetTall()

if IsValid(p) then
frameTrackingCamera(p:GetPos(), vw, vh)
else
clampCamera(vw, vh)
end
end

local btnFreeView = UI.Create("DButton", trackPanel)
btnFreeView:SetText("")
btnFreeView:SetPos(u(149), 0)
btnFreeView:SetSize(u(149), u(48))
btnFreeView.Paint = function(self, w, h)
if self:IsHovered() then
R.Rect(1, 1, w - 2, h - 2, 0, C.hover)
end

local col = (not st.tracking) and C.gold or C.muted
draw.SimpleText("Vue libre", MRPUI.Font("body14"), u(16), h * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

btnFreeView.DoClick = function()
st.tracking = false
end


local legendPanel = vgui.Create("DPanel", root)
legendPanel:SetZPos(4)
legendPanel:SetMouseInputEnabled(false)
legendPanel.Paint = function(_, w, h)
paintLegendCard(w, h, u)
end

local scalePanel = vgui.Create("DPanel", root)
scalePanel:SetZPos(4)
scalePanel:SetMouseInputEnabled(false)
scalePanel.Paint = function(_, _, h)
local vw, vh = viewport:GetWide(), viewport:GetTall()
if vw <= 0 or vh <= 0 then return end

local upp = worldUnitsPerPixel(vw, vh)
local barW, label = pickScaleBar(upp, u)
local lineY = math.floor(h * 0.5) + u(2)
local tickH = u(8)

R.Rect(0, lineY, barW, 2, 0, C.text)
R.Rect(0, lineY - tickH + 2, 2, tickH, 0, C.text)
R.Rect(math.floor(barW * 0.5), lineY - tickH + 2, 2, tickH, 0, C.text)
R.Rect(barW - 2, lineY - tickH + 2, 2, tickH, 0, C.text)
draw.SimpleText(label, MRPUI.Font("meta"), barW + u(14), lineY - u(2),
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


local rightCol = vgui.Create("DPanel", root)
rightCol:SetZPos(6)
rightCol:SetVisible(false)
rightCol.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, colPanelBg)
R.Outline(0, 0, w, h, 0, colPanelBorder, 1)
end

local sectorsBtn = MRPUI.LayoutButton(root)
sectorsBtn:SetZPos(5)
sectorsBtn.paradoxVariant = "primary"
sectorsBtn:SetFont(MRPUI.Font("action"))
sectorsBtn:SetContentAlignment(4)
sectorsBtn:SetTextInset(u(16), 0)
sectorsBtn:SetText("SECTEURS")

local manageBtn
if adminAllowed then
manageBtn = MRPUI.LayoutButton(root)
manageBtn:SetZPos(5)
manageBtn.paradoxVariant = "secondary"
manageBtn:SetFont(MRPUI.Font("action"))
manageBtn:SetText("GÉRER")
end

local openDrawer, closeDrawer, centerOnZone

local function syncActionButtons()
local open = st.drawerMode ~= nil
rightCol:SetVisible(open)
sectorsBtn:SetVisible(not open)

if IsValid(manageBtn) then
manageBtn:SetVisible(not open)
end

root:InvalidateLayout()
end

closeDrawer = function()
st.drawerMode = nil
st.adminCreating = false
syncActionButtons()
end

local function buildDrawer()
CL.buildRightPanel({
rightCol = rightCol,
u = u,
st = st,
ply = ply,
myFaction = myFaction,
orderedZones = CTF.GetOrderedZones,
classifyZone = CL.classifyZone,
isMapAdmin = isMapAdmin,
centerOnZone = centerOnZone,
closeDrawer = closeDrawer,
})
end

openDrawer = function(mode)
st.drawerMode = mode
st.adminCreating = false
syncActionButtons()
buildDrawer()
end

centerOnZone = function(zone, skipDrawerRebuild)
if not zone then return end

st.selectedZoneID = zone.id
st.tracking = false

if not st.drawerMode then
openDrawer("sectors")
focusWorldInClearZone(zone.pos.x, zone.pos.y, viewport:GetWide(), viewport:GetTall())

return
end

focusWorldInClearZone(zone.pos.x, zone.pos.y, viewport:GetWide(), viewport:GetTall())

if not skipDrawerRebuild then
if rightCol._refreshSectorList then
rightCol._refreshSectorList()
else
buildDrawer()
end
end
end

sectorsBtn.DoClick = function()
openDrawer("sectors")
end

if IsValid(manageBtn) then
manageBtn.DoClick = function()
st.selectedZoneID = nil
openDrawer("admin")
end
end


viewport.OnMousePressed = function(self, code)
if code ~= MOUSE_LEFT then return end

local mx, my = self:CursorPos()

for i = hitZoneCount, 1, -1 do
local hit = hitZonePool[i]

if mx >= hit.x and mx <= hit.x + hit.w and my >= hit.y and my <= hit.y + hit.h then
centerOnZone(hit.zone)

return
end
end

self._dragging = true
self._dragX, self._dragY = mx, my
self:MouseCapture(true)
end

viewport.OnCursorMoved = function(self, mx, my)
if not self._dragging then return end

local dx, dy = mx - self._dragX, my - self._dragY
self._dragX, self._dragY = mx, my

if math.abs(dx) > 0 or math.abs(dy) > 0 then
st.tracking = false
local vw, vh = self:GetWide(), self:GetTall()
local upp = worldUnitsPerPixel(vw, vh)
st.camX = st.camX - dx * upp
st.camY = st.camY + dy * upp
clampCamera(vw, vh)
end
end

viewport.OnMouseReleased = function(self, code)
if code ~= MOUSE_LEFT then return end

self._dragging = false
self:MouseCapture(false)
end

viewport.OnMouseWheeled = function(_, delta)
st.zoom = math.Clamp(math.Round(st.zoom + delta * ZOOM_WHEEL_STEP, 2), ZOOM_MIN, ZOOM_MAX)
clampCamera(viewport:GetWide(), viewport:GetTall())
updateZoomText()

return true
end

viewport.Paint = function(self, w, h)
local me = LocalPlayer()

if st.tracking and IsValid(me) then
frameTrackingCamera(me:GetPos(), w, h)
else
clampCamera(w, h)
end

if not fullscreen then
R.BeginMask(self, w, h, u(4))
end

R.Rect(0, 0, w, h, 0, C.canvas)

local upp = worldUnitsPerPixel(w, h)
local worldSpanX = math.max(1, topoCache.maxX - topoCache.minX)
local worldSpanY = math.max(1, topoCache.maxY - topoCache.minY)


if topoCache.ready and topoCache.mat then
local mapLeft = w * 0.5 + (topoCache.minX - st.camX) / upp
local mapRight = w * 0.5 + (topoCache.maxX - st.camX) / upp
local mapTop = h * 0.5 - (topoCache.maxY - st.camY) / upp
local mapBot = h * 0.5 - (topoCache.minY - st.camY) / upp
local drawX0 = math.max(0, mapLeft)
local drawY0 = math.max(0, mapTop)
local drawX1 = math.min(w, mapRight)
local drawY1 = math.min(h, mapBot)

if drawX1 > drawX0 and drawY1 > drawY0 then
local leftW = st.camX + (drawX0 - w * 0.5) * upp
local rightW = st.camX + (drawX1 - w * 0.5) * upp
local topW = st.camY - (drawY0 - h * 0.5) * upp
local botW = st.camY - (drawY1 - h * 0.5) * upp
local u0 = math.Clamp((leftW - topoCache.minX) / worldSpanX, 0, 1)
local u1 = math.Clamp((rightW - topoCache.minX) / worldSpanX, 0, 1)
local v0 = math.Clamp((topoCache.maxY - topW) / worldSpanY, 0, 1)
local v1 = math.Clamp((topoCache.maxY - botW) / worldSpanY, 0, 1)

surface.SetMaterial(topoCache.mat)
surface.SetDrawColor(255, 255, 255, 255)
surface.DrawTexturedRectUV(drawX0, drawY0, drawX1 - drawX0, drawY1 - drawY0, u0, v0, u1, v1)
end
end

surface.SetDrawColor(colTopoContrast)
surface.DrawRect(0, 0, w, h)
R.Gradient(0, 0, w, u(140), 0, colVignetteTop, C.transparent, true)
R.Gradient(0, h - u(120), w, u(120), 0, C.transparent, colVignetteTop, true)


if st.showGrid then
drawTacticalGrid(w, h, st.camX, st.camY, upp, u, pda)
end


hitZoneCount = 0
if st.showZones then
local zones = CTF.GetOrderedZones()

for i = 1, #zones do
if not pda or zones[i].isOutpost or (ParadoxMRP.Outposts and ParadoxMRP.Outposts.OutpostIDFromZone(zones[i].id)) then
drawSingleZone(zones[i], i, w, h, upp, u, st, worldToScreen, pushHitZone)
end
end
end


for i = 1, #CTF._allies do
drawSingleAlly(CTF._allies[i], me, w, h, u, st.showAllyNames, worldToScreen)
end

if MarnalLaser then
MarnalLaser.Draw(function(pos) return worldToScreen(pos.x,pos.y,w,h) end,w,0,h,pda)
end


drawLocalPlayerMarker(me, w, h, u, worldToScreen)

if not fullscreen then
R.EndMask(self)
R.Outline(0, 0, w, h, u(4), colPanelBorder, 1)
end
end


local playerOverlay = vgui.Create("DPanel", root)
playerOverlay:SetZPos(7)
playerOverlay:SetMouseInputEnabled(false)
playerOverlay:SetKeyboardInputEnabled(false)
playerOverlay.Paint = function(_, w, h)
local me = LocalPlayer()
if not IsValid(me) or w <= 0 or h <= 0 then return end

local pPos = me:GetPos()
local px, py = worldToScreen(pPos.x, pPos.y, w, h)

if px < u(18) or px > w - u(18) or py < u(18) or py > h - u(18) then return end

if isPointOccludedByOverlay(px, py, u(18), w, h) then
drawLocalPlayerMarker(me, w, h, u, worldToScreen)
end
end


local footerHints
local mapKeyLabel = ParadoxMRP.Binds and ParadoxMRP.Binds.GetKeyLabel("map") or "M"
local f4Root = fullscreen and IsValid(parent) and parent:GetParent() or nil
local wDrag, wWheel, wMapKey = 0, 0, 0
local hintGap, hint1W, hint2W, closeLabelW = 0, 0, 0, 0
local allHintsW, twoHintsW = 0, 0

if IsValid(f4Root) and f4Root:GetName() == "ParadoxMRPF4Menu" then
wDrag = math.max(u(82), MRPUI.TextWidth("GLISSER", "footerKey") + u(18))
wWheel = math.max(u(82), MRPUI.TextWidth("MOLETTE", "footerKey") + u(18))
wMapKey = math.max(u(34), MRPUI.TextWidth(mapKeyLabel, "footerKey") + u(18))
hintGap = u(28)
closeLabelW = MRPUI.TextWidth("Fermer", "footerLabel")
hint1W = wDrag + u(14) + MRPUI.TextWidth("Déplacer", "footerLabel")
hint2W = wWheel + u(14) + MRPUI.TextWidth("Zoomer", "footerLabel")

local hint3W = wMapKey + u(14) + closeLabelW
twoHintsW = hint1W + hintGap + hint2W
allHintsW = twoHintsW + hintGap + hint3W

footerHints = vgui.Create("DPanel", f4Root)
footerHints:SetZPos(12)
footerHints:SetMouseInputEnabled(false)
footerHints:SetKeyboardInputEnabled(false)
footerHints.Paint = function(self, w, h)
local count = self._hintCount or 0
if count <= 0 then return end

local midY = h * 0.5
local drawnW = count >= 3 and allHintsW or twoHintsW
local centerX = math.floor((self._rootW - drawnW) * 0.5) - self._leftX
local sx = math.Clamp(centerX, 0, math.max(0, w - drawnW))

drawKeyCapHint(sx, midY, "GLISSER", "Déplacer", wDrag, u)
sx = sx + hint1W + hintGap
drawKeyCapHint(sx, midY, "MOLETTE", "Zoomer", wWheel, u)

if count >= 3 then
sx = sx + hint2W + hintGap
drawKeyCapHint(sx, midY, mapKeyLabel, "Fermer", wMapKey, u)
end
end
end

root.PerformLayout = function(_, w, h)
local lm = syncLayoutMetrics(w, h)
local pad = lm.pad
local topY = lm.topY
local drawerW = lm.drawerW
local drawerH = lm.drawerH

viewport:SetPos(0, 0)
viewport:SetSize(w, h)

playerOverlay:SetPos(0, 0)
playerOverlay:SetSize(w, h)

ctrlPanel:SetPos(pad, topY)
ctrlPanel:SetSize(u(298), u(310))

trackPanel:SetPos(pad, topY + u(320))
trackPanel:SetSize(u(298), u(48))

legendPanel:SetPos(pad, h - u(214) - u(60))
legendPanel:SetSize(u(260), u(214))

scalePanel:SetPos(pad + u(2), h - u(48))
scalePanel:SetSize(u(260), u(28))

sectorsBtn:SetPos(w - pad - u(240), topY)
sectorsBtn:SetSize(u(240), u(48))

if IsValid(manageBtn) then
manageBtn:SetPos(w - pad - u(240), topY + u(56))
manageBtn:SetSize(u(240), u(48))
end

rightCol:SetPos(w - pad - drawerW, topY)
rightCol:SetSize(drawerW, drawerH)

countersPanel:SetPos(lm.barX, topY)
countersPanel:SetSize(lm.barW, u(58))

if IsValid(footerHints) and IsValid(f4Root) then
local fw, fh = f4Root:GetWide(), f4Root:GetTall()
local f4Pad = math.max(u(72), math.floor((fw - u(1776)) * 0.5))
local f4Key = ParadoxMRP.Binds and ParadoxMRP.Binds.GetKeyLabel("f4") or "F4"
local f4KeyW = math.max(u(40), MRPUI.TextWidth(f4Key, "meta") + u(22))
local leftFootEnd = f4Pad + u(176) + f4KeyW + u(14) + closeLabelW + u(24)
local rightFootStart = fw - f4Pad - u(345)
local freeW = rightFootStart - leftFootEnd
local hintCount = 0

if fw >= 1280 and freeW >= allHintsW then
hintCount = 3
elseif fw >= 1280 and freeW >= twoHintsW then
hintCount = 2
end

footerHints._hintCount = hintCount
footerHints._rootW = fw
footerHints._leftX = leftFootEnd
footerHints:SetVisible(hintCount > 0)

if hintCount > 0 then
footerHints:SetPos(leftFootEnd, fh - u(88))
footerHints:SetSize(freeW, u(88))
end
end
end

hook.Add("ParadoxMRP:CaptureZonesChanged", "ParadoxMRP:TacticalMapZones", function()
if not IsValid(root) or not st.drawerMode then return end

local curAdminMode = st.drawerMode == "admin" and isMapAdmin(LocalPlayer())

if rightCol._drawerAdminMode ~= curAdminMode or rightCol._drawerCreating ~= st.adminCreating then
buildDrawer()

return
end

if not st.adminCreating and rightCol._refreshSectorList then
rightCol._refreshSectorList()
elseif not st.adminCreating then
buildDrawer()
end
end)

CTF._currentMapRoot = root
root.OnRemove = function()
if CTF._currentMapRoot ~= root then return end
CTF._currentMapRoot = nil
hook.Remove("ParadoxMRP:CaptureZonesChanged", "ParadoxMRP:TacticalMapZones")
timer.Remove("ParadoxMRP:TacticalAlliesPoll")

if IsValid(footerHints) then
footerHints:Remove()
end
end

return root
end


if CTF.CloseMapPDA then CTF.CloseMapPDA() end
CTF.CloseMapPDA, CTF.TogglePDA, CTF.StowForRadio = nil, nil, nil
hook.Remove("PreDrawPlayerHands","ParadoxMRP:PDAHands")
hook.Remove("CreateMove","ParadoxMRP:PDASights")
hook.Remove("PostRender","ParadoxMRP:PDARender")

local function clearOldGestures()
if MarnalResetGestures then MarnalResetGestures() end
for _,event in ipairs({"Think","UpdateAnimation","PostPlayerDraw","EntityRemoved","PreCleanupMap"}) do
hook.Remove(event,"MarnalGestures")
end
hook.Remove("PostRender","MarnalShoulder")
hook.Remove("PostPlayerDraw","ParadoxMRP:RadioInHand")
hook.Remove("UpdateAnimation","ParadoxMRP:RadioPose")
hook.Remove("EntityRemoved","ParadoxMRP:RadioPose")
MarnalResetGestures, MarnalLeftBusy, MarnalWearsVest = nil, nil, nil
MarnalPDAView, MarnalRadioProgress, MarnalShoulderActive = nil, nil, nil
end
clearOldGestures()
hook.Add("InitPostEntity","ParadoxMRP:PauseGestures",clearOldGestures)

local function openTacticalMap()
if ParadoxMRP.F4 and ParadoxMRP.F4.Open then
if ParadoxMRP.F4.IsOpen() and ParadoxMRP.F4.GetActiveView() == "map" then
ParadoxMRP.F4.Close()
else
ParadoxMRP.F4.Open("map")
end
end
end





local lastMapKey, mapHeld
hook.Remove("StartChat", "ParadoxMRP:TacticalMapChat")
hook.Remove("FinishChat", "ParadoxMRP:TacticalMapChat")

local function tacticalKey()
local binds = ParadoxMRP.Binds
return binds and binds.GetKey("map") or KEY_M
end

local function mapPressed(key)
if mapHeld and lastMapKey == key then return end
lastMapKey, mapHeld = key, true
local f4 = ParadoxMRP.F4
if not f4 or not f4.Open or f4.IsOpen() then return end
if gui.IsGameUIVisible() or gui.IsConsoleVisible() or not system.HasFocus() then return end
local binds = ParadoxMRP.Binds
if binds and not binds.CanTriggerShortcut() then return end
if not binds and IsValid(vgui.GetKeyboardFocus()) then return end
local ply = LocalPlayer()
if not IsValid(ply) or not ply:GetChar() then return end
local s, now = f4._cl, CurTime()
if now < mapToggleCooldown or (s and now < (s.toggleCooldown or 0)) then return end
mapToggleCooldown = now + 0.3
if s then s.toggleCooldown = mapToggleCooldown end
openTacticalMap()
end

hook.Add("PlayerButtonDown", "ParadoxMRP:ToggleTacticalMapKey", function(ply, key)
if ply ~= LocalPlayer() or key <= 0 or key ~= tacticalKey() or not IsFirstTimePredicted() then return end
mapPressed(key)
end)

hook.Add("Think", "ParadoxMRP:TacticalMapKeyboard", function()
local key = tacticalKey()
local down = key > 0 and input.IsKeyDown(key)
if lastMapKey and key ~= lastMapKey then
lastMapKey, mapHeld = key, down
return
end
lastMapKey = key
if not down then mapHeld = false return end
if not mapHeld then mapPressed(key) end
end)

concommand.Add("paradoxmrp_map", openTacticalMap)
CTF.OpenMap = openTacticalMap

