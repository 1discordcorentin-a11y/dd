-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/interactable.lua
local interactable = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Interactable
)

interactable.ServerInitialize = function(ent, data)
  data.NextUse = CurTime()
end

interactable.ServerUse = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local curTime = CurTime()
  if curTime < data.NextUse then return end

  local onInteract = data.OnInteract
  if onInteract ~= nil then
    onInteract(ent, data)
  end

  local snd = data.InteractSound or "buttons/button24.wav"
  sound.Play(snd, ent:GetPos(), 75, 100, 1.0)

  data.NextUse = curTime + 1.0
end

