-- oink.industries
-- lua source: @aphone/_libs/_utilities/cl_frosted.lua

local scale = aphone.GUI.ScaledSize

local Frosted = {
Text = Color(242, 246, 249),
Muted = Color(175, 191, 204),
Accent = Color(85, 173, 255),
Surface = Color(20, 29, 41, 214),
Highlight = Color(38, 66, 98, 232),
Rim = Color(168, 212, 255, 52),
Scrim = Color(8, 13, 22, 162),
Badge = Color(237, 86, 94)
}

aphone.GUI.Frosted = Frosted

local FALLBACK_PALETTE = {
text = Color(242, 246, 249),
muted = Color(175, 191, 204),
accent = Color(192, 204, 214),
surface = Color(24, 31, 39, 214),
highlight = Color(54, 70, 86, 232),
rim = Color(192, 204, 214, 50),
scrim = Color(10, 14, 20, 162)
}

local solidFill = Color(20, 29, 41, 255)
local indicatorShadow = Color(6, 11, 24, 164)
local disabledText = Color(151, 167, 193)
local lockShade = Material("akulla/aphone/frosted/lock_shade.png", "smooth")
local shadeFallback = Material("vgui/gradient-u")
local blurSizeX, blurSizeY = 128, 256
local kernel = {1, 4, 6, 4, 1}
local blurSource, blurTarget, blurMaterial
local activeFactionKey

local function copyColor(target, src, alphaOverride)
if not src then return end

target.r = src.r
target.g = src.g
target.b = src.b
target.a = alphaOverride or src.a or 255
end

local function detectFactionKey()
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetFactionKey then
return ParadoxMRP.APhone.GetFactionKey()
end

local ply = LocalPlayer()

if IsValid(ply) and ply.GetChar then
local char = ply:GetChar()
local fac = char and char.GetFaction and char:GetFaction() or ""

if fac ~= "" and ParadoxMRP and ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(fac) then
return fac
end
end

return "neutral"
end

local function resolveThemeSource(key)
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetThemeColors then
return ParadoxMRP.APhone.GetThemeColors(key)
end

local palettes = ParadoxMRP and ParadoxMRP.Palettes

if palettes and palettes.GetFactionPreviewColors then
local base = palettes.GetFactionPreviewColors(key)

if base then
return {
text = base.text,
muted = base.muted,
accent = base.gold,
surface = base.surface,
highlight = base.selected,
rim = base.goldHover or base.gold,
scrim = base.canvas
}
end
end

return FALLBACK_PALETTE
end

function Frosted.SyncFactionTheme(forcedKey)
local key = forcedKey or detectFactionKey()

if key == activeFactionKey and not forcedKey then return key end

activeFactionKey = key
local preset = resolveThemeSource(key)

copyColor(Frosted.Text, preset.text, 255)
copyColor(Frosted.Muted, preset.muted, 255)
copyColor(Frosted.Accent, preset.accent, 255)
copyColor(Frosted.Surface, preset.surface, 214)
copyColor(Frosted.Highlight, preset.highlight, 232)
copyColor(Frosted.Rim, preset.rim, 52)
copyColor(Frosted.Scrim, preset.scrim, 162)

return key
end

hook.Add("Paradox.UIThemeChanged", "APhone_FrostThemeSync", function()
Frosted.SyncFactionTheme(detectFactionKey())
end)
hook.Add("Paradox.UIPaletteChanged", "APhone_FrostThemeSync", function()
Frosted.SyncFactionTheme(detectFactionKey())
end)

function Frosted.ReduceTransparency()
return aphone:GetParameters("Core", "ReduceTransparency", false)
end

hook.Add("PreRender", "APhone_FrostWallpaper", function()
if not IsValid(aphone.MainDerma) then return end

Frosted.SyncFactionTheme()

if Frosted.ReduceTransparency() then return end

local source = aphone.GUI.GetBackground()

if not source or source:IsError() or source == blurSource then return end

if not blurTarget then
blurTarget = GetRenderTarget("aphone_frosted_wallpaper", blurSizeX, blurSizeY)
blurMaterial = CreateMaterial("aphone_frosted_wallpaper_mat", "UnlitGeneric", {
["$basetexture"] = blurTarget:GetName(),
["$translucent"] = "1",
["$vertexalpha"] = "1",
["$vertexcolor"] = "1",
["$ignorez"] = "1"
})
end


render.PushRenderTarget(blurTarget)
render.Clear(18, 27, 38, 255)
render.OverrideAlphaWriteEnable(true, false)
cam.Start2D()
surface.SetMaterial(source)
local accumulated = 0

for row, yWeight in ipairs(kernel) do
for column, xWeight in ipairs(kernel) do
local weight = xWeight * yWeight
accumulated = accumulated + weight
local u = (column - 3) * 0.015
local v = (row - 3) * 0.007
surface.SetDrawColor(255, 255, 255, math.Round(255 * weight / accumulated))
surface.DrawTexturedRectUV(0, 0, blurSizeX, blurSizeY, u, v, 1 + u, 1 + v)
end
end
cam.End2D()
render.OverrideAlphaWriteEnable(false)
render.PopRenderTarget()
blurSource = source
end)

function Frosted.BlurredWallpaper()
if Frosted.ReduceTransparency() or aphone.GUI.GetBackground() ~= blurSource then return end

return blurMaterial
end

function Frosted.Glass(x, y, w, h, radius, fill)
if w <= 2 or h <= 2 then return end

radius = math.min(scale(radius), h / 2, w / 2)
draw.RoundedBox(radius, x, y, w, h, Frosted.Rim)
fill = fill or Frosted.Surface

if Frosted.ReduceTransparency() then
solidFill.r = fill.r
solidFill.g = fill.g
solidFill.b = fill.b
solidFill.a = 255
fill = solidFill
end

draw.RoundedBox(math.max(0, radius - 1), x + 1, y + 1, w - 2, h - 2, fill)
end

function Frosted.Wallpaper(w, h, tint)
local mat = aphone.GUI.GetBackground(w > h)

if not mat or mat:IsError() then return end

surface.SetMaterial(mat)
surface.SetDrawColor(color_white)

local imgW, imgH = mat:Width(), mat:Height()

if imgW > 0 and imgH > 0 and w > 0 and h > 0 then
local cover = math.max(w / imgW, h / imgH)
local uSpan = w / (imgW * cover)
local vSpan = h / (imgH * cover)
local u0 = (1 - uSpan) * 0.5
local v0 = (1 - vSpan) * 0.5
surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u0 + uSpan, v0 + vSpan)
else
surface.DrawTexturedRect(0, 0, w, h)
end

if tint then
surface.SetDrawColor(Frosted.Scrim)
surface.DrawRect(0, 0, w, h)
end
end

function Frosted.LockBackdrop(w, h)
local backdrop = Frosted.BlurredWallpaper()

if backdrop then
surface.SetMaterial(backdrop)
local strips = 18
local height = h * 0.48

for i = 0, strips - 1 do
local top = math.floor(height * i / strips)
local bottom = math.floor(height * (i + 1) / strips)
local fade = 1 - i / strips
surface.SetDrawColor(255, 255, 255, math.Round(171 * fade * fade))
surface.DrawTexturedRectUV(0, top, w, bottom - top, 0, top / h, 1, bottom / h)
end
end

local reduced = Frosted.ReduceTransparency()
local fallback = lockShade:IsError()
local shade

if fallback then
shade = reduced and 239 or 217
else
shade = reduced and 186 or 161
end

surface.SetDrawColor(Frosted.Scrim.r, Frosted.Scrim.g, Frosted.Scrim.b, shade)
surface.SetMaterial(fallback and shadeFallback or lockShade)
surface.DrawTexturedRect(0, 0, w, math.floor(h * (fallback and 0.8 or 0.56)))
end

function Frosted.Date(now)
return aphone.L(os.date("%A", now)) .. " " .. os.date("%d", now) .. " " .. aphone.L(os.date("%B", now))
end

function Frosted.FitText(text, font, width)
if not isstring(text) then return "" end

if ParadoxMRP and ParadoxMRP.UI and ParadoxMRP.UI.FitText then
return ParadoxMRP.UI.FitText(text, font, width)
end

surface.SetFont(font)

if surface.GetTextSize(text) <= width then return text end

local low, high = 0, utf8.len(text) or 0

while low < high do
local middle = math.ceil((low + high) / 2)

if surface.GetTextSize(utf8.sub(text, 1, middle) .. "…") <= width then
low = middle
else
high = middle - 1
end
end

return (low > 0 and utf8.sub(text, 1, low) or "") .. "…"
end

function Frosted.Button(parent, label, action, primary)
local button = vgui.Create("DButton", parent)
button:SetText(label)
button:SetFont(aphone:GetFont("Little2"))
button:SetTextColor(Frosted.Text)
button.DoClick = action

function button:Paint(w, h)
local highlighted = self:IsEnabled() and (primary or self:IsHovered())
self:SetTextColor(self:IsEnabled() and Frosted.Text or disabledText)
Frosted.Glass(0, 0, w, h, 18, highlighted and Frosted.Highlight or nil)
end

return button
end

function Frosted.HomeIndicator(button, w, h)
local width = math.min(w, scale(118))
local height = math.max(3, scale(5))
local x = (w - width) / 2
local y = (h - height) / 2

draw.RoundedBox(height, x - 1, y - 1, width + 2, height + 2, indicatorShadow)
draw.RoundedBox(height, x, y, width, height, button:IsHovered() and Frosted.Accent or Frosted.Text)
end

