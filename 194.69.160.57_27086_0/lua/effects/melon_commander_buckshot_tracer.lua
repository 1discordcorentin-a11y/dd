-- oink.industries
-- lua source: lua/effects/melon_commander_buckshot_tracer.lua
local buckshotTracerParticleName = MelonCommander.Utility.String.Decorate("buckshot_tracer")
PrecacheParticleSystem(buckshotTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(buckshotTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

