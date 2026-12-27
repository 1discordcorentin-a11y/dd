-- oink.industries
-- lua source: @militaryrp/gamemode/modules/ui/cl_global.lua


local UI = Paradox.UI
local base = assert(derma.GetNamedSkin("Paradox"), "MilitaryRP requires paradox-ui")
local skin = {}
for key, value in pairs(base) do skin[key] = value end
skin.Base = "Paradox"
skin.PrintName = "MilitaryRP"


local R, C, S = UI.Renderer, UI.Theme.colors, UI.Scale
local variants = {primary = true, secondary = true, ghost = true, danger = true, icon = true}
local accentTop, accentMiddle, accentBottom = Color(229, 244, 247, 46), Color(229, 244, 247, 3), Color(23, 37, 50, 18)
local actionShade, dangerShade = Color(22, 26, 31, 57), Color(50, 16, 8, 41)
local paperEdge = ParadoxMRP.UI.ThemeColor("line", 153)
local paperTop, paperBottom = Color(226, 229, 221), Color(184, 194, 197)
local paperFocus, paperFocusBottom = Color(255, 253, 240), Color(230, 230, 221)
local ghost, ghostTop, ghostBottom = Color(14, 17, 19, 33), Color(229, 237, 235, 46), Color(229, 237, 235, 15)
local iconTop, iconBottom = Color(50, 54, 57, 161), Color(24, 27, 29, 214)

local iconBorderTop, iconBorderBottom = Color(223, 228, 225, 16), Color(223, 228, 225, 13)
local iconHover, iconBorderHover = Color(79, 85, 89, 194), Color(223, 228, 225, 105)
local iconHalfTop, iconHalfBottom = Color(223, 228, 225, 7), Color(223, 228, 225, 5)
local ghostActive = Color(18, 21, 26, 204)
local dangerFocus, dangerMiddle, dangerEnd = Color(195, 67, 49), Color(167, 36, 34), Color(129, 30, 28)
local dangerHover, dangerPressed = Color(222, 86, 69), Color(160, 31, 32)

local function paintSurface(kind, state, w, h, halfEdge)
local radius = S(2)
local hover, pressed, focus = state == "hover", state == "pressed", state == "focus"
if state == "disabled" then
if kind ~= "ghost" then R.Rect(0, 0, w, h, radius, C.raised) end
return C.disabled
end
if kind == "primary" or (kind == "icon" and focus) then
local fill = focus and C.focus or pressed and C.goldDown or hover and C.goldHover or C.gold
R.Rect(0, 0, w, h, radius, fill)
local split = math.floor(h * 0.6)
R.Gradient(0, 0, w, split, 0, accentTop, accentMiddle, true)
R.Gradient(0, split, w, h - split, 0, accentMiddle, accentBottom, true)
return C.onGold
elseif kind == "secondary" then
local top = focus and paperFocus or hover and C.white or pressed and paperBottom or paperTop
local bottom = focus and paperFocusBottom or hover and paperTop or paperBottom
R.Gradient(0, 0, w, h, radius, top, bottom, true)
if not focus then
local thickness = math.min(S(3), h)
R.Rect(0, h - thickness, w, thickness, 0, state == "selected" and C.gold or paperEdge)
end
return C.onGold
elseif kind == "danger" then
if focus then
local split = math.floor(w * 0.7)
R.Gradient(0, 0, split, h, 0, dangerFocus, dangerMiddle, false)
R.Gradient(split, 0, w - split, h, 0, dangerMiddle, dangerEnd, false)
else
local top = hover and dangerHover or pressed and dangerPressed or C.dangerTop
R.Gradient(0, 0, w, h, radius, top, hover and C.dangerHover or C.dangerBot, true)
end
elseif kind == "icon" then
if hover then
R.Rect(0, 0, w, h, 0, iconHover)
else
R.Gradient(0, 0, w, h, 0, iconTop, iconBottom, true)
end
if hover or state == "selected" then
R.Outline(0, 0, w, h, 0, hover and iconBorderHover or C.gold, 1)
elseif halfEdge then
R.Gradient(0, 1, 1, h - 2, 0, iconBorderTop, iconBorderBottom, true)
R.Gradient(w - 1, 1, 1, h - 2, 0, iconBorderTop, iconBorderBottom, true)
R.Rect(1, 0, w - 2, 2, 0, iconHalfTop)
R.Rect(1, h - 2, w - 2, 2, 0, iconHalfBottom)
else
R.GradientOutline(0, 0, w, h, 0, iconBorderTop, iconBorderBottom, 1)
end
elseif state == "selected" then
R.Rect(0, 0, w, h, radius, ghostActive)
return C.goldHover
elseif focus then
R.Gradient(0, 0, w, h, radius, C.selectedBot, C.selectedTop, false)
elseif hover then
R.Gradient(0, 0, w, h, radius, ghostTop, ghostBottom, true)
else
R.Rect(0, 0, w, h, radius, pressed and C.pressed or ghost)
end
return C.text
end

function skin:PaintButton(panel, w, h)
local kind = panel.paradoxVariant
if not variants[kind] or w <= 0 or h <= 0 or IsValid(panel.m_Image) then
return base.PaintButton(self, panel, w, h)
end

local state = UI.State(panel)
local ink = paintSurface(kind, state, w, h, panel.mrpHalfEdge)
panel:SetTextStyleColor(ink)
panel:UpdateFGColor()
local glyph = panel.paradoxIcon
local size = math.min(S(24), w, h)
if glyph then
UI.Icon(glyph, (w - size) * 0.5, (h - size) * 0.5, size, ink)
return
end

local split = kind == "primary" or kind == "danger"
local tail = S(48)
if not split and state ~= "focus" then return end
local textWidth = panel:GetContentSize()
if w < textWidth + (split and S(24) + tail or tail * 2) or h < S(32) then return end
if split then
if panel:GetContentAlignment() == 5 then
panel:SetContentAlignment(4)
panel:SetTextInset(S(16), 0)
end
if state ~= "disabled" then
R.Rect(w - tail, 0, tail, h, 0, kind == "danger" and dangerShade or actionShade)
end
end
local x, y = w - tail / 2, h / 2
local mark = kind == "danger" and "leave" or "forward"
if state == "focus" then
mark, size = "enter", math.min(S(22), h)
elseif state == "selected" and kind ~= "danger" then
mark = "check"
elseif state == "hover" and kind == "primary" then
mark, size = "advance", math.min(S(30), tail, h)
end
UI.Icon(mark, x - size / 2, y - size / 2, size, ink)
end


local box = {{}, {}, {}, {}, {}}
local function paintBox(x, y, side, cut, color)
box[1].x, box[1].y = x, y
box[2].x, box[2].y = x + side, y
box[3].x, box[3].y = x + side, y + side - cut
box[4].x, box[4].y = x + side - cut, y + side
box[5].x, box[5].y = x, y + side
surface.SetDrawColor(color)
surface.DrawPoly(box)
end

function skin:PaintCheckBox(panel, w, h)
local side = math.min(w, h, S(24))
if side < 6 then return base.PaintCheckBox(self, panel, w, h) end

local x, y = math.floor((w - side) / 2), math.floor((h - side) / 2)
local cut, stroke = math.Round(side * 5 / 24), math.Round(side / 12)
local checked = panel:GetChecked()
local ink = checked and C.gold or C.muted
if not panel:IsEnabled() then
ink = checked and C.disabled or C.border
elseif panel:HasFocus() then
ink = C.focus
elseif panel.Hovered then
ink = C.goldHover
end

draw.NoTexture()
paintBox(x, y, side, cut, ink)
if checked then
local glyph = math.Round(side * 2 / 3)
UI.Icon("check", x + (side - glyph) / 2, y + (side - glyph) / 2, glyph, C.onGold)
else
paintBox(x + stroke, y + stroke, side - 2 * stroke, math.max(1, cut - 1), C.input)
end
end

derma.DefineSkin("MilitaryRP", "MilitaryRP", skin)
UI.SetSkin("MilitaryRP")

concommand.Add("enable_paradox_ui", function(_, _, args)
if args[1] and args[1] ~= "0" and args[1] ~= "1" then return end
GetConVar("paradox_ui_enabled"):SetBool(args[1] ~= "0")
end)

