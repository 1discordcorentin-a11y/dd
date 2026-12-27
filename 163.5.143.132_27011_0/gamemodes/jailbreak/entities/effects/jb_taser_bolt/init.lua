-- oink.industries
-- lua source: gamemodes/jailbreak/entities/effects/jb_taser_bolt/init.lua
-- Taser shot: a flickering electric arc from the taser to the hit point, sparks and a blue flash at the end.
-- Data: Start = shoot pos (fallback), Origin = hit pos, Normal = hit normal, Entity = the taser, Magnitude = 1 if a player was hit.
local MAT_ARC = Material("trails/electric")
local MAT_CORE = Material("sprites/physbeama")
local MAT_GLOW = Material("sprites/light_glow02_add")
local BLUE = Color(120, 180, 255)
local LIFE = 0.32

-- Muzzle of the taser: view model for the shooter in first person, world model for everybody else
local function Muzzle(wep, fallback)
    if not IsValid(wep) then return fallback end
    local owner = wep:GetOwner()
    if IsValid(owner) and owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer() then
        local vm = owner:GetViewModel()
        local att = IsValid(vm) and vm:GetAttachment(1)
        if att then return att.Pos end
        return fallback
    end
    local att = wep:GetAttachment(1)
    return att and att.Pos or fallback
end

function EFFECT:Init(data)
    self.Wep = data:GetEntity()
    self.StartFallback = data:GetStart()
    self.EndPos = data:GetOrigin()
    self.Hit = data:GetMagnitude() > 0
    self.DieAt = CurTime() + LIFE
    self.StartPos = Muzzle(self.Wep, self.StartFallback)
    self:SetRenderBoundsWS(self.StartPos, self.EndPos, Vector(64, 64, 64))

    local fx = EffectData()
    fx:SetOrigin(self.EndPos)
    fx:SetNormal(data:GetNormal())
    fx:SetMagnitude(self.Hit and 3 or 1.5)
    fx:SetScale(1)
    fx:SetRadius(4)
    util.Effect("Sparks", fx)
    util.Effect("StunstickImpact", fx)

    local light = DynamicLight(self:EntIndex())
    if light then
        light.pos = self.EndPos
        light.r, light.g, light.b = BLUE.r, BLUE.g, BLUE.b
        light.brightness = 3
        light.size = 180
        light.decay = 900
        light.dietime = CurTime() + LIFE
    end
end

function EFFECT:Think()
    self.StartPos = Muzzle(self.Wep, self.StartFallback)
    self:SetRenderBoundsWS(self.StartPos, self.EndPos, Vector(64, 64, 64))
    return CurTime() < self.DieAt
end

-- One jagged line between a and b; a new shape every frame gives the flicker
local function Arc(a, b, segments, jitter, width, mat, color)
    local dir = b - a
    local len = dir:Length()
    if len < 1 then return end
    render.SetMaterial(mat)
    render.StartBeam(segments + 1)
    for i = 0, segments do
        local t = i / segments
        local p = a + dir * t
        if i > 0 and i < segments then
            -- bigger offsets in the middle, none at both ends
            p = p + VectorRand() * jitter * math.sin(t * math.pi) * math.min(1, len / 200)
        end
        render.AddBeam(p, width, t * 3 + CurTime() * 8, color)
    end
    render.EndBeam()
end

function EFFECT:Render()
    local left = (self.DieAt - CurTime()) / LIFE
    if left <= 0 then return end
    local alpha = math.Clamp(left * 255 * 1.4, 0, 255)
    local col = Color(BLUE.r, BLUE.g, BLUE.b, alpha)
    local white = Color(255, 255, 255, alpha)

    Arc(self.StartPos, self.EndPos, 14, 14, 10, MAT_ARC, col)
    Arc(self.StartPos, self.EndPos, 10, 8, 3, MAT_CORE, white)
    if math.random() < 0.6 then Arc(self.StartPos, self.EndPos, 8, 22, 4, MAT_ARC, col) end -- stray branch

    render.SetMaterial(MAT_GLOW)
    render.DrawSprite(self.StartPos, 10, 10, white)
    render.DrawSprite(self.EndPos, self.Hit and 48 or 28, self.Hit and 48 or 28, col)
end

