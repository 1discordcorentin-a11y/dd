-- oink.industries
-- lua source: lua/effects/melon_commander_small_laser_tracer.lua
local smallLaserTracerParticleName = MelonCommander.Utility.String.Decorate("small_laser_tracer")
PrecacheParticleSystem(smallLaserTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(smallLaserTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

