-- oink.industries
-- lua source: lua/effects/melon_commander_flak_tracer.lua
local flakTracerParticleName = MelonCommander.Utility.String.Decorate("flak_tracer")
PrecacheParticleSystem(flakTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(flakTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

