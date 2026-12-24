-- oink.industries
-- lua source: addons/ld_pretorien/lua/entities/ld_pretorien_pod/cl_init.lua
include("shared.lua")

local shell = Color(63, 74, 81)
local edge = Color(116, 128, 132)
local dark = Color(23, 29, 34)
local brass = Color(183, 142, 84)
local idle = Color(100, 114, 120)
local ready = Color(119, 207, 165)
local charge = Color(253, 192, 95)
-- La dalle et les marquages restent au ras du sol. Aucun retour.
function ENT:Initialize()
    self:BuildFrame()
end

-- Repères locaux du cercle de charge et des quatre panneaux de lecture.
local ticks, panels = {}, {}
for i = 1, 32 do
    local yaw = (i - 1) * 360 / 32
    local a = math.rad(yaw)
    ticks[i] = {pos = Vector(math.cos(a) * 25, math.sin(a) * 25, 2.12), yaw = yaw}
end
for i = 1, 4 do
    local yaw = (i - 1) * 90
    local a = math.rad(yaw)
    panels[i] = {pos = Vector(math.cos(a) * 34.5, math.sin(a) * 34.5, 2.2), yaw = yaw + 90}
end

-- Affiche l'état à plat, lisible depuis chaque côté (string, Color). Aucun retour.
function ENT:DrawPanels(label, light)
    local ui = rawget(_G, "LDUI")
    if not ui or not ui.PaintBevel then return end
    local s, c = ui.S, ui.C
    local scale = 0.1 * 1080 / ScrH()
    local prompt = "GP–01   /   GARDE PRÉTORIEN"
    if self:GetChargeEnd() > 0 then
        prompt = "RESTEZ À PROXIMITÉ"
    elseif IsValid(self:GetGuard()) then
        prompt = "[E]  ACTIVER  /  ADMINISTRATEUR"
    elseif self:GetReleaseEnd() <= CurTime() and LocalPlayer():Team() == TEAM_PRETORIEN then
        prompt = "[E]  MISE EN VEILLE"
    end
    for _, panel in ipairs(panels) do
        local ang = self:LocalToWorldAngles(Angle(0, panel.yaw, 0))
        cam.Start3D2D(self:LocalToWorld(panel.pos), ang, scale)
            ui.PaintBevel(-s(220), -s(59), s(440), s(118), s(12), c.void, c.borderHover)
            draw.SimpleText(label, "LD.Display", 0, -s(24), light, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(prompt, "LD.Subhead", 0, s(22), c.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

local tickMin, tickMax = Vector(-2, -1.9, -0.07), Vector(2, 1.9, 0.07)
local r = ENT.HalfSize
local baseMin, baseMax = Vector(-r, -r, 0), Vector(r, r, ENT.Height)
local topMin, topMax = Vector(-r + 1, -r + 1, 1.9), Vector(r - 1, r - 1, 2.04)
local padMin, padMax = Vector(-15, -15, 2.05), Vector(15, 15, 2.1)

-- Anime le cercle sur l'horloge du serveur pendant les huit secondes. Aucun retour.
function ENT:Draw()
    local pos, ang = self:GetPos(), self:GetAngles()
    local occupied = IsValid(self:GetGuard())
    local fraction, light, label = 0, idle, "SOCLE LIBRE"
    if self:GetChargeEnd() > 0 then
        fraction = math.Clamp(1 - (self:GetChargeEnd() - CurTime()) / self.Duration, 0, 1)
        light = charge
        label = ("ACTIVATION    %03d %%"):format(math.floor(100 * fraction))
    elseif occupied then
        light, label = brass, "EN VEILLE"
    elseif self:GetReleaseEnd() > CurTime() then
        fraction, light, label = 1, ready, "UNITÉ ACTIVE"
    end

    render.SetColorMaterial()
    render.DrawBox(pos, ang, baseMin, baseMax, edge)
    render.DrawBox(pos, ang, topMin, topMax, shell)
    render.DrawBox(pos, ang, padMin, padMax, dark)
    if EyePos():DistToSqr(pos) > 650 * 650 then return end
    for i, tick in ipairs(ticks) do
        local lit = i <= fraction * #ticks or (self:GetChargeEnd() == 0 and i % 4 == 1)
        local rotation = self:LocalToWorldAngles(Angle(0, tick.yaw, 0))
        render.DrawBox(self:LocalToWorld(tick.pos), rotation, tickMin, tickMax, lit and light or dark)
    end
    self:DrawPanels(label, light)
end

