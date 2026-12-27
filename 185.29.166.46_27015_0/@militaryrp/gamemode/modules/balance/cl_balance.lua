-- oink.industries
-- lua source: @militaryrp/gamemode/modules/balance/cl_balance.lua
local Balance = ParadoxMRP.Balance
local UI = Paradox.UI

local NET_STATE = "ParadoxMRP:BalanceState"
local HUD_HOOK = "ParadoxMRP:BalanceHUD"

local hudAttached = false
local shade = Material("paradox_mrp/f4/radial_glow.png", "smooth")
local shadow = Color(0, 0, 0, 191)
local bandageMatrix = Matrix()
local bandagePosition = Vector()

local pivot = 32
local pivotOffset = Vector(-pivot, -pivot, 0)
bandageMatrix:SetAngles(Angle(0, -45, 0))


local function bandageLayer(cx, cy, color, S)
local R = UI.Renderer
bandagePosition:SetUnpacked(cx, cy, 0)
bandageMatrix:SetTranslation(bandagePosition)
bandageMatrix:Translate(pivotOffset)
cam.PushModelMatrix(bandageMatrix, true)
local w, h, line = S(26), S(11), S(2)
R.Outline(pivot - w / 2, pivot - h / 2, w, h, h / 2, color, line)
for side = -1, 1, 2 do
R.Rect(pivot + side * S(2.5) - line / 2, pivot - h / 2 + 1, line, h - 2, 0, color)
R.Rect(pivot + side * S(8) - line / 2, pivot - line / 2, line, line, line / 2, color)
end
cam.PopModelMatrix()
end

local function onHUDPaint()
local hud = ParadoxMRP.HUD
if not hud.ShouldDraw() then return end

local ply = LocalPlayer()
if not ply:InChar() then return end

local char = ply:GetChar()
local bonus = char and Balance.GetFactionBonus(char:GetFaction())
if not bonus then return end

local S, cl = UI.Scale, hud._cl
local theme = hud.Themes[bonus.minority]
local values, accent, white = bonus.hudValues, theme.accentLight, theme.text
local staff = ParadoxMRP.StaffMode
local cy = cl.indicatorTop()
if staff and staff.IsLocalActive() then cy = cy + S(44) end
local row = cy + S(34)
local text = cl.drawIndicatorText
local size = S(24)


if not shade:IsError() then
surface.SetMaterial(shade)
if bonus.minority == "russie" then
surface.SetDrawColor(13, 19, 11, 185)
else
surface.SetDrawColor(7, 16, 25, 185)
end
surface.DrawTexturedRect(-S(440), row - S(176), S(1275), S(324))
end

cl.drawIndicatorTitle("rank", "RENFORTS", cy, accent)
if values.xp == values.salary then
text("XP et solde", "body", S(191), cy, white)
text(values.xp, "action", S(288), cy, accent)
else
text("XP", "body", S(191), cy, white)
text(values.xp, "action", S(222), cy, accent)
text("Solde", "body", S(288), cy, white)
text(values.salary, "action", S(341), cy, accent)
end

cl.drawIconGlyphShadow("flag", S(32), row - S(12), size, white)
text("Capture", "body", S(62), row, white)
text(values.capture, "section", S(131), row, accent)
cl.drawIconGlyphShadow("clock", S(195), row - S(12), size, white)
text("Durée des soins", "body", S(225), row, white)
text(values.medical, "section", S(353), row, accent)


local width = cl.indicatorWidth
local capOffset = S(30) + math.max(S(26), width(values.bandage, "section") + S(6))
local x = S(419)
if x + capOffset + width(values.cap, "body") + S(12) > ScrW() * 0.5 - S(240) then
x, row = S(32), row + S(34)
end
bandageLayer(x + S(12) + 1, row + 1, shadow, S)
bandageLayer(x + S(12), row, white, S)
text(values.bandage, "section", x + S(30), row, accent)
text(values.cap, "body", x + capOffset, row, white)
end

local function setHUDAttached(attach)
if attach and not hudAttached then
hudAttached = true
hook.Add("HUDPaint", HUD_HOOK, onHUDPaint)
elseif not attach and hudAttached then
hudAttached = false
hook.Remove("HUDPaint", HUD_HOOK)
end
end

net.Receive(NET_STATE, function()
local france = net.ReadUInt(8)
local russie = net.ReadUInt(8)
local state = Balance.ApplyCounts(france, russie)

setHUDAttached(state.active)
hook.Run("ParadoxMRP:BalanceChanged", state)
end)

