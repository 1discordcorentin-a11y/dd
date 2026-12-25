-- oink.industries
-- lua source: lua/melon_commander/client/selection.lua
MelonCommander.Selection = MelonCommander.Selection or {
  IsSelecting = false,
  SelectionStart = vector_zero,
  SelectionEnd = vector_zero,

  SelectedUnits = {},

  LastFinishAt = 0,
}

MelonCommander.ControlGroups = MelonCommander.ControlGroups or {}

function MelonCommander.InteractWithSelection()
  net.Start(MelonCommander.Net.InteractSelectionNetMessage)
  net.SendToServer()
end

function MelonCommander.GetSelectionCircle()
  local selectionEnd = MelonCommander.Selection.SelectionEnd
  local selectionStart = MelonCommander.Selection.SelectionStart

  local selectionDifference = selectionEnd - selectionStart
  local selectionRadius = selectionDifference:Length() / 2.0
  local selectionCenter = selectionStart + (selectionDifference / 2.0)

  return selectionCenter, selectionRadius
end

function MelonCommander.BeginSelection()
  if not MelonCommander.IsPlayerActive(MelonCommander.GetLocalPlayer()) then return end
  
  local eyeTrace = LocalPlayer():GetEyeTrace()
  local selectionStart = eyeTrace.HitPos

  MelonCommander.Selection.SelectionStart = selectionStart
  MelonCommander.Selection.SelectionEnd = selectionStart
  MelonCommander.Selection.IsSelecting = true
end

function MelonCommander.FinishSelection()
  local selectionCenter, selectionRadius = MelonCommander.GetSelectionCircle()

  local groupSelection = input.IsKeyDown(KEY_LSHIFT)
  if not groupSelection then
    MelonCommander.ClearSelection()
  end

  local timeSinceLastFinish = RealTime() - MelonCommander.Selection.LastFinishAt
  
  MelonCommander.Selection.LastFinishAt = RealTime()
  MelonCommander.Selection.IsSelecting = false

  local singleSelectionMaxRadius = 10.0

  local sameTypeSelectionBonusRadius = 300.0
  local sameTypeSelectionTimeWindow = 0.25

  local unitIdentifierFilter = nil

  if selectionRadius <= singleSelectionMaxRadius then
    local eyeTrace = LocalPlayer():GetEyeTrace()
    local hitEntity = eyeTrace.Entity

    if not MelonCommander.IsUnitSuitableForSelection(hitEntity) then return end

    if timeSinceLastFinish < sameTypeSelectionTimeWindow then
      selectionRadius = selectionRadius + sameTypeSelectionBonusRadius
      unitIdentifierFilter = hitEntity:GetUnitIdentifier()
    else
      MelonCommander.SingleSelection(hitEntity)
      return
    end
  end

  if selectionCenter == nil then return end
  MelonCommander.CylinderSelect(selectionCenter, selectionRadius, unitIdentifierFilter)
end

function MelonCommander.CylinderSelect(center, radius, unitIdentifierFilter)
  local unitEntsOnMap = ents.FindByClass("ent_melon_commander_unit")
  for k, v in ipairs(unitEntsOnMap) do
    if not MelonCommander.IsUnitSuitableForSelection(v) then continue end
    if unitIdentifierFilter ~= nil then
      local currentIdentifier = v:GetUnitIdentifier()
      if currentIdentifier ~= unitIdentifierFilter then continue end
    end

    local horizontalDistance = v:GetPos():Distance2D(center)
    if horizontalDistance > radius then continue end
    
    MelonCommander.AddUnitToSelection(v)
  end
end

function MelonCommander.SingleSelection(unit)
  if MelonCommander.IsUnitSelected(unit) then
    MelonCommander.RemoveUnitFromSelection(unit)
  else
    MelonCommander.AddUnitToSelection(unit)
  end
end

function MelonCommander.IsUnitSuitableForSelection(unit)
  local plyIdentifier = MelonCommander.GetPlayerIdentifierFromEngine(LocalPlayer())

  if not MelonCommander.IsEntityUnit(unit) then return false end
  
  local unitOwner = unit:GetUnitOwner()
  if unitOwner ~= plyIdentifier then return false end
  
  local unitTemplate = unit:GetUnitTemplate()
  if not unitTemplate.Selectable then return false end
  
  if unit:GetUnitIsTurret() then return false end
  return true
end

function MelonCommander.ThinkSelection()
  local eyeTrace = LocalPlayer():GetEyeTrace()
  local selectionEnd = eyeTrace.HitPos

  MelonCommander.Selection.SelectionEnd = selectionEnd
end

function MelonCommander.DrawSelection()
  local selectionCenter, selectionRadius = MelonCommander.GetSelectionCircle()

  MelonCommander.Utility.Render.DeferDrawCall(function()
    MelonCommander.Utility.Render.DrawWorldCircle(selectionCenter, selectionRadius, color_white, true)
  end)
end

function MelonCommander.ProcessSelection()
  if MelonCommander.LocalPlayerIntent.Kind ~= MelonCommander.PlayerIntentKind.None and
      MelonCommander.LocalPlayerIntent.Kind ~= MelonCommander.PlayerIntentKind.IssueUnitOrder then
    return false 
  end

  if vgui.CursorVisible() then return false end

  if not MelonCommander.Selection.IsSelecting then
    if input.IsMouseDown(MOUSE_LEFT) then
      MelonCommander.BeginSelection()
    end

    return false
  end

  MelonCommander.ThinkSelection()

  if not input.IsMouseDown(MOUSE_LEFT) then
    MelonCommander.FinishSelection()
    MelonCommander.ReplicateSelection()

    local hasAnyUnitsSelected = MelonCommander.Utility.Table.NonSequentialLength(
      MelonCommander.Selection.SelectedUnits
    ) > 0

    return hasAnyUnitsSelected
  end

  return false
end

function MelonCommander.ProcessControlGroups()
  if input.IsKeyDown(KEY_LCONTROL) then
    for k, v in pairs(MelonCommander.ControlGroups) do
      if input.IsKeyDown(v.Key) then
        MelonCommander.ClearControlGroup(k)
        for _, u in pairs(MelonCommander.Selection.SelectedUnits) do
          MelonCommander.SetUnitControlGroup(u, k)
        end
      end
    end

    return false
  end

  local shouldCheckIntent = false
  local controlGroupSelectionDelay = 0.1

  for k, v in pairs(MelonCommander.ControlGroups) do
    local selectionElapsed = RealTime() - v.LastSelection
    if selectionElapsed >= controlGroupSelectionDelay and input.IsKeyDown(v.Key) then
      if MelonCommander.Utility.Table.NonSequentialLength(v.Units) <= 0 then continue end
      
      MelonCommander.SelectControlGroup(k)
      shouldCheckIntent = true

      v.LastSelection = RealTime()
    end
  end

  if shouldCheckIntent then
    MelonCommander.ReplicateSelection()

    local hasAnyUnitsSelected = MelonCommander.Utility.Table.NonSequentialLength(
      MelonCommander.Selection.SelectedUnits
    ) > 0

    return hasAnyUnitsSelected
  end

  return false
end

function MelonCommander.ClearSelection()
  for k, v in pairs(MelonCommander.Selection.SelectedUnits) do
    if not MelonCommander.IsEntityUnit(v) then continue end
    
    local unitState = v:GetUnitState()
    unitState.isSelected = false
  end

  MelonCommander.Selection.SelectedUnits = {}
end

function MelonCommander.CreateControlGroup(name, key)
  MelonCommander.ControlGroups[name] = {
    Key = key,
    Units = {},
    LastSelection = 0,
  }
end

function MelonCommander.ResetUnitControlGroup(unit)
  if not MelonCommander.IsUnitSuitableForSelection(unit) then return end

  local unitState = unit:GetUnitState()
  local controlGroupName = unitState.controlGroupName
  if controlGroupName == nil then return end

  unitState.controlGroupName = nil

  local controlGroup = MelonCommander.ControlGroups[controlGroupName]
  if controlGroup == nil then return end

  controlGroup.Units[unit:EntIndex()] = nil
end

function MelonCommander.ClearControlGroup(controlGroupName)
  local controlGroup = MelonCommander.ControlGroups[controlGroupName]
  if controlGroup == nil then return end

  controlGroup.Units = {}
end

function MelonCommander.SetUnitControlGroup(unit, controlGroupName)
  if not MelonCommander.IsUnitSuitableForSelection(unit) then return end

  MelonCommander.ResetUnitControlGroup(unit)
  
  local controlGroup = MelonCommander.ControlGroups[controlGroupName]
  if controlGroup == nil then return end

  local unitState = unit:GetUnitState()
  unitState.controlGroupName = controlGroupName

  controlGroup.Units[unit:EntIndex()] = unit
end

function MelonCommander.SelectControlGroup(controlGroupName)
  local controlGroup = MelonCommander.ControlGroups[controlGroupName]
  if controlGroup == nil then return end

  if MelonCommander.Utility.Table.NonSequentialLength(controlGroup) == 0 then return end

  local groupSelection = input.IsKeyDown(KEY_LSHIFT)
  if not groupSelection then
    MelonCommander.ClearSelection()
  end

  for k, v in pairs(controlGroup.Units) do
    if not MelonCommander.IsUnitSuitableForSelection(v) then return end
    MelonCommander.AddUnitToSelection(v)
  end
end

function MelonCommander.AddUnitToSelection(unit)
  if MelonCommander.IsUnitSelected(unit) then return end

  MelonCommander.Selection.SelectedUnits[unit:EntIndex()] = unit

  local unitState = unit:GetUnitState()
  unitState.isSelected = true
end

function MelonCommander.RemoveUnitFromSelection(unit)
  MelonCommander.Selection.SelectedUnits[unit:EntIndex()] = nil

  local unitState = unit:GetUnitState()
  unitState.isSelected = false
end

function MelonCommander.IsUnitSelected(unit)
  local unitState = unit:GetUnitState()

  return unitState.isSelected
end

function MelonCommander.ReplicateSelection()
  net.Start(MelonCommander.Net.UpdateSelectionNetMessage)

  local selectionCount = MelonCommander.Utility.Table.NonSequentialLength(MelonCommander.Selection.SelectedUnits)
  net.WriteUInt(selectionCount, 32)
  net.WriteFloat(RealTime())
  for k, v in pairs(MelonCommander.Selection.SelectedUnits) do 
    net.WriteEntity(v)
  end

  net.SendToServer()
end

MelonCommander.CreateControlGroup("0", KEY_PAD_0)
MelonCommander.CreateControlGroup("1", KEY_PAD_1)
MelonCommander.CreateControlGroup("2", KEY_PAD_2)
MelonCommander.CreateControlGroup("3", KEY_PAD_3)
MelonCommander.CreateControlGroup("4", KEY_PAD_4)
MelonCommander.CreateControlGroup("5", KEY_PAD_5)
MelonCommander.CreateControlGroup("6", KEY_PAD_6)
MelonCommander.CreateControlGroup("7", KEY_PAD_7)
MelonCommander.CreateControlGroup("8", KEY_PAD_8)
MelonCommander.CreateControlGroup("9", KEY_PAD_9)

