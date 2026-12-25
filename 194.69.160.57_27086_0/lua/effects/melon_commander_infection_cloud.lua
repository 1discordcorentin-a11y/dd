-- oink.industries
-- lua source: lua/effects/melon_commander_infection_cloud.lua
local infectionCloudParticleName = MelonCommander.Utility.String.Decorate("infection_cloud")

PrecacheParticleSystem(infectionCloudParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local lifeTime = data:GetScale()

  sound.Play("physics/glass/glass_bottle_break2.wav", start, 120, 70, 1.2)

  local cloudParticleSystem = CreateParticleSystemNoEntity(infectionCloudParticleName, start)
  if not IsValid(cloudParticleSystem) then return end

  timer.Simple(lifeTime, function()
    if IsValid(cloudParticleSystem) then
      cloudParticleSystem:StopEmission()
    end
  end)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

