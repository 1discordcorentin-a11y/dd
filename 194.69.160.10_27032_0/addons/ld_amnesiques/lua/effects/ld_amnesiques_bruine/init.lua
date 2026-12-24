-- oink.industries
-- lua source: addons/ld_amnesiques/lua/effects/ld_amnesiques_bruine/init.lua
-- Brève brume du diffuseur, émise une fois par pulvérisation.
function EFFECT:Init(data)
    local origin, direction = data:GetOrigin(), data:GetNormal()
    local emitter = ParticleEmitter(origin)
    if not emitter then return end
    for i = 1, 12 do
        local particle = emitter:Add("particle/particle_smokegrenade", origin)
        if particle then
            particle:SetVelocity(direction * math.Rand(140, 240) + VectorRand() * 32)
            particle:SetDieTime(math.Rand(0.22, 0.48))
            particle:SetStartAlpha(48)
            particle:SetEndAlpha(0)
            particle:SetStartSize(1)
            particle:SetEndSize(math.Rand(5, 11))
            particle:SetColor(185, 204, 203)
            particle:SetCollide(true)
        end
    end
    emitter:Finish()
end

-- Les particules terminent leur cycle de façon autonome.
function EFFECT:Think() return false end
function EFFECT:Render() end

