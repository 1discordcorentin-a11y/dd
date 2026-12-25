-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/fading.lua
local fading = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Fading
)

fading.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local color = ent:GetColor()

  local physObj = ent:GetPhysicsObject()
  if not IsValid(physObj) then return end

  if not ent:IsActive() then
    color.a = 50

    ent:SetCollisionGroup(COLLISION_GROUP_WORLD)
    physObj:EnableCollisions(false)

    ent:MarkAsSeeThrough()
  else
    color.a = 255

    physObj:EnableCollisions(true)
    ent:UnmarkAsSeeThrough()
  end

  ent:SetColor(color)
end

