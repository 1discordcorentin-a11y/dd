-- oink.industries
-- lua source: lua/melon_commander/client/vgui/gameplay_panel.lua
local PANEL = {}

local disabledColor = Color(180, 180, 180)
local hintColor = Color(143, 143, 143)
local borderColor = Color(55, 55, 55)
local bodyColor = Color(30, 30, 30, 230)
local headerColor = Color(35, 35, 35)
local listHeaderColor = Color(41, 41, 41)

local function paintTab(tab, w, h)
  if tab:IsActive() then
    surface.SetDrawColor(color_white)
    surface.DrawLine(0, h-1, w, h-1)
  end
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

local function paintDangerousButton(button, w, h)
  if button:GetDisabled() then
    draw.RoundedBox(8, 0, 0, w, h, disabledColor)
    return
  end

  if button:IsHovered() then
    button:SetColor(Color(70, 70, 70))
  else
    button:SetColor(color_white)
  end

  draw.RoundedBox(8, 0, 0, w, h, Color(200, 50, 0, 255))
end

function PANEL:Init()
  self.openedAt = CurTime()

  self:SetSize(579, 519)
  self:SetTitle("")

  self.categoryPanels = {}

  self:InitializeControlBar()

  self:InitializeTabs()

  hook.Call(MelonCommander.Hook.BuildCommandPanel, nil, self)
  
  self:InitializeToolsTab()

  if LocalPlayer():IsAdmin() then
    self:InitializeAdminTab()
  end
end

function PANEL:Paint(w, h)
  draw.RoundedBox(8, 0, 0, w, h, bodyColor)
  
  draw.RoundedBoxEx(8, 0, 0, w, 37, borderColor, true, true, false, false)
  draw.RoundedBoxEx(8, 0, 0, w, 36, headerColor, true, true, false, false)
end

function PANEL:Think()
  if CurTime() - self.openedAt < 0.7 then return end

  local reloadKeyBind = input.LookupBinding("+reload")
  if reloadKeyBind == nil then return end

  local reloadKey = input.GetKeyCode(reloadKeyBind)
  if input.IsKeyDown(reloadKey) then self:Close() end
end

function PANEL:InitializeControlBar()
  self.titleLabel = vgui.Create("DLabel", self)
  self.titleLabel:SetText("Melon Commander")
  self.titleLabel:SetFont(MelonCommander.FontRegular)
  self.titleLabel:SetTextColor(Color(255, 255, 255))
  self.titleLabel:SetPos(15, 10)
  self.titleLabel:SetSize(200, 18)

  self.subtitleLabel = vgui.Create("DLabel", self)
  self.subtitleLabel:SetText("Command panel")
  self.subtitleLabel:SetFont(MelonCommander.FontRegular)
  self.subtitleLabel:SetTextColor(Color(143, 143, 143))
  self.subtitleLabel:SetPos(145, 10)
  self.subtitleLabel:SetSize(170, 18)

  self.closeButton = vgui.Create("DImageButton", self)
  self.closeButton:SetImage("icon16/cross.png")
  self.closeButton:SetPos(self:GetWide() - 32, 10)
  self.closeButton:SetDisabled(false)
  self.closeButton:SizeToContents()

  self.closeButton.DoClick = function()
    self:Close()
  end
end

function PANEL:InitializeTabs()
  self.tabs = vgui.Create("DPropertySheet", self)
  self.tabs:SetPadding(0)
  self.tabs:DockMargin(10, 20, 10, 0)
  self.tabs:Dock(FILL)

  self.tabs.Paint = function(tabs, w, h) 
    surface.SetDrawColor(borderColor)
    surface.DrawLine(0, 27, w, 27)
  end

  self:InitializeUnitTabs()
end

function PANEL:InitializeToolsTab()
  self.toolsTab = vgui.Create("DPanel")
  self.toolsTab.Paint = function() end

  -- Sell

  self.toolsTab.sellButton = vgui.Create("DButton", self.toolsTab)
  self.toolsTab.sellButton:SetMinimumSize(nil, 32)
  self.toolsTab.sellButton:SetText("Sell")
  self.toolsTab.sellButton:SetFont(MelonCommander.FontRegular)
  self.toolsTab.sellButton:SetDisabled(false)
  self.toolsTab.sellButton:DockMargin(6, 15, 6, 6)
  self.toolsTab.sellButton:Dock(TOP)

  self.toolsTab.sellButton.DoClick = function()
    if not MelonCommander.IsPlaying() then return end

    MelonCommander.ClearIntent()
    MelonCommander.BeginSelling()
    MelonCommander.ReplicateLocalPlayerIntent()

    self:Close()
  end

  self.toolsTab.sellButton.Paint = paintButton

  -- Repair

  self.toolsTab.repairButton = vgui.Create("DButton", self.toolsTab)
  self.toolsTab.repairButton:SetMinimumSize(nil, 32)
  self.toolsTab.repairButton:SetText("Repair")
  self.toolsTab.repairButton:SetFont(MelonCommander.FontRegular)
  self.toolsTab.repairButton:SetDisabled(false)
  self.toolsTab.repairButton:DockMargin(6, 6, 6, 6)
  self.toolsTab.repairButton:Dock(TOP)

  self.toolsTab.repairButton.DoClick = function()
    if not MelonCommander.IsPlaying() then return end

    MelonCommander.ClearIntent()
    MelonCommander.BeginRepairing()
    MelonCommander.ReplicateLocalPlayerIntent()

    self:Close()
  end

  self.toolsTab.repairButton.Paint = paintButton

  local toolsSheet = self.tabs:AddSheet("Tools", self.toolsTab, "icon16/wrench_orange.png")
  toolsSheet.Tab.Paint = paintTab
  toolsSheet.Tab:SetFont(MelonCommander.FontRegular)
end

function PANEL:InitializeAdminTab()
  self.adminTab = vgui.Create("DPanel")
  self.adminTab.Paint = function() end

  -- Pause

  --[[
  self.adminTab.pauseButton = vgui.Create("DButton", self.adminTab)
  self.adminTab.pauseButton:SetMinimumSize(nil, 32)

  if MelonCommander.Match.IsPaused then
    self.adminTab.pauseButton:SetText("Unpause")
  else
    self.adminTab.pauseButton:SetText("Pause")
  end

  self.adminTab.pauseButton:SetFont(MelonCommander.FontRegular)
  self.adminTab.pauseButton:SetDisabled(false)
  self.adminTab.pauseButton:DockMargin(6, 15, 6, 6)
  self.adminTab.pauseButton:Dock(TOP)

  self.adminTab.pauseButton.DoClick = function()
    if not MelonCommander.Match.IsPaused then
      RunConsoleCommand("melon_commander_pause_match")
    else
      RunConsoleCommand("melon_commander_unpause_match")
    end

    self:Close()
  end

  self.adminTab.pauseButton.Paint = paintButton
  ]]--

  -- Stop

  self.adminTab.stopButton = vgui.Create("DButton", self.adminTab)
  self.adminTab.stopButton:SetMinimumSize(nil, 32)
  self.adminTab.stopButton:SetText("End Game")
  self.adminTab.stopButton:SetFont(MelonCommander.FontRegular)
  self.adminTab.stopButton:SetDisabled(false)
  self.adminTab.stopButton:DockMargin(6, 15, 6, 6)
  self.adminTab.stopButton:Dock(TOP)

  self.adminTab.stopButton.DoClick = function()
    RunConsoleCommand("melon_commander_stop_match")
    self:Close()
  end

  self.adminTab.stopButton.Paint = paintDangerousButton

  local adminSheet = self.tabs:AddSheet("Admin", self.adminTab, "icon16/shield.png")
  adminSheet.Tab.Paint = paintTab
  adminSheet.Tab:SetFont(MelonCommander.FontRegular)
end

function PANEL:InitializeUnitTabs()
  local localPlayer = MelonCommander.GetLocalPlayer()
  if localPlayer == nil then return end

  local localPlayerFaction = MelonCommander.Factions[localPlayer.Faction]
  if localPlayerFaction == nil then return end

  for k, v in ipairs(localPlayerFaction.AvailableUnits) do
    local unit = MelonCommander.Units[v]
    if unit == nil then continue end

    if not unit.Buildable then continue end

    if MelonCommander.GameRules.BannedUnits[v] ~= nil then continue end

    self:AddUnitToCategoryPanel(v, unit)
  end
end

function PANEL:AddUnitToCategoryPanel(identifier, unit)
  local unitCategory = unit.Category
  if unitCategory == "" or unitCategory == nil then
    unitCategory = MelonCommander.UnitCategory.Other 
  end

  local categoryPanel = self.categoryPanels[unitCategory]
  if categoryPanel == nil then
    categoryPanel = self:CreateCategoryPanel(unitCategory)
    self.categoryPanels[unitCategory] = categoryPanel

    local categoryIcon = MelonCommander.UnitCategoryIcon[unitCategory]

    local categorySheet = self.tabs:AddSheet(unitCategory, categoryPanel, categoryIcon)
    categorySheet.Tab.Paint = paintTab
    categorySheet.Tab:SetFont(MelonCommander.FontRegular)
  end

  categoryPanel.currentUnitIdentifier = nil

  local unitEntry = categoryPanel.unitList:AddLine(unit.DisplayName)
  unitEntry.unitIdentifier = identifier

  unitEntry.OnCursorMoved = function(line, x, y)
    local identifier = line.unitIdentifier
    if categoryPanel.currentUnitIdentifier == identifier then return end

    categoryPanel.currentUnitIdentifier = identifier
    categoryPanel:UpdateUnit()
  end

  for k, c in pairs(unitEntry.Columns) do
    c:SetColor(color_white)
    c:SetFont(MelonCommander.FontRegular)
  end
end

function PANEL:CreateCategoryPanel(category)
  local categoryPanel = vgui.Create("DPanel")
  categoryPanel.Paint = function() end

  categoryPanel.unitList = vgui.Create("DListView", categoryPanel)
  categoryPanel.unitList:SetMinimumSize(170, nil)
  categoryPanel.unitList:AddColumn("")
  categoryPanel.unitList:SetHideHeaders(true)
  categoryPanel.unitList:SetMultiSelect(false)
  categoryPanel.unitList:DockMargin(0, 15, 0, 10)
  categoryPanel.unitList:Dock(LEFT)

  categoryPanel.unitList.OnRowSelected = function(view, index, panel)
    local unitIdentifier = panel.unitIdentifier
    if unitIdentifier == nil then return end

    if not MelonCommander.IsPlaying() then return end
    if not MelonCommander.IsPlayerActive(MelonCommander.GetLocalPlayer()) then return end

    self:Close()

    MelonCommander.ClearIntent()
    MelonCommander.BeginPlacingUnit(unitIdentifier)
    MelonCommander.ReplicateLocalPlayerIntent()
  end

  categoryPanel.unitList.Paint = function(panel, w, h)
    draw.RoundedBox(8, 0, 0, w, h, borderColor)
    draw.RoundedBox(8, 1, 1, w-2, h-2, bodyColor)
  end

  categoryPanel.UpdateUnit = function(panel)
    local unitIdentifier = panel.currentUnitIdentifier
    if unitIdentifier == nil then return end

    local unit = MelonCommander.Units[unitIdentifier]
    if unit == nil then return end

    local buildCostText = "Cost: "..tostring(unit.BuildCost).." water"
    local buildTimeText = "Build time: "..tostring(unit.BuildTime).." seconds"

    categoryPanel.unitNameLabel:SetText(unit.DisplayName)
    categoryPanel.unitNameLabel:SizeToContents()

    categoryPanel.unitDescriptionLabel:SetText(unit.Description)
    categoryPanel.unitDescriptionLabel:SizeToContents()

    categoryPanel.unitBuildCostLabel:SetText(buildCostText)
    categoryPanel.unitBuildTimeLabel:SetText(buildTimeText)
  end

  categoryPanel.unitNameLabel = vgui.Create("DLabel", categoryPanel)
  categoryPanel.unitNameLabel:SetText("")
  categoryPanel.unitNameLabel:SetFont(MelonCommander.FontBig)
  categoryPanel.unitNameLabel:SetColor(color_white)
  categoryPanel.unitNameLabel:SetWrap(true)
  categoryPanel.unitNameLabel:DockMargin(12, 15, 0, 0)
  categoryPanel.unitNameLabel:Dock(TOP)

  categoryPanel.unitDescriptionLabel = vgui.Create("DLabel", categoryPanel)
  categoryPanel.unitDescriptionLabel:SetText("")
  categoryPanel.unitDescriptionLabel:SetFont(MelonCommander.FontRegular)
  categoryPanel.unitDescriptionLabel:SetWrap(true)
  categoryPanel.unitDescriptionLabel:SetColor(colorHint)
  categoryPanel.unitDescriptionLabel:DockMargin(12, 4, 0, 0)
  categoryPanel.unitDescriptionLabel:Dock(TOP)

  categoryPanel.unitBuildCostLabel = vgui.Create("DLabel", categoryPanel)
  categoryPanel.unitBuildCostLabel:SetText("")
  categoryPanel.unitBuildCostLabel:SetFont(MelonCommander.FontWeak)
  categoryPanel.unitBuildCostLabel:DockMargin(12, 4, 0, 0)
  categoryPanel.unitBuildCostLabel:Dock(TOP)

  categoryPanel.unitBuildTimeLabel = vgui.Create("DLabel", categoryPanel)
  categoryPanel.unitBuildTimeLabel:SetText("")
  categoryPanel.unitBuildTimeLabel:SetFont(MelonCommander.FontWeak)
  categoryPanel.unitBuildTimeLabel:DockMargin(12, 4, 0, 0)
  categoryPanel.unitBuildTimeLabel:Dock(TOP)
  
  if category == MelonCommander.UnitCategory.Units then
    categoryPanel.shouldPlaceTurretCheckBox = vgui.Create("DCheckBoxLabel", categoryPanel)
    categoryPanel.shouldPlaceTurretCheckBox:SetFont(MelonCommander.FontRegular)
    categoryPanel.shouldPlaceTurretCheckBox:SetText("Place as turret")
    categoryPanel.shouldPlaceTurretCheckBox:SetConVar("melon_commander_turret_mode")
    categoryPanel.shouldPlaceTurretCheckBox:SetValue(false)		
    categoryPanel.shouldPlaceTurretCheckBox:DockMargin(10, 15, 0, 10)
    categoryPanel.shouldPlaceTurretCheckBox:Dock(BOTTOM)
  end

  return categoryPanel
end

vgui.Register(MelonCommander.GUI.Identifiers.GameplayPanel, PANEL, "DFrame")
