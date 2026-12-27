-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ranks/cl_ranks_hud.lua



local UI = Paradox.UI
local R = UI.Renderer
local C = UI.Theme.colors
local MRPUI = ParadoxMRP.UI
local Ranks = ParadoxMRP.Ranks

if CreateClientConVar then
CreateClientConVar("paradoxmrp_rank_model", "1", true, true, "Index de la tenue de grade MRBS sélectionnée")
end


local CL = { overlay = nil, activeTabID = "career", selectedGroupID = nil, activeRefreshFn = nil }
Ranks._cl = CL

local notifyState
local ICON_CACHE_DIR = "paradox_mrp/rank_icons"
local iconCache = {}
local iconDirReady = false


local colBannerBg = Color(16, 20, 25, 0)
local colBannerEdge = Color(16, 20, 25, 0)
local col3D2DShadow = Color(16, 20, 28, 210)
local colSegmentOff = Color(255, 255, 255, 24)
local colWarnChat = C.danger or Color(220, 120, 100)
local vecHeadFallback = Vector(0, 0, 74)
local vecHeadOffset = Vector(0, 0, 14)

local function syncRankBannerPalette()
if C.hover then colSegmentOff.r, colSegmentOff.g, colSegmentOff.b, colSegmentOff.a = C.hover.r, C.hover.g, C.hover.b, C.hover.a end
end
syncRankBannerPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:RanksBannerPalette", syncRankBannerPalette)

local function isValidImagePayload(body)
if not isstring(body) or #body < 64 or #body > 2097152 then return false end

if string.sub(body, 1, 4) == "\137PNG" then return true end
if string.sub(body, 1, 3) == "\255\216\255" then return true end
return false
end

local function loadImgurIcon(parsed)
local key = "imgur:" .. parsed.id .. "." .. parsed.ext
local cached = iconCache[key]
if cached ~= nil then
if cached == "loading" or cached == "failed" then return nil, cached end
return cached, "ready"
end

if not iconDirReady and file and file.CreateDir then
file.CreateDir(ICON_CACHE_DIR)
iconDirReady = true
end

local relPath = ICON_CACHE_DIR .. "/" .. parsed.id .. "." .. parsed.ext
if file and file.Exists and file.Exists(relPath, "DATA") then
local mat = Material("../data/" .. relPath, "noclamp smooth")
if mat and not mat:IsError() then
iconCache[key] = mat
return mat, "ready"
end
end

if not http or not http.Fetch then
iconCache[key] = "failed"
return nil, "failed"
end

iconCache[key] = "loading"
http.Fetch(parsed.url, function(body, _, _, code)
if code ~= 200 or not isValidImagePayload(body) then
iconCache[key] = "failed"
return
end
file.Write(relPath, body)
local mat = Material("../data/" .. relPath, "noclamp smooth")
if mat and not mat:IsError() then
iconCache[key] = mat
else
iconCache[key] = "failed"
end
end, function()
iconCache[key] = "failed"
end)

return nil, "loading"
end

function Ranks.GetRankIcon(path)
if not isstring(path) then return nil, "none" end
local trimmed = string.Trim(path)
if trimmed == "" then return nil, "none" end

local parsed = Ranks.ParseImgurIcon(trimmed)
if parsed then
return loadImgurIcon(parsed)
end


if string.find(trimmed, "://", 1, true) then
return nil, "failed"
end

local key = "mat:" .. trimmed
local cached = iconCache[key]
if cached ~= nil then
if cached == "failed" then return nil, "failed" end
return cached, "ready"
end

local mat = Material(trimmed, "smooth")
if mat and not mat:IsError() then
iconCache[key] = mat
return mat, "ready"
end
iconCache[key] = "failed"
return nil, "failed"
end

local function getRankIcon(path)
local mat = Ranks.GetRankIcon(path)
return mat
end

function Ranks._notifyUIUpdate(source)
if IsValid(CL.overlay) and CL.activeRefreshFn then
CL.activeRefreshFn(source)
end
end


net.Receive("ParadoxMRP:RanksSync", function()
local len = net.ReadUInt(16)
if len <= 0 or len > 60000 then return end
local blob = net.ReadData(len)
local json = util.Decompress(blob)
local payload = isstring(json) and util.JSONToTable(json) or nil
if not istable(payload) then return end

if istable(payload.groups) then
local synced = {}
for groupID, raw in pairs(payload.groups) do
if Ranks.IsValidGroupID(groupID) then
synced[groupID] = Ranks.NormalizeGroup(groupID, raw)
end
end
if next(synced) ~= nil then
Ranks.Groups = synced
end
end

if istable(payload.config) then
for k, defaultVal in pairs(Ranks.DefaultConfig) do
if payload.config[k] ~= nil then
Ranks.Config[k] = payload.config[k]
else
Ranks.Config[k] = defaultVal
end
end
end

Ranks._notifyUIUpdate()
end)


net.Receive("ParadoxMRP:RanksPlayerState", function()
local count = net.ReadUInt(8)
local localState = false
for _ = 1, count do
local ply = net.ReadEntity()
local groupID = net.ReadString()
local rankID = net.ReadUInt(8)
local stepsDone = net.ReadUInt(8)
local stepSeconds = net.ReadUInt(17)
local initialSeconds = net.ReadUInt(17)
local dailySeconds = net.ReadUInt(17)
local dailyDate = net.ReadString()
local readyNomination = net.ReadBool()

if IsValid(ply) then
if ply == LocalPlayer() then localState = true end
if groupID == "" or rankID == 0 then
Ranks._playerState[ply] = nil
else
Ranks._playerState[ply] = {
groupID = groupID,
rankID = rankID,
stepsDone = stepsDone,
stepSeconds = stepSeconds,
initialSeconds = initialSeconds,
dailySeconds = dailySeconds,
dailyDate = dailyDate,
readyNomination = readyNomination,
}
end
end
end

Ranks._notifyUIUpdate(localState and "self" or "roster")
end)

net.Receive("ParadoxMRP:RankService", function()
local charID = net.ReadUInt(32)
local groupID = net.ReadString()
local rankID = net.ReadUInt(8)
local progress = net.ReadUInt(32)
local ply = LocalPlayer()
local st = Ranks._playerState[ply]
if not st or not IsValid(ply) or ply:GetCharID() ~= charID then return end
if st.groupID ~= groupID or st.rankID ~= rankID then return end
st.promotionProgress = progress
Ranks._notifyUIUpdate("self")
end)


local function setRankNotice(groupName, short, name, title, reason, step, total, demoted)
local ply = LocalPlayer()
local char = IsValid(ply) and ply:GetChar()
local group, id
if char then group, id = Ranks.GetPlayerGroup(ply) end
if groupName ~= "" and (not group or group.name ~= groupName) then
group, id = nil, nil
Ranks.EnsureDefaultsLoaded()
for key, candidate in pairs(Ranks.Groups) do
if candidate.name == groupName then
group, id = candidate, key
break
end
end
end

local rank, unit
if group then
for _, entry in ipairs(group.ranks) do
if entry.short == short and entry.name == name then
rank = entry
break
end
end
if char and group.faction == char:GetFaction() then
unit = char:GetRegimentID()
local catalog = MRPUI.UnitCatalog
if catalog and not catalog.units[unit] then
local job = Paradox.Jobs[char:GetJob()]
if job then unit = catalog.UnitKey(job) end
end
end
end

local segmented = total and total > 0
notifyState = {
groupID = id, rank = rank, unit = unit, demoted = demoted,
title = title, name = MRPUI.Upper(name ~= "" and name or short),
meta = segmented and (step .. " / " .. total) or short,
reason = reason, step = step, total = segmented and total or nil,
startedAt = RealTime(), duration = step and 5 or 6,
}
end

net.Receive("ParadoxMRP:EchelonNotify", function()
local groupName = net.ReadString()
local shortName = net.ReadString()
local fullName = net.ReadString()
local echelon = net.ReadUInt(8)
local maxEchelon = net.ReadUInt(8)
local readyNomination = net.ReadBool()

if surface and surface.PlaySound then
surface.PlaySound("buttons/button14.wav")
end

local msg
if readyNomination then
msg = maxEchelon > 0
and ("[MRBS] Échelon " .. tostring(echelon) .. "/" .. tostring(maxEchelon) .. " validé (" .. shortName .. ") — vous êtes éligible à la nomination !")
or ("[MRBS] Conditions de service validées (" .. shortName .. ") — en attente de nomination.")
else
msg = "[MRBS] Échelon " .. tostring(echelon) .. "/" .. tostring(maxEchelon) .. " atteint — " .. shortName .. " (" .. fullName .. ")."
end
chat.AddText(C.gold, msg)

local title = readyNomination and "ÉLIGIBLE À LA NOMINATION" or "ÉCHELON ATTEINT"
setRankNotice(groupName, shortName, fullName, title, "", echelon, maxEchelon)
end)


net.Receive("ParadoxMRP:RankNotify", function()
local promoted = net.ReadBool()
local groupName = net.ReadString()
local shortName = net.ReadString()
local fullName = net.ReadString()
local reason = net.ReadString()

local accent = promoted and C.gold or C.danger
local prefix = promoted and "[Promotion] " or "[Rétrogradation] "
local text = prefix .. shortName .. " — " .. fullName
if groupName ~= "" then text = text .. " (" .. groupName .. ")" end
if reason ~= "" then text = text .. " · " .. reason end
chat.AddText(accent, text)

if surface and surface.PlaySound then
surface.PlaySound(promoted and "buttons/button14.wav" or "buttons/button10.wav")
end

local title = promoted and "PROMOTION" or "RÉTROGRADATION"
setRankNotice(groupName, shortName, fullName, title, reason, nil, nil, not promoted)
end)

function Ranks.FormatServiceProgress(state)
if not Ranks.Config.autoPromoteEnabled then return "Progression automatique suspendue" end
if not state.promotionProgress then return "Chargement du temps de service…" end
local unit = state.promotionMode == "xp" and " XP de service" or " min de service"
return tostring(state.promotionProgress) .. " / " .. tostring(state.promotionGoal) .. unit
end

local function computeStepFraction(rank, pState)
if pState.promotionGoal then
return math.Clamp((pState.promotionProgress or 0) / pState.promotionGoal, 0, 1)
end
local reqSec = Ranks.GetStepDuration(rank)
if reqSec <= 0 then return 0 end
local curSec = (rank.maxEchelon or 0) <= 0 and pState.initialSeconds or pState.stepSeconds
return math.Clamp(curSec / reqSec, 0, 1)
end


local function setTint(out, source, alpha)
out.r, out.g, out.b, out.a = source.r, source.g, source.b, alpha
end

local function layoutNotice(item, scale, sw)
local S = UI.Scale
local maxWidth = math.min(S(420), sw - S(156))
local width = math.max(S(280), MRPUI.TextWidth(item.name, "action"),
MRPUI.TextWidth(item.title, "section") + S(24) + MRPUI.TextWidth(item.meta, "meta"))
item.width = math.min(maxWidth, width)
item.role = width > maxWidth and "f4Post" or "action"
item.label = MRPUI.FitText(item.name, MRPUI.Font(item.role), item.width)
item.detail = MRPUI.FitText(item.reason, MRPUI.Font("body"), item.width)
item.counter = MRPUI.FitText(item.meta, MRPUI.Font("meta"),
item.width - MRPUI.TextWidth(item.title, "section") - S(14))
item.scale, item.sw = scale, sw
end

local function drawPromotionBanner(sw)
local item = notifyState
if not item then return end
local elapsed = RealTime() - item.startedAt
if elapsed >= item.duration then
notifyState = nil
return
end

local hud, S = ParadoxMRP.HUD, UI.Scale
if not hud or not hud.GetTheme then return end
local theme = hud.GetTheme(LocalPlayer())
if item.scale ~= UI.Options.scale or item.sw ~= sw then
layoutNotice(item, UI.Options.scale, sw)
end
local fade = math.Clamp(math.min(elapsed / 0.26, (item.duration - elapsed) / 0.4), 0, 1)
local accent = item.demoted and hud.Colors.danger or theme.accent
setTint(colBannerBg, theme.surface2, math.floor(235 * fade))
setTint(colBannerEdge, theme.surface2, 0)

local top = S(108)
if hud.HasActiveAnnouncement and hud.HasActiveAnnouncement() then

top = S(122) + #hud._cl.announcements * (S(44) + S(8))
end
local shift = UI.Options.reducedMotion and 0 or math.floor(S(8) * (1 - fade) ^ 2)
local compact = not item.total and item.detail == ""
local h = S(compact and 82 or item.total and 94 or 100)
local size, gap, wing = S(62), S(18), S(70)
local width = item.width + (item.rank and size + gap or 0)
local left, y = math.floor((sw - width) / 2), top - shift
local bx, bw = left - S(16), width + S(32)
R.Gradient(bx - wing, y, wing, h, 0, colBannerEdge, colBannerBg, false)
R.Rect(bx, y, bw, h, 0, colBannerBg)
R.Gradient(bx + bw, y, wing, h, 0, colBannerBg, colBannerEdge, false)

local previousAlpha = surface.GetAlphaMultiplier()
surface.SetAlphaMultiplier(previousAlpha * fade)
local x = math.floor((sw - item.width) / 2)
if item.rank and Ranks.DrawInsignia and Ranks.DrawInsignia(item.groupID, item.rank, item.unit,
left, y + math.floor((h - size) / 2), size) then
x = left + size + gap
end
local headerY = y + S(compact and 27 or item.total and 23 or 21)
MRPUI.DrawText(item.title, "section", x, headerY, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
MRPUI.DrawText(item.counter, "meta", x + item.width, headerY, theme.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
MRPUI.DrawText(item.label, item.role, x, headerY + S(29), theme.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if item.total then
local spacing = S(4)
local pitch = (item.width + spacing) / item.total
local trackY, trackH = y + S(74), S(5)
for i = 1, item.total do
local start = math.floor((i - 1) * pitch)
local length = math.floor(i * pitch) - start - spacing
if i == item.step and elapsed < 0.6 and not UI.Options.reducedMotion then
local progress = math.Clamp((elapsed - 0.2) / 0.4, 0, 1)
R.Rect(x + start, trackY, length, trackH, 0, theme.barTrack)
length = math.floor(length * (1 - (1 - progress) ^ 3))
end
R.Rect(x + start, trackY, length, trackH, 0, i <= item.step and accent or theme.barTrack)
end
elseif item.detail ~= "" then
MRPUI.DrawText(item.detail, "body", x, y + S(78), theme.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
surface.SetAlphaMultiplier(previousAlpha)
end

local catalog = MRPUI.UnitCatalog
function CL.PlayerCrest(character)
if not character then return end
local id = character:GetRegimentID()
local job = Paradox.Jobs[character:GetJob()]
return catalog.units[id] or (job and catalog.units[catalog.UnitKey(job)])
end

function CL.GroupCrest(groupID)
local faction = ParadoxMRP.Factions[groupID]
return catalog.units[groupID] or (faction and catalog.units[faction.initialRegiment])
end

function CL.AddCrest(parent, crest, height, margin)
if not crest then return end
local scale = height / 208
local badge = vgui.Create("EditablePanel", parent)
badge:Dock(LEFT)
badge:DockMargin(0, 0, margin, 0)
badge:SetWide(math.ceil(192 * scale))
badge:SetMouseInputEnabled(false)
badge.Paint = function(_, _, h)
catalog.DrawCrest(crest, 0, (h - height) / 2, scale)
end
end

local function drawRankHUD()

if ParadoxMRP.HUD and ParadoxMRP.HUD.Themes then return end
if not Ranks.Config.showHUD then return end
local ply = LocalPlayer()
if not IsValid(ply) or not ply:Alive() or not ply:GetChar() then return end

local rank, _, group = Ranks.GetPlayerRank(ply)
if not rank or not group or rank.hidden then return end

local pState = Ranks.GetPlayerProgressState(ply)
local reqSec = Ranks.GetStepDuration(rank)
local showBar = Ranks.Config.autoPromoteEnabled and (pState.promotionProgress ~= nil
or (pState.promotionMode == "echelons" and reqSec > 0 and not pState.readyNomination))
local x, y = UI.Scale(20), UI.Scale(20)
local w, h = UI.Scale(290), UI.Scale(showBar and 72 or 56)

R.Rect(x, y, w, h, UI.Scale(10), MRPUI.Colors.windowGlass)
R.Outline(x, y, w, h, UI.Scale(10), pState.readyNomination and C.gold or MRPUI.Colors.glassBorder, 1)

local textX = x + UI.Scale(14)
local mat = getRankIcon(rank.icon)
local crest = CL.PlayerCrest(ply:GetChar())
if not mat and crest then
local size = UI.Scale(32)
catalog.DrawCrest(crest, x + UI.Scale(12), y + (h - size) / 2, size / 208)
textX = x + UI.Scale(50)
elseif mat then
local sz = UI.Scale(28)
surface.SetMaterial(mat)
surface.SetDrawColor(color_white)
surface.DrawTexturedRect(x + UI.Scale(12), y + math.floor((h - sz) * 0.5), sz, sz)
textX = x + UI.Scale(50)
end

local echelonTag = pState.maxEchelon > 0 and (" · Éch. " .. tostring(pState.stepsDone) .. "/" .. tostring(pState.maxEchelon)) or ""
draw.SimpleText(MRPUI.FitText(rank.short .. " — " .. rank.name, UI.GetFont("label14"), w - (textX - x) - UI.Scale(12)),
UI.GetFont("label14"), textX, y + UI.Scale(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
local subText = pState.readyNomination and (group.name .. " · Éligible nomination") or (group.name .. echelonTag)
if pState.promotionGoal then subText = Ranks.FormatServiceProgress(pState) end
draw.SimpleText(MRPUI.FitText(subText, UI.GetFont("meta12"), w - (textX - x) - UI.Scale(12)),
UI.GetFont("meta12"), textX, y + UI.Scale(30), C.gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

if showBar then
local frac = computeStepFraction(rank, pState)
MRPUI.ProgressBar(textX, y + UI.Scale(54), w - (textX - x) - UI.Scale(14), UI.Scale(6), frac, C.gold)
end
end

hook.Add("HUDPaint", "ParadoxMRP:RanksHUD", function()
local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl
if charUI and IsValid(charUI.overlay) then return end
drawPromotionBanner(ScrW())
drawRankHUD()
end)


hook.Add("PostPlayerDraw", "ParadoxMRP:Ranks3D2D", function(ply)
if not Ranks.Config.show3D2D then return end

local viewer = LocalPlayer()

if not IsValid(viewer) or ply == viewer then return end

if not ply:Alive() or ply:InVehicle() or not ply:GetChar() then return end

if ParadoxMRP.Cloak and ParadoxMRP.Cloak.IsHidden(ply) then return end

local maxDist = math.max(80, tonumber(Ranks.Config.maxDistance) or 260)

if viewer:GetPos():DistToSqr(ply:GetPos()) > maxDist * maxDist then return end

local rank, groupID, group = Ranks.GetPlayerRank(ply)

if not rank or not group or rank.hidden then return end

if not group.canSeeOtherFactions then
local _, viewerGroupID, viewerGroup = Ranks.GetPlayerRank(viewer)
local sameGroup = viewerGroupID == groupID
local sameFaction = viewerGroup and group.faction ~= "" and viewerGroup.faction == group.faction

if not sameGroup and not sameFaction then return end
end

local bone = ply:LookupBone("ValveBiped.Bip01_Head1")
local pos = bone and ply:GetBonePosition(bone) or (ply:GetPos() + vecHeadFallback)
pos:Add(vecHeadOffset)

local ang = EyeAngles()
ang.p = 0
ang.y = ang.y - 90
ang.r = 90

local label = group.showShort and rank.short or rank.name
local iconMat = getRankIcon(rank.icon)
local crest = CL.PlayerCrest(ply:GetChar())
local iconSz = math.Clamp(tonumber(Ranks.Config.iconSize) or 36, 16, 64)

cam.Start3D2D(pos, ang, 0.08)
if not iconMat and crest then
catalog.DrawCrest(crest, -96 * iconSz / 208, -iconSz - 28, iconSz / 208)
elseif iconMat then
surface.SetMaterial(iconMat)
surface.SetDrawColor(color_white)
surface.DrawTexturedRect(-iconSz * 0.5, -iconSz - 28, iconSz, iconSz)
end

draw.SimpleTextOutlined(label, UI.GetFont("label14"), 0, -10, C.gold,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, col3D2DShadow)
cam.End3D2D()
end)

CL.colWarnChat = colWarnChat
CL.colSegmentOff = colSegmentOff
CL.getRankIcon = getRankIcon
CL.computeStepFraction = computeStepFraction

