-- oink.industries
-- lua source: lua/effects/melon_commander_advanced_flak_tracer.lua
local advancedFlakTracerParticleName = MelonCommander.Utility.String.Decorate("advanced_flak_tracer")
PrecacheParticleSystem(advancedFlakTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(advancedFlakTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

