-- oink.industries
-- lua source: lua/effects/melon_commander_fat_tracer.lua
local fatTracerParticleName = MelonCommander.Utility.String.Decorate("fat_tracer")
PrecacheParticleSystem(fatTracerParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local target = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(fatTracerParticleName, start)
  if not IsValid(particleSystem) then return end
  
  particleSystem:SetControlPoint(1, target)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

