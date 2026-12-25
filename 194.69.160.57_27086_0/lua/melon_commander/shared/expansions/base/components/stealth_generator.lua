-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/stealth_generator.lua
local stealthGenerator = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.StealthGenerator
)

stealthGenerator.GatherAffectedUnits = function(ent, data)
  local result = {}
  local affectRadius = data.AffectRadius or 170.0
  local entsAround = ents.FindInSphere(ent:GetPos(), affectRadius)

  for k, v in ipairs(entsAround) do
    if not MelonCommander.IsEntityUnit(v) then continue end
    if not ent:IsAlly(v) then continue end
    
    if v:HasFlag(MelonCommander.UnitFlags.Building) then continue end
    if v:HasFlag(MelonCommander.UnitFlags.Prop) then continue end

    table.insert(result, v)
  end

  return result
end

stealthGenerator.Generate = function(ent, data)
  local affectedUnits = stealthGenerator.GatherAffectedUnits(ent, data)
  for k, v in ipairs(affectedUnits) do
    local stealthComponent = v:GetComponentState(MelonCommander.Expansions.Base.Component.Stealth)
    if stealthComponent == nil then continue end

    stealthComponent.CanStealth = true
  end
end

stealthGenerator.ServerInitialize = function(ent, data)
  data.UseInterval = data.UseInterval or 60.0
  ent:SetUnitNextUse(CurTime() + data.UseInterval)
end

stealthGenerator.ServerUse = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  stealthGenerator.Generate(ent, data)

  sound.Play("buttons/button19.wav", ent:GetPos(), 75, 100, 1.0)
  ent:SetUnitNextUse(CurTime() + data.UseInterval)
end

stealthGenerator.Draw = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local nextUse = ent:GetUnitNextUse()
  local difference = nextUse - CurTime()

  if difference <= 0.0 then return end

  local _, maxs = ent:WorldSpaceAABB()
  local pos = ent:GetPos()
  pos.z = maxs.z + 10.0

  local text = string.format("%.1f", difference)
  MelonCommander.Utility.Render.DrawWorldText(pos, text, 0.25)
end

