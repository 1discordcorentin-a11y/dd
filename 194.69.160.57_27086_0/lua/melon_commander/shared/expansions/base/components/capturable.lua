-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/capturable.lua
local capturable = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Capturable
)

capturable.Netvars = {
  MelonCommander.CreateComponentNetvar("Float", "UnitCapturePercent")
}

capturable.OnReset = function(ent, data)
  ent:SetUnitCapturePercent(100.0)

  ent:SetUnitOwner("") 
  ent:UpdateOwnerColor()
end

capturable.ServerInitialize = function(ent, data)
  ent:SetUnitCapturePercent(100.0)
  data.CaptureRadius = data.CaptureRadius or 500.0

  data.NextCheck = CurTime()
end

capturable.IncreaseCapturePercent = function(ent, data, by)
  local newCapturePercent = ent:GetUnitCapturePercent() + by
  if newCapturePercent > 100.0 then
    newCapturePercent = 100.0
  end

  ent:SetUnitCapturePercent(newCapturePercent)
end

capturable.DecreaseCapturePercent = function(ent, data, by)
  local didOverthrow = false

  local newCapturePercent = ent:GetUnitCapturePercent() - by
  if newCapturePercent <= 0 then
    newCapturePercent = 0.0
    didOverthrow = true
  end

  ent:SetUnitCapturePercent(newCapturePercent)
  return didOverthrow
end

capturable.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local curTime = CurTime()

  if curTime < data.NextCheck then return end
  data.NextCheck = curTime + 2.0

  local playerPresencePower = {}

  local entsAround = ents.FindInSphere(ent:GetPos(), data.CaptureRadius)
  for k, v in ipairs(entsAround) do
    if not MelonCommander.IsEntityUnit(v) then continue end

    if v == ent then continue end
    if v:HasFlag(MelonCommander.UnitFlags.Building) then continue end

    local plyOwner = v:GetUnitOwner()
    if plyOwner == nil then continue end

    if not v:IsFinishedBuilding() then continue end

    local currentPower = playerPresencePower[plyOwner] or 0
    playerPresencePower[plyOwner] = currentPower + 1
  end

  local currentOwner = ent:GetUnitOwner()
  local mostPowerfulPlayer = table.GetWinningKey(playerPresencePower)

  local currentPercentage = ent:GetUnitCapturePercent()

  if mostPowerfulPlayer == nil then
    mostPowerfulPlayer = ""

    if currentPercentage >= 100 then
      return
    end
  end

  local percentChange = 2.0 * (playerPresencePower[mostPowerfulPlayer] or 1)

  if currentPercentage < 100 then
    sound.Play("buttons/lever8.wav", ent:GetPos(), 80, 110, 1)
  end

  if mostPowerfulPlayer == currentOwner then
    if currentPercentage < 100 and (currentPercentage + percentChange >= 100) then
      sound.Play("items/gift_drop.wav", ent:GetPos(), 80, 110, 1)
    end

    capturable.IncreaseCapturePercent(ent, data, percentChange)

    return 
  end

  local didOverthrow = capturable.DecreaseCapturePercent(ent, data, percentChange)
  if didOverthrow then
    ent:SetUnitOwner(mostPowerfulPlayer)
    ent:UpdateOwnerColor()
  end
end

capturable.Draw = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local capturePercent = ent:GetUnitCapturePercent()

  local _, maxs = ent:WorldSpaceAABB()
  local pos = ent:GetPos()
  pos.z = maxs.z + 30.0

  local color = ent:GetColor()
  if capturePercent < 100 then
    color.a = 80
  end

  MelonCommander.Utility.Render.DrawWorldBar(pos, capturePercent, 100.0, color, 0.5)
end

