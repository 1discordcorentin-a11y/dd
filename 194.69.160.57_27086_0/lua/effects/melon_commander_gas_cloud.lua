-- oink.industries
-- lua source: lua/effects/melon_commander_gas_cloud.lua
local gasCloudParticleName = MelonCommander.Utility.String.Decorate("gas_cloud")

PrecacheParticleSystem(gasCloudParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local lifeTime = data:GetScale()
  
  sound.Play("ambient/fire/gascan_ignite1.wav", start, 100, 100, 0.8)

  local cloudParticleSystem = CreateParticleSystemNoEntity(gasCloudParticleName, start)
  if not IsValid(cloudParticleSystem) then return end

  timer.Simple(lifeTime, function()
    if IsValid(cloudParticleSystem) then
      cloudParticleSystem:StopEmission()
    end
  end)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

