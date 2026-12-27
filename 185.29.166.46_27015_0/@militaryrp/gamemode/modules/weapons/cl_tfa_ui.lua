-- oink.industries
-- lua source: @militaryrp/gamemode/modules/weapons/cl_tfa_ui.lua



ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.Weapons = ParadoxMRP.Weapons or {}
ParadoxMRP.Weapons.UI = ParadoxMRP.Weapons.UI or {}

local UI = Paradox.UI
local R = UI.Renderer
local MRPUI = ParadoxMRP.UI
local TFAUI = ParadoxMRP.Weapons.UI

local SCALE_BARLOW = 1.349
local SCALE_MONO = 1.565
local SCALE_MANROPE = 1.366
local BASE_WIDTH = 1920
local BASE_HEIGHT = 1080
local SOURCE_INCHES_TO_METERS = 0.0254
local FALLOFF_RANGE_SCALE = 1.337
local DEFAULT_DEG_TO_ACC = math.pi / 180

local HOVER_LERP_SPEED = 10
local TOOLTIP_DELAY = 0.18
local TOOLTIP_FADE_OUT = 0.1
local FIREMODE_DURATION = 1.8
local FIREMODE_FADE_IN = 0.1
local FIREMODE_FADE_OUT = 0.18
local HINT_CACHE_TTL = 0.5
local MAX_HINT_ROWS = 6

local PALETTES = {
france = {
base = Color(16, 20, 25, 255),
panel = Color(23, 30, 37, 255),
raised = Color(32, 42, 52, 255),
inset = Color(17, 24, 32, 255),
overlay = Color(16, 22, 29, 236),
borderSoft = Color(48, 61, 72, 255),
borderStrong = Color(82, 99, 113, 255),
accent = Color(85, 173, 255, 255),
accentActive = Color(121, 193, 255, 255),
accentTint = Color(25, 51, 74, 255),
accentEdge = Color(52, 104, 144, 255),
text = Color(242, 246, 249, 255),
textSec = Color(175, 191, 204, 255),
textDis = Color(125, 141, 154, 255),
onAccent = Color(16, 20, 25, 255),
},
russie = {
base = Color(17, 21, 16, 255),
panel = Color(26, 32, 24, 255),
raised = Color(36, 45, 33, 255),
inset = Color(20, 26, 18, 255),
overlay = Color(18, 24, 17, 236),
borderSoft = Color(54, 65, 50, 255),
borderStrong = Color(89, 104, 85, 255),
accent = Color(196, 223, 153, 255),
accentActive = Color(179, 215, 124, 255),
accentTint = Color(43, 59, 36, 255),
accentEdge = Color(118, 148, 82, 255),
text = Color(244, 247, 241, 255),
textSec = Color(185, 196, 177, 255),
textDis = Color(137, 150, 129, 255),
onAccent = Color(17, 21, 16, 255),
},
}

local STATUS = {
success = Color(87, 220, 171, 255),
warning = Color(255, 202, 100, 255),
danger = Color(255, 86, 142, 255),
dangerTint = Color(68, 31, 49, 255),
}

local WHITE_MAT = Material("vgui/white")
local MESH_POS = Vector()


local scrA = Color(0, 0, 0, 0)
local scrB = Color(0, 0, 0, 0)
local scrBorder = Color(0, 0, 0, 0)
local scrText = Color(0, 0, 0, 0)
local scrSub = Color(0, 0, 0, 0)
local scrAccent = Color(0, 0, 0, 0)
local scrBar = Color(0, 0, 0, 0)
local scrTrack = Color(0, 0, 0, 0)
local scrIcon = Color(0, 0, 0, 0)
local scrMix = Color(0, 0, 0, 0)

local function setAlpha(dst, src, mul)
dst.r = src.r
dst.g = src.g
dst.b = src.b
dst.a = math.floor((src.a or 255) * mul + 0.5)

return dst
end

local function setAlphaAbs(dst, src, alphaByte)
dst.r = src.r
dst.g = src.g
dst.b = src.b
dst.a = math.Clamp(math.floor(alphaByte + 0.5), 0, 255)

return dst
end

local function lerpColorAlpha(dst, c1, c2, t, alphaByte)
dst.r = math.floor(c1.r + (c2.r - c1.r) * t + 0.5)
dst.g = math.floor(c1.g + (c2.g - c1.g) * t + 0.5)
dst.b = math.floor(c1.b + (c2.b - c1.b) * t + 0.5)
dst.a = math.Clamp(math.floor(alphaByte + 0.5), 0, 255)

return dst
end

local function getPalette(ply)
local hud = ParadoxMRP.HUD

if hud and hud.GetTheme then
local theme = hud.GetTheme(ply)

if theme and theme.id == "russie" then return PALETTES.russie end
end

local palettes = ParadoxMRP.Palettes

if palettes and palettes.GetActiveID and palettes.GetActiveID() == "green" then
return PALETTES.russie
end

return PALETTES.france
end


local FONT_FILES = {
["Barlow Condensed"] = "BarlowCondensed-Bold.ttf",
["Barlow Condensed SemiBold"] = "BarlowCondensed-SemiBold.ttf",
["Manrope Medium"] = "Manrope-Medium.ttf",
["Manrope SemiBold"] = "Manrope-SemiBold.ttf",
["JetBrains Mono Medium"] = "JetBrainsMono-Medium.ttf",
}

local FONT_DEFS = {
display = {"Barlow Condensed", 60, 700, SCALE_BARLOW},
displaySm = {"Barlow Condensed", 44, 700, SCALE_BARLOW},
heading = {"Barlow Condensed SemiBold", 26, 600, SCALE_BARLOW},
alert = {"Barlow Condensed", 26, 700, SCALE_BARLOW},
action = {"Barlow Condensed SemiBold", 22, 600, SCALE_BARLOW},
bodyLg = {"Manrope Medium", 18, 500, SCALE_MANROPE},
body = {"Manrope Medium", 16, 500, SCALE_MANROPE},
bodyStrong = {"Manrope SemiBold", 16, 600, SCALE_MANROPE},
caption = {"Manrope Medium", 15, 500, SCALE_MANROPE},
data = {"JetBrains Mono Medium", 16, 500, SCALE_MONO},
meta = {"JetBrains Mono Medium", 14, 500, SCALE_MONO},
key = {"JetBrains Mono Medium", 16, 500, SCALE_MONO},
keySm = {"JetBrains Mono Medium", 13, 500, SCALE_MONO},
}

local uiFonts = {}
local layoutScale = 1
local lastBuiltScale = nil
local lastBuiltW = 0
local lastBuiltH = 0

local function S(px)
return math.floor(px * layoutScale + 0.5)
end

local function refreshLayoutScale(force)
local sw, sh = ScrW(), ScrH()
local nextScale = math.min(sw / BASE_WIDTH, sh / BASE_HEIGHT)

if not force and lastBuiltScale == nextScale and lastBuiltW == sw and lastBuiltH == sh then
return false
end

layoutScale = nextScale
lastBuiltScale = nextScale
lastBuiltW = sw
lastBuiltH = sh

if not (surface and surface.CreateFont) then return true end

local isWin = not (system and system.IsWindows) or system.IsWindows()

for key, spec in pairs(FONT_DEFS) do
local name = "ParadoxMRP.TFAUI." .. key
local family = isWin and spec[1] or (FONT_FILES[spec[1]] or spec[1])
local pxSize = math.max(12, math.floor(spec[2] * nextScale * spec[4] + 0.5))

uiFonts[key] = name
surface.CreateFont(name, {
font = family,
size = pxSize,
weight = spec[3],
extended = true,
antialias = true,
})
end

return true
end

refreshLayoutScale(true)


local convarCache = {}

local function getCvar(name)
local cv = convarCache[name]

if cv ~= nil then return cv or nil end

cv = isfunction(GetConVar) and GetConVar(name) or nil
convarCache[name] = cv or false

return cv
end

local function getCvarBool(name, defaultVal)
local cv = getCvar(name)

if not cv then return defaultVal end

return cv:GetBool()
end

local function getCvarInt(name, defaultVal)
local cv = getCvar(name)

if not cv then return defaultVal end

return cv:GetInt()
end


local FR_ACCENT_UPPER = {
["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç",
["è"] = "È", ["é"] = "É", ["ê"] = "Ê", ["ë"] = "Ë",
["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
["æ"] = "Æ",
}

local function toUpperFR(text)
if not isstring(text) or text == "" then return "" end

return (string.upper(text):gsub("[\195\197][\128-\191]", FR_ACCENT_UPPER))
end

local function fitText(text, font, maxW)
if not isstring(text) or text == "" then return "" end

if MRPUI and MRPUI.FitText then
return MRPUI.FitText(text, font, maxW)
end

return text
end

local function wrapLines(text, font, maxW, maxLines)
if not isstring(text) or text == "" then return {} end

surface.SetFont(font)

if surface.GetTextSize(text) <= maxW then return {text} end

local lines = {}
local current = ""

for word in string.gmatch(text, "%S+") do
local candidate = current == "" and word or (current .. " " .. word)

if surface.GetTextSize(candidate) <= maxW then
current = candidate
elseif current ~= "" then
lines[#lines + 1] = current
current = word

if maxLines and #lines >= maxLines then return lines end
else
current = word
end
end

if current ~= "" and (not maxLines or #lines < maxLines) then
lines[#lines + 1] = current
end

return lines
end

local KEY_TOKEN_FR = {
["MOUSE1"] = "CLIC G",
["MOUSE2"] = "CLIC D",
["MOUSE3"] = "MOLETTE",
["CLIC G."] = "CLIC G",
["CLIC D."] = "CLIC D",
["LMB"] = "CLIC G",
["RMB"] = "CLIC D",
["MMB"] = "MOLETTE",
["SHIFT"] = "MAJ",
["LSHIFT"] = "MAJ",
["RSHIFT"] = "MAJ",
["CTRL"] = "CTRL",
["LCTRL"] = "CTRL",
["RCTRL"] = "CTRL",
["ALT"] = "ALT",
["LALT"] = "ALT",
["RALT"] = "ALT",
["SPACE"] = "ESPACE",
["ESCAPE"] = "ÉCHAP",
["ENTER"] = "ENTRÉE",
["BACKSPACE"] = "RETOUR",
["MWHEELUP"] = "MOL. +",
["MWHEELDOWN"] = "MOL. -",
}

local function formatKeyToken(raw)
if not isstring(raw) or raw == "" then return nil end

local trimmed = string.Trim(raw)

if trimmed == "" then return nil end

local lower = string.lower(trimmed)

if string.sub(lower, 1, 1) == "+" or string.sub(lower, 1, 8) == "impulse " then
return nil
end

local upper = toUpperFR(trimmed)

return KEY_TOKEN_FR[upper] or upper
end

local function formatBindList(rawStr)
if not isstring(rawStr) or rawStr == "" then return nil end

local parts = {}

for token in string.gmatch(rawStr, "[^+]+") do
local clean = formatKeyToken(token)

if not clean then return nil end

parts[#parts + 1] = clean
end

if #parts == 0 then return nil end

return table.concat(parts, " + ")
end

local function resolveBindKeyLabel(bindCmd, fallback)
if input and isfunction(input.LookupBinding) then
local bound = input.LookupBinding(bindCmd, true) or input.LookupBinding(bindCmd)
local formatted = formatKeyToken(bound)

if formatted then return formatted end
end

return fallback
end

local function resolveInspectKeyLabel()
local customKey = getCvarInt("cl_tfa_keys_customize", 0)

if customKey > 0 and input and isfunction(input.GetKeyName) then
local formatted = formatKeyToken(input.GetKeyName(customKey))

if formatted then return formatted end
end

local svKey = getCvarInt("sv_tfa_cmenu_key", -1)

if svKey > 0 and input and isfunction(input.GetKeyName) then
local formatted = formatKeyToken(input.GetKeyName(svKey))

if formatted then return formatted end
end

return resolveBindKeyLabel("+menu_context", "C")
end


local attMatCache = {}

local function resolveTFAIconMaterial(rawAtt)
if not istable(rawAtt) then return nil end

if rawAtt.Icon == "entities/tfa_qmark.png" then return nil end

if rawAtt.Icon_Cached and TypeID(rawAtt.Icon_Cached) == TYPE_MATERIAL
and not rawAtt.Icon_Cached:IsError() then
return rawAtt.Icon_Cached
end

if isstring(rawAtt.Icon) and rawAtt.Icon ~= ""
and file.Exists("materials/" .. rawAtt.Icon, "GAME") then
local loaded = Material(rawAtt.Icon, "noclamp smooth")

if loaded and not loaded:IsError() then return loaded end
end

return nil
end

local function resolveAttachmentMaterial(wep, attID)
local cached = attMatCache[attID]

if cached ~= nil then return cached or nil end

local mat = nil
local armory = ParadoxMRP.Armory

if armory and isfunction(armory.Thumbnail) then
local thumb = armory.Thumbnail({id = attID})

if thumb and not thumb:IsError() then mat = thumb end
end

if not mat and IsValid(wep) and wep.GetStat then
local override = wep:GetStat("AttachmentIconOverride." .. attID)

if override and TypeID(override) == TYPE_MATERIAL and not override:IsError() then
mat = override
end
end

if not mat and TFA and istable(TFA.Attachments) and istable(TFA.Attachments.Atts) then
mat = resolveTFAIconMaterial(TFA.Attachments.Atts[attID])
end

attMatCache[attID] = mat or false

return mat
end


local function drawKeyCap(x, y, w, h, label, pal, alpha, forceSmall)
R.Rect(x, y, w, h, 0, setAlphaAbs(scrA, pal.inset, 204 * alpha))
R.Outline(x, y, w, h, 0, setAlpha(scrBorder, pal.borderStrong, alpha), 1)
local font = forceSmall and uiFonts.keySm or uiFonts.key
draw.SimpleText(label, font, x + w * 0.5, y + h * 0.5,
setAlpha(scrText, pal.text, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end


local function formatDecimalFR(value)
return (string.format("%.2f°", value):gsub("%.", ","))
end

local function formatSpreadValue(spread)
local degToAcc = (TFA and isnumber(TFA.DegreesToAccuracy) and TFA.DegreesToAccuracy > 0)
and TFA.DegreesToAccuracy or DEFAULT_DEG_TO_ACC

if getCvarBool("cl_tfa_inspect_spreadinmoa", false) then
local moa = math.Round(spread / degToAcc * 60)

return string.format("%d MOA", moa)
end

return formatDecimalFR(spread / degToAcc)
end

local function getSafeStat(wep, path, defaultVal)
if wep.GetStatL then
local val = wep:GetStatL(path, defaultVal)

if val ~= nil then return val end
end

return defaultVal
end

local function getWeaponFireModes(wep)
if not wep then return nil end

local fms = (wep.GetStatL and wep:GetStatL("FireModes")) or wep.FireModes

if not istable(fms) then return nil end

return fms
end

local function hasValidFireModeIndex(wep, fm)
if not isnumber(fm) or fm < 1 then return false end

local fms = getWeaponFireModes(wep)

return fms ~= nil and isstring(fms[fm])
end

local function safeIsSafety(wep)
if not wep or not wep.IsSafety then return false end

local fms = getWeaponFireModes(wep)

if not fms or not isstring(fms[1]) then return false end

return wep:IsSafety() == true
end

local function safeGetFireModeName(wep, firemode, allowFallback)
if not wep then return "" end

local fm = firemode

if fm == nil and wep.GetFireMode then
fm = wep:GetFireMode()
end

if not hasValidFireModeIndex(wep, fm) then
if allowFallback and isstring(wep.FireModeName) and wep.FireModeName ~= "" then
return wep.FireModeName
end

return ""
end

if wep.GetFireModeName then
local name = wep:GetFireModeName(fm)

if isstring(name) then return name end
end

if allowFallback and isstring(wep.FireModeName) and wep.FireModeName ~= "" then
return wep.FireModeName
end

return ""
end

local function buildWeaponFiche(wep, weaponsLib)
local meta = weaponsLib and weaponsLib.GetWeaponMeta and weaponsLib.GetWeaponMeta(wep) or {}
local rawName = isstring(meta.name) and meta.name ~= "" and meta.name
or (wep.GetPrintName and wep:GetPrintName()) or wep.PrintName or wep:GetClass()
local nameUpper = toUpperFR(rawName)
local titleFont = uiFonts.display
local maxNameW = S(388)

surface.SetFont(titleFont)

if surface.GetTextSize(nameUpper) > maxNameW then
titleFont = uiFonts.displaySm
end

local clipSize = tonumber(getSafeStat(wep, "Primary.ClipSize", 0)) or 0
local capacityStr = "—"

if clipSize > 0 then
local canChamber = wep.CanChamber and wep:CanChamber()
local isAkimbo = getSafeStat(wep, "IsAkimbo", false)
local extra = canChamber and (isAkimbo and " + 2" or " + 1") or ""
local unit = (clipSize == 1 and extra == "") and " cartouche" or " cartouches"
capacityStr = clipSize .. extra .. unit
end

local rawFireMode = safeGetFireModeName(wep, nil, true)
local fireModeFR = (weaponsLib and weaponsLib.TranslateFireMode and weaponsLib.TranslateFireMode(rawFireMode))
or rawFireMode

if fireModeFR == "" then fireModeFR = "—" end

local manufacturer = (isstring(meta.manufacturer) and meta.manufacturer ~= "") and meta.manufacturer or "—"
local caliber = (isstring(meta.caliber) and meta.caliber ~= "") and meta.caliber or "—"
local typeLabel = (isstring(meta.typeLabel) and meta.typeLabel ~= "") and meta.typeLabel or "Arme"
local originLabel = (isstring(meta.originLabel) and meta.originLabel ~= "") and meta.originLabel or "Dotation"
local maxValW = S(240)

return {
name = fitText(nameUpper, titleFont, maxNameW),
titleFont = titleFont,
typeLabel = fitText(typeLabel, uiFonts.bodyLg, maxNameW),
originLabel = fitText(originLabel, uiFonts.meta, maxNameW),
rows = {
{label = "Fabricant", value = fitText(manufacturer, uiFonts.body, maxValW)},
{label = "Calibre", value = fitText(caliber, uiFonts.body, maxValW)},
{label = "Capacité", value = fitText(capacityStr, uiFonts.body, maxValW)},
{label = "Mode de tir", value = fitText(fireModeFR, uiFonts.body, maxValW)},
},
}
end

local function buildWeaponStats(wep)
local rows = {}
local canJam = wep.CanBeJammed and wep:CanBeJammed()

if canJam then
local jamFactor = (wep.GetJamFactor and wep:GetJamFactor()) or 0
local pct = math.Clamp(math.Round((1 - jamFactor * 0.01) * 100), 0, 100)
local condKind = pct >= 70 and "success" or (pct >= 30 and "warning" or "danger")
rows[#rows + 1] = {
label = "État",
value = pct .. " %",
frac = pct / 100,
statusKind = condKind,
}
else
rows[#rows + 1] = {
label = "État",
value = "—",
frac = 0,
unavailable = true,
}
end

local worstAcc = tonumber(wep.InspectionVGUI_WorstAccuracy) or 0.045
local hasIron = getSafeStat(wep, "Secondary.IronSightsEnabled", false)
and getSafeStat(wep, "Secondary.DisplayIronSpread", true)
local canBash = wep.BashBase and getSafeStat(wep, "Secondary.CanBash", true) ~= false

if hasIron then
local ironSpread = tonumber(getSafeStat(wep, "Primary.IronAccuracy", 0)) or 0
rows[#rows + 1] = {
label = "Précision visée",
value = formatSpreadValue(ironSpread),
frac = math.Clamp(1 - ironSpread / worstAcc, 0, 1),
}
elseif canBash then
local bashDmg = tonumber(getSafeStat(wep, "Secondary.BashDamage", 0)) or 0
local bestDmg = tonumber(wep.InspectionVGUI_BestDamage) or 100
rows[#rows + 1] = {
label = "Coup de crosse",
value = tostring(math.Round(bashDmg)),
frac = math.Clamp(bashDmg / bestDmg, 0, 1),
}
else
rows[#rows + 1] = {
label = "Précision visée",
value = "—",
frac = 0,
unavailable = true,
}
end

local showHip = getSafeStat(wep, "Secondary.DisplaySpread", true)

if showHip then
local hipSpread = tonumber(getSafeStat(wep, "Primary.Spread", 0)) or 0
rows[#rows + 1] = {
label = "Précision au jugé",
value = formatSpreadValue(hipSpread),
frac = math.Clamp(1 - hipSpread / worstAcc, 0, 1),
}
else
rows[#rows + 1] = {
label = "Précision au jugé",
value = "—",
frac = 0,
unavailable = true,
}
end

local rpm = tonumber(getSafeStat(wep, "Primary.RPM_Displayed", nil) or getSafeStat(wep, "Primary.RPM", 0)) or 0
local bestRPM = tonumber(wep.InspectionVGUI_BestRPM) or 1200

if rpm > 0 then
rows[#rows + 1] = {
label = "Cadence de tir",
value = string.format("%d coups/min", math.Round(rpm)),
frac = math.Clamp(rpm / bestRPM, 0, 1),
}
else
rows[#rows + 1] = {
label = "Cadence de tir",
value = "—",
frac = 0,
unavailable = true,
}
end

local weightEnabled = getCvarBool("sv_tfa_weapon_weight", true)
local moveMult = weightEnabled and (tonumber(getSafeStat(wep, "RegularMoveSpeedMultiplier", 1)) or 1) or 1
local worstMove = tonumber(wep.InspectionVGUI_WorstMove) or 0.8
local moveDenom = math.max(0.01, 1 - worstMove)
rows[#rows + 1] = {
label = "Mobilité",
value = math.Round(moveMult * 100) .. " %",
frac = math.Clamp((moveMult - worstMove) / moveDenom, 0, 1),
}

local dmg = tonumber(getSafeStat(wep, "Primary.Damage", 0)) or 0
local numShots = math.max(1, math.Round(tonumber(getSafeStat(wep, "Primary.NumShots", 1)) or 1))
local bestDmg = tonumber(wep.InspectionVGUI_BestDamage) or 100
local dmgStr = numShots > 1 and (math.Round(dmg) .. " × " .. numShots) or tostring(math.Round(dmg))
local dmgScore = numShots > 1 and (dmg * math.max(1, math.Round(numShots * 0.75))) or dmg
rows[#rows + 1] = {
label = "Dégâts",
value = dmgStr,
frac = math.Clamp(dmgScore / bestDmg, 0, 1),
}

local kickUp = tonumber(getSafeStat(wep, "Primary.KickUp", 0)) or 0
local kickDown = tonumber(getSafeStat(wep, "Primary.KickDown", 0)) or 0
local worstRecoil = math.max(0.01, tonumber(wep.InspectionVGUI_WorstRecoil) or 1)
local stability = math.Clamp(1 - math.abs(kickUp + kickDown) * 0.5 / worstRecoil, 0, 1)
rows[#rows + 1] = {
label = "Stabilité",
value = math.Round(stability * 100) .. " %",
frac = stability,
}

return rows
end

local function hasLeadingSign(text)
local first = string.sub(text, 1, 1)

return first == "+" or first == "-" or string.sub(text, 1, 3) == "−"
end

local function appendEffectEntry(effectRows, entry, innerW, indentW)
if not istable(entry) or not isstring(entry.text) or entry.text == "" then return end

local kind = entry.kind or "="
local text = entry.text
local signed = (kind == "+" or kind == "-") and hasLeadingSign(text)
local prefix = ""
local indented = not signed

if signed then
if string.sub(text, 1, 1) == "-" then
text = "−" .. string.sub(text, 2)
end
else
prefix = kind == "+" and "+" or (kind == "-" and "−" or "•")
end

local wrapWidth = indented and (innerW - indentW) or innerW
local wrapped = wrapLines(text, uiFonts.body, wrapWidth, 2)

for j = 1, #wrapped do
effectRows[#effectRows + 1] = {
kind = kind,
prefix = j == 1 and prefix or "",
indented = indented,
text = wrapped[j],
}
end
end

local function buildTooltipMetrics(name, descList)
local innerW = S(320)
local titleLines = wrapLines(name, uiFonts.action, innerW, 2)
local effectRows = {}
local lineH = S(22)
local rowGap = S(4)
local indentW = S(18)

if istable(descList) then
for i = 1, #descList do
appendEffectEntry(effectRows, descList[i], innerW, indentW)
end
end

local y = S(16) + #titleLines * S(26) + S(4) + S(20) + S(10) + 1 + S(12)

if #effectRows > 0 then
y = y + #effectRows * lineH + (#effectRows - 1) * rowGap + S(12)
end

y = y + 1 + S(10) + S(20) + S(14)

return titleLines, effectRows, y
end

local function collectOrderedAttachmentGroups(wep)
local groups = {}

if not istable(wep.Attachments) then return groups end

for key, group in pairs(wep.Attachments) do
if key ~= "BaseClass" and istable(group) and istable(group.atts) then
groups[#groups + 1] = {
key = key,
order = isnumber(group.order) and group.order or 999,
group = group,
}
end
end

table.sort(groups, function(a, b)
if a.order ~= b.order then return a.order < b.order end

return tostring(a.key) < tostring(b.key)
end)

return groups
end

local function resolveMountedIDInGroup(wep, group)
if isnumber(group.sel) and group.sel > 0 then
local id = group.atts[group.sel]

if isstring(id) and id ~= "" then return id end
end

if wep.IsAttached then
for _, id in pairs(group.atts) do
if isstring(id) and id ~= "" and wep:IsAttached(id) then
return id
end
end
end

return nil
end

local function hasMountedID(mounted, id)
for i = 1, #mounted do
if mounted[i].id == id then return true end
end

return false
end

local function isMountedListDirty(wep, mounted)
if not istable(wep.Attachments) then return #mounted > 0 end

local count = 0

for key, group in pairs(wep.Attachments) do
local id = (key ~= "BaseClass" and istable(group) and istable(group.atts))
and resolveMountedIDInGroup(wep, group) or nil

if id then
count = count + 1

if not hasMountedID(mounted, id) then return true end
end
end

return count ~= #mounted
end

local function buildMountedAttachments(wep, weaponsLib)
local mounted = {}
local groups = collectOrderedAttachmentGroups(wep)
local usedCounts = {}
local seen = {}
local maxCardTextW = S(312)

for i = 1, #groups do
local entry = groups[i]
local slotInfo = weaponsLib and weaponsLib.ResolveSlotInfo
and weaponsLib.ResolveSlotInfo(entry.group, usedCounts)
local attID = resolveMountedIDInGroup(wep, entry.group)

if attID and not seen[attID] then
seen[attID] = true
local info = weaponsLib and weaponsLib.GetAttachmentInfo and weaponsLib.GetAttachmentInfo(attID) or {
id = attID,
name = attID,
slot = "other",
slotLabel = "Accessoire",
desc = {},
icon = "settings",
}
local slotLabel = (slotInfo and slotInfo.label) or info.slotLabel or "Accessoire"
local slotOrder = (slotInfo and slotInfo.order) or 10
local titleLines, effectRows, tipH = buildTooltipMetrics(info.name, info.desc)

mounted[#mounted + 1] = {
id = attID,
name = info.name,
nameFitted = fitText(info.name, uiFonts.action, maxCardTextW),
slotUpper = fitText(toUpperFR(slotLabel), uiFonts.meta, maxCardTextW),
slotOrder = slotOrder,
icon = (slotInfo and slotInfo.icon) or info.icon or "settings",
mat = resolveAttachmentMaterial(wep, attID),
tipTitleLines = titleLines,
tipEffects = effectRows,
tipHeight = tipH,
hoverFrac = 0,
}
end
end

table.sort(mounted, function(a, b)
if a.slotOrder ~= b.slotOrder then return a.slotOrder < b.slotOrder end

return a.name < b.name
end)

return mounted
end

local function buildFalloffData(wep, plotX, plotY, plotW, plotH)
local primary = istable(wep.Primary) and wep.Primary or nil
local lut = primary and istable(primary.RangeFalloffLUTBuilt) and primary.RangeFalloffLUTBuilt or nil
local displayFalloff = getSafeStat(wep, "Primary.DisplayFalloff", true)

if not lut or #lut == 0 or displayFalloff == false then
return {available = false}
end

local valid = {}
local maxRange = 0
local maxMul = 1

for i = 1, #lut do
local entry = lut[i]

if istable(entry) and isnumber(entry[1]) and isnumber(entry[2]) then
valid[#valid + 1] = entry

if entry[1] > maxRange then maxRange = entry[1] end

if entry[2] > maxMul then maxMul = entry[2] end
end
end

if #valid == 0 or maxRange <= 0 then
return {available = false}
end

local range = maxRange * FALLOFF_RANGE_SCALE
local wepDmg = tonumber(getSafeStat(wep, "Primary.Damage", primary.Damage or 0)) or 0
local pts = {}
local normPts = {}
local firstEntry = valid[1]

if firstEntry[1] > 0 then
local ny = math.Clamp(firstEntry[2] / maxMul, 0, 1)
normPts[#normPts + 1] = {nx = 0, mul = firstEntry[2]}
pts[#pts + 1] = {
x = plotX,
y = plotY + math.floor((1 - ny) * plotH + 0.5),
}
end

for i = 1, #valid do
local entry = valid[i]
local nx = math.Clamp(entry[1] / range, 0, 1)
local ny = math.Clamp(entry[2] / maxMul, 0, 1)
normPts[#normPts + 1] = {nx = nx, mul = entry[2]}
pts[#pts + 1] = {
x = plotX + math.floor(nx * plotW + 0.5),
y = plotY + math.floor((1 - ny) * plotH + 0.5),
}
end

local lastEntry = valid[#valid]
local lastNY = math.Clamp(lastEntry[2] / maxMul, 0, 1)
normPts[#normPts + 1] = {nx = 1, mul = lastEntry[2]}
pts[#pts + 1] = {
x = plotX + plotW,
y = plotY + math.floor((1 - lastNY) * plotH + 0.5),
}

local ticks = {}

for step = 0, 4 do
local frac = step * 0.25
local meters = math.Round(range * SOURCE_INCHES_TO_METERS * frac)
ticks[#ticks + 1] = {
frac = frac,
x = plotX + math.floor(plotW * frac + 0.5),
label = meters .. " m",
}
end

return {
available = true,
rangeMeters = range * SOURCE_INCHES_TO_METERS,
maxMul = maxMul,
wepDmg = wepDmg,
pts = pts,
normPts = normPts,
ticks = ticks,
startDmgStr = tostring(math.Round(firstEntry[2] * wepDmg)),
endDmgStr = tostring(math.Round(lastEntry[2] * wepDmg)),
hoverDistM = -1,
hoverDmg = -1,
hoverLabel = "",
}
end

local function computeInspectLayout(sw, sh)
local marginX = S(56)
local cardW = S(428)
local listW = S(392)
local graphW = S(576)
local graphH = S(226)
local statsH = S(364)
local closeH = S(36)
local rightEdge = sw - marginX
local graphX = rightEdge - graphW
local graphY = sh - S(96) - graphH

return {
sw = sw,
sh = sh,
marginX = marginX,
rightEdge = rightEdge,
topRuleY = S(40),
topRuleW = S(64),
topRuleH = math.max(2, S(2)),
ficheX = marginX,
ficheY = S(52),
ficheW = cardW,
ficheH = S(280),
statsX = marginX,
statsY = sh - S(96) - statsH,
statsW = cardW,
statsH = statsH,
listX = rightEdge - listW,
listY = S(52),
listW = listW,
listMaxH = S(424),
attCardH = S(64),
attGap = S(8),
emptyH = S(96),
tipW = S(360),
tipX = rightEdge - listW - S(16) - S(360),
graphX = graphX,
graphY = graphY,
graphW = graphW,
graphH = graphH,
plotX = graphX + S(48),
plotY = graphY + S(72),
plotW = S(480),
plotH = S(102),
closeX = marginX,
closeY = sh - S(40) - closeH,
closeH = closeH,
}
end


local function paintPeripheralVeil(L, pal, alpha)
local sw, sh = L.sw, L.sh

setAlphaAbs(scrA, pal.base, 133 * alpha)
setAlphaAbs(scrB, pal.base, 0)
R.Gradient(0, 0, S(540), sh, 0, scrA, scrB, false)

setAlphaAbs(scrA, pal.base, 107 * alpha)
R.Gradient(sw - S(460), 0, S(460), sh, 0, scrB, scrA, false)

setAlphaAbs(scrA, pal.base, 92 * alpha)
R.Gradient(0, sh - S(280), sw, S(280), 0, scrB, scrA, true)

local ruleCol = setAlphaAbs(scrAccent, pal.accent, 140 * alpha)
R.Rect(L.marginX, L.topRuleY, L.topRuleW, L.topRuleH, 0, ruleCol)
R.Rect(L.rightEdge - L.topRuleW, L.topRuleY, L.topRuleW, L.topRuleH, 0, ruleCol)
end

local function paintWeaponFiche(L, fiche, pal, alpha)
local x, y, w, h = L.ficheX, L.ficheY, L.ficheW, L.ficheH
local padX = S(20)
local ix = x + padX
local iw = w - padX * 2
local barW = math.max(2, S(3))

R.Rect(x, y, w, h, 0, setAlphaAbs(scrA, pal.base, 184 * alpha))
R.Rect(x, y, barW, h, 0, setAlpha(scrAccent, pal.accent, alpha))

local textCol = setAlpha(scrText, pal.text, alpha)
local subCol = setAlpha(scrSub, pal.textSec, alpha)

draw.SimpleText(fiche.name, fiche.titleFont, ix, y + S(16) + S(34),
textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(fiche.typeLabel, uiFonts.bodyLg, ix, y + S(86) + S(13),
textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(fiche.originLabel, uiFonts.meta, ix, y + S(116) + S(10),
setAlpha(scrAccent, pal.accentActive, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

R.Rect(ix, y + S(148), iw, 1, 0, setAlpha(scrBorder, pal.borderStrong, alpha))

local valX = ix + S(148)
local rowStartY = y + S(160)
local rowStep = S(26)

for i = 1, #fiche.rows do
local row = fiche.rows[i]
local cy = rowStartY + (i - 1) * rowStep + S(11)
draw.SimpleText(row.label, uiFonts.body, ix, cy, subCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(row.value, uiFonts.body, valX, cy, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local function paintWeaponStats(L, stats, pal, alpha)
local x, y, w, h = L.statsX, L.statsY, L.statsW, L.statsH
local pad = S(20)
local ix = x + pad
local iw = w - pad * 2
local rowH = S(48)
local barH = math.max(4, S(6))

R.Rect(x, y, w, h, 0, setAlphaAbs(scrA, pal.base, 199 * alpha))

local labelCol = setAlpha(scrSub, pal.textSec, alpha)
local valCol = setAlpha(scrText, pal.text, alpha)
local disCol = setAlpha(scrB, pal.textDis, alpha)
local trackCol = setAlpha(scrTrack, pal.borderSoft, alpha)

for i = 1, #stats do
local row = stats[i]
local rowY = y + pad + (i - 1) * rowH
local textCY = rowY + S(12)
local barY = rowY + S(30)

draw.SimpleText(row.label, uiFonts.body, ix, textCY, labelCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(row.value, uiFonts.data, ix + iw, textCY,
row.unavailable and disCol or valCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

R.Rect(ix, barY, iw, barH, 0, trackCol)

if not row.unavailable and row.frac > 0 then
local fillSrc = row.statusKind and STATUS[row.statusKind] or pal.accent
local fillW = math.max(S(3), math.floor(iw * row.frac + 0.5))
R.Rect(ix, barY, fillW, barH, 0, setAlpha(scrBar, fillSrc, alpha))
end
end
end

local function paintAttachmentThumb(att, tx, ty, sz, pal, alpha)
R.Rect(tx, ty, sz, sz, 0, setAlphaAbs(scrB, pal.inset, 180 * alpha))
R.Outline(tx, ty, sz, sz, 0, setAlphaAbs(scrBorder, pal.borderSoft, 140 * alpha), 1)

if att.mat and not att.mat:IsError() then
local mw = math.max(1, att.mat:Width() or sz)
local mh = math.max(1, att.mat:Height() or sz)
local pad = S(3)
local maxD = math.max(4, sz - pad * 2)
local ratio = math.min(maxD / mw, maxD / mh)
local dw = math.max(1, math.floor(mw * ratio + 0.5))
local dh = math.max(1, math.floor(mh * ratio + 0.5))

surface.SetMaterial(att.mat)
surface.SetDrawColor(255, 255, 255, math.floor(255 * alpha + 0.5))
surface.DrawTexturedRect(
math.floor(tx + (sz - dw) * 0.5),
math.floor(ty + (sz - dh) * 0.5),
dw,
dh
)

return
end

local icoSz = math.max(12, S(20))

if UI.Icon then
UI.Icon(att.icon, tx + math.floor((sz - icoSz) * 0.5), ty + math.floor((sz - icoSz) * 0.5),
icoSz, setAlpha(scrIcon, pal.accent, alpha))
end
end

local function paintAttachmentsList(panel, L, mounted, pal, alpha)
local x, y, w = L.listX, L.listY, L.listW

if #mounted == 0 then
local eh = L.emptyH
R.Rect(x, y, w, eh, 0, setAlphaAbs(scrA, pal.panel, 224 * alpha))
R.Outline(x, y, w, eh, 0, setAlpha(scrBorder, pal.borderSoft, alpha), 1)
draw.SimpleText("Aucun accessoire monté", uiFonts.action, x + S(16), y + S(16) + S(14),
setAlpha(scrText, pal.text, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText("Configuration d’origine · Modifiable à l’armurerie", uiFonts.caption,
x + S(16), y + S(52) + S(10),
setAlpha(scrSub, pal.textSec, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return
end

local cardH = L.attCardH
local gap = L.attGap
local pitch = cardH + gap
local totalH = #mounted * cardH + (#mounted - 1) * gap
local viewH = math.min(totalH, L.listMaxH)
local scrollable = totalH > L.listMaxH

if scrollable then
render.SetScissorRect(x, y, x + w + S(10), y + viewH, true)
end

local thumbSz = S(36)
local barW = math.max(2, S(3))
local scrollY = panel.attScroll or 0

for i = 1, #mounted do
local att = mounted[i]
local cy = y + (i - 1) * pitch - scrollY

if cy + cardH >= y and cy <= y + viewH then
local hv = att.hoverFrac or 0
local bgAlpha = (230 + 15 * hv) * alpha
R.Rect(x, cy, w, cardH, 0, lerpColorAlpha(scrMix, pal.panel, pal.raised, hv, bgAlpha))
R.Outline(x, cy, w, cardH, 0, lerpColorAlpha(scrBorder, pal.borderSoft, pal.borderStrong, hv, 255 * alpha), 1)

if hv > 0.02 then
R.Rect(x, cy, barW, cardH, 0, setAlpha(scrAccent, pal.accent, alpha * hv))
end

paintAttachmentThumb(att, x + S(14), cy + S(14), thumbSz, pal, alpha)

draw.SimpleText(att.slotUpper, uiFonts.meta, x + S(64), cy + S(8) + S(10),
setAlpha(scrSub, pal.textSec, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(att.nameFitted, uiFonts.action, x + S(64), cy + S(28) + S(14),
setAlpha(scrText, pal.text, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

if scrollable then
render.SetScissorRect(0, 0, 0, 0, false)

local trackX = x + w + S(6)
local trackW = math.max(2, S(4))
R.Rect(trackX, y, trackW, viewH, 0, setAlphaAbs(scrTrack, pal.borderSoft, 140 * alpha))

local maxScroll = math.max(1, totalH - viewH)
local gripH = math.max(S(32), math.floor(viewH * (viewH / totalH) + 0.5))
local gripY = y + math.floor((viewH - gripH) * (scrollY / maxScroll) + 0.5)
R.Rect(trackX, gripY, trackW, gripH, 0, setAlpha(scrAccent, pal.accent, alpha))
end
end

local function paintAttachmentTooltip(panel, L, mounted, pal, alpha)
local idx = panel.tipIndex

if not idx or not mounted[idx] then return end

local tipAlpha = (panel.tipAlpha or 0) * alpha

if tipAlpha <= 0.01 then return end

local att = mounted[idx]
local w = L.tipW
local h = att.tipHeight
local x = L.tipX
local pitch = L.attCardH + L.attGap
local cardTop = L.listY + (idx - 1) * pitch - (panel.attScroll or 0)
local maxY = math.min(L.graphY - S(16) - h, L.sh - S(16) - h)
local y = math.Clamp(cardTop, L.listY, math.max(L.listY, maxY))

R.Rect(x, y, w, h, 0, setAlpha(scrA, pal.overlay, tipAlpha))
R.Outline(x, y, w, h, 0, setAlpha(scrBorder, pal.borderStrong, tipAlpha), 1)

local padX = S(20)
local ix = x + padX
local iw = w - padX * 2
local curY = y + S(16)
local titleCol = setAlpha(scrText, pal.text, tipAlpha)

for i = 1, #att.tipTitleLines do
draw.SimpleText(att.tipTitleLines[i], uiFonts.action, ix, curY + S(13),
titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
curY = curY + S(26)
end

curY = curY + S(4)
draw.SimpleText(att.slotUpper, uiFonts.meta, ix, curY + S(10),
setAlpha(scrAccent, pal.accentActive, tipAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
curY = curY + S(30)

local divCol = setAlpha(scrTrack, pal.borderSoft, tipAlpha)
R.Rect(ix, curY, iw, 1, 0, divCol)
curY = curY + 1 + S(12)

if #att.tipEffects > 0 then
local lineH = S(22)
local rowGap = S(4)
local textX = ix + S(18)

for i = 1, #att.tipEffects do
local row = att.tipEffects[i]
local srcCol = row.kind == "+" and STATUS.success
or (row.kind == "-" and STATUS.danger or pal.textSec)
local effCol = setAlpha(scrSub, srcCol, tipAlpha)
local cy = curY + lineH * 0.5

if row.prefix ~= "" then
draw.SimpleText(row.prefix, uiFonts.bodyStrong, ix, cy, effCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local drawX = row.indented and textX or ix
draw.SimpleText(row.text, uiFonts.body, drawX, cy, effCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
curY = curY + lineH + (i < #att.tipEffects and rowGap or 0)
end

curY = curY + S(12)
end

R.Rect(ix, curY, iw, 1, 0, divCol)
curY = curY + 1 + S(10)

draw.SimpleText("Modifiable à l’armurerie", uiFonts.caption, ix, curY + S(10),
setAlpha(scrSub, pal.textSec, tipAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function paintCurveFill(pts, axisY, pal, alpha)
if #pts < 2 then return end

if not (mesh and mesh.Begin and mesh.End and mesh.Position and mesh.Color and mesh.AdvanceVertex) then
return
end

local state = surface.GetPanelPaintState and surface.GetPanelPaintState() or nil
local tx = state and state.translate_x or 0
local ty = state and state.translate_y or 0
local aMul = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
local topA = math.floor(41 * alpha * aMul + 0.5)
local r, g, b = pal.accent.r, pal.accent.g, pal.accent.b

render.SetMaterial(WHITE_MAT)
mesh.Begin(MATERIAL_QUADS, #pts - 1)

for i = 1, #pts - 1 do
local p1 = pts[i]
local p2 = pts[i + 1]

MESH_POS:SetUnpacked(p1.x + tx, p1.y + ty, 0)
mesh.Position(MESH_POS)
mesh.Color(r, g, b, topA)
mesh.AdvanceVertex()

MESH_POS:SetUnpacked(p2.x + tx, p2.y + ty, 0)
mesh.Position(MESH_POS)
mesh.Color(r, g, b, topA)
mesh.AdvanceVertex()

MESH_POS:SetUnpacked(p2.x + tx, axisY + ty, 0)
mesh.Position(MESH_POS)
mesh.Color(r, g, b, 0)
mesh.AdvanceVertex()

MESH_POS:SetUnpacked(p1.x + tx, axisY + ty, 0)
mesh.Position(MESH_POS)
mesh.Color(r, g, b, 0)
mesh.AdvanceVertex()
end

mesh.End()
end

local function sampleFalloffAt(falloff, frac)
local normPts = falloff.normPts

if #normPts == 0 then return 1 end

for i = 1, #normPts - 1 do
local a = normPts[i]
local b = normPts[i + 1]

if frac >= a.nx and frac <= b.nx then
local span = b.nx - a.nx
local t = span > 0.0001 and ((frac - a.nx) / span) or 0

return a.mul + (b.mul - a.mul) * t
end
end

return normPts[#normPts].mul
end

local function paintFalloffHover(L, falloff, pal, alpha, mx, my)
local plotX, plotY, plotW, plotH = L.plotX, L.plotY, L.plotW, L.plotH

if mx < plotX or mx > plotX + plotW or my < plotY or my > plotY + plotH then
return
end

local frac = math.Clamp((mx - plotX) / math.max(1, plotW), 0, 1)
local mul = sampleFalloffAt(falloff, frac)
local ny = math.Clamp(mul / falloff.maxMul, 0, 1)
local cy = plotY + math.floor((1 - ny) * plotH + 0.5)
local distM = math.Round(falloff.rangeMeters * frac)
local dmgVal = math.Round(mul * falloff.wepDmg)

if distM ~= falloff.hoverDistM or dmgVal ~= falloff.hoverDmg then
falloff.hoverDistM = distM
falloff.hoverDmg = dmgVal
falloff.hoverLabel = distM .. " m · " .. dmgVal .. " dég."
end

R.Rect(mx, plotY, 1, plotH, 0, setAlphaAbs(scrBorder, pal.borderStrong, 180 * alpha))

local markSz = math.max(4, S(6))
local half = math.floor(markSz * 0.5)
R.Rect(mx - half, cy - half, markSz, markSz, 0, setAlpha(scrText, pal.text, alpha))

draw.SimpleText(falloff.hoverLabel, uiFonts.data, L.graphX + L.graphW - S(24), L.graphY + S(16) + S(16),
setAlpha(scrAccent, pal.accentActive, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function paintFalloffGraph(L, falloff, pal, alpha, mx, my)
local gx, gy, gw, gh = L.graphX, L.graphY, L.graphW, L.graphH
local plotX, plotY, plotW, plotH = L.plotX, L.plotY, L.plotW, L.plotH

R.Rect(gx, gy, gw, gh, 0, setAlphaAbs(scrA, pal.base, 199 * alpha))
draw.SimpleText("DÉGÂTS SELON LA DISTANCE", uiFonts.heading, gx + S(24), gy + S(16) + S(16),
setAlpha(scrText, pal.text, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if not falloff or not falloff.available then
draw.SimpleText("Données indisponibles", uiFonts.body, plotX + plotW * 0.5, plotY + plotH * 0.5,
setAlpha(scrSub, pal.textDis, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

return
end

local gridCol = setAlphaAbs(scrTrack, pal.borderStrong, 102 * alpha)
local axisCol = setAlphaAbs(scrBorder, pal.borderStrong, 180 * alpha)
local tickCol = setAlpha(scrSub, pal.textSec, alpha)
local axisY = plotY + plotH


R.Rect(plotX, plotY, plotW, 1, 0, gridCol)
R.Rect(plotX, plotY + math.floor(plotH * 0.5), plotW, 1, 0, gridCol)
R.Rect(plotX, axisY, plotW, 1, 0, axisCol)


local labelY = axisY + S(8) + S(11)

for i = 1, #falloff.ticks do
local tick = falloff.ticks[i]
R.Rect(tick.x, plotY, 1, plotH, 0, gridCol)
draw.SimpleText(tick.label, uiFonts.meta, tick.x, labelY,
tickCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

paintCurveFill(falloff.pts, axisY, pal, alpha)


local curveCol = setAlpha(scrAccent, pal.accent, alpha)
surface.SetDrawColor(curveCol.r, curveCol.g, curveCol.b, curveCol.a)

for i = 1, #falloff.pts - 1 do
local p1 = falloff.pts[i]
local p2 = falloff.pts[i + 1]
surface.DrawLine(p1.x, p1.y, p2.x, p2.y)
surface.DrawLine(p1.x, p1.y + 1, p2.x, p2.y + 1)
end

local markSz = math.max(4, S(6))
local half = math.floor(markSz * 0.5)
local first = falloff.pts[1]
local last = falloff.pts[#falloff.pts]
local valCol = setAlpha(scrText, pal.text, alpha)

R.Rect(first.x - half, first.y - half, markSz, markSz, 0, curveCol)
R.Rect(last.x - half, last.y - half, markSz, markSz, 0, curveCol)

local startValY = (first.y - plotY < S(22)) and (first.y + S(16)) or (first.y - S(14))
local endValY = (last.y - plotY < S(22)) and (last.y + S(16)) or (last.y - S(14))

draw.SimpleText(falloff.startDmgStr, uiFonts.data, first.x + S(8), startValY,
valCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(falloff.endDmgStr, uiFonts.data, last.x - S(8), endValY,
valCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

paintFalloffHover(L, falloff, pal, alpha, mx, my)
end

local function paintCloseFooter(L, inspectKey, inspectKeyW, pal, alpha)
local x, y, h = L.closeX, L.closeY, L.closeH
local escW = S(68)
local gap = S(8)

drawKeyCap(x, y, inspectKeyW, h, inspectKey, pal, alpha, false)
drawKeyCap(x + inspectKeyW + gap, y, escW, h, "ÉCHAP", pal, alpha, false)

draw.SimpleText("Fermer l’inspection", uiFonts.body, x + inspectKeyW + gap + escW + S(16), y + h * 0.5,
setAlpha(scrSub, pal.textSec, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end


local inspectPanel = nil

local function rebuildInspectPanelData(panel)
local wep = panel.targetWeapon

if not IsValid(wep) then return end

local sw, sh = ScrW(), ScrH()
refreshLayoutScale(false)
panel:SetSize(sw, sh)

local L = computeInspectLayout(sw, sh)
local weaponsLib = ParadoxMRP.Weapons
local inspectKey = resolveInspectKeyLabel()
surface.SetFont(uiFonts.key)
local kw = surface.GetTextSize(inspectKey)

panel.layout = L
panel.fiche = buildWeaponFiche(wep, weaponsLib)
panel.stats = buildWeaponStats(wep)
panel.mounted = buildMountedAttachments(wep, weaponsLib)
panel.falloff = buildFalloffData(wep, L.plotX, L.plotY, L.plotW, L.plotH)
panel.inspectKey = inspectKey
panel.inspectKeyW = math.max(S(36), kw + S(18))

local totalH = #panel.mounted > 0 and (#panel.mounted * L.attCardH + (#panel.mounted - 1) * L.attGap) or 0
panel.attMaxScroll = math.max(0, totalH - L.listMaxH)
panel.attScroll = math.Clamp(panel.attScroll or 0, 0, panel.attMaxScroll)

panel.lastFireMode = wep.GetFireMode and wep:GetFireMode() or 0
panel.lastJamRound = wep.GetJamFactor and math.Round(wep:GetJamFactor()) or 0
panel.lastMOA = getCvarBool("cl_tfa_inspect_spreadinmoa", false)
panel.dirty = false
end

local function updateHoverAndTooltip(panel, dt, now)
local L = panel.layout
local mounted = panel.mounted

if not L or not mounted or #mounted == 0 then
panel.hoveredIdx = nil
panel.tipAlpha = 0

return
end

local mx, my = gui.MouseX(), gui.MouseY()
local listX, listY, listW = L.listX, L.listY, L.listW
local totalH = #mounted * L.attCardH + (#mounted - 1) * L.attGap
local viewH = math.min(totalH, L.listMaxH)
local pitch = L.attCardH + L.attGap
local scrollY = panel.attScroll or 0
local newHover = nil

if (panel.progress or 0) > 0.2 and mx >= listX and mx <= listX + listW
and my >= listY and my <= listY + viewH then
local relY = my - listY + scrollY
local idx = math.floor(relY / pitch) + 1
local inCardY = relY - (idx - 1) * pitch

if idx >= 1 and idx <= #mounted and inCardY <= L.attCardH then
newHover = idx
end
end

local rate = math.min(1, dt * HOVER_LERP_SPEED)

for i = 1, #mounted do
local target = (i == newHover) and 1 or 0
mounted[i].hoverFrac = math.Approach(mounted[i].hoverFrac or 0, target, rate)
end

if newHover ~= panel.hoveredIdx then
panel.hoveredIdx = newHover
panel.hoverEnteredAt = newHover and now or nil
end

if newHover and panel.hoverEnteredAt and (now - panel.hoverEnteredAt) >= TOOLTIP_DELAY then
panel.tipIndex = newHover
panel.tipAlpha = math.Approach(panel.tipAlpha or 0, 1, dt / 0.1)
else
panel.tipAlpha = math.Approach(panel.tipAlpha or 0, 0, dt / TOOLTIP_FADE_OUT)

if panel.tipAlpha <= 0.001 then
panel.tipIndex = nil
end
end
end

local function checkEscapeClose(panel, wep, now)
local gameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
local customizing = wep.GetCustomizing and wep:GetCustomizing() or false

if gameUIOpen and not panel.wasGameUIOpen and customizing and (now - (panel.closeSentAt or 0)) > 0.25 then
panel.closeSentAt = now

if gui and gui.HideGameUI then
gui.HideGameUI()
gameUIOpen = false
end

if TFA and TFA.INSPECTION_IMPULSE then
RunConsoleCommand("impulse", tostring(TFA.INSPECTION_IMPULSE))
end
end

panel.wasGameUIOpen = gameUIOpen
end

local function createInspectPanel(wep)
if IsValid(inspectPanel) then
inspectPanel:Remove()
end

local panel = vgui.Create("DPanel")
panel:SetName("ParadoxMRPTFAInspect")
panel:SetPos(0, 0)
panel:SetSize(ScrW(), ScrH())
panel:SetKeyboardInputEnabled(false)
panel:SetMouseInputEnabled(false)
panel:SetRenderInScreenshots(not getCvarBool("cl_tfa_inspect_hide_in_screenshots", false))
panel.targetWeapon = wep
panel.progress = wep.GetInspectingProgress and wep:GetInspectingProgress() or 0
panel.attScroll = 0
panel.tipAlpha = 0
panel.wasGameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
panel.dirty = true

rebuildInspectPanelData(panel)

function panel:OnMouseWheeled(delta)
if (self.attMaxScroll or 0) <= 0 then return false end

local L = self.layout
local mx, my = gui.MouseX(), gui.MouseY()

if mx < L.listX or mx > L.listX + L.listW + S(12)
or my < L.listY or my > L.listY + L.listMaxH then
return false
end

local step = L.attCardH + L.attGap
self.attScroll = math.Clamp((self.attScroll or 0) - delta * step, 0, self.attMaxScroll)

return true
end

function panel:Think()
local ply = LocalPlayer and LocalPlayer() or nil

if not IsValid(ply) or not ply:Alive() then
self:Remove()

return
end

local active = ply:GetActiveWeapon()

if not IsValid(active) or active ~= self.targetWeapon or not active.IsTFAWeapon then
self:Remove()

return
end

if getCvarBool("cl_tfa_inspect_hide", false) then
self:Remove()

return
end

local progress = active.GetInspectingProgress and active:GetInspectingProgress() or 0

if progress <= 0.01 then
self:Remove()

return
end

self.progress = math.Clamp(progress, 0, 1)

local drawHud = getCvarBool("cl_drawhud", true)
local wantMouse = drawHud and self.progress > 0.2

if self:IsMouseInputEnabled() ~= wantMouse then
self:SetMouseInputEnabled(wantMouse)
end

local now = SysTime()
checkEscapeClose(self, active, now)

local sw, sh = ScrW(), ScrH()
local fm = active.GetFireMode and active:GetFireMode() or 0
local jamR = active.GetJamFactor and math.Round(active:GetJamFactor()) or 0
local moa = getCvarBool("cl_tfa_inspect_spreadinmoa", false)

if self.dirty or not self.layout or self.layout.sw ~= sw or self.layout.sh ~= sh
or fm ~= self.lastFireMode or jamR ~= self.lastJamRound or moa ~= self.lastMOA then
rebuildInspectPanelData(self)
elseif isMountedListDirty(active, self.mounted) then
rebuildInspectPanelData(self)
end

updateHoverAndTooltip(self, math.min(0.05, RealFrameTime()), now)
end

function panel:Paint()
local alpha = self.progress or 0

if alpha <= 0.01 or not self.layout or not getCvarBool("cl_drawhud", true) then return end

local ply = LocalPlayer and LocalPlayer() or nil
local pal = getPalette(ply)
local L = self.layout
local mx, my = gui.MouseX(), gui.MouseY()

paintPeripheralVeil(L, pal, alpha)
paintWeaponFiche(L, self.fiche, pal, alpha)
paintWeaponStats(L, self.stats, pal, alpha)
paintAttachmentsList(self, L, self.mounted, pal, alpha)
paintFalloffGraph(L, self.falloff, pal, alpha, mx, my)
paintAttachmentTooltip(self, L, self.mounted, pal, alpha)
paintCloseFooter(L, self.inspectKey, self.inspectKeyW, pal, alpha)
end

function panel:OnRemove()
if inspectPanel == self then
inspectPanel = nil
end

if TFA and TFA.INSPECTIONPANEL == self then
TFA.INSPECTIONPANEL = nil
end
end

inspectPanel = panel

if istable(TFA) then
TFA.INSPECTIONPANEL = panel
end

return panel
end

hook.Add("TFA_InspectVGUI_Start", "ParadoxMRP:CustomInspectUI", function(wep)
if getCvarBool("cl_tfa_inspect_hide", false) then
if IsValid(inspectPanel) then inspectPanel:Remove() end

return false
end

if not IsValid(wep) then return false end

if IsValid(inspectPanel) and inspectPanel.targetWeapon == wep then
return false
end

createInspectPanel(wep)

return false
end)


local function blockInspectAttachmentChange(wep)
if IsValid(inspectPanel) and inspectPanel.targetWeapon == wep
and IsValid(wep) and wep.GetCustomizing and wep:GetCustomizing() then
return false
end
end

hook.Add("TFA_PreCanAttach", "ParadoxMRP:ReadOnlyInspectAttach", blockInspectAttachmentChange)
hook.Add("TFA_PreCanDetach", "ParadoxMRP:ReadOnlyInspectDetach", blockInspectAttachmentChange)

local function invalidateInspectPanel()
if IsValid(inspectPanel) then
inspectPanel.dirty = true
end
end

hook.Add("TFA_Attachment_Attached", "ParadoxMRP:RefreshInspectAttached", invalidateInspectPanel)
hook.Add("TFA_Attachment_Detached", "ParadoxMRP:RefreshInspectDetached", invalidateInspectPanel)




hook.Add("TFA_DrawHUDAmmo", "ParadoxMRP:SuppressTFAAmmo3D2D", function()
return false
end)

hook.Add("HUDShouldDraw", "ParadoxMRP:SuppressTFAFallbackHUD", function(name)
if name == "TFA_HUDFallback" then return false end
end)

local function isCombatHUDAllowed(ply, wep)
local hud = ParadoxMRP.HUD

if hud and hud.ShouldDraw and not hud.ShouldDraw() then return false end

if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end

if not IsValid(wep) or not wep.IsTFAWeapon then return false end

if wep.GetInspectingProgress and wep:GetInspectingProgress() > 0.05 then return false end

return true
end

local function isWeaponJammed(wep)
if not IsValid(wep) or not wep.IsTFAWeapon then return false end

if wep.IsJammed then return wep:IsJammed() == true end

if wep.GetJammed then return wep:GetJammed() == true end

return false
end


local fireModeState = {
active = false,
text = "",
startedAt = 0,
expiresAt = 0,
bannerTop = 0,
bannerBottom = 0,
lastWep = nil,
lastFM = nil,
lastSafe = nil,
}

local function formatFireModeBannerText(wep, firemode)
local isSafe = safeIsSafety(wep)
local raw = safeGetFireModeName(wep, firemode, false)
local weaponsLib = ParadoxMRP.Weapons
local modeFR = (weaponsLib and weaponsLib.TranslateFireMode and weaponsLib.TranslateFireMode(raw)) or raw

if isSafe or modeFR == "Sécurité" then
return "SÉCURITÉ"
end

if modeFR == "" then
return "MODE DE TIR"
end

return "MODE DE TIR · " .. toUpperFR(modeFR)
end

local function triggerFireModeBanner(wep, firemode)
if not IsValid(wep) or not wep.IsTFAWeapon then return end

local ply = LocalPlayer and LocalPlayer() or nil

if not IsValid(ply) or wep:GetOwner() ~= ply or ply:GetActiveWeapon() ~= wep then return end

local isSafe = safeIsSafety(wep)
local resolvedFM = firemode

if resolvedFM == nil and wep.GetFireMode then
resolvedFM = wep:GetFireMode()
end

local invalidZero = isnumber(resolvedFM) and resolvedFM < 1

if not hasValidFireModeIndex(wep, resolvedFM) and (not isSafe or invalidZero) then return end

local now = SysTime()
fireModeState.active = true
fireModeState.text = fitText(formatFireModeBannerText(wep, resolvedFM), uiFonts.action, S(308))
fireModeState.startedAt = now
fireModeState.expiresAt = now + FIREMODE_DURATION
fireModeState.lastWep = wep
fireModeState.lastFM = hasValidFireModeIndex(wep, resolvedFM) and resolvedFM or nil
fireModeState.lastSafe = isSafe
end

local function patchedFireModeNotify(self, firemode)
triggerFireModeBanner(self, firemode)
end

local function silentNotifyJam()
end

local function patchTFAWeaponTable(tbl)
if not istable(tbl) then return end

if tbl.FireModeCycleNotify ~= patchedFireModeNotify then
tbl.FireModeCycleNotify = patchedFireModeNotify
end

if tbl.NotifyJam ~= silentNotifyJam then
tbl.NotifyJam = silentNotifyJam
end
end

local function patchStoredTFAWeapons()
if not (weapons and isfunction(weapons.GetStored)) then return end

patchTFAWeaponTable(weapons.GetStored("tfa_gun_base"))

if not isfunction(weapons.GetList) then return end

local list = weapons.GetList()

for i = 1, #list do
local swep = list[i]
local isTFA = istable(swep) and (swep.IsTFAWeapon or swep.Base == "tfa_gun_base"
or swep.Base == "tfa_ins2_gun_base")

if isTFA then
patchTFAWeaponTable(weapons.GetStored(swep.ClassName))
end
end
end

local function patchAllTFAWeapons()
patchStoredTFAWeapons()

if ents and isfunction(ents.Iterator) then
for _, ent in ents.Iterator() do
if IsValid(ent) and ent.IsTFAWeapon then
patchTFAWeaponTable(ent:GetTable())
end
end
end
end

patchAllTFAWeapons()
hook.Add("InitPostEntity", "ParadoxMRP:PatchTFAUIWeapons", patchAllTFAWeapons)
hook.Add("PostGamemodeLoaded", "ParadoxMRP:PatchTFAUIWeaponsPost", patchAllTFAWeapons)
hook.Add("TFA_AddNetworkVarWatchersCL", "ParadoxMRP:WatchTFAFireMode", function(wep)
if IsValid(wep) then
patchTFAWeaponTable(wep:GetTable())
end
end)


local HINT_LABEL_NORMALIZE = {
["Inspection et accessoires"] = "Inspecter l’arme",
["Inspecter l'arme"] = "Inspecter l’arme",
["Changer de mode de tir"] = "Mode de tir",
["Activer / Couper la sécurité"] = "Sécurité",
["Allumer / Éteindre la lampe"] = "Lampe tactique",
["Monter / Retirer le silencieux"] = "Silencieux",
["Basculer sur le lance-grenades"] = "Lance-grenades",
}

local HINT_LABEL_IGNORE = {
["Afficher les commandes"] = true,
["Show keys"] = true,
}

local hintCache = {
wep = nil,
count = -1,
scale = -1,
builtAt = 0,
rows = {},
}

local function tryAppendHintRow(rows, seenLabels, item, reloadKey, hasClip, maxKeyTextW, maxLabelW)
if not istable(item) or not isstring(item.label) or HINT_LABEL_IGNORE[item.label] then return end

local rawKey = istable(item.keys) and table.concat(item.keys, " + ") or tostring(item.keys or "")
local keyStr = formatBindList(rawKey)
local label = HINT_LABEL_NORMALIZE[item.label] or item.label


if item.label == "Inspecter l'arme" and keyStr == reloadKey and hasClip then
label = "Recharger"
end

if not keyStr or label == "" or seenLabels[label] then return end

seenLabels[label] = true
surface.SetFont(uiFonts.key)
local useSmall = surface.GetTextSize(keyStr) > maxKeyTextW
rows[#rows + 1] = {
key = fitText(keyStr, useSmall and uiFonts.keySm or uiFonts.key, maxKeyTextW),
smallKey = useSmall,
label = fitText(label, uiFonts.body, maxLabelW),
}
end

local function rebuildHintRows(wep, keystbl)
local rows = {}
local seenLabels = {}
local maxLabelW = S(160)
local maxKeyTextW = S(70)
local reloadKey = resolveBindKeyLabel("+reload", "R")
local hasClip = wep.GetMaxClip1 and wep:GetMaxClip1() > 0

for i = 1, #keystbl do
tryAppendHintRow(rows, seenLabels, keystbl[i], reloadKey, hasClip, maxKeyTextW, maxLabelW)

if #rows >= MAX_HINT_ROWS then break end
end

hintCache.wep = wep
hintCache.count = #keystbl
hintCache.scale = layoutScale
hintCache.builtAt = SysTime()
hintCache.rows = rows
end

hook.Add("TFA_PreDrawKeyBindHint", "ParadoxMRP:CombatKeyHints", function(wep, _, _, rawAlpha, keystbl)
local ply = LocalPlayer and LocalPlayer() or nil

if not isCombatHUDAllowed(ply, wep) then return true end

if isWeaponJammed(wep) then return true end

local alpha = math.Clamp((tonumber(rawAlpha) or 0) / 255, 0, 1)

if alpha <= 0.01 or not istable(keystbl) or #keystbl == 0 then return true end

refreshLayoutScale(false)

local now = SysTime()

if hintCache.wep ~= wep or hintCache.count ~= #keystbl or hintCache.scale ~= layoutScale
or (now - hintCache.builtAt) >= HINT_CACHE_TTL then
rebuildHintRows(wep, keystbl)
end

local rows = hintCache.rows

if #rows == 0 then return true end

local sw, sh = ScrW(), ScrH()
local pad = S(12)
local keyW = S(80)
local rowH = S(36)
local rowGap = S(8)
local panelW = S(280)
local panelH = pad * 2 + #rows * rowH + (#rows - 1) * rowGap
local panelX = sw - S(36) - panelW
local panelY = math.floor(sh * 0.5 - panelH * 0.5)


if fireModeState.active and fireModeState.bannerTop > 0
and fireModeState.bannerTop < panelY + panelH + S(8) then
return true
end

local hud = ParadoxMRP.HUD
local stackTop = hud and hud.PickupTop and hud.PickupTop(UI.Scale) or nil

if isnumber(stackTop) and stackTop < panelY + panelH + S(12) then
return true
end

local pal = getPalette(ply)
R.Rect(panelX, panelY, panelW, panelH, 0, setAlphaAbs(scrA, pal.base, 184 * alpha))

local keyX = panelX + pad
local labelX = panelX + S(108)
local labelCol = setAlpha(scrSub, pal.textSec, alpha)

for i = 1, #rows do
local row = rows[i]
local ry = panelY + pad + (i - 1) * (rowH + rowGap)
drawKeyCap(keyX, ry, keyW, rowH, row.key, pal, alpha, row.smallKey)
draw.SimpleText(row.label, uiFonts.body, labelX, ry + rowH * 0.5,
labelCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

return true
end)


local reloadKeyCache = {
key = "R",
checkedAt = 0,
}

local function getCachedReloadKey(now)
if (now - reloadKeyCache.checkedAt) >= 1 then
reloadKeyCache.key = resolveBindKeyLabel("+reload", "R")
reloadKeyCache.checkedAt = now
end

return reloadKeyCache.key
end

local function trackFireModeChange(wep)
local fm = wep.GetFireMode and wep:GetFireMode() or nil
local validFM = hasValidFireModeIndex(wep, fm)
local safe = safeIsSafety(wep)

if fireModeState.lastWep ~= wep then
fireModeState.lastWep = wep
fireModeState.lastFM = validFM and fm or nil
fireModeState.lastSafe = safe

return
end

if not validFM then
if safe ~= fireModeState.lastSafe then
fireModeState.lastSafe = safe
triggerFireModeBanner(wep, nil)
end

return
end

if fireModeState.lastFM == nil then
fireModeState.lastFM = fm
fireModeState.lastSafe = safe

return
end

if fm ~= fireModeState.lastFM or safe ~= fireModeState.lastSafe then
fireModeState.lastFM = fm
fireModeState.lastSafe = safe
triggerFireModeBanner(wep, fm)
end
end

local function drawFireModeBanner(ply, sw, sh, now)
if not fireModeState.active then
fireModeState.bannerTop = 0

return
end

if now >= fireModeState.expiresAt then
fireModeState.active = false
fireModeState.bannerTop = 0

return
end

local age = now - fireModeState.startedAt
local rem = fireModeState.expiresAt - now
local reduced = UI.Options and UI.Options.reducedMotion
local inAlpha = reduced and 1 or math.Clamp(age / FIREMODE_FADE_IN, 0, 1)
local outAlpha = rem < FIREMODE_FADE_OUT
and (reduced and 0 or math.Clamp(rem / FIREMODE_FADE_OUT, 0, 1)) or 1
local alpha = math.min(inAlpha, outAlpha)

if alpha <= 0.01 then return end

local w = S(340)
local h = S(48)
local x = sw - S(36) - w
local nominalY = sh - S(108) - h
local hud = ParadoxMRP.HUD
local stackTop = nil

if hud and hud.PickupTop then
stackTop = hud.PickupTop(UI.Scale)
elseif hud and hud.NotificationTop then
stackTop = hud.NotificationTop(UI.Scale)
end

local y = nominalY

if isnumber(stackTop) then
y = math.min(nominalY, math.floor(stackTop - S(12) - h + 0.5))
end

y = math.max(S(120), y)
fireModeState.bannerTop = y
fireModeState.bannerBottom = y + h

local pal = getPalette(ply)
local barW = math.max(2, S(3))

R.Rect(x, y, w, h, 0, setAlpha(scrA, pal.overlay, alpha))
R.Rect(x, y, barW, h, 0, setAlpha(scrAccent, pal.accent, alpha))
draw.SimpleText(fireModeState.text, uiFonts.action, x + S(16), y + h * 0.5,
setAlpha(scrText, pal.text, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawJamAlert(ply, sw, sh, now)
local pal = getPalette(ply)
local w = S(392)
local h = S(56)
local x = math.floor(sw * 0.5 - w * 0.5)
local y = math.floor(sh * 0.5 + S(76))
local icoSz = S(24)

R.Rect(x, y, w, h, 0, setAlphaAbs(scrA, STATUS.dangerTint, 240))
R.Outline(x, y, w, h, 0, setAlphaAbs(scrBorder, STATUS.danger, 166), 1)

if UI.Icon then
UI.Icon("warning", x + S(16), y + S(16), icoSz, STATUS.danger)
end

draw.SimpleText("ARME ENRAYÉE", uiFonts.alert, x + S(52), y + h * 0.5,
pal.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local keyLabel = getCachedReloadKey(now)
drawKeyCap(x + S(236), y + S(10), S(36), S(36), keyLabel, pal, 1, #keyLabel > 2)

draw.SimpleText("Débloquer", uiFonts.body, x + S(284), y + h * 0.5,
pal.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "ParadoxMRP:TFACombatHUD", function()
local ply = LocalPlayer and LocalPlayer() or nil

if not IsValid(ply) then return end

local wep = ply:GetActiveWeapon()

if not isCombatHUDAllowed(ply, wep) then
fireModeState.bannerTop = 0

return
end

refreshLayoutScale(false)

local sw, sh = ScrW(), ScrH()
local now = SysTime()

trackFireModeChange(wep)

if isWeaponJammed(wep) then
drawJamAlert(ply, sw, sh, now)

return
end

drawFireModeBanner(ply, sw, sh, now)
end)

local function handleScaleRebuild()
refreshLayoutScale(true)
hintCache.scale = -1
invalidateInspectPanel()
end

hook.Add("OnScreenSizeChanged", "ParadoxMRP:TFAUIScreenResize", handleScaleRebuild)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:TFAUIScaleChanged", handleScaleRebuild)

function TFAUI.IsInspectOpen()
return IsValid(inspectPanel) and (inspectPanel.progress or 0) > 0.05 and getCvarBool("cl_drawhud", true)
end

