-- oink.industries
-- lua source: lua/effects/melon_commander_explosion_nuke.lua
local nukeExplosionParticleName = MelonCommander.Utility.String.Decorate("nuke_explosion")
PrecacheParticleSystem(nukeExplosionParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local particleSystem = CreateParticleSystemNoEntity(nukeExplosionParticleName, start)

  local selectedSound = "melon_commander/nuke_explosion.wav"
  surface.PlaySound(selectedSound)
  
  local pos = start
  local localPlayer = LocalPlayer()
  if IsValid(localPlayer) then
    pos = localPlayer:GetPos()

    localPlayer:ScreenFade(SCREENFADE.IN, Color(255, 255, 255, 90), 5, 3)
  end

  util.ScreenShake(pos, 20, 5, 8, 5000)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

