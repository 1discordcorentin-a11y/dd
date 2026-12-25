-- oink.industries
-- lua source: lua/effects/melon_commander_implode_nuke.lua
local nukeImplodeParticleName = MelonCommander.Utility.String.Decorate("nuke_implode")
PrecacheParticleSystem(nukeImplodeParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()

  local particleSystem = CreateParticleSystemNoEntity(nukeImplodeParticleName, start)

  local selectedSound = "melon_commander/nuke_implode.wav"
  surface.PlaySound(selectedSound)
  
  local pos = start
  local localPlayer = LocalPlayer()
  if IsValid(localPlayer) then
    pos = localPlayer:GetPos()

    localPlayer:ScreenFade(SCREENFADE.OUT, Color(255, 255, 255, 40), 2, 1)
  end

  util.ScreenShake(pos, 10, 5, 2, 5000)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

