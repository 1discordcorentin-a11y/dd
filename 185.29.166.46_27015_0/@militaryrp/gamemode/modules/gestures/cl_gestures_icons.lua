-- oink.industries
-- lua source: @militaryrp/gamemode/modules/gestures/cl_gestures_icons.lua

local UI = Paradox.UI
local R = UI.Renderer
local Gestures = ParadoxMRP.Gestures

local CIRCLE_SEGMENTS = 20
local HUB_SEGMENTS = 96
local SECTOR_SEGMENTS = 29
local GRAD_SEGMENTS = 7
local GRAD_HALF_SPAN = 14

local SECTOR_SPECS = {
{
poseID = Gestures.ATTENTION,
axisDeg = -90,
startDeg = -148,
endDeg = -32,
iconX = 0,
iconY = -181,
labelX = 0,
labelY = -137,
},
{
poseID = Gestures.SALUTE_FR,
axisDeg = 30,
startDeg = -28,
endDeg = 88,
iconX = 136,
iconY = 78,
labelX = 114,
labelY = 128,
},
{
poseID = Gestures.AT_EASE,
axisDeg = 150,
startDeg = 92,
endDeg = 208,
iconX = -136,
iconY = 78,
labelX = -114,
labelY = 128,
},
}

local HUB_TITLE_LIST = {"POSTURES", "REPOS LIBRE", "GARDE-À-VOUS", "SALUT MILITAIRE", "REPOS"}
local LEGEND_PRIMARY_LABELS = {"Valider", "Annuler", "Fermer"}

local SCRATCH = {
bg = Color(0, 0, 0, 255),
border = Color(0, 0, 0, 255),
accent = Color(0, 0, 0, 255),
text = Color(0, 0, 0, 255),
keyBg = Color(0, 0, 0, 255),
keyBorder = Color(0, 0, 0, 255),
}

local function setScratch(target, source, alpha)
target.r = source.r
target.g = source.g
target.b = source.b
target.a = math.Clamp(math.floor(alpha + 0.5), 0, 255)

return target
end

local function primRect(x1, y1, x2, y2)
return {
{x1, y1},
{x2, y1},
{x2, y2},
{x1, y2},
}
end

local function primCircle(cx, cy, r)
local pts = {}
local step = (math.pi * 2) / CIRCLE_SEGMENTS

for i = 0, CIRCLE_SEGMENTS - 1 do
local a = i * step
pts[i + 1] = {cx + math.cos(a) * r, cy + math.sin(a) * r}
end

return pts
end

local function primLine(x1, y1, x2, y2, w)
local dx = x2 - x1
local dy = y2 - y1
local len = math.sqrt(dx * dx + dy * dy)
local factor = len > 0 and (w / (2 * len)) or 0
local nx = -dy * factor
local ny = dx * factor

return {
{x1 - nx, y1 - ny},
{x2 - nx, y2 - ny},
{x2 + nx, y2 + ny},
{x1 + nx, y1 + ny},
}
end

local function primMirror(shape)
local out = {}

for i = #shape, 1, -1 do
local pt = shape[i]
out[#out + 1] = {-pt[1], pt[2]}
end

return out
end

local NORM_SHAPES = (function()
local head = primCircle(0, -0.71, 0.19)
local crown = {
{-0.25, -0.8},
{-0.19, -0.94},
{0.19, -0.94},
{0.25, -0.8},
}
local visor = primRect(-0.27, -0.82, 0.27, -0.75)
local torso = {
{-0.25, -0.37},
{-0.14, -0.44},
{0.14, -0.44},
{0.25, -0.37},
{0.2, 0.23},
{-0.2, 0.23},
}

local shoulderL = {
{-0.49, -0.32},
{-0.22, -0.4},
{-0.22, -0.24},
{-0.49, -0.17},
}
local shoulderR = primMirror(shoulderL)
local armL = primRect(-0.49, -0.32, -0.33, 0.3)
local armR = primMirror(armL)
local legR = primRect(0.04, 0.17, 0.2, 0.95)
local legL = primMirror(legR)

local spreadLegL = {
{-0.2, 0.16},
{-0.03, 0.18},
{-0.23, 0.95},
{-0.42, 0.95},
}
local spreadLegR = primMirror(spreadLegL)
local easeUpperL = primLine(-0.33, -0.32, -0.53, 0, 0.15)
local easeUpperR = primMirror(easeUpperL)
local easeForeL = primLine(-0.53, 0, 0.1, 0.26, 0.15)
local easeForeR = primMirror(easeForeL)

local saluteUpperR = primLine(-0.2, -0.31, -0.82, -0.36, 0.17)
local saluteForeR = primLine(-0.82, -0.36, -0.51, -0.61, 0.16)
local saluteHandR = {
{-0.61, -0.62},
{-0.29, -0.75},
{-0.25, -0.63},
{-0.49, -0.49},
}

return {
[Gestures.ATTENTION] = {
fg = {
head, crown, visor, torso,
shoulderL, shoulderR, armL, armR, legR, legL,
},
bg = nil,
},
[Gestures.AT_EASE] = {
fg = {
head, crown, visor, torso,
shoulderL, shoulderR, spreadLegL, spreadLegR,
easeUpperL, easeUpperR, easeForeL, easeForeR,
},
bg = {
primLine(-0.14, 0.03, 0.14, 0.23, 0.08),
primLine(0.14, 0.03, -0.14, 0.23, 0.08),
},
},
[Gestures.SALUTE_FR] = {
fg = {
head, crown, visor, torso,
legR, legL, shoulderR, armR,
saluteUpperR, saluteForeR, saluteHandR,
},
bg = nil,
},
CANCEL = {
primLine(-0.6, -0.6, 0.6, 0.6, 0.19),
primLine(0.6, -0.6, -0.6, 0.6, 0.19),
},
}
end)()

local function projectShapeList(shapes, cx, cy, size)
if not shapes then return nil end

local out = {}
local half = size * 0.5

for i = 1, #shapes do
local src = shapes[i]
local poly = {}

for j = 1, #src do
local pt = src[j]
poly[j] = {
x = cx + pt[1] * half,
y = cy + pt[2] * half,
}
end

out[i] = poly
end

return out
end

local function buildDiscPoly(cx, cy, radius, segments)
local poly = {}
local step = (math.pi * 2) / segments

for i = 0, segments - 1 do
local rad = i * step
poly[i + 1] = {
x = cx + math.cos(rad) * radius,
y = cy + math.sin(rad) * radius,
}
end

return poly
end

local function buildRingQuads(cx, cy, rInner, rOuter, startDeg, endDeg, segments)
local quads = {}
local span = (endDeg - startDeg) / segments

for i = 0, segments - 1 do
local radA = math.rad(startDeg + i * span)
local radB = math.rad(startDeg + (i + 1) * span)
local cosA, sinA = math.cos(radA), math.sin(radA)
local cosB, sinB = math.cos(radB), math.sin(radB)

quads[i + 1] = {
{x = cx + rInner * cosA, y = cy + rInner * sinA},
{x = cx + rOuter * cosA, y = cy + rOuter * sinA},
{x = cx + rOuter * cosB, y = cy + rOuter * sinB},
{x = cx + rInner * cosB, y = cy + rInner * sinB},
}
end

return quads
end

local function buildLegendLayout(cx, S, fonts, firstAction)
local entries = {
{key = "Clic gauche", label = firstAction},
{key = "Clic droit", label = "Fermer"},
{key = "Échap", label = "Fermer"},
}

local padX = S(12)
local minKeyW = S(28)
local innerGap = S(8)
local groupGap = S(22)
local totalW = 0

for i = 1, #entries do
local item = entries[i]
surface.SetFont(fonts.keycap)
local kw = math.max(minKeyW, surface.GetTextSize(item.key) + padX)
surface.SetFont(fonts.voice)
local lw = surface.GetTextSize(item.label)
item.keyW = kw
item.labelW = lw
totalW = totalW + kw + innerGap + lw

if i < #entries then
totalW = totalW + groupGap
end
end

local cursorX = math.floor(cx - totalW * 0.5)

for i = 1, #entries do
local item = entries[i]
item.keyX = cursorX
item.keyCenterX = cursorX + item.keyW * 0.5
item.labelX = cursorX + item.keyW + innerGap
cursorX = item.labelX + item.labelW + groupGap
end

return entries
end

local function selectHubTitleFont(text, fonts, maxWidth)
local candidates = {fonts.wepName, fonts.sectorName, fonts.announceTag}

for i = 1, #candidates do
local fontName = candidates[i]
surface.SetFont(fontName)

if surface.GetTextSize(text) <= maxWidth then
return fontName
end
end

return fonts.announceTag
end

local function rebuildBadgeCache(cache, sw, sh, S, fonts, reloadLabel)
local rightX = sw - S(36)
local bottomY = sh - S(32)
local badgeW = S(268)
local badgeH = S(36)
local badgeX = rightX - badgeW
local badgeY = bottomY - badgeH

cache.badgeRightX = rightX
cache.badgeW = badgeW
cache.badgeH = badgeH
cache.badgeX = badgeX
cache.badgeY = badgeY
cache.badgeRadius = S(4)
cache.badgeAccentY = badgeY + S(6)
cache.badgeAccentW = math.max(2, S(3))
cache.badgeAccentH = S(24)
cache.badgeTextX = badgeX + S(44)
cache.badgeTextY = badgeY + S(18)

surface.SetFont(fonts.keycap)
local keyTextW = surface.GetTextSize(reloadLabel)
local keyW = math.max(S(28), keyTextW + S(12))
local keyH = S(24)
local keyX = rightX - S(8) - keyW
local keyY = badgeY + math.floor((badgeH - keyH) * 0.5)

cache.badgeKeyW = keyW
cache.badgeKeyH = keyH
cache.badgeKeyX = keyX
cache.badgeKeyY = keyY
cache.badgeKeyRadius = math.max(1, S(2))

local availLabelW = (keyX - S(8)) - cache.badgeTextX
local badgeIconCX = badgeX + S(24)
local badgeIconCY = badgeY + S(18)
local badgeIconSize = S(24)

cache.badgeIcons = {}
cache.badgeLabels = {}
cache.compactWidths = {}

for i = 1, #Gestures.Order do
local poseID = Gestures.Order[i]
local meta = Gestures.List[poseID]
local norm = NORM_SHAPES[poseID]

cache.badgeIcons[poseID] = {
fg = projectShapeList(norm.fg, badgeIconCX, badgeIconCY, badgeIconSize),
bg = projectShapeList(norm.bg, badgeIconCX, badgeIconCY, badgeIconSize),
}

surface.SetFont(fonts.sectorName)
local upperW = surface.GetTextSize(meta.upper)
local shortW = surface.GetTextSize(meta.short)
cache.badgeLabels[poseID] = upperW <= availLabelW and meta.upper or meta.short
cache.compactWidths[poseID] = keyW + S(8) + shortW
end

surface.SetFont(fonts.voice)
local hintTextW = surface.GetTextSize("Postures")
cache.hintCenterY = sh - S(50)
cache.hintTotalW = keyW + S(8) + hintTextW
cache.hintKeyX = rightX - cache.hintTotalW
cache.hintKeyY = math.floor(cache.hintCenterY - keyH * 0.5)
cache.hintTextX = cache.hintKeyX + keyW + S(8)
cache.voiceMargin = S(12)
end

local function rebuildCache(cache, sw, sh, scale, S, fonts, reloadLabel)
cache.sw = sw
cache.sh = sh
cache.scale = scale
cache.reloadLabel = reloadLabel
cache.fonts = fonts

local cx = math.floor(sw * 0.5)
local cy = math.floor(sh * 0.5)
cache.cx = cx
cache.cy = cy

local rHub = S(104)
local rHubInner = math.max(1, rHub - math.max(1, S(2)))
local rDead = S(107)
local rInner = S(110)
local rOuterFill = S(230)
local rOuterIdle = math.max(rOuterFill + 1, S(232))
local rOuterHover = math.max(rOuterIdle + 2, S(236))
local rGrad1Out = math.max(rInner + 2, S(114))
local rGrad2In = math.max(rGrad1Out + 1, S(116))
local rGrad2Out = math.max(rGrad2In + 1, S(118))
local iconSize = math.max(32, S(44))

cache.deadRadiusSqr = rDead * rDead
cache.hubDisc = buildDiscPoly(cx, cy, rHub, HUB_SEGMENTS)
cache.hubBorder = buildRingQuads(cx, cy, rHubInner, rHub, 0, 360, HUB_SEGMENTS)
cache.cancelIcon = projectShapeList(NORM_SHAPES.CANCEL, cx, cy - S(62), S(28))
cache.sectors = {}

for i = 1, #SECTOR_SPECS do
local spec = SECTOR_SPECS[i]
local poseID = spec.poseID
local meta = Gestures.List[poseID]
local norm = NORM_SHAPES[poseID]
local iconCX = cx + S(spec.iconX)
local iconCY = cy + S(spec.iconY)

cache.sectors[i] = {
poseID = poseID,
label = meta.short,
labelX = cx + S(spec.labelX),
labelY = cy + S(spec.labelY),
fillQuads = buildRingQuads(cx, cy, rInner, rOuterFill, spec.startDeg, spec.endDeg, SECTOR_SEGMENTS),
idleQuads = buildRingQuads(cx, cy, rOuterFill, rOuterIdle, spec.startDeg, spec.endDeg, SECTOR_SEGMENTS),
hoverQuads = buildRingQuads(cx, cy, rOuterFill, rOuterHover, spec.startDeg, spec.endDeg, SECTOR_SEGMENTS),
grad1Quads = buildRingQuads(
cx, cy, rInner, rGrad1Out,
spec.axisDeg - GRAD_HALF_SPAN, spec.axisDeg + GRAD_HALF_SPAN, GRAD_SEGMENTS
),
grad2Quads = buildRingQuads(
cx, cy, rGrad2In, rGrad2Out,
spec.axisDeg - GRAD_HALF_SPAN, spec.axisDeg + GRAD_HALF_SPAN, GRAD_SEGMENTS
),
iconFg = projectShapeList(norm.fg, iconCX, iconCY, iconSize),
iconBg = projectShapeList(norm.bg, iconCX, iconCY, iconSize),
}
end

cache.hubMarkerY = cy - S(62)
cache.hubTitleY = cy - S(29)
cache.hubStatusY = cy + S(28)
cache.hubHintY = cy + S(55)
cache.hubPipW = S(24)
cache.hubPipH = math.max(2, S(3))
cache.hubHintText = "Relâcher " .. reloadLabel

local maxTitleW = S(182)
cache.hubTitleFonts = {}

for i = 1, #HUB_TITLE_LIST do
local title = HUB_TITLE_LIST[i]
cache.hubTitleFonts[title] = selectHubTitleFont(title, fonts, maxTitleW)
end

surface.SetFont(fonts.opMeta)
cache.hubStatusFont = surface.GetTextSize("ACTIF · ANNULER") <= S(176) and fonts.opMeta or fonts.keycap

cache.legendY = cy + S(258)
cache.legendH = S(28)
cache.legendKeyH = S(24)
cache.legendRadius = math.max(1, S(2))
cache.showLegend = (cache.legendY + math.floor(cache.legendH * 0.5)) < (sh - S(124))
cache.legends = {}

for i = 1, #LEGEND_PRIMARY_LABELS do
local actionLabel = LEGEND_PRIMARY_LABELS[i]
cache.legends[actionLabel] = buildLegendLayout(cx, S, fonts, actionLabel)
end

rebuildBadgeCache(cache, sw, sh, S, fonts, reloadLabel)
end

local function drawPolyBatch(polys, r, g, b, a)
if not polys or a <= 0 then return end

surface.SetDrawColor(r, g, b, a)

for i = 1, #polys do
surface.DrawPoly(polys[i])
end
end

local function drawKeycap(x, y, w, h, radius, label, font, theme, alphaMul)
local bg = setScratch(SCRATCH.keyBg, theme.canvas, 230 * alphaMul)
local border = setScratch(SCRATCH.keyBorder, theme.border, 150 * alphaMul)
local txt = setScratch(SCRATCH.text, theme.text, 255 * alphaMul)

R.Rect(x, y, w, h, radius, bg)
R.Outline(x, y, w, h, radius, border, 1)
draw.SimpleText(
label, font, x + w * 0.5, y + h * 0.5,
txt, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
)
end

local function resolveHubCopy(selected, activePose)
if selected == 0 then
if activePose ~= Gestures.NONE then
return "REPOS LIBRE", "ANNULER", "Annuler", true
end

return "POSTURES", "FERMER", "Fermer", false
end

local chosen = Gestures.Order[selected]
local meta = Gestures.List[chosen]

if chosen == activePose then
return meta.upper, "ACTIF · ANNULER", "Annuler", true
end

return meta.upper, "APPLIQUER", "Valider", false
end

local function drawLegend(cache, legendKey, theme, alphaMul)
if not cache.showLegend then return end

local entries = cache.legends[legendKey]

if not entries then return end

local fonts = cache.fonts
local centerY = cache.legendY
local keyH = cache.legendKeyH
local keyY = math.floor(centerY - keyH * 0.5)
local keyRad = cache.legendRadius
local bgCol = setScratch(SCRATCH.keyBg, theme.canvas, 230 * alphaMul)
local borderCol = setScratch(SCRATCH.keyBorder, theme.border, 150 * alphaMul)
local keyTextCol = setScratch(SCRATCH.text, theme.text, 255 * alphaMul)
local labelCol = setScratch(SCRATCH.accent, theme.muted, 255 * alphaMul)

for i = 1, #entries do
local item = entries[i]
R.Rect(item.keyX, keyY, item.keyW, keyH, keyRad, bgCol)
R.Outline(item.keyX, keyY, item.keyW, keyH, keyRad, borderCol, 1)
draw.SimpleText(
item.key, fonts.keycap, item.keyCenterX, centerY,
keyTextCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
)
draw.SimpleText(
item.label, fonts.voice, item.labelX, centerY,
labelCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
)
end
end

local function drawWheel(cache, wheel, activePose, theme)
local alphaMul = wheel.openAlpha

if alphaMul <= 0.001 then return end

local fonts = cache.fonts
local surfaceCol = theme.surface
local elevatedCol = theme.elevated
local borderCol = theme.border
local accentCol = theme.accent
local textCol = theme.text
local mutedCol = theme.muted
local canvasCol = theme.canvas

draw.NoTexture()

for i = 1, #cache.sectors do
local sec = cache.sectors[i]
local isHovered = wheel.selected == i
local isActive = sec.poseID == activePose
local hoverFrac = wheel.hover[i].value
local fillCol = isHovered and elevatedCol or surfaceCol
local fillBaseAlpha = isHovered and 255 or (isActive and 245 or 232)

drawPolyBatch(sec.fillQuads, fillCol.r, fillCol.g, fillCol.b, math.floor(fillBaseAlpha * alphaMul))

if hoverFrac < 0.999 then
local idleAlpha = math.floor(140 * (1 - hoverFrac) * alphaMul)
drawPolyBatch(sec.idleQuads, borderCol.r, borderCol.g, borderCol.b, idleAlpha)
end

if hoverFrac > 0.001 then
local hoverAlpha = math.floor(255 * hoverFrac * alphaMul)
drawPolyBatch(sec.hoverQuads, accentCol.r, accentCol.g, accentCol.b, hoverAlpha)
end

if isActive then
drawPolyBatch(sec.grad1Quads, accentCol.r, accentCol.g, accentCol.b, math.floor(255 * alphaMul))
drawPolyBatch(sec.grad2Quads, accentCol.r, accentCol.g, accentCol.b, math.floor(180 * alphaMul))
end

local iconCol = (isHovered or isActive) and accentCol or textCol
drawPolyBatch(sec.iconFg, iconCol.r, iconCol.g, iconCol.b, math.floor(255 * alphaMul))

if sec.iconBg then
drawPolyBatch(sec.iconBg, fillCol.r, fillCol.g, fillCol.b, math.floor(255 * alphaMul))
end
end

local hubTitle, hubStatus, legendKey, isCancel = resolveHubCopy(wheel.selected, activePose)
local hubFillAlpha = isCancel and 250 or 245
local hubEdgeCol = isCancel and accentCol or borderCol
local hubEdgeAlpha = isCancel and 220 or 180

surface.SetDrawColor(canvasCol.r, canvasCol.g, canvasCol.b, math.floor(hubFillAlpha * alphaMul))
surface.DrawPoly(cache.hubDisc)
drawPolyBatch(cache.hubBorder, hubEdgeCol.r, hubEdgeCol.g, hubEdgeCol.b, math.floor(hubEdgeAlpha * alphaMul))

local hubContentAlpha = alphaMul * wheel.hubAlpha

if isCancel then
drawPolyBatch(cache.cancelIcon, accentCol.r, accentCol.g, accentCol.b, math.floor(255 * hubContentAlpha))
elseif activePose ~= Gestures.NONE then
surface.SetDrawColor(accentCol.r, accentCol.g, accentCol.b, math.floor(220 * hubContentAlpha))
surface.DrawRect(
math.floor(cache.cx - cache.hubPipW * 0.5),
math.floor(cache.hubMarkerY - cache.hubPipH * 0.5),
cache.hubPipW,
cache.hubPipH
)
end

for i = 1, #cache.sectors do
local sec = cache.sectors[i]
local isHovered = wheel.selected == i
local isActive = sec.poseID == activePose
local lblSrc = (isHovered or isActive) and textCol or mutedCol
local lblCol = setScratch(SCRATCH.text, lblSrc, 255 * alphaMul)

draw.SimpleText(
sec.label, fonts.announceTag, sec.labelX, sec.labelY,
lblCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
)
end

local titleFont = cache.hubTitleFonts[hubTitle] or fonts.wepName
local titleCol = setScratch(SCRATCH.text, textCol, 255 * hubContentAlpha)
local statusSrc = (isCancel or wheel.selected > 0) and accentCol or mutedCol
local statusCol = setScratch(SCRATCH.accent, statusSrc, 255 * hubContentAlpha)
local hintCol = setScratch(SCRATCH.border, mutedCol, 220 * alphaMul)

draw.SimpleText(
hubTitle, titleFont, cache.cx, cache.hubTitleY,
titleCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
)
draw.SimpleText(
hubStatus, cache.hubStatusFont, cache.cx, cache.hubStatusY,
statusCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
)
draw.SimpleText(
cache.hubHintText, fonts.voice, cache.cx, cache.hubHintY,
hintCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
)

drawLegend(cache, legendKey, theme, alphaMul)
end

Gestures._uiGeom = {
shapes = NORM_SHAPES,
RebuildCache = rebuildCache,
DrawPolyBatch = drawPolyBatch,
DrawKeycap = drawKeycap,
DrawWheel = drawWheel,
SetScratch = setScratch,
scratch = SCRATCH,
}

