-- oink.industries
-- lua source: lua/melon_commander/client/hud.lua
MelonCommander.GlobalTimers = MelonCommander.GlobalTimers or {}
MelonCommander.GameNotifications = MelonCommander.GameNotifications or {}

local userMaterial, userMaterialID = Material("materials/icon16/user.png")
local waterMaterial, waterMaterialID = Material("materials/icon16/water.png")
local timeMaterial, timeMaterialID = Material("materials/icon16/time.png")

MelonCommander.GlobalTimerFlashState = {
  White = 0,
  Colorful = 1,

  Invert = function(state)
    if state == MelonCommander.GlobalTimerFlashState.White then
      return MelonCommander.GlobalTimerFlashState.Colorful
    else
      return MelonCommander.GlobalTimerFlashState.White
    end
  end
}

function MelonCommander.CreateGameNotification(tbl, hideTime)
  local curTime = CurTime()
  local gameNotification = {
    Table = tbl,
    
    HideTime = curTime + hideTime,
    StartTime = curTime
  }

  table.insert(MelonCommander.GameNotifications, gameNotification)
end

function MelonCommander.RemoveGameNotification(index)
  table.remove(MelonCommander.GameNotifications, index)
end

function MelonCommander.CreateGlobalTimer(index, name, plyIdentifier, endTime)
  local globalTimer = {
    Name = name,
    PlayerIdentifier = plyIdentifier,

    EndTime = endTime,

    FlashState = MelonCommander.GlobalTimerFlashState.Colorful,
    LastFlashTime = 0
  }

  MelonCommander.GlobalTimers[index] = globalTimer
  return globalTimer
end

function MelonCommander.RemoveGlobalTimer(index)
  MelonCommander.GlobalTimers[index] = nil
end

function MelonCommander.GetGlobalTimer(index)
  return MelonCommander.GlobalTimers[index]
end

function MelonCommander.GetHUDColor()
  local ply = MelonCommander.GetLocalPlayer()
  if ply == nil then return color_white end

  return ply.Color:Copy()
end

local function drawMaterial(material, x, y, w, h)
  surface.SetMaterial(material)
  surface.SetDrawColor(255, 255, 255, 255)
  surface.DrawTexturedRect(x, y, w, h)
end

function MelonCommander.DrawInformationPanel()
  local horizontalMargin = 40
  local verticalMargin = 40

  local x = (horizontalMargin / 2.0)
  local y = (verticalMargin / 2.0)
  local w = ScrW() - horizontalMargin
  local h = verticalMargin
  local innerPadding = 1
  local infoPadding = innerPadding

  local userIconSize = 16
  local waterIconSize = 19
  local timeIconSize = 16

  local hudColor = MelonCommander.GetHUDColor()
  hudColor.a = 150

  local informationPanelColor = Color(40, 40, 40, 150)
  local strongTextColor = Color(230, 230, 230, 255)
  local weakTextColor = Color(115, 115, 115, 255)

  local regularFontHeight = draw.GetFontHeight(MelonCommander.FontMedium)

  local textXOffset = innerPadding + 19
  local textYOffset = innerPadding + (regularFontHeight / 2) - 1

  local textSpacing = 8

  local ply = MelonCommander.GetLocalPlayer()
  local enginePlayer = LocalPlayer()

  local playerName = enginePlayer:Name()
  local playerWater = ply.Water
  local playerWaterIncome = ply.WaterPerSecond
  local playerFaction = MelonCommander.Factions[ply.Faction]
  local playerFactionName = ply.Faction
  if playerFaction ~= nil then
    playerFactionName = playerFaction.DisplayName
  end

  local borderSize = 2
  local halfBorderSize = borderSize / 2.0

  MelonCommander.Utility.Render.DrawRoundBoxBorder(x, y, w, h, borderSize, horizontalMargin/2, hudColor) 
  draw.RoundedBox(
    100, 
    x + infoPadding - halfBorderSize, 
    y + infoPadding - halfBorderSize, 
    w - (infoPadding * 2) + borderSize, 
    h - (infoPadding * 2) + borderSize, 
    informationPanelColor
  )

  drawMaterial(userMaterial, x + textXOffset, y + textYOffset + 2, userIconSize, userIconSize)
  textXOffset = textXOffset + userIconSize + textSpacing

  local playerNameWidth = draw.Text({
    text = playerName,
    font = MelonCommander.FontMedium,
    pos = { x + textXOffset, y + textYOffset }
  })

  if not MelonCommander.Match.IsActive then
    draw.Text({
      text = "Press reload key (R by default) to setup the match.",
      font = MelonCommander.FontMedium,
      pos = { x + w / 2, y + h / 2 },
      xalign = TEXT_ALIGN_CENTER,
      yalign = TEXT_ALIGN_CENTER
    })
    
    return
  end

  if not MelonCommander.IsPlayerActive(ply) then
    draw.Text({
      text = "Observing",
      font = MelonCommander.FontMedium,
      pos = { x + w / 2, y + h / 2 },
      xalign = TEXT_ALIGN_CENTER,
      yalign = TEXT_ALIGN_CENTER
    })
  else
    textXOffset = textXOffset + playerNameWidth + textSpacing

    draw.Text({
      text = "("..playerFactionName..")",
      font = MelonCommander.FontMedium,
      pos = { x + textXOffset, y + textYOffset },
      color = hudColor,
    })

    surface.SetFont(MelonCommander.FontBigBold)
    local waterTextSize = surface.GetTextSize(playerWater)

    textXOffset = 0
    x = x + (w / 2) - (waterTextSize)

    drawMaterial(waterMaterial, x + textXOffset,  y + textYOffset, waterIconSize, waterIconSize)
    textXOffset = textXOffset + waterIconSize + (textSpacing * 0.5)

    local waterWidth = draw.Text({
      text = playerWater,
      font = MelonCommander.FontBigBold,
      pos = { x + textXOffset, y + textYOffset / 1.5 },
    })

    textXOffset = textXOffset + waterWidth + textSpacing

    local incomeSign = ""
    local incomeColor = Color(42, 255, 0)
    if playerWaterIncome < 0 then
      incomeSign = ""
      incomeColor = Color(200, 0, 0)
    elseif playerWaterIncome > 0 then
      incomeSign = "+"
    end

    draw.Text({
      text = incomeSign..playerWaterIncome.."/s",
      font = MelonCommander.FontMedium,
      pos = { x + textXOffset, y + textYOffset },
      color = incomeColor
    })
  end

  local matchTime = string.FormattedTime(MelonCommander.GetMatchPassedSeconds())
  local matchTimeText = string.format("%02i:%02i:%02i", matchTime.h, matchTime.m, matchTime.s)

  x = ScrW() - horizontalMargin

  surface.SetFont(MelonCommander.FontMedium)
  local matchTimeTextWidth = surface.GetTextSize(matchTimeText)

  drawMaterial(timeMaterial, x - matchTimeTextWidth - timeIconSize - 4,  y + textYOffset + 4, timeIconSize, timeIconSize)
  draw.Text({
    text = matchTimeText,
    font = MelonCommander.FontMedium,
    pos = { x, y + textYOffset + 1 },
    xalign = TEXT_ALIGN_RIGHT
  })
end

function MelonCommander.DrawHUD()
  MelonCommander.DrawInformationPanel()
  MelonCommander.DrawGameNotifications()
  MelonCommander.DrawGlobalTimers()

  hook.Run("MelonCommanderDrawHUD")
end

function MelonCommander.DrawCrosshair(x, y, size, outlineSize)
  surface.SetDrawColor(0, 0, 0, 255)
  surface.DrawRect(x - (size / 4.0) - outlineSize, y - size - outlineSize, size / 2.0 + (outlineSize * 2.0), size * 2.0 + (outlineSize * 2.0))
  surface.DrawRect(x - size - outlineSize, y - (size / 4.0) - outlineSize, size * 2.0 + (outlineSize * 2.0), size / 2.0 + (outlineSize * 2.0))

  surface.SetDrawColor(MelonCommander.GetHUDColor())
  surface.DrawRect(x - (size / 4.0), y - size, size / 2.0, size * 2.0)
  surface.DrawRect(x - size, y - (size / 4.0), size * 2.0, size / 2.0)

  hook.Run("MelonCommanderDrawCrosshair", x, y, size)
end

function MelonCommander.DrawSingleGameNotification(n, x, y)
  local outlineColor = Color(30, 30, 30)
  
  local textX = x
  local textY = y

  local currentColor = color_white

  local fullText = ""
  for k, v in ipairs(n.Table) do
    if IsColor(v) then continue end

    local textPart = tostring(v)
    fullText = fullText..textPart
  end

  local fullTextWidth, fullTextHeight = surface.GetTextSize(fullText)

  for k, v in ipairs(n.Table) do
    if IsColor(v) then
      currentColor = v
      continue
    end

    local textPart = tostring(v)
    local textPartWidth, textPartHeight = surface.GetTextSize(textPart)

    local timeRemainingRatio = (CurTime() - n.StartTime) / (n.HideTime - n.StartTime)
    timeRemainingRatio = math.Clamp(timeRemainingRatio, 0, 1)
    timeRemainingRatio = (1 - timeRemainingRatio)
    
    local alpha = 255 * timeRemainingRatio

    local color = currentColor:Copy()
    color.a = alpha

    local currentOutlineColor = outlineColor:Copy()
    currentOutlineColor.a = alpha

    draw.SimpleTextOutlined(
      textPart,
      MelonCommander.FontBigIndependent,
      textX - (fullTextWidth / 2),
      textY,
      color,
      TEXT_ALIGN_LEFT,
      nil,
      1.0,
      currentOutlineColor
    )

    textX = textX + textPartWidth
  end
end

function MelonCommander.DrawGameNotifications()
  local numNotifications = #MelonCommander.GameNotifications
  if numNotifications == 0 then return end

  local x = ScrW() / 2.0
  local y = 80
  local textBottomMargin = 4

  surface.SetFont(MelonCommander.FontBigIndependent)

  local forRemoval = {}

  for k = numNotifications, 1, -1 do
    v = MelonCommander.GameNotifications[k]
    if CurTime() > v.HideTime then
      table.insert(forRemoval, k)
      continue 
    end

    MelonCommander.DrawSingleGameNotification(v, x, y)

    y = y + draw.GetFontHeight(MelonCommander.FontBigIndependent) + textBottomMargin
  end

  for k, v in ipairs(forRemoval) do
    MelonCommander.RemoveGameNotification(v)
  end
end

function MelonCommander.DrawGlobalTimers()
  local textRightMargin = 20
  local x = ScrW() - textRightMargin
  local textBottomMargin = 4
  local y = 75

  local outlineColor = Color(30, 30, 30)
  local defaultColor = Color(200, 200, 200)

  local curTime = CurTime()

  local flashInterval = 0.7

  surface.SetFont(MelonCommander.FontBigIndependent)

  for k, v in pairs(MelonCommander.GlobalTimers) do
    local remainingTime = math.max(v.EndTime - curTime, 0)
    local remainingTimeFormat = string.FormattedTime(remainingTime)
    local remainingTimeText = string.format("%02i:%02i", (remainingTimeFormat.h * 60) + remainingTimeFormat.m, remainingTimeFormat.s)

    local fullText = v.Name.." "..remainingTimeText
    local fullTextWidth, fullTextHeight = surface.GetTextSize(fullText)

    local textX = x - textRightMargin
    local textY = y

    local isArmed = (remainingTime == 0)
    
    local color = defaultColor
    if isArmed and (curTime - v.LastFlashTime) > flashInterval then
      v.FlashState = MelonCommander.GlobalTimerFlashState.Invert(v.FlashState)
      v.LastFlashTime = curTime
    end

    if isArmed and v.FlashState == MelonCommander.GlobalTimerFlashState.White then
      color = color_white
    else
      local ply = MelonCommander.Players[v.PlayerIdentifier]
      if ply ~= nil then
        color = ply.Color
      end
    end

    draw.SimpleTextOutlined(
      fullText,
      MelonCommander.FontBigIndependent,
      textX,
      textY,
      color,
      TEXT_ALIGN_RIGHT,
      nil,
      1.0,
      outlineColor
    )

    y = y + fullTextHeight + textBottomMargin
  end
end

function MelonCommander.DrawHoveredUnit()
  local eyeTrace = LocalPlayer():GetEyeTrace()
  local hitEntity = eyeTrace.Entity
  
  if not MelonCommander.IsEntityUnit(hitEntity) then return end
  if hitEntity:GetNoDraw() then return end

  local color = Color(200, 200, 200)

  local unitTemplate = hitEntity:GetUnitTemplate()
  if unitTemplate == nil then return end
  
  local unitOwnerIdentifier = hitEntity:GetUnitOwner()
  local unitOwner = MelonCommander.Players[unitOwnerIdentifier]
  if unitOwner ~= nil then
    color = unitOwner.Color
  end

  local unitName = unitTemplate.DisplayName
  MelonCommander.DrawTextUnderCrosshair(unitName, color)
end

function MelonCommander.DrawTextUnderCrosshair(text, color)
  surface.SetFont(MelonCommander.FontRegular)

  local textWidth, textHeight = surface.GetTextSize(text)

  local x = ScrW() / 2.0
  local y = (ScrH() / 2.0) + 32

  local padding = 6.0

  surface.SetDrawColor(50, 50, 50, 200)
  surface.DrawRect(
    x - padding - (textWidth / 2.0), 
    y - padding - (textHeight / 2.0), 
    textWidth + (padding * 2), 
    textHeight + (padding * 2)
  )

  surface.SetTextPos(x - (textWidth / 2.0), y - (textHeight / 2.0))
  surface.SetTextColor(color)

  surface.DrawText(text)
end

