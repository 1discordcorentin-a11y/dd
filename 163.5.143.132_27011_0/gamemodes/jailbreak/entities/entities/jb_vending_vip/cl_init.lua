-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_vending_vip/cl_init.lua
include("shared.lua")

-- Everything that makes the machine look special is drawn here, on the client: turning rays and glow behind it,
-- a ring on the floor, a turning coin above, sparks, a light, a quiet shimmering hum. Nothing is drawn when far away.
local cvVolume = CreateClientConVar("jb_vip_volume", "0.5", true, false, "Volume du distributeur VIP (0 à 1)", 0, 1)
local GLOW = Material("sprites/light_glow02_add")
local ADD = CreateMaterial("jb_vip_add", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
local SOLID = CreateMaterial("jb_vip_solid", "UnlitGeneric", { ["$basetexture"] = "vgui/white", ["$vertexcolor"] = "1", ["$nocull"] = "1" })
local UP = Vector(0, 0, 1)

local function V(pos, c, a) mesh.Position(pos) mesh.Color(c.r, c.g, c.b, a) mesh.AdvanceVertex() end

function ENT:Initialize()
    local r = 90 -- the rays go out of the model: without this they vanish at the edge of the screen
    self:SetRenderBounds(self:OBBMins() - Vector(r, r, 10), self:OBBMaxs() + Vector(r, r, r))
end

function ENT:Draw() self:DrawModel() end

local function Rays(center, right, up, color, alpha, t)
    render.SetMaterial(ADD)
    mesh.Begin(MATERIAL_TRIANGLES, 12)
    for i = 0, 11 do
        local a, w = i / 12 * math.pi * 2 + t * 0.16, i % 2 == 0 and 0.10 or 0.05
        local len = i % 2 == 0 and 92 or 74
        V(center, color, 70 * alpha)
        V(center + (right * math.cos(a - w) + up * math.sin(a - w)) * len, color, 0)
        V(center + (right * math.cos(a + w) + up * math.sin(a + w)) * len, color, 0)
    end
    mesh.End()
end

local function Ring(center, r1, r2, color, alpha, dashes, turn)
    render.SetMaterial(ADD)
    local n = 48
    mesh.Begin(MATERIAL_TRIANGLES, n * 2)
    for i = 0, n - 1 do
        local a = (not dashes or i % 3 < 2) and alpha or 0
        local x, y = i / n * math.pi * 2 + turn, (i + 1) / n * math.pi * 2 + turn
        local p1, p2 = Vector(math.cos(x), math.sin(x), 0), Vector(math.cos(y), math.sin(y), 0)
        V(center + p1 * r1, color, a) V(center + p1 * r2, color, a) V(center + p2 * r2, color, a)
        V(center + p1 * r1, color, a) V(center + p2 * r2, color, a) V(center + p2 * r1, color, a)
    end
    mesh.End()
end

-- A thick coin: two faces, an inner disc on each, and the edge
local EDGE, FACE, INNER = Color(168, 111, 18), Color(255, 201, 74), Color(217, 154, 30)
local function Coin(center, yaw, radius)
    local ang = Angle(0, yaw, 0)
    local side, out = ang:Right(), ang:Forward()
    local n = 20
    render.SetMaterial(SOLID)
    mesh.Begin(MATERIAL_TRIANGLES, n * 6)
    for i = 0, n - 1 do
        local x, y = i / n * math.pi * 2, (i + 1) / n * math.pi * 2
        local p, q = side * math.cos(x) + UP * math.sin(x), side * math.cos(y) + UP * math.sin(y)
        for _, s in ipairs({ -1, 1 }) do
            local c = center + out * s
            V(c, FACE, 255) V(c + p * radius, FACE, 255) V(c + q * radius, FACE, 255)
            local d = center + out * s * 1.15
            V(d, INNER, 255) V(d + p * radius * 0.68, INNER, 255) V(d + q * radius * 0.68, INNER, 255)
        end
        local a, b, c, d = center + p * radius - out, center + q * radius - out, center + q * radius + out, center + p * radius + out
        V(a, EDGE, 255) V(b, EDGE, 255) V(c, EDGE, 255) V(a, EDGE, 255) V(c, EDGE, 255) V(d, EDGE, 255)
    end
    mesh.End()
end

function ENT:Title(top, dist)
    local alpha = JailBreak.Fade3D and JailBreak.Fade3D(dist, 260, 520) or 1
    if alpha <= 0 then return end
    local cfg, gift = JailBreak.Coins.Machine, JailBreak.GiftsRunning and JailBreak:GiftsRunning()[1]
    local hint = gift and (gift.name .. " offert par " .. gift.by) or "E · Offrir à toute la prison"
    cam.Start3D2D(top, JailBreak.Billboard and JailBreak.Billboard() or Angle(0, EyeAngles().y - 90, 90), 0.06)
        surface.SetFont("JB.3D.Title")
        local tw, th = surface.GetTextSize(cfg.name)
        surface.SetFont("JB.3D.Hint")
        local hw, hh = surface.GetTextSize(hint)
        local w, h = math.max(tw, hw) + 48, th + hh + 34
        draw.RoundedBox(4, -w / 2, -h, w, h, Color(18, 14, 6, 225 * alpha))
        surface.SetDrawColor(cfg.gold.r, cfg.gold.g, cfg.gold.b, 255 * alpha)
        surface.DrawOutlinedRect(-w / 2, -h, w, h, 3)
        draw.SimpleText(cfg.name, "JB.3D.Title", 0, -h + 10, Color(cfg.gold.r, cfg.gold.g, cfg.gold.b, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(hint, "JB.3D.Hint", 0, -h + 10 + th, Color(232, 224, 200, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    cam.End3D2D()
end

function ENT:DrawTranslucent()
    if not JailBreak or not JailBreak.Coins then return end
    local cfg = JailBreak.Coins.Machine
    local center = self:WorldSpaceCenter()
    local eye = EyePos()
    local dist = eye:Distance(center)
    if dist > cfg.fxDistance then return end
    local t = CurTime()
    local fade = math.Clamp((cfg.fxDistance - dist) / 300, 0, 1)
    local pulse = 0.82 + 0.18 * math.sin(t * 1.6)
    local burst = math.Clamp(1 - (RealTime() - (self.Burst or -10)) / 2.5, 0, 1)

    -- behind the machine, facing the viewer: the model hides the middle, the rays come out around it
    local dir = center - eye
    dir.z = 0
    dir:Normalize()
    local back = center + dir * 24
    local right = dir:Cross(UP)
    Rays(back, right, UP, cfg.gold, fade * pulse * (1 + burst), t)
    render.SetMaterial(GLOW)
    local size = 190 * (0.9 + 0.1 * pulse) + 120 * burst
    render.DrawSprite(back, size, size * 1.15, Color(255, 180, 60, 150 * fade * pulse + 80 * burst))

    local mins, maxs = self:OBBMins(), self:OBBMaxs()
    local floor = self:LocalToWorld(Vector(0, 0, mins.z)) + Vector(0, 0, 0.6)
    Ring(floor, 38, 39, cfg.gold, 170 * fade * pulse, false, 0)
    Ring(floor, 44, 47, cfg.gold, 150 * fade * pulse, true, t * 0.35)

    local top = self:LocalToWorld(Vector(0, 0, maxs.z))
    if dist < 900 then Coin(top + Vector(0, 0, 13 + math.sin(t * 1.5) * 1.5), t * 95 % 360, 7) end
    self:Title(top + Vector(0, 0, 25), dist)
end

local function Spark(self, em, big)
    local mins, maxs = self:OBBMins(), self:OBBMaxs()
    local pos = self:LocalToWorld(Vector(math.Rand(mins.x - 14, maxs.x + 14), math.Rand(mins.y - 14, maxs.y + 14), big and math.Rand(0, maxs.z) or math.Rand(mins.z, 0)))
    local p = em:Add("effects/yellowflare", pos)
    if not p then return end
    p:SetVelocity(big and (VectorRand() * 70 + Vector(0, 0, 90)) or Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(10, 24)))
    p:SetGravity(big and Vector(0, 0, -160) or vector_origin)
    p:SetDieTime(big and math.Rand(1, 2) or math.Rand(1.6, 3))
    p:SetStartAlpha(230) p:SetEndAlpha(0)
    p:SetStartSize(big and 3 or math.Rand(0.8, 2)) p:SetEndSize(0)
    p:SetColor(255, 214, 120)
end

function ENT:Think()
    if not JailBreak or not JailBreak.Coins then return end
    local cfg = JailBreak.Coins.Machine
    local dist = EyePos():Distance(self:WorldSpaceCenter())

    -- Hum: made once, its volume follows the distance
    local volume = cvVolume:GetFloat() * math.Clamp(1 - dist / cfg.humDistance, 0, 1) ^ 1.5
    if volume > 0.01 then
        if not self.Hum then
            self.Hum = CreateSound(self, "jailbreak/vip_hum.wav")
            self.Hum:SetSoundLevel(0) -- the volume below does the distance
            self.Hum:PlayEx(volume, 100)
        else self.Hum:ChangeVolume(volume, 0.2) end
    elseif self.Hum then self.Hum:Stop() self.Hum = nil end

    if dist < 900 then
        local light = DynamicLight(self:EntIndex())
        if light then
            light.pos = self:WorldSpaceCenter() + self:GetForward() * 30
            light.r, light.g, light.b = 255, 185, 70
            light.brightness = 1.6 + 0.3 * math.sin(CurTime() * 1.6)
            light.size, light.decay, light.dietime = 240, 800, CurTime() + 0.3
        end
        self.Emitter = IsValid(self.Emitter) and self.Emitter or ParticleEmitter(self:GetPos())
        if IsValid(self.Emitter) then Spark(self, self.Emitter) end
    end
    self:SetNextClientThink(CurTime() + 0.12)
    return true
end

-- Somebody bought something: flash, shower of gold and a jingle around the machine
function ENT:BuyBurst()
    self.Burst = RealTime()
    self:EmitSound("jailbreak/vip_buy.wav", 70, 100, math.min(1, cvVolume:GetFloat() * 1.6))
    if not IsValid(self.Emitter) then self.Emitter = ParticleEmitter(self:GetPos()) end
    if IsValid(self.Emitter) then for _ = 1, 45 do Spark(self, self.Emitter, true) end end
end
net.Receive("JailBreak:Coins_Burst", function()
    local ent = net.ReadEntity()
    if IsValid(ent) and ent.BuyBurst then ent:BuyBurst() end
end)

function ENT:OnRemove()
    if self.Hum then self.Hum:Stop() end
    if IsValid(self.Emitter) then self.Emitter:Finish() end
end

