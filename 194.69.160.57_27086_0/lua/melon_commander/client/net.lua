-- oink.industries
-- lua source: lua/melon_commander/client/net.lua
net.Receive(MelonCommander.Net.UpdateIntentNetMessage, function()
  local shouldClear = net.ReadBool()
  if shouldClear then
    MelonCommander.ClearIntent()
    MelonCommander.ReplicateLocalPlayerIntent()
    
    return
  end

  local intent = net.ReadTable()
  
  MelonCommander.LocalPlayerIntent = intent
  MelonCommander.ReplicateLocalPlayerIntent()
end)

net.Receive(MelonCommander.Net.GameRulesNetMessage, function()
  local newGameRules = net.ReadTable()
  MelonCommander.GameRules = newGameRules

  MelonCommander.ActualizeGameRulesPreferences()

  if IsValid(MelonCommander.GUI.MatchSetupPanel) then
    MelonCommander.GUI.MatchSetupPanel:UpdateGameRules()
    MelonCommander.GUI.MatchSetupPanel:UpdateAI()
  end
end)

net.Receive(MelonCommander.Net.OpenGUINetMessage, function()
  if vgui.CursorVisible() then return end
  if IsValid(MelonCommander.GUI.MatchSetupPanel) then return end
  
  if MelonCommander.Match.IsActive then
    local gameplayPanel = vgui.Create(MelonCommander.GUI.Identifiers.GameplayPanel)
    MelonCommander.PopupFrame(gameplayPanel)

    MelonCommander.GUI.GameplayPanel = gameplayPanel
  else
    local matchSetupPanel = vgui.Create(MelonCommander.GUI.Identifiers.MatchSetupPanel)
    MelonCommander.PopupFrame(matchSetupPanel)

    MelonCommander.GUI.MatchSetupPanel = matchSetupPanel
  end
end)

net.Receive(MelonCommander.Net.SystemNotificationNetMessage, function()
  local messageTable = net.ReadTable()
  local snd = net.ReadString()

  if snd ~= "" then
    surface.PlaySound(snd)
  end

  if #messageTable > 0 then
    chat.AddText(unpack(messageTable))
  end
end)

net.Receive(MelonCommander.Net.MatchNetMessage, function()
  local newMatch = net.ReadTable()
  MelonCommander.Match = newMatch

  if MelonCommander.Match.IsActive then
    if IsValid(MelonCommander.GUI.MatchSetupPanel) then
      MelonCommander.GUI.MatchSetupPanel:Close()
    end

    if IsValid(MelonCommander.GUI.ChangePreferencesPanel) then
      MelonCommander.GUI.ChangePreferencesPanel:Close()
    end
  end
end)

net.Receive(MelonCommander.Net.PlayersNetMessage, function()
  local newPlayers = net.ReadTable()
  MelonCommander.Players = newPlayers

  MelonCommander.ActualizeLocalPlayerPreferences()

  if IsValid(MelonCommander.GUI.MatchSetupPanel) then
    MelonCommander.GUI.MatchSetupPanel:UpdatePlayers()
    MelonCommander.GUI.MatchSetupPanel:UpdatePreferences()
  end
end)

net.Receive(MelonCommander.Net.GameNotificationMessage, function()
  local snd = net.ReadString()
  local tbl = net.ReadTable()
  local hideTime = net.ReadUInt(32)

  if snd ~= nil and snd ~= "" then
    surface.PlaySound(snd)
  end

  MelonCommander.CreateGameNotification(tbl, hideTime)
end)

net.Receive(MelonCommander.Net.ReplicateRallyPointsMessage, function()
  local unitEntity = net.ReadEntity()
  if not MelonCommander.IsEntityUnit(unitEntity) then return end

  local rallyPoints = net.ReadTable(true)

  local unitState = unitEntity:GetUnitState()
  unitState.RallyPoints = rallyPoints
end)

