-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bosses/client/portal_card.lua
local STATES = Aeris.Bosses.States

local CARD_WIDTH = 560
local CARD_RADIUS = 22
local PADDING = 20
local GAP = 8
local ICON_SIZE = 96
local ICON_RING = 4
local ICON_PADDING = 12
local COLUMN_GAP = 16
local SUBTITLE_Y = 32
local NAME_Y = 60
local TAGS_Y = 85
local COUNT_Y = 142
local BAR_Y = 160
local BAR_HEIGHT = 10
local BAR_GAP = 6
local STATUS_Y = 186
local STATUS_HEIGHT = 46
local STATUS_PADDING = 18
local COUNTERS_Y = 258
local CHIPS_Y = 278
local CHIP_HEIGHT = 32
local CHIP_ICON = 42
local CHIP_TEXT_X = 34
local CHIP_PADDING = 13

local ALIGN_LEFT, ALIGN_CENTER, ALIGN_RIGHT = 0, 0.5, 1

local COLOR_TRACK = Color(11, 34, 82, 255 * 0.12)
local COLOR_FULL = Color(47, 191, 113)
local COLOR_DANGER = Color(229, 72, 77)
local COLOR_SOFT = Color(84, 104, 132)

local STATE_COLORS = {
	[STATES.Idle] = Color(28, 123, 236),
	[STATES.Starting] = Color(33, 166, 95),
	[STATES.Fight] = COLOR_DANGER,
	[STATES.Cooldown] = COLOR_SOFT,
	[STATES.Busy] = COLOR_SOFT
}

local function formatTime(iSeconds)
	return string.FormattedTime(iSeconds, "%02i:%02i")
end

local STATE_LABELS = {
	[STATES.Idle] = function(iRemaining)
		if iRemaining <= 0 then return "Portail ouvert" end

		return "Portail ouvert", "Disparaît dans " .. formatTime(iRemaining)
	end,
	[STATES.Starting] = function(iRemaining)
		return "Départ dans", iRemaining .. " s"
	end,
	[STATES.Fight] = function(iRemaining)
		return "Combat en cours", formatTime(iRemaining)
	end,
	[STATES.Cooldown] = function(iRemaining)
		return "De retour dans", formatTime(iRemaining)
	end,
	[STATES.Busy] = function()
		return "Salle du boss occupée"
	end
}

local function addBox(tCard, iRadius, iX, iY, iW, iH, cColor)
	tCard.boxes[#tCard.boxes + 1] = {radius = iRadius, x = iX, y = iY, w = iW, h = iH, color = cColor}
end

local function addIcon(tCard, mIcon, iCenterX, iCenterY, iSize)
	if not mIcon or mIcon:IsError() then return end

	tCard.icons[#tCard.icons + 1] = {material = mIcon, x = iCenterX - iSize / 2, y = iCenterY - iSize / 2, size = iSize}
end

local function addText(tCard, sText, sFont, iX, iCenterY, cColor, fAlign)
	local iW, iH = Argon:GetTextSize(sText, sFont)
	tCard.texts[#tCard.texts + 1] = {
		text = sText,
		font = sFont,
		x = iX - iW * fAlign,
		y = iCenterY - iH / 2,
		color = cColor
	}

	return iW
end

local function addPill(tCard, sText, iX, iCenterY, cColor)
	local sFont = Aeris.HUD.Font(13, "Bold")
	local iW, iH = Argon:GetTextWidth(sText, sFont) + RY(CHIP_PADDING) * 2, RY(CHIP_HEIGHT)

	addBox(tCard, iH / 2, iX, iCenterY - iH / 2, iW, iH, cColor)
	addText(tCard, sText, sFont, iX + iW / 2, iCenterY, color_white, ALIGN_CENTER)

	return iW
end

local function getChipWidth(sName)
	return RY(CHIP_TEXT_X + CHIP_PADDING) + Argon:GetTextWidth(sName, Aeris.HUD.Font(13, "Bold"))
end

local function addTypeChip(tCard, sType, iX, iY)
	local tColors = Aeris.HUD.Colors
	local sName = Aeris.Config.PokemonTypes[sType].name
	local iW, iH = getChipWidth(sName), RY(CHIP_HEIGHT)
	local iCenterY = iY + iH / 2

	addBox(tCard, iH / 2, iX, iY, iW, iH, tColors.Surface)
	addIcon(tCard, Argon:Material("aeris/hud/types/icons/" .. sType .. ".png"), iX + iH / 2, iCenterY, RY(CHIP_ICON))
	addText(tCard, sName, Aeris.HUD.Font(13, "Bold"), iX + RY(CHIP_TEXT_X), iCenterY, tColors.Text, ALIGN_LEFT)

	return iW
end

local function getTypes(tBoss)
	local xType = Aeris.Config.Pokemons[tBoss.pokemon].type

	return istable(xType) and xType or {xType}
end

local function getSubtitle(sBoss, tBoss)
	local tDungeon = Aeris.Bosses:GetDungeon(sBoss)
	if tDungeon then return "Donjon  •  " .. tDungeon.name end

	return "Boss  •  " .. tBoss.biome
end

local function getCardWidth(tBoss, sSubtitle, tTypes)
	local iTagsW = Argon:GetTextWidth("Niveau " .. tBoss.level, Aeris.HUD.Font(13, "Bold")) + RY(CHIP_PADDING) * 2
	for _, sType in ipairs(tTypes) do
		iTagsW = iTagsW + RY(GAP) + getChipWidth(Aeris.Config.PokemonTypes[sType].name)
	end

	local iColumnW = math.max(
		iTagsW,
		Argon:GetTextWidth(tBoss.name, Aeris.HUD.Font(24, "Bold")),
		Argon:GetTextWidth(sSubtitle, Aeris.HUD.Font(13, "Medium"))
	)

	return math.max(RY(CARD_WIDTH), iColumnW + RY(PADDING * 2 + ICON_SIZE + COLUMN_GAP))
end

local function addHeader(tCard, tBoss, sSubtitle, tTypes)
	local tColors = Aeris.HUD.Colors
	local iSize, iRing = RY(ICON_SIZE), RY(ICON_RING)
	local iX, iY = tCard.x + RY(PADDING), tCard.y + RY(PADDING)
	local iInner = iSize - iRing * 2

	addBox(tCard, iSize / 2, iX, iY, iSize, iSize, Aeris.Config.PokemonTypes[tTypes[1]].color1)
	addBox(tCard, iInner / 2, iX + iRing, iY + iRing, iInner, iInner, tColors.Surface)
	addIcon(tCard, Aeris.PokemonIcon:GetMaterial(tBoss.pokemon), iX + iSize / 2, iY + iSize / 2,
		iSize - RY(ICON_PADDING) * 2)

	iX = iX + iSize + RY(COLUMN_GAP)
	addText(tCard, sSubtitle, Aeris.HUD.Font(13, "Medium"), iX, tCard.y + RY(SUBTITLE_Y), COLOR_SOFT, ALIGN_LEFT)
	addText(tCard, tBoss.name, Aeris.HUD.Font(24, "Bold"), iX, tCard.y + RY(NAME_Y), tColors.Text, ALIGN_LEFT)

	local iTagsY = tCard.y + RY(TAGS_Y)
	local iTagH = RY(CHIP_HEIGHT)
	iX = iX + addPill(tCard, "Niveau " .. tBoss.level, iX, iTagsY + iTagH / 2, tColors.Brand) + RY(GAP)
	for _, sType in ipairs(tTypes) do
		iX = iX + addTypeChip(tCard, sType, iX, iTagsY) + RY(GAP)
	end
end

local function addCount(tCard, iCount, iMin, cAccent)
	local tColors = Aeris.HUD.Colors
	local iX, iCenterY = tCard.x + RY(PADDING), tCard.y + RY(COUNT_Y)
	local iCountW = addText(tCard, iCount .. " / " .. iMin, Aeris.HUD.Font(18, "Bold"), iX, iCenterY, tColors.Text,
		ALIGN_LEFT)
	addText(tCard, "Pokémon minimum dans le cercle", Aeris.HUD.Font(14, "Medium"), iX + iCountW + RY(GAP), iCenterY,
		COLOR_SOFT, ALIGN_LEFT)

	local iGap, iH = RY(BAR_GAP), RY(BAR_HEIGHT)
	local iSegmentW = (tCard.w - RY(PADDING) * 2 - iGap * (iMin - 1)) / iMin
	local cFill = iCount >= iMin and COLOR_FULL or cAccent
	for i = 1, iMin do
		addBox(tCard, iH / 2, iX + (i - 1) * (iSegmentW + iGap), tCard.y + RY(BAR_Y), iSegmentW, iH,
			i <= iCount and cFill or COLOR_TRACK)
	end
end

local function addStatus(tCard, iState, iRemaining)
	local sLabel, sValue = STATE_LABELS[iState](iRemaining)
	local sFont = Aeris.HUD.Font(17, "Bold")
	local iX, iY = tCard.x + RY(PADDING), tCard.y + RY(STATUS_Y)
	local iW, iH = tCard.w - RY(PADDING) * 2, RY(STATUS_HEIGHT)
	local iCenterY = iY + iH / 2

	addBox(tCard, RY(14), iX, iY, iW, iH, STATE_COLORS[iState])
	if not sValue then return addText(tCard, sLabel, sFont, iX + iW / 2, iCenterY, color_white, ALIGN_CENTER) end

	addText(tCard, sLabel, sFont, iX + RY(STATUS_PADDING), iCenterY, color_white, ALIGN_LEFT)
	addText(tCard, sValue, sFont, iX + iW - RY(STATUS_PADDING), iCenterY, color_white, ALIGN_RIGHT)
end

local function addCounters(tCard, tCounters, iCounters)
	local tColors = Aeris.HUD.Colors
	local iMax = Aeris.Bosses.Config.MaxCounters
	local iLeft, iRight = tCard.x + RY(PADDING), tCard.x + tCard.w - RY(PADDING)
	local iCenterY = tCard.y + RY(COUNTERS_Y)
	local iX, iY = iLeft, tCard.y + RY(CHIPS_Y)

	addText(tCard, "Types avantagés", Aeris.HUD.Font(14, "Bold"), iLeft, iCenterY, tColors.Text, ALIGN_LEFT)
	addText(tCard, iCounters .. " / " .. iMax .. " max", Aeris.HUD.Font(14, "Bold"), iRight, iCenterY,
		iCounters > iMax and COLOR_DANGER or COLOR_SOFT, ALIGN_RIGHT)

	for _, sType in ipairs(tCounters) do
		local iW = getChipWidth(Aeris.Config.PokemonTypes[sType].name)
		if iX > iLeft and iX + iW > iRight then
			iX, iY = iLeft, iY + RY(CHIP_HEIGHT + GAP)
		end
		addTypeChip(tCard, sType, iX, iY)
		iX = iX + iW + RY(GAP)
	end

	return iY + RY(CHIP_HEIGHT + PADDING) - tCard.y
end

local function buildCard(ePortal, tBoss, iRemaining)
	local sBoss = ePortal:GetBossID()
	local tTypes = getTypes(tBoss)
	local sSubtitle = getSubtitle(sBoss, tBoss)
	local tCounters = Aeris.Bosses:GetCounterTypes(sBoss)
	local tCard = {boxes = {}, icons = {}, texts = {}, y = 0, h = RY(STATUS_Y + STATUS_HEIGHT + PADDING)}
	tCard.w = getCardWidth(tBoss, sSubtitle, tTypes)
	tCard.x = -tCard.w / 2

	addHeader(tCard, tBoss, sSubtitle, tTypes)
	addCount(tCard, ePortal:GetPlayerCount(), tBoss.minPlayers, Aeris.Config.PokemonTypes[tTypes[1]].color1)
	addStatus(tCard, ePortal:GetState(), iRemaining)
	if #tCounters > 0 then
		tCard.h = addCounters(tCard, tCounters, ePortal:GetCounterCount())
	end

	return tCard
end

function Aeris.Bosses:GetStateColor(iState)
	return STATE_COLORS[iState]
end

function Aeris.Bosses:GetPortalCard(ePortal, tBoss)
	local iState, iCount, iCounters = ePortal:GetState(), ePortal:GetPlayerCount(), ePortal:GetCounterCount()
	local iRemaining = math.max(0, math.ceil(ePortal:GetStateEnd() - CurTime()))
	local iScreenH = ScrH()
	local tCard = ePortal.tCard
	local bFresh = tCard and tCard.state == iState and tCard.remaining == iRemaining and tCard.count == iCount
		and tCard.counters == iCounters and tCard.screenH == iScreenH
	if bFresh then return tCard end

	tCard = buildCard(ePortal, tBoss, iRemaining)
	tCard.state, tCard.remaining, tCard.count = iState, iRemaining, iCount
	tCard.counters, tCard.screenH = iCounters, iScreenH
	ePortal.tCard = tCard

	return tCard
end

function Aeris.Bosses:DrawPortalCard(tCard)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local iRadius = RY(CARD_RADIUS)

	RNDX.DrawShadows(iRadius, tCard.x, tCard.y, tCard.w, tCard.h, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(iRadius, tCard.x, tCard.y, tCard.w, tCard.h, tColors.Panel)
	for _, tBox in ipairs(tCard.boxes) do
		RNDX.Draw(tBox.radius, tBox.x, tBox.y, tBox.w, tBox.h, tBox.color)
	end
	for _, tIcon in ipairs(tCard.icons) do
		RNDX.DrawMaterial(0, tIcon.x, tIcon.y, tIcon.size, tIcon.size, color_white, tIcon.material)
	end
	for _, tText in ipairs(tCard.texts) do
		surface.SetFont(tText.font)
		surface.SetTextColor(tText.color)
		surface.SetTextPos(tText.x, tText.y)
		surface.DrawText(tText.text)
	end
end

