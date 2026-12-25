-- oink.industries
-- lua source: lua/effects/melon_commander_explosion_void.lua
local voidExplosionParticleName = MelonCommander.Utility.String.Decorate("explosion_void")
PrecacheParticleSystem(voidExplosionParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local particleSystem = CreateParticleSystemNoEntity(voidExplosionParticleName, start)

  local sounds = {
    "ambient/energy/newspark08.wav",
    "ambient/energy/newspark09.wav",
    "ambient/energy/newspark10.wav",
    "ambient/energy/newspark11.wav"
  }

  local selectedSound = MelonCommander.Utility.Table.Random(sounds)
  sound.Play(selectedSound, start, 90, 100, 0.6)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

