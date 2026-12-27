-- oink.industries
-- lua source: @militaryrp/gamemode/modules/hud/cl_hud_weapons.lua

local UI = Paradox.UI
local R = UI.Renderer
local HUD = ParadoxMRP.HUD
local K = HUD.Colors
local CL = HUD._cl
local hudFonts = CL.hudFonts
local selFonts = CL.selFonts
local getSelectorScale = CL.getSelectorScale
local ensureSelectorFonts = CL.ensureSelectorFonts
local mats = CL.mats
local weaponFallbackUVs = CL.weaponFallbackUVs
local trimNotifTitle = CL.trimNotifTitle
local copyAlpha = CL.copyAlpha
local scrTitle = CL.scrTitle
local scrMsg = CL.scrMsg
local drawIconMat = CL.drawIconMat
local drawWeaponAtlasFit = CL.drawWeaponAtlasFit
local drawShadowText = CL.drawShadowText
local toUpperFR = CL.toUpperFR
local classifyWeaponIcon = CL.classifyWeaponIcon
local resolveFireMode = CL.resolveFireMode
local resolveWeaponClassUV = CL.resolveWeaponClassUV
local resolveWeaponIconUV = CL.resolveWeaponIconUV

local TUBE_CLASSES = {
marnal_at4 = true,
marnal_at4_2 = true,
marnal_rpg26 = true,
}

local NO_FIREMODE_CLASSES = {
marnal_at4 = true,
marnal_at4_2 = true,
marnal_rpg26 = true,
marnal_igla = true,
weapon_marnal_laser = true,
mrp_parachute = true,
}

local function tubeReserve(ply, wep, ammoType)
local cls = wep:GetClass()

if cls == "marnal_at4" or cls == "marnal_at4_2" then return 0 end

if cls == "marnal_rpg26" then
return ply:GetNW2String("MRP.BackTube", "") == cls and 1 or 0
end

return ply:GetAmmoCount(ammoType)
end

local function localizeDisplayName(raw)
if not isstring(raw) or raw == "" then return "" end

if string.sub(raw, 1, 1) == "#" then
local phrase = language.GetPhrase(string.sub(raw, 2))
if isstring(phrase) and phrase ~= "" then return phrase end
end

return raw
end

local function getWeaponDisplayName(wep)
if not IsValid(wep) then return "Arme" end

local raw = wep.GetPrintName and wep:GetPrintName() or wep.PrintName or wep:GetClass()
local name = localizeDisplayName(raw)
if name == "" then name = wep:GetClass() end

return name
end


local MAX_AMMO_SEGMENTS = 30
local NUM_STRINGS = {}
local PADDED_STRINGS = {}

for i = 0, 999 do
local s = tostring(i)
NUM_STRINGS[i] = s
PADDED_STRINGS[i] = i < 10 and ("0" .. s) or s
end

local ammoCache = {
wep = nil,
wepClass = nil,
rawName = nil,
scale = nil,
clip = nil,
reserve = nil,
modeKey = nil,
wepCat = "equip",
iconUV = nil,
displayName = "",
clipStr = "00",
resStr = "/ 0",
resOnlyStr = "0",
clipW = 0,
resW = 0,
nameW = 0,
}

local function formatAmmoNum(n, padded)
if n < 0 then return "—" end

if padded then
return PADDED_STRINGS[n] or tostring(n)
end

return NUM_STRINGS[n] or tostring(n)
end

local function refreshAmmoCache(wep, clip, reserve, blockW, S)
local cls = wep:GetClass() or ""
local rawName = wep.GetPrintName and wep:GetPrintName() or wep.PrintName or cls
local scale = UI.Options and UI.Options.scale or 1
local modeKey = resolveFireMode(wep)
local countsChanged = ammoCache.clip ~= clip or ammoCache.reserve ~= reserve or ammoCache.scale ~= scale
local wepChanged = ammoCache.wep ~= wep or ammoCache.wepClass ~= cls
or ammoCache.rawName ~= rawName or ammoCache.scale ~= scale

ammoCache.modeKey = modeKey

if countsChanged then
ammoCache.clip = clip
ammoCache.reserve = reserve
ammoCache.clipStr = formatAmmoNum(clip, true)
ammoCache.resOnlyStr = formatAmmoNum(reserve, false)
ammoCache.resStr = " / " .. ammoCache.resOnlyStr

surface.SetFont(hudFonts.ammoClip)
ammoCache.clipW = surface.GetTextSize(clip >= 0 and ammoCache.clipStr or ammoCache.resOnlyStr)

if clip >= 0 then
surface.SetFont(hudFonts.ammoRes)
ammoCache.resW = surface.GetTextSize(ammoCache.resStr)
else
ammoCache.resW = 0
end
end

if wepChanged or countsChanged then
ammoCache.wep = wep
ammoCache.wepClass = cls
ammoCache.rawName = rawName
ammoCache.scale = scale
ammoCache.wepCat = classifyWeaponIcon(wep)
ammoCache.iconUV = resolveWeaponIconUV(cls, ammoCache.wepCat)

local counterW = ammoCache.clipW + ammoCache.resW
local maxNameW = math.max(S(72), blockW - counterW - S(42))
local upperName = toUpperFR(getWeaponDisplayName(wep))
ammoCache.displayName = trimNotifTitle(upperName, hudFonts.wepName, maxNameW)

surface.SetFont(hudFonts.wepName)
ammoCache.nameW = surface.GetTextSize(ammoCache.displayName)
end
end

local function drawWeaponAmmo(ply, theme, sw, sh, S)
local wep = ply:GetActiveWeapon()
if not IsValid(wep) then return end

local ammoType = wep:GetPrimaryAmmoType()
if ammoType < 0 then return end

local clip = wep:Clip1()
local reserve = tubeReserve(ply, wep, ammoType)
if clip < 0 and reserve <= 0 then return end

local rightX = sw - S(36)
local bottomY = sh - S(32)
local blockW = S(268)

refreshAmmoCache(wep, clip, reserve, blockW, S)

local maxClip = wep.GetMaxClip1 and wep:GetMaxClip1() or 0
local segCount, filledCount, isLow

if clip >= 0 and maxClip > 0 then
segCount = math.Clamp(maxClip, 1, MAX_AMMO_SEGMENTS)

if clip <= 0 then
filledCount = 0
elseif maxClip <= MAX_AMMO_SEGMENTS then
filledCount = math.min(clip, segCount)
else
filledCount = math.Clamp(math.ceil((clip / maxClip) * segCount), 1, segCount)
end

isLow = clip == 0 or (clip / maxClip) <= 0.20
elseif clip >= 0 then
segCount = math.Clamp(math.max(1, clip), 1, MAX_AMMO_SEGMENTS)
filledCount = math.min(clip, segCount)
isLow = clip == 0
else
segCount = math.Clamp(reserve, 1, MAX_AMMO_SEGMENTS)
filledCount = segCount
isLow = reserve <= 1
end


local segW = math.max(2, S(4))
local segH = S(14)
local segGap = math.max(2, S(4))
local pitch = segW + segGap
local segBarW = segCount * segW + (segCount - 1) * segGap
local segStartX = rightX - segBarW
local segY = bottomY - segH
local filledCol = isLow and K.lifeCrit or theme.accent
local emptyCol = theme.barTrack

for i = 1, segCount do
local sx = segStartX + (i - 1) * pitch
local col = i <= filledCount and filledCol or emptyCol
R.Rect(sx + 1, segY + 1, segW, segH, 0, K.shadowSoft)
R.Rect(sx, segY, segW, segH, 0, col)
end


local row1Y = segY - S(18)
local clipCol = isLow and K.lifeCrit or K.text
local counterLeftX

if clip >= 0 then
drawShadowText(ammoCache.resStr, hudFonts.ammoRes, rightX, row1Y + S(2),
theme.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
local clipRightX = rightX - ammoCache.resW
drawShadowText(ammoCache.clipStr, hudFonts.ammoClip, clipRightX, row1Y,
clipCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
counterLeftX = clipRightX - ammoCache.clipW
else
drawShadowText(ammoCache.resOnlyStr, hudFonts.ammoClip, rightX, row1Y,
clipCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
counterLeftX = rightX - ammoCache.clipW
end

local nameRightX = counterLeftX - S(14)
drawShadowText(ammoCache.displayName, hudFonts.wepName, nameRightX, row1Y,
K.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

local iconW, iconH = S(18), S(14)
local iconX = nameRightX - ammoCache.nameW - S(8) - iconW
local iconY = math.floor(row1Y - iconH * 0.5)
local fireMat = mats.fire[ammoCache.modeKey]

if not drawIconMat(fireMat, iconX, iconY, iconW, iconH, K.text) then
drawWeaponAtlasFit(ammoCache.iconUV or weaponFallbackUVs[ammoCache.wepCat] or weaponFallbackUVs.equip,
iconX + iconW * 0.5, row1Y, iconW, iconH, K.text)
end
end


local pickups = {}
local PICKUP_MAX_VISIBLE = 4
local PICKUP_WIDTH = 380
local PICKUP_HEIGHT_ONE = 88
local PICKUP_HEIGHT_TWO = 114
local PICKUP_MARGIN_R = 36
local PICKUP_GAP_Y = 8
local PICKUP_ZONE_X = 12
local PICKUP_ZONE_Y = 17
local PICKUP_ZONE_W = 114
local PICKUP_ZONE_H = 54
local PICKUP_ICON_SZ = 28
local PICKUP_TEXT_X = 140
local PICKUP_TEXT_W = 224
local PICKUP_TITLE_Y = 16
local PICKUP_TITLE_LINE_H = 26
local PICKUP_SUB_Y_ONE = 46
local PICKUP_SUB_Y_TWO = 72
local PICKUP_DURATION = 3.5
local PICKUP_AMMO_MERGE_WINDOW = 0.80
local PICKUP_FADE_IN = 0.16
local PICKUP_FADE_OUT = 0.18
local PICKUP_SLIDE_X = 16

local COL_PICKUP_WHITE = Color(255, 255, 255, 255)
local scrPickupWhite = Color(255, 255, 255, 255)

local function pickupEaseOut(t)
local inv = 1 - t

return 1 - inv * inv
end

local function wrapPickupName(upperName, font, maxW)
if upperName == "" then return "", "" end

surface.SetFont(font)
if surface.GetTextSize(upperName) <= maxW then return upperName, "" end

local line1 = ""
local line2 = ""
local onSecond = false

for word in string.gmatch(upperName, "%S+") do
if not onSecond then
local cand = line1 == "" and word or (line1 .. " " .. word)

if surface.GetTextSize(cand) <= maxW or line1 == "" then
line1 = cand
else
onSecond = true
line2 = word
end
else
line2 = line2 == "" and word or (line2 .. " " .. word)
end
end

if surface.GetTextSize(line1) > maxW then
line1 = trimNotifTitle(line1, font, maxW)
end

if line2 ~= "" and surface.GetTextSize(line2) > maxW then
line2 = trimNotifTitle(line2, font, maxW)
end

return line1, line2
end

local function refreshPickupLayout(item, S)
local upper = toUpperFR(item.title)
item.line1, item.line2 = wrapPickupName(upper, hudFonts.pickupTitle, S(PICKUP_TEXT_W))
item.hasSecondLine = item.line2 ~= ""
item.height = S(item.hasSecondLine and PICKUP_HEIGHT_TWO or PICKUP_HEIGHT_ONE)
item.scaleRef = UI.Options.scale
end

local function pushPickupCard(title, subtitle, iconKind, iconKey, ammoKey, ammoAmount, iconUV)
local now = SysTime()

if ammoKey then
for i = #pickups, 1, -1 do
local existing = pickups[i]

if existing.ammoKey == ammoKey and existing.expiresAt > now
and (now - existing.lastAmmoAt) <= PICKUP_AMMO_MERGE_WINDOW then
existing.ammoAmount = (existing.ammoAmount or 0) + (ammoAmount or 0)
existing.subtitle = "+" .. existing.ammoAmount .. " munitions"
existing.lastAmmoAt = now
existing.expiresAt = now + PICKUP_DURATION

return existing
end
end
end

local S = UI.Scale
local item = {
title = title,
line1 = "",
line2 = "",
hasSecondLine = false,
height = S(PICKUP_HEIGHT_ONE),
subtitle = subtitle,
isAmmo = ammoKey ~= nil,
iconKind = iconKind,
iconKey = iconKey,
iconUV = iconUV,
ammoKey = ammoKey,
ammoAmount = ammoAmount,
lastAmmoAt = now,
createdAt = now,
expiresAt = now + PICKUP_DURATION,
y = nil,
scaleRef = UI.Options.scale,
}
refreshPickupLayout(item, S)
pickups[#pickups + 1] = item

while #pickups > PICKUP_MAX_VISIBLE do
table.remove(pickups, 1)
end

return item
end

function HUD.PushWeaponPickup(name, cat, subtitle)
if not isstring(name) or name == "" then return end

local iconKey = weaponFallbackUVs[cat] and cat or "equip"
local iconUV = resolveWeaponClassUV(cat)

return pushPickupCard(name, subtitle or "Arme reçue", "wep", iconKey, nil, nil, iconUV)
end

hook.Add("HUDWeaponPickedUp", "ParadoxMRP:WeaponPickup", function(wep)
local ply = LocalPlayer and LocalPlayer() or nil
if not IsValid(ply) or not ply:Alive() or not IsValid(wep) then return true end

local cls = string.lower(wep:GetClass() or "")
if cls == "mrp_hands" or TUBE_CLASSES[cls] then return true end

local name = getWeaponDisplayName(wep)
local iconUV = resolveWeaponClassUV(cls)

if wep.MarnalMedicalTool == true then
if iconUV then
pushPickupCard(name, "Objet reçu", "wep", "equip", nil, nil, iconUV)
else
pushPickupCard(name, "Objet reçu", "ui", "heart")
end

return true
end

pushPickupCard(name, "Arme reçue", "wep", classifyWeaponIcon(wep), nil, nil, iconUV)

return true
end)

hook.Add("HUDItemPickedUp", "ParadoxMRP:ItemPickup", function(itemName)
local ply = LocalPlayer and LocalPlayer() or nil
if not IsValid(ply) or not ply:Alive() or not isstring(itemName) then return true end

local lower = string.lower(itemName)
local name = localizeDisplayName("#" .. itemName)
if name == itemName then name = itemName end

if lower:find("health", 1, true) or lower:find("medkit", 1, true)
or lower:find("bandage", 1, true) or lower:find("medical", 1, true) then
pushPickupCard(name, "Objet reçu", "ui", "heart")
elseif lower:find("battery", 1, true) or lower:find("armor", 1, true) then
pushPickupCard(name, "Objet reçu", "ui", "shield")
else
pushPickupCard(name, "Objet reçu", "ui", "bag")
end

return true
end)

hook.Add("HUDAmmoPickedUp", "ParadoxMRP:AmmoPickup", function(ammoName, amount)
local ply = LocalPlayer and LocalPlayer() or nil
if not IsValid(ply) or not ply:Alive() or not isstring(ammoName) then return true end

local amt = math.max(1, tonumber(amount) or 1)
local name = localizeDisplayName("#" .. ammoName .. "_ammo")
if name == (ammoName .. "_ammo") then name = ammoName end

pushPickupCard(name, "+" .. amt .. " munitions", "ui", "box", ammoName, amt)

return true
end)

hook.Add("HUDDrawPickupHistory", "ParadoxMRP:SuppressDefaultPickup", function()
return true
end)

function HUD.PickupTop(S)
local top = HUD.NotificationTop(S)
if #pickups == 0 then return top end

local gap = S(PICKUP_GAP_Y)

if HUD.HasActiveNotifications and HUD.HasActiveNotifications() then
top = top - gap
end

for i = #pickups, 1, -1 do
local item = pickups[i]
local h = item.height or S(PICKUP_HEIGHT_ONE)
top = top - h

if i > 1 then
top = top - gap
end
end

return top
end

local function drawPickupCard(item, x, y, cardW, theme, alpha, S)
local cardH = item.height

if UI.DrawToastGradient then
UI.DrawToastGradient(x, y, cardW, cardH, alpha)
end

local zoneX = x + S(PICKUP_ZONE_X)
local zoneW = S(PICKUP_ZONE_W)
local zoneH = S(PICKUP_ZONE_H)
local zoneY = item.hasSecondLine and (y + math.floor((cardH - zoneH) * 0.5)) or (y + S(PICKUP_ZONE_Y))
local whiteCol = copyAlpha(scrPickupWhite, COL_PICKUP_WHITE, alpha)

if item.iconKind == "wep" then
local uv = item.iconUV or weaponFallbackUVs[item.iconKey] or weaponFallbackUVs.equip
drawWeaponAtlasFit(uv, zoneX + zoneW * 0.5, zoneY + zoneH * 0.5, zoneW, zoneH, whiteCol, false)
elseif UI.Icon and UI.Icons and UI.Icons[item.iconKey] then
local iconSz = S(PICKUP_ICON_SZ)
local ix = zoneX + math.floor((zoneW - iconSz) * 0.5)
local iy = zoneY + math.floor((zoneH - iconSz) * 0.5)
UI.Icon(item.iconKey, ix, iy, iconSz, whiteCol)
end

local tx = x + S(PICKUP_TEXT_X)
local titleCol = copyAlpha(scrTitle, theme.text or K.text, alpha)

draw.SimpleText(item.line1, hudFonts.pickupTitle, tx, y + S(PICKUP_TITLE_Y),
titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

if item.hasSecondLine then
draw.SimpleText(item.line2, hudFonts.pickupTitle, tx, y + S(PICKUP_TITLE_Y + PICKUP_TITLE_LINE_H),
titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local subY = y + S(item.hasSecondLine and PICKUP_SUB_Y_TWO or PICKUP_SUB_Y_ONE)

if item.isAmmo then
draw.SimpleText(item.subtitle, hudFonts.pickupAmmo or hudFonts.ammoRes, tx, subY,
titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
else
draw.SimpleText(item.subtitle, hudFonts.notifMsg, tx, subY,
copyAlpha(scrMsg, theme.muted, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
end

local function drawWeaponPickups(ply, theme, sw, _, S)
if #pickups == 0 then return end

if IsValid(ply) then
local activeWep = ply:GetActiveWeapon()
if IsValid(activeWep) and activeWep:GetClass() == "gmod_camera" then return end
end

local now = SysTime()

for i = #pickups, 1, -1 do
if pickups[i].expiresAt <= now then
table.remove(pickups, i)
end
end

if #pickups == 0 then return end

local cardW = S(PICKUP_WIDTH)
local gapY = S(PICKUP_GAP_Y)
local baseX = sw - S(PICKUP_MARGIN_R) - cardW
local notifTop = HUD.NotificationTop(S)
local hasNotifs = HUD.HasActiveNotifications and HUD.HasActiveNotifications() or false
local cursorBottomY = hasNotifs and (notifTop - gapY) or notifTop
local reduced = UI.Options and UI.Options.reducedMotion == true
local slideDist = reduced and 0 or S(PICKUP_SLIDE_X)
local dt = math.min(0.05, RealFrameTime())
local lerpRate = reduced and 1 or math.min(1, dt * 16)

for i = #pickups, 1, -1 do
local item = pickups[i]

if item.scaleRef ~= UI.Options.scale then
refreshPickupLayout(item, S)
end

local cardH = item.height
local targetY = cursorBottomY - cardH
local age = now - item.createdAt
local inFrac = math.Clamp(age / PICKUP_FADE_IN, 0, 1)
local inEase = pickupEaseOut(inFrac)
local rem = item.expiresAt - now
local outAlpha = rem < PICKUP_FADE_OUT and math.Clamp(rem / PICKUP_FADE_OUT, 0, 1) or 1
local alpha = math.min(inEase, outAlpha)

if alpha > 0.01 then
local slideX = slideDist > 0 and math.floor((1 - inEase) * slideDist + 0.5) or 0
local nextY = (item.y == nil or reduced) and targetY or Lerp(lerpRate, item.y, targetY)
item.y = math.abs(nextY - targetY) < 0.5 and targetY or nextY

drawPickupCard(item, math.floor(baseX + slideX + 0.5), math.floor(item.y + 0.5),
cardW, theme, alpha, S)
end

cursorBottomY = targetY - gapY
end
end


local SEL_SLOT_COUNT = 6
local SEL_INITIAL_FLAT = 128
local SEL_MAX_VISIBLE = 6
local SEL_TIMEOUT_CONFIRM = 3.0
local SEL_TIMEOUT_FAST = 1.2
local SEL_ANIM_IN = 0.10
local SEL_ANIM_OUT = 0.13
local SEL_ANIM_CONFIRM = 0.08
local SEL_ANIM_SELECT = 0.075
local SEL_REBUILD_INTERVAL = 0.20

local ACTIVE_ALPHA_MID = 173
local ACTIVE_ALPHA_END = 217
local IDLE_ALPHA_NORM = 178
local IDLE_ALPHA_EDGE = 140
local IDLE_SIL_ALPHA_NORM = 0.68
local IDLE_SIL_ALPHA_EDGE = 0.42
local EDGE_ROW_FADE = 0.42
local IDLE_KEY_BASE_ALPHA = 0.85

local SLOT_NUMS = {"1", "2", "3", "4", "5", "6"}
local SLOT_FALLBACK_ICON = {"ar", "pistol", "melee", "equip", "medical", "equip"}

local PRIMARY_ICON_CATS = {
ar = true,
famas = true,
ak = true,
dmr = true,
carbine = true,
smg = true,
lmg = true,
sniper = true,
shotgun = true,
launcher = true,
}

local SECONDARY_ICON_CATS = {
pistol = true,
revolver = true,
}

local EXACT_SLOT_MAP = {
marnal_at4_2 = 4,
marnal_at4 = 4,
marnal_rpg26 = 4,
marnal_igla = 4,
weapon_marnal_laser = 4,
mrp_parachute = 4,
weapon_physgun = 6,
weapon_physcannon = 6,
gmod_tool = 6,
gmod_camera = 6,
mrp_ctf_tool = 6,
mg_ctf_setup = 6,
mrp_computer_tool = 6,
mrp_npc_tool = 6,
mrp_gameroom_tool = 6,
mrp_spawn_tool = 6,
weapon_lvsrepair = 6,
weapon_lvsfuelfiller = 6,
weapon_keypadchecker = 6,
lockpick = 6,
door_ram = 6,
weaponchecker = 6,
pocket = 6,
ch_bitminers_repair_wrench = 6,
ch_bitminers_tablet = 6,
weapon_ch_atm_card = 6,
keypad_cracker = 6,
med_kit = 5,
marnal_medical_bandage = 5,
marnal_medical_kit = 5,
marnal_medical_defib = 5,
mrp_hands = 4,
aradio = 4,
aphone = 4,
mrp_handcuffs = 4,
mrp_zipties = 4,
keys = 4,
weapon_adv_keys_2 = 4,
arrest_stick = 4,
unarrest_stick = 4,
tbfy_surrendered = 4,
weapon_fists = 3,
weapon_crowbar = 3,
stunstick = 3,
weapon_stunstick = 3,
weapon_r_baton = 3,
}

local fastSwitchCvar = isfunction(GetConVar) and GetConVar("hud_fastswitch") or nil

local selSlots = {{}, {}, {}, {}, {}, {}}
local selSlotCounts = {0, 0, 0, 0, 0, 0}
local selFlatPool = {}
local selFlatCount = 0
local selLastRebuild = 0

for i = 1, SEL_INITIAL_FLAT do
selFlatPool[i] = {slot = 1, index = 1, wep = nil}
end

local selState = {
open = false,
closing = false,
closeStartedAt = 0,
closeDur = SEL_ANIM_OUT,
closeFromAlpha = 1,
slot = 1,
index = 1,
flatIdx = 1,
targetWep = nil,
openedAt = 0,
expiresAt = 0,
needsConfirm = false,
alpha = 0,
selShiftDir = 0,
selShiftAt = 0,
}

local selLayout = {
sw = 0,
sh = 0,
scaleKey = 0,
radioBottom = -1,
pickupTop = -1,
notifTop = -1,
flatCount = -1,
scale = 1,
x = 0,
y = 354,
maxVisible = SEL_MAX_VISIBLE,
railW = 384,
activeH = 92,
activeMidW = 123,
idleOffsetX = 208,
idleW = 176,
idleH = 46,
silX = 40,
silY = 15,
silW = 156,
silH = 62,
idleSilCx = 275,
idleSilW = 84,
idleSilH = 30,
textX = 212,
textMaxW = 112,
titleY = 18,
clipY = 49,
resY = 52,
fireY = 53,
fireW = 22,
fireH = 17,
fireGap = 28,
resGap = 4,
keyX = 344,
slidePx = 8,
nudgePx = 6,
}

local COL_PURE_WHITE = Color(255, 255, 255, 255)
local SEL_SCR = {
grad0 = Color(0, 0, 0, 0),
grad1 = Color(0, 0, 0, 0),
grad2 = Color(0, 0, 0, 0),
white = Color(255, 255, 255, 255),
text = Color(242, 246, 249, 255),
muted = Color(175, 191, 204, 255),
accent = Color(85, 173, 255, 255),
crit = Color(255, 107, 97, 255),
}

local function scalePx(px, scale)
return math.floor(px * scale + 0.5)
end

local function easeOutQuad(t)
local inv = 1 - t

return 1 - inv * inv
end

local function easeInQuad(t)
return t * t
end

local function isFastSwitch()
return fastSwitchCvar and fastSwitchCvar:GetBool() or false
end

local function isMenuBlockingSelector(activeWep)
if vgui and vgui.CursorVisible and vgui.CursorVisible() then return true end
if gui and gui.IsGameUIVisible and gui.IsGameUIVisible() then return true end

local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl
if charUI and IsValid(charUI.overlay) then return true end

local board = ParadoxMRP.Scoreboard and ParadoxMRP.Scoreboard._cl
if board and IsValid(board.rootOverlay) then return true end

if ParadoxMRP.F4 and ParadoxMRP.F4.IsOpen and ParadoxMRP.F4.IsOpen() then return true end
if ParadoxMRP.Computer and ParadoxMRP.Computer.IsOpen and ParadoxMRP.Computer.IsOpen() then return true end
if ParadoxMRP.CarDealer and ParadoxMRP.CarDealer.IsOpen and ParadoxMRP.CarDealer.IsOpen() then return true end

if IsValid(activeWep) and activeWep.GetInspectingProgress and activeWep:GetInspectingProgress() > 0.05 then
return true
end

return false
end

local function hasMedicalKeyword(cls)
return cls:find("medkit", 1, true) or cls:find("medical", 1, true)
or cls:find("bandage", 1, true) or cls:find("defib", 1, true)
or cls:find("syringe", 1, true) or cls:find("morphine", 1, true)
or cls:find("tourniquet", 1, true) or cls:find("med_", 1, true)
or cls:find("heal", 1, true)
end

local function hasToolKeyword(cls)
return cls:find("physgun", 1, true) or cls:find("tool", 1, true)
or cls:find("camera", 1, true) or cls:find("wrench", 1, true)
or cls:find("repair", 1, true) or cls:find("cracker", 1, true)
or cls:find("lockpick", 1, true) or cls:find("builder", 1, true)
or cls:find("checker", 1, true)
end

local function hasEquipKeyword(cls)
return cls:find("radio", 1, true) or cls:find("phone", 1, true)
or cls:find("cuff", 1, true) or cls:find("ziptie", 1, true)
or cls:find("binoc", 1, true) or cls:find("c4", 1, true)
or cls:find("mine", 1, true) or cls:find("deton", 1, true)
or cls:find("slam", 1, true) or cls:find("shield", 1, true)
end

local function classifyWeaponSlot(wep)
if wep.MarnalMedicalTool == true then return 5 end

local med = ParadoxMRP.Medical
if med and med.IsMedicalWeapon and med.IsMedicalWeapon(wep) then return 5 end

local cls = string.lower(wep:GetClass() or "")
local exact = EXACT_SLOT_MAP[cls]
if exact then return exact end

local armoryWeps = ParadoxMRP.Armory and ParadoxMRP.Armory.Weapons or nil
local armoryItem = armoryWeps and armoryWeps[cls] or nil

if armoryItem then
if armoryItem.category == "medical" then return 5 end
if armoryItem.slot == "primary" or armoryItem.slot == "special" then return 1 end
if armoryItem.slot == "secondary" then return 2 end
if armoryItem.slot == "melee" then return 3 end
end

local iconCat = wep._hudCat or classifyWeaponIcon(wep)
wep._hudCat = iconCat

if hasMedicalKeyword(cls) then return 5 end
if hasToolKeyword(cls) then return 6 end

local hold = string.lower(tostring(wep.GetHoldType and wep:GetHoldType() or wep.HoldType or ""))

if iconCat == "melee" or hold == "melee" or hold == "melee2" or hold == "knife" or hold == "fist"
or cls:find("fists", 1, true) or cls:find("hands", 1, true) or cls:find("couteau", 1, true) then
return 3
end

if iconCat == "grenade" or hasEquipKeyword(cls) then return 4 end
if armoryItem and armoryItem.slot == "utility" then return 4 end
if SECONDARY_ICON_CATS[iconCat] then return 2 end
if PRIMARY_ICON_CATS[iconCat] then return 1 end

local rawSlot = tonumber(wep.GetSlot and wep:GetSlot() or wep.Slot) or 0
local ammoType = wep.GetPrimaryAmmoType and wep:GetPrimaryAmmoType() or -1
local isFirearm = wep.IsTFAWeapon == true or ammoType >= 0

if isFirearm then
if rawSlot == 1 then return 2 end
if rawSlot == 4 then return 4 end

return 1
end

if rawSlot == 5 or rawSlot == 0 then return 6 end

return 4
end

local function getWeaponSelCache(wep)
local cache = wep._hudSelCache

if not cache or cache.classUV == nil then
local cls = string.lower(wep:GetClass() or "")
local slot = classifyWeaponSlot(wep)
local rawCat = wep._hudCat or classifyWeaponIcon(wep)
wep._hudCat = rawCat

local iconCat = rawCat

if slot == 5 and rawCat == "equip" then
iconCat = "medical"
elseif rawCat == "equip" then
iconCat = SLOT_FALLBACK_ICON[slot] or "equip"
end

cache = {
slot = slot,
wepClass = cls,
iconCat = iconCat,
classUV = resolveWeaponClassUV(cls) or false,
rawName = nil,
titleScaleKey = 0,
titleDisplay = "",
modeKey = nil,
rawFireMode = nil,
isSafety = false,
hasAmmo = false,
ammoType = -2,
ammoClip = -999,
ammoReserve = -999,
ammoMaxClip = -999,
ammoScaleKey = 0,
ammoCritical = false,
clipStr = "00",
resStr = " / 0",
resStrCompact = "/0",
clipW = 0,
resW = 0,
resCompactW = 0,
}
wep._hudSelCache = cache
end

return cache
end

local function compareWeapons(a, b)
local pa = a.GetSlotPos and a:GetSlotPos() or (a.SlotPos or 0)
local pb = b.GetSlotPos and b:GetSlotPos() or (b.SlotPos or 0)
if pa ~= pb then return pa < pb end

return a:EntIndex() < b:EntIndex()
end

local function findWeaponInFlat(wep)
if not IsValid(wep) then return nil end

for i = 1, selFlatCount do
if selFlatPool[i].wep == wep then return i end
end

return nil
end

local function resetWeaponSelector()
selState.open = false
selState.closing = false
selState.needsConfirm = false
selState.expiresAt = 0
selState.alpha = 0
selState.targetWep = nil
selState.selShiftDir = 0
end

local function beginCloseSelector(kind)
local now = SysTime()
selState.open = false
selState.needsConfirm = false
selState.expiresAt = 0

if UI.Options.reducedMotion or selState.alpha <= 0.01 then
resetWeaponSelector()

return
end

selState.closing = true
selState.closeStartedAt = now
selState.closeDur = kind == "confirm" and SEL_ANIM_CONFIRM or SEL_ANIM_OUT
selState.closeFromAlpha = selState.alpha
end

local function closeWeaponSelector()
resetWeaponSelector()
end

local function pushFlatEntry(slotIdx, indexInSlot, wep)
selFlatCount = selFlatCount + 1
local entry = selFlatPool[selFlatCount]

if not entry then
entry = {slot = slotIdx, index = indexInSlot, wep = wep}
selFlatPool[selFlatCount] = entry

return
end

entry.slot = slotIdx
entry.index = indexInSlot
entry.wep = wep
end

local function rebuildWeaponSlots(ply)
selLastRebuild = SysTime()

for s = 1, SEL_SLOT_COUNT do
selSlotCounts[s] = 0
end

selFlatCount = 0

if not IsValid(ply) then
for s = 1, SEL_SLOT_COUNT do
local list = selSlots[s]

for i = 1, #list do
list[i] = nil
end
end

return
end

local weps = ply:GetWeapons()

for i = 1, #weps do
local w = weps[i]

if IsValid(w) then
local cache = getWeaponSelCache(w)
local slotIdx = cache.slot
local nextCount = selSlotCounts[slotIdx] + 1
selSlotCounts[slotIdx] = nextCount
selSlots[slotIdx][nextCount] = w
end
end

for s = 1, SEL_SLOT_COUNT do
local list = selSlots[s]
local count = selSlotCounts[s]

for i = count + 1, #list do
list[i] = nil
end

if count > 1 then
table.sort(list, compareWeapons)
end

for i = 1, count do
pushFlatEntry(s, i, list[i])
end
end
end

local function syncTargetAfterRebuild()
if not selState.open then return end

local target = selState.targetWep

if target ~= nil then
local flatIdx = findWeaponInFlat(target)

if flatIdx then
local entry = selFlatPool[flatIdx]
selState.slot = entry.slot
selState.index = entry.index
selState.flatIdx = flatIdx

return
end

local wasConfirming = selState.needsConfirm
selState.targetWep = nil
beginCloseSelector("cancel")

if wasConfirming then
surface.PlaySound("common/wpn_denyselect.wav")
end

return
end

if selFlatCount == 0 then
beginCloseSelector("cancel")

return
end

selState.flatIdx = math.Clamp(selState.flatIdx, 1, selFlatCount)
local entry = selFlatPool[selState.flatIdx]
selState.slot = entry.slot
selState.index = entry.index
selState.targetWep = entry.wep
end

local function refreshWeaponTitleCache(wep, cache, L)
local rawName = getWeaponDisplayName(wep)
if cache.rawName == rawName and cache.titleScaleKey == L.scaleKey then return end

cache.rawName = rawName
cache.titleScaleKey = L.scaleKey

local titleFont = selFonts.title or hudFonts.wepName
cache.titleDisplay = trimNotifTitle(toUpperFR(rawName), titleFont, L.textMaxW)
end

local function refreshWeaponAmmoCache(ply, wep, cache, L)
local curSafety = wep.IsSafety and wep:IsSafety() == true or false
local curRawMode = wep.GetFireMode and wep:GetFireMode()
or (wep.GetFireModeName and wep:GetFireModeName() or nil)

if cache.modeKey == nil or cache.isSafety ~= curSafety or cache.rawFireMode ~= curRawMode then
cache.isSafety = curSafety
cache.rawFireMode = curRawMode
cache.modeKey = resolveFireMode(wep)
end

local ammoType = wep.GetPrimaryAmmoType and wep:GetPrimaryAmmoType() or -1

if ammoType < 0 then
cache.hasAmmo = false
cache.ammoType = ammoType

return
end

local clip = wep.Clip1 and wep:Clip1() or -1
local reserve = tubeReserve(ply, wep, ammoType)
local maxClip = wep.GetMaxClip1 and wep:GetMaxClip1() or 0

if clip < 0 and reserve <= 0 then
cache.hasAmmo = false
cache.ammoType = ammoType
cache.ammoClip = clip
cache.ammoReserve = reserve

return
end

cache.hasAmmo = true

if cache.ammoType == ammoType and cache.ammoClip == clip and cache.ammoReserve == reserve
and cache.ammoMaxClip == maxClip and cache.ammoScaleKey == L.scaleKey then
return
end

cache.ammoType = ammoType
cache.ammoClip = clip
cache.ammoReserve = reserve
cache.ammoMaxClip = maxClip
cache.ammoScaleKey = L.scaleKey

local clipFont = selFonts.clip or hudFonts.ammoClip
local resFont = selFonts.reserve or hudFonts.ammoRes

if clip >= 0 then
local resNum = formatAmmoNum(reserve, false)
cache.ammoCritical = clip == 0 or (maxClip > 0 and (clip / maxClip) <= 0.20)
cache.clipStr = formatAmmoNum(clip, true)
cache.resStr = " / " .. resNum
cache.resStrCompact = "/" .. resNum

if TUBE_CLASSES[cache.wepClass] then
local total = clip + reserve
cache.clipStr = formatAmmoNum(total, false)
cache.resStr = total > 1 and " tubes" or " tube"
cache.resStrCompact = cache.resStr
end
else
cache.ammoCritical = reserve <= 1
cache.clipStr = formatAmmoNum(reserve, false)
cache.resStr = ""
cache.resStrCompact = ""
end

surface.SetFont(clipFont)
cache.clipW = surface.GetTextSize(cache.clipStr)

if cache.resStr ~= "" then
surface.SetFont(resFont)
cache.resW = surface.GetTextSize(cache.resStr)
cache.resCompactW = surface.GetTextSize(cache.resStrCompact)
else
cache.resW = 0
cache.resCompactW = 0
end
end

local function updateSelectorLayout(sw, sh, S)
ensureSelectorFonts(sw, sh)

local scale = getSelectorScale(sw, sh)
local scaleKey = math.floor(scale * 1000 + 0.5)
local radioBottom = (ParadoxMRP.Radio and ParadoxMRP.Radio.GetHUDBottom)
and ParadoxMRP.Radio.GetHUDBottom(S) or 0
local pickupTop = HUD.PickupTop and HUD.PickupTop(S) or (sh - S(116))
local notifTop = HUD.NotificationTop and HUD.NotificationTop(S) or (sh - S(116))
local L = selLayout

if L.sw == sw and L.sh == sh and L.scaleKey == scaleKey
and L.radioBottom == radioBottom and L.pickupTop == pickupTop
and L.notifTop == notifTop and L.flatCount == selFlatCount then
return L
end

L.sw = sw
L.sh = sh
L.scaleKey = scaleKey
L.radioBottom = radioBottom
L.pickupTop = pickupTop
L.notifTop = notifTop
L.flatCount = selFlatCount
L.scale = scale

L.railW = scalePx(384, scale)
L.activeH = scalePx(92, scale)
L.activeMidW = math.floor(L.railW * 0.32 + 0.5)
L.idleOffsetX = scalePx(208, scale)
L.idleW = L.railW - L.idleOffsetX
L.idleH = scalePx(46, scale)

L.silX = scalePx(40, scale)
L.silY = scalePx(15, scale)
L.silW = scalePx(156, scale)
L.silH = scalePx(62, scale)
L.idleSilCx = scalePx(275, scale)
L.idleSilW = scalePx(84, scale)
L.idleSilH = scalePx(30, scale)

L.textX = scalePx(212, scale)
L.textMaxW = scalePx(112, scale)
L.titleY = scalePx(18, scale)
L.clipY = scalePx(49, scale)
L.resY = scalePx(52, scale)
L.fireY = scalePx(53, scale)
L.fireW = scalePx(22, scale)
L.fireH = scalePx(17, scale)
L.fireGap = scalePx(28, scale)
L.fireGapMin = L.fireW + math.max(2, scalePx(3, scale))
L.resGap = scalePx(4, scale)
L.resGapMin = math.max(1, scalePx(2, scale))
L.keyX = scalePx(344, scale)
L.ammoMaxRelX = L.keyX - scalePx(14, scale)
L.ammoShiftMax = scalePx(10, scale)
L.slidePx = scalePx(8, scale)
L.nudgePx = math.max(3, scalePx(6, scale))

local pad = scalePx(16, scale)
local minY = math.max(S(136), radioBottom + pad)
local bottomLimit = math.min(pickupTop, notifTop, sh - S(116)) - pad
local availH = math.max(L.activeH, bottomLimit - minY)
local maxVis = math.Clamp(1 + math.floor((availH - L.activeH) / math.max(1, L.idleH)), 1, SEL_MAX_VISIBLE)
local shownCount = math.min(maxVis, math.max(1, selFlatCount))
local totalH = L.activeH + math.max(0, shownCount - 1) * L.idleH

L.maxVisible = maxVis
L.x = sw - L.railW
L.y = math.Clamp(scalePx(354, scale), minY, math.max(minY, bottomLimit - totalH))

return L
end

local function warmSelectedCache(ply, L)
local target = selState.targetWep
if not IsValid(target) then return end

local cache = getWeaponSelCache(target)
refreshWeaponTitleCache(target, cache, L)
refreshWeaponAmmoCache(ply, target, cache, L)
end

local function openWeaponSelectorAt(ply, slot, index, fast, shiftDir)
local now = SysTime()
local wasOpen = selState.open

if not wasOpen and not selState.closing then
selState.openedAt = now
end

if wasOpen and shiftDir and shiftDir ~= 0 then
selState.selShiftDir = shiftDir
selState.selShiftAt = now
else
selState.selShiftDir = 0
end

local list = selSlots[slot]
local target = list and list[index] or nil

selState.open = true
selState.closing = false
selState.slot = slot
selState.index = index
selState.targetWep = target
selState.flatIdx = findWeaponInFlat(target) or 1
selState.needsConfirm = not fast
selState.expiresAt = now + (fast and SEL_TIMEOUT_FAST or SEL_TIMEOUT_CONFIRM)

if fast and IsValid(target) then
input.SelectWeapon(target)
end

if IsValid(ply) then
local L = updateSelectorLayout(ScrW(), ScrH(), UI.Scale)
warmSelectedCache(ply, L)
end

surface.PlaySound("common/wpn_moveselect.wav")
end

local function isPlayerInMedicalArrest(ply)
local med = ParadoxMRP and ParadoxMRP.Medical

return istable(med) and isfunction(med.IsArrest) and med.IsArrest(ply) == true
end

function HUD.OpenWeaponSelector(slot, duration)
local ply = LocalPlayer and LocalPlayer() or nil
if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or isPlayerInMedicalArrest(ply) then return end

local active = ply:GetActiveWeapon()
if isMenuBlockingSelector(active) then return end

rebuildWeaponSlots(ply)
if selFlatCount == 0 then return end

local targetSlot = tonumber(slot)
local targetIdx = 1

if not targetSlot then
local flatIdx = findWeaponInFlat(active)

if flatIdx then
targetSlot = selFlatPool[flatIdx].slot
targetIdx = selFlatPool[flatIdx].index
else
targetSlot = selFlatPool[1].slot
targetIdx = 1
end
else
targetSlot = math.Clamp(targetSlot, 1, SEL_SLOT_COUNT)
targetIdx = 1
end

local target = selSlots[targetSlot][targetIdx]
if not IsValid(target) then return end

local now = SysTime()
selState.open = true
selState.closing = false
selState.slot = targetSlot
selState.index = targetIdx
selState.targetWep = target
selState.flatIdx = findWeaponInFlat(target) or 1
selState.openedAt = now
selState.needsConfirm = true
selState.expiresAt = now + (tonumber(duration) or SEL_TIMEOUT_CONFIRM)

local L = updateSelectorLayout(ScrW(), ScrH(), UI.Scale)
warmSelectedCache(ply, L)
end

hook.Add("PlayerBindPress", "ParadoxMRP:WeaponSelector", function(ply, bind, pressed)
if not pressed or not IsValid(ply) or not ply:Alive() then return end
if not ply.GetChar or not ply:GetChar() then return end
if ply:InVehicle() then return end

if isPlayerInMedicalArrest(ply) then
if selState.open or selState.closing then
resetWeaponSelector()
end

if bind == "invnext" or bind == "invprev" or string.match(bind, "^slot([1-6])$") then
return true
end

return
end

local activeWep = ply:GetActiveWeapon()

if isMenuBlockingSelector(activeWep) then
if selState.open or selState.closing then
resetWeaponSelector()
end

return
end

local activeCls = IsValid(activeWep) and activeWep:GetClass() or ""

if selState.open and selState.needsConfirm then
if bind == "+attack" then
local intendedWep = selState.targetWep
rebuildWeaponSlots(ply)

if IsValid(intendedWep) and findWeaponInFlat(intendedWep) ~= nil then
input.SelectWeapon(intendedWep)
surface.PlaySound("common/wpn_select.wav")
beginCloseSelector("confirm")
else
surface.PlaySound("common/wpn_denyselect.wav")
beginCloseSelector("cancel")
end

return true
elseif bind == "+attack2" then
surface.PlaySound("common/wpn_denyselect.wav")
beginCloseSelector("cancel")

return true
end
end

if bind == "invnext" or bind == "invprev" then
if ply:KeyDown(IN_ATTACK) and (activeCls == "weapon_physgun" or activeCls == "gmod_camera") then
return
end

if IsValid(activeWep) and activeWep.ShouldCaptureWheel and activeWep:ShouldCaptureWheel() then
return
end

if activeCls == "mrp_ctf_tool" and ply:KeyDown(IN_SPEED) then
return
end
end

local forceFast = isFastSwitch() or activeCls == "gmod_camera"
local slotNum = string.match(bind, "^slot([1-6])$")

if slotNum then
local targetSlot = tonumber(slotNum)
rebuildWeaponSlots(ply)
local count = selSlotCounts[targetSlot]

if count == 0 then
surface.PlaySound("common/wpn_denyselect.wav")

return true
end

local nextIdx = 1
local dir = 0

if selState.open and selState.slot == targetSlot then
nextIdx = (selState.index % count) + 1
dir = 1
else
local activeIdx = findWeaponInFlat(activeWep)

if activeIdx and selFlatPool[activeIdx].slot == targetSlot and forceFast and count > 1 then
nextIdx = (selFlatPool[activeIdx].index % count) + 1
dir = 1
end
end

openWeaponSelectorAt(ply, targetSlot, nextIdx, forceFast, dir)

return true
end

if bind == "invnext" or bind == "invprev" then
rebuildWeaponSlots(ply)
if selFlatCount == 0 then return true end

local curFlatIdx

if selState.open then
curFlatIdx = findWeaponInFlat(selState.targetWep)
end

if not curFlatIdx then
curFlatIdx = findWeaponInFlat(activeWep) or 1
end

local step = bind == "invnext" and 1 or -1
local nextFlatIdx = ((curFlatIdx - 1 + step) % selFlatCount) + 1
local entry = selFlatPool[nextFlatIdx]
openWeaponSelectorAt(ply, entry.slot, entry.index, forceFast, step)

return true
end
end, HOOK_LOW)

local function thinkWeaponSelector()
if not selState.open and not selState.closing then return end

local ply = LocalPlayer and LocalPlayer() or nil

if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or isPlayerInMedicalArrest(ply) then
resetWeaponSelector()

return
end

local activeWep = ply:GetActiveWeapon()

if isMenuBlockingSelector(activeWep) or (IsValid(activeWep) and activeWep:GetClass() == "gmod_camera") then
resetWeaponSelector()

return
end

local now = SysTime()

if selState.open and now >= selState.expiresAt then
beginCloseSelector("timeout")
end

if selState.closing and (now - selState.closeStartedAt) >= selState.closeDur then
resetWeaponSelector()

return
end

if selState.open then
local targetInvalid = selState.targetWep ~= nil and not IsValid(selState.targetWep)

if targetInvalid or (now - selLastRebuild) >= SEL_REBUILD_INTERVAL then
rebuildWeaponSlots(ply)
syncTargetAfterRebuild()

if not selState.open and not selState.closing then return end
end
end

local L = updateSelectorLayout(ScrW(), ScrH(), UI.Scale)
warmSelectedCache(ply, L)
end

hook.Add("Think", "ParadoxMRP:WeaponSelectorThink", thinkWeaponSelector)

local function drawMedicalCross(cx, cy, maxW, maxH, col)
local sz = math.max(12, math.floor(math.min(maxW, maxH) * 0.72 + 0.5))
local arm = math.max(4, math.floor(sz * 0.34 + 0.5))
local hx = math.floor(cx - sz * 0.5 + 0.5)
local hy = math.floor(cy - arm * 0.5 + 0.5)
local vx = math.floor(cx - arm * 0.5 + 0.5)
local vy = math.floor(cy - sz * 0.5 + 0.5)

R.Rect(hx, hy, sz, arm, 0, col)
R.Rect(vx, vy, arm, sz, 0, col)
end

local function drawWeaponSilhouette(cache, cx, cy, maxW, maxH, col)
if cache.classUV and drawWeaponAtlasFit(cache.classUV, cx, cy, maxW, maxH, col, false) then
return
end

if cache.iconCat == "medical" then
drawMedicalCross(cx, cy, maxW, maxH, col)

return
end

local uv = weaponFallbackUVs[cache.iconCat] or weaponFallbackUVs.equip
drawWeaponAtlasFit(uv, cx, cy, maxW, maxH, col, false)
end

local function setCanvasGrad(dst, canvas, alphaByte)
dst.r = canvas.r
dst.g = canvas.g
dst.b = canvas.b
dst.a = alphaByte

return dst
end

local function drawActiveRailRow(rx, rowY, entry, L, theme, alpha)
local wep = entry.wep
local cache = getWeaponSelCache(wep)

if cache.rawName == nil then
refreshWeaponTitleCache(wep, cache, L)
end


local canvas = theme.canvas
local g0 = setCanvasGrad(SEL_SCR.grad0, canvas, 0)
local g1 = setCanvasGrad(SEL_SCR.grad1, canvas, math.floor(ACTIVE_ALPHA_MID * alpha + 0.5))
local g2 = setCanvasGrad(SEL_SCR.grad2, canvas, math.floor(ACTIVE_ALPHA_END * alpha + 0.5))

R.Gradient(rx, rowY, L.activeMidW, L.activeH, 0, g0, g1, false)
R.Gradient(rx + L.activeMidW, rowY, L.railW - L.activeMidW, L.activeH, 0, g1, g2, false)


local silCol = copyAlpha(SEL_SCR.white, COL_PURE_WHITE, alpha)
drawWeaponSilhouette(cache,
rx + L.silX + L.silW * 0.5,
rowY + L.silY + L.silH * 0.5,
L.silW, L.silH, silCol)


local textX = rx + L.textX
local titleFont = selFonts.title or hudFonts.wepName
local textCol = copyAlpha(SEL_SCR.text, theme.text or K.text, alpha)

if cache.hasAmmo then
drawShadowText(cache.titleDisplay, titleFont, textX, rowY + L.titleY,
textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

local fireMat = not NO_FIREMODE_CLASSES[cache.wepClass] and cache.ammoClip >= 0
and mats.fire[cache.modeKey] or nil
local hasFireMat = fireMat ~= nil and not fireMat:IsError()
local ammoX = textX
local fireGap = L.fireGap
local resGap = L.resGap
local resStr = cache.resStr
local resW = cache.resW
local maxRightX = rx + L.ammoMaxRelX
local lineW = (hasFireMat and fireGap or 0) + cache.clipW
+ (cache.ammoClip >= 0 and (resGap + resW) or 0)
local over = (ammoX + lineW) - maxRightX

if over > 0 then
if hasFireMat and fireGap > L.fireGapMin then
local trim = math.min(over, fireGap - L.fireGapMin)
fireGap = fireGap - trim
over = over - trim
end

if over > 0 and cache.ammoClip >= 0 and resGap > L.resGapMin then
local trim = math.min(over, resGap - L.resGapMin)
resGap = resGap - trim
over = over - trim
end

if over > 0 and cache.ammoClip >= 0 and cache.resCompactW < resW then
over = over - (resW - cache.resCompactW)
resStr = cache.resStrCompact
end

if over > 0 then
ammoX = ammoX - math.min(over, L.ammoShiftMax)
end
end

local hasFireIcon = drawIconMat(fireMat, ammoX, rowY + L.fireY, L.fireW, L.fireH, textCol)
local clipX = hasFireIcon and (ammoX + fireGap) or ammoX
local clipCol = cache.ammoCritical
and copyAlpha(SEL_SCR.crit, K.lifeCrit, alpha)
or textCol

drawShadowText(cache.clipStr, selFonts.clip or hudFonts.ammoClip, clipX, rowY + L.clipY,
clipCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

if cache.ammoClip >= 0 then
drawShadowText(resStr, selFonts.reserve or hudFonts.ammoRes,
clipX + cache.clipW + resGap, rowY + L.resY,
copyAlpha(SEL_SCR.muted, theme.muted, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
else
drawShadowText(cache.titleDisplay, titleFont, textX, rowY + L.activeH * 0.5,
textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


drawShadowText(SLOT_NUMS[entry.slot] or "1", selFonts.keyActive or hudFonts.notifTitle,
rx + L.keyX, rowY + L.activeH * 0.5,
copyAlpha(SEL_SCR.accent, theme.accent, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawIdleRailRow(rx, rowY, entry, isEdgeFade, L, theme, alpha)
local rowFade = isEdgeFade and EDGE_ROW_FADE or 1
local gradMax = isEdgeFade and IDLE_ALPHA_EDGE or IDLE_ALPHA_NORM
local canvas = theme.canvas
local g0 = setCanvasGrad(SEL_SCR.grad0, canvas, 0)
local gEnd = setCanvasGrad(SEL_SCR.grad2, canvas, math.floor(gradMax * alpha + 0.5))

R.Gradient(rx + L.idleOffsetX, rowY, L.idleW, L.idleH, 0, g0, gEnd, false)

local cache = getWeaponSelCache(entry.wep)
local silAlpha = (isEdgeFade and IDLE_SIL_ALPHA_EDGE or IDLE_SIL_ALPHA_NORM) * alpha
local silCol = copyAlpha(SEL_SCR.white, COL_PURE_WHITE, silAlpha)

drawWeaponSilhouette(cache,
rx + L.idleSilCx, rowY + L.idleH * 0.5,
L.idleSilW, L.idleSilH, silCol)

local keyAlpha = IDLE_KEY_BASE_ALPHA * rowFade * alpha
drawShadowText(SLOT_NUMS[entry.slot] or "1", selFonts.keyIdle or hudFonts.opMeta,
rx + L.keyX, rowY + L.idleH * 0.5,
copyAlpha(SEL_SCR.muted, theme.muted, keyAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawWeaponSelector(ply, theme, sw, sh, S)
if not selState.open and not selState.closing then return end

local activeWep = ply:GetActiveWeapon()

if ply:InVehicle() or not ply:Alive() or isMenuBlockingSelector(activeWep) then
resetWeaponSelector()

return
end

if selFlatCount == 0 then return end

local now = SysTime()
local alpha = 1
local slideX = 0
local L = updateSelectorLayout(sw, sh, S)

if selState.open then
if UI.Options.reducedMotion then
alpha = 1
slideX = 0
else
local inFrac = math.Clamp((now - selState.openedAt) / SEL_ANIM_IN, 0, 1)
local easedIn = easeOutQuad(inFrac)
alpha = easedIn
slideX = math.floor(L.slidePx * (1 - easedIn) + 0.5)
end
else
local outFrac = math.Clamp((now - selState.closeStartedAt) / selState.closeDur, 0, 1)

if outFrac >= 1 or UI.Options.reducedMotion then
resetWeaponSelector()

return
end

alpha = selState.closeFromAlpha * (1 - easeInQuad(outFrac))
end

selState.alpha = alpha
if alpha <= 0.01 then return end

local nudgeY = 0

if not UI.Options.reducedMotion and selState.selShiftDir ~= 0 then
local elapsed = now - selState.selShiftAt

if elapsed < SEL_ANIM_SELECT then
local remain = 1 - easeOutQuad(math.Clamp(elapsed / SEL_ANIM_SELECT, 0, 1))
nudgeY = math.floor(selState.selShiftDir * L.nudgePx * remain + 0.5)
else
selState.selShiftDir = 0
end
end

local curIdx = math.Clamp(selState.flatIdx, 1, selFlatCount)
local maxVis = L.maxVisible
local startIdx, endIdx

if selFlatCount <= maxVis then
startIdx = 1
endIdx = selFlatCount
else
startIdx = math.Clamp(curIdx - 1, 1, selFlatCount - maxVis + 1)
endIdx = startIdx + maxVis - 1
end

local rx = L.x + slideX
local curY = L.y + nudgeY

for i = startIdx, endIdx do
local entry = selFlatPool[i]

if entry and IsValid(entry.wep) then
if i == curIdx then
drawActiveRailRow(rx, curY, entry, L, theme, alpha)
curY = curY + L.activeH
else
local isEdgeFade = (startIdx > 1 and i == startIdx) or (endIdx < selFlatCount and i == endIdx)
drawIdleRailRow(rx, curY, entry, isEdgeFade, L, theme, alpha)
curY = curY + L.idleH
end
end
end
end

CL.drawWeaponAmmo = drawWeaponAmmo
CL.closeWeaponSelector = closeWeaponSelector
CL.drawWeaponPickups = drawWeaponPickups
CL.drawWeaponSelector = drawWeaponSelector

