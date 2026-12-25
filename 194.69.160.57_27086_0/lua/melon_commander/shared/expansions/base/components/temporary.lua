-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/temporary.lua
local temporary = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Temporary
)

temporary.Netvars = {
  MelonCommander.CreateComponentNetvar("Float", "UnitDiesAt")
}

temporary.ServerInitialize = function(ent, data)
  data.DidSetup = false
end

temporary.ServerSetup = function(ent, data)
  local dieDelay = data.DieDelay or 1.0
  ent:SetUnitDiesAt(ent:GetUnitCreatedAt() + dieDelay)
end

temporary.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  if not data.DidSetup then
    temporary.ServerSetup(ent, data)
    data.DidSetup = true
  end

  if CurTime() < ent:GetUnitDiesAt() then return end

  local event = data.ExpirationEvent
  if event ~= nil then
    MelonCommander.TriggerEventNotification(ent:GetUnitOwner(), event)
  end

  ent:CallComponents("Die")
end

temporary.Draw = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local createTime = ent:GetUnitCreatedAt()
  local dieTime = ent:GetUnitDiesAt()

  local min = 0
  local max = dieTime - createTime

  local current = max - (CurTime() - createTime)
  if current <= 0 then return end

  local _, maxs = ent:WorldSpaceAABB()
  local pos = ent:GetPos()
  pos.z = maxs.z + 10.0

  MelonCommander.Utility.Render.DrawWorldBar(pos, current, max, ent:GetColor(), 0.3)

  local text = string.format("%.1f", current)

  pos.z = pos.z + 10.0
  MelonCommander.Utility.Render.DrawWorldText(pos, text, 0.25)
end
