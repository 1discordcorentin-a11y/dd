-- oink.industries
-- lua source: @militaryrp/gamemode/modules/radio/cl_screen.lua

local MRP, UI = ParadoxMRP, Paradox.UI
local Radio, T, C, R = MRP.Radio, MRP.UI, UI.Theme.colors, UI.Renderer
local state, Action = Radio.Client, Radio.Action
local base, panel = T.ThemeSwatch("canvas"), T.ThemeSwatch("surface")
local raised, hover = T.ThemeSwatch("raised"), T.ThemeSwatch("hover")
local green, yellow, red = T.Swatch(87, 220, 171), T.Swatch(255, 202, 100), T.Swatch(255, 86, 142)
local activeRow, grid = T.Swatch(87, 220, 171, 36), T.ThemeSwatch("text", 25)
local ring, separator = T.ThemeSwatch("text", 89), T.ThemeSwatch("muted", 62)
local radioGlow = Material("sprites/light_glow02_add", "smooth")
local labels = {"RÉGIMENT", "ARMÉE", "FACTION"}
local pages = {members = "MEMBRES", gps = "GPS", controls = "COMMANDES"}
local commands = {
{label = "Sourdine", key = "radioSound", action = Action.Deafen, field = "deaf", icon = "volume"},
{label = "Micro radio", key = "radioPtt", icon = "microphone", mic = true},
{label = "Canal suivant", key = "radioChannel", icon = "repeat"},
{label = "Éteindre", action = Action.Power, field = "power", icon = "power"},
}
local page, epoch, offset = nil, nil, 0
local ROW_TOP, ROW_HEIGHT = 68, 63
local MUTE_X, MUTE_Y, MUTE_SIZE = 574, 11, 40

local VOL_X, VOL_W, VOL_TOP, VOL_BOTTOM, VOL_BUTTON = 552, 88, 80, 304, 72

local KEY_X, KEY_RIGHT, KEY_Y, KEY_MID, KEY_BOTTOM = 462, 560, 731, 827, 924


local fonts = {}
local function font(size, mono)
local key = mono and -size or size
if fonts[key] then return fonts[key] end
local name = "MilitaryRP.Radio.B." .. key
surface.CreateFont(name, {
font = mono and "JetBrains Mono" or "MRPAction",
size = math.floor(size * (mono and 1.565 or 1.349) + 0.5),
weight = mono and 700 or 600, extended = true, antialias = true,
})
fonts[key] = name
return name
end

local function text(value, size, x, y, color, align, mono, width)
local face = font(size, mono)
if width then value = T.FitText(value, face, width) end
draw.SimpleText(value, face, x, y, color, align or 0, 1)
end


local function fitSize(value, width, mono, ...)
local size
for i = 1, select("#", ...) do
size = select(i, ...)
surface.SetFont(font(size, mono))
if surface.GetTextSize(value) <= width then break end
end
return size
end


local function drawName(value)
local size = fitSize(value, 342, false, 76, 60, 50)
surface.SetFont(font(size))
if surface.GetTextSize(value) <= 342 or not value:find(" ", 2, true) then
text(value, fitSize(value, 342, false, 76, 60, 50, 42), 199, 186, C.text, 0, false, 343)
return
end
local cut, best
local at = value:find(" ", 2, true)
while at do
local gap = math.abs(#value + 1 - 2 * at)
if not best or gap < best then cut, best = at, gap end
at = value:find(" ", at + 1, true)
end
local first, second = value:sub(1, cut - 1), value:sub(cut + 1)
local small = math.min(fitSize(first, 342, false, 44, 38, 32, 27), fitSize(second, 342, false, 44, 38, 32, 27))
text(first, small, 200, 167, C.text, 0, false, 343)
text(second, small, 200, 211, C.text, 0, false, 343)
end

local function memberName(ply)
if ply == LocalPlayer() then return "Vous" end
return MRP.Identity.GetDisplayName(ply, LocalPlayer(), true)
end

local function membersLabel()
local n = #state.members
return n .. (n == 1 and " MEMBRE" or " MEMBRES")
end

local function syncPage()
if epoch ~= state.epoch or not state.power or not state.available then
epoch, page, offset = state.epoch, nil, 0
end
offset = math.Clamp(offset, 0, math.max(0, #state.members - 5))
end

local function hit(x, y)
if not x or not y or x < 0 or y < 0 or x >= 640 or y >= 384 or not state.available then return end
if not state.power then return Action.Power, 1 end
if page then
if y < ROW_TOP then
if x < 170 then return "back" end

return
end

local row = math.min(5, 1 + math.floor((y - ROW_TOP) / ROW_HEIGHT))

if page == "members" then
local top = ROW_TOP + (row - 1) * ROW_HEIGHT + MUTE_Y

if x < MUTE_X or x >= MUTE_X + MUTE_SIZE or y < top or y >= top + MUTE_SIZE then return end

local id = state.members[row + offset]

if id then return "member", id end
elseif page == "controls" then
local command = commands[row]
if not command then return end

if command.mic then return "mic" end
if command.key == "radioChannel" then
local nextScope = Radio.NextScope(state.scope)
if nextScope == state.scope then return "onlyOpen" end
return Action.Channel, nextScope
end
if command.action then return command.action, state[command.field] and 0 or 1 end
end
return
end
if y < 80 then
local scope = x < 214 and 1 or x < 427 and 2 or 3
if not Radio.IsOpen(scope) then return "locked", scope end
if scope ~= state.scope then return Action.Channel, scope end
elseif y >= 304 then
if x < 236 then return "members" end
if x >= 392 then return "controls" end
if state.scope > 0 then return "gps" end
end
end


function Radio.VolumeAt(x, y)
if not x or not y or not state.available or not state.power then return end
if x >= KEY_X and x < KEY_RIGHT and y >= KEY_Y and y < KEY_BOTTOM then return y < KEY_MID and 1 or -1 end
if page or x < VOL_X or x >= VOL_X + VOL_W then return end
if y >= VOL_TOP and y < VOL_TOP + VOL_BUTTON then return 1 end
if y >= VOL_BOTTOM - VOL_BUTTON and y < VOL_BOTTOM then return -1 end
end


function Radio.VolumeKey(step)
if step > 0 then return KEY_X, KEY_Y, KEY_RIGHT, KEY_MID end
return KEY_X, KEY_MID, KEY_RIGHT, KEY_BOTTOM
end

function Radio.ScreenClick(x, y)
syncPage()
local action, value = hit(x, y)
if not action then return end
if action == "back" then
page, offset = nil, 0
elseif pages[action] then
page = action
elseif action == "mic" then
Radio.SetMic(not state.mic)
elseif action == "locked" or action == "onlyOpen" then
surface.PlaySound("buttons/button10.wav")
Radio.Flash(action == "locked" and Radio.LockedText or Radio.OnlyOpenText(), "priority", 2.5, "CANAL VERROUILLÉ")
elseif action == "member" then
local ply = Player(value)

if not IsValid(ply) or ply == LocalPlayer() then return end

local muted = not ply:IsMuted()
ply:SetMuted(muted)
surface.PlaySound(muted and "buttons/combine_button7.wav" or "buttons/lightswitch2.wav")

if MRP.Toast then
local message = muted and "Sourdine globale (radio + proximité) activée pour "
or "Voix rétablie pour "
MRP.Toast(message .. memberName(ply), "info", 3)
end
else
Radio.Control(action, value)
end
end

function Radio.ScreenScroll(delta)
syncPage()
if page ~= "members" then return end
offset = math.Clamp(offset - delta, 0, math.max(0, #state.members - 5))
end

local function status(speaker)
if state.scope == 0 then return "HORS CANAL", "Aucun canal", yellow end
if state.deaf then return "SON COUPÉ", "Vous", red end
if state.waiting then
local owner = state.speaker and state.speaker ~= 0 and Player(state.speaker)
return "CANAL OCCUPÉ · ATTENTE", IsValid(owner) and memberName(owner) or "Canal occupé", yellow
end
if speaker then return speaker == LocalPlayer() and "EN ÉMISSION" or "RÉCEPTION", memberName(speaker), green end
if state.tx then return "CANAL OUVERT", "Vous", green end
local owner = state.speaker and state.speaker ~= 0 and Player(state.speaker)
if IsValid(owner) and owner ~= LocalPlayer() then return "CANAL OCCUPÉ", memberName(owner), yellow end
return "À L’ÉCOUTE", "Canal libre", C.gold
end

local function signal(speaker)
local label, name, color = status(speaker)
local rndx = Paradox.RNDX
surface.SetMaterial(radioGlow)

surface.SetDrawColor(color.r * 0.18, color.g * 0.18, color.b * 0.18, 36)
surface.DrawTexturedRect(-107, 80, 410, 224)
if state.deaf then
UI.Icon("mute", 50, 144, 96, color)
elseif speaker == LocalPlayer() then
UI.Icon("microphone", 50, 144, 96, color)
else
rndx.Circle(98, 192, 11):Color(color):Draw()
for radius = 32, 72, 20 do
rndx.Circle(98, 192, radius):Angles(-45, 45):Outline(8):Color(color):Draw()
rndx.Circle(98, 192, radius):Angles(135, 225):Outline(8):Color(color):Draw()
end
end
text(label, fitSize(label, 340, true, 27, 24, 21), 202, 128, color, 0, true, 340)
drawName(name)
local level = 0
if speaker then
level = UI.Options.reducedMotion and 23 or math.Clamp(math.ceil(speaker:VoiceVolume() * 38), 1, 30)
end
for i = 1, 30 do
surface.SetDrawColor(color.r, color.g, color.b, i <= level and 255 or 56)
surface.DrawRect(191 + i * 11, 246, 8, 14)
end

local on = state.mic == true
UI.Icon(on and "microphone" or "mute", 202, 268, 28, on and green or red)
text(on and "MICRO ACTIVÉ" or "MICRO COUPÉ", 20, 238, 283, on and green or red, 0, true, 220)
local hint = "[" .. Radio.KeyLabel("radioPtt") .. "] on/off"
text(hint, fitSize(hint, 126, true, 18, 16, 14), 542, 283, C.muted, 2, true, 126)
end

local function volume(focus)
local level = state.volume or 100
R.Rect(VOL_X, VOL_TOP, VOL_W, VOL_BOTTOM - VOL_TOP, 0, panel)
if focus == 1 then R.Rect(VOL_X, VOL_TOP, VOL_W, VOL_BUTTON, 0, hover) end
if focus == -1 then R.Rect(VOL_X, VOL_BOTTOM - VOL_BUTTON, VOL_W, VOL_BUTTON, 0, hover) end
R.Rect(VOL_X, VOL_TOP, 2, VOL_BOTTOM - VOL_TOP, 0, separator)
R.Rect(VOL_X + 14, 152, 62, 2, 0, separator)
R.Rect(VOL_X + 14, 230, 62, 2, 0, separator)
local plus, minus = level < 100 and C.gold or C.disabled, level > 0 and C.gold or C.disabled
R.Rect(VOL_X + 31, 113, 28, 6, 0, plus)
R.Rect(VOL_X + 42, 102, 6, 28, 0, plus)
R.Rect(VOL_X + 31, 265, 28, 6, 0, minus)
text(level > 0 and level .. " %" or "MUET", 27, VOL_X + 45, 174, level > 0 and C.text or red, 1, false, 82)
for i = 1, 10 do
R.Rect(VOL_X + 6 + i * 7, 208 - i * 2, 5, 6 + i * 2, 0, i * 10 <= level and C.gold or separator)
end
end

local function home(focus, value, step)
R.Rect(0, 0, 640, 80, 0, panel)
for i, label in ipairs(labels) do
local left = i == 1 and 0 or i == 2 and 214 or 427
local selected = i == state.scope
if selected or focus == Action.Channel and value == i then
R.Rect(left, 0, i == 1 and 214 or 213, 80, 0, selected and C.gold or hover)
end
if Radio.IsOpen(i) then
text(label, 38, left + 107, 40, selected and C.onGold or C.muted, 1)
else

local hovered = focus == "locked" and value == i
local shown = hovered and "VERROUILLÉ" or label
text(shown, hovered and 30 or 38, left + 124, 40, C.disabled, 1, false, 160)
UI.Icon("lock", left + 12, 27, 26, C.disabled)
end
end
if state.scope ~= 2 then R.Rect(state.scope == 1 and 426 or 213, 19, 2, 42, 0, separator) end

signal(Radio.ActiveSpeaker())
volume(step)
R.Rect(0, 304, 640, 80, 0, raised)
if focus == "members" then R.Rect(0, 304, 236, 80, 0, hover) end
if focus == "gps" then R.Rect(236, 304, 156, 80, 0, hover) end
if focus == "controls" then R.Rect(392, 304, 248, 80, 0, hover) end
R.Rect(235, 323, 2, 42, 0, separator)
R.Rect(392, 323, 2, 42, 0, separator)
UI.Icon("group", 21, 324, 40, C.gold)
local count = membersLabel()
text(count, fitSize(count, 156, false, 34, 31, 28, 25), 72, 344, C.text, 0, false, 158)
UI.Icon("pin", 263, 324, 40, state.scope > 0 and C.gold or C.disabled)
text("GPS", 34, 309, 344, state.scope > 0 and C.text or C.disabled)
UI.Icon("sliders", 412, 324, 40, C.gold)
text("COMMANDES", 32, 463, 344, C.text)
end

local function rowTop(i, focused)
local y = ROW_TOP + (i - 1) * ROW_HEIGHT

if focused then R.Rect(0, y, 640, ROW_HEIGHT, 0, hover) end

if i > 1 then R.Rect(24, y, 592, 1, 0, separator) end

return y
end

local function members(focus, value)
local speaker = Radio.ActiveSpeaker()
for i = 1, math.min(5, #state.members - offset) do
local id = state.members[offset + i]
local ply = Player(id)
if IsValid(ply) then
local isLocal = ply == LocalPlayer()
local muted = not isLocal and ply:IsMuted()
local live = speaker == ply
local y = rowTop(i, not isLocal and focus == "member" and value == id)
local color = live and green or muted and red or C.text
if live then R.Rect(0, y, 640, 63, 0, activeRow) end
text(string.format("%02d", i + offset), 24, 26, y + 31, C.muted, 0, true)
text(memberName(ply), 37, 92, y + 31, color, 0, false, 344)
if live or muted then text(live and "PARLE" or "MUET", 21, 532, y + 31, color, 2, true) end
local icon = isLocal and "microphone" or muted and "mute" or "volume"
UI.Icon(icon, MUTE_X, y + MUTE_Y, MUTE_SIZE, color)
end
end
if #state.members > 5 then
R.Rect(635, 68 + offset * 315 / #state.members, 4, 1575 / #state.members, 0, C.gold)
end
end

local function controls(focus)
for i, command in ipairs(commands) do
local y = rowTop(i, command.action and focus == command.action
or command.key == "radioChannel" and focus == Action.Channel or command.mic and focus == "mic")
local key = command.key and Radio.KeyLabel(command.key) or "CLIC"
local disabled = command.action == Action.Deafen and state.deaf or command.mic and not state.mic
local color = (disabled or command.action == Action.Power) and red or C.gold
local wide = #key > 1
R.Rect(25, y + 10, wide and 117 or 47, 43, 0, raised)
text(key, wide and 19 or 26, wide and 83 or 48, y + 32, C.text, 1, true, wide and 113 or 45)
text(command.label, 37, wide and 156 or 94, y + 31, command.action == Action.Power and red or C.text)
if command.key == "radioChannel" then
text(labels[state.scope] or "—", 32, 490, y + 31, color, 1)
elseif command.action == Action.Deafen or command.mic then
text(disabled and "Coupé" or "Activé", 32, 490, y + 31, command.mic and not disabled and green or color, 1)
end
UI.Icon(disabled and "mute" or command.icon, 573, y + 11, 40, color)
end
end

local arrow = {{}, {}, {}}
local function gps()
local ply = LocalPlayer()
local pos = ply:GetPos()
for x = 0, 639, 40 do R.Rect(x, 68, 1, 316, 0, grid) end
for y = 86, 383, 40 do R.Rect(0, y, 640, 1, 0, grid) end
for radius = 50, 150, 50 do
Paradox.RNDX.Circle(320, 226, radius):Outline(1.5):Color(ring):Draw()
end
for x = 0, 639, 12 do R.Rect(x, 226, 6, 2, 0, C.goldLight) end
for y = 68, 383, 12 do R.Rect(320, y, 2, 6, 0, C.goldLight) end
for _, id in ipairs(state.members) do
local other = Player(id)
if IsValid(other) and other ~= ply and not other:IsDormant() then
local location = other:GetPos()
local x, y = 320 + (pos.x - location.x) * 0.145, 226 - (pos.y - location.y) * 0.145
if x >= 14 and x <= 626 and y >= 82 and y <= 370 then
Paradox.RNDX.Circle(x, y, 14):Color(C.goldLight):Draw()
Paradox.RNDX.Circle(x, y, 7):Color(C.gold):Draw()
end
end
end
local angle = math.rad(ply:GetAngles().y)
local dx, dy = -math.cos(angle), math.sin(angle)
arrow[1].x, arrow[1].y = 320 + 22 * dx, 226 + 22 * dy
arrow[2].x, arrow[2].y = 320 - 17 * dx - 14 * dy, 226 - 17 * dy + 14 * dx
arrow[3].x, arrow[3].y = 320 - 17 * dx + 14 * dy, 226 - 17 * dy - 14 * dx
draw.NoTexture()
surface.SetDrawColor(C.text)
surface.DrawPoly(arrow)
text(labels[state.scope], 27, 18, 95, C.text)
text(membersLabel(), 27, 622, 95, C.text, 2)
end

function Radio.PaintScreen(x, y)
syncPage()
local step = Radio.VolumeAt(x, y)
local focus, value = hit(x, y)
R.Rect(0, 0, 640, 384, 0, base)
if not state.available then
text("INDISPONIBLE", 42, 320, 192, C.muted, 1)
return
end
if not state.power then
local color = focus and C.gold or C.muted
UI.Icon("power", 300, 139, 40, color)
text("ALLUMER", 36, 320, 222, color, 1)
text("CLIC", 24, 320, 269, color, 1, true)
return
end

local now = RealTime()
local banner = state.notice and (state.noticeUntil or 0) > now and state.notice
or state.message and (state.untilTime or 0) > now and state.message
local notice = banner ~= false and banner ~= nil
if not page then
home(focus, value, step)
else
R.Rect(0, 0, 640, 68, 0, raised)
if focus == "back" then R.Rect(0, 0, 170, 68, 0, hover) end
UI.Icon("back", 16, 14, 40, C.gold)
text("RETOUR", 32, 68, 34, C.text)
if not notice then
local shown = (state.volumeUntil or 0) > now
text(shown and "VOLUME " .. (state.volume > 0 and state.volume .. " %" or "MUET") or pages[page], 42, 320, 34,
shown and C.gold or C.text, 1)
end
if page == "gps" then gps()
elseif page == "members" then members(focus, value)
else controls(focus) end
end

if notice then
if page then
text(banner, 29, 398, 34, yellow, 1, false, 440)
else
R.Rect(0, 236, VOL_X, 68, 0, base)
text(banner, fitSize(banner, 520, false, 29, 26, 23), VOL_X / 2, 270, yellow, 1, false, 526)
end
end
end

