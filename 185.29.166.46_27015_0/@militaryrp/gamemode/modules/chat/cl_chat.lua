-- oink.industries
-- lua source: @militaryrp/gamemode/modules/chat/cl_chat.lua

local UI = Paradox.UI
local R = UI.Renderer
local Chat = ParadoxMRP.Chat

local SCALE_MANROPE = 1.366
local FONT_REGULAR = "ParadoxMRP.Chat.Regular"
local FONT_NAME = "ParadoxMRP.Chat.Name"
local FONT_TAG = "ParadoxMRP.Chat.Tag"
local FONT_FOOTER = "ParadoxMRP.Chat.Footer"

local CHAT_FONT_DEFS = {
{name = FONT_REGULAR, win = "Manrope", linux = "Manrope-Regular.ttf", size = 16, weight = 400},
{name = FONT_NAME, win = "Manrope SemiBold", linux = "Manrope-SemiBold.ttf", size = 16, weight = 600},
{name = FONT_TAG, win = "Manrope SemiBold", linux = "Manrope-SemiBold.ttf", size = 16, weight = 700},
{name = FONT_FOOTER, win = "Manrope Medium", linux = "Manrope-Medium.ttf", size = 13, weight = 500},
}

local HISTORY_LIMIT = 120
local MAX_MESSAGE_BYTES = 280
local MAX_FADE_LINES = 7
local FADE_HOLD_SECONDS = 8
local FADE_DURATION = 11
local FADE_WINDOW = FADE_DURATION - FADE_HOLD_SECONDS
local FOOTER_REFRESH_INTERVAL = 0.25
local FOOTER_SUGGEST_MAX_RATIO = 0.45
local ESCAPE_HOOK = "ParadoxMRP:ChatEscape"
local ESCAPE_SUPPRESS_SECONDS = 0.25
local PLACEHOLDER_TEXT = "Écrire un message…"

local WINDOW_W = 660
local WINDOW_H = 388
local WINDOW_MARGIN_X = 32
local WINDOW_MIN_Y = 32
local WINDOW_HEIGHT_MARGIN = 220
local WINDOW_BOTTOM_OFFSET = 172
local WINDOW_PAD = 16
local WINDOW_RADIUS = 20
local SECTION_GAP = 8
local INPUT_HEIGHT = 44
local INPUT_RADIUS = 8
local INPUT_PAD = 12
local FOOTER_HEIGHT = 20
local FOOTER_GAP = 12
local LINE_HEIGHT = 22
local ROW_GAP = 3
local SCROLLBAR_RESERVE = 18
local FADE_PAD_X = 10
local FADE_PAD_Y = 5
local FADE_GAP = 4
local FADE_RADIUS = 8
local FADE_BG_ALPHA = 214
local GLASS_BLUR_INTENSITY = 2
local MIN_FONT_SIZE = 10

local colGlassBg = Color(19, 26, 36, 199)
local colGlassBorder = Color(235, 240, 255, 46)
local colInputIdleBg = Color(16, 20, 25, 166)
local colInputIdleBorder = Color(235, 240, 255, 46)
local colInputFocusBg = Color(25, 51, 74, 204)
local colInputFocusBorder = Color(85, 173, 255, 230)
local colInputHighlight = Color(85, 173, 255, 76)
local colName = Color(134, 201, 255, 255)
local colRadio = Color(85, 173, 255, 255)
local colMuted = Color(175, 191, 204, 255)
local colText = Color(242, 246, 249, 255)
local colFadeBg = Color(16, 20, 25, FADE_BG_ALPHA)
local colScratch = Color(255, 255, 255, 255)

local glassOpts = {
root = false,
radius = WINDOW_RADIUS,
color = colGlassBg,
}

local SEGMENT_COLORS = {
muted = colMuted,
name = colName,
text = colText,
}

local chatFrame
local messageList
local topSpacer
local inputFrame
local hearLabel
local suggestLabel
local visibleRows = {}
local isOpen = false
local history = {}
local sent = {}
local recall
local lastFontScale
local listenerChannel
local listenerText
local metrics = {}

local escWasDown = false
local wasGameUIOpen = false
local escHandledFrame = -1
local escSuppressUntil = 0
local lastBlurFrame = -1

local function nowSysTime()
return SysTime and SysTime() or CurTime()
end

local function setColor(dst, r, g, b, a)
dst.r, dst.g, dst.b, dst.a = r, g, b, a
end

local function isRussianPalette()
local palettes = ParadoxMRP.Palettes

return palettes ~= nil and isfunction(palettes.GetActiveID) and palettes.GetActiveID() == "green"
end

local function applyEntryStyle(entry)
if not IsValid(entry) then return end

entry:SetFont(FONT_REGULAR)

if entry.SetTextColor then entry:SetTextColor(colText) end

if entry.SetCursorColor then entry:SetCursorColor(colRadio) end

if entry.SetPlaceholderColor then entry:SetPlaceholderColor(colMuted) end

if entry.SetHighlightColor then entry:SetHighlightColor(colInputHighlight) end
end

local function syncChatPalette()
if isRussianPalette() then
setColor(colGlassBg, 22, 29, 20, 209)
setColor(colGlassBorder, 232, 240, 226, 46)
setColor(colInputIdleBg, 17, 21, 16, 166)
setColor(colInputIdleBorder, 232, 240, 226, 46)
setColor(colInputFocusBg, 43, 59, 36, 204)
setColor(colInputFocusBorder, 196, 223, 153, 230)
setColor(colInputHighlight, 196, 223, 153, 76)
setColor(colName, 212, 233, 182, 255)
setColor(colRadio, 196, 223, 153, 255)
setColor(colMuted, 185, 196, 177, 255)
setColor(colText, 244, 247, 241, 255)
setColor(colFadeBg, 17, 21, 16, FADE_BG_ALPHA)
else
setColor(colGlassBg, 19, 26, 36, 199)
setColor(colGlassBorder, 235, 240, 255, 46)
setColor(colInputIdleBg, 16, 20, 25, 166)
setColor(colInputIdleBorder, 235, 240, 255, 46)
setColor(colInputFocusBg, 25, 51, 74, 204)
setColor(colInputFocusBorder, 85, 173, 255, 230)
setColor(colInputHighlight, 85, 173, 255, 76)
setColor(colName, 134, 201, 255, 255)
setColor(colRadio, 85, 173, 255, 255)
setColor(colMuted, 175, 191, 204, 255)
setColor(colText, 242, 246, 249, 255)
setColor(colFadeBg, 16, 20, 25, FADE_BG_ALPHA)
end

if IsValid(inputFrame) then
applyEntryStyle(inputFrame.Entry)
end
end

syncChatPalette()
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:ChatPalette", syncChatPalette)
hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:ChatTheme", syncChatPalette)

local function buildChatFonts(force)
if not (surface and surface.CreateFont) then return end

local curScale = UI.Options and UI.Options.scale or 1

if not force and lastFontScale == curScale then return end

lastFontScale = curScale
local S = UI.Scale
local isWin = not (system and system.IsWindows) or system.IsWindows()

for _, spec in ipairs(CHAT_FONT_DEFS) do
surface.CreateFont(spec.name, {
font = isWin and spec.win or spec.linux,
size = math.max(MIN_FONT_SIZE, S(spec.size * SCALE_MANROPE)),
weight = spec.weight,
extended = true,
antialias = true,
})
end
end

local function refreshMetrics()
local S = UI.Scale
local sw = ScrW and ScrW() or 1920
local sh = ScrH and ScrH() or 1080
local scale = UI.Options and UI.Options.scale or 1

local w = math.min(S(WINDOW_W), sw - S(WINDOW_MARGIN_X * 2))
local h = math.min(S(WINDOW_H), sh - S(WINDOW_HEIGHT_MARGIN))
local x = S(WINDOW_MARGIN_X)
local y = math.max(S(WINDOW_MIN_Y), sh - h - S(WINDOW_BOTTOM_OFFSET))
local pad = S(WINDOW_PAD)
local gap = S(SECTION_GAP)
local inputH = S(INPUT_HEIGHT)
local footerH = S(FOOTER_HEIGHT)
local innerW = math.max(S(120), w - pad * 2)
local wrapW = math.max(S(100), innerW - S(SCROLLBAR_RESERVE))
local viewportH = math.max(S(44), h - pad * 2 - inputH - footerH - gap * 2)
local changed = metrics.wrapWidth ~= wrapW or metrics.scale ~= scale
or metrics.scrW ~= sw or metrics.scrH ~= sh

metrics.scrW = sw
metrics.scrH = sh
metrics.scale = scale
metrics.windowW = w
metrics.windowH = h
metrics.windowX = x
metrics.windowY = y
metrics.windowPad = pad
metrics.windowRadius = S(WINDOW_RADIUS)
metrics.sectionGap = gap
metrics.inputHeight = inputH
metrics.inputRadius = S(INPUT_RADIUS)
metrics.footerHeight = footerH
metrics.footerGap = S(FOOTER_GAP)
metrics.lineHeight = S(LINE_HEIGHT)
metrics.rowGap = S(ROW_GAP)
metrics.innerWidth = innerW
metrics.wrapWidth = wrapW
metrics.viewportHeight = viewportH
metrics.fadeBaseX = S(WINDOW_MARGIN_X)
metrics.fadeBottomY = sh - S(WINDOW_BOTTOM_OFFSET)
metrics.fadeMaxW = w
metrics.fadePadX = S(FADE_PAD_X)
metrics.fadePadY = S(FADE_PAD_Y)
metrics.fadeGap = S(FADE_GAP)
metrics.fadeRadius = S(FADE_RADIUS)
glassOpts.radius = metrics.windowRadius

return changed
end

buildChatFonts(true)
refreshMetrics()

local function formatTime(ts)
return os.date("%H:%M", ts)
end

local function measureText(text, font)
if text == "" then return 0 end

if surface and surface.SetFont and surface.GetTextSize then
surface.SetFont(font)
local width = surface.GetTextSize(text)

return width or 0
end

return UI.Scale((utf8.len(text) or #text) * 8)
end

local function firstUtf8Char(str)
local b = string.byte(str, 1)

if not b then
return ""
elseif b < 128 then
return str:sub(1, 1)
elseif b < 224 then
return str:sub(1, 2)
elseif b < 240 then
return str:sub(1, 3)
end

return str:sub(1, 4)
end

local function fitPrefix(text, font, maxWidth)
if maxWidth <= 0 or text == "" then return "" end

if not utf8.len(text) and utf8.force then
text = utf8.force(text)
end

if measureText(text, font) <= maxWidth then return text end

local offsets = {}

for byte in utf8.codes(text) do
offsets[#offsets + 1] = byte
end

local count = #offsets

if count == 0 then return "" end

local low, high = 0, count - 1

while low < high do
local mid = math.ceil((low + high) * 0.5)
local candidate = text:sub(1, offsets[mid + 1] - 1)

if measureText(candidate, font) <= maxWidth then
low = mid
else
high = mid - 1
end
end

if low == 0 then return "" end

return text:sub(1, offsets[low + 1] - 1)
end

local function getChannel(channelID)
return Chat.Channels[channelID] or Chat.Channels.ic
end

local function getChannelTag(chan)
return chan.tag or string.upper(chan.label)
end

local function hasPlayerSender(msg, chan)
if chan.id == "system" then return false end

return isstring(msg.sender) and msg.sender ~= ""
end

local function buildCopyText(msg, chan)
local tag = getChannelTag(chan)

if hasPlayerSender(msg, chan) then
return msg.timeLabel .. " [" .. tag .. "] " .. msg.sender .. " : " .. msg.text
end

return msg.timeLabel .. " [" .. tag .. "] " .. msg.text
end

local function finishLine(state)
state.lines[#state.lines + 1] = state.curLine

if state.curX > state.maxLineW then
state.maxLineW = state.curX
end

state.curLine = {}
state.curX = 0
end

local function pushSegment(state, text, font, colorKey, width)
if text == "" then return end

state.curLine[#state.curLine + 1] = {
text = text,
font = font,
colorKey = colorKey,
x = state.curX,
}
state.curX = state.curX + width
end


local function takeWrapSlice(rest, font, curX, maxWidth)
local remW = maxWidth - curX
local fullW = measureText(rest, font)

if fullW <= remW then
return rest, "", false
end

local piece = fitPrefix(rest, font, remW)

if piece == "" or piece:match("^%s+$") then
if curX > 0 then
return nil, rest:gsub("^%s+", ""), true
end

local glyph = firstUtf8Char(rest)
local tail = rest:sub(#glyph + 1):gsub("^%s+", "")

return glyph, tail, tail ~= ""
end

local nextChar = rest:sub(#piece + 1, #piece + 1)

if nextChar ~= "" and not nextChar:match("%s") then
local spacePos = piece:match("^.*()%s")

if spacePos and spacePos > 1 then
piece = piece:sub(1, spacePos - 1)
elseif curX > 0 then
local stripped = rest:gsub("^%s+", "")
local firstWord = stripped:match("^(%S+)") or stripped

if measureText(firstWord, font) <= maxWidth then
return nil, stripped, true
end
end
end

local drawn = piece:gsub("%s+$", "")
local tail = rest:sub(#piece + 1):gsub("^%s+", "")
local needsBreak = tail ~= "" and (drawn ~= "" or curX > 0)

return drawn, tail, needsBreak
end

local function appendParagraph(state, rest, font, colorKey, maxWidth)
while rest ~= "" do
local seg, nextRest, needsBreak = takeWrapSlice(rest, font, state.curX, maxWidth)

if seg and seg ~= "" then
pushSegment(state, seg, font, colorKey, measureText(seg, font))
end

if needsBreak and (state.curX > 0 or (seg and seg ~= "")) then
finishLine(state)
end

rest = nextRest
end
end

local function appendText(state, rawText, font, colorKey, maxWidth)
if rawText == "" then return end

local sanitized = rawText

if not utf8.len(sanitized) and utf8.force then
sanitized = utf8.force(sanitized)
end

local firstPart = true

for part in (sanitized:gsub("\r\n?", "\n") .. "\n"):gmatch("([^\n]*)\n") do
if not firstPart then
finishLine(state)
end

firstPart = false
appendParagraph(state, part, font, colorKey, maxWidth)
end
end

local function layoutMessage(msg)
local chan = getChannel(msg.channel)
local maxWidth = metrics.wrapWidth
local state = {
lines = {},
curLine = {},
curX = 0,
maxLineW = 0,
}

appendText(state, msg.timeLabel .. " ", FONT_REGULAR, "muted", maxWidth)
appendText(state, "[" .. getChannelTag(chan) .. "]", FONT_TAG, "tag", maxWidth)

if hasPlayerSender(msg, chan) then
appendText(state, " " .. msg.sender, FONT_NAME, "name", maxWidth)
appendText(state, " :", FONT_REGULAR, "muted", maxWidth)
end

if msg.text ~= "" then
appendText(state, " " .. msg.text, FONT_REGULAR, "text", maxWidth)
end

if #state.curLine > 0 or #state.lines == 0 then
finishLine(state)
end

msg.lines = state.lines
msg.maxLineW = state.maxLineW
end

local function relayoutHistory()
for i = 1, #history do
layoutMessage(history[i])
end
end

local function resolveSegmentColor(colorKey, chan)
if colorKey == "tag" then
return chan.id == "radio" and colRadio or chan.color
end

return SEGMENT_COLORS[colorKey] or colText
end

local function drawLayoutLines(lines, chan, startX, startY, lineH, alpha, maxLines)
local halfLine = lineH * 0.5
local faded = alpha < 1
local limit = maxLines and math.min(#lines, maxLines) or #lines

for lineIdx = 1, limit do
local segments = lines[lineIdx]
local cy = startY + (lineIdx - 1) * lineH + halfLine

for segIdx = 1, #segments do
local seg = segments[segIdx]
local base = resolveSegmentColor(seg.colorKey, chan)
local drawCol = base

if faded then
colScratch.r = base.r
colScratch.g = base.g
colScratch.b = base.b
colScratch.a = math.floor((base.a or 255) * alpha)
drawCol = colScratch
end

draw.SimpleText(seg.text, seg.font, startX + seg.x, cy, drawCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end
end

local function computeListeners(range)
local ply = LocalPlayer()

if not IsValid(ply) then return "Portée locale : 0" end

local origin = ply:EyePos()
local rangeSqr = range * range
local names = {}

local cloak = ParadoxMRP.Cloak

for _, other in player.Iterator() do
if other ~= ply and not (cloak and cloak.IsHidden(other))
and origin:DistToSqr(other:EyePos()) <= rangeSqr then
names[#names + 1] = ParadoxMRP.Identity.GetDisplayName(other, ply)
end
end

if #names == 0 then return "Personne à portée locale" end

return "À portée (" .. #names .. ") : " .. table.concat(names, ", ")
end

local function listeners(text)
local command = text:match("^%s*(%S+)")
local id = command and Chat.ChannelCommands[string.lower(command)] or "ic"

if listenerChannel == id then return listenerText end

listenerChannel = id
local channel = getChannel(id)
listenerText = channel.range and computeListeners(channel.range) or channel.label

return listenerText
end

local function autocomplete(raw)
local text = isstring(raw) and raw or ""
local token = string.match(text, "(%S+)$")

if not token then return nil end

local firstChar = string.sub(token, 1, 1)

if firstChar == "/" then
local low = string.lower(token)

for _, cmd in ipairs(Chat.Commands) do
if string.StartWith(cmd, low) and cmd ~= low then
return string.sub(text, 1, #text - #token) .. cmd .. " ", cmd
end
end

return nil
end

if firstChar == "@" and #token >= 2 then
local needle = string.lower(string.sub(token, 2))
local me = LocalPlayer()

local cloak = ParadoxMRP.Cloak

for _, other in player.Iterator() do
local hidden = cloak and cloak.IsHidden(other)
local label = not hidden
and (ParadoxMRP.Identity and ParadoxMRP.Identity.GetDisplayName(other, me) or other:Nick())
or nil

if label and string.find(string.lower(label), needle, 1, true) then
return string.sub(text, 1, #text - #token) .. label .. " ", "@" .. label
end
end
end

return nil
end



local function canRecall(text)
local ply = LocalPlayer()

if not recall or not IsValid(ply) or ply:GetCharID() ~= sent.character then return false end

if #text > MAX_MESSAGE_BYTES or text:find("%c") then return false end

for digits in text:gmatch("%d+") do
if Paragon.IsValidSteamID64(digits) then return false end
end

local command = text:match("^%s*([/!@]%S*)")

if not command then return true end

local channel = Chat.ChannelCommands[command:lower()]

return channel == "ooc" or channel == "looc" or channel == "me" or channel == "do"
or channel == "yell" or channel == "advert"
end

local function recallLine(entry, step)
if #sent == 0 or not canRecall(entry:GetValue()) then return end

if input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
or input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
or input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT) then
return
end


if recall.index == 0 then
recall.draft, recall.caret = entry:GetValue(), entry:GetCaretPos()
end

recall.index = (recall.index + step) % (#sent + 1)
local text = sent[recall.index] or recall.draft
entry:SetText(text)
entry:SetCaretPos(recall.index == 0 and recall.caret or utf8.len(text) or #text)
entry:OnChange()

return true
end

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function handleEscapePress()
local frame = FrameNumber and FrameNumber() or 0

if frame == escHandledFrame then return end

escHandledFrame = frame
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = nowSysTime() + ESCAPE_SUPPRESS_SECONDS

Chat.Close()

if gui and gui.HideGameUI then
gui.HideGameUI()
end
end

local function attachEscapeHook()
escWasDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
escHandledFrame = -1
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = nowSysTime()
local escDown = input and input.IsKeyDown and input.IsKeyDown(KEY_ESCAPE) or false
local gameUIOpen = gui and gui.IsGameUIVisible and gui.IsGameUIVisible() or false
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not isOpen then
if escRising or now >= escSuppressUntil then
detachEscapeHook()

return
end

if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if now < escSuppressUntil then
if gameUIOpen and gui and gui.HideGameUI then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleEscapePress()
end
end)
end

local function syncTopSpacer()
if not IsValid(topSpacer) or not IsValid(messageList) then return false end

local viewportH = messageList.lastViewportH or metrics.viewportHeight
local spacerH = math.max(0, viewportH - (messageList.rowsHeight or 0))
local shouldShow = spacerH > 0

if topSpacer.lastSpacerH == spacerH and topSpacer.lastSpacerVis == shouldShow then
return false
end

topSpacer.lastSpacerH = spacerH
topSpacer.lastSpacerVis = shouldShow
topSpacer:SetTall(spacerH)
topSpacer:SetVisible(shouldShow)

return true
end

local function ensureTopSpacer()
if not IsValid(messageList) then return end

topSpacer = vgui.Create("Panel", messageList:GetCanvas())
topSpacer:Dock(TOP)
topSpacer:DockMargin(0, 0, 0, 0)
topSpacer:SetMouseInputEnabled(false)
topSpacer.Paint = function() end
syncTopSpacer()
end

local function scrollToLast()
if not IsValid(messageList) then return end

messageList.scrollPending = true
messageList:GetCanvas():InvalidateLayout()
end

local function showMessage(msg)
if not IsValid(messageList) then return false end

local chan = getChannel(msg.channel)
local lineH = metrics.lineHeight
local rowGap = metrics.rowGap
local rowH = math.max(1, #msg.lines) * lineH

local row = UI.Create("DLabel", messageList:GetCanvas())
row:Dock(TOP)
row:DockMargin(0, rowGap, 0, 0)
row:SetTall(rowH)
row:SetText("")
row:SetMouseInputEnabled(true)

row.Paint = function()
drawLayoutLines(msg.lines, chan, 0, 0, metrics.lineHeight, 1)

return true
end

row.DoClick = function()
if IsValid(inputFrame) and IsValid(inputFrame.Entry) then
inputFrame.Entry:RequestFocus()
end
end

row.DoRightClick = function()
SetClipboardText(buildCopyText(msg, chan))

if ParadoxMRP.Toast then
ParadoxMRP.Toast("Message copié dans le presse-papiers.", "info", 2)
end
end

visibleRows[msg] = row
messageList.rowsHeight = (messageList.rowsHeight or 0) + rowH + rowGap
syncTopSpacer()

return true
end

local function rebuildMessages()
if not IsValid(messageList) then return end

local canvas = messageList:GetCanvas()

if canvas.GetChildren then
for _, child in ipairs(canvas:GetChildren()) do
if IsValid(child) then
child:SetVisible(false)
end
end
end

visibleRows = {}
messageList.rowsHeight = 0
topSpacer = nil
messageList:Clear()
ensureTopSpacer()

for i = 1, #history do
showMessage(history[i])
end

scrollToLast()
end

local function updateFooterLabel(label, text, width)
local visible = text ~= "" and width > 0
label:SetVisible(visible)

if label.availableWidth ~= width then
label.availableWidth = width
label:SetWide(math.max(0, width))
elseif label:GetText() == text then
return
end

label:SetText(text)

if not visible then
label:SetTooltip(nil)
label.display = ""

return
end

local clipped = measureText(text, FONT_FOOTER) > width
label:SetTooltip(clipped and text or nil)

if clipped then
local ellipsisW = measureText("…", FONT_FOOTER)
label.display = fitPrefix(text, FONT_FOOTER, width - ellipsisW) .. "…"
else
label.display = text
end
end

local function createFooterLabel(parent, right)
local label = UI.Create("DLabel", parent)
label:SetMouseInputEnabled(true)
label:SetText("")
label.Paint = function(self, w, h)
local display = self.display

if not display or display == "" then return true end

draw.SimpleText(display, FONT_FOOTER, right and w or 0, h * 0.5,
right and colRadio or colMuted, right and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return true
end

return label
end

local function ensureChatFrame()
if refreshMetrics() then
relayoutHistory()
end

if IsValid(chatFrame) then
if chatFrame.viewportW == metrics.scrW and chatFrame.viewportH == metrics.scrH
and chatFrame.uiScale == metrics.scale then
return chatFrame
end

local oldFrame = chatFrame
chatFrame = nil
oldFrame:Remove()
end

local pad = metrics.windowPad
local gap = metrics.sectionGap
local innerWidth = metrics.innerWidth

chatFrame = UI.Create("EditablePanel")
chatFrame.viewportW = metrics.scrW
chatFrame.viewportH = metrics.scrH
chatFrame.uiScale = metrics.scale
chatFrame:SetPos(metrics.windowX, metrics.windowY)
chatFrame:SetSize(metrics.windowW, metrics.windowH)
chatFrame:DockPadding(pad, pad, pad, pad)
chatFrame:SetVisible(false)

chatFrame.Paint = function(self, pw, ph)
if pw <= 0 or ph <= 0 then return end

local rad = metrics.windowRadius
local rndx = Paradox.RNDX
local alphaMul = surface and surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
local deleting = self.IsMarkedForDeletion and self:IsMarkedForDeletion() or false

if rndx and UI.Options.blur and alphaMul > 0.02 and not deleting then
local frame = FrameNumber and FrameNumber() or 0

if lastBlurFrame ~= frame then
rndx.Rect(0, 0, pw, ph):Rad(rad):Blur(GLASS_BLUR_INTENSITY):Draw()
lastBlurFrame = frame
end
end

glassOpts.radius = rad
R.Glass(self, pw, ph, glassOpts)
R.Outline(0, 0, pw, ph, rad, colGlassBorder, 1)
end

chatFrame.OnKeyCodePressed = function(_, code)
if code == KEY_ESCAPE then
handleEscapePress()
elseif (code == KEY_ENTER or code == KEY_PAD_ENTER)
and IsValid(inputFrame) and IsValid(inputFrame.Entry) then
inputFrame.Entry:RequestFocus()
end
end

chatFrame.OnRemove = function(self)
lastBlurFrame = -1

if R.ClearBlur then R.ClearBlur(self) end

if self ~= chatFrame then return end

isOpen = false
recall = nil
chatFrame = nil
messageList = nil
topSpacer = nil
inputFrame = nil
hearLabel = nil
suggestLabel = nil
visibleRows = {}

if nowSysTime() >= escSuppressUntil then
detachEscapeHook()
end
end

local footer = vgui.Create("EditablePanel", chatFrame)
footer:Dock(BOTTOM)
footer:DockMargin(0, 0, 0, 0)
footer:SetTall(metrics.footerHeight)
hearLabel = createFooterLabel(footer, false)
suggestLabel = createFooterLabel(footer, true)
suggestLabel:Dock(RIGHT)
suggestLabel:SetVisible(false)
hearLabel:Dock(LEFT)

inputFrame = UI.TextEntry(chatFrame)
inputFrame:Dock(BOTTOM)
inputFrame:DockMargin(0, gap, 0, gap)
inputFrame:SetTall(metrics.inputHeight)
inputFrame.paradoxEntryPadding = INPUT_PAD
inputFrame.Paint = function(self, pw, ph)
local focused = IsValid(self.Entry) and self.Entry.HasFocus and self.Entry:HasFocus()
local rad = metrics.inputRadius
R.Rect(0, 0, pw, ph, rad, focused and colInputFocusBg or colInputIdleBg)
R.Outline(0, 0, pw, ph, rad, focused and colInputFocusBorder or colInputIdleBorder, 1)
end

local entry = inputFrame.Entry
entry.paradoxDirect = false
entry:SetPlaceholderText(PLACEHOLDER_TEXT)
applyEntryStyle(entry)

local origApplyScheme = entry.ApplySchemeSettings
entry.ApplySchemeSettings = function(self)
if origApplyScheme then origApplyScheme(self) end

applyEntryStyle(self)
end


local nextRefresh = 0

local function refreshFooter(self)
if not isOpen then return end

local now = CurTime()

if now >= nextRefresh then
listenerChannel = nil
nextRefresh = now + FOOTER_REFRESH_INTERVAL
end

local value = self:GetValue()
local _, hint = autocomplete(value)
local suggestion = hint and ("Tab → " .. hint) or ""
local right = hint
and math.min(math.floor(innerWidth * FOOTER_SUGGEST_MAX_RATIO), measureText(suggestion, FONT_FOOTER))
or 0
local sep = hint and metrics.footerGap or 0
updateFooterLabel(hearLabel, listeners(value), math.max(0, innerWidth - sep - right))
updateFooterLabel(suggestLabel, suggestion, right)
end

entry.OnChange = refreshFooter
footer.Think = function()
if isOpen and CurTime() >= nextRefresh then
refreshFooter(entry)
end
end

entry.OnKeyCodeTyped = function(self, code)
if code == KEY_UP or code == KEY_DOWN then
return recallLine(self, code == KEY_UP and -1 or 1)
end

if code == KEY_TAB then
local completed = autocomplete(self:GetValue())

if completed then
self:SetText(completed)
self:SetCaretPos(utf8.len(completed) or #completed)
self:OnChange()
end

return true
end

if code == KEY_ESCAPE then
handleEscapePress()

return true
end

if code == KEY_ENTER or code == KEY_PAD_ENTER then
local txt = string.Trim(self:GetValue() or "")

if txt ~= "" and canRecall(txt) then
sent[#sent + 1] = txt

if #sent > HISTORY_LIMIT then
table.remove(sent, 1)
end
end

Chat.Close()

if txt ~= "" then
RunConsoleCommand("say", txt)
end

return true
end
end

messageList = UI.Scroll(chatFrame)
messageList:DockMargin(0, 0, 0, 0)
messageList.paradoxCanvasPadding = 0
messageList.lastViewportH = metrics.viewportHeight
messageList.rowsHeight = 0
messageList:GetCanvas():DockPadding(0, 0, 0, 0)
ensureTopSpacer()



local list = messageList
local setup = list.VBar.SetUp
list.VBar.SetUp = function(bar, viewport, content)
setup(bar, viewport, content)

if viewport > 0 and viewport ~= list.lastViewportH then
list.lastViewportH = viewport

if syncTopSpacer() then
list:GetCanvas():InvalidateLayout()

return
end
end

if not list.scrollPending or viewport <= 0 then return end

if list.rowsHeight <= viewport then
list.scrollPending = nil

return
end

if content ~= list.rowsHeight then return end

list.scrollPending = nil
bar:SetScroll(content - viewport)
end

return chatFrame
end

local function onLayoutChanged()
buildChatFonts(false)

if not refreshMetrics() then return end

relayoutHistory()

if not IsValid(chatFrame) then return end

if not isOpen then
local oldFrame = chatFrame
chatFrame = nil
oldFrame:Remove()

return
end

local draft = IsValid(inputFrame) and IsValid(inputFrame.Entry) and inputFrame.Entry:GetValue() or ""
local caret = IsValid(inputFrame) and IsValid(inputFrame.Entry) and inputFrame.Entry:GetCaretPos() or 0
local oldFrame = chatFrame
chatFrame = nil
oldFrame:Remove()
ensureChatFrame()
chatFrame:SetVisible(true)
chatFrame:MakePopup()
rebuildMessages()
listenerChannel = nil
inputFrame.Entry:SetText(draft)
inputFrame.Entry:OnChange()
inputFrame.Entry:RequestFocus()
inputFrame.Entry:SetCaretPos(caret)
end

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:ChatScale", onLayoutChanged)
hook.Add("OnScreenSizeChanged", "ParadoxMRP:ChatResize", onLayoutChanged)

function Chat.Open(isTeam, prefill)
local frame = ensureChatFrame()
local ply = LocalPlayer()
local id = IsValid(ply) and ply:GetCharID() or 0

if id ~= sent.character then
sent = {character = id}
end

recall = id > 0 and not isTeam and not isstring(prefill) and {index = 0} or nil
isOpen = true
frame:SetVisible(true)
frame:MakePopup()
attachEscapeHook()
rebuildMessages()

local initial = isstring(prefill) and prefill or (isTeam and "/radio " or "")
listenerChannel = nil
inputFrame.Entry:SetText(initial)
inputFrame.Entry:OnChange()
inputFrame.Entry:RequestFocus()
inputFrame.Entry:SetCaretPos(utf8.len(initial) or #initial)
end

function Chat.Close()
isOpen = false
recall = nil
lastBlurFrame = -1

if IsValid(chatFrame) then
if IsValid(inputFrame) and IsValid(inputFrame.Entry) then
inputFrame.Entry:SetText("")
end

if R.ClearBlur then R.ClearBlur(chatFrame) end

chatFrame:SetMouseInputEnabled(false)
chatFrame:SetKeyboardInputEnabled(false)
chatFrame:SetVisible(false)
end

if nowSysTime() >= escSuppressUntil then
detachEscapeHook()
end
end


hook.Add("Paradox_ReceiveVar", "ParadoxMRP:ChatCharacter", function(name, value, ply, oldValue)
if name ~= "Player:charID" or ply ~= LocalPlayer() or not oldValue or oldValue[1] == value[1] then return end

history = {}
sent = {}
visibleRows = {}
listenerChannel, listenerText = nil, nil

if IsValid(chatFrame) then
Chat.Close()
local oldFrame = chatFrame
chatFrame = nil
messageList = nil
topSpacer = nil
inputFrame = nil
hearLabel = nil
suggestLabel = nil
oldFrame:Remove()
end
end)

local function pushHistory(channelID, sender, text)
if refreshMetrics() then
relayoutHistory()

if isOpen and IsValid(messageList) then
rebuildMessages()
end
end

local displaySender = isstring(sender) and sender or ""
local cleanText = isstring(text) and text or ""
local msg = {
channel = channelID,
sender = displaySender,
text = cleanText,
timeLabel = formatTime(os.time()),
receivedAt = CurTime(),
}

layoutMessage(msg)
history[#history + 1] = msg

if #history > HISTORY_LIMIT then
local oldest = table.remove(history, 1)
local row = visibleRows[oldest]

if IsValid(row) then
messageList.rowsHeight = math.max(0, (messageList.rowsHeight or 0) - (row:GetTall() + metrics.rowGap))
row:SetVisible(false)
row:Remove()
syncTopSpacer()
end

visibleRows[oldest] = nil
end

if isOpen and IsValid(messageList) and showMessage(msg) then
scrollToLast()
end
end

net.Receive("ParadoxMRP:ChatMessage", function()
local channelID = net.ReadString()
local sender = net.ReadString()
local text = net.ReadString()
pushHistory(channelID, sender, text)
end)


hook.Add("ChatText", "ParadoxMRP:BridgeChatText", function(_, _, text, msgType)
if msgType == "joinleave" then return true end

local clean = string.Trim(isstring(text) and text or "")

if clean ~= "" then
pushHistory("system", "Système", clean)
end

return true
end)

if chat and isfunction(chat.AddText) then
Chat._origAddText = Chat._origAddText or chat.AddText
chat.AddText = function(...)
local parts = {}
local count = select("#", ...)

for i = 1, count do
local arg = select(i, ...)

if isstring(arg) then
parts[#parts + 1] = arg
elseif isentity(arg) and IsValid(arg) and arg:IsPlayer() then
parts[#parts + 1] = arg:Nick()
end
end

local line = string.Trim(table.concat(parts, ""))

if line ~= "" then
pushHistory("system", "Système", line)
end

if Chat._origAddText then
return Chat._origAddText(...)
end
end
end

hook.Add("StartChat", "ParadoxMRP:OpenCustomChat", function(isTeam)
Chat.Open(isTeam)

return true
end)

hook.Add("FinishChat", "ParadoxMRP:CloseCustomChat", function()
Chat.Close()
end)

hook.Add("HUDShouldDraw", "ParadoxMRP:HideDefaultChat", function(name)
if name == "CHudChat" then return false end
end)

local function shouldDrawFadeFeed()
if isOpen or #history == 0 then return false end

local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl

if charUI and IsValid(charUI.overlay) then return false end

local ply = LocalPlayer()

if IsValid(ply) then
local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return false end
end

return true
end


hook.Add("HUDPaint", "ParadoxMRP:ChatFadeFeed", function()
if not shouldDrawFadeFeed() then return end

local now = CurTime()
local baseX = metrics.fadeBaseX
local bottomY = metrics.fadeBottomY
local maxW = metrics.fadeMaxW
local padX = metrics.fadePadX
local padY = metrics.fadePadY
local gap = metrics.fadeGap
local rad = metrics.fadeRadius
local lineH = metrics.lineHeight
local usedLines = 0

for i = #history, 1, -1 do
local msg = history[i]
local age = now - msg.receivedAt

if age >= FADE_DURATION then break end

local lines = msg.lines
local lineCount = lines and #lines or 0

if lineCount > 0 then
if usedLines > 0 and usedLines + lineCount > MAX_FADE_LINES then break end

local drawCount = math.min(lineCount, MAX_FADE_LINES)
local alpha = age > FADE_HOLD_SECONDS
and math.Clamp((FADE_DURATION - age) / FADE_WINDOW, 0, 1)
or 1
local pillW = math.min(maxW, msg.maxLineW + padX * 2)
local pillH = drawCount * lineH + padY * 2
local pillY = bottomY - pillH

colFadeBg.a = math.floor(FADE_BG_ALPHA * alpha)
R.Rect(baseX, pillY, pillW, pillH, rad, colFadeBg)
drawLayoutLines(lines, getChannel(msg.channel), baseX + padX, pillY + padY, lineH, alpha, drawCount)

bottomY = pillY - gap
usedLines = usedLines + drawCount

if usedLines >= MAX_FADE_LINES then break end
end
end
end)

