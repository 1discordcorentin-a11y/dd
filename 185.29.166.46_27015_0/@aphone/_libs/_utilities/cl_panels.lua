-- oink.industries
-- lua source: @aphone/_libs/_utilities/cl_panels.lua
local meta = FindMetaTable("Panel")

function meta:Phone_AskTextEntry(text, max_char, panel_resize, panel_wide, only_resizetargetpnl)

local pnl = self
local hit_me = vgui.Create("EditablePanel")
hit_me:SetSize(ScrW(), ScrH())
hit_me:SetMouseInputEnabled(true)

local good, err = pcall(function()
local t = vgui.Create("DTextEntry", hit_me)
t:MakePopup()
t:SetSize(ScrW(), ScrH())
t:SetAlpha(0)
t:SetMultiline(false)
t:SetValue(text or "")
t.aphone_dontmiddlemouse = true

if placeholder then
t:SetPlaceholderText(placeholder)
end

pnl.oldsize_text = pnl.oldsize_text or pnl:GetTall()

if panel_resize then
panel_resize.oldsize_text = panel_resize.oldsize_text or panel_resize:GetTall()
end

local oldsize = pnl.oldsize_text

surface.SetFont(pnl:GetFont())
local txt_w = surface.GetTextSize("... | ")

local block_change = false
function t:OnChange()
if block_change then return end

local txt = self:GetValue() or ""
local cursorpos = self:GetCaretPos()

txt = utf8.sub(txt, 1, cursorpos) .. "|" .. utf8.sub(txt, cursorpos + 1)

pnl:SetText(txt)

if IsValid(pnl) and pnl.textChange then
pnl:textChange(self:GetValue())
end

if panel_resize then

local wrapped_text = aphone.GUI.WrapText(pnl:GetText(), pnl:GetFont(), (panel_wide or pnl:GetWide()) - txt_w) or "o"
local splitted_tbl = string.Split( tostring(wrapped_text), "\n" )
table.remove(splitted_tbl, 1)


if not table.IsEmpty(splitted_tbl) then
pnl:SetText(wrapped_text)
end

local wrapped_size = select(2, surface.GetTextSize(wrapped_text))

if wrapped_size < oldsize then
if not only_resizetargetpnl then
pnl:SetTall(oldsize)
end

panel_resize:SetTall(panel_resize.oldsize_text)
else
if not only_resizetargetpnl then
pnl:SetTall(oldsize + select(2, surface.GetTextSize(wrapped_text)))
end

panel_resize:SetTall(panel_resize.oldsize_text + select(2, surface.GetTextSize(wrapped_text)))
end
end
end

if max_char then
function t:AllowInput()
return string.len(self:GetValue()) > max_char
end
end

local old_caret = t:GetCaretPos()

function t:Think()
if not IsValid(pnl) then
hit_me:Remove()

return
end

if old_caret ~= t:GetCaretPos() then
self:OnChange()

if pnl:GetName() ~= "DTextEntry" then
old_caret = t:GetCaretPos()
else
pnl:SetCaretPos(self:GetCaretPos())
end
old_caret = t:GetCaretPos()
end
end

function t:OnEnter()
block_change = true
pnl:SetText(self:GetValue())
if IsValid(pnl) and pnl.textEnd then
pnl:textEnd(self:GetValue(), aphone.GUI.WrapText(pnl:GetText(), pnl:GetFont(), (panel_wide or pnl:GetWide()) - txt_w))
end
hit_me:Remove()
end

function t:OnMousePressed()
if t.OnEnter then
t:OnEnter()
end
end


t:OnChange()
hit_me:aphone_RemoveCursor()

return t
end )

if not good then
aphone.AddNotif("alert", aphone.L("Error_FailedTextScreen"), 3)
hit_me:Remove()
ErrorNoHaltWithStack(err)
end
end

function meta:Phone_AlphaHover()
function self:OnCursorEntered()
self:SetTextColor(aphone:Color("Text_White"))
end

function self:OnCursorExited()
self:SetTextColor(aphone:Color("Text_White120"))
end

self:SetTextColor(aphone:Color("Text_White120"))
end

local statusDarkInk = Color(18, 30, 48)
local WIFI_STEPS = 10
local WIFI_ARC_RADII = {0.38, 0.66, 0.94}
local WIFI_ARC_COS = {}
local WIFI_ARC_SIN = {}

for i = 0, WIFI_STEPS do
local rad = math.rad(-135 + (90 * i / WIFI_STEPS))
WIFI_ARC_COS[i] = math.cos(rad)
WIFI_ARC_SIN[i] = math.sin(rad)
end

local wifiQuad = {
{x = 0, y = 0},
{x = 0, y = 0},
{x = 0, y = 0},
{x = 0, y = 0}
}

local function drawWifiIcon(cx, cy, size, color)
local baseY = cy + size * 0.44
local halfT = math.max(0.85, size * 0.068)

draw.NoTexture()
surface.SetDrawColor(color)

for a = 1, 3 do
local r = size * WIFI_ARC_RADII[a]
local outerR = r + halfT
local innerR = math.max(0, r - halfT)

for i = 0, WIFI_STEPS - 1 do
local c0, s0 = WIFI_ARC_COS[i], WIFI_ARC_SIN[i]
local c1, s1 = WIFI_ARC_COS[i + 1], WIFI_ARC_SIN[i + 1]

wifiQuad[1].x, wifiQuad[1].y = cx + c0 * outerR, baseY + s0 * outerR
wifiQuad[2].x, wifiQuad[2].y = cx + c1 * outerR, baseY + s1 * outerR
wifiQuad[3].x, wifiQuad[3].y = cx + c1 * innerR, baseY + s1 * innerR
wifiQuad[4].x, wifiQuad[4].y = cx + c0 * innerR, baseY + s0 * innerR
surface.DrawPoly(wifiQuad)
end
end

local dotR = math.max(1.5, size * 0.12)
draw.RoundedBox(math.floor(dotR), cx - dotR, baseY - dotR, dotR * 2, dotR * 2, color)
end

function meta:Phone_DrawTop(w, h, dark, hideTime)
local scale = aphone.GUI.ScaledSize
local textColor = dark and statusDarkInk or color_white
local font = aphone:GetFont("Little2")
local iconFont = aphone:GetFont("SVG_25")
local status = vgui.Create("DPanel", self)
status:SetSize(w, math.min(h, scale(42)))
status:SetZPos(12)
status:SetMouseInputEnabled(false)

local minute, time

if not hideTime then
function status:Think()
local now = os.time()
local currentMinute = math.floor(now / 60)

if currentMinute == minute then return end

minute = currentMinute
time = os.date("%H:%M", now)
end

status:Think()
end

function status:Paint(width, height)
local y = height / 2

if time then
draw.SimpleText(time, font, scale(28), y, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

drawWifiIcon(width - scale(36), y, scale(15), textColor)

if IsValid(aphone.My_Radio) then
draw.SimpleText("p", iconFont, width - scale(64), y, textColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end
end

