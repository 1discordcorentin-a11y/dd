-- oink.industries
-- lua source: lua/effects/melon_commander_destroy_prop.lua
local destroyPropParticleName = MelonCommander.Utility.String.Decorate("destroy_prop")
PrecacheParticleSystem(destroyPropParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local color = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(destroyPropParticleName, start)
  particleSystem:SetControlPoint(1, color)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

