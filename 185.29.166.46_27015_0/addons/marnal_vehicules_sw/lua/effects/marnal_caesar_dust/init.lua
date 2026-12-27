-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/effects/marnal_caesar_dust/init.lua
local smoke = {}
for i = 1, 16 do smoke[i] = string.format("particle/smokesprites_%04d", i) end
local flash = "sprites/light_glow02_add"

local function puff(emitter, pos, velocity, life, size, alpha, shade, lift)
    local p = emitter:Add(smoke[math.random(#smoke)], pos)
    if not p then return end
    p:SetVelocity(velocity)
    p:SetDieTime(life)
    p:SetAirResistance(32)
    p:SetGravity(Vector(0, 0, lift))
    p:SetStartAlpha(alpha)
    p:SetEndAlpha(0)
    p:SetStartSize(size * .25)
    p:SetEndSize(size)
    p:SetColor(shade, shade * .93, shade * .83)
    p:SetRoll(math.Rand(-180, 180))
    p:SetRollDelta(math.Rand(-.35, .35))
end

function EFFECT:Init(data)
    local hit, normal = data:GetOrigin(), data:GetNormal()
    local origin = hit + normal * 5
    local radius = math.Clamp(data:GetRadius()*MarnalCaesar.Config.BlastVisualScale, 32, 1500)
    local view = LocalPlayer():GetViewEntity()
    local delay = IsValid(view) and view:GetPos():Distance(hit) / 13504 or 0
    timer.Simple(delay, function()
        sound.Play("LVS.BULLET_EXPLOSION", hit)
        sound.Play("LVS.BULLET_EXPLOSION_DYNAMIC", hit)
    end)

    if bit.band(util.PointContents(hit + Vector(0, 0, 4)), CONTENTS_WATER) ~= 0 then
        local splash = EffectData()
        splash:SetOrigin(hit)
        splash:SetScale(80)
        util.Effect("WaterSurfaceExplosion", splash)
        return
    end

    local emitter = ParticleEmitter(origin)
    if not emitter then return end
    local light = emitter:Add(flash, origin + normal * 12)
    if light then
        light:SetDieTime(.2)
        light:SetStartAlpha(255)
        light:SetEndAlpha(0)
        light:SetStartSize(radius * .065)
        light:SetEndSize(radius * .18)
        light:SetColor(255, 174, 82)
    end
    for i = 1, 28 do
        local offset = VectorRand() * 12
        puff(emitter, origin + normal * 12 + offset, offset * math.Rand(2, 5)
            + normal * math.Rand(42, 125) + Vector(0, 0, math.Rand(18, 64)),
            math.Rand(2.1, 4.0), radius * math.Rand(.24, .49),
            math.random(151, 207), math.random(49, 93), math.Rand(16, 48))
    end
    emitter:Finish()
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end


