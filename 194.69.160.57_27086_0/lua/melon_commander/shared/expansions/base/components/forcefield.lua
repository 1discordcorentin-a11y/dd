-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/forcefield.lua
local forcefield = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Forcefield
)

forcefield.Netvars = {
  MelonCommander.CreateComponentNetvar("Float", "ForcefieldShieldHealth")
}

forcefield.DissolveSounds = {
  "ambient/energy/weld1.wav",
  "ambient/energy/weld2.wav"
}

forcefield.DefaultShouldProtect = function(ent)
  return ent:GetClass() == "ent_melon_commander_projectile"
end

forcefield.Protect = function(ent, data)
  local result = {}
  local protectRadius = data.ProtectRadius or 600.0
  local entsAround = ents.FindInSphere(ent:GetPos(), protectRadius)

  local shieldHealth = ent:GetForcefieldShieldHealth()
  local totalDamage = 0

  local shouldProtect = data.ShouldProtect or forcefield.DefaultShouldProtect

  for k, v in ipairs(entsAround) do
    if v == ent then continue end
    if not IsValid(v) then continue end
    if not shouldProtect(v) then continue end

    if ent:IsAlly(v.ownerUnit) then continue end
    if v.dissolved then continue end

    v.weaponTemplate = {}
    v.target = NULL

    v.Explode = function() end
    v.Implode = function() end
    v.Burrow = function() end
    v.MoveTowards = function() end

    local moveType = v:GetMoveType()
    local vPhys = v:GetPhysicsObject()
    if moveType == MOVETYPE_VPHYSICS and IsValid(vPhys) then
      vPhys:SetVelocity(vPhys:GetVelocity():GetNegated() * 0.05)
      vPhys:EnableGravity(false)
      vPhys:EnableCollisions(false)
    else
      v:SetVelocity(v:GetVelocity():GetNegated() * 1.2)
    end

    v.dissolved = true
    v:Dissolve()

    local damage = data.DamagePerDissolve
    if type(damage) == "function" then
      damage = damage(v)
    end

    shieldHealth = shieldHealth - damage
    totalDamage = totalDamage + damage

    local dissolveSound = MelonCommander.Utility.Table.Random(forcefield.DissolveSounds)
    sound.Play(dissolveSound, v:GetPos(), 70, 100, 1)

    if shieldHealth <= 0 then
      break
    end
  end

  forcefield.TakeShieldDamage(ent, data, totalDamage)
end

forcefield.TakeShieldDamage = function(ent, data, amount)
  local currentHealth = ent:GetForcefieldShieldHealth()
  currentHealth = currentHealth - amount
  
  if currentHealth < 0 then
    currentHealth = 0

    sound.Play("ambient/energy/powerdown2.wav", ent:GetPos(), 80, 70, 1)
  end

  if data.NextRegenerate == nil and currentHealth < data.MaxShieldHealth then
    data.NextRegenerate = CurTime() + (data.RegenerationTime * 5)
  end

  ent:SetForcefieldShieldHealth(currentHealth)
end

forcefield.HealShield = function(ent, data, amount)
  local currentHealth = ent:GetForcefieldShieldHealth()
  currentHealth = currentHealth + amount
  
  if currentHealth > data.MaxShieldHealth then
    currentHealth = data.MaxShieldHealth
  end

  sound.Play("ambient/energy/newspark07.wav", ent:GetPos(), 80, 120, 1)
  ent:SetForcefieldShieldHealth(currentHealth)

  return currentHealth
end

forcefield.SharedInitialize = function(ent, data)
  data.ProtectInterval = data.ProtectInterval or 0.1
  data.RegenerationTime = data.RegenerationTime or 3
  data.DamagePerDissolve = data.DamagePerDissolve or 15
  data.MaxShieldHealth = data.MaxShieldHealth or 100
  data.RegenerationAmount = data.RegenerationAmount or 10
end

forcefield.ServerInitialize = function(ent, data)
  data.NextDetect = CurTime()
  data.NextRegenerate = nil

  ent:SetForcefieldShieldHealth(data.MaxShieldHealth)
end

forcefield.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end
  
  local curTime = CurTime()

  if data.NextRegenerate ~= nil and curTime > data.NextRegenerate then
    local newHealth = forcefield.HealShield(ent, data, data.RegenerationAmount)
    if newHealth < data.MaxShieldHealth then
      data.NextRegenerate = curTime + data.RegenerationTime
    else
      data.NextRegenerate = nil
    end
  end

  if curTime < data.NextDetect then return end
  if ent:GetForcefieldShieldHealth() <= 0 then return end
  
  forcefield.Protect(ent, data)

  data.NextDetect = curTime + data.ProtectInterval
end

forcefield.ClientInitialize = function(ent, data)
  local radius = data.ProtectRadius or 600.0
  
  local sphereModel = ClientsideModel("models/hunter/misc/sphere025x025.mdl")
  sphereModel:SetMaterial("melon_commander/forcefield")
  sphereModel:SetColor(ent:GetColor())
  sphereModel:SetRenderMode(RENDERMODE_TRANSCOLOR)
  sphereModel:SetModelScale(radius * 0.15)
  sphereModel:SetPos(ent:GetPos())
  sphereModel:SetParent(ent)
  sphereModel:Spawn()

  data.SphereModelEntity = sphereModel 
end

forcefield.ClientRemove = function(ent, data)
  local sphereModelEntity = data.SphereModelEntity
  if not IsValid(sphereModelEntity) then return end

  sphereModelEntity:Remove()
end

forcefield.ClientThink = function(ent, data)
  local sphereModelEntity = data.SphereModelEntity
  if not IsValid(sphereModelEntity) then return end

  if not ent:IsFinishedBuilding() then
    sphereModelEntity:SetNoDraw(true)
  else
    sphereModelEntity:SetNoDraw(false)
  end

  local currentColor = sphereModelEntity:GetColor()
  currentColor.a = (ent:GetForcefieldShieldHealth() / data.MaxShieldHealth) * 255

  sphereModelEntity:SetColor(currentColor)
end
