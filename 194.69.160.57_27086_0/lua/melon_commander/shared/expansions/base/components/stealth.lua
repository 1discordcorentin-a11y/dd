-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/components/stealth.lua
local stealth = MelonCommander.RegisterComponentTemplate(
  MelonCommander.Expansions.Base.Component.Stealth
)

stealth.InvisibilityMaterial = "melon_commander/invisibility"

stealth.EnterStealthSound = "melon_commander/invis_in.wav"
stealth.LeaveStealthSound = "melon_commander/invis_out.wav"

stealth.Netvars = {
  MelonCommander.CreateComponentNetvar("Bool", "UnitIsInvisible")
}

stealth.EnterInvisibility = function(ent, data)
  data.OriginalMaterial = ent:GetMaterial()

  if not ent:GetUnitIsInvisible() then
    sound.Play(stealth.EnterStealthSound, ent:GetPos(), 100, 100, 0.8)
  end

  ent:SetUnitIsInvisible(true)
  ent:SetMaterial(stealth.InvisibilityMaterial)
  ent:MarkAsSeeThrough()
end

stealth.LeaveInvisibility = function(ent, data)
  if data.OriginalMaterial ~= nil then
    ent:SetMaterial(data.OriginalMaterial)
  end

  if ent:GetUnitIsInvisible() then
    sound.Play(stealth.LeaveStealthSound, ent:GetPos(), 100, 100, 1.1)
  end

  ent:SetUnitIsInvisible(false)
  ent:UnmarkAsSeeThrough()

  data.NextStealth = CurTime() + data.StealthDelay
end

stealth.OnUseWeapon = function(ent, data)
  stealth.LeaveInvisibility(ent, data)
end

stealth.ServerInitialize = function(ent, data)
  data.StealthDelay = data.StealthDelay or 1.0

  data.Initialized = false
  data.CanStealth = false

  data.NextStealth = CurTime()

  ent:AddTargetableCheck(function()
    return not ent:GetUnitIsInvisible()
  end)
end

stealth.ServerThink = function(ent, data)
  if not IsValid(ent) then return end
  if not ent:IsFinishedBuilding() then return end

  local curTime = CurTime()

  if not data.Initialized then
    if data.StartStealthed then
      data.CanStealth = true
      data.NextStealth = curTime
    end

    data.Initialized = true
    return
  end

  if data.CanStealth and not ent:GetUnitIsInvisible() then
    if curTime >= data.NextStealth then
      stealth.EnterInvisibility(ent, data)
    end
  end
end

stealth.ClientThink = function(ent, data)
  local localPly, localPlyIdentifier = MelonCommander.GetLocalPlayer()
  local isEnemyUnit = not localPly.IsObserver
  isEnemyUnit = isEnemyUnit and ent:GetUnitOwner() ~= localPlyIdentifier
  isEnemyUnit = isEnemyUnit and (not MelonCommander.IsSameAlliance(ent:GetBelongingAlliance(), localPly.Alliance))

  if isEnemyUnit then
    if ent:GetUnitIsInvisible() then
      ent:SetNoDraw(true)
    else
      ent:SetNoDraw(false)
    end
  end
end

