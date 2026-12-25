-- oink.industries
-- lua source: lua/effects/melon_commander_explosion_toxic.lua
local explosionToxicParticleName = MelonCommander.Utility.String.Decorate("explosion_toxic")
PrecacheParticleSystem(explosionToxicParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local particleSystem = CreateParticleSystemNoEntity(explosionToxicParticleName, start)

  local sounds = {
    "ambient/water/water_splash3.wav",
    "ambient/water/water_splash2.wav",
    "ambient/water/water_splash1.wav"
  }

  local selectedSound = MelonCommander.Utility.Table.Random(sounds)

  sound.Play(selectedSound, start, 90, 70, 1.7)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

