-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/toggleable.lua
local toggleable = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Toggleable
)

toggleable.Netvars = {
  MelonCommander.CreateComponentNetvar("Bool", "UnitIsEnabled")
}

toggleable.ServerInitialize = function(ent, data)
  data.NextUse = CurTime()

  ent:SetUnitIsEnabled(true)
  ent:AddActiveCheck(function()
    return ent:GetUnitIsEnabled()
  end)
end

toggleable.ServerUse = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local curTime = CurTime()
  if curTime < data.NextUse then return end

  local newState = not ent:GetUnitIsEnabled()
  ent:SetUnitIsEnabled(newState)

  local snd = data.InteractSound or "buttons/button24.wav"
  sound.Play(snd, ent:GetPos(), 75, 100, 1.0)

  data.NextUse = curTime + 1.0
end

toggleable.Draw = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local color = Color(200, 0, 0)
  local pos = ent:GetPos()

  local isEnabled = ent:GetUnitIsEnabled()
  if isEnabled then
    color = Color(0, 200, 0)
  end

  MelonCommander.Utility.Render.DrawWorldRectangle(
    pos,
    color
  )
end
