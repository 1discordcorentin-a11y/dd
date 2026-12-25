-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/repulsor.lua
local repulsor = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Repulsor
)

repulsor.Repulse = function(ent, data)
  local affectRadius = data.AffectRadius or 600.0
  local repulseForce = data.RepulseForce or 100.0
  local entsAround = ents.FindInSphere(ent:GetPos(), affectRadius)
  local snd = data.RepulseSound

  local entPos = ent:GetPos()

  local didRepulse = false
  for k, v in ipairs(entsAround) do
    if not MelonCommander.IsEntityUnit(v) then continue end
    if v == ent then continue end
    if ent:IsAlly(v) then continue end
    
    if v:HasOneOfFlags({
      MelonCommander.UnitFlags.Building,
      MelonCommander.UnitFlags.Prop,
      MelonCommander.UnitFlags.Hover
    }) then continue end

    local physObj = v:GetPhysicsObject()
    if not IsValid(physObj) then continue end

    if not physObj:IsMotionEnabled() then
      physObj:EnableMotion(true)
    end

    local direction = v:GetPos() - entPos
    direction:Normalize()

    local force = direction * physObj:GetMass() * 39.37
    local vel = force * (repulseForce / 4.0)

    vel.z = (repulseForce * 12.0)
    physObj:ApplyForceCenter(vel)

    didRepulse = true
  end

  if didRepulse and snd ~= nil and snd ~= "" then
    sound.Play(snd, entPos, 100, 90, 1)
  end

  return didRepulse
end

repulsor.ServerInitialize = function(ent, data)
  data.RepulseInterval = data.RepulseInterval or 2.0
  data.NextRepulse = CurTime()
end

repulsor.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end
  
  local curTime = CurTime()

  if curTime < data.NextRepulse then return end
  local didRepulse = repulsor.Repulse(ent, data)

  if didRepulse then
    data.NextRepulse = curTime + data.RepulseInterval
  end
end

