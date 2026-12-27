-- oink.industries
-- lua source: @aphone/apps/camera/cl_main.lua
local APP = {}

APP.name = aphone.L("Camera")
APP.icon = "akulla/aphone/app_camera.png"
APP.Default = true


local dir = "aphone/" .. string.Replace(game.GetIPAddress(), ":", "_") .. "/"

local scale = aphone.GUI.ScaledSize
local minZoom, normalZoom, maxZoom = 5, 10, 40
local zoomTenths = normalZoom
local zoomAccent = Color(255, 215, 112)
local tickColor = Color(255, 255, 255, 162)
local outline = Color(12, 16, 22, 208)
local shutterClr = Color(200, 200, 200)

local function zoomLabel(tenths)
local value = string.format("%g", tenths / 10)
if aphone.Language == "french" then value = value:gsub("%.", ",") end
return "×" .. value
end

local function reset_rt()
aphone.RenderView_End("camera_2d")
aphone.RenderView_End("camera2_2d")
aphone.RenderView_End("camera_3d")
aphone.RenderView_End("camera2_3d")
end

function APP:Open(main, main_x, main_y, horizontal)
reset_rt()
local last_screen = 0
local viewZoom = zoomTenths / 10
local smileys = false
local font_svg40 = aphone:GetFont("SVG_40")
local font_svg60 = aphone:GetFont("SVG_60")
local selfie_mode = false
local statename = aphone:Is2D() and "2d" or "3d"
local renderName = "camera" .. (horizontal and "2_" or "_") .. statename

function main:OnMouseWheeled(delta)
zoomTenths = math.Clamp(zoomTenths + delta, minZoom, maxZoom)
return true
end

function main:Paint(w, h)
local targetZoom = zoomTenths / 10
viewZoom = Lerp(1 - math.exp(-28 * RealFrameTime()), viewZoom, targetZoom)
if math.abs(viewZoom - targetZoom) < 0.001 then viewZoom = targetZoom end

local ang = LocalPlayer():EyeAngles()
local eye = EyePos()
local pos = selfie_mode and aphone.WM_Pos or eye
if selfie_mode then ang = (ang:Forward() * -1):Angle() end

local target = pos + ang:Forward() * 10
if selfie_mode then target = target + ang:Up() * 3 end
local trace = util.TraceLine({
start = eye,
endpos = target,
collisiongroup = COLLISION_GROUP_WORLD,
})

aphone.RenderView_Start(renderName, {
origin = trace.HitPos,
angles = ang,
fov = math.deg(2 * math.atan(1 / viewZoom)),
x = 0, y = 0,
w = w, h = h,
drawviewmodel = selfie_mode,
Smileys = smileys,
})

local mat = aphone.RenderView_RequestTexture(renderName)
if mat then
surface.SetDrawColor(color_white)
surface.SetMaterial(mat)
surface.DrawTexturedRect(0, 0, w, h)
end
end

function main:PaintOver(w, h)
local t = CurTime() - last_screen

if t < 0.5 then
surface.SetDrawColor(255, 255, 255, 255 * (1 - t * 2))
surface.DrawRect(0, 0, w, h)
end
end

local but = vgui.Create("DButton", main)
but:Dock(BOTTOM)
local shutterMargin = (main_x - scale(74)) / 2
but:SetTall(scale(60))
but:DockMargin(shutterMargin, 0, shutterMargin, scale(8))
but:SetText("")

function but:DoClick()
local dir_final = dir .. os.date( "%Y-%m-%d-%H-%M-%S" , os.time() )
aphone.RenderView_RequestScreenshot(renderName, dir_final, true)
last_screen = CurTime()
end

function but:Paint(w, h)
self.aphone_amt = self.aphone_amt or 0
self.aphone_lastcheck = self.aphone_lastcheck or CurTime()

local dif = (CurTime() - self.aphone_lastcheck) * 4
self.aphone_amt = math.Clamp(self.aphone_amt + (self.Hovered and dif or -dif), 0, 1)
self.aphone_lastcheck = CurTime()

local r = Lerp(self.aphone_amt, 200, 255)
local gb = Lerp(self.aphone_amt, 200, 100)


draw.SimpleText("d", font_svg60, w / 2, h / 2, color_white, 1, 1)

shutterClr.r, shutterClr.g, shutterClr.b = r, gb, gb
draw.SimpleText("d", font_svg40, w / 2, h / 2, shutterClr, 1, 1)
end

local ruler = vgui.Create("DButton", main)
local rulerMargin = math.max(scale(15), (main_x - scale(354)) / 2)
ruler:Dock(BOTTOM)
ruler:DockMargin(rulerMargin, 0, rulerMargin, scale(6))
ruler:SetTall(scale(66))
ruler:SetText("")

local endsInset = scale(26)
local markFont = aphone:GetFont("Roboto18_500")
local zoomFont = aphone:GetFont("Little2")
local landmarks = {}
for _, value in ipairs({5, 10, 20, 30, 40}) do
landmarks[value] = zoomLabel(value)
end

function ruler:OnMouseWheeled(delta)
return main:OnMouseWheeled(delta)
end

function ruler:DoClick()
local span = self:GetWide() - endsInset * 2
if span <= 0 then return end
local x = self:CursorPos()
local fraction = math.Clamp((x - endsInset) / span, 0, 1)
zoomTenths = math.Round(minZoom + fraction * (maxZoom - minZoom))
end

function ruler:Paint(w, h)
local span = w - endsInset * 2
if span <= 0 then return end

local tickY = h * 0.51
local edge = math.max(1, scale(1))
local step = span / (maxZoom - minZoom)
for value = minZoom, maxZoom do
local x = endsInset + (value - minZoom) * step
local label = landmarks[value]
local length = scale(label and 13 or (value % 5 == 0 and 8 or 5))
surface.SetDrawColor(outline)
surface.DrawRect(x - edge, tickY - length / 2 - 1, edge * 3, length + 2)
surface.SetDrawColor(label and color_white or tickColor)
surface.DrawRect(x, tickY - length / 2, edge, length)
if label then
draw.SimpleTextOutlined(label, markFont, x, h * 0.82, color_white,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, edge, outline)
end
end

local x = endsInset + (viewZoom * 10 - minZoom) * step
local width, length = math.max(2, scale(3)), scale(21)
surface.SetDrawColor(outline)
surface.DrawRect(x - width / 2 - edge, tickY - length / 2 - edge, width + edge * 2, length + edge * 2)
surface.SetDrawColor(zoomAccent)
surface.DrawRect(x - width / 2, tickY - length / 2, width, length)
draw.SimpleTextOutlined(zoomLabel(zoomTenths), zoomFont, x, h * 0.17, zoomAccent,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, edge, outline)
end

surface.SetFont(font_svg40)

local rotate = main:Add("DLabel")
rotate:SetPos(main_x * 0.75, horizontal and main_y*0.2 or main_y*0.15)
rotate:SetText("j")
rotate:SetFont(font_svg40)
rotate:Phone_AlphaHover()
rotate:SetSize(surface.GetTextSize("j"))
rotate:SetMouseInputEnabled(true)

function rotate:DoClick()
selfie_mode = !selfie_mode
end

if !aphone.disable_smileycamera then
local smileybut = main:Add("DLabel")
smileybut:SetPos(main_x * 0.75, (horizontal and main_y*0.2 or main_y*0.15) + rotate:GetTall())
smileybut:SetText("6")
smileybut:SetFont(font_svg40)
smileybut:Phone_AlphaHover()
smileybut:SetSize(surface.GetTextSize("j"))
smileybut:SetMouseInputEnabled(true)

function smileybut:DoClick()
smileys = !smileys
end
end

main:aphone_RemoveCursor()
end

function APP:Open2D(main, main_x, main_y)
self:Open(main, main_x, main_y, true)
end

function APP:OnClose()
zoomTenths = normalZoom
reset_rt()
end

aphone.RegisterApp(APP)
