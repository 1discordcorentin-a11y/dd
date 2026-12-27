-- oink.industries
-- lua source: @militaryrp/gamemode/modules/heliborne/cl_view.lua

local H = ParadoxMRP.Heliborne
local C = H.Config
local MRP, UI = ParadoxMRP, Paradox.UI

local view = {origin = Vector(), angles = Angle(), drawviewer = true, znear = 1.5}
local leaveFrom = Vector()


local BLACK = Color(0, 0, 0)
local wasSeated = false

local function cutTo(ply)
if H.Line(ply) and wasSeated then ply:ScreenFade(SCREENFADE.IN, BLACK, 0.25, 0.06) end

wasSeated = ply:InVehicle()
end

hook.Add("CalcView", "ParadoxMRP:Heliborne", function(ply, eye, angles, fov)
H.FirstPersonBody = false

if ply ~= LocalPlayer() then return end

cutTo(ply)

local line = H.Line(ply)


if H.IsDown(ply) or not ply:Alive() or MRP.ThirdPerson.IsEnabled() then return end

local calm = UI.Options.reducedMotion

if not line then
local release = H.Leaving(ply)

if not release then return end


view.origin = LerpVector(H.Ease(release * 1.4), leaveFrom, eye)
view.origin.z = view.origin.z - (calm and 0 or math.sin(math.min(release * 1.5, 1) * math.pi) * 7)
view.angles:SetUnpacked(angles.p, angles.y, angles.r)
view.fov = fov
H.FirstPersonBody = true

return view
end

H.FirstPersonBody = true

local state = H.Motion(ply)
local shake = calm and 0 or math.min(H.Speed(ply) / C.fastSpeed, 1) * 0.35
local now = CurTime()
view.origin = H.RiderEye(ply, state)
view.angles:SetUnpacked(angles.p + math.sin(now * 23) * shake, angles.y,
angles.r + math.sin(now * 13) * shake + (calm and 0 or state.roll * 0.35))
view.fov = fov
leaveFrom:Set(view.origin)

return view
end, HOOK_HIGH)

hook.Add("ShouldDrawLocalPlayer", "ParadoxMRP:Heliborne", function(ply)
if H.FirstPersonBody and (H.Line(ply) or H.Leaving(ply)) then return true end
end, HOOK_HIGH)



local lines = {}
local function hint(...)
table.Empty(lines)

for i = 1, select("#", ...) do lines[i] = select(i, ...) end
end

local function hasRiders(line)
for _, ply in player.Iterator() do
if H.Line(ply) == line then return true end
end
end

local function vehicleLine(ply)
local vehicle = ply:lvsGetVehicle()

if not H.Spec(vehicle) then return end

for line in pairs(H.All) do
if IsValid(line) and line:GetVehicle() == vehicle and line:GetCutAt() == 0 then return line, vehicle end
end
end


local function describe(ply)
hint()

if not ply:Alive() or H.IsDown(ply) then return end

if H.Line(ply) then
hint("ESPACE · Freiner     Z · Plus vite")

return "CORDE LISSE"
end

if not ply:InVehicle() then return end

local line, vehicle = vehicleLine(ply)

if not line then return end

if ply == vehicle:GetDriver() then
hint("Reste en stationnaire", "Même commande · Rentrer les cordes")
else
hint("E · Descendre à la corde")
end

return "CORDES SORTIES", hasRiders(line) and "Hommes en descente" or nil
end

local nextUpdate, title, value = 0, nil, nil
local shade, fade

hook.Add("HUDPaint", "ParadoxMRP:Heliborne", function()
local ply = LocalPlayer()

if not IsValid(ply) or not ply:GetChar() then return end

local now = RealTime()

if now >= nextUpdate then
nextUpdate = now + 0.1
title, value = describe(ply)
end

if not title then return end

local T, HUD = MRP.UI, MRP.HUD
local sw, sh = ScrW(), ScrH()
local scale = math.max(UI.Options.scale, math.min(sw / 1920, sh / 1080) * MRP.ClientSettings.State.appearance.scale)
local width, row = math.ceil(460 * scale), 24 * scale
local first, second = lines[1], lines[2]
local height = math.ceil(42 * scale + (first and row or 0) + (second and row or 0))
local left, top = math.floor((sw - width) * 0.5), math.floor(sh - 250 * scale - height)
local edge = math.ceil(50 * scale)
shade = shade or T.ThemeSwatch("canvas", 205)
fade = fade or T.ThemeSwatch("canvas", 0)
UI.Renderer.Gradient(left - edge, top, edge, height, 0, fade, shade, false)
UI.Renderer.Rect(left, top, width, height, 0, shade)
UI.Renderer.Gradient(left + width, top, edge, height, 0, shade, fade, false)

local y = top + 21 * scale
T.DrawText(title, "action", left, y, HUD.Colors.text, 0, 1)

if value then T.DrawText(value, "meta", left + width, y, HUD.GetTheme(ply).accent, 2, 1) end

y = y + row + 4 * scale

if first then T.DrawText(first, "body", sw * 0.5, y, HUD.Colors.text, 1, 1) y = y + row end
if second then T.DrawText(second, "meta", sw * 0.5, y, HUD.Colors.text, 1, 1) end
end)

