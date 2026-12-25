-- oink.industries
-- lua source: lua/effects/melon_commander_small_tracer.lua
local smallTracerParticleName = MelonCommander.Utility.String.Decorate("small_tracer")
PrecacheParticleSystem(smallTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(smallTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

