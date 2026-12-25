-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/cl_dust.lua
function ENT:UpdateEnableDust( _, _, new )
    local hasMp = self:GetMediaPlayer()
    local pe = self.DustParticleEmitter

    if hasMp and new then 
        if !pe or !IsValid(pe) then
            self.DustParticleEmitter = ParticleEmitter(self:GetPos())
        end
    elseif pe and IsValid(pe) then
        self.DustParticleEmitter:Finish()
    end
end

local particle_alpha_start = 0
local particle_size_min = 0
local particle_material = "particle/sparkles"

function ENT:DustThink()
    local pe = self.DustParticleEmitter

    if SERVER or not (pe and IsValid(pe)) then return end

    local particle_max_count = self:GetParticlesPerSecond()
    local particle_die_time = self:GetParticleDieTime()
    local particle_size_max = self:GetParticleSize()
    local particle_alpha_end = self:GetParticleAlpha() * 255

    pe:SetPos(self:GetPos())

    if pe:GetNumActiveParticles() < math.ceil(particle_max_count * particle_die_time) then
        for i = 1, math.max(math.ceil(particle_max_count / (1 / FrameTime())), 1) do
            local pos = self:GetRandomPointInFrustum(0.5)

            local p = pe:Add( particle_material, pos ) -- Create a new particle at pos

            if ( p ) then
                p:SetDieTime( particle_die_time * math.Rand(0.9, 1.1) ) -- How long the particle should "live"
        
                p:SetStartAlpha( particle_alpha_start ) -- Starting alpha of the particle
                p:SetEndAlpha( particle_alpha_end * math.Rand(0.9, 1.1) ) -- Particle size at the end if its lifetime

                local start_size = math.Rand(particle_size_min, particle_size_max)
                p:SetStartSize( start_size ) -- Starting size
                p:SetEndSize( particle_size_min ) -- Size when removed
        
                //part:SetGravity( VectorRand() * 5 ) -- Gravity of the particle
                p:SetVelocity( VectorRand() ) -- Initial velocity of the particle

                //p:SetLighting(true)
            end
        end
    end
end
