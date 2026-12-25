-- oink.industries
-- lua source: lua/effects/melon_commander_explosion_small.lua
local explosionSmallParticleName = MelonCommander.Utility.String.Decorate("explosion_small")
PrecacheParticleSystem(explosionSmallParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local particleSystem = CreateParticleSystemNoEntity(explosionSmallParticleName, start)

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

  sound.Play(selectedSound, start, 80, 140, 0.6)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

