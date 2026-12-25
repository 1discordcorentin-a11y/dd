-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/weapon_draw.lua
local weaponDraw = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.WeaponDraw
)

weaponDraw.ClientInitialize = function(ent, data)
  local model = data.Model
  if model == nil then
    local weaponTemplate = ent:GetWeaponTemplate()
    if weaponTemplate == nil then return end

    if weaponTemplate.Model == "" then return end

    model = weaponTemplate.Model
  end

  local weaponModelEntity = ClientsideModel(model)
  weaponModelEntity:Spawn()

  data.WeaponModelEntity = weaponModelEntity 
end

weaponDraw.ClientThink = function(ent, data)
  local weaponModelEntity = data.WeaponModelEntity
  if not IsValid(weaponModelEntity) then return end

  local weaponTemplate = ent:GetWeaponTemplate()
  if weaponTemplate == nil then return end

  local target = ent:GetUnitTarget()

  if not IsValid(target) or target:GetNoDraw() then
    weaponModelEntity:SetNoDraw(true)
    return
  end

  weaponModelEntity:SetNoDraw(ent:GetNoDraw())
  if weaponModelEntity:GetNoDraw() then return end

  local unitAngles = ent:GetAngles()
  unitAngles.x = 0
  unitAngles.z = 0

  local targetCenter = target:WorldSpaceCenter()

  local weaponAngles = unitAngles
  local directionToTarget = targetCenter - ent:GetPos() 
  local directionFromTarget = ent:GetPos() - targetCenter

  directionToTarget:Normalize()
  directionFromTarget:Normalize()

  local angleToTarget
  
  if weaponTemplate.FlipRotation then
    angleToTarget = directionToTarget:Angle()
  else
    angleToTarget = directionFromTarget:Angle()
  end

  angleToTarget.z = 0
  
  weaponAngles = angleToTarget

  local weaponModelRadius = weaponModelEntity:BoundingRadius() or 1
  local unitModelRadius = ent:BoundingRadius() or 1

  local weaponDirection = directionToTarget
  local weaponOffset = weaponDirection * unitModelRadius
  weaponOffset = weaponOffset + (weaponDirection * weaponModelRadius)

  local weaponPos = ent:GetPos() + weaponOffset

  weaponModelEntity:SetPos(weaponPos)
  weaponModelEntity:SetAngles(weaponAngles)
end

weaponDraw.ClientRemove = function(ent, data)
  local weaponModelEntity = data.WeaponModelEntity
  if not IsValid(weaponModelEntity) then return end

  weaponModelEntity:Remove()
end
