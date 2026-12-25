-- oink.industries
-- lua source: lua/effects/melon_commander_ion_beam_arrive.lua
local ionBeamParticleName = MelonCommander.Utility.String.Decorate("ion_cannon_beam")
local ionArriveParticleName = MelonCommander.Utility.String.Decorate("ion_cannon_arrive_impact")

PrecacheParticleSystem(ionBeamParticleName)
PrecacheParticleSystem(ionArriveParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local beamPos = start + Vector(0, 0, 7000)

  local beamParticleSystem = CreateParticleSystemNoEntity(ionBeamParticleName, beamPos)
  if not IsValid(beamParticleSystem) then return end

  beamParticleSystem:SetControlPoint(1, start)
  
  timer.Simple(2.0, function()
    local arriveParticleSystem = CreateParticleSystemNoEntity(ionArriveParticleName, start)
    sound.Play("weapons/stunstick/stunstick_fleshhit2.wav", start, 140, 80, 0.7)
  end)

  timer.Simple(3.0, function()
    if IsValid(beamParticleSystem) then
      beamParticleSystem:StopEmission(false, true)
    end
  end)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

