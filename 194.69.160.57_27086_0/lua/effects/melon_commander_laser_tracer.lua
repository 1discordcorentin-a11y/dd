-- oink.industries
-- lua source: lua/effects/melon_commander_laser_tracer.lua
local laserTracerParticleName = MelonCommander.Utility.String.Decorate("laser_tracer")
PrecacheParticleSystem(laserTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(laserTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

