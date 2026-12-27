-- oink.industries
-- lua source: @militaryrp/gamemode/modules/radio/cl_radio_hud.lua

local MRP, UI = ParadoxMRP, Paradox.UI
local Radio, T, C = MRP.Radio, MRP.UI, UI.Theme.colors
local state = Radio.Client
local HUD = MRP.HUD
local hudFonts = HUD._cl.hudFonts
local drawShadowText = HUD._cl.drawShadowText

local COL_GREEN = Color(98, 230, 163, 255)
local COL_YELLOW = Color(255, 202, 100, 255)
local COL_RED = Color(255, 107, 97, 255)
local COL_IDLE = Color(175, 191, 204, 225)
local COL_IDLE_DIM = Color(175, 191, 204, 150)
local COL_IDLE_KEY = Color(210, 222, 232, 175)
local COL_IDLE_RED = Color(255, 107, 97, 210)
local COL_SHADOW = Color(0, 0, 0, 191)
local COL_INK = Color(16, 20, 25, 255)
local colIconShadow = Color(0, 0, 0, 191)

local RADIO_RIGHT_MARGIN = 12
local RADIO_TOP_Y = 27
local RADIO_DEFAULT_BOTTOM = 95

local CHANNELS = {"RÉGIMENT", "ARMÉE", "FACTION"}
local CHANNEL_NONE = "HORS CANAL"
local WAVE_LEVELS = {5, 11, 7, 15, 9, 4, 10}
local SHORTCUTS = {
{"Micro radio on/off", "radioPtt"},
{"Parler", "voice"},
{"Canal", "radioChannel"},
{"Sourdine radio", "radioSound"},
}
local NOTICE_COLORS = {on = COL_GREEN, off = COL_RED, cut = COL_RED, priority = COL_YELLOW}

local function keyLabel(id)
if id == "voice" then return Radio.VoiceKeyLabel() end
return Radio.KeyLabel(id)
end

local cache = {
scale = nil,
bindsDirty = true,
nextPttCheckAt = 0,
pttRaw = "—",
pttFit = "—",
pttWide = false,
powerKey = "—",
shortcutKeys = {"—", "—", "—", "—"},
micKey = "—",
voiceKey = "—",
hintRaw = nil,
hintFit = "",
noticeRaw = nil,
noticeFit = "",
channelWidths = {},
speakerRaw = nil,
speakerFit = "",
speakerScale = nil,
lastBottom = 0,
}

local function markBindsDirty()
cache.bindsDirty = true
cache.nextPttCheckAt = 0
end

hook.Add("ParadoxMRP:BindsChanged", "ParadoxMRP:RadioHUDBindsCache", markBindsDirty)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:RadioHUDScaleCache", function()
cache.scale = nil
cache.speakerScale = nil
cache.hintRaw, cache.noticeRaw = nil, nil
end)

local function refreshStaticCache(S)
local curScale = UI.Options and UI.Options.scale or 1

if cache.bindsDirty then
cache.bindsDirty = false
cache.powerKey = "CLIC"

for i = 1, #SHORTCUTS do
cache.shortcutKeys[i] = keyLabel(SHORTCUTS[i][2])
end
end

local now = RealTime()

if now >= cache.nextPttCheckAt or cache.scale ~= curScale then
cache.nextPttCheckAt = now + 0.5

cache.micKey, cache.voiceKey = Radio.KeyLabel("radioPtt"), Radio.VoiceKeyLabel()
cache.shortcutKeys[2] = cache.voiceKey
local upper = cache.micKey
local keyFont = hudFonts.fireMode or hudFonts.keycap or T.Font("meta")

if upper ~= cache.pttRaw or cache.scale ~= curScale then
cache.pttRaw = upper
surface.SetFont(keyFont)
cache.pttWide = surface.GetTextSize(upper) > S(20)
cache.pttFit = T.FitText(upper, keyFont, S(cache.pttWide and 48 or 20))
end
end

if cache.scale ~= curScale then
cache.scale = curScale
local chanFont = hudFonts.radioChannel or T.Font("f4Long")
surface.SetFont(chanFont)

for i = 1, #CHANNELS do
cache.channelWidths[i] = surface.GetTextSize(CHANNELS[i])
end

cache.channelWidths[0] = surface.GetTextSize(CHANNEL_NONE)
end
end

local function drawIcon(name, x, y, size, color, crossed)
local a = color.a or 255
colIconShadow.a = math.floor(COL_SHADOW.a * (a / 255))
UI.Icon(name, x + 1, y + 1, size, colIconShadow)
UI.Icon(name, x, y + 1, size, colIconShadow)
UI.Icon(name, x, y, size, color)

if not crossed then return end

draw.NoTexture()
surface.SetDrawColor(colIconShadow)
surface.DrawTexturedRectRotated(x + size * 0.5, y + size * 0.5, size, 4, 45)
surface.SetDrawColor(COL_RED)
surface.DrawTexturedRectRotated(x + size * 0.5, y + size * 0.5, size, 2, 45)
end

local function drawHandset(x, y, S, accentCol)
local color = state.power and accentCol or C.muted
surface.SetDrawColor(COL_SHADOW)
surface.DrawRect(x + S(1), y + S(12), S(26), S(29))
surface.DrawRect(x + S(3), y, S(6), S(13))
surface.DrawRect(x + S(19), y + S(2), S(6), S(11))

surface.SetDrawColor(color.r, color.g, color.b, 255)
surface.DrawRect(x + S(2), y + S(13), S(24), S(27))
surface.DrawRect(x + S(4), y + S(1), S(4), S(13))
surface.DrawRect(x + S(20), y + S(3), S(4), S(11))
surface.DrawRect(x + S(11), y + S(10), S(5), S(4))

surface.SetDrawColor(COL_INK)
surface.DrawRect(x + S(5), y + S(17), S(18), S(9))

for k = 30, 36, 3 do
surface.DrawRect(x + S(7), y + S(k), S(14), math.max(1, S(1.5)))
end

UI.Renderer.Rect(x + S(16), y + S(19), S(5), S(5), S(3), state.power and COL_GREEN or COL_RED)
end

local function drawModulation(x, y, S, color)
local phase = UI.Options.reducedMotion and 0 or math.floor(RealTime() * 12)

for k = 1, #WAVE_LEVELS do
local h = WAVE_LEVELS[(k + phase) % #WAVE_LEVELS + 1]
local barW = math.max(2, S(2))
local barH = S(h)
local left = x + S((k - 1) * 3)
local top = y - barH * 0.5

surface.SetDrawColor(COL_SHADOW)
surface.DrawRect(left + 1, top + 1, barW, barH)
surface.SetDrawColor(color.r, color.g, color.b, 255)
surface.DrawRect(left, top, barW, barH)
end
end



local function drawMicRow(x, rowY, S, width)
local on = state.mic == true
local iconSz = S(15)
local color = on and COL_GREEN or COL_RED
local statusFont = hudFonts.radioStatus or T.Font("section")
local hintFont = hudFonts.fireMode or hudFonts.keycap or T.Font("meta")

drawIcon("microphone", x + S(12), rowY, iconSz, color, not on)
drawShadowText(on and "MICRO RADIO : ACTIVÉ" or "MICRO RADIO : COUPÉ", statusFont, x + S(38),
rowY + iconSz * 0.5, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local hint = "[" .. cache.micKey .. "] " .. (on and "couper" or "activer") .. "   [" .. cache.voiceKey .. "] parler"
if hint ~= cache.hintRaw then
cache.hintRaw = hint
cache.hintFit = T.FitText(hint, hintFont, width - S(38))
end
drawShadowText(cache.hintFit, hintFont, x + S(38), rowY + S(23), COL_IDLE_KEY,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


drawIcon("volume", x + width - S(16), rowY, S(13), state.deaf and COL_IDLE_RED or COL_IDLE_DIM, state.deaf)
end


local function activeNotice(font, width)
if not state.notice or (state.noticeUntil or 0) <= RealTime() then return end
local raw = state.noticeTitle or state.notice
if raw ~= cache.noticeRaw or width ~= cache.noticeWidth then
cache.noticeRaw, cache.noticeWidth = raw, width
cache.noticeFit = T.FitText(raw, font, width)
end

return cache.noticeFit, NOTICE_COLORS[state.noticeKind] or COL_YELLOW, state.noticeName
end

local function getFittedSpeakerName(rawName, font, maxW)
local curScale = UI.Options and UI.Options.scale or 1

if cache.speakerRaw == rawName and cache.speakerScale == curScale then
return cache.speakerFit
end

cache.speakerRaw = rawName
cache.speakerScale = curScale
cache.speakerFit = T.FitText(rawName, font, maxW)

return cache.speakerFit
end

function Radio.GetHUDBottom(S)
if not state.available then return 0 end
if HUD and HUD.ShouldDraw and not HUD.ShouldDraw() then return 0 end

return cache.lastBottom > 0 and cache.lastBottom or S(RADIO_DEFAULT_BOTTOM)
end


local statusCache = {kind = nil, id = nil, scope = nil, label = "", fit = "", width = nil}

local function ownerOf(ply)
local owner = state.speaker and state.speaker ~= 0 and Player(state.speaker)
if IsValid(owner) and owner ~= ply then return owner end
end

local function statusKind(ply, speaker)
if state.scope == 0 then return "none" end
if state.deaf then return "deaf" end
if state.tx and speaker == ply then return "tx" end
if state.waiting then return "wait", ownerOf(ply) end
if speaker and speaker ~= ply then return "rx", speaker end
if state.message and (state.untilTime or 0) > RealTime() then return "message" end
local owner = ownerOf(ply)
if owner then return "busy", owner end
return "free"
end

local STATUS_COLORS = {
none = COL_RED, deaf = COL_RED, tx = COL_GREEN, wait = COL_YELLOW,
rx = COL_GREEN, message = COL_YELLOW, busy = COL_YELLOW, free = COL_IDLE,
}

local function statusLine(ply, speaker, font, width)
local kind, who = statusKind(ply, speaker)
local id = kind == "message" and state.message or (IsValid(who) and who:UserID() or 0)
local c = statusCache
if c.kind ~= kind or c.id ~= id or c.scope ~= state.scope or c.width ~= width then
c.kind, c.id, c.scope, c.width = kind, id, state.scope, width
local name = IsValid(who) and MRP.Identity.GetDisplayName(who, ply, true) or "Quelqu'un"
if kind == "none" then c.label = CHANNEL_NONE
elseif kind == "deaf" then c.label = "SOURDINE RADIO"
elseif kind == "tx" then c.label = "EN ÉMISSION – " .. (CHANNELS[state.scope] or CHANNEL_NONE)
elseif kind == "wait" then c.label = "CANAL OCCUPÉ · ATTENTE"
elseif kind == "busy" then c.label = "CANAL OCCUPÉ"
elseif kind == "rx" then c.label = "RÉCEPTION"
elseif kind == "message" then c.label = state.message
else c.label = "CANAL LIBRE" end
c.fit = T.FitText(c.label, font, width)

c.sub = (kind == "wait" or kind == "busy") and IsValid(who) and (name .. " parle") or nil
end
return c.fit, STATUS_COLORS[kind] or COL_IDLE, kind, c.sub
end

function Radio.DrawHUD(sw, _, S, speaker)
if not state.available then
cache.lastBottom = 0

return
end

if HUD and HUD.ShouldDraw and not HUD.ShouldDraw() then
cache.lastBottom = 0

return
end

refreshStaticCache(S)

local ply = LocalPlayer()
local theme = HUD and HUD.GetTheme and HUD.GetTheme(ply) or nil
local accentCol = theme and theme.accent or C.gold
local rightX = sw - S(RADIO_RIGHT_MARGIN)
local blockW = S(214)
local x = rightX - blockW
local y = S(RADIO_TOP_Y)
local chanFont = hudFonts.radioChannel or T.Font("f4Long")
local statusFont = hudFonts.radioStatus or T.Font("section")
local speakerFont = hudFonts.radioSpeaker or T.Font("body")

if not state.power then
drawHandset(rightX - S(90), y + S(2), S, accentCol)
drawIcon("power", rightX - S(56), y + S(13), S(18), COL_RED)
drawShadowText(cache.powerKey, statusFont, rightX - S(32), y + S(22),
C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
cache.lastBottom = y + S(46)

return
end

drawHandset(x + S(2), y + S(2), S, accentCol)

local scopeIdx = CHANNELS[state.scope] and state.scope or 0
local chanLabel = CHANNELS[scopeIdx] or CHANNEL_NONE
local chanX = x + S(38)
local lineW = blockW - S(38)
drawShadowText(chanLabel, chanFont, chanX, y + S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)



local label, color, kind, subName = statusLine(ply, speaker, statusFont, lineW)
local noticeText, noticeColor, noticeName = activeNotice(statusFont, lineW)
if noticeText then label, color = noticeText, noticeColor end

if kind == "tx" or kind == "rx" or kind == "wait" then
local chanW = cache.channelWidths[scopeIdx] or S(72)
drawModulation(math.min(rightX - S(20), chanX + chanW + S(10)), y + S(12), S, color)
end
drawShadowText(label, statusFont, chanX, y + S(32), color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local rowY = y + S(48)




local rawName = noticeName or (speaker and MRP.Identity.GetDisplayName(speaker, ply, true)) or subName
if rawName then
local fitName = getFittedSpeakerName(rawName, speakerFont, lineW)

drawIcon("microphone", x + S(12), y + S(48), S(16), COL_GREEN)
drawShadowText(fitName, speakerFont, chanX, y + S(56), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
rowY = y + S(72)
end

drawMicRow(x, rowY, S, blockW)
local bottomY = rowY + S(34)

if state.showKeysUntil and state.showKeysUntil > RealTime() then
for i = 1, #SHORTCUTS do
local ty = bottomY + S(4 + (i - 1) * 20)
drawShadowText(SHORTCUTS[i][1], speakerFont, x + S(4), ty, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
drawShadowText(cache.shortcutKeys[i], statusFont, rightX, ty,
accentCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
bottomY = bottomY + S(4 + #SHORTCUTS * 20)
end

cache.lastBottom = bottomY
end

