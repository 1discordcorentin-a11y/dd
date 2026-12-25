-- oink.industries
-- lua source: lua/effects/melon_commander_ion_beam_shoot.lua
local ionBeamParticleName = MelonCommander.Utility.String.Decorate("ion_cannon_beam")
local ionGlowParticleName = MelonCommander.Utility.String.Decorate("ion_cannon_shoot_flare")

PrecacheParticleSystem(ionBeamParticleName)
PrecacheParticleSystem(ionGlowParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local beamParticleSystem = CreateParticleSystemNoEntity(ionBeamParticleName, start)
  if not IsValid(beamParticleSystem) then return end
  
  local glowParticleSystem = CreateParticleSystemNoEntity(ionGlowParticleName, start)

  timer.Simple(4.0, function()
    if IsValid(beamParticleSystem) then
      beamParticleSystem:StopEmission(false, true)
    end
  end)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

