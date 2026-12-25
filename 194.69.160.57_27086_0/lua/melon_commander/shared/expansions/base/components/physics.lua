-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/physics.lua
local physics = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Physics
)

physics.ServerInitialize = function(ent, data)
  local moveType = data.MoveType or MOVETYPE_VPHYSICS
  local sphereRadius = data.SphereRadius or 0
  local useBoundingBox = data.UseBoundingBox or false
  local angularDamping = data.AngularDamping or 1.5

  local physProp = data.PhysProp

  if sphereRadius > 0 then
    ent:PhysicsInitSphere(sphereRadius, "slime")
  elseif useBoundingBox then
    ent:PhysicsInit(SOLID_VPHYSICS)

		local mins, maxs = ent:GetPhysicsObject():GetAABB()
		ent:PhysicsInitBox(mins, maxs, "slime")
  elseif moveType == MOVETYPE_NONE then
    ent:PhysicsInitStatic(SOLID_VPHYSICS)
  else
    ent:PhysicsInit(SOLID_VPHYSICS)
  end

  ent:SetMoveType(moveType)
  ent:SetSolid(SOLID_VPHYSICS)

  local physObject = ent:GetPhysicsObject()
  if physObject:IsValid() then
    physObject:Wake()
  end

  physObject:SetDamping(1.5, angularDamping)

  if moveType == MOVETYPE_NONE then
    constraint.Weld(self, game.GetWorld(), 0, 0, 0, true, false)

    physObject:EnableMotion(false)
    physObject:Sleep()
  end

  if data.DisableCollisions then
    physObject:EnableCollisions(false)
  end

  local size = sphereRadius
  if size == 0 then
    local mins = physObject:GetAABB()
    size = (-mins.x-mins.y) * 0.5
  end

  data.Size = size

  local isUpright = data.Upright or false
  if isUpright then
    constraint.Keepupright(ent, ent:GetAngles(), 0, 999999)
  end

  if physProp ~= nil then
    construct.SetPhysProp(ent:GetOwner(), ent, 0, nil, physProp)
  end
end

physics.ServerThink = function(ent, data)
  local physObject = ent:GetPhysicsObject()
  if not IsValid(physObject) then return end

  if data.NoAngularVelocity then
    ent:SetLocalAngularVelocity(Angle(0, 0, 0))
  end
end

