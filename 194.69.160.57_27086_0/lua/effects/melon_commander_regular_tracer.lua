-- oink.industries
-- lua source: lua/effects/melon_commander_regular_tracer.lua
local regularTracerParticleName = MelonCommander.Utility.String.Decorate("regular_tracer")
PrecacheParticleSystem(regularTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(regularTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

