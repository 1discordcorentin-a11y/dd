-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/enemy_detector.lua
local enemyDetector = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.EnemyDetector
)

enemyDetector.Detect = function(ent, data)
  local result = {}
  local affectRadius = data.AffectRadius or 600.0
  local entsAround = ents.FindInSphere(ent:GetPos(), affectRadius)

  local event = data.DetectEvent or "RadarDetectedUnit"

  for k, v in ipairs(entsAround) do
    if not MelonCommander.IsEntityUnit(v) then continue end
    if v == ent then continue end

    if ent:IsAlly(v) then continue end
    
    if v:HasFlag(MelonCommander.UnitFlags.Building) then continue end
    if v:HasFlag(MelonCommander.UnitFlags.Prop) then continue end

    MelonCommander.TriggerEventNotification(ent:GetUnitOwner(), event)
  end
end

enemyDetector.ServerInitialize = function(ent, data)
  data.DetectInterval = data.DetectInterval or 2.0
  data.NextDetect = CurTime()
end

enemyDetector.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end
  
  local curTime = CurTime()

  if curTime < data.NextDetect then return end
  enemyDetector.Detect(ent, data)

  data.NextDetect = curTime + data.DetectInterval
end

