-- oink.industries
-- lua source: lua/effects/melon_commander_explosion.lua
local explosionParticleName = MelonCommander.Utility.String.Decorate("explosion")
PrecacheParticleSystem(explosionParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local particleSystem = CreateParticleSystemNoEntity(explosionParticleName, start)

  local sounds = {
    "phx/explode00.wav",
    "phx/explode01.wav",
    "phx/explode02.wav",
    "phx/explode03.wav",
    "phx/explode04.wav",
    "phx/explode05.wav",
    "phx/explode06.wav"
  }

  local selectedSound = MelonCommander.Utility.Table.Random(sounds)

  sound.Play(selectedSound, start, 90, 100, 0.6)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

