-- oink.industries
-- lua source: @aphone/_libs/_utilities/cl__gui.lua

aphone.GUI = aphone.GUI or {}

function aphone:Is2D()
return aphone:GetParameters("Core", "2D", false)
end

function aphone.GUI.IsFlatMode()
return aphone:GetParameters("Core", "FlatMode", false) == true and not aphone.Horizontal
end

function aphone.GUI.GetOrientation()
if aphone.Horizontal then return "landscape" end

if aphone.GUI.IsFlatMode() then return "flat" end

return "portrait"
end

function aphone.GUI.GetPhoneDimensions()
if aphone.Horizontal then return 855, 400, "landscape" end

if aphone:Is2D() and aphone.GUI.IsFlatMode() then return 260, 556, "flat" end

return 400, 855, aphone.GUI.IsFlatMode() and "flat" or "portrait"
end

function aphone.GUI.SetOrientation(mode)
if mode == "landscape" then
aphone:ChangeParameters("Core", "FlatMode", false, true)
aphone.RequestAnim(2)
elseif mode == "flat" then
if aphone.Horizontal then aphone.RequestAnim(1) end

aphone:ChangeParameters("Core", "FlatMode", true)
else
aphone:ChangeParameters("Core", "FlatMode", false, true)

if aphone.Horizontal then
aphone.RequestAnim(1)
elseif IsValid(aphone.MainDerma) then
gui.EnableScreenClicker(false)
aphone.MainDerma:Remove()
end
end
end

local ratioH = ScrH() / 1080
local ratioW = ScrW() / 1920
local ratio = ratioH < ratioW and ratioH or ratioW

hook.Add("OnScreenSizeChanged", "APhone_RefreshRatio", function()
ratioH = ScrH() / 1080
ratioW = ScrW() / 1920
local newRatio = ratioH < ratioW and ratioH or ratioW

if newRatio == ratio then return end

ratio = newRatio
end)

function aphone.GUI.ScaledSize(a, b, c, d, ...)
if a == nil then return end

local factor = ratio * (aphone:Is2D() and 0.65 or 1)

if b == nil then return a * factor end

if c == nil then return a * factor, b * factor end

if d == nil then return a * factor, b * factor, c * factor end

local extraCount = select("#", ...)

if extraCount == 0 then
return a * factor, b * factor, c * factor, d * factor
end

local args = {a * factor, b * factor, c * factor, d * factor}

for i = 1, extraCount do
args[4 + i] = select(i, ...) * factor
end

return unpack(args)
end

function aphone.GUI.ScaledSizeX(num)
return aphone.GUI.ScaledSize(num)
end

function aphone.GUI.ScaledSizeY(num)
return aphone.GUI.ScaledSize(num)
end

local panelMeta = FindMetaTable("Panel")

function panelMeta:aphone_RemoveCursor()
if aphone:Is2D() then return end

for _, child in ipairs(self:GetChildren()) do
child:aphone_RemoveCursor()
end

self:SetCursor("blank")
self:SetTooltip(false)
end

local CIRCLE_COS = {}
local CIRCLE_SIN = {}

for i = 1, 360 do
local rad = math.rad(i)
CIRCLE_COS[i] = math.cos(rad)
CIRCLE_SIN[i] = math.sin(rad)
end

function aphone.GUI.GenerateCircle(x, y, r, out)
local circle = out or {}

for i = 1, 360 do
local pt = circle[i]

if pt then
pt.x = x + CIRCLE_COS[i] * r
pt.y = y + CIRCLE_SIN[i] * r
else
circle[i] = {
x = x + CIRCLE_COS[i] * r,
y = y + CIRCLE_SIN[i] * r
}
end
end

return circle
end

function aphone.GUI.RoundedBox(x, y, w, h, r)
local pts = {}
local xCorner = (x + w) - r
local yCorner = y + r

for i = 270, 360 do
local rad = math.rad(i)
pts[#pts + 1] = {
x = xCorner + math.cos(rad) * r,
y = yCorner + math.sin(rad) * r
}
end

xCorner = (x + w) - r
yCorner = (y + h) - r

for i = 0, 90 do
local rad = math.rad(i)
pts[#pts + 1] = {
x = xCorner + math.cos(rad) * r,
y = yCorner + math.sin(rad) * r
}
end

xCorner = x + r
yCorner = (y + h) - r

for i = 90, 180 do
local rad = math.rad(i)
pts[#pts + 1] = {
x = xCorner + math.cos(rad) * r,
y = yCorner + math.sin(rad) * r
}
end

xCorner = x + r
yCorner = y + r

for i = 180, 270 do
local rad = math.rad(i)
pts[#pts + 1] = {
x = xCorner + math.cos(rad) * r,
y = yCorner + math.sin(rad) * r
}
end

return pts
end

local function charWrap(text, remainingWidth, maxWidth)
local totalWidth = 0

text = text:gsub(".", function(char)
totalWidth = totalWidth + surface.GetTextSize(char)

if totalWidth >= remainingWidth then
totalWidth = surface.GetTextSize(char)
remainingWidth = maxWidth

return "\n" .. char
end

return char
end)

return text, totalWidth
end

function aphone.GUI.WrapText(text, font, maxWidth)
local totalWidth = 0
surface.SetFont(font)
local spaceWidth = surface.GetTextSize(" ")

text = text:gsub("(%s?[%S]+)", function(word)
local char = string.sub(word, 1, 1)

if char == "\n" or char == "\t" then
totalWidth = 0
end

local wordLen = surface.GetTextSize(word)
totalWidth = totalWidth + wordLen

if wordLen >= maxWidth then
local splitWord, splitPoint = charWrap(word, maxWidth - (totalWidth - wordLen), maxWidth)
totalWidth = splitPoint

return splitWord
elseif totalWidth < maxWidth then
return word
end

if char == " " then
totalWidth = wordLen - spaceWidth

return "\n" .. string.sub(word, 2)
end

totalWidth = wordLen

return "\n" .. word
end)

return text
end

