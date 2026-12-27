-- oink.industries
-- lua source: @militaryrp/gamemode/modules/hud/cl_hud_status.lua

local UI = Paradox.UI
local R = UI.Renderer
local MRPUI = ParadoxMRP.UI
local HUD = ParadoxMRP.HUD
local K = HUD.Colors
local CL = HUD._cl
local hudFonts = CL.hudFonts
local mats = CL.mats
local GAUGE_TICKS = CL.GAUGE_TICKS
local gaugeTrig = CL.gaugeTrig
local drawIconMat = CL.drawIconMat
local drawIconGlyphShadow = CL.drawIconGlyphShadow
local drawShadowText = CL.drawShadowText
local drawRadialTick = CL.drawRadialTick
local toUpperFR = CL.toUpperFR
local formatOrdinalFR = CL.formatOrdinalFR
local classifyVehicle = CL.classifyVehicle
local getVehicleDurabilityState = CL.getVehicleDurabilityState

local OPERATOR_LIFT_Y = 10
local VOICE_BOTTOM_MARGIN = 52
local ARMOR_MIN_MAX = 100
local BOTTOM_GRAD_HEIGHT = 156
local BOTTOM_GRAD_ALPHA = 145

local colBottomGradTop = Color(16, 20, 25, 0)
local colBottomGradBot = Color(16, 20, 25, BOTTOM_GRAD_ALPHA)

local opCache = {
charID = nil,
rawName = nil,
nickname = nil,
rankShort = nil,
regID = nil,
jobID = nil,
facID = nil,
money = nil,
scale = nil,
metaLeft = "",
moneyStr = "",
nameUpper = "",
specialty = "",
}

local function fitCachedText(text, font, maxW)
if MRPUI and MRPUI.FitText then
return MRPUI.FitText(text, font, maxW)
end

return text
end

local function refreshOperatorCache(ply, char, theme, bw, S)
local charID = char.id or (ply.GetCharID and ply:GetCharID() or 0)
local rawName = (char.GetName and char:GetName()) or ply:Nick() or ""
local nickname = (char.GetNickname and char:GetNickname()) or ""
local facID = char.GetFaction and char:GetFaction() or ""
local regID = char.GetRegimentID and char:GetRegimentID() or ""
local jobID = char.GetJob and char:GetJob() or ""
local money = math.floor(tonumber(char.GetMoney and char:GetMoney() or 0) or 0)
local scale = UI.Options and UI.Options.scale or 1

local rankShort = ""

if ParadoxMRP.Ranks and ParadoxMRP.Ranks.GetPlayerRank then
local rank = ParadoxMRP.Ranks.GetPlayerRank(ply)

if rank and isstring(rank.short) and rank.short ~= "" then
rankShort = rank.short
end
end

if opCache.charID == charID and opCache.rawName == rawName and opCache.nickname == nickname
and opCache.rankShort == rankShort and opCache.regID == regID and opCache.jobID == jobID
and opCache.facID == facID and opCache.money == money and opCache.scale == scale then
return
end

opCache.charID = charID
opCache.rawName = rawName
opCache.nickname = nickname
opCache.rankShort = rankShort
opCache.regID = regID
opCache.jobID = jobID
opCache.facID = facID
opCache.money = money
opCache.scale = scale

local fac = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(facID) or nil
local unit = ParadoxMRP.JobRegiments and ParadoxMRP.JobRegiments[regID] or nil
local regShort = unit and unit.short or (fac and fac.regimentShort) or (fac and fac.country) or ""
regShort = formatOrdinalFR(regShort)

if rankShort ~= "" and regShort ~= "" then
opCache.metaLeft = rankShort .. " / " .. regShort
elseif rankShort ~= "" then
opCache.metaLeft = rankShort
else
opCache.metaLeft = regShort
end

if ParadoxMRP.FormatMoney then
opCache.moneyStr = ParadoxMRP.FormatMoney(money, facID)
else
opCache.moneyStr = money .. " " .. theme.currency
end

local displayName = ParadoxMRP.FormatCharacterDisplayName(rawName, nickname)
opCache.nameUpper = fitCachedText(toUpperFR(displayName), hudFonts.opName, bw + S(32))

local job = Paradox.Jobs and Paradox.Jobs[jobID] or nil
local spec = (job and isstring(job.name) and job.name ~= "" and job.name)
or (unit and isstring(unit.name) and unit.name ~= "" and formatOrdinalFR(unit.name))
or (fac and fac.country)
or "Militaire"
opCache.specialty = fitCachedText(spec, hudFonts.opSpecialty, bw - S(24))
end

local function drawBottomScrim(sw, sh, theme, S)
local gradH = S(BOTTOM_GRAD_HEIGHT)
local gradRgb = (theme and theme.canvas) or K.compassGradTop

colBottomGradTop.r, colBottomGradTop.g, colBottomGradTop.b = gradRgb.r, gradRgb.g, gradRgb.b
colBottomGradBot.r, colBottomGradBot.g, colBottomGradBot.b = gradRgb.r, gradRgb.g, gradRgb.b
R.Gradient(0, sh - gradH, sw, gradH, 0, colBottomGradTop, colBottomGradBot, true)
end

local function drawOperatorBlock(ply, char, theme, x, bottomY, S)
drawBottomScrim(ScrW(), ScrH(), theme, S)

local bw = S(258)
local barW = S(254)
local armor = math.max(0, ply:Armor())
local maxArmor = math.max(0, ply:GetMaxArmor())
local showArmor = armor > 0 or maxArmor > 0
local bh = showArmor and S(113) or S(103)
local y = bottomY - S(OPERATOR_LIFT_Y) - bh

refreshOperatorCache(ply, char, theme, bw, S)


local row1Y = y + S(10)

if opCache.metaLeft ~= "" then
drawShadowText(opCache.metaLeft, hudFonts.opMeta, x, row1Y, theme.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

drawShadowText(opCache.moneyStr, hudFonts.opMeta, x + bw, row1Y, K.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)


drawShadowText(opCache.nameUpper, hudFonts.opName, x, y + S(38), K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


local iconSz = S(18)
local specX = x

if drawIconGlyphShadow("flag", x, y + S(61), iconSz, theme.muted) then
specX = x + iconSz + S(6)
end

drawShadowText(opCache.specialty, hudFonts.opSpecialty, specX, y + S(70),
theme.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


if showArmor then
local effMax = math.max(maxArmor, armor, ARMOR_MIN_MAX)
local armFrac = math.Clamp(armor / effMax, 0, 1)
local armY = y + S(91)
local armH = S(6)

R.Rect(x, armY + armH, barW, 1, 0, K.shadowSoft)
R.Rect(x, armY, barW, armH, 0, theme.barTrack)

if armFrac > 0 then
R.Rect(x, armY, math.max(S(2), math.floor(barW * armFrac + 0.5)), armH, 0, theme.accent)
end
end


local hp = math.max(0, ply:Health())
local maxHP = math.max(1, ply:GetMaxHealth())
local hpFrac = math.Clamp(hp / maxHP, 0, 1)
local hpY = showArmor and (y + S(103)) or (y + S(93))
local hpH = S(10)
local hpCol = hpFrac <= 0.25 and K.lifeCrit or K.lifeHealthy

R.Rect(x, hpY + hpH, barW, 1, 0, K.shadowSoft)
R.Rect(x, hpY, barW, hpH, 0, theme.barTrack)

if hpFrac > 0 then
R.Rect(x, hpY, math.max(S(2), math.floor(barW * hpFrac + 0.5)), hpH, 0, hpCol)
end
end


local voiceCache = {
label = nil,
key = nil,
scale = nil,
textW = 0,
keyW = 28,
}

local function drawVoiceModeCenter(ply, sw, sh, S)
local voiceLabel = ParadoxMRP.VoiceModes and ParadoxMRP.VoiceModes.GetModeLabel(ply) or "Parler"
local keyLabel = ParadoxMRP.Binds and ParadoxMRP.Binds.GetKeyLabel("voice") or "H"
local scale = UI.Options and UI.Options.scale or 1

if voiceCache.label ~= voiceLabel or voiceCache.key ~= keyLabel or voiceCache.scale ~= scale then
voiceCache.label = voiceLabel
voiceCache.key = keyLabel
voiceCache.scale = scale
surface.SetFont(hudFonts.voice)
voiceCache.textW = surface.GetTextSize(voiceLabel)
surface.SetFont(hudFonts.keycap)
voiceCache.keyW = math.max(S(28), surface.GetTextSize(keyLabel) + S(12))
end

local iconSz = S(20)
local keyH = S(24)
local gap = S(8)
local totalW = iconSz + gap + voiceCache.textW + S(10) + voiceCache.keyW
local sx = math.floor((sw - totalW) * 0.5)
local y = sh - S(VOICE_BOTTOM_MARGIN) - keyH
local centerY = y + keyH * 0.5

if not drawIconGlyphShadow("volume", sx, math.floor(centerY - iconSz * 0.5), iconSz, K.text) then
drawIconMat(mats.ico.mic, sx, math.floor(centerY - S(8)), S(14), S(16), K.text)
end

drawShadowText(voiceLabel, hudFonts.voice, sx + iconSz + gap, centerY,
K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local kx = sx + iconSz + gap + voiceCache.textW + S(10)
R.Rect(kx + 1, y + 1, voiceCache.keyW, keyH, S(2), K.shadowSoft)
R.Rect(kx, y, voiceCache.keyW, keyH, S(2), K.keyBg)
R.Outline(kx, y, voiceCache.keyW, keyH, S(2), K.keyBorder, 1)
draw.SimpleText(keyLabel, hudFonts.keycap, kx + voiceCache.keyW * 0.5, centerY,
K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end


local function drawActiveSpeakers(ply, sw, sh, S, radioSpeaker)
local rightX = sw - S(36)
local radioBottom = (ParadoxMRP.Radio and ParadoxMRP.Radio.GetHUDBottom)
and ParadoxMRP.Radio.GetHUDBottom(S) or S(20)
local minY = math.max(S(116), radioBottom + S(16))
local maxY = (HUD.PickupTop and HUD.PickupTop(S) or (sh - S(160))) - S(28)

if minY >= maxY then return end

local y = minY
local iconSz = S(16)
local drawn = 0
local cloak = ParadoxMRP.Cloak


local staff = ParadoxMRP.StaffMode
for _, speaker in player.Iterator() do
if speaker ~= radioSpeaker and speaker:IsSpeaking()
and ((speaker == ply and staff and staff.IsLocalActive()) or not (cloak and cloak.IsHidden(speaker))) then
if y + S(22) > maxY then break end

local name = ParadoxMRP.Identity and ParadoxMRP.Identity.GetDisplayName(speaker, ply) or speaker:Nick()
drawShadowText(name, hudFonts.voice, rightX - iconSz - S(8), y + iconSz * 0.5,
K.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

if not drawIconGlyphShadow("microphone", rightX - iconSz, y, iconSz, K.ally) then
drawIconMat(mats.ico.mic, rightX - S(13), y + S(1), S(13), S(15), K.ally)
end

y = y + S(26)
drawn = drawn + 1

if drawn >= 5 then break end
end
end
end


local VEHICLE_SCALE_MARKS = {{0, "0"}, {11, "40"}, {21, "80"}, {32, "120"}}
local SPEED_STRINGS = {}

for i = 0, 300 do
SPEED_STRINGS[i] = tostring(i)
end

local PCT_STRINGS = {}

for i = 0, 100 do
PCT_STRINGS[i] = i .. " %"
end

local GEAR_STRINGS = {[-1] = "R", [0] = "N", [1] = "1", [2] = "2", [3] = "3", [4] = "4", [5] = "5", [6] = "6"}

local function drawVehicleHUD(ply, sw, sh, S)
local veh = ply:GetVehicle()
if not IsValid(veh) then return false end

local parent = IsValid(veh:GetParent()) and veh:GetParent() or veh
local rightX = sw - S(36)
local bottomY = sh - S(32)
local compact = sw <= 1400 or sh <= 800

local speedKmh = math.Clamp(math.floor(parent:GetVelocity():Length() * 0.06858 + 0.5), 0, 300)
local maxSpeed = 120
local hp = parent.GetHP and parent:GetHP() or (parent.GetCurHealth and parent:GetCurHealth() or parent:Health())
local maxHP = parent.GetMaxHP and parent:GetMaxHP() or (parent.GetMaxHealth and parent:GetMaxHealth() or 100)
maxHP = math.max(1, tonumber(maxHP) or 100)
local hpFrac = math.Clamp((tonumber(hp) or maxHP) / maxHP, 0, 1)
local hpPct = math.Clamp(math.floor(hpFrac * 100 + 0.5), 0, 100)

local vehCat, defaultLabel = classifyVehicle(parent)
local vehName = (isstring(parent.PrintName) and parent.PrintName ~= "") and parent.PrintName or defaultLabel
local durCol, durLabel = getVehicleDurabilityState(hpFrac)


local gaugeR = S(compact and 58 or 66)
local gcx = rightX - gaugeR
local gcy = bottomY - gaugeR - S(2)
local rOuter = gaugeR
local rInnerMinor = gaugeR - S(7)
local rInnerMajor = gaugeR - S(11)

local speedFrac = math.Clamp(speedKmh / maxSpeed, 0, 1)
local litCount = math.floor(speedFrac * GAUGE_TICKS + 0.5)

for i = 0, GAUGE_TICKS do
local t = gaugeTrig[i]
local lit = i <= litCount and speedKmh > 0
local col = lit and (i >= GAUGE_TICKS - 4 and K.gaugeRed or K.gaugeOn) or K.gaugeOff
drawRadialTick(gcx, gcy, t.major and rInnerMajor or rInnerMinor, rOuter,
t.c, t.s, S(t.major and 1.4 or 1.0), col)
end

local labelR = gaugeR - S(22)

for i = 1, #VEHICLE_SCALE_MARKS do
local mk = VEHICLE_SCALE_MARKS[i]
local t = gaugeTrig[mk[1]]
drawShadowText(mk[2], hudFonts.speedSub, gcx + t.c * labelR, gcy + t.s * labelR,
K.meta, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

drawShadowText(SPEED_STRINGS[speedKmh] or "0", hudFonts.speedBig, gcx, gcy - S(4),
K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
drawShadowText("km/h", hudFonts.speedSub, gcx, gcy + S(22), K.meta, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local gearKey = 0

if parent.GetGear then
local g = tonumber(parent:GetGear()) or 2
gearKey = (g == 1) and -1 or (g == 2 and 0 or math.Clamp(g - 2, 1, 6))
elseif speedKmh > 0 then
gearKey = math.Clamp(math.ceil(speedKmh / 24), 1, 6)
end

drawShadowText(GEAR_STRINGS[gearKey] or "N", hudFonts.opReg, gcx, gcy + gaugeR - S(10),
K.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)


local blockW = S(186)
local bx = gcx - gaugeR - S(22) - blockW
local by = bottomY - S(112)

local icoW, icoH = S(46), S(28)
drawIconMat(mats.veh[vehCat], bx, by, icoW, icoH, durCol)
drawShadowText(vehName, hudFonts.vehName, bx + icoW + S(12), by + icoH * 0.5,
K.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local barLabelY = by + S(46)
drawShadowText("État du véhicule", hudFonts.opMeta, bx, barLabelY, K.meta, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
drawShadowText(PCT_STRINGS[hpPct] or "0 %", hudFonts.opMeta, bx + blockW, barLabelY,
durCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

local barY = barLabelY + S(20)
R.Rect(bx, barY, blockW, S(4), 0, K.track)

if hpFrac > 0 then
R.Rect(bx, barY, math.max(S(3), math.floor(blockW * hpFrac + 0.5)), S(4), 0, durCol)
end

drawShadowText(durLabel, hudFonts.vehState, bx, barY + S(12), durCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

return true
end

CL.drawOperatorBlock = drawOperatorBlock
CL.drawVoiceModeCenter = drawVoiceModeCenter
CL.drawActiveSpeakers = drawActiveSpeakers
CL.drawVehicleHUD = drawVehicleHUD

