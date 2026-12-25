-- oink.industries
-- lua source: lua/effects/melon_commander_earthquake.lua
local earthquakeParticleName = MelonCommander.Utility.String.Decorate("earthquake")
PrecacheParticleSystem(earthquakeParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local particleSystem = CreateParticleSystemNoEntity(earthquakeParticleName, start)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

