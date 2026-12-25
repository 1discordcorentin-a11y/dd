-- oink.industries
-- lua source: lua/effects/melon_commander_destroy_building.lua
local destroyBuildingParticleName = MelonCommander.Utility.String.Decorate("destroy_building")
PrecacheParticleSystem(destroyBuildingParticleName)

function EFFECT:Init(data)
  local start = data:GetStart()
  local color = data:GetOrigin()

  local particleSystem = CreateParticleSystemNoEntity(destroyBuildingParticleName, start)
  particleSystem:SetControlPoint(1, color)
end

function EFFECT:Think() return false end
function EFFECT:Render() end

