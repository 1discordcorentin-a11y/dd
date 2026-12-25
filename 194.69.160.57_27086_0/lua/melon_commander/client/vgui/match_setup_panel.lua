-- oink.industries
-- lua source: lua/melon_commander/client/vgui/match_setup_panel.lua
local PANEL = {}

local disabledColor = Color(180, 180, 180)
local hintColor = Color(143, 143, 143)
local borderColor = Color(55, 55, 55)
local bodyColor = Color(30, 30, 30)
local headerColor = Color(35, 35, 35)
local listHeaderColor = Color(41, 41, 41)

local badColor = Color(255, 50, 50)

local function paintCombo(combo, w, h)
  if combo:IsEnabled() then
    draw.RoundedBox(8, 0, 0, w, h, hintColor)
  end
  
  draw.RoundedBox(8, 1, 1, w-2, h-2, bodyColor)
end

local function paintButton(button, w, h)
  if button:GetDisabled() then
    draw.RoundedBox(8, 0, 0, w, h, disabledColor)
    return
  end

  if button:IsHovered() then
    button:SetColor(Color(70, 70, 70))
  else
    button:SetColor(color_black)
  end

  draw.RoundedBox(8, 0, 0, w, h, color_white)
end

local function paintTab(tab, w, h)
  if tab:IsActive() then
    surface.SetDrawColor(color_white)
    surface.DrawLine(0, h-1, w, h-1)
  end
end

local function paintButtonOutlined(button, w, h)
  if button:GetDisabled() then
    draw.RoundedBox(8, 0, 0, w, h, disabledColor)
    draw.RoundedBox(8, 1, 1, w-2, h-2, bodyColor)

    return
  end
  
  local isHovered = button:IsHovered()
  if isHovered then
    button:SetColor(color_black)
  else
    button:SetColor(color_white)
  end

  draw.RoundedBox(8, 0, 0, w, h, color_white)
  if not isHovered then
    draw.RoundedBox(8, 1, 1, w-2, h-2, bodyColor)
  end
end

function PANEL:Paint(w, h)
  draw.RoundedBox(8, 0, 0, w, h, bodyColor)
  
  draw.RoundedBoxEx(8, 0, 0, w, 37, borderColor, true, true, false, false)
  draw.RoundedBoxEx(8, 0, 0, w, 36, headerColor, true, true, false, false)
end

function PANEL:Init()
  self.openedAt = CurTime()
  
  self:SetSize(647, 650)
  self:SetTitle("")
  self:ShowCloseButton(false)

  self:SetupConstantMenuOptions()

  self:InitializeControlBar()
  self:InitializeTabs()
  self:InitializeBottomButtons()
  
  self:FullUpdate()
end

function PANEL:Think()
  if CurTime() - self.openedAt < 0.7 then return end

  local reloadKeyBind = input.LookupBinding("+reload")
  if reloadKeyBind == nil then return end

  local reloadKey = input.GetKeyCode(reloadKeyBind)
  if input.IsKeyDown(reloadKey) then self:Close() end
end

function PANEL:SetupConstantMenuOptions()
  self.startingWaterOptions = {
    500,
    1000,
    2000,
    5000,
    10000,
    25000,
    50000,
    75000,
    100000
  }
end

function PANEL:InitializeTabs()
  self.tabs = vgui.Create("DPropertySheet", self)
  self.tabs:SetPadding(0)
  self.tabs:DockMargin(0, 20, 0, 0)
  self.tabs:Dock(FILL)

  self.tabs.Paint = function(tabs, w, h) 
    surface.SetDrawColor(borderColor)
    surface.DrawLine(0, 27, w, 27)
  end

  self:InitializeSetupTab()
  self:InitializeRulesTab()
  self:InitializeAITab()
end

function PANEL:InitializeSetupTab()
  self.setupTab = vgui.Create("DPanel")
  self.setupTab.Paint = function() end

  self:InitializePlayers()
  self:InitializePreferences()

  local setupSheet = self.tabs:AddSheet("Setup", self.setupTab, "icon16/flag_blue.png")
  setupSheet.Tab.Paint = paintTab
  setupSheet.Tab:SetFont(MelonCommander.FontRegular)
end

function PANEL:InitializeRulesTab()
  self.rulesTab = vgui.Create("DPanel")
  self.rulesTab.Paint = function() end

  self:InitializeGameRules()

  local rulesSheet = self.tabs:AddSheet("Rules", self.rulesTab, "icon16/shield.png")
  rulesSheet.Tab.Paint = paintTab
  rulesSheet.Tab:SetFont(MelonCommander.FontRegular)
end

function PANEL:InitializeAITab()
  self.aiTab = vgui.Create("DPanel")
  self.aiTab.Paint = function() end

  self:InitializeAI()

  local aiSheet = self.tabs:AddSheet("AI", self.aiTab, "icon16/plugin.png")
  aiSheet.Tab.Paint = paintTab
  aiSheet.Tab:SetFont(MelonCommander.FontRegular)
end

function PANEL:InitializeControlBar()
  self.titleLabel = vgui.Create("DLabel", self)
  self.titleLabel:SetText("Melon Commander")
  self.titleLabel:SetFont(MelonCommander.FontRegular)
  self.titleLabel:SetTextColor(Color(255, 255, 255))
  self.titleLabel:SetPos(15, 10)
  self.titleLabel:SetSize(200, 18)

  self.subtitleLabel = vgui.Create("DLabel", self)
  self.subtitleLabel:SetText("Match setup")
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

function PANEL:InitializePlayers()
  self.playersHeaderPanel = vgui.Create("DPanel", self.setupTab)
  self.playersHeaderPanel:DockMargin(8, 20, 0, 10)
  self.playersHeaderPanel:Dock(TOP)
  self.playersHeaderPanel:SetTall(16)

  self.playersHeaderPanel.Paint = function() end

  self.playersIcon = vgui.Create("DImage", self.playersHeaderPanel)
  self.playersIcon:SetMaterial("icon16/group.png")
  self.playersIcon:Dock(LEFT)
  self.playersIcon:SetSize(16, 16)

  self.playersLabel = vgui.Create("DLabel", self.playersHeaderPanel)
  self.playersLabel:SetText("Players")
  self.playersLabel:SetFont(MelonCommander.FontRegular)
  self.playersLabel:SetColor(color_white)
  self.playersLabel:DockMargin(5, 0, 0, 0)
  self.playersLabel:Dock(LEFT)

  local playerCount = MelonCommander.Utility.Table.NonSequentialLength(MelonCommander.Players)

  self.playersCountLabel = vgui.Create("DLabel", self.playersHeaderPanel)
  self.playersCountLabel:SetText("("..tostring(playerCount)..")")
  self.playersCountLabel:SetFont(MelonCommander.FontRegular)
  self.playersCountLabel:SetColor(hintColor)
  self.playersCountLabel:DockMargin(-10, 0, 0, 0)
  self.playersCountLabel:Dock(LEFT)

  self.playersPanel = vgui.Create("DListView", self.setupTab)
  self.playersPanel:SetMinimumSize(615, 182)
  self.playersPanel:SetMultiSelect(false)
  self.playersPanel:DockMargin(8, 0, 8, 5)
  self.playersPanel:Dock(TOP)

  local columns = {
    "Name",
    "Faction",
    "Alliance",
    "Starting position"
  }

  for k, v in ipairs(columns) do
    local column = self.playersPanel:AddColumn(v)
    local header = column.Header
    header:SetFont(MelonCommander.FontWeak)
    header:SetTextColor(hintColor)

    local isFirst = (k == 1)
    local isLast = (k == #columns)

    header.Paint = function(hdr, w, h)
      draw.RoundedBoxEx(8, 0, 0, w, h, borderColor, isFirst, isLast, false, false)
      draw.RoundedBoxEx(8, 1, 1, w-2, h-2, listHeaderColor, isFirst, isLast, false, false)
    end
  end

  self.playersPanel.Paint = function(panel, w, h)
    draw.RoundedBox(8, 0, 0, w, h, borderColor)
    draw.RoundedBox(8, 1, 1, w-2, h-2, bodyColor)
  end

  self.addBotButton = vgui.Create("DButton", self.setupTab)
  self.addBotButton:SetText("Add a bot")
  self.addBotButton:SetMinimumSize(nil, 32)
  self.addBotButton:SetFont(MelonCommander.FontRegular)
  self.addBotButton:DockMargin(10, 10, 10, 10)
  self.addBotButton:Dock(TOP)

  self.addBotButton.Paint = paintButton

  local enginePlayer = LocalPlayer()
  if not enginePlayer:IsAdmin() then
    self.addBotButton:SetDisabled(true)
    return
  end

  self.addBotButton.DoClick = function()
    self:OnAddBotPressed()
  end
end

function PANEL:InitializePreferences()
  self.preferencesHeaderPanel = vgui.Create("DPanel", self.setupTab)
  self.preferencesHeaderPanel:DockMargin(8, 10, 0, 10)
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

  self.preferencesPanel = vgui.Create("DPanel", self.setupTab)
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
    MelonCommander.LocalPlayerPreferences.Color = col:Copy()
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
    MelonCommander.LocalPlayerPreferences.Faction = data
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
    MelonCommander.LocalPlayerPreferences.Alliance = data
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
    MelonCommander.LocalPlayerPreferences.StartingPosition = data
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
    MelonCommander.LocalPlayerPreferences.WantObserver = value
    self:OnPreferenceChanged()
  end
end

function PANEL:InitializeGameRules()
  local enginePlayer = LocalPlayer()

  -- Starting water

  self.gameRulesStartingWaterLabel = vgui.Create("DLabel", self.rulesTab)
  self.gameRulesStartingWaterLabel:SetFont(MelonCommander.FontRegular)
  self.gameRulesStartingWaterLabel:SetText("Starting water")
  self.gameRulesStartingWaterLabel:SetColor(hintColor)
  self.gameRulesStartingWaterLabel:DockMargin(8, 20, 8, 5)
  self.gameRulesStartingWaterLabel:Dock(TOP)

  self.gameRulesStartingWaterPicker = vgui.Create("DComboBox", self.rulesTab)
  self.gameRulesStartingWaterPicker:SetMinimumSize(nil, 34)
  self.gameRulesStartingWaterPicker:SetSortItems(false)
  self.gameRulesStartingWaterPicker:SetFont(MelonCommander.FontWeak)
  self.gameRulesStartingWaterPicker:SetTextColor(color_white)
  self.gameRulesStartingWaterPicker:DockMargin(8, 0, 8, 5)
  self.gameRulesStartingWaterPicker:Dock(TOP)

  self.gameRulesStartingWaterPicker.OnSelect = function(picker, index, value, data)
    if not enginePlayer:IsAdmin() then return end

    MelonCommander.GameRulesPreferences.StartingWater = data
    self:OnGameRuleChanged()
  end

  self.gameRulesStartingWaterPicker.Paint = paintCombo

  -- Instant build

  self.gameRulesInstantBuildPicker = vgui.Create("DCheckBoxLabel", self.rulesTab)
  self.gameRulesInstantBuildPicker:SetText("Instant Build")
  self.gameRulesInstantBuildPicker:SetTextColor(color_white)
  self.gameRulesInstantBuildPicker:SetFont(MelonCommander.FontRegular)
  self.gameRulesInstantBuildPicker:DockMargin(8, 10, 8, 5)
  self.gameRulesInstantBuildPicker:Dock(TOP)

  self.gameRulesInstantBuildPicker.OnChange = function(picker, value)
    if not enginePlayer:IsAdmin() then return end

    MelonCommander.GameRulesPreferences.InstantBuild = value
    self:OnGameRuleChanged()
  end

  -- Build queue

  self.gameRulesBuildQueuePicker = vgui.Create("DCheckBoxLabel", self.rulesTab)
  self.gameRulesBuildQueuePicker:SetText("Build Queue")
  self.gameRulesBuildQueuePicker:SetTextColor(color_white)
  self.gameRulesBuildQueuePicker:SetFont(MelonCommander.FontRegular)
  self.gameRulesBuildQueuePicker:DockMargin(8, 0, 8, 5)
  self.gameRulesBuildQueuePicker:Dock(TOP)

  self.gameRulesBuildQueuePicker.OnChange = function(picker, value)
    if not enginePlayer:IsAdmin() then return end

    MelonCommander.GameRulesPreferences.BuildQueue = value
    self:OnGameRuleChanged()
  end

  -- Engineer Outpost Coexsistence Unban

  self.gameRulesEngineersCoexistingWithOutpostsPicker = vgui.Create("DCheckBoxLabel", self.rulesTab)
  self.gameRulesEngineersCoexistingWithOutpostsPicker:SetText("Engineer and Outpost coexistence")
  self.gameRulesEngineersCoexistingWithOutpostsPicker:SetTextColor(color_white)
  self.gameRulesEngineersCoexistingWithOutpostsPicker:SetFont(MelonCommander.FontRegular)
  self.gameRulesEngineersCoexistingWithOutpostsPicker:DockMargin(8, 0, 8, 5)
  self.gameRulesEngineersCoexistingWithOutpostsPicker:Dock(TOP)

  self.gameRulesEngineersCoexistingWithOutpostsPicker.OnChange = function(picker, value)
    if not enginePlayer:IsAdmin() then return end

    MelonCommander.GameRulesPreferences.EngineersCoexistingWithOutposts = value
    self:OnGameRuleChanged()
  end

  -- Starting unit health

  self.gameRulesStartingUnitHealthPicker = vgui.Create("DNumSlider", self.rulesTab)
  self.gameRulesStartingUnitHealthPicker:SetSize(300, 20)
  self.gameRulesStartingUnitHealthPicker:SetMin(1)
  self.gameRulesStartingUnitHealthPicker:SetMax(10000)
  self.gameRulesStartingUnitHealthPicker:SetDecimals(0)
  self.gameRulesStartingUnitHealthPicker:SetText("Command Center Health")
  self.gameRulesStartingUnitHealthPicker:DockMargin(8, 10, 8, 5)
  self.gameRulesStartingUnitHealthPicker:Dock(TOP)

  self.gameRulesStartingUnitHealthPicker.Label:SetColor(hintColor)
  self.gameRulesStartingUnitHealthPicker.Label:SetFont(MelonCommander.FontRegular)

  self.gameRulesStartingUnitHealthPicker.OnValueChanged = function(picker, value)
    if not enginePlayer:IsAdmin() then return end

    MelonCommander.GameRulesPreferences.StartingUnitHealth = value
    self:OnGameRuleChanged()
  end

  -- Build height

  self.gameRulesBuildHeightPicker = vgui.Create("DNumSlider", self.rulesTab)
  self.gameRulesBuildHeightPicker:SetSize(300, 20)
  self.gameRulesBuildHeightPicker:SetMin(50)
  self.gameRulesBuildHeightPicker:SetMax(5000)
  self.gameRulesBuildHeightPicker:SetDecimals(0)
  self.gameRulesBuildHeightPicker:SetText("Build height")
  self.gameRulesBuildHeightPicker:DockMargin(8, 10, 8, 5)
  self.gameRulesBuildHeightPicker:Dock(TOP)

  self.gameRulesBuildHeightPicker.Label:SetColor(hintColor)
  self.gameRulesBuildHeightPicker.Label:SetFont(MelonCommander.FontRegular)

  self.gameRulesBuildHeightPicker.OnValueChanged = function(picker, value)
    if not enginePlayer:IsAdmin() then return end

    MelonCommander.GameRulesPreferences.BuildHeight = value
    self:OnGameRuleChanged()
  end

  -- Banned units - label

  self.gameRulesBannedUnitsLabel = vgui.Create("DLabel", self.rulesTab)
  self.gameRulesBannedUnitsLabel:SetFont(MelonCommander.FontRegular)
  self.gameRulesBannedUnitsLabel:SetText("Allowed units")
  self.gameRulesBannedUnitsLabel:SetColor(hintColor)
  self.gameRulesBannedUnitsLabel:DockMargin(8, 10, 8, 5)
  self.gameRulesBannedUnitsLabel:Dock(TOP)

  -- Banned units - List

  self.gameRulesBannedUnitsPicker = vgui.Create("DListView", self.rulesTab)
  self.gameRulesBannedUnitsPicker:SetMinimumSize(615, 204)
  self.gameRulesBannedUnitsPicker:AddColumn("")
  self.gameRulesBannedUnitsPicker:AddColumn("")
  self.gameRulesBannedUnitsPicker:SetHideHeaders(true)
  self.gameRulesBannedUnitsPicker:SetMultiSelect(false)
  self.gameRulesBannedUnitsPicker:DockMargin(8, 0, 8, 5)
  self.gameRulesBannedUnitsPicker:Dock(TOP)

  self.gameRulesBannedUnitsPicker.OnRowSelected = function(picker, rowIndex, row)
    if not enginePlayer:IsAdmin() then return end

    self.gameRulesBannedUnitsSwitch:SetDisabled(false)

    local unitTemplate = MelonCommander.Units[row.unitIdentifier]
    local isBanned = MelonCommander.GameRules.BannedUnits[row.unitIdentifier] ~= nil

    if isBanned then
      self.gameRulesBannedUnitsSwitch:SetText("Allow "..unitTemplate.DisplayName)
    else
      self.gameRulesBannedUnitsSwitch:SetText("Ban "..unitTemplate.DisplayName)
    end
  end

  self.gameRulesBannedUnitsPicker.Paint = function(panel, w, h)
    draw.RoundedBox(8, 0, 0, w, h, borderColor)
    draw.RoundedBox(8, 1, 1, w-2, h-2, bodyColor)
  end

  -- Banned units - Ban/Allow button

  self.gameRulesBannedUnitsSwitch = vgui.Create("DButton", self.rulesTab)
  self.gameRulesBannedUnitsSwitch:SetText("Select a unit")
  self.gameRulesBannedUnitsSwitch:SetFont(MelonCommander.FontRegular)
  self.gameRulesBannedUnitsSwitch:SetMinimumSize(nil, 32)
  self.gameRulesBannedUnitsSwitch:SetDisabled(true)
  self.gameRulesBannedUnitsSwitch:DockMargin(10, 10, 10, 10)
  self.gameRulesBannedUnitsSwitch:Dock(TOP)

  self.gameRulesBannedUnitsSwitch.Paint = paintButtonOutlined

  self.gameRulesBannedUnitsSwitch.DoClick = function(switch)
    if not enginePlayer:IsAdmin() then return end

    local selectedRowIndex, selectedRow = self.gameRulesBannedUnitsPicker:GetSelectedLine()

    local isBanned = MelonCommander.GameRulesPreferences.BannedUnits[selectedRow.unitIdentifier]
    if isBanned then
      MelonCommander.GameRulesPreferences.BannedUnits[selectedRow.unitIdentifier] = nil
    else
      MelonCommander.GameRulesPreferences.BannedUnits[selectedRow.unitIdentifier] = true
    end

    self:OnGameRuleChanged()
  end

  -- Admin check

  if not enginePlayer:IsAdmin() then
    self.gameRulesInstantBuildPicker:SetDisabled(true)
    self.gameRulesBuildQueuePicker:SetDisabled(true)
    self.gameRulesStartingWaterPicker:SetDisabled(true)
    self.gameRulesBannedUnitsSwitch:SetDisabled(true)
    self.gameRulesEngineersCoexistingWithOutpostsPicker:SetDisabled(true)
  end
end

function PANEL:InitializeAI()
  local enginePlayer = LocalPlayer()

  self.aiCurrentProviderLabel = vgui.Create("DLabel", self.aiTab)
  self.aiCurrentProviderLabel:SetFont(MelonCommander.FontRegular)
  self.aiCurrentProviderLabel:SetText("Logic provider")
  self.aiCurrentProviderLabel:SetColor(hintColor)
  self.aiCurrentProviderLabel:DockMargin(8, 20, 8, 5)
  self.aiCurrentProviderLabel:Dock(TOP)

  self.aiCurrentProviderPicker = vgui.Create("DComboBox", self.aiTab)
  self.aiCurrentProviderPicker:SetMinimumSize(nil, 34)
  self.aiCurrentProviderPicker:SetSortItems(false)
  self.aiCurrentProviderPicker:SetFont(MelonCommander.FontWeak)
  self.aiCurrentProviderPicker:SetTextColor(color_white)
  self.aiCurrentProviderPicker:DockMargin(8, 0, 8, 5)
  self.aiCurrentProviderPicker:Dock(TOP)

  self.aiCurrentProviderPicker.OnSelect = function(picker, index, value, data)
    if not enginePlayer:IsAdmin() then return end

    MelonCommander.GameRulesPreferences.CurrentAIProvider = data
    self:OnGameRuleChanged()
  end

  self.aiCurrentProviderPicker.Paint = paintCombo

  if not enginePlayer:IsAdmin() then
    self.aiCurrentProviderPicker:SetDisabled(true)
  end
end

function PANEL:InitializeBottomButtons()
  self.startMatchButton = vgui.Create("DButton", self)
  self.startMatchButton:SetText("Start")
  self.startMatchButton:SetMinimumSize(nil, 32)
  self.startMatchButton:SetFont(MelonCommander.FontRegular)
  self.startMatchButton:DockMargin(10, 10, 10, 10)
  self.startMatchButton:Dock(BOTTOM)

  self.startMatchButton.Paint = paintButton

  local enginePlayer = LocalPlayer()
  if not enginePlayer:IsAdmin() then
    self.startMatchButton:SetDisabled(true)
    return
  end

  self.startMatchButton.DoClick = function()
    self:OnStartMatchPressed()
  end
end

function PANEL:FullUpdate()
  self:UpdatePlayers()
  self:UpdatePreferences()
  self:UpdateGameRules()
  self:UpdateAI()
end

function PANEL:UpdatePlayers()
  self.playersPanel:Clear()

  local localEnginePlayer = LocalPlayer()

  for k, v in pairs(MelonCommander.Players) do
    local enginePlayer = MelonCommander.GetEnginePlayerFromIdentifier(k)

    local playerFaction = MelonCommander.Factions[v.Faction]
    local playerAlliance = MelonCommander.AllianceToString(v.Alliance)

    local playerName
    
    if IsValid(enginePlayer) then
      playerName = enginePlayer:Name()
      if enginePlayer:IsAdmin() then
        playerName = "*"..playerName
      end
    else
      playerName = k
    end

    local playerStartingPosition = MelonCommander.StartingPositionToString(v.StartingPosition)

    local playerFactionName = playerFaction.DisplayName
    if v.WantObserver then
      playerFactionName = "Observer"
      playerAlliance = "-"
      playerStartingPosition = "-"
    end

    local line = self.playersPanel:AddLine(
      playerName,
      playerFactionName,
      playerAlliance,
      playerStartingPosition
    )

    line:SetMinimumSize(nil, 18)

    for k, c in ipairs(line.Columns) do
      c:SetTextColor(v.Color)
      c:SetFont(MelonCommander.FontWeak)
    end

    if not localEnginePlayer:IsAdmin() then continue end
    if localEnginePlayer == enginePlayer then continue end

    line.OnRightClick = function()
      local plyMenu = DermaMenu()
      plyMenu:AddOption("Change preferences", function()
        if IsValid(MelonCommander.GUI.ChangePreferencesPanel) then
          MelonCommander.GUI.ChangePreferencesPanel:Close()
          MelonCommander.GUI.ChangePreferencesPanel = nil
        end
      
        local changePreferencesPanel = vgui.Create(MelonCommander.GUI.Identifiers.ChangePreferencesPanel)
        changePreferencesPanel.targetPlyIdentifier = k
        changePreferencesPanel:InitializeData()
        changePreferencesPanel:UpdatePreferences()

        MelonCommander.PopupFrame(changePreferencesPanel)
        changePreferencesPanel:SetPos(200, 200)

        MelonCommander.GUI.ChangePreferencesPanel = changePreferencesPanel
      end)

      if v.IsBot then
        plyMenu:AddOption("Remove bot", function()
          self:OnRemoveBotPressed(k)
        end)
      end

      plyMenu:Open()
    end
  end

  self.playersPanel:SortByColumn(1)
  self.playersPanel:InvalidateLayout()
end

function PANEL:UpdatePreferences()
  self.replicatePreferences = false

  local pickersEnabled = not MelonCommander.LocalPlayerPreferences.WantObserver

  -- Color picker

  self.preferencesColorPicker:SetEnabled(pickersEnabled)

  -- Faction picker

  self.preferencesFactionPicker:Clear()
  self.preferencesFactionPicker:SetEnabled(pickersEnabled)

  for k, v in pairs(MelonCommander.Factions) do
    self.preferencesFactionPicker:AddChoice(v.DisplayName, k)

    if k == MelonCommander.LocalPlayerPreferences.Faction then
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

  local selectedAlliance = MelonCommander.AllianceToString(MelonCommander.LocalPlayerPreferences.Alliance)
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

  local selectedStartingPosition = MelonCommander.StartingPositionToString(MelonCommander.LocalPlayerPreferences.StartingPosition)
  self.preferencesStartingPositionPicker:SetValue(selectedStartingPosition)

  -- Want observer picker

  self.preferencesWantObserverPicker:SetValue(MelonCommander.LocalPlayerPreferences.WantObserver)

  self.replicatePreferences = true
end

function PANEL:UpdateGameRules()
  self.replicateGameRules = false

  -- Water picker

  local currentStartingWater = MelonCommander.GameRules.StartingWater

  self.gameRulesStartingWaterPicker:Clear()
  self.gameRulesStartingWaterPicker:SetValue(tostring(currentStartingWater), currentStartingWater)

  for k, v in ipairs(self.startingWaterOptions) do
    self.gameRulesStartingWaterPicker:AddChoice(tostring(v), v)
  end

  -- Instant build picker

  self.gameRulesInstantBuildPicker:SetValue(MelonCommander.GameRules.InstantBuild)

  -- Build queue picker

  self.gameRulesBuildQueuePicker:SetValue(MelonCommander.GameRules.BuildQueue)

  -- Starting health picker

  self.gameRulesStartingUnitHealthPicker:SetValue(MelonCommander.GameRules.StartingUnitHealth)

  -- Build height picker

  self.gameRulesBuildHeightPicker:SetValue(MelonCommander.GameRules.BuildHeight)
  
  -- Engineer Outposts Coexistence Unban picker
  self.gameRulesEngineersCoexistingWithOutpostsPicker:SetValue(MelonCommander.GameRules.EngineersCoexistingWithOutposts)

  -- Banned units picker
  self.gameRulesBannedUnitsSwitch:SetDisabled(true)
  self.gameRulesBannedUnitsSwitch:SetText("Select a unit")
  self.gameRulesBannedUnitsPicker:Clear()

  local allAvailableUnits = {}
  for k, f in pairs(MelonCommander.Factions) do
    for k, u in pairs(f.AvailableUnits) do
      local unitTemplate = MelonCommander.Units[u]
      if unitTemplate == nil then continue end

      allAvailableUnits[u] = unitTemplate
    end
  end

  for k, v in pairs(allAvailableUnits) do
    if not v.Buildable then continue end

    local isBanned = false
    if MelonCommander.GameRules.BannedUnits[k] then
      isBanned = true
    end

    local statusText = "Allowed"
    if isBanned then
      statusText = "Banned"
    end

    local line = self.gameRulesBannedUnitsPicker:AddLine(v.DisplayName, statusText)
    line.unitIdentifier = k

    line:SetMinimumSize(nil, 34)

    for k, c in ipairs(line.Columns) do
      if c:GetText() == "Banned" then
        c:SetColor(badColor)
      else 
        c:SetColor(color_white)
      end

      c:SetFont(MelonCommander.FontWeak)
    end
  end

  self.gameRulesBannedUnitsPicker:SortByColumn(1)

  self.replicateGameRules = true
end

function PANEL:UpdateAI()
  self.replicateGameRules = false

  local currentProvider = MelonCommander.GameRules.CurrentAIProvider

  self.aiCurrentProviderPicker:Clear()

  for providerIdentifier in pairs(MelonCommander.AI.Providers) do
    self.aiCurrentProviderPicker:AddChoice(providerIdentifier, providerIdentifier)
  end

  self.aiCurrentProviderPicker:SetValue(currentProvider)

  self.replicateGameRules = true
end

function PANEL:OnPreferenceChanged()
  if not self.replicatePreferences then return end

  local preferenceUpdateTimer = MelonCommander.Utility.String.Decorate("preference_update_timer")
  if timer.Exists(preferenceUpdateTimer) then
    timer.Stop(preferenceUpdateTimer)
    timer.Start(preferenceUpdateTimer)
    return 
  end

  timer.Create(preferenceUpdateTimer, 0.25, 1, function()
    MelonCommander.Utility.Config.Save(MelonCommander.LocalPlayerPreferences, "player_preferences")
    MelonCommander.ReplicateLocalPlayerPreferences()
  end)
end

function PANEL:OnGameRuleChanged()
  if not self.replicateGameRules then return end

  local gameRuleUpdateTimer = MelonCommander.Utility.String.Decorate("game_rule_update_timer")
  if timer.Exists(gameRuleUpdateTimer) then
    timer.Stop(gameRuleUpdateTimer)
    timer.Start(gameRuleUpdateTimer)
    return 
  end

  timer.Create(gameRuleUpdateTimer, 0.25, 1, function()
    MelonCommander.ReplicateGameRulesPreferences()
  end)
end

function PANEL:OnStartMatchPressed()
  MelonCommander.RequestMatchStart()
end

function PANEL:OnAddBotPressed()
  MelonCommander.RequestBotAdd()
end

function PANEL:OnRemoveBotPressed(botPlyIdentifier)
  MelonCommander.RequestBotRemove(botPlyIdentifier)
end

vgui.Register(MelonCommander.GUI.Identifiers.MatchSetupPanel, PANEL, "DFrame")

