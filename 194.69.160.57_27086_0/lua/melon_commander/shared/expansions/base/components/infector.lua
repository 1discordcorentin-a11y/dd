-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/infector.lua
local infector = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Infector
)

infector.AllowMultiple = true

infector.OnKilledVictim = function(ent, data, victim)
  local filter = data.Filter
  if filter ~= nil and not filter(victim) then return end

  local spawnedUnitIdentifier = data.SpawnedUnitIdentifier
  if spawnedUnitIdentifier == nil then return end

  local spawnedUnitTemplate = MelonCommander.Units[spawnedUnitIdentifier]
  if spawnedUnitTemplate == nil then return end

  local owner = ent:GetUnitOwner()

  local unit = MelonCommander.PurchaseUnit(owner, spawnedUnitIdentifier, 0)
  if unit == NULL then return end

  local unitState = unit:GetUnitState()
  unitState.instantBuild = true

  local spawnPos = victim:GetPos()
  local spawnAngle = victim:GetAngles()

  MelonCommander.AdjustPlacingUnit(unit, spawnedUnitTemplate, spawnPos, spawnAngle, true)
  
  local snd = data.SpawnSound
  if snd ~= nil and snd ~= "" then
    sound.Play(snd, spawnPos, 70, 110, 0.8)
  end
end

