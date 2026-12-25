-- oink.industries
-- lua source: lua/melon_commander/client/vgui/change_preferences_panel.lua
local PANEL = {}

local hintColor = Color(143, 143, 143)
local borderColor = Color(55, 55, 55)
local bodyColor = Color(30, 30, 30)
local headerColor = Color(35, 35, 35)

local function paintCombo(combo, w, h)
  if combo:IsEnabled() then
    draw.RoundedBox(8, 0, 0, w, h, hintColor)
  end

  draw.RoundedBox(8, 1, 1, w-2, h-2, bodyColor)
end

function PANEL:Paint(w, h)
  draw.RoundedBox(8, 0, 0, w, h, bodyColor)
  
  draw.RoundedBoxEx(8, 0, 0, w, 37, borderColor, true, true, false, false)
  draw.RoundedBoxEx(8, 0, 0, w, 36, headerColor, true, true, false, false)
end

function PANEL:Init()
  self:SetSize(300, 300)
  self:SetTitle("")
  self:ShowCloseButton(false)

  self:InitializeControlBar()
  self:InitializePreferences()
end

function PANEL:InitializeData()
  local targetPly = MelonCommander.Players[self.targetPlyIdentifier]
  if targetPly == nil then
    self.preferencesTable = MelonCommander.CreatePlayerPreferences()
  else
    self.preferencesTable = MelonCommander.CopyPreferencesFromPlayer(targetPly)
  end
end

function PANEL:InitializeControlBar()
  self.titleLabel = vgui.Create("DLabel", self)
  self.titleLabel:SetText("Melon Commander")
  self.titleLabel:SetFont(MelonCommander.FontRegular)
  self.titleLabel:SetTextColor(Color(255, 255, 255))
  self.titleLabel:SetPos(15, 10)
  self.titleLabel:SetSize(200, 18)

  self.subtitleLabel = vgui.Create("DLabel", self)
  self.subtitleLabel:SetText("Preferences")
  self.subtitleLabel:SetFont(MelonCommander.FontRegular)
  self.subtitleLabel:SetTextColor(Color(143, 143, 143))
  self.subtitleLabel:SetPos(145, 10)
  self.subtitleLabel:SetSize(100, 18)

  self.closeButton = vgui.Create("DImageButton", self)
  self.closeButton:SetImage("icon16/cross.png")
  self.closeButton:SetPos(self:GetWide() - 32, 10)
  self.closeButton:SetDisabled(false)
  self.closeButton:SizeToContents()

  self.closeButton.DoClick = function()
    self:Close()
  end
end

function PANEL:InitializePreferences()
  self.preferencesHeaderPanel = vgui.Create("DPanel", self)
  self.preferencesHeaderPanel:DockMargin(8, 25, 0, 10)
  self.preferencesHeaderPanel:Dock(TOP)
  self.preferencesHeaderPanel:SetTall(16)

  self.preferencesHeaderPanel.Paint = function() end

  self.preferencesIcon = vgui.Create("DImage", self.preferencesHeaderPanel)
  self.preferencesIcon:SetMaterial("icon16/cog.png")
  self.preferencesIcon:DockMargin(0, 0, 0, 0)
  self.preferencesIcon:Dock(LEFT)
  self.preferencesIcon:SetSize(16, 16)

  self.preferencesLabel = vgui.Create("DLabel", self.preferencesHeaderPanel)
  self.preferencesLabel:SetText("Preferences")
  self.preferencesLabel:SetFont(MelonCommander.FontRegular)
  self.preferencesLabel:SetColor(color_white)
  self.preferencesLabel:DockMargin(5, 0, 0, 0)
  self.preferencesLabel:Dock(LEFT)

  self.preferencesLabel:SizeToContents()

  self.preferencesPanel = vgui.Create("DPanel", self)
  self.preferencesPanel:SetMinimumSize(nil, 184)
  self.preferencesPanel:DockMargin(8, 0, 8, 5)
  self.preferencesPanel:Dock(TOP)

  self.preferencesPanel.Paint = function() end

  self.preferencesColorPicker = vgui.Create("DRGBPicker", self.preferencesPanel)
  self.preferencesColorPicker:SetMinimumSize(nil, 184)
  self.preferencesColorPicker:SetWide(30)
  self.preferencesColorPicker:DockMargin(0, 4, 4, 4)
  self.preferencesColorPicker:Dock(LEFT)

  self.preferencesColorPicker.OnChange = function(picker, col)
    self.preferencesTable.Color = col:Copy()
    self:OnPreferenceChanged()
  end

  self.preferencesFactionLabel = vgui.Create("DLabel", self.preferencesPanel)
  self.preferencesFactionLabel:SetText("Faction")
  self.preferencesFactionLabel:SetColor(hintColor)
  self.preferencesFactionLabel:SetFont(MelonCommander.FontRegular)
  self.preferencesFactionLabel:DockMargin(12, 0, 0, 2)
  self.preferencesFactionLabel:Dock(TOP)

  self.preferencesFactionPicker = vgui.Create("DComboBox", self.preferencesPanel)
  self.preferencesFactionPicker:SetMinimumSize(nil, 34)
  self.preferencesFactionPicker:SetSortItems(false)
  self.preferencesFactionPicker:SetFont(MelonCommander.FontWeak)
  self.preferencesFactionPicker:SetTextColor(color_white)
  self.preferencesFactionPicker:DockMargin(12, 0, 4, 4)
  self.preferencesFactionPicker:Dock(TOP)

  self.preferencesFactionPicker.OnSelect = function(picker, index, value, data)
    self.preferencesTable.Faction = data
    self:OnPreferenceChanged()
  end

  self.preferencesFactionPicker.Paint = paintCombo

  self.preferencesAllianceLabel = vgui.Create("DLabel", self.preferencesPanel)
  self.preferencesAllianceLabel:SetText("Alliance")
  self.preferencesAllianceLabel:SetFont(MelonCommander.FontRegular)
  self.preferencesAllianceLabel:SetColor(hintColor)
  self.preferencesAllianceLabel:DockMargin(12, 4, 0, 2)
  self.preferencesAllianceLabel:Dock(TOP)

  self.preferencesAlliancePicker = vgui.Create("DComboBox", self.preferencesPanel)
  self.preferencesAlliancePicker:SetMinimumSize(nil, 34)
  self.preferencesAlliancePicker:SetSortItems(false)
  self.preferencesAlliancePicker:SetFont(MelonCommander.FontWeak)
  self.preferencesAlliancePicker:SetTextColor(color_white)
  self.preferencesAlliancePicker:DockMargin(12, 0, 4, 4)
  self.preferencesAlliancePicker:Dock(TOP)

  self.preferencesAlliancePicker.OnSelect = function(picker, index, value, data)
    self.preferencesTable.Alliance = data
    self:OnPreferenceChanged()
  end

  self.preferencesAlliancePicker.Paint = paintCombo

  self.preferencesStartingPositionLabel = vgui.Create("DLabel", self.preferencesPanel)
  self.preferencesStartingPositionLabel:SetFont(MelonCommander.FontRegular)
  self.preferencesStartingPositionLabel:SetText("Starting position")
  self.preferencesStartingPositionLabel:SetColor(hintColor)
  self.preferencesStartingPositionLabel:DockMargin(12, 4, 0, 2)
  self.preferencesStartingPositionLabel:Dock(TOP)

  self.preferencesStartingPositionPicker = vgui.Create("DComboBox", self.preferencesPanel)
  self.preferencesStartingPositionPicker:SetMinimumSize(nil, 34)
  self.preferencesStartingPositionPicker:SetSortItems(false)
  self.preferencesStartingPositionPicker:SetFont(MelonCommander.FontWeak)
  self.preferencesStartingPositionPicker:SetTextColor(color_white)
  self.preferencesStartingPositionPicker:DockMargin(12, 0, 4, 4)
  self.preferencesStartingPositionPicker:Dock(TOP)

  self.preferencesStartingPositionPicker.OnSelect = function(picker, index, value, data)
    self.preferencesTable.StartingPosition = data
    self:OnPreferenceChanged()
  end

  self.preferencesStartingPositionPicker.Paint = paintCombo

  self.preferencesWantObserverPicker = vgui.Create("DCheckBoxLabel", self.preferencesHeaderPanel)
  self.preferencesWantObserverPicker:SetText("Observer Mode")
  self.preferencesWantObserverPicker:SetTextColor(color_white)
  self.preferencesWantObserverPicker:SetFont(MelonCommander.FontRegular)
  self.preferencesWantObserverPicker:DockMargin(24, 0, 0, 0)
  self.preferencesWantObserverPicker:Dock(LEFT)

  self.preferencesWantObserverPicker.OnChange = function(picker, value)
    self.preferencesTable.WantObserver = value
    self:OnPreferenceChanged()
  end
end

function PANEL:UpdatePreferences()
  self.replicatePreferences = false

  local pickersEnabled = not self.preferencesTable.WantObserver

  -- Color picker

  self.preferencesColorPicker:SetEnabled(pickersEnabled)

  -- Label

  self.preferencesLabel:SetText(self.targetPlyIdentifier)
  self.preferencesLabel:SizeToContents()

  -- Faction picker

  self.preferencesFactionPicker:Clear()
  self.preferencesFactionPicker:SetEnabled(pickersEnabled)

  for k, v in pairs(MelonCommander.Factions) do
    self.preferencesFactionPicker:AddChoice(v.DisplayName, k)

    if k == self.preferencesTable.Faction then
      self.preferencesFactionPicker:SetValue(v.DisplayName)
    end
  end

  -- Alliance picker

  self.preferencesAlliancePicker:Clear()
  self.preferencesAlliancePicker:SetEnabled(pickersEnabled)

  local noAlliance = MelonCommander.AllianceToString(MelonCommander.NoAlliance)
  self.preferencesAlliancePicker:AddChoice(noAlliance, MelonCommander.NoAlliance)

  for i = 0, game.MaxPlayers() do
    self.preferencesAlliancePicker:AddChoice(tostring(i), i)
  end

  local selectedAlliance = MelonCommander.AllianceToString(self.preferencesTable.Alliance)
  self.preferencesAlliancePicker:SetValue(selectedAlliance)

  -- Starting position picker

  self.preferencesStartingPositionPicker:Clear()
  self.preferencesStartingPositionPicker:SetEnabled(pickersEnabled)

  local randomPosition = MelonCommander.StartingPositionToString(MelonCommander.RandomStartingPosition)
  self.preferencesStartingPositionPicker:AddChoice(randomPosition, MelonCommander.RandomStartingPosition)

  for k, v in ipairs(MelonCommander.GetStartingPositions()) do
    if MelonCommander.IsStartingPositionTaken(v) then continue end
    
    self.preferencesStartingPositionPicker:AddChoice(v, v)
  end

  local selectedStartingPosition = MelonCommander.StartingPositionToString(self.preferencesTable.StartingPosition)
  self.preferencesStartingPositionPicker:SetValue(selectedStartingPosition)

  -- Want observer picker

  self.preferencesWantObserverPicker:SetValue(self.preferencesTable.WantObserver)

  self.replicatePreferences = true
end

function PANEL:OnPreferenceChanged()
  if not self.replicatePreferences then return end
  if self.targetPlyIdentifier == nil then return end

  local preferenceUpdateTimer = MelonCommander.Utility.String.Decorate("preference_update_timer")
  if timer.Exists(preferenceUpdateTimer) then
    timer.Stop(preferenceUpdateTimer)
    timer.Start(preferenceUpdateTimer)
    return 
  end

  timer.Create(preferenceUpdateTimer, 0.25, 1, function()
    MelonCommander.ReplicateOtherPlayerPreferences(self.targetPlyIdentifier, self.preferencesTable)
  end)
end

vgui.Register(MelonCommander.GUI.Identifiers.ChangePreferencesPanel, PANEL, "DFrame")
