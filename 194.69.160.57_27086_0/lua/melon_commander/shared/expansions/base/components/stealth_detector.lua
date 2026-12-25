-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/stealth_detector.lua
local stealthDetector = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.StealthDetector
)

stealthDetector.GatherAffectedUnits = function(ent, data)
  local result = {}
  local affectRadius = data.AffectRadius or 600.0
  local entsAround = ents.FindInSphere(ent:GetPos(), affectRadius)

  for k, v in ipairs(entsAround) do
    if not MelonCommander.IsEntityUnit(v) then continue end
    if v == ent then continue end
    if ent:IsAlly(v) then continue end
    
    if v:HasFlag(MelonCommander.UnitFlags.Building) then continue end
    if v:HasFlag(MelonCommander.UnitFlags.Prop) then continue end

    table.insert(result, v)
  end

  return result
end

stealthDetector.Detect = function(ent, data)
  local affectedUnits = stealthDetector.GatherAffectedUnits(ent, data)
  for k, v in ipairs(affectedUnits) do
    v:CallComponents("LeaveInvisibility")
  end
end

stealthDetector.ServerInitialize = function(ent, data)
  data.DetectInterval = data.DetectInterval or 2.0
  data.NextDetect = CurTime()
end

stealthDetector.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end
  
  local curTime = CurTime()

  if curTime < data.NextDetect then return end
  stealthDetector.Detect(ent, data)

  data.NextDetect = curTime + data.DetectInterval
end

