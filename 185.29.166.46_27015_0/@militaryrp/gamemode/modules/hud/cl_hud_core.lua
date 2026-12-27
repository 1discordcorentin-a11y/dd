-- oink.industries
-- lua source: @militaryrp/gamemode/modules/hud/cl_hud_core.lua

local UI = Paradox.UI

ParadoxMRP.HUD = ParadoxMRP.HUD or {}
local HUD = ParadoxMRP.HUD

local function makeTheme(id, currency)
local palette = ParadoxMRP.Palettes.GetFactionPreviewColors(id)
local isRU = id == "russie"
local canvas = palette and palette.canvas

return {
id = id,
canvas = canvas and Color(canvas.r, canvas.g, canvas.b, 255)
or (isRU and Color(17, 21, 16, 255) or Color(16, 20, 25, 255)),
surface = isRU and Color(26, 32, 24, 232) or Color(23, 30, 37, 232),
surface2 = isRU and Color(17, 21, 16, 235) or Color(16, 20, 25, 235),
elevated = isRU and Color(36, 45, 33, 255) or Color(32, 42, 52, 255),
border = isRU and Color(89, 104, 85, 140) or Color(82, 99, 113, 140),
barTrack = isRU and Color(89, 104, 85, 215) or Color(82, 99, 113, 215),
muted = isRU and Color(185, 196, 177, 255) or Color(175, 191, 204, 255),
text = isRU and Color(244, 247, 241, 255) or Color(242, 246, 249, 255),
darkInk = isRU and Color(17, 21, 16, 255) or Color(16, 20, 25, 255),
accent = palette.gold,
accentLight = palette.goldHover,
notifGlass = isRU and Color(17, 21, 16, 235) or Color(16, 20, 25, 235),
notifBorder = isRU and Color(89, 104, 85, 128) or Color(82, 99, 113, 128),
notifIconBg = isRU and Color(20, 26, 18, 205) or Color(17, 24, 32, 205),
notifIconBorder = isRU and Color(89, 104, 85, 96) or Color(82, 99, 113, 96),
selectorActiveSurface = palette.selected,
currency = currency,
}
end

HUD.Themes = {
graphite = makeTheme("graphite", "€"),
france = makeTheme("france", "€"),
russie = makeTheme("russie", "₽"),
}

HUD.Colors = {
text = Color(242, 246, 249, 255),
meta = Color(175, 191, 204, 255),
muted = Color(125, 141, 154, 255),
shadow = Color(0, 0, 0, 191),
shadowSoft = Color(0, 0, 0, 120),
lineSoft = Color(242, 246, 249, 72),
tickMinor = Color(242, 246, 249, 125),
tickMajor = Color(242, 246, 249, 225),
track = Color(82, 99, 113, 215),
keyBg = Color(16, 20, 25, 230),
keyBorder = Color(82, 99, 113, 150),
compassGradTop = Color(16, 20, 25, 224),
compassGradBot = Color(16, 20, 25, 0),
darkInk = Color(16, 20, 25, 255),
veil = Color(16, 20, 25, 222),
lifeHealthy = Color(242, 246, 249, 255),
lifeWarn = Color(255, 202, 100, 255),
lifeCrit = Color(255, 107, 97, 255),
armor = Color(85, 173, 255, 255),
ally = Color(98, 230, 163, 255),
frSector = HUD.Themes.france.accent,
ruSector = HUD.Themes.russie.accent,
contested = Color(222, 197, 139, 255),
neutral = Color(166, 177, 188, 255),
vehGood = Color(98, 230, 163, 255),
vehWarn = Color(255, 202, 100, 255),
vehBad = Color(224, 149, 98, 255),
vehCrit = Color(255, 107, 97, 255),
info = Color(154, 204, 248, 255),
success = Color(87, 220, 171, 255),
warning = Color(255, 202, 100, 255),
danger = Color(255, 107, 97, 255),
notifError = Color(255, 107, 97, 255),
notifMuted = Color(206, 216, 224, 255),
notifShadow = Color(0, 0, 0, 96),
selGold = Color(192, 204, 214, 255),
selGoldBorder = Color(192, 204, 214, 190),
selGoldTint = Color(192, 204, 214, 48),
gaugeOff = Color(82, 99, 113, 130),
gaugeOn = Color(242, 246, 249, 240),
gaugeRed = Color(255, 107, 97, 235),
}

local K = HUD.Colors

local function syncHUDAccentPalette()
local c = UI and UI.Theme and UI.Theme.colors
if not c or not c.gold then return end

K.selGold.r, K.selGold.g, K.selGold.b = c.gold.r, c.gold.g, c.gold.b
K.selGoldBorder.r, K.selGoldBorder.g, K.selGoldBorder.b = c.gold.r, c.gold.g, c.gold.b
K.selGoldTint.r, K.selGoldTint.g, K.selGoldTint.b = c.gold.r, c.gold.g, c.gold.b
K.armor.r, K.armor.g, K.armor.b = c.gold.r, c.gold.g, c.gold.b

if c.line then
K.track.r, K.track.g, K.track.b = c.line.r, c.line.g, c.line.b
end

if c.muted then
K.meta.r, K.meta.g, K.meta.b = c.muted.r, c.muted.g, c.muted.b
end

if c.canvas then
K.compassGradTop.r, K.compassGradTop.g, K.compassGradTop.b = c.canvas.r, c.canvas.g, c.canvas.b
K.compassGradBot.r, K.compassGradBot.g, K.compassGradBot.b = c.canvas.r, c.canvas.g, c.canvas.b
end
end

syncHUDAccentPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:HUDAccentSync", syncHUDAccentPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:HUDThemeSync", syncHUDAccentPalette)

function HUD.GetTheme(ply)
local target = IsValid(ply) and ply or (LocalPlayer and LocalPlayer() or nil)

if IsValid(target) and target.GetChar then
local char = target:GetChar()
local facID = char and char.GetFaction and char:GetFaction() or nil

if isstring(facID) then
local theme = HUD.Themes[string.lower(facID)]
if theme then return theme end
end
end

return HUD.Themes.graphite
end


local SCALE_BARLOW = 1.349
local SCALE_MONO = 1.565
local SCALE_MANROPE = 1.366

local FONT_FILES = {
["Barlow Condensed SemiBold"] = "BarlowCondensed-SemiBold.ttf",
["Barlow Condensed"] = "BarlowCondensed-Bold.ttf",
["JetBrains Mono Medium"] = "JetBrainsMono-Medium.ttf",
["JetBrains Mono"] = "JetBrainsMono-Bold.ttf",
["Manrope Medium"] = "Manrope-Medium.ttf",
["Manrope SemiBold"] = "Manrope-SemiBold.ttf",
["Manrope"] = "Manrope-Regular.ttf",
}

local FONT_DEFS = {
bearing = {"Barlow Condensed SemiBold", 22, 600, SCALE_BARLOW},
cardinal = {"Barlow Condensed SemiBold", 21, 600, SCALE_BARLOW},
deg = {"JetBrains Mono Medium", 19, 500, SCALE_MONO},
dist = {"JetBrains Mono Medium", 16, 500, SCALE_MONO},
sector = {"Barlow Condensed SemiBold", 20, 600, SCALE_BARLOW},
sectorLg = {"Barlow Condensed SemiBold", 32, 600, SCALE_BARLOW},
sectorName = {"Barlow Condensed SemiBold", 20, 600, SCALE_BARLOW},
sectorDist = {"JetBrains Mono Medium", 17, 500, SCALE_MONO},
announce = {"Manrope Medium", 14, 500, SCALE_MANROPE},
announceBody = {"Manrope Medium", 18, 500, SCALE_MANROPE},
announceTag = {"Barlow Condensed SemiBold", 18, 600, SCALE_BARLOW},
opName = {"Barlow Condensed SemiBold", 32, 600, SCALE_BARLOW},
opMeta = {"JetBrains Mono Medium", 14, 500, SCALE_MONO},
opSpecialty = {"Manrope Medium", 16, 500, SCALE_MANROPE},
opReg = {"Manrope Medium", 14, 500, SCALE_MANROPE},
voice = {"Manrope Medium", 15, 500, SCALE_MANROPE},
keycap = {"JetBrains Mono Medium", 13, 500, SCALE_MONO},
wepName = {"Barlow Condensed SemiBold", 22, 600, SCALE_BARLOW},
fireMode = {"JetBrains Mono Medium", 12, 500, SCALE_MONO},
ammoClip = {"Barlow Condensed SemiBold", 22, 600, SCALE_BARLOW},
ammoRes = {"JetBrains Mono Medium", 14, 500, SCALE_MONO},
radioChannel = {"Barlow Condensed SemiBold", 20, 600, SCALE_BARLOW},
radioStatus = {"Barlow Condensed SemiBold", 16, 600, SCALE_BARLOW},
radioSpeaker = {"Manrope Medium", 15, 500, SCALE_MANROPE},
vehName = {"Barlow Condensed SemiBold", 20, 600, SCALE_BARLOW},
vehState = {"Manrope Medium", 13, 500, SCALE_MANROPE},
speedBig = {"Barlow Condensed SemiBold", 38, 600, SCALE_BARLOW},
speedSub = {"JetBrains Mono Medium", 11, 500, SCALE_MONO},
deathBig = {"Barlow Condensed SemiBold", 36, 600, SCALE_BARLOW},
deathTim = {"JetBrains Mono", 20, 700, SCALE_MONO},
notifTitle = {"Barlow Condensed SemiBold", 22, 600, SCALE_BARLOW},
notifMsg = {"Manrope Medium", 16, 500, SCALE_MANROPE},
pickupTitle = {"Barlow Condensed SemiBold", 22, 600, SCALE_BARLOW},
pickupAmmo = {"JetBrains Mono Medium", 15, 500, SCALE_MONO},
selNameBold = {"Manrope SemiBold", 12, 600, SCALE_MANROPE},
}

local hudFonts = {}
local lastFontScale = nil

local SEL_FONT_DEFS = {
title = {"Barlow Condensed", 24, 700, SCALE_BARLOW, 16},
clip = {"JetBrains Mono", 20, 700, SCALE_MONO, 14},
reserve = {"JetBrains Mono Medium", 15, 500, SCALE_MONO, 11},
keyActive = {"JetBrains Mono", 18, 700, SCALE_MONO, 13},
keyIdle = {"JetBrains Mono Medium", 15, 500, SCALE_MONO, 11},
}

local selFonts = {}
local lastSelScaleKey = nil

local function getSelectorScale(sw, sh)
local w = sw or (ScrW and ScrW() or 1920)
local h = sh or (ScrH and ScrH() or 1080)
local fit = math.min(w / 1920, h / 1080)
local uiScale = UI.Scale(1080) / 1080

return math.max(0.5, math.min(uiScale, fit))
end

local function buildSelectorFonts(force, sw, sh)
if not (surface and surface.CreateFont) then return end

local selScale = getSelectorScale(sw, sh)
local scaleKey = math.floor(selScale * 1000 + 0.5)

if not force and lastSelScaleKey == scaleKey then return end

lastSelScaleKey = scaleKey
local isWin = not (system and system.IsWindows) or system.IsWindows()

for key, spec in pairs(SEL_FONT_DEFS) do
local name = "ParadoxMRP.HUD.Sel." .. key
local family = isWin and spec[1] or (FONT_FILES[spec[1]] or spec[1])
local designPx = math.max(spec[5], spec[2] * selScale)
local cellPx = math.max(10, math.floor(designPx * spec[4] + 0.5))
selFonts[key] = name
surface.CreateFont(name, {
font = family,
size = cellPx,
weight = spec[3],
extended = true,
antialias = true,
})
end
end

local function ensureSelectorFonts(sw, sh)
buildSelectorFonts(false, sw, sh)
end

local function buildHUDFonts(force)
if not (surface and surface.CreateFont) then return end

local curScale = UI.Options and UI.Options.scale or 1

if not force and lastFontScale == curScale then return end

lastFontScale = curScale
local S = UI.Scale
local isWin = not (system and system.IsWindows) or system.IsWindows()

for key, spec in pairs(FONT_DEFS) do
local name = "ParadoxMRP.HUD." .. key
local family = isWin and spec[1] or (FONT_FILES[spec[1]] or spec[1])
hudFonts[key] = name
surface.CreateFont(name, {
font = family,
size = math.max(10, S(spec[2] * spec[4])),
weight = spec[3],
extended = true,
antialias = true,
})
end
end

buildHUDFonts(true)
buildSelectorFonts(true)

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:RebuildHUDFonts", function()
buildHUDFonts(false)
buildSelectorFonts(false)
end)

hook.Add("OnScreenSizeChanged", "ParadoxMRP:RebuildHUDFontsResize", function()
buildHUDFonts(false)
buildSelectorFonts(false)
end)


local function loadMat(path)
if not isfunction(Material) then return nil end

return Material(path, "smooth mips")
end

local mats = {
veh = {
car = loadMat("paradox_mrp/hud/veh_car.png"),
tank = loadMat("paradox_mrp/hud/veh_tank.png"),
heli = loadMat("paradox_mrp/hud/veh_heli.png"),
plane = loadMat("paradox_mrp/hud/veh_plane.png"),
},
fire = {
safe = loadMat("paradox_mrp/hud/fire_safe.png"),
semi = loadMat("paradox_mrp/hud/fire_semi.png"),
burst = loadMat("paradox_mrp/hud/fire_burst.png"),
auto = loadMat("paradox_mrp/hud/fire_auto.png"),
manual = loadMat("paradox_mrp/hud/fire_manual.png"),
},
ico = {
health = loadMat("paradox_mrp/hud/ico_health.png"),
armor = loadMat("paradox_mrp/hud/ico_armor.png"),
mic = loadMat("paradox_mrp/hud/ico_mic.png"),
},
}

local WEAPON_ATLAS_SIZE = 2048
local WEAPON_ATLAS_COLS = 8
local WEAPON_ATLAS_CELL_W = 256
local WEAPON_ATLAS_CELL_H = 156
local WEAPON_ATLAS_FRAME_W = 240
local WEAPON_ATLAS_FRAME_H = 114
local WEAPON_ATLAS_PAD_X = 8
local WEAPON_ATLAS_PAD_Y = 21

local weaponAtlasMat = loadMat("paradox_mrp/hud/weapons_atlas.png")

local function buildAtlasUV(idx)
local col = idx % WEAPON_ATLAS_COLS
local row = math.floor(idx / WEAPON_ATLAS_COLS)
local x0 = col * WEAPON_ATLAS_CELL_W + WEAPON_ATLAS_PAD_X
local y0 = row * WEAPON_ATLAS_CELL_H + WEAPON_ATLAS_PAD_Y
local x1 = x0 + WEAPON_ATLAS_FRAME_W
local y1 = y0 + WEAPON_ATLAS_FRAME_H


return {
(x0 - 0.5) / WEAPON_ATLAS_SIZE,
(y0 - 0.5) / WEAPON_ATLAS_SIZE,
(x1 - 0.5) / WEAPON_ATLAS_SIZE,
(y1 - 0.5) / WEAPON_ATLAS_SIZE,
}
end

local WEAPON_ATLAS_INDEX = {
["423gl3"] = 0,
aphone = 1,
aradio = 2,
ch_bitminers_repair_wrench = 3,
ch_bitminers_tablet = 4,
gmod_camera = 5,
gmod_tool = 6,
marnal_at4 = 7,
marnal_medical_bandage = 8,
marnal_medical_defib = 9,
marnal_medical_kit = 10,
marnal_rpg26 = 11,
med_kit = 12,
mrp_computer_tool = 13,
mrp_ctf_tool = 14,
mrp_handcuffs = 15,
mrp_hands = 16,
mrp_npc_tool = 17,
mrp_spawn_tool = 18,
mrp_zipties = 19,
tfa_akm_advnd = 20,
tfa_custom_aug = 21,
tfa_eft_svd = 22,
tfa_ins2_ak103 = 23,
tfa_ins2_ak12 = 24,
tfa_ins2_akalfa = 25,
tfa_ins2_akz = 26,
tfa_ins2_barrett_m98_bravo = 27,
tfa_ins2_cz805 = 28,
tfa_ins2_ddm4v5 = 29,
tfa_ins2_deagle = 30,
tfa_ins2_g28 = 31,
tfa_ins2_g36a1 = 32,
tfa_ins2_glock17 = 33,
tfa_ins2_hk416d = 34,
tfa_ins2_hk_mg36 = 35,
tfa_ins2_m9 = 36,
tfa_ins2_mk12 = 37,
tfa_ins2_moe_akm = 38,
tfa_ins2_mosin_nagant = 39,
tfa_ins2_mr96 = 40,
tfa_ins2_norinco_qbz97 = 41,
tfa_ins2_ots_33_pernach = 42,
tfa_ins2_p320 = 43,
tfa_ins2_panzerfaust3 = 44,
tfa_ins2_pm = 45,
tfa_ins2_remington_m870 = 46,
tfa_ins2_rpg7_scoped = 47,
tfa_ins2_rpk_74m = 48,
tfa_ins2_scarl = 49,
tfa_ins2_sks = 50,
tfa_ins2_sr25_eft = 51,
tfa_ins2_sv98 = 52,
tfa_ins2_thanez_cobra = 53,
tfa_ins2_ultimax100 = 54,
tfa_ins2_ump45 = 55,
tfa_ins2_volk = 56,
tfa_ins2_warface_cheytac_m200 = 57,
tfa_ins2_warface_orsis_t5000 = 58,
tfa_ins2_wpn_akms = 59,
tfa_inss2_hk_mp5a5 = 60,
tfa_inss_asval = 61,
tfa_inss_g36k = 62,
tfa_inss_mk14ebr = 63,
tfa_inss_wpn_m110sass = 64,
tfa_mw_pkm = 65,
tfa_tom_fn_maximi_mk1 = 66,
tfa_tom_fn_minimi_mk1 = 67,
tfa_tom_fn_minimi_mk3 = 68,
tfa_tom_fn_scarh_pr = 69,
tfa_tom_giat_famas_f1 = 70,
tfa_tom_giat_famas_felin = 71,
tfa_tom_giat_famas_inf = 72,
tfa_tom_giat_famas_valorise = 73,
tfa_tom_giat_frf2 = 74,
tfa_tom_glock17_gen5 = 75,
tfa_tom_hk416_fc = 76,
tfa_tom_hk416_fs = 77,
tfa_tom_hk417_dmr = 78,
tfa_tom_pgm_hecate_2 = 79,
weapon_crowbar = 80,
weapon_fists = 81,
weapon_lvsfuelfiller = 82,
weapon_lvsrepair = 83,
weapon_marnal_laser = 84,
weapon_physcannon = 85,
weapon_physgun = 86,
weapon_stunstick = 87,
}

local WEAPON_FALLBACK_ATLAS_INDEX = {
ak = 88,
ar = 89,
carbine = 90,
dmr = 91,
equip = 92,
famas = 93,
grenade = 94,
launcher = 95,
lmg = 96,
melee = 97,
pistol = 98,
revolver = 99,
shotgun = 100,
smg = 101,
sniper = 102,
}

local WEAPON_ICON_ALIASES = {
tfa_ins2_hecateii = "tfa_tom_pgm_hecate_2",
tfa_tom_giat_pamas_g1 = "tfa_ins2_m9",
stunstick = "weapon_stunstick",
mg_ctf_setup = "mrp_ctf_tool",
mrp_gameroom_tool = "mrp_npc_tool",
marnal_at4_2 = "marnal_at4",
}

local WEAPON_CLASS_UVS = {}

for cls, idx in pairs(WEAPON_ATLAS_INDEX) do
WEAPON_CLASS_UVS[cls] = buildAtlasUV(idx)
end

local WEAPON_FALLBACK_UVS = {}

for cat, idx in pairs(WEAPON_FALLBACK_ATLAS_INDEX) do
WEAPON_FALLBACK_UVS[cat] = buildAtlasUV(idx)
end

local function resolveWeaponClassUV(wepClass)
if not isstring(wepClass) or wepClass == "" then return nil end

local cls = string.lower(wepClass)
cls = WEAPON_ICON_ALIASES[cls] or cls

return WEAPON_CLASS_UVS[cls]
end

local function resolveWeaponIconUV(wepClass, fallbackCat)
return resolveWeaponClassUV(wepClass) or WEAPON_FALLBACK_UVS[fallbackCat] or WEAPON_FALLBACK_UVS.equip
end

local function drawWeaponAtlasFit(uv, cx, cy, maxW, maxH, col, shadow)
if not uv or not weaponAtlasMat or weaponAtlasMat:IsError() then return false end

local ratio = math.min(maxW / WEAPON_ATLAS_FRAME_W, maxH / WEAPON_ATLAS_FRAME_H)
local dw = math.max(1, math.floor(WEAPON_ATLAS_FRAME_W * ratio + 0.5))
local dh = math.max(1, math.floor(WEAPON_ATLAS_FRAME_H * ratio + 0.5))
local x = math.floor(cx - dw * 0.5)
local y = math.floor(cy - dh * 0.5)

surface.SetMaterial(weaponAtlasMat)

if shadow ~= false then
surface.SetDrawColor(K.shadow.r, K.shadow.g, K.shadow.b, math.floor((col.a or 255) * 0.75))
surface.DrawTexturedRectUV(x + 1, y + 1, dw, dh, uv[1], uv[2], uv[3], uv[4])
end

surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
surface.DrawTexturedRectUV(x, y, dw, dh, uv[1], uv[2], uv[3], uv[4])

return true
end

local function drawIconMat(mat, x, y, w, h, col, shadow)
if not mat or mat:IsError() then return false end

surface.SetMaterial(mat)

if shadow ~= false then
surface.SetDrawColor(K.shadow.r, K.shadow.g, K.shadow.b, math.floor((col.a or 255) * 0.75))
surface.DrawTexturedRect(x + 1, y + 1, w, h)
end

surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
surface.DrawTexturedRect(x, y, w, h)

return true
end

local function drawIconMatFit(mat, cx, cy, maxW, maxH, col, shadow)
if not mat or mat:IsError() then return false end

local mw = math.max(1, mat:Width() or maxW)
local mh = math.max(1, mat:Height() or maxH)
local ratio = math.min(maxW / mw, maxH / mh)
local dw = math.max(1, math.floor(mw * ratio + 0.5))
local dh = math.max(1, math.floor(mh * ratio + 0.5))

return drawIconMat(mat, math.floor(cx - dw * 0.5), math.floor(cy - dh * 0.5), dw, dh, col, shadow)
end


local hiddenNative = {
CHudHealth = true,
CHudBattery = true,
CHudAmmo = true,
CHudSecondaryAmmo = true,
CHudVoiceStatus = true,
CHudVoiceSelfStatus = true,
CHudHistoryResource = true,
CHudWeaponSelection = true,
}

hook.Add("HUDShouldDraw", "ParadoxMRP:HideNativeHUD", function(name)
if hiddenNative[name] then return false end
end)

hook.Add("HUDDrawTargetID", "ParadoxMRP:HideNativeTargetID", function()
return false
end)

local function hideDefaultVoiceVGUI()
hook.Remove("InitPostEntity", "CreateVoiceVGUI")

if IsValid(g_VoicePanelList) then
g_VoicePanelList:Remove()
g_VoicePanelList = nil
end
end

hideDefaultVoiceVGUI()
hook.Add("InitPostEntity", "ParadoxMRP:HideDefaultVoiceVGUI", hideDefaultVoiceVGUI)
hook.Add("PlayerStartVoice", "ParadoxMRP:HideDefaultVoiceVGUI", function()
if IsValid(g_VoicePanelList) then
g_VoicePanelList:Remove()
g_VoicePanelList = nil
end
end)


local colShadowMain = Color(0, 0, 0, 191)
local colShadowAmbient = Color(0, 0, 0, 108)

local function drawShadowText(text, font, x, y, col, ax, ay)
local a = col.a or 255
colShadowMain.a = math.floor(a * 0.75)
colShadowAmbient.a = math.floor(a * 0.42)
draw.SimpleText(text, font, x + 1, y + 1, colShadowMain, ax, ay)
draw.SimpleText(text, font, x, y + 1, colShadowAmbient, ax, ay)
draw.SimpleText(text, font, x, y, col, ax, ay)
end

local function drawIconGlyphShadow(name, x, y, size, col)

if not (UI.Icon and UI.Icons and (UI.Icons[name] or name == "regiment" or name == "rank")) then return false end

local a = col.a or 255
colShadowMain.a = math.floor(a * 0.75)
UI.Icon(name, x + 1, y + 1, size, colShadowMain)
UI.Icon(name, x, y, size, col)

return true
end


local function indicatorTop()

return ScrW() * 0.5 - UI.Scale(240) < UI.Scale(432) and UI.Scale(144) or UI.Scale(40)
end


local indicatorFonts = {action = hudFonts.bearing, section = hudFonts.announceTag, body = hudFonts.opSpecialty}
local function indicatorWidth(text, role)
surface.SetFont(indicatorFonts[role])
return (surface.GetTextSize(text))
end

local function drawIndicatorText(text, role, x, cy, col)
drawShadowText(text, indicatorFonts[role], x, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawIndicatorTitle(icon, text, cy, col)
local S = UI.Scale
drawIconGlyphShadow(icon, S(32), cy - S(12), S(24), col)
drawIndicatorText(text, "action", S(64), cy, col)
surface.SetDrawColor(255, 255, 255, 82)
surface.DrawRect(S(182), cy - S(8), 1, S(16))
end

local FR_ACCENT_UPPER = {
["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç",
["è"] = "È", ["é"] = "É", ["ê"] = "Ê", ["ë"] = "Ë",
["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
["æ"] = "Æ",
}

local function toUpperFR(value)
if not isstring(value) or value == "" then return "" end

return (string.upper(value):gsub("[\195\197][\128-\191]", FR_ACCENT_UPPER))
end

local function formatOrdinalFR(value)
if not isstring(value) or value == "" then return "" end

return (value:gsub("(%d+)e ", "%1ᵉ "))
end


local GAUGE_TICKS = 32
local gaugeTrig = {}

for i = 0, GAUGE_TICKS do
local deg = 150 + (i / GAUGE_TICKS) * 240
local rad = math.rad(deg)
gaugeTrig[i] = {c = math.cos(rad), s = math.sin(rad), major = i % 4 == 0}
end

local tickQuad = {{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}}

local function drawRadialTick(cx, cy, rInner, rOuter, c, s, halfW, col)
local nx, ny = -s * halfW, c * halfW
local ix, iy = cx + c * rInner, cy + s * rInner
local ox, oy = cx + c * rOuter, cy + s * rOuter
tickQuad[1].x, tickQuad[1].y = ix - nx, iy - ny
tickQuad[2].x, tickQuad[2].y = ox - nx, oy - ny
tickQuad[3].x, tickQuad[3].y = ox + nx, oy + ny
tickQuad[4].x, tickQuad[4].y = ix + nx, iy + ny
draw.NoTexture()
surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
surface.DrawPoly(tickQuad)
end

HUD._cl = {
hudFonts = hudFonts,
selFonts = selFonts,
getSelectorScale = getSelectorScale,
ensureSelectorFonts = ensureSelectorFonts,
mats = mats,
weaponAtlasMat = weaponAtlasMat,
weaponAtlasIndex = WEAPON_ATLAS_INDEX,
weaponFallbackUVs = WEAPON_FALLBACK_UVS,
weaponIconAliases = WEAPON_ICON_ALIASES,
resolveWeaponClassUV = resolveWeaponClassUV,
resolveWeaponIconUV = resolveWeaponIconUV,
GAUGE_TICKS = GAUGE_TICKS,
gaugeTrig = gaugeTrig,
drawIconMat = drawIconMat,
drawIconMatFit = drawIconMatFit,
drawWeaponAtlasFit = drawWeaponAtlasFit,
drawIconGlyphShadow = drawIconGlyphShadow,
drawShadowText = drawShadowText,
indicatorTop = indicatorTop,
indicatorWidth = indicatorWidth,
drawIndicatorText = drawIndicatorText,
drawIndicatorTitle = drawIndicatorTitle,
toUpperFR = toUpperFR,
formatOrdinalFR = formatOrdinalFR,
drawRadialTick = drawRadialTick,
}

