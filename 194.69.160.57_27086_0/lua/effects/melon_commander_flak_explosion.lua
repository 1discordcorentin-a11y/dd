-- oink.industries
-- lua source: lua/effects/melon_commander_flak_explosion.lua
local flakExplosionParticleName = MelonCommander.Utility.String.Decorate("flak_explosion")
PrecacheParticleSystem(flakExplosionParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local particleSystem = CreateParticleSystemNoEntity(flakExplosionParticleName, start)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

