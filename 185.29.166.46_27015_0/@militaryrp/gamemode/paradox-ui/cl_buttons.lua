-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_buttons.lua
local UI = Paradox.UI
local R, C, S = UI.Renderer, UI.Theme.colors, UI.Scale
local paper, paperShade = Color(232, 233, 225), Color(186, 197, 200)
local shade = Color(0, 0, 0, 30)
local sceneStart, sceneEnd = Color(10, 15, 20, 230), Color(10, 15, 20, 72)
local cut = {{x = 0, y = 0}, {y = 0}, {}, {}, {x = 0}}

local function joinFace(w, h, state)
local size = math.min(S(20), math.floor(h / 4), math.floor(w / 6))
local fill = paper

if state == "focus" then
fill = C.focus
elseif state == "hover" then
fill = C.white
elseif state == "pressed" then
fill = paperShade
elseif state == "disabled" then
fill = C.raised
end

cut[2].x = w
cut[3].x, cut[3].y = w, h - size
cut[4].x, cut[4].y = w - size, h
cut[5].y = h
draw.NoTexture()
surface.SetDrawColor(fill)
surface.DrawPoly(cut)

return state == "disabled" and C.disabled or C.onGold
end

local function solidFace(panel, variant, w, h, state)
local top, bottom = C.gold, C.goldBot
local text = C.onGold

if variant == "danger" then
top, bottom, text = C.dangerTop, C.dangerBot, C.white

if state == "hover" or state == "focus" then
top = C.dangerHover
end
elseif variant == "secondary" then
top, bottom = paper, paperShade

if state == "hover" or state == "focus" then
top, bottom = C.white, paper
end
elseif state == "focus" then
top, bottom = C.focus, C.goldHover
elseif state == "pressed" then
top, bottom = C.goldDown, C.goldDownBot
elseif state == "hover" then
top, bottom = C.goldHover, C.goldHoverBot
end

R.Gradient(0, 0, w, h, 0, top, bottom, true, panel)

if state == "pressed" and variant ~= "primary" then
R.Rect(0, 0, w, h, 0, shade)
elseif variant == "secondary" and state ~= "focus" then
local thickness = math.min(h, S(3))
R.Rect(0, h - thickness, w, thickness, 0, state == "selected" and C.gold or shade)
end

return text
end

local function face(panel, variant, w, h, state)
if variant == "join" then return joinFace(w, h, state) end

local ghost = variant == "ghost" or variant == "link"
local ptt = variant == "ptt"
local icon = ptt or variant == "icon"
local selected = state == "selected"
local hover = state == "hover"

if state == "disabled" then
if not ghost then R.Gradient(0, 0, w, h, 0, C.disabledTop, C.disabledBot, true, panel) end

return C.disabled
end

if variant == "primary" or variant == "secondary" or variant == "danger" then
return solidFace(panel, variant, w, h, state)
end

if icon and (state == "focus" or (ptt and selected)) then
R.Gradient(0, 0, w, h, 0, selected and C.gold or C.focus, C.goldHover, true, panel)

return C.onGold
end

if variant == "mission" and panel.paradoxMaterial then
R.Texture(0, 0, w, h, 0, C.white, panel.paradoxMaterial)
R.Gradient(0, 0, w, h, 0, sceneStart, sceneEnd, false, panel)
elseif state == "focus" or selected then
R.Gradient(0, 0, w, h, 0, C.selectedTop, C.selectedBot, false, panel)
elseif state == "pressed" then
R.Gradient(0, 0, w, h, 0, C.controlPressedTop, C.controlPressedBot, true, panel)
elseif hover then
R.Gradient(0, 0, w, h, 0, C.controlHoverTop, C.controlHoverBot, true, panel)
elseif not ghost then
R.Gradient(0, 0, w, h, 0, C.controlTop, C.controlBot, true, panel)
end

if state == "focus" then return C.text end

if icon or variant == "split" or not variant then
local highlight = selected or (ptt and hover)
R.Outline(0, 0, w, h, 0, highlight and C.gold or C.border, ptt and S(2) or 1)
end

if variant == "hold" and selected then return C.success end

if variant == "link" then return hover and C.text or C.gold end

if variant and not icon and (selected or (hover and not ghost)) then return C.goldHover end

return C.text
end


local function sideSpace(panel, w)
local align = panel:GetContentAlignment() % 3
local free = w - panel:GetContentSize() - S(12)

if align == 1 then return 0, free end

if align == 0 then return free, 0 end

return free * 0.5, free * 0.5
end

local function keycap(panel, variant, h, space, state, text)
local radio = variant == "radio"
local hold = variant == "hold"
local size = math.min(h - S(8), S(radio and 24 or 42))
local x = math.min(S(24), math.floor(h / 3))
local key = panel.paradoxKey
local width = variant == "shortcut" and S(58) or size

if size < S(16) or space < x + width then return end

local y = (h - size) * 0.5
local selected = state == "selected"
local accent = state == "focus" and C.focus or C.gold

if radio or hold then
local outline = state == "default" and C.line or text
R.Outline(x, y, size, size, size / 2, selected and text or outline, S(2))

if radio then
if selected or state == "pressed" then
R.Rect(x + size / 4, y + size / 4, size / 2, size / 2, size / 4, accent)
end

return
end

if selected then
UI.Icon("check", x + size / 4, y + size / 4, size / 2, text)

return
end
elseif key then
local fill = variant == "mission" and C.canvas or C.text

if selected or state == "focus" or state == "pressed" then
fill = accent
elseif state == "disabled" then
fill = C.line
end

R.Rect(x, y, width, size, 0, fill)
text = fill == C.canvas and C.text or C.onGold
end

if not key then return end

local font = UI.Theme.fonts.label14
surface.SetFont(font)
local tw, th = surface.GetTextSize(key)

if tw <= width - S(4) and th <= size then
draw.SimpleText(key, font, x + width / 2, h / 2, text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

local function trailing(variant, w, h, space, state, text)
local width = math.min(h, S(48))
local size = math.min(S(22), width - S(8))

if size < S(12) or space < width then return end

local cx, cy = w - width / 2, h / 2
local glyph

if variant == "primary" or variant == "danger" then
R.Rect(w - width, 0, width, h, 0, shade)
glyph = variant == "danger" and "logout" or "forward"
elseif variant == "split" then
R.Rect(w - width, h / 4, 1, h / 2, 0, C.line)
glyph = state == "pressed" and "chevron_up" or "chevron_down"
elseif variant == "mission" or variant == "join" then
glyph = state == "disabled" and "lock" or "chevron_right"

if variant == "join" and space >= 2 * width then
cx = w - width
surface.SetDrawColor(shade)
surface.DrawLine(w - width * 1.5, 0, w - width * 2, h)
end
elseif variant == "link" then
glyph = "external_link"
end

if state == "focus" and variant ~= "split" then
local half = math.floor(size / 3)
surface.SetDrawColor(text)
surface.DrawLine(cx + half, cy - half, cx + half, cy)
surface.DrawLine(cx + half, cy, cx - half, cy)
surface.DrawLine(cx - half, cy, cx, cy - half)
surface.DrawLine(cx - half, cy, cx, cy + half)

return
end

if state == "selected" and (variant == "primary" or variant == "join" or variant == "mission") then
glyph = "check"
end

if glyph then UI.Icon(glyph, cx - size / 2, cy - size / 2, size, text) end
end

function UI.PaintButtonFace(panel, w, h, state)
local variant = panel.paradoxVariant

if w <= 0 or h <= 0 then return state == "disabled" and C.disabled or C.text end

local text = face(panel, variant, w, h, state)

if not variant or variant == "icon" or variant == "ptt" then return text end

if (variant == "hold" and state ~= "disabled") or (variant == "mission" and state == "selected") then
local fraction = state == "selected" and 1 or math.Clamp(panel.paradoxProgress or 0, 0, 1)
local height = math.min(h, S(3))
local fill = variant == "hold" and state == "selected" and C.success or C.gold
R.Rect(0, h - height, w * fraction, height, 0, fill)
elseif variant == "link" and (state == "hover" or state == "selected") then
local label = panel:GetContentSize()
local width = math.min(w, label)
local height = math.min(h, S(2))
local align = panel:GetContentAlignment() % 3
local x = align == 1 and 0 or (align == 0 and w - width or (w - width) / 2)
R.Rect(x, h - height, width, height, 0, C.gold)
end

if panel.paradoxIcon or IsValid(panel.m_Image) then return text end

local left, right = sideSpace(panel, w)

if variant == "hold" or variant == "radio" or variant == "shortcut" or variant == "mission" then
keycap(panel, variant, h, left, state, text)
end

if panel.paradoxDetail then
local font = UI.Theme.fonts.meta12
surface.SetFont(font)
local width, height = surface.GetTextSize(panel.paradoxDetail)

if width + S(16) <= right and height <= h then
local color = state == "disabled" and C.disabled or C.muted
draw.SimpleText(panel.paradoxDetail, font, w - S(16), h / 2, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
elseif variant ~= "hold" and variant ~= "radio" and variant ~= "shortcut" then
trailing(variant, w, h, right, state, text)
end

return text
end

