-- oink.industries
-- lua source: @militaryrp/gamemode/modules/hud/cl_hud_compass.lua

local UI = Paradox.UI
local R = UI.Renderer
local HUD = ParadoxMRP.HUD
local K = HUD.Colors
local CL = HUD._cl
local hudFonts = CL.hudFonts
local announcements = CL.announcements or {}
local drawShadowText = CL.drawShadowText
local drawIconGlyphShadow = CL.drawIconGlyphShadow
local toUpperFR = CL.toUpperFR
local trimNotifTitle = CL.trimNotifTitle

local UNITS_PER_METER = 52.5
local COMPASS_WIDTH = 480
local COMPASS_TOP_Y = 12
local COMPASS_PILL_W = 46
local COMPASS_PILL_H = 22
local COMPASS_NEEDLE_H = 14
local COMPASS_FOV_DEG = 112
local COMPASS_TICK_STEP = 3
local COMPASS_SCAN_HALF = 60
local COMPASS_GRAD_MID_Y = 52
local COMPASS_GRAD_HEIGHT = 116
local COMPASS_GRAD_ALPHA_TOP = 190
local COMPASS_GRAD_ALPHA_MID = 96
local MAX_COMPASS_BEARING = 50
local MAX_VISIBLE_CHIPS = 16
local MAX_DISPLAY_CHIPS = 5
local PRIMARY_AIM_DEG = 24
local PRIMARY_CLOSE_METERS = 120
local PRIMARY_CLOSE_DEG = 32
local PRIMARY_BOX_SIZE = 30
local PRIMARY_BANNER_Y = 82
local SECONDARY_BOX_SIZE = 18
local PRIMARY_TITLE_MAX_W = 128
local PRIMARY_BACKDROP_PAD_Y = 4
local PRIMARY_BACKDROP_FADE_X = 20
local PRIMARY_BACKDROP_ALPHA = 175
local COMPASS_ANNOUNCE_Y = 122
local ANNOUNCE_MIN_W = 550
local ANNOUNCE_HEIGHT = 44
local ANNOUNCE_PAD_X = 96
local ANNOUNCE_GAP_Y = 8
local ANNOUNCE_ICON_SZ = 20
local ANNOUNCE_ITEM_GAP = 10
local ANNOUNCE_CORE_ALPHA = 201

local SCALE_BARLOW = 1.349
local SCALE_MONO = 1.565

local COMPASS_FONT_FILES = {
["Barlow Condensed SemiBold"] = "BarlowCondensed-SemiBold.ttf",
["JetBrains Mono Medium"] = "JetBrainsMono-Medium.ttf",
}

local COMPASS_FONT_DEFS = {
bearing = {"Barlow Condensed SemiBold", 16, 600, SCALE_BARLOW},
cardinal = {"Barlow Condensed SemiBold", 15, 600, SCALE_BARLOW},
deg = {"JetBrains Mono Medium", 13, 500, SCALE_MONO},
dist = {"JetBrains Mono Medium", 12, 500, SCALE_MONO},
sector = {"Barlow Condensed SemiBold", 14, 600, SCALE_BARLOW},
sectorLg = {"Barlow Condensed SemiBold", 22, 600, SCALE_BARLOW},
sectorName = {"Barlow Condensed SemiBold", 15, 600, SCALE_BARLOW},
sectorDist = {"JetBrains Mono Medium", 13, 500, SCALE_MONO},
}

local compassFonts = {
bearing = hudFonts.bearing,
cardinal = hudFonts.cardinal,
deg = hudFonts.deg,
dist = hudFonts.dist,
sector = hudFonts.sector,
sectorLg = hudFonts.sectorLg,
sectorName = hudFonts.sectorName,
sectorDist = hudFonts.sectorDist,
}

local lastCompassFontScale = nil
local lastCompassFontH = nil

local function buildCompassFonts(force)
if not (surface and surface.CreateFont) then return end

local curScale = UI.Options and UI.Options.scale or 1
local curH = ScrH and ScrH() or 1080

if not force and lastCompassFontScale == curScale and lastCompassFontH == curH then return end

lastCompassFontScale = curScale
lastCompassFontH = curH
local S = UI.Scale
local isWin = not (system and system.IsWindows) or system.IsWindows()

for key, spec in pairs(COMPASS_FONT_DEFS) do
local name = "ParadoxMRP.HUD.Compass." .. key
local family = isWin and spec[1] or (COMPASS_FONT_FILES[spec[1]] or spec[1])
compassFonts[key] = name
surface.CreateFont(name, {
font = family,
size = math.max(10, S(spec[2] * spec[4])),
weight = spec[3],
extended = true,
antialias = true,
})
end
end

buildCompassFonts(true)

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:RebuildCompassFonts", function()
buildCompassFonts(false)
end)

hook.Add("OnScreenSizeChanged", "ParadoxMRP:RebuildCompassFontsResize", function()
buildCompassFonts(false)
end)


local function classifyWeaponIcon(wep)
if not IsValid(wep) then return "equip" end

local cls = string.lower(wep:GetClass() or "")
local cat = string.lower(tostring(wep.Category or ""))
local hold = string.lower(tostring(wep.GetHoldType and wep:GetHoldType() or wep.HoldType or ""))

if cls:find("rpg", 1, true) or cls:find("at4", 1, true) or cls:find("javelin", 1, true)
or cls:find("stinger", 1, true) or cls:find("launcher", 1, true)
or cls:find("panzerfaust", 1, true) or hold == "rpg" then
return "launcher"
end

if cls:find("grenade", 1, true) or cls:find("frag", 1, true) or cls:find("smoke", 1, true)
or cls:find("flash", 1, true) or hold == "grenade" then
return "grenade"
end

if cls:find("knife", 1, true) or cls:find("bayonet", 1, true) or cls:find("crowbar", 1, true)
or cls:find("baton", 1, true) or hold == "melee" or hold == "melee2" or hold == "knife" then
return "melee"
end

if cls:find("revolver", 1, true) or cls:find("357", 1, true) or cls:find("python", 1, true)
or cls:find("magnum", 1, true) or cls:find("mr96", 1, true) or hold == "revolver" then
return "revolver"
end

if cls:find("famas", 1, true) then
return "famas"
end

if cls:find("scar", 1, true) or cls:find("hk417", 1, true) or cls:find("g28", 1, true)
or cls:find("dmr", 1, true) or cls:find("sr25", 1, true) or cls:find("mk14", 1, true)
or cls:find("m110", 1, true) then
return "dmr"
end

if cls:find("sniper", 1, true) or cls:find("awp", 1, true) or cls:find("svd", 1, true)
or cls:find("sv98", 1, true) or cls:find("barrett", 1, true) or cls:find("frf2", 1, true)
or cls:find("hecate", 1, true) or cls:find("cheytac", 1, true) or cls:find("orsis", 1, true)
or cls:find("mosin", 1, true) or cat:find("sniper", 1, true) then
return "sniper"
end

if cls:find("shotgun", 1, true) or cls:find("spas", 1, true) or cls:find("m870", 1, true)
or cls:find("benelli", 1, true) or cls:find("saiga", 1, true) or hold == "shotgun" or wep.Shotgun then
return "shotgun"
end

if cls:find("pistol", 1, true) or cls:find("glock", 1, true) or cls:find("m9", 1, true)
or cls:find("usp", 1, true) or cls:find("makarov", 1, true) or cls:find("deagle", 1, true)
or cls:find("pamas", 1, true) or cls:find("p320", 1, true) or cls:find("pernach", 1, true)
or hold == "pistol" then
return "pistol"
end

if cls:find("carbine", 1, true) or cls:find("m4a1", 1, true) or cls:find("aks74u", 1, true)
or cls:find("g36c", 1, true) or cls:find("asval", 1, true) or cls:find("val", 1, true)
or cls:find("vss", 1, true) then
return "carbine"
end

if cls:find("ak12", 1, true) or cls:find("ak74", 1, true) or cls:find("akm", 1, true)
or cls:find("rpk", 1, true) or cls:find("ak", 1, true) then
return "ak"
end

if cls:find("lmg", 1, true) or cls:find("m249", 1, true) or cls:find("minimi", 1, true)
or cls:find("maximi", 1, true) or cls:find("pkm", 1, true) or cls:find("mg4", 1, true)
or cls:find("mg36", 1, true) or cls:find("negev", 1, true) or cls:find("ultimax", 1, true)
or cat:find("machine gun", 1, true) or cat:find("lmg", 1, true) then
return "lmg"
end

if cls:find("smg", 1, true) or cls:find("mp5", 1, true) or cls:find("mp7", 1, true)
or cls:find("ump", 1, true) or cls:find("p90", 1, true) or cls:find("bizon", 1, true)
or cls:find("vector", 1, true) or hold == "smg" then
return "smg"
end

if wep.Scoped then
return "sniper"
end

if hold == "ar2" or hold == "rifle" or cls:find("hk416", 1, true) or cls:find("m16", 1, true)
or cls:find("g36", 1, true) or cls:find("aug", 1, true) or cls:find("cz805", 1, true)
or cls:find("ddm4", 1, true) or cls:find("qbz97", 1, true) or cls:find("sks", 1, true)
or cls:find("mk12", 1, true) then
return "ar"
end

return "equip"
end

local function resolveFireMode(wep)
if not IsValid(wep) then return "semi", "SEMI" end
if wep.IsSafety and wep:IsSafety() then return "safe", "SÉCU" end

if wep.GetFireModeName then
local raw = string.lower(tostring(wep:GetFireModeName() or ""))
if raw:find("safe", 1, true) or raw:find("sécu", 1, true) then return "safe", "SÉCU" end
if raw:find("burst", 1, true) or raw:find("rafale", 1, true) then return "burst", "RAFALE" end
if raw:find("full", 1, true) or raw:find("auto", 1, true) then return "auto", "AUTO" end

if raw:find("bolt", 1, true) or raw:find("pump", 1, true) or raw:find("single", 1, true)
or raw:find("manuel", 1, true) then
return "manual", "MANUEL"
end

if raw:find("semi", 1, true) then return "semi", "SEMI" end
end

if wep.BoltAction or wep.Shotgun then return "manual", "MANUEL" end
if istable(wep.Primary) and wep.Primary.Automatic then return "auto", "AUTO" end

return "semi", "SEMI"
end

local function classifyVehicleProbe(ent)
local cls = string.lower(IsValid(ent) and (ent:GetClass() or "") or "")
local name = string.lower(IsValid(ent) and tostring(ent.PrintName or "") or "")
local probe = cls .. " " .. name

if probe:find("heli", 1, true) or probe:find("chopper", 1, true) or probe:find("mi24", 1, true)
or probe:find("mi8", 1, true) or probe:find("tiger", 1, true) or probe:find("nh90", 1, true)
or probe:find("uh60", 1, true) or probe:find("apache", 1, true) then
return "heli", "Hélicoptère"
end

if probe:find("plane", 1, true) or probe:find("jet", 1, true) or probe:find("rafale", 1, true)
or probe:find("su25", 1, true) or probe:find("mig", 1, true) or probe:find("a10", 1, true) then
return "plane", "Avion"
end

if probe:find("tank", 1, true) or probe:find("leclerc", 1, true) or probe:find("t90", 1, true)
or probe:find("t72", 1, true) or probe:find("bmp", 1, true) or probe:find("btr", 1, true)
or probe:find("vbci", 1, true) or probe:find("abrams", 1, true) or probe:find("armored", 1, true) then
return "tank", "Blindé"
end

return "car", "Transport léger"
end


local vehClassCache = {ent = nil, printName = nil, cat = "car", label = "Transport léger"}

local function classifyVehicle(ent)
local c = vehClassCache

if IsValid(ent) and c.ent == ent and c.printName == ent.PrintName then
return c.cat, c.label
end

c.ent = ent
c.printName = IsValid(ent) and ent.PrintName or nil
c.cat, c.label = classifyVehicleProbe(ent)

return c.cat, c.label
end

local function getVehicleDurabilityState(frac)
if frac > 0.75 then return K.vehGood, "Très bon état" end
if frac > 0.50 then return K.vehWarn, "Perte de durabilité" end
if frac > 0.30 then return K.vehBad, "Mauvais état" end

return K.vehCrit, "État critique"
end

local function sectorLetter(ctf, zone, index)
if ctf and ctf.GetZoneLetter then
return ctf.GetZoneLetter(zone, index)
end

if isstring(zone.short) and zone.short ~= "" then
return string.upper(string.sub(zone.short, 1, 2))
end

return string.char(64 + ((math.max(1, index) - 1) % 26) + 1)
end

local function sectorColor(zone)
if zone.contested then return K.contested end

local fac = isstring(zone.ownerFaction) and string.lower(zone.ownerFaction) or ""
if fac == "france" then return K.frSector end
if fac == "russie" then return K.ruSector end

if zone._cl and zone._cl.color then return zone._cl.color end

return K.neutral
end


local compassCardinals = {
[0] = "N", [45] = "NE", [90] = "E", [135] = "SE",
[180] = "S", [225] = "SO", [270] = "O", [315] = "NO",
}

local degLabels = {}
for deg = 0, 345, 15 do
degLabels[deg] = compassCardinals[deg] or string.format("%03d", deg)
end

local headingLabels = {}
for deg = 0, 359 do
local nearest = math.floor((deg + 22.5) / 45) * 45 % 360
local delta = math.abs(((deg - nearest + 540) % 360) - 180)
headingLabels[deg] = delta <= 3 and compassCardinals[nearest] or string.format("%03d", deg)
end

local colFadeTmp = Color(242, 246, 249, 255)
local colCompassGradTop = Color(16, 20, 25, COMPASS_GRAD_ALPHA_TOP)
local colCompassGradMid = Color(16, 20, 25, COMPASS_GRAD_ALPHA_MID)
local colCompassGradBot = Color(16, 20, 25, 0)
local colChipBgCore = Color(16, 20, 25, PRIMARY_BACKDROP_ALPHA)
local colChipBgEdge = Color(16, 20, 25, 0)
local colAnnEdge = Color(16, 20, 25, 0)
local colAnnCore = Color(16, 20, 25, ANNOUNCE_CORE_ALPHA)
local colAnnText = Color(242, 246, 249, 255)
local colAnnBadge = Color(242, 246, 249, 255)
local chipSlots = {}

for i = 1, MAX_VISIBLE_CHIPS do
chipSlots[i] = {
x = 0,
left = 0,
w = 0,
absDiff = 0,
meters = 0,
isPrimary = false,
col = K.neutral,
letter = "A",
title = "",
titleW = 0,
distText = "0 m",
distW = 0,
primaryDistW = 0,
}
end

local function refreshZoneChipCache(zone, meters, scale, S)
if zone._hudMeters ~= meters or zone._hudDistScale ~= scale then
zone._hudMeters = meters
zone._hudDistScale = scale
zone._hudDistText = meters .. " m"
surface.SetFont(compassFonts.dist)
zone._hudDistW = surface.GetTextSize(zone._hudDistText)
surface.SetFont(compassFonts.sectorDist)
zone._hudPrimaryDistW = surface.GetTextSize(zone._hudDistText)
end

local rawUpper = zone._upperName
or (isstring(zone.name) and zone.name ~= "" and toUpperFR(zone.name))
or ""

if zone._hudTitleSrc ~= rawUpper or zone._hudTitleScale ~= scale then
zone._hudTitleSrc = rawUpper
zone._hudTitleScale = scale

if rawUpper ~= "" then
local title = trimNotifTitle and trimNotifTitle(rawUpper, compassFonts.sectorName, S(PRIMARY_TITLE_MAX_W))
or rawUpper
zone._hudTitle = title
surface.SetFont(compassFonts.sectorName)
zone._hudTitleW = surface.GetTextSize(title)
else
zone._hudTitle = ""
zone._hudTitleW = 0
end
end
end

local function sortChipSlotsBy(count, key)
for i = 2, count do
local cur = chipSlots[i]
local curVal = cur[key]
local j = i - 1

while j >= 1 and chipSlots[j][key] > curVal do
chipSlots[j + 1] = chipSlots[j]
j = j - 1
end

chipSlots[j + 1] = cur
end
end

local function layoutCompassChips(count, cx, cw, S)
local minLeft = cx
local maxRight = cx + cw
local chipGap = S(12)
local primaryGap = S(20)

for i = 1, count do
local slot = chipSlots[i]
slot.left = math.Clamp(slot.left, minLeft, math.max(minLeft, maxRight - slot.w))
end

for i = 2, count do
local prev = chipSlots[i - 1]
local cur = chipSlots[i]
local reqGap = (prev.isPrimary or cur.isPrimary) and primaryGap or chipGap
local minCurLeft = prev.left + prev.w + reqGap

if cur.left < minCurLeft then
cur.left = minCurLeft
end
end

local last = chipSlots[count]

if last.left + last.w > maxRight then
last.left = math.max(minLeft, maxRight - last.w)

for i = count - 1, 1, -1 do
local cur = chipSlots[i]
local nxt = chipSlots[i + 1]
local reqGap = (cur.isPrimary or nxt.isPrimary) and primaryGap or chipGap
local maxCurLeft = nxt.left - reqGap - cur.w

if cur.left > maxCurLeft then
cur.left = math.max(minLeft, maxCurLeft)
end
end
end
end

local function drawPrimaryChipBackdrop(slot, chipY, primaryBoxSz, gradRgb, S)
local padY = S(PRIMARY_BACKDROP_PAD_Y)
local padX = S(6)
local fadeW = S(PRIMARY_BACKDROP_FADE_X)
local bgY = chipY - padY
local bgH = primaryBoxSz + padY * 2
local coreLeft = slot.left - padX
local coreW = slot.w + padX * 2

colChipBgCore.r, colChipBgCore.g, colChipBgCore.b = gradRgb.r, gradRgb.g, gradRgb.b
colChipBgEdge.r, colChipBgEdge.g, colChipBgEdge.b = gradRgb.r, gradRgb.g, gradRgb.b

R.Gradient(coreLeft - fadeW, bgY, fadeW, bgH, 0, colChipBgEdge, colChipBgCore, false)
R.Rect(coreLeft, bgY, coreW, bgH, 0, colChipBgCore)
R.Gradient(coreLeft + coreW, bgY, fadeW, bgH, 0, colChipBgCore, colChipBgEdge, false)
end

local function drawCompassChips(ctf, ply, theme, gradRgb, yaw, centerX, cx, cw, chipY, pxPerDeg, S)
if not ctf or not ctf.GetOrderedZones then return end

local zones = ctf.GetOrderedZones()
local pPos = ply:GetPos()
local scale = UI.Options and UI.Options.scale or 1
local chipCount = 0

for i = 1, #zones do
local zone = zones[i]

if zone.pos and chipCount < MAX_VISIBLE_CHIPS then
local dx, dy = zone.pos.x - pPos.x, zone.pos.y - pPos.y
local bearing = (90 - math.deg(math.atan2(dy, dx))) % 360
local diff = ((bearing - yaw + 540) % 360) - 180
local absDiff = math.abs(diff)

if absDiff <= MAX_COMPASS_BEARING then
chipCount = chipCount + 1
local slot = chipSlots[chipCount]
local meters = math.floor(math.sqrt(dx * dx + dy * dy) / UNITS_PER_METER + 0.5)

refreshZoneChipCache(zone, meters, scale, S)

slot.x = math.floor(centerX + diff * pxPerDeg)
slot.absDiff = absDiff
slot.meters = meters
slot.isPrimary = false
slot.col = sectorColor(zone)
slot.letter = sectorLetter(ctf, zone, i)
slot.title = zone._hudTitle
slot.titleW = zone._hudTitleW
slot.distText = zone._hudDistText
slot.distW = zone._hudDistW
slot.primaryDistW = zone._hudPrimaryDistW
end
end
end

if chipCount == 0 then return end

if chipCount > MAX_DISPLAY_CHIPS then
sortChipSlotsBy(chipCount, "absDiff")
chipCount = MAX_DISPLAY_CHIPS
end

local primaryIdx = 0
local bestScore = 99999

for i = 1, chipCount do
local slot = chipSlots[i]
local eligible = slot.absDiff <= PRIMARY_AIM_DEG
or (slot.meters <= PRIMARY_CLOSE_METERS and slot.absDiff <= PRIMARY_CLOSE_DEG)

if eligible then
local score = slot.absDiff + math.min(slot.meters, 400) * 0.025

if score < bestScore then
bestScore = score
primaryIdx = i
end
end
end

local primaryBoxSz = S(PRIMARY_BOX_SIZE)
local secBoxSz = S(SECONDARY_BOX_SIZE)
local primaryGapX = S(8)
local secGapX = S(5)

for i = 1, chipCount do
local slot = chipSlots[i]
slot.isPrimary = i == primaryIdx

if slot.isPrimary then
slot.w = primaryBoxSz + primaryGapX + math.max(slot.titleW, slot.primaryDistW)
else
slot.w = secBoxSz + secGapX + slot.distW
end

slot.left = math.floor(slot.x - slot.w * 0.5)
end

sortChipSlotsBy(chipCount, "x")
layoutCompassChips(chipCount, cx, cw, S)

local hasPrimary = primaryIdx > 0
local inkCol = theme and theme.darkInk or K.darkInk
local primaryY = S(PRIMARY_BANNER_Y)

if hasPrimary then
for i = 1, chipCount do
if chipSlots[i].isPrimary then
drawPrimaryChipBackdrop(chipSlots[i], primaryY, primaryBoxSz, gradRgb, S)

break
end
end
end

local primaryHalf = primaryBoxSz * 0.5
local secHalf = secBoxSz * 0.5
local secY = chipY
local distFont = compassFonts.dist

for i = 1, chipCount do
local slot = chipSlots[i]
local bx = slot.left

if slot.isPrimary then
R.Rect(bx + 1, primaryY + 1, primaryBoxSz, primaryBoxSz, 0, K.shadowSoft)
R.Rect(bx, primaryY, primaryBoxSz, primaryBoxSz, 0, slot.col)
draw.SimpleText(slot.letter, compassFonts.sectorLg,
bx + primaryHalf, primaryY + primaryHalf, inkCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local tx = bx + primaryBoxSz + primaryGapX

if slot.title ~= "" then
drawShadowText(slot.title, compassFonts.sectorName, tx, primaryY + S(8),
K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
drawShadowText(slot.distText, compassFonts.sectorDist, tx, primaryY + S(23),
slot.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
else
drawShadowText(slot.distText, compassFonts.sectorDist, tx, primaryY + primaryHalf,
slot.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
else
R.Rect(bx + 1, secY + 1, secBoxSz, secBoxSz, 0, K.shadowSoft)
R.Rect(bx, secY, secBoxSz, secBoxSz, 0, slot.col)
draw.SimpleText(slot.letter, compassFonts.sector,
bx + secHalf, secY + secHalf, inkCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
drawShadowText(slot.distText, distFont,
bx + secBoxSz + secGapX, secY + secHalf, K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end
end

local function refreshAnnouncementCache(item, bodyFont, tagFont, scale)
if item._hudScale == scale then return end

item._hudScale = scale
surface.SetFont(bodyFont)
item._hudTextW = surface.GetTextSize(item.text)

if item.badge then
surface.SetFont(tagFont)
item._hudBadgeW = surface.GetTextSize(item.badge)
else
item._hudBadgeW = 0
end
end

local function drawAnnouncements(centerX, startY, theme, S)
local now = CurTime()
local ay = startY
local scale = UI.Options and UI.Options.scale or 1
local bodyFont = hudFonts.announceBody or hudFonts.announce
local tagFont = hudFonts.announceTag or bodyFont
local iconSz = S(ANNOUNCE_ICON_SZ)
local itemGap = S(ANNOUNCE_ITEM_GAP)
local bannerH = S(ANNOUNCE_HEIGHT)
local minBannerW = S(ANNOUNCE_MIN_W)
local padX = S(ANNOUNCE_PAD_X)
local gapY = S(ANNOUNCE_GAP_Y)
local canvasCol = (theme and theme.canvas) or K.compassGradTop

for i = #announcements, 1, -1 do
local item = announcements[i]

if item.expiresAt <= now then
table.remove(announcements, i)
else
refreshAnnouncementCache(item, bodyFont, tagFont, scale)

local fade = math.Clamp((item.expiresAt - now) / 0.5, 0, 1)
local totalW = iconSz + itemGap + item._hudTextW

if item.badge then
totalW = totalW + itemGap + item._hudBadgeW
end

local bannerW = math.max(minBannerW, totalW + padX)
local halfW = math.floor(bannerW * 0.5)
local leftX = math.floor(centerX - halfW)

colAnnEdge.r, colAnnEdge.g, colAnnEdge.b, colAnnEdge.a = canvasCol.r, canvasCol.g, canvasCol.b, 0
colAnnCore.r, colAnnCore.g, colAnnCore.b = canvasCol.r, canvasCol.g, canvasCol.b
colAnnCore.a = math.floor(ANNOUNCE_CORE_ALPHA * fade + 0.5)

R.Gradient(leftX, ay, halfW, bannerH, 0, colAnnEdge, colAnnCore, false)
R.Gradient(leftX + halfW, ay, bannerW - halfW, bannerH, 0, colAnnCore, colAnnEdge, false)

local sx = math.floor(centerX - totalW * 0.5)
local cy = ay + bannerH * 0.5
colAnnText.r, colAnnText.g, colAnnText.b = K.text.r, K.text.g, K.text.b
colAnnText.a = math.floor(255 * fade + 0.5)

drawIconGlyphShadow("flag", sx, math.floor(cy - iconSz * 0.5), iconSz, colAnnText)
drawShadowText(item.text, bodyFont, sx + iconSz + itemGap, cy,
colAnnText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if item.badge then
local src = item.color or K.text
colAnnBadge.r, colAnnBadge.g, colAnnBadge.b = src.r, src.g, src.b
colAnnBadge.a = math.floor((src.a or 255) * fade + 0.5)
drawShadowText(item.badge, tagFont, sx + iconSz + itemGap + item._hudTextW + itemGap, cy,
colAnnBadge, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

ay = ay + bannerH + gapY
end
end
end

local function drawCompass(ply, theme, sw, S)
local cw = S(COMPASS_WIDTH)
local cx = math.floor((sw - cw) * 0.5)
local cy = S(COMPASS_TOP_Y)
local centerX = cx + cw * 0.5
local halfW = cw * 0.5

local yaw = (90 - ply:EyeAngles().y) % 360
local pxPerDeg = cw / COMPASS_FOV_DEG
local pillW, pillH = S(COMPASS_PILL_W), S(COMPASS_PILL_H)
local pillX = math.floor(centerX - pillW * 0.5)
local pillY = cy
local labelY = pillY + pillH * 0.5
local tickTopY = pillY + pillH + S(3)
local chipY = cy + S(44)
local majorW = math.max(2, S(2))
local majorH = S(10)
local minorH = S(5)
local gradRgb = (theme and theme.canvas) or K.compassGradTop
local gradMidH = S(COMPASS_GRAD_MID_Y)
local gradTotalH = S(COMPASS_GRAD_HEIGHT)


colCompassGradTop.r, colCompassGradTop.g, colCompassGradTop.b = gradRgb.r, gradRgb.g, gradRgb.b
colCompassGradMid.r, colCompassGradMid.g, colCompassGradMid.b = gradRgb.r, gradRgb.g, gradRgb.b
colCompassGradBot.r, colCompassGradBot.g, colCompassGradBot.b = gradRgb.r, gradRgb.g, gradRgb.b
R.Gradient(0, 0, sw, gradMidH, 0, colCompassGradTop, colCompassGradMid, true)
R.Gradient(0, gradMidH, sw, gradTotalH - gradMidH, 0, colCompassGradMid, colCompassGradBot, true)

render.SetScissorRect(cx, cy - S(4), cx + cw, tickTopY + majorH + S(3), true)

local startDeg = math.floor((yaw - COMPASS_SCAN_HALF) / COMPASS_TICK_STEP) * COMPASS_TICK_STEP
local endDeg = startDeg + COMPASS_SCAN_HALF * 2 + COMPASS_TICK_STEP

for deg = startDeg, endDeg, COMPASS_TICK_STEP do
local delta = deg - yaw
local tx = centerX + delta * pxPerDeg
local normDist = math.abs(tx - centerX) / halfW

if normDist <= 1 then
local edgeAlpha = normDist > 0.68 and math.Clamp((1 - normDist) / 0.32, 0, 1) or 1
local norm = deg % 360
local isMajor = (norm % 15) == 0
local tickH = isMajor and majorH or minorH
local tickW = isMajor and majorW or 1
local tickCol = isMajor and K.tickMajor or K.tickMinor
local shadowA = isMajor and 145 or 85
local fx = math.floor(tx)

surface.SetDrawColor(K.shadow.r, K.shadow.g, K.shadow.b, math.floor(shadowA * edgeAlpha))
surface.DrawRect(fx + 1, tickTopY + 1, tickW, tickH)
surface.SetDrawColor(tickCol.r, tickCol.g, tickCol.b, math.floor(tickCol.a * edgeAlpha))
surface.DrawRect(fx, tickTopY, tickW, tickH)

if isMajor and math.abs(tx - centerX) > S(36) then
local card = compassCardinals[norm]
colFadeTmp.r, colFadeTmp.g, colFadeTmp.b = K.text.r, K.text.g, K.text.b
colFadeTmp.a = math.floor((card and 255 or 236) * edgeAlpha)
drawShadowText(degLabels[norm], card and compassFonts.cardinal or compassFonts.deg,
tx, labelY, colFadeTmp, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end
end

render.SetScissorRect(0, 0, 0, 0, false)


local bearingInt = math.floor(yaw + 0.5) % 360
local accentCol = theme and theme.accent or K.selGold
local inkCol = theme and theme.darkInk or K.darkInk
local needleX = math.floor(centerX - majorW * 0.5)
local needleH = S(COMPASS_NEEDLE_H)

R.Rect(pillX + 1, pillY + 1, pillW, pillH, 0, K.shadowSoft)
R.Rect(pillX, pillY, pillW, pillH, 0, accentCol)
draw.SimpleText(headingLabels[bearingInt], compassFonts.bearing,
centerX, labelY, inkCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
R.Rect(needleX + 1, pillY + pillH + 1, majorW, needleH, 0, K.shadowSoft)
R.Rect(needleX, pillY + pillH, majorW, needleH, 0, accentCol)


drawCompassChips(ParadoxMRP.CapturePoints, ply, theme, gradRgb, yaw, centerX, cx, cw, chipY, pxPerDeg, S)

drawAnnouncements(centerX, S(COMPASS_ANNOUNCE_Y), theme, S)
end

CL.classifyWeaponIcon = classifyWeaponIcon
CL.resolveFireMode = resolveFireMode
CL.classifyVehicle = classifyVehicle
CL.getVehicleDurabilityState = getVehicleDurabilityState
CL.drawCompass = drawCompass

