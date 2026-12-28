-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/client/panel.lua
local PANEL_BOTTOM = 190
local MIN_SCALE = 0.35
local MAX_SCALE = 2.4
local SCALE_PER_UNIT = 0.0011

local COLOR_TRACK = Color(11, 34, 82, 255 * 0.12)

local function getLevelText(eCamp)
	local iMin, iMax = eCamp:GetMinLevel(), eCamp:GetMaxLevel()
	if iMin == iMax then return "Niv. conseillé " .. iMax end

	return "Niv. conseillé " .. iMin .. " - " .. iMax
end

local function getStatusText(eCamp)
	local iAlive = eCamp:GetAliveCount()
	if iAlive > 0 then return tostring(iAlive), " / " .. eCamp:GetTotalCount() .. " Pokémon" end

	local iRemaining = math.max(0, math.ceil(eCamp:GetNextRespawn() - CurTime()))

	return string.FormattedTime(iRemaining, "%02i:%02i"), " avant le retour"
end

local function drawPill(sText, sFont, iX, iCenterY, cBackground)
	local iW = Argon:GetTextWidth(sText, sFont) + RY(20)
	local iH = draw.GetFontHeight(sFont) + RY(6)

	Argon.RNDX.Draw(iH * 0.5, iX, iCenterY - iH * 0.5, iW, iH, cBackground)
	draw.SimpleText(sText, sFont, iX + iW * 0.5, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawIcon(eCamp, iX, iY, iSize, cDanger)
	local RNDX = Argon.RNDX
	local iCenterX, iCenterY = iX + iSize * 0.5, iY + iSize * 0.5
	local iPad = RY(10)

	RNDX.DrawCircle(iCenterX, iCenterY, iSize, Aeris.HUD.Colors.Surface)
	Aeris.PokemonIcon:Draw(RNDX, eCamp:GetIconID(), iX + iPad, iY + iPad, iSize - iPad * 2, iSize - iPad * 2)
	RNDX.DrawCircleOutlined(iCenterX, iCenterY, iSize, cDanger, RY(4))
end

local function drawAliveBar(eCamp, iX, iY, iW)
	local iTotal = math.max(eCamp:GetTotalCount(), 1)
	local iAlive = eCamp:GetAliveCount()
	local iGap = RY(6)
	local iH = RY(10)
	local iSegmentW = (iW - iGap * (iTotal - 1)) / iTotal
	local cAlive = Aeris.HUD.GetHealthColor(1)

	for i = 1, iTotal do
		local iSegmentX = iX + (i - 1) * (iSegmentW + iGap)
		Argon.RNDX.Draw(iH * 0.5, iSegmentX, iY, iSegmentW, iH, i <= iAlive and cAlive or COLOR_TRACK)
	end
end

local function drawCard(eCamp, cDanger, sDanger)
	local tColors = Aeris.HUD.Colors
	local sNameFont, sPillFont = Aeris.HUD.Font(22, "Bold"), Aeris.HUD.Font(13, "Bold")
	local sStatusFont, sSmallFont = Aeris.HUD.Font(18, "Bold"), Aeris.HUD.Font(14, "Medium")
	local sName, sLevel = eCamp:GetCampName(), getLevelText(eCamp)
	if sName == "" then
		sName = eCamp:GetSpecies()
	end

	local sStatus, sDetail = getStatusText(eCamp)

	local iPadX, iPadY, iGap = RY(20), RY(12), RY(8)
	local iIconSize, iH = RY(80), RY(104)
	local iNameW = Argon:GetTextWidth(sName, sNameFont)
	local iPillPad = RY(20)
	local iRowW = iNameW + iGap + Argon:GetTextWidth(sLevel, sPillFont) + iPillPad
	local iColumnW = math.max(RY(300), iRowW)
	local iW = iPadX * 2 + iIconSize + RY(16) + iColumnW
	local iX, iY = -iW * 0.5, -iH
	local iColumnX = iX + iPadX + iIconSize + RY(16)
	local iNameY = iY + iPadY + RY(14)
	local iStatusY = iY + iH - iPadY - RY(4)

	Argon.RNDX.Draw(RY(22), iX, iY, iW, iH, tColors.Panel)
	drawIcon(eCamp, iX + iPadX, iY + iPadY, iIconSize, cDanger)

	draw.SimpleText(sName, sNameFont, iColumnX, iNameY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	drawPill(sLevel, sPillFont, iColumnX + iNameW + iGap, iNameY, tColors.Brand)
	drawAliveBar(eCamp, iColumnX, iY + iPadY + RY(36), iColumnW)

	local iStatusW = Argon:GetTextWidth(sStatus, sStatusFont)
	draw.SimpleText(sStatus, sStatusFont, iColumnX, iStatusY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(
		sDetail, sSmallFont, iColumnX + iStatusW, iStatusY, tColors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM
	)

	local iDangerW = Argon:GetTextWidth(sDanger, sPillFont) + iPillPad
	local iDangerY = iStatusY - draw.GetFontHeight(sStatusFont) * 0.5
	drawPill(sDanger, sPillFont, iColumnX + iColumnW - iDangerW, iDangerY, cDanger)
end

function Aeris.Camps:DrawPanel(eCamp, cDanger, sDanger, fDistance, fAlpha)
	local fScale = math.Clamp(fDistance * SCALE_PER_UNIT, MIN_SCALE, MAX_SCALE)
	local aPanel = Angle(0, EyeAngles().y - 90, 90)

	surface.SetAlphaMultiplier(fAlpha)
	cam.Start3D2D(eCamp:GetPos() + Vector(0, 0, PANEL_BOTTOM), aPanel, fScale)
		drawCard(eCamp, cDanger, sDanger)
	cam.End3D2D()
	surface.SetAlphaMultiplier(1)
end

