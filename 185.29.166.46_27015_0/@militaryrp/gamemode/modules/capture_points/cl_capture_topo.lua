-- oink.industries
-- lua source: @militaryrp/gamemode/modules/capture_points/cl_capture_topo.lua


local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local CTF = ParadoxMRP.CapturePoints
local Config = CTF.Config

local TOPO_RT_SIZE = 1024
local ZONE_BOUNDS_PAD = 512
local PARAGON_COOLDOWN = 0.5
local SYNC_REQUEST_COOLDOWN = 1.0

local adverts = {}
local lastParagonRunAt = 0
local lastSyncRequestAt = 0
CTF._syncReceived = CTF._syncReceived == true

local topoCache = {
mapName = "",
ready = false,
failed = false,
isStatic = false,
rt = nil,
mat = nil,
minX = -4096,
maxX = 4096,
minY = -4096,
maxY = 4096,
camZ = 2048,
}


local staticMaps = {
rp_highland_marnalrp = {
material = "paradox_mrp/maps/rp_highland_marnalrp.png",
minX = -15620,
maxX = 15780,
minY = -15500,
maxY = 15900,
},
}

local topoDynamicMat = nil
local topoBakeRequested = false
local topoBaking = false

local function zoneFootprint(zone)
local pos = zone.pos
local r = (zone.radius or 260) + ZONE_BOUNDS_PAD
local minX = pos.x - r
local maxX = pos.x + r
local minY = pos.y - r
local maxY = pos.y + r

if zone.shape == "box" and zone.minPos and zone.maxPos then
minX = math.min(minX, zone.minPos.x - ZONE_BOUNDS_PAD, zone.maxPos.x - ZONE_BOUNDS_PAD)
maxX = math.max(maxX, zone.minPos.x + ZONE_BOUNDS_PAD, zone.maxPos.x + ZONE_BOUNDS_PAD)
minY = math.min(minY, zone.minPos.y - ZONE_BOUNDS_PAD, zone.maxPos.y - ZONE_BOUNDS_PAD)
maxY = math.max(maxY, zone.minPos.y + ZONE_BOUNDS_PAD, zone.maxPos.y + ZONE_BOUNDS_PAD)
end

return minX, maxX, minY, maxY
end

local function zonesExceedTopoBounds()
if not topoCache.ready or topoCache.isStatic then return false end

for _, zone in pairs(CTF.Zones) do
if zone.pos then
local zMinX, zMaxX, zMinY, zMaxY = zoneFootprint(zone)

if zMinX < topoCache.minX - 1 or zMaxX > topoCache.maxX + 1
or zMinY < topoCache.minY - 1 or zMaxY > topoCache.maxY + 1 then
return true
end
end
end

return false
end

function CTF.InvalidateTopoCache()
topoCache.ready = false
topoCache.failed = false
topoCache.isStatic = false
topoCache.mapName = ""
topoCache.mat = nil
topoBakeRequested = false
end

CTF.MapStats = CTF.MapStats or {
lastBakeMs = 0,
bakeCount = 0,
rtSize = TOPO_RT_SIZE,
staticMap = false,
}

CTF._allies = CTF._allies or {}
CTF._orderedZones = CTF._orderedZones or {}
CTF._zonesVersion = CTF._zonesVersion or 0
CTF._mapState = CTF._mapState or {
tracking = true,
camX = 0,
camY = 0,
zoom = 1.0,
showZones = true,
showAllyNames = true,
showGrid = true,
filter = "all",
selectedZoneID = nil,
drawerMode = nil,
searchQuery = "",
adminCreating = false,
}

local colPanelBg = Color(16, 22, 29, 238)
local colPanelBorder = Color(48, 61, 72, 255)
local colBadgeBg = Color(14, 19, 25, 246)
local colRingTrack = Color(242, 246, 249, 44)
local colContestedRing = Color(222, 197, 139, 130)
local colTopoContrast = Color(12, 16, 20, 62)
local colVignetteTop = Color(12, 16, 20, 148)
local colGridLine = Color(242, 246, 249, 26)
local colZoneFill = Color(85, 173, 255, 34)
local colContestedHalo = Color(222, 197, 139, 36)
local colProgressTrack = Color(242, 246, 249, 28)
local colLetterBg = Color(85, 173, 255, 28)
local colRowBg = Color(23, 30, 37, 224)
local colRowHover = Color(32, 42, 52, 235)
local colKeyEdge = Color(99, 105, 113, 255)

local function syncMapPalette()
local win = C.window
local bdr = C.border
local surf = C.surface
local hov = C.raised
local cnv = C.canvas

if win then
colPanelBg.r, colPanelBg.g, colPanelBg.b, colPanelBg.a = win.r, win.g, win.b, 238
end

if bdr then
colPanelBorder.r, colPanelBorder.g, colPanelBorder.b, colPanelBorder.a = bdr.r, bdr.g, bdr.b, bdr.a
end

if cnv then
colBadgeBg.r, colBadgeBg.g, colBadgeBg.b, colBadgeBg.a = cnv.r, cnv.g, cnv.b, 246
end

if surf then
colRowBg.r, colRowBg.g, colRowBg.b, colRowBg.a = surf.r, surf.g, surf.b, 228
end

if hov then
colRowHover.r, colRowHover.g, colRowHover.b, colRowHover.a = hov.r, hov.g, hov.b, 236
end
end

syncMapPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:CaptureBannerPalette", syncMapPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:CaptureThemePalette", syncMapPalette)

local ACCENT_UPPER = {
["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["è"] = "È", ["é"] = "É",
["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
}

local function toUpperFR(value)
if not isstring(value) then return "" end

return (string.upper(value):gsub("[\195\197][\128-\191]", ACCENT_UPPER))
end

local function classifyZone(zone)
local sem = CTF.SemanticColors
local pct = math.floor(math.Clamp(zone.progress or 0, 0, 1) * 100 + 0.5)
local pctLabel = pct .. " %"
local ownerFac = ParadoxMRP.GetFaction(zone.ownerFaction)
local raiderFac = ParadoxMRP.GetFaction(zone.raiderFaction)

if zone.contested then
return {
kind = "contested",
badge = "Contesté",
shortStatus = "Contesté · Gelé",
mapStatus = "CONTESTÉ · GELÉ",
rowStatus = "CONTESTÉ · GELÉ",
color = sem.contested,
progress = zone.progress or 0,
pct = pct,
pctLabel = pctLabel,
}
end

if zone.recovering then
local held = zone.ownerFaction ~= ""
local badge = held and "Reprise" or "Abandon"
local arrow = held and "↑" or "↓"

return {
kind = held and "neutralizing" or "capturing",
badge = badge,
shortStatus = arrow .. " " .. pct .. " % · " .. badge,
mapStatus = toUpperFR(badge) .. " " .. arrow .. " " .. pct .. " %",
rowStatus = toUpperFR(badge) .. " " .. arrow,
color = CTF.GetFactionColor(held and zone.ownerFaction or zone.raiderFaction),
progress = zone.progress or 0,
pct = pct,
pctLabel = pctLabel,
}
end

if ownerFac and zone.raiderFaction ~= "" and zone.raiderFaction ~= zone.ownerFaction and pct < 100 then
local rName = raiderFac and raiderFac.country or zone.raiderFaction

return {
kind = "neutralizing",
badge = "Neutralisation",
shortStatus = "Neutralisation " .. rName .. " · " .. pct .. " % ↓",
mapStatus = "NEUTRALISATION ↓ " .. pct .. " %",
rowStatus = "NEUTRALISATION ↓",
color = CTF.GetFactionColor(zone.ownerFaction),
progress = zone.progress or 0,
pct = pct,
pctLabel = pctLabel,
}
end

if not ownerFac and raiderFac and pct > 0 then
return {
kind = "capturing",
badge = "En capture",
shortStatus = "Capture " .. raiderFac.country .. " · " .. pct .. " % ↑",
mapStatus = "CAPTURE ↑ " .. pct .. " %",
rowStatus = "CAPTURE ↑",
color = CTF.GetFactionColor(zone.raiderFaction),
progress = zone.progress or 0,
pct = pct,
pctLabel = pctLabel,
}
end

if ownerFac then
local upperCountry = toUpperFR(ownerFac.country or zone.ownerFaction)

return {
kind = "captured",
badge = "Capturé",
shortStatus = ownerFac.country .. " · " .. pct .. " %",
mapStatus = upperCountry .. " · " .. pct .. " %",
rowStatus = upperCountry,
color = CTF.GetFactionColor(zone.ownerFaction),
progress = zone.progress or 1,
pct = pct,
pctLabel = pctLabel,
}
end

return {
kind = "free",
badge = "Libre",
shortStatus = zone.useToStart and "Libre · [E] sur drapeau" or "Libre",
mapStatus = zone.useToStart and "LIBRE · [E]" or "LIBRE",
rowStatus = zone.useToStart and "LIBRE · [E]" or "LIBRE",
color = sem.neutral,
progress = 0,
pct = 0,
pctLabel = "0 %",
}
end

local counts = {
total = 0,
france = 0,
russie = 0,
free = 0,
contested = 0,
transition = 0,
}

local countStrings = {
france = "00",
russie = "00",
free = "00",
contested = "00",
transition = "00",
}

local function sortByZoneID(a, b)
return (a.id or "") < (b.id or "")
end

local function refreshZoneCache()
local ordered = CTF._orderedZones
local prevLen = #ordered
local idx = 0

for _, zone in pairs(CTF.Zones) do
idx = idx + 1
ordered[idx] = zone
end

for clearIdx = idx + 1, prevLen do
ordered[clearIdx] = nil
end

table.sort(ordered, sortByZoneID)

counts.total = idx
counts.france = 0
counts.russie = 0
counts.free = 0
counts.contested = 0
counts.transition = 0

for i = 1, idx do
local z = ordered[i]
local cl = classifyZone(z)
z._cl = cl
z._upperName = toUpperFR(z.name or z.id or "")
z._cartoucheW = nil

if isstring(z.short) and z.short ~= "" then
z._letter = string.upper(string.sub(z.short, 1, 2))
else
z._letter = string.char(64 + ((i - 1) % 26) + 1)
end

if cl.kind == "contested" then
counts.contested = counts.contested + 1
elseif cl.kind == "capturing" or cl.kind == "neutralizing" then
counts.transition = counts.transition + 1
elseif cl.kind == "captured" and z.ownerFaction == "france" then
counts.france = counts.france + 1
elseif cl.kind == "captured" and z.ownerFaction == "russie" then
counts.russie = counts.russie + 1
else
counts.free = counts.free + 1
end
end

countStrings.france = string.format("%02d", counts.france)
countStrings.russie = string.format("%02d", counts.russie)
countStrings.free = string.format("%02d", counts.free)
countStrings.contested = string.format("%02d", counts.contested)
countStrings.transition = string.format("%02d", counts.transition)
CTF._zonesVersion = CTF._zonesVersion + 1

if topoCache.ready and zonesExceedTopoBounds() then
CTF.InvalidateTopoCache()
topoBakeRequested = true
end
end

function CTF.GetOrderedZones()
if #CTF._orderedZones == 0 and next(CTF.Zones) ~= nil then
refreshZoneCache()
end

return CTF._orderedZones
end

function CTF.GetZoneLetter(zone, fallbackIndex)
if istable(zone) and isstring(zone._letter) and zone._letter ~= "" then
return zone._letter
end

if istable(zone) and isstring(zone.short) and zone.short ~= "" then
return string.upper(string.sub(zone.short, 1, 2))
end

local idx = math.max(1, tonumber(fallbackIndex) or 1)

return string.char(64 + ((idx - 1) % 26) + 1)
end

local function runParagonCommand(id, fields)
local now = CurTime and CurTime() or 0
if now < lastParagonRunAt then return false end

lastParagonRunAt = now + PARAGON_COOLDOWN

if not net or not net.Start then return false end

local entries = {}
if istable(fields) then
for name, value in pairs(fields) do
entries[#entries + 1] = {name = name, value = tostring(value)}
end
end

net.Start("Paragon.Run")
net.WriteString(id)
net.WriteString("")
net.WriteUInt(0, 32)
net.WriteString("")
net.WriteUInt(#entries, 4)

for i = 1, #entries do
net.WriteString(entries[i].name)
net.WriteString(entries[i].value)
end

net.SendToServer()

return true
end

local function readZone()
local zoneID = net.ReadString()
local name = net.ReadString()
local pos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
local radius = net.ReadUInt(13)
local ownerFaction = net.ReadString()
local raiderFaction = net.ReadString()
local progress = net.ReadUInt(7) / 100
local contested = net.ReadBool()
local isBox = net.ReadBool()
local minPos, maxPos

if isBox then
minPos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
maxPos = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat())
end

local useToStart = net.ReadBool()
local captureTime = net.ReadUInt(9)
local recovering = net.ReadBool()
local defaultFaction = net.ReadString()
local isOutpost = net.ReadBool()
local outpostId, flagEntIndex

if isOutpost then
outpostId = net.ReadString()
flagEntIndex = net.ReadUInt(14)
end

local frCount = net.ReadUInt(6)
local ruCount = net.ReadUInt(6)

CTF.Zones[zoneID] = {
id = zoneID,
name = name,
pos = pos,
radius = radius,
radiusSqr = radius * radius,
shape = isBox and "box" or "sphere",
minPos = minPos,
maxPos = maxPos,
ownerFaction = ownerFaction,
raiderFaction = raiderFaction,
defaultFaction = defaultFaction,
progress = progress,
contested = contested,
recovering = recovering,
useToStart = useToStart,
captureTime = captureTime > 0 and captureTime or Config.defaultCaptureTime,
isOutpost = isOutpost,
outpostId = outpostId,
flagEntIndex = flagEntIndex or 0,
frCount = frCount,
ruCount = ruCount,
}
end

function CTF.RequestSync(force)
if not net or not net.Start then return false end

local now = CurTime and CurTime() or 0
if not force and now < lastSyncRequestAt then return false end
if force and now < lastSyncRequestAt - 0.5 then return false end

lastSyncRequestAt = now + SYNC_REQUEST_COOLDOWN
net.Start("ParadoxMRP:CaptureRequestSync")
net.SendToServer()

return true
end

hook.Add("InitPostEntity", "ParadoxMRP:RequestCaptureSync", function()
CTF.RequestSync(true)
timer.Simple(2, function()
if not CTF._syncReceived or next(CTF.Zones) == nil then
CTF.RequestSync(true)
end
end)
end)

net.Receive("ParadoxMRP:CaptureSyncAll", function()
CTF.Zones = {}
CTF._syncReceived = true

local count = net.ReadUInt(6)

for _ = 1, count do
readZone()
end

refreshZoneCache()
hook.Run("ParadoxMRP:CaptureZonesChanged")
end)

net.Receive("ParadoxMRP:CaptureUpdate", function()
readZone()
refreshZoneCache()
hook.Run("ParadoxMRP:CaptureZonesChanged")
end)

net.Receive("ParadoxMRP:TacticalAllies", function()
local list = {}
local count = net.ReadUInt(7)

for i = 1, count do
list[i] = {
ent = net.ReadEntity(),
charID = net.ReadUInt(32),
x = net.ReadFloat(),
y = net.ReadFloat(),
yaw = net.ReadFloat(),
}
end

CTF._allies = list
end)

net.Receive("ParadoxMRP:CaptureAdvert", function()
local zoneName = net.ReadString()
local oldFaction = net.ReadString()
local newFaction = net.ReadString()
local fac = ParadoxMRP.GetFaction(newFaction)
local text, badge, col

if fac then
text = zoneName .. " · Capturé"
badge = toUpperFR(fac.country or newFaction)
col = CTF.GetFactionColor(newFaction)
else
text = zoneName .. " · Neutralisé"
col = CTF.GetFactionColor(oldFaction)
end

if ParadoxMRP.HUD and ParadoxMRP.HUD.PushAnnouncement then
ParadoxMRP.HUD.PushAnnouncement(text, col, 7, badge)
else
adverts[#adverts + 1] = {
text = text,
badge = badge,
color = col,
expiresAt = CurTime() + 7,
}
end

if surface and surface.PlaySound then
surface.PlaySound("buttons/blip1.wav")
end
end)


local colCapWhite = Color(242, 246, 249, 255)
local colCapMutedFR = Color(175, 191, 204, 255)
local colCapMutedRU = Color(185, 196, 177, 255)
local colCapFree = Color(166, 177, 188, 255)
local colCapContested = Color(222, 197, 139, 255)
local colCapFallbackCanvas = Color(16, 20, 25, 255)
local colCapScrimEdge = Color(16, 20, 25, 14)
local colCapScrimCenter = Color(16, 20, 25, 238)
local colCapTrackFR = Color(82, 99, 113, 215)
local colCapTrackRU = Color(89, 104, 85, 215)
local colCapTrackContestedFR = Color(48, 61, 72, 255)
local colCapTrackContestedRU = Color(51, 62, 48, 255)
local colCapTick = Color(16, 20, 25, 204)
local colAdvertEdge = Color(16, 20, 25, 14)
local colAdvertCenter = Color(16, 20, 25, 224)
local colAdvertText = Color(242, 246, 249, 255)
local colAdvertBadge = Color(85, 173, 255, 255)

local zoneHudCache = {
zoneID = nil,
name = nil,
kind = nil,
pct = nil,
ownerFaction = nil,
raiderFaction = nil,
recovering = nil,
useToStart = nil,
frCount = nil,
ruCount = nil,
viewerFaction = nil,
captureTime = nil,
scaleKey = nil,
isContested = false,
title = "",
titleW = 0,
statusText = "",
statusW = 0,
pctText = "0 %",
pctW = 0,
seg1 = "",
seg1W = 0,
seg1Muted = false,
seg2 = "",
seg2W = 0,
seg2Mode = "white",
seg3 = "",
seg3W = 0,
gap12 = 0,
gap23 = 0,
line4W = 0,
}

local function formatPresenceFR(allies, enemies)
local aWord = allies > 1 and "alliés" or "allié"
local eWord = enemies > 1 and "ennemis" or "ennemi"

return allies .. " " .. aWord .. " · " .. enemies .. " " .. eWord
end

local function isLocalViewerEligible(ply, viewerFaction)
if viewerFaction == "" or ply:GetMoveType() == MOVETYPE_NOCLIP then return false end
if ply.GetNoDraw and ply:GetNoDraw() then return false end
if ply.GetObserverMode and ply:GetObserverMode() ~= OBS_MODE_NONE then return false end

local det = ParadoxMRP and ParadoxMRP.Detention
if det and det.IsIncapacitated and det.IsIncapacitated(ply) then return false end

return true
end

local function resolveZoneHudFonts()
local hud = ParadoxMRP.HUD
local hudFonts = hud and hud._cl and hud._cl.hudFonts
local mrpUI = ParadoxMRP.UI
local fontTitle = (hudFonts and hudFonts.sectorLg)
or (mrpUI and mrpUI.Font("heading"))
or UI.GetFont("title")
local fontStatus = (hudFonts and hudFonts.wepName)
or (mrpUI and mrpUI.Font("action"))
or UI.GetFont("label14")
local fontPct = (mrpUI and mrpUI.Font("data"))
or (hudFonts and hudFonts.sectorDist)
or UI.GetFont("label14")
local fontMeta = (hudFonts and hudFonts.opMeta)
or (mrpUI and mrpUI.Font("meta"))
or UI.GetFont("label14")

return fontTitle, fontStatus, fontPct, fontMeta
end

local function refreshZoneHudCache(zone, cl, ply, viewerFaction, S, fontTitle, fontStatus, fontPct, fontMeta)
local scaleKey = S(100)
local frCount = zone.frCount or 0
local ruCount = zone.ruCount or 0
local capTime = zone.captureTime or Config.defaultCaptureTime or 20
local zc = zoneHudCache

if zc.zoneID == zone.id
and zc.name == zone.name
and zc.kind == cl.kind
and zc.pct == cl.pct
and zc.ownerFaction == zone.ownerFaction
and zc.raiderFaction == zone.raiderFaction
and zc.recovering == zone.recovering
and zc.useToStart == zone.useToStart
and zc.frCount == frCount
and zc.ruCount == ruCount
and zc.viewerFaction == viewerFaction
and zc.captureTime == capTime
and zc.scaleKey == scaleKey then
return zc
end

zc.zoneID = zone.id
zc.name = zone.name
zc.kind = cl.kind
zc.pct = cl.pct
zc.ownerFaction = zone.ownerFaction
zc.raiderFaction = zone.raiderFaction
zc.recovering = zone.recovering
zc.useToStart = zone.useToStart
zc.frCount = frCount
zc.ruCount = ruCount
zc.viewerFaction = viewerFaction
zc.captureTime = capTime
zc.scaleKey = scaleKey

zc.isContested = cl.kind == "contested"
local isReclaiming = cl.kind == "captured" and (cl.pct or 100) < 100
zc.title = zone._upperName or toUpperFR(zone.name or zone.id or "")
zc.pctText = cl.pctLabel or "0 %"

if zc.isContested then
zc.statusText = "CONTESTÉ"
elseif isReclaiming then
zc.statusText = "REPRISE ↑"
zc.pctText = cl.pctLabel or (tostring(cl.pct or 0) .. " %")
elseif cl.kind == "captured" then
zc.statusText = "SÉCURISÉ"
zc.pctText = "100 %"
elseif cl.kind == "free" then
zc.statusText = "SECTEUR LIBRE"
zc.pctText = "0 %"
elseif cl.kind == "capturing" then
zc.statusText = zone.recovering and "ABANDON ↓" or "EN CAPTURE ↑"
else
zc.statusText = zone.recovering and "REPRISE ↑" or "NEUTRALISATION ↓"
end

surface.SetFont(fontTitle)
zc.titleW = surface.GetTextSize(zc.title)
surface.SetFont(fontStatus)
zc.statusW = surface.GetTextSize(zc.statusText)
surface.SetFont(fontPct)
zc.pctW = surface.GetTextSize(zc.pctText)

local viewerFac = ParadoxMRP.GetFaction(viewerFaction)
local viewerEast = viewerFaction == "russie" or (viewerFac and viewerFac.coalition == "east")
local allies = viewerEast and ruCount or frCount
local enemies = viewerEast and frCount or ruCount

if allies == 0 and isLocalViewerEligible(ply, viewerFaction) then
allies = 1
end

zc.seg1, zc.seg2, zc.seg3 = "", "", ""
zc.seg1Muted = false
zc.seg2Mode = "white"
zc.gap12, zc.gap23 = 0, 0

if isReclaiming then
local prog = math.Clamp(zone.progress or 0, 0, 1)
local baseDur = Config.defaultUncaptureTime or 20
local remSec = math.max(0, math.ceil((1 - prog) * baseDur))

zc.seg1 = formatPresenceFR(allies, enemies)
zc.gap12 = S(16)
zc.seg2 = "Retour en cours"
zc.seg2Mode = "muted"
zc.gap23 = S(14)
zc.seg3 = string.format("%02d s", remSec)
elseif cl.kind == "captured" then
local ownerFac = ParadoxMRP.GetFaction(zone.ownerFaction)
zc.seg1 = "Contrôle établi"
zc.gap12 = S(16)
zc.seg2 = ownerFac and ownerFac.country or zone.ownerFaction
elseif cl.kind == "free" then
zc.seg1 = zone.useToStart and "[E] sur le drapeau" or "Aucun contrôle"
zc.seg1Muted = true
elseif zc.isContested then
zc.seg1 = formatPresenceFR(allies, enemies)
zc.gap12 = S(16)
zc.seg2 = "GELÉ"
zc.seg2Mode = "gold"
elseif zone.recovering then
zc.seg1 = formatPresenceFR(allies, enemies)
zc.gap12 = S(16)
zc.seg2 = zone.ownerFaction ~= "" and "Retour en cours" or "Repli automatique"
zc.seg2Mode = "muted"
else
local activeFac = ParadoxMRP.GetFaction(zone.raiderFaction)
local activeEast = zone.raiderFaction == "russie" or (activeFac and activeFac.coalition == "east")
local activeCount = math.max(1, activeEast and ruCount or frCount)
local speedMult = math.min(
Config.maxSpeedMultiplier or 2.0,
1 + math.max(0, activeCount - 1) * (Config.speedPerExtraPlayer or 0.15)
)
local prog = math.Clamp(zone.progress or 0, 0, 1)
local remProg = cl.kind == "capturing" and (1 - prog) or prog
local baseDur = cl.kind == "capturing" and capTime or (Config.defaultUncaptureTime or 30)
local remSec = math.max(0, math.ceil((remProg * baseDur) / math.max(0.01, speedMult)))

zc.seg1 = formatPresenceFR(allies, enemies)
zc.gap12 = S(18)
zc.seg2 = "×" .. string.gsub(string.format("%.2f", speedMult), "%.", ",")
zc.seg2Mode = "accent"
zc.gap23 = S(14)
zc.seg3 = string.format("%02d s", remSec)
end

surface.SetFont(fontMeta)
zc.seg1W = zc.seg1 ~= "" and surface.GetTextSize(zc.seg1) or 0
zc.seg2W = zc.seg2 ~= "" and surface.GetTextSize(zc.seg2) or 0
zc.seg3W = zc.seg3 ~= "" and surface.GetTextSize(zc.seg3) or 0
zc.line4W = zc.seg1W
+ (zc.seg2 ~= "" and (zc.gap12 + zc.seg2W) or 0)
+ (zc.seg3 ~= "" and (zc.gap23 + zc.seg3W) or 0)

return zc
end

hook.Add("HUDPaint", "ParadoxMRP:CaptureAdverts", function()
if #adverts == 0 then return end

local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl
if charUI and IsValid(charUI.overlay) then return end

local ply = LocalPlayer and LocalPlayer() or nil

if IsValid(ply) then
local wep = ply:GetActiveWeapon()
if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end
end

local S = UI.Scale
local hud = ParadoxMRP.HUD
local theme = hud and hud.GetTheme and hud.GetTheme(ply) or nil
local canvas = theme and theme.canvas or colCapFallbackCanvas
local hudCL = hud and hud._cl
local drawText = hudCL and hudCL.drawShadowText or draw.SimpleText
local drawIcon = hudCL and hudCL.drawIconGlyphShadow or UI.Icon
local fontText = hudCL and hudCL.hudFonts and hudCL.hudFonts.announce or UI.GetFont("label14")
local fontBadge = ParadoxMRP.UI and ParadoxMRP.UI.Font("meta") or fontText
local now = CurTime()
local sw = ScrW()
local y = S(128)

colAdvertEdge.r, colAdvertEdge.g, colAdvertEdge.b = canvas.r, canvas.g, canvas.b
colAdvertCenter.r, colAdvertCenter.g, colAdvertCenter.b = canvas.r, canvas.g, canvas.b

for index = #adverts, 1, -1 do
local item = adverts[index]

if item.expiresAt <= now then
table.remove(adverts, index)
else
local fade = math.Clamp((item.expiresAt - now) / 0.5, 0, 1)
local iconSz = S(16)
surface.SetFont(fontText)
local tw = surface.GetTextSize(item.text)
local bwBadge = 0

if item.badge then
surface.SetFont(fontBadge)
bwBadge = S(14) + surface.GetTextSize(item.badge)
end

local contentW = iconSz + S(10) + tw + bwBadge
local bw = math.max(S(320), contentW + S(72))
local bh = S(36)
local bx = math.floor((sw - bw) * 0.5)
local halfW = math.floor(bw * 0.5)

colAdvertEdge.a = math.floor(14 * fade)
colAdvertCenter.a = math.floor(224 * fade)
R.Gradient(bx, y, halfW, bh, 0, colAdvertEdge, colAdvertCenter, false)
R.Gradient(bx + halfW, y, bw - halfW, bh, 0, colAdvertCenter, colAdvertEdge, false)

colAdvertText.a = math.floor(255 * fade)
colAdvertBadge.r, colAdvertBadge.g, colAdvertBadge.b = item.color.r, item.color.g, item.color.b
colAdvertBadge.a = math.floor(255 * fade)

local sx = math.floor((sw - contentW) * 0.5)
local midY = y + bh * 0.5

if drawIcon then
drawIcon("flag", sx, math.floor(midY - iconSz * 0.5), iconSz, colAdvertBadge)
end

drawText(item.text, fontText, sx + iconSz + S(10), midY, colAdvertText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if item.badge then
drawText(item.badge, fontBadge, sx + iconSz + S(10) + tw + S(14), midY,
colAdvertBadge, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

y = y + bh + S(6)
end
end
end)


hook.Add("HUDPaint", "ParadoxMRP:CaptureZoneHUD", function()
local zones = CTF._orderedZones

if #zones == 0 then return end

if ParadoxMRP.HUD and ParadoxMRP.HUD.ShouldDraw and not ParadoxMRP.HUD.ShouldDraw() then return end

local ply = LocalPlayer and LocalPlayer() or nil

if not IsValid(ply) or not ply:Alive() then return end


local pos = ply:GetPos()
local activeZone

for i = 1, #zones do
local z = zones[i]

if z.pos and CTF.IsPosInZone(z, pos) then
activeZone = z
break
end
end

if not activeZone then return end

local wep = ply:GetActiveWeapon()

if IsValid(wep) then
local wepClass = wep:GetClass()

if wepClass == "gmod_camera" or wepClass == "mrp_ctf_tool" then return end
end

if ParadoxMRP.F4 and ParadoxMRP.F4.IsOpen and ParadoxMRP.F4.IsOpen() then return end

local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl

if charUI and IsValid(charUI.overlay) then return end

local sbUI = ParadoxMRP.Scoreboard and ParadoxMRP.Scoreboard._cl

if sbUI and IsValid(sbUI.rootOverlay) then return end

local S = UI.Scale
local cl = activeZone._cl or classifyZone(activeZone)
local hud = ParadoxMRP.HUD
local hudCL = hud and hud._cl
local theme = hud and hud.GetTheme and hud.GetTheme(ply) or nil
local isRU = theme and theme.id == "russie"
local canvas = theme and theme.canvas or colCapFallbackCanvas
local drawText = hudCL and hudCL.drawShadowText or draw.SimpleText
local drawIcon = hudCL and hudCL.drawIconGlyphShadow or UI.Icon
local char = ply.GetChar and ply:GetChar() or nil
local viewerFaction = char and char.GetFaction and char:GetFaction() or ""
local fontTitle, fontStatus, fontPct, fontMeta = resolveZoneHudFonts()
local zc = refreshZoneHudCache(activeZone, cl, ply, viewerFaction, S, fontTitle, fontStatus, fontPct, fontMeta)

local sw, sh = ScrW(), ScrH()
local bw, bh = S(516), S(146)
local bx = math.floor((sw - bw) * 0.5)
local minY = math.floor(sh * 0.62)
local maxY = sh - S(82) - bh
local by = math.Clamp(sh - S(305), minY, math.max(minY, maxY))
local centerX = bx + math.floor(bw * 0.5)
local halfW = math.floor(bw * 0.5)

colCapScrimEdge.r, colCapScrimEdge.g, colCapScrimEdge.b = canvas.r, canvas.g, canvas.b
colCapScrimCenter.r, colCapScrimCenter.g, colCapScrimCenter.b = canvas.r, canvas.g, canvas.b
R.Gradient(bx, by, halfW, bh, 0, colCapScrimEdge, colCapScrimCenter, false)
R.Gradient(bx + halfW, by, bw - halfW, bh, 0, colCapScrimCenter, colCapScrimEdge, false)

local accentCol = cl.kind == "free" and colCapFree or (zc.isContested and colCapContested or cl.color)
local mutedCol = isRU and colCapMutedRU or colCapMutedFR
local titleY = by + S(30)


if zc.isContested then
drawText(zc.title, fontTitle, centerX, titleY, colCapWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
else
local iconSz = S(20)
local gap = S(10)
local startX = math.floor(centerX - (iconSz + gap + zc.titleW) * 0.5)

if drawIcon then
drawIcon("flag", startX, math.floor(titleY - iconSz * 0.5), iconSz, colCapWhite)
end

drawText(zc.title, fontTitle, startX + iconSz + gap, titleY, colCapWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


local statusY = by + S(68)

if zc.isContested then
drawText(zc.statusText, fontStatus, centerX, statusY, accentCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
else
local gap = S(12)
local startX = math.floor(centerX - (zc.statusW + gap + zc.pctW) * 0.5)
drawText(zc.statusText, fontStatus, startX, statusY, accentCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
drawText(zc.pctText, fontPct, startX + zc.statusW + gap, statusY,
colCapWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


local prog = math.Clamp(cl.progress or 0, 0, 1)

if zc.isContested then
local rowMidY = by + S(95)
local iconSz = S(22)

if drawIcon then
drawIcon("flag", bx + S(24), math.floor(rowMidY - iconSz * 0.5), iconSz, colCapWhite)
end

local barX = bx + S(60)
local barY = by + S(91)
local barW = S(356)
local barH = math.max(6, S(8))
local trackCol = isRU and colCapTrackContestedRU or colCapTrackContestedFR

R.Rect(barX, barY, barW, barH, 0, trackCol)

if prog > 0 then
local fillW = math.floor(barW * prog + 0.5)

if fillW > 0 then
R.Rect(barX, barY, fillW, barH, 0, accentCol)
end
end

local tickW = math.max(1, S(2))
colCapTick.r, colCapTick.g, colCapTick.b = canvas.r, canvas.g, canvas.b
R.Rect(barX + math.floor(barW * 0.25), barY, tickW, barH, 0, colCapTick)
R.Rect(barX + math.floor(barW * 0.5), barY, tickW, barH, 0, colCapTick)
R.Rect(barX + math.floor(barW * 0.75), barY, tickW, barH, 0, colCapTick)

drawText(zc.pctText, fontPct, bx + S(460), rowMidY, accentCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
else
local barX = bx + S(38)
local barY = by + S(90)
local barW = S(440)
local barH = math.max(4, S(6))
local trackCol = (theme and theme.barTrack) or (isRU and colCapTrackRU or colCapTrackFR)

R.Rect(barX, barY, barW, barH, 0, trackCol)

if prog > 0 then
local fillW = math.floor(barW * prog + 0.5)

if fillW > 0 then
R.Rect(barX, barY, fillW, barH, 0, accentCol)
end
end
end


local line4Y = by + S(121)
local sx = math.floor(centerX - zc.line4W * 0.5)

if zc.seg1 ~= "" then
drawText(zc.seg1, fontMeta, sx, line4Y, zc.seg1Muted and mutedCol or colCapWhite,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
sx = sx + zc.seg1W
end

if zc.seg2 ~= "" then
sx = sx + zc.gap12
local seg2Col = colCapWhite

if zc.seg2Mode == "gold" then
seg2Col = colCapContested
elseif zc.seg2Mode == "muted" then
seg2Col = mutedCol
elseif zc.seg2Mode == "accent" then
seg2Col = accentCol
end

drawText(zc.seg2, fontMeta, sx, line4Y, seg2Col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
sx = sx + zc.seg2W
end

if zc.seg3 ~= "" then
drawText(zc.seg3, fontMeta, sx + zc.gap23, line4Y, colCapWhite, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end)


local function computeWorldBounds()
local minX, maxX, minY, maxY, maxZ = -6000, 6000, -6000, 6000, 2400
local world = game and game.GetWorld and game.GetWorld() or nil

if IsValid(world) and world.GetModelBounds then
local wMin, wMax = world:GetModelBounds()

if wMin and wMax then
minX = math.Clamp(wMin.x, -16384, -512)
maxX = math.Clamp(wMax.x, 512, 16384)
minY = math.Clamp(wMin.y, -16384, -512)
maxY = math.Clamp(wMax.y, 512, 16384)
maxZ = math.Clamp(wMax.z - 64, 512, 15000)
end
end


local ply = LocalPlayer and LocalPlayer() or nil

if IsValid(ply) and util and util.TraceLine then
local pPos = ply:GetPos()
local tr = util.TraceLine({
start = pPos + Vector(0, 0, 64),
endpos = Vector(pPos.x, pPos.y, maxZ),
mask = MASK_SOLID_BRUSHONLY,
})

if tr and tr.Hit and tr.HitPos.z > pPos.z + 256 then
maxZ = math.min(maxZ, tr.HitPos.z - 24)
end

minX = math.min(minX, pPos.x - 1024)
maxX = math.max(maxX, pPos.x + 1024)
minY = math.min(minY, pPos.y - 1024)
maxY = math.max(maxY, pPos.y + 1024)
end

for _, zone in pairs(CTF.Zones) do
if zone.pos then
local zMinX, zMaxX, zMinY, zMaxY = zoneFootprint(zone)
minX = math.min(minX, zMinX)
maxX = math.max(maxX, zMaxX)
minY = math.min(minY, zMinY)
maxY = math.max(maxY, zMaxY)
end
end


local span = math.max(2048, maxX - minX, maxY - minY)
local cx = (minX + maxX) * 0.5
local cy = (minY + maxY) * 0.5
local half = span * 0.5

return cx - half, cx + half, cy - half, cy + half, maxZ
end

local playerArrowPoly = {
{x = 0, y = 0},
{x = 0, y = 0},
{x = 0, y = 0},
}

local function tryLoadStaticTopo(curMap)
local mapKey = string.lower((ParadoxMRP.MapKey or game.GetMap)(curMap))
local def = staticMaps[mapKey]
if not def or not isfunction(Material) then return false end

local mat = def._mat

if not mat then
if file and file.Exists and not file.Exists("materials/" .. def.material, "GAME") then
return false
end

mat = Material(def.material, "smooth mips")
if not mat or (mat.IsError and mat:IsError()) then return false end

def._mat = mat
end

topoCache.mat = mat
topoCache.minX = def.minX
topoCache.maxX = def.maxX
topoCache.minY = def.minY
topoCache.maxY = def.maxY
topoCache.isStatic = true
topoCache.ready = true
topoCache.failed = false
topoCache.mapName = curMap
topoBakeRequested = false
CTF.MapStats.staticMap = true

return true
end

local ensureTopoBake

function CTF.RequestTopoBake()
local curMap = game and game.GetMap and game.GetMap() or ""

if topoCache.ready and topoCache.mapName == curMap then
if not zonesExceedTopoBounds() then return true end

CTF.InvalidateTopoCache()
end

if tryLoadStaticTopo(curMap) then return true end

if topoCache.failed and topoCache.mapName == curMap then return false end

topoBakeRequested = true

return false
end

function CTF.GetTopoData()
CTF.RequestTopoBake()

return topoCache
end

ensureTopoBake = function()
if topoBaking then return false end

local curMap = game and game.GetMap and game.GetMap() or ""

if topoCache.ready and topoCache.mapName == curMap then
if not zonesExceedTopoBounds() then return true end

CTF.InvalidateTopoCache()
end

if tryLoadStaticTopo(curMap) then return true end

if topoCache.failed and topoCache.mapName == curMap then return false end

if not render or not render.RenderView or not isfunction(GetRenderTargetEx) or not CreateMaterial then
topoCache.failed = true
topoCache.mapName = curMap

return false
end

topoBaking = true
local t0 = SysTime and SysTime() or 0
local minX, maxX, minY, maxY, camZ = computeWorldBounds()
topoCache.minX, topoCache.maxX = minX, maxX
topoCache.minY, topoCache.maxY = minY, maxY
topoCache.camZ = camZ

if not topoCache.rt then
topoCache.rt = GetRenderTargetEx(
"paradox_mrp_capture_topo_v1",
TOPO_RT_SIZE,
TOPO_RT_SIZE,
RT_SIZE_LITERAL,
MATERIAL_RT_DEPTH_SEPARATE,
bit.bor(4, 8, 16, 256, 32768),
0,
IMAGE_FORMAT_RGB888
)
end

if not topoCache.rt then
topoCache.failed = true
topoCache.mapName = curMap
topoBaking = false

return false
end

local cx = (minX + maxX) * 0.5
local cy = (minY + maxY) * 0.5
local halfSpan = (maxX - minX) * 0.5


render.PushRenderTarget(topoCache.rt)
render.Clear(18, 24, 32, 255, true, true)
render.SuppressEngineLighting(true)
render.SetShadowsDisabled(true)

render.RenderView({
origin = Vector(cx, cy, camZ),
angles = Angle(90, 90, 0),
x = 0,
y = 0,
w = TOPO_RT_SIZE,
h = TOPO_RT_SIZE,
drawviewmodel = false,
drawhud = false,
drawmonitors = false,
bloomtone = false,
dopostprocess = false,
znear = 16,
zfar = 24000,
ortho = {
left = -halfSpan,
right = halfSpan,
top = -halfSpan,
bottom = halfSpan,
},
})

render.SetShadowsDisabled(false)
render.SuppressEngineLighting(false)


if cam and cam.Start2D and surface then
cam.Start2D()
render.OverrideColorWriteEnable(true, false)
render.OverrideAlphaWriteEnable(true, true)
draw.NoTexture()
surface.SetDrawColor(255, 255, 255, 255)
surface.DrawRect(0, 0, TOPO_RT_SIZE, TOPO_RT_SIZE)
render.OverrideAlphaWriteEnable(false)
render.OverrideColorWriteEnable(false)
cam.End2D()
end

render.PopRenderTarget()
topoBaking = false

if not topoDynamicMat then
topoDynamicMat = CreateMaterial("paradox_mrp_capture_topo_mat_v1", "UnlitGeneric", {
["$basetexture"] = topoCache.rt:GetName(),
["$vertexcolor"] = 1,
["$vertexalpha"] = 0,
})
end

topoCache.mat = topoDynamicMat
topoCache.isStatic = false
topoCache.ready = true
topoCache.failed = false
topoCache.mapName = curMap
topoBakeRequested = false
CTF.MapStats.staticMap = false

if SysTime then
CTF.MapStats.lastBakeMs = (SysTime() - t0) * 1000
CTF.MapStats.bakeCount = CTF.MapStats.bakeCount + 1
end

return true
end

hook.Add("SetupWorldFog", "ParadoxMRP:TacticalTopoNoFog", function()
if not topoBaking then return end

render.FogMode(MATERIAL_FOG_NONE)

return true
end)

hook.Add("PreRender", "ParadoxMRP:TacticalTopoBake", function()
if not topoBakeRequested or topoBaking then return end

topoBakeRequested = false
ensureTopoBake()
end)

CTF._cl = {
topoCache = topoCache,
StaticMaps = staticMaps,
playerArrowPoly = playerArrowPoly,
counts = counts,
countStrings = countStrings,
upper = toUpperFR,
classifyZone = classifyZone,
refreshZoneCache = refreshZoneCache,
runParagonCommand = runParagonCommand,
colPanelBg = colPanelBg,
colPanelBorder = colPanelBorder,
colBadgeBg = colBadgeBg,
colRingTrack = colRingTrack,
colContestedRing = colContestedRing,
colTopoContrast = colTopoContrast,
colVignetteTop = colVignetteTop,
colGridLine = colGridLine,
colZoneFill = colZoneFill,
colContestedHalo = colContestedHalo,
colProgressTrack = colProgressTrack,
colLetterBg = colLetterBg,
colRowBg = colRowBg,
colRowHover = colRowHover,
colKeyEdge = colKeyEdge,
}

