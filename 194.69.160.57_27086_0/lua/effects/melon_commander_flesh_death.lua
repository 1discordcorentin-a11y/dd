-- oink.industries
-- lua source: lua/effects/melon_commander_flesh_death.lua
local fleshDeathParticleName = MelonCommander.Utility.String.Decorate("flesh_death")
PrecacheParticleSystem(fleshDeathParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local particleSystem = CreateParticleSystemNoEntity(fleshDeathParticleName, start)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

