-- oink.industries
-- lua source: lua/effects/melon_commander_metal_death.lua
local metalDeathParticleName = MelonCommander.Utility.String.Decorate("metal_death")
PrecacheParticleSystem(metalDeathParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local particleSystem = CreateParticleSystemNoEntity(metalDeathParticleName, start)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

