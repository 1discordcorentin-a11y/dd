-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shop/client/cl_stats_offers.lua
local RNDX = Aeris.Shop.UI.RNDX

local UI = Aeris.Shop.UI
local Draw = UI.Draw
local C = UI.Colors

local cGreenSoft = ColorAlpha(C.green, 255 * 0.14)
local cBrandSoft = ColorAlpha(C.brandStrong, 255 * 0.22)
local cWhiteSoft = ColorAlpha(color_white, 255 * 0.6)
local cMutedDash = ColorAlpha(C.muted, 255 * 0.8)
local cRadarFill = ColorAlpha(C.surface, 255 * 0.7)
local cNeutralPill = ColorAlpha(C.textSoft, 255 * 0.9)

local STAT_COLORS = {
	pv = Color(229, 72, 77),
	attack = Color(242, 140, 40),
	defense = Color(242, 190, 22),
	speed = Color(236, 72, 153),
	crit = Color(139, 79, 224)
}

local STAT_NAMES = {
	pv = "PV",
	attack = "Attaque",
	defense = "Défense",
	speed = "Vitesse",
	crit = "% Crit"
}

local STAT_SHORT = {
	pv = "PV",
	attack = "Atq",
	defense = "Déf",
	speed = "Vit",
	crit = "Crit"
}

local IV_RANKS = {
	{min = 0.9, name = "S"},
	{min = 0.8, name = "A"},
	{min = 0.65, name = "B"},
	{min = 0.5, name = "C"},
	{min = 0.3, name = "D"},
	{min = 0, name = "E"}
}

local RADAR_LEVELS = {1, 2 / 3, 1 / 3}
local DISPLAY_SPEED = 6
local HOVER_SPEED = 10
local NATURE_ROLL_STEPS = 18
local NATURE_ROLL_DURATION = 1.6
local NATURE_REVEAL_DURATION = 0.6
local RADAR_VALUE_MARGIN = 0.12

local tDisplay = {ivs = {}, evs = {}}
local tCellHover = {}
local tNatureGrid
local tNatureRoll
local sLastNature
local bAwaitingNature = false

local function GetStatsData()
	return Aeris.Stats.Data or {}
end

local function GetStatOrder()
	return Aeris.Stats.Config.StatOrder
end

local function GetPrices()
	return Aeris.Shop.Config.StatsOffers
end

local function GetIVMax(sStat)
	return Aeris.Stats.Config.Stats[sStat].iv_max or 31
end

local function GetEVMax(sStat)
	return Aeris.Stats.Config.Stats[sStat].ev_max or 252
end

local function GetEVs()
	return GetStatsData().evs or {}
end

local function GetTotalEV()
	return Aeris.Stats:GetTotalEV(GetEVs())
end

local function UpdateDisplay()
	local tData = GetStatsData()
	local flStep = math.min(1, FrameTime() * DISPLAY_SPEED)

	for _, sStat in ipairs(GetStatOrder()) do
		tDisplay.ivs[sStat] = Lerp(flStep, tDisplay.ivs[sStat] or 0, tData.ivs and tData.ivs[sStat] or 0)
		tDisplay.evs[sStat] = Lerp(flStep, tDisplay.evs[sStat] or 0, tData.evs and tData.evs[sStat] or 0)
	end
end

local function GetDisplayIV(sStat)
	return tDisplay.ivs[sStat] or 0
end

local function GetDisplayEV(sStat)
	return tDisplay.evs[sStat] or 0
end

local function GetDisplayTotalEV()
	local flTotal = 0

	for _, sStat in ipairs(GetStatOrder()) do
		flTotal = flTotal + GetDisplayEV(sStat)
	end

	return flTotal
end

local function ResetDisplay()
	tDisplay = {ivs = {}, evs = {}}
	tCellHover = {}
	tNatureRoll = nil
	sLastNature = GetStatsData().nature
end

local function Approach(flValue, bTarget)
	return UI.Approach(flValue or 0, bTarget and 1 or 0, HOVER_SPEED)
end

function Aeris.Shop:RerollNature()
	bAwaitingNature = true
	net.Start("Aeris.Shop:RerollNature")
	net.SendToServer()
end

function Aeris.Shop:RerollIV()
	net.Start("Aeris.Shop:RerollIV")
	net.SendToServer()
end

function Aeris.Shop:ResetEV(sStat)
	net.Start("Aeris.Shop:ResetEV")
	net.WriteString(sStat or "")
	net.SendToServer()
end


local function ConfirmPurchase(sAction, iPrice, _, fnConfirm)
	Aeris.Modals:CreateModal({
		title = sAction,
		content = "Cet achat coûte " .. UI.FormatNumber(iPrice) .. " diamants.",
		type = "two-choices",
		confirm = "Confirmer",
		second_choice_text = "Annuler",
		callback = fnConfirm
	})
end


local function GetActivePokemon()
	local tOwned = Aeris.PC and Aeris.PC.PokemonCharacters
	local tEntry = tOwned and tOwned[Aeris.PC.ActivePokemonUid]
	if not tEntry then return end

	local tCharacter = LocalPlayer():GetCharacterPokemon()
	local sName = tCharacter and tCharacter.name
	if not isstring(sName) or sName == "" then
		sName = string.upper(string.sub(tEntry.pokemon_id, 1, 1)) .. string.sub(tEntry.pokemon_id, 2)
	end

	return tEntry.pokemon_id, sName, LocalPlayer():GetAerisPokemonLevel()
end

local function PaintPokemonBadge(iRight, iCenterY)
	local sId, sName, iLevel = GetActivePokemon()
	if not sId then return iRight end

	local fName, fSub = UI.Font(16, "Bold"), UI.Font(12, "SemiBold")
	local tNature = Aeris.Stats:GetNature(GetStatsData().nature)
	local sSub = string.format("Nv. %d · %s", iLevel or 1, tNature and tNature.name or "?")
	local iTextW = math.max(Argon:GetTextWidth(sName, fName), Argon:GetTextWidth(sSub, fSub))
	local iH, iIcon = RY(60), RY(48)
	local iW = RY(10) + iIcon + RY(12) + iTextW + RY(18)
	local iX, iY = iRight - iW, iCenterY - iH / 2

	RNDX.Draw(RY(22), iX, iY, iW, iH, C.surface)
	Aeris.PokemonIcon:Draw(RNDX, sId, iX + RY(10), iCenterY - iIcon / 2, iIcon, iIcon)
	draw.SimpleText(sName, fName, iX + RY(70), iCenterY - RY(2), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sSub, fSub, iX + RY(70), iCenterY, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	return iX
end

local function CreateHeader(vPage, sTitle, sSubtitle)
	local iX, iY, iW = UI.ContentRect()
	local vHeader = vPage:Add("DPanel")
	vHeader:SetPos(iX, iY)
	vHeader:SetSize(iW, RY(92))

	local vBack = UI.CreateBackButton(vHeader, RY(16), RY(20), function()
		Aeris.Shop:OpenPage("home", nil, -1)
	end)
	local iTitleX = RY(16) + vBack:GetWide() + RY(24)
	local sTag = "RÉSERVÉ AUX JOUEURS POKÉMON"
	local iTagH = draw.GetFontHeight(UI.Font(12, "Bold")) + RY(12)

	vHeader.Paint = function(self, w, h)
		UI.DrawCard(RNDX, 0, 0, w, h)
		UI.DrawPageTitle(iTitleX, RY(14), sTitle, sSubtitle, 28)

		local iBadgeX = PaintPokemonBadge(w - RY(16), h / 2)
		UI.DrawTag(RNDX, sTag, iBadgeX - RY(16), h / 2 - iTagH / 2, C.purple, TEXT_ALIGN_RIGHT, 12)
	end

	UI.AnimateIn(vHeader, 0)

	return vHeader
end

local function CreateCard(vPage, iX, iY, iW, iH, flDelay)
	local vCard = vPage:Add("DPanel")
	vCard:SetPos(iX, iY)
	vCard:SetSize(iW, iH)
	vCard.Paint = function(self, w, h)
		UI.DrawCard(RNDX, 0, 0, w, h)
		if self.PaintContent then self:PaintContent(w, h) end
	end
	UI.AnimateIn(vCard, flDelay)

	return vCard
end

local function PaintCardHeader(sIcon, cBg, cIcon, sTitle, sSubtitle)
	local iBadge, iIcon, iPad = RY(60), RY(28), RY(28)

	RNDX.Draw(RY(18), iPad, iPad, iBadge, iBadge, cBg)
	RNDX.DrawMaterial(0, iPad + (iBadge - iIcon) / 2, iPad + (iBadge - iIcon) / 2, iIcon, iIcon, cIcon, UI.Mat(sIcon))
	UI.DrawPageTitle(iPad + iBadge + RY(16), iPad - RY(4), sTitle, sSubtitle, 24)
end


local function GetNatureAt(sUp, sDown)
	if not tNatureGrid then
		tNatureGrid = {}
		for sID, tNature in pairs(Aeris.Stats.Config.Natures) do
			tNatureGrid[tNature.up .. ":" .. tNature.down] = sID
		end
	end

	local sID = tNatureGrid[sUp .. ":" .. sDown]

	return sID, sID and Aeris.Stats.Config.Natures[sID]
end

local function BuildNatureRoll(sFrom, sTarget)
	local tIDs = table.GetKeys(Aeris.Stats.Config.Natures)
	local tSequence = {}
	local sPrevious = sFrom

	for i = 1, NATURE_ROLL_STEPS - 1 do
		local sID = tIDs[math.random(#tIDs)]
		while sID == sPrevious or sID == sTarget do
			sID = tIDs[math.random(#tIDs)]
		end

		tSequence[i] = sID
		sPrevious = sID
	end
	tSequence[NATURE_ROLL_STEPS] = sTarget

	return {start = CurTime(), sequence = tSequence, target = sTarget, step = 0}
end

hook.Add("Aeris.Stats:Updated", "aeris/shop/nature-roll", function(tData)
	if bAwaitingNature and sLastNature and tData.nature ~= sLastNature then
		tNatureRoll = BuildNatureRoll(sLastNature, tData.nature)
		bAwaitingNature = false
	end

	sLastNature = tData.nature
end)

local function GetShownNature()
	local sNature = GetStatsData().nature
	if not tNatureRoll then return sNature, 0, false end

	local flElapsed = CurTime() - tNatureRoll.start
	if flElapsed >= NATURE_ROLL_DURATION then
		if not tNatureRoll.revealed then
			tNatureRoll.revealed = true
			Aeris:PlaySound("case_reward", 0.5)
		end

		local flReveal = 1 - (flElapsed - NATURE_ROLL_DURATION) / NATURE_REVEAL_DURATION
		if flReveal <= 0 then
			tNatureRoll = nil

			return sNature, 0, false
		end

		return tNatureRoll.target, UI.Ease(flReveal), false
	end

	local flProgress = math.sqrt(flElapsed / NATURE_ROLL_DURATION)
	local iStep = math.Clamp(math.floor(flProgress * NATURE_ROLL_STEPS) + 1, 1, NATURE_ROLL_STEPS)
	if iStep ~= tNatureRoll.step then
		tNatureRoll.step = iStep
		Aeris:PlaySound("case_tick", 0.4)
	end

	return tNatureRoll.sequence[iStep], 0, true
end

local function PaintNatureCell(sName, bNeutral, iX, iY, iW, iH, flHover, bShown, flReveal)
	local iRadius = RY(14)
	local iCX, iCY = iX + iW / 2, iY + iH / 2

	if bShown then
		local iGrow = RY(4) * flReveal
		local iGX, iGY, iGW, iGH = iX - iGrow, iY - iGrow, iW + iGrow * 2, iH + iGrow * 2

		RNDX.Draw(iRadius, iGX, iGY, iGW, iGH, C.green)
		if flReveal > 0 then
			RNDX.Draw(iRadius, iGX, iGY, iGW, iGH, ColorAlpha(color_white, 255 * 0.5 * flReveal))
		end
		draw.SimpleText(sName, UI.Font(16, "Bold"), iCX, iCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	if bNeutral then
		Draw.Dashed(math.floor(iX), math.floor(iY), math.floor(iW), math.floor(iH), iRadius, 2, cMutedDash, 6, 5)
	else
		RNDX.Draw(iRadius, iX, iY, iW, iH, C.surface)
		if flHover > 0.01 then
			RNDX.Draw(iRadius, iX, iY, iW, iH, ColorAlpha(C.brandStrong, 255 * 0.12 * flHover))
		end
	end

	local cText = bNeutral and C.muted or C.ink
	draw.SimpleText(sName, UI.Font(15, "SemiBold"), iCX, iCY, cText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function PaintNatureGrid(vPanel, x, y, w, tLayout)
	tLayout = tLayout or {}
	local tOrder = GetStatOrder()
	local sShown, flReveal = GetShownNature()
	local iMouseX, iMouseY = vPanel:CursorPos()
	local iLabelW, iGap, iCellH = tLayout.labelW or RY(76), tLayout.gap or RY(8), tLayout.cellH or RY(68)
	local iHeaderH, iRowsY = tLayout.headerH or RY(20), tLayout.rowsY or RY(30)
	local iCellW = (w - iLabelW - iGap * 4) / 5
	local fHeader = UI.Font(12, "Bold")

	for iCol, sDown in ipairs(tOrder) do
		local iX = x + iLabelW + (iCol - 1) * (iCellW + iGap)
		draw.SimpleText("− " .. STAT_SHORT[sDown], fHeader, iX + iCellW / 2, y + iHeaderH / 2, C.red,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	for iRow, sUp in ipairs(tOrder) do
		local iY = y + iRowsY + (iRow - 1) * (iCellH + iGap)
		draw.SimpleText("+ " .. STAT_SHORT[sUp], fHeader, x + (tLayout.labelX or RY(30)), iY + iCellH / 2,
			tLayout.upColor or C.brand, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		for iCol, sDown in ipairs(tOrder) do
			local iX = x + iLabelW + (iCol - 1) * (iCellW + iGap)
			local sID, tNature = GetNatureAt(sUp, sDown)
			local bHovered = iMouseX >= iX and iMouseX <= iX + iCellW and iMouseY >= iY and iMouseY <= iY + iCellH

			tCellHover[sID] = Approach(tCellHover[sID], bHovered)
			PaintNatureCell(tNature and tNature.name or "?", sUp == sDown, iX, iY, iCellW, iCellH,
				tCellHover[sID], sID == sShown, flReveal)
		end
	end
end

local function PaintCurrentNature(x, y, w, h)
	local sShown, flReveal, bRolling = GetShownNature()
	local tNature = Aeris.Stats:GetNature(sShown) or {}
	local sName = tNature.name or "?"
	local fName = UI.Font(34, "Bold")
	local CFG = Aeris.Stats.Config
	local bNeutral = tNature.up == tNature.down
	local cName = bRolling and C.muted or C.ink:Lerp(C.green, flReveal)

	RNDX.Draw(RY(22), x, y, w, h, C.surface)
	draw.SimpleText("NATURE ACTUELLE", UI.Font(12, "Bold"), x + RY(20), y + RY(16), C.textSoft,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(sName, fName, x + RY(20), y + h - RY(14), cName, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	if bRolling then return end

	local iTagX = x + RY(20) + Argon:GetTextWidth(sName, fName) + RY(14)
	local iTagY = y + h - RY(14) - RY(36)
	local sEffect = "Aucun bonus ni malus"

	if bNeutral then
		Draw.Pill(RNDX, "NEUTRE", UI.Font(12, "Bold"), iTagX, iTagY, RY(12), RY(6), cNeutralPill, color_white)
	else
		local sUp = string.format("+%d %% %s", math.Round((CFG.NatureBonus or 0.1) * 100), STAT_NAMES[tNature.up])
		local sDown = string.format("−%d %% %s", math.Round((CFG.NatureMalus or 0.1) * 100), STAT_NAMES[tNature.down])
		sEffect = sUp .. "  ·  " .. sDown
		iTagX = iTagX + UI.DrawTag(RNDX, sUp, iTagX, iTagY, C.green, TEXT_ALIGN_LEFT, 12) + RY(8)
		UI.DrawTag(RNDX, sDown, iTagX, iTagY, C.red, TEXT_ALIGN_LEFT, 12)
	end

	draw.SimpleText("EFFET", UI.Font(12, "Bold"), x + w - RY(20), y + RY(16), C.textSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	draw.SimpleText(sEffect, UI.Font(16, "Bold"), x + w - RY(20), y + h - RY(18), C.ink,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

local function CreateNatureCard(vPage, iX, iY, iW, iH, flDelay)
	local iPad = RY(28)
	local vCard = CreateCard(vPage, iX, iY, iW, iH, flDelay)

	vCard.PaintContent = function(self, w, h)
		PaintCardHeader("icons/leaf", cGreenSoft, C.green, "Reroll Nature", "Tire une nouvelle nature au hasard")
		PaintCurrentNature(iPad, RY(112), w - iPad * 2, RY(96))
		PaintNatureGrid(self, iPad, RY(232), w - iPad * 2)

		local iChances = math.max(1, table.Count(Aeris.Stats.Config.Natures) - 1)
		draw.SimpleText("PROBABILITÉ", UI.Font(12, "Bold"), iPad, h - iPad - RY(52), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("1 chance sur " .. iChances .. " par nature", UI.Font(18, "Bold"), iPad,
			h - iPad - RY(30), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local iButtonW = RY(330)
	UI.CreateButton(vCard, {
		text = "Relancer la nature",
		style = "green",
		price = GetPrices().reroll_nature,
		font = 17,
		w = iButtonW,
		x = iW - iPad - iButtonW,
		y = iH - iPad - RY(52),
		onClick = function()
			ConfirmPurchase("Relancer la nature", GetPrices().reroll_nature, "green", function()
				Aeris.Shop:RerollNature()
			end)
		end
	})

	return vCard
end


local function GetRadarPoint(iCX, iCY, iIndex, iCount, flRadius)
	local flAngle = -math.pi / 2 + (iIndex - 1) * 2 * math.pi / iCount

	return iCX + math.cos(flAngle) * flRadius, iCY + math.sin(flAngle) * flRadius
end

local function DrawPolygonFan(iCX, iCY, tPoints, cColor)
	draw.NoTexture()
	surface.SetDrawColor(cColor)

	for i = 1, #tPoints do
		local tNext = tPoints[i % #tPoints + 1]
		surface.DrawPoly({
			{x = iCX, y = iCY},
			{x = tPoints[i].x, y = tPoints[i].y},
			{x = tNext.x, y = tNext.y}
		})
	end
end

local function PaintRadar(iCX, iCY, flRadius)
	local tOrder = GetStatOrder()
	local iCount = #tOrder
	local tValue = {}
	local fName, fValue = UI.Font(12, "Bold"), UI.Font(22, "Bold")

	for iLevel, flScale in ipairs(RADAR_LEVELS) do
		local tRing = {}
		for i = 1, iCount do
			local px, py = GetRadarPoint(iCX, iCY, i, iCount, flRadius * flScale)
			tRing[i] = {x = px, y = py}
		end

		if iLevel == 1 then
			DrawPolygonFan(iCX, iCY, tRing, cRadarFill)
		end
		surface.SetDrawColor(C.border)
		surface.DrawPolyOutlined(tRing, RY(1.5))
	end

	for i, sStat in ipairs(tOrder) do
		local flRatio = math.Clamp(GetDisplayIV(sStat) / GetIVMax(sStat), 0, 1)
		local px, py = GetRadarPoint(iCX, iCY, i, iCount,
			flRadius * (RADAR_VALUE_MARGIN + flRatio * (1 - RADAR_VALUE_MARGIN)))
		local ox, oy = GetRadarPoint(iCX, iCY, i, iCount, flRadius)

		tValue[i] = {x = px, y = py}
		surface.SetDrawColor(C.border)
		surface.DrawLine(iCX, iCY, ox, oy)
	end

	DrawPolygonFan(iCX, iCY, tValue, cBrandSoft)
	surface.SetDrawColor(C.brandStrong)
	surface.DrawPolyOutlined(tValue, RY(2))

	for i, sStat in ipairs(tOrder) do
		local iIV = math.Round(GetDisplayIV(sStat))
		local cValue = iIV >= GetIVMax(sStat) and C.green or C.ink
		local lx, ly = GetRadarPoint(iCX, iCY, i, iCount, flRadius + RY(48))

		RNDX.DrawCircle(tValue[i].x, tValue[i].y, RY(18), color_white)
		RNDX.DrawCircle(tValue[i].x, tValue[i].y, RY(12), STAT_COLORS[sStat])
		draw.SimpleText(STAT_NAMES[sStat], fName, lx, ly - RY(2), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(iIV, fValue, lx, ly - RY(2), cValue, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

local function GetIVPotential()
	local iTotal, iMax = 0, 0

	for _, sStat in ipairs(GetStatOrder()) do
		iTotal = iTotal + GetDisplayIV(sStat)
		iMax = iMax + GetIVMax(sStat)
	end

	return math.Round(iTotal), iMax
end

local function GetIVRank(flRatio)
	for _, tRank in ipairs(IV_RANKS) do
		if flRatio >= tRank.min then
			return tRank.name
		end
	end
end

local function PaintIVPotential(iRight, iCenterY)
	local iTotal, iMax = GetIVPotential()
	local flRatio = iMax > 0 and iTotal / iMax or 0
	local sPercent = math.Round(flRatio * 100) .. " %"
	local fPercent, fSmall = UI.Font(34, "Bold"), UI.Font(12, "Bold")

	local iRankW = Draw.Pill(RNDX, "RANG " .. GetIVRank(flRatio), fSmall, iRight,
		iCenterY - RY(15), RY(14), RY(6), C.brandStrong, color_white, TEXT_ALIGN_RIGHT)
	local iPercentX = iRight - iRankW - RY(14)
	local iTextX = iPercentX - Argon:GetTextWidth(sPercent, fPercent) - RY(14)

	draw.SimpleText(sPercent, fPercent, iPercentX, iCenterY, C.green, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText("POTENTIEL", fSmall, iTextX, iCenterY - RY(2), C.textSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(iTotal .. " / " .. iMax .. " points d’IV", UI.Font(12, "SemiBold"), iTextX,
		iCenterY, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end

local function PaintIVBars(x, y, w)
	local iRowH, iRowGap = RY(52), RY(12)
	local iBarX, iBarR = x + RY(140), x + w - RY(76)

	for i, sStat in ipairs(GetStatOrder()) do
		local iY = y + (i - 1) * (iRowH + iRowGap)
		local iCY = iY + iRowH / 2
		local iIV = math.Round(GetDisplayIV(sStat))
		local iMax = GetIVMax(sStat)
		local flFill = math.Clamp(GetDisplayIV(sStat) / iMax, 0, 1)

		RNDX.Draw(RY(16), x, iY, w, iRowH, C.surface)
		RNDX.DrawCircle(x + RY(24), iCY, RY(12), STAT_COLORS[sStat])
		draw.SimpleText(STAT_NAMES[sStat], UI.Font(15, "SemiBold"), x + RY(44), iCY, C.ink,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		RNDX.Draw(RY(4), iBarX, iCY - RY(4), iBarR - iBarX, RY(8), color_white)
		if flFill > 0 then
			RNDX.Draw(RY(4), iBarX, iCY - RY(4), math.max(RY(8), (iBarR - iBarX) * flFill), RY(8), STAT_COLORS[sStat])
		end
		draw.SimpleText(iIV .. " / " .. iMax, UI.Font(14, "Bold"), x + w - RY(16), iCY,
			iIV >= iMax and C.green or C.ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function CreateIVCard(vPage, iX, iY, iW, iH, flDelay)
	local iPad = RY(28)
	local vCard = CreateCard(vPage, iX, iY, iW, iH, flDelay)

	vCard.PaintContent = function(self, w, h)
		PaintCardHeader("icons/dice", C.surface, C.brandStrong, "Reroll IV", "Relance les 5 IV de votre Pokémon")
		PaintIVPotential(w - iPad, iPad + RY(30))
		PaintRadar(RY(236), RY(404), RY(150))
		PaintIVBars(RY(452), RY(246), w - iPad - RY(452))

		local iIVMax = GetIVMax(GetStatOrder()[1])
		draw.SimpleText("Chaque IV est tiré entre 0 et " .. iIVMax, UI.Font(18, "Bold"), iPad,
			h - iPad - RY(40), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("La nature et les EV sont conservés", UI.Font(13, "Medium"), iPad,
			h - iPad - RY(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local iButtonW = RY(330)
	UI.CreateButton(vCard, {
		text = "Relancer les IV",
		style = "primary",
		price = GetPrices().reroll_iv,
		font = 17,
		w = iButtonW,
		x = iW - iPad - iButtonW,
		y = iH - iPad - RY(52),
		onClick = function()
			ConfirmPurchase("Relancer les IV", GetPrices().reroll_iv, "primary", function()
				Aeris.Shop:RerollIV()
			end)
		end
	})

	return vCard
end

Aeris.Shop:RegisterPage("rerolls", function(vPage)
	ResetDisplay()
	vPage.Think = UpdateDisplay

	CreateHeader(vPage, "Rerolls", "Donnez une nouvelle chance à votre Pokémon")

	local iX, iY, iW, iH = UI.ContentRect()
	local iGap, iTop = RY(24), RY(112)
	local iCardW = (iW - iGap) / 2

	CreateNatureCard(vPage, iX, iY + iTop, iCardW, iH - iTop, 0.06)
	CreateIVCard(vPage, iX + iCardW + iGap, iY + iTop, iCardW, iH - iTop, 0.12)
end)


local function PaintEVSegments(x, y, w, h, iTotalMax)
	local iGap = RY(3)
	local tSegments = {}

	for _, sStat in ipairs(GetStatOrder()) do
		if GetDisplayEV(sStat) >= 0.5 then
			tSegments[#tSegments + 1] = sStat
		end
	end
	if #tSegments == 0 then return end

	local iUsableW = w - iGap * (#tSegments - 1)
	local bFull = GetDisplayTotalEV() >= iTotalMax - 0.5
	local iSegX = x

	for i, sStat in ipairs(tSegments) do
		local iSegW = iUsableW * GetDisplayEV(sStat) / iTotalMax
		local iFlags = 0
		if i > 1 then
			iFlags = iFlags + RNDX.NO_TL + RNDX.NO_BL
		end
		if i < #tSegments or not bFull then
			iFlags = iFlags + RNDX.NO_TR + RNDX.NO_BR
		end

		RNDX.Draw(h / 2, iSegX, y, iSegW, h, STAT_COLORS[sStat], iFlags)
		iSegX = iSegX + iSegW + iGap
	end
end

local function PaintEVGauge(x, y, w, h)
	local iTotalMax = Aeris.Stats.Config.EVTotalMax or 630
	local iTotal = math.Round(GetDisplayTotalEV())
	local fTotal = UI.Font(40, "Bold")
	local iPad = RY(24)
	local iInnerW = w - iPad * 2

	RNDX.Draw(RY(22), x, y, w, h, C.surface)
	draw.SimpleText(iTotal, fTotal, x + iPad, y + RY(14), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(
		"/ " .. iTotalMax .. " EV utilisés",
		UI.Font(16, "SemiBold"),
		x + iPad + Argon:GetTextWidth(iTotal, fTotal) + RY(12),
		y + RY(14) + draw.GetFontHeight(fTotal) - RY(8),
		C.textSoft,
		TEXT_ALIGN_LEFT,
		TEXT_ALIGN_BOTTOM
	)

	local iFree = GetStatsData().ev_points or 0
	local sFree = iFree .. (iFree > 1 and " POINTS LIBRES" or " POINT LIBRE")
	UI.DrawTag(RNDX, sFree, x + w - iPad, y + RY(22), C.green, TEXT_ALIGN_RIGHT, 12)

	local iBarY = y + RY(80)
	RNDX.Draw(RY(8), x + iPad, iBarY, iInnerW, RY(16), color_white)
	PaintEVSegments(x + iPad, iBarY, iInnerW, RY(16), iTotalMax)

	local iLegendX, iLegendY = x + iPad, iBarY + RY(34)
	for _, sStat in ipairs(GetStatOrder()) do
		RNDX.DrawCircle(iLegendX + RY(5), iLegendY, RY(10), STAT_COLORS[sStat])
		local iW = draw.SimpleText(STAT_NAMES[sStat], UI.Font(12, "SemiBold"), iLegendX + RY(16),
			iLegendY, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		iLegendX = iLegendX + RY(16) + iW + RY(22)
	end
end

local function CreateStatCard(vParent, sStat, iX, iY, iW, iH, flDelay)
	local vCard = vParent:Add("DPanel")
	vCard:SetPos(iX, iY)
	vCard:SetSize(iW, iH)
	vCard.Paint = function(self, w, h)
		local flEV = GetDisplayEV(sStat)
		local iMax = GetEVMax(sStat)
		local iEV = math.Round(flEV)
		local fValue = UI.Font(36, "Bold")
		local iBarW = w - RY(40)

		RNDX.Draw(RY(24), 0, 0, w, h, C.surface)
		RNDX.DrawCircle(RY(28), RY(30), RY(12), STAT_COLORS[sStat])
		draw.SimpleText(STAT_NAMES[sStat], UI.Font(17, "Bold"), RY(44), RY(30), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(iEV, fValue, RY(20), RY(58), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("/ " .. iMax, UI.Font(14, "SemiBold"),
			RY(20) + Argon:GetTextWidth(iEV, fValue) + RY(8),
			RY(58) + draw.GetFontHeight(fValue) - RY(8), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		RNDX.Draw(RY(4), RY(20), RY(116), iBarW, RY(8), color_white)
		if flEV >= 0.5 then
			RNDX.Draw(RY(4), RY(20), RY(116), math.max(RY(8), iBarW * flEV / iMax), RY(8), STAT_COLORS[sStat])
		end
	end

	UI.AnimateIn(vCard, flDelay)

	return vCard
end

local function CreateEVCard(vPage, iX, iY, iW, iH, flDelay)
	local iPad, iGap = RY(28), RY(14)
	local iInnerW = iW - iPad * 2
	local vCard = CreateCard(vPage, iX, iY, iW, iH, flDelay)

	vCard.PaintContent = function(self, w, h)
		PaintCardHeader("icons/chart", C.surface, C.brandStrong, "Répartition des EV",
			"Répartition actuelle de vos points d’effort")
		PaintEVGauge(iPad, RY(112), iInnerW, RY(148))
	end

	local tOrder = GetStatOrder()
	local tRows = {
		{tOrder[1], tOrder[2], tOrder[3]},
		{tOrder[4], tOrder[5]}
	}
	local iCardH = RY(150)

	for iRow, tStats in ipairs(tRows) do
		local iCardW = (iInnerW - iGap * (#tStats - 1)) / #tStats
		local iRowY = RY(277) + (iRow - 1) * (iCardH + RY(15))

		for iCol, sStat in ipairs(tStats) do
			CreateStatCard(vCard, sStat, iPad + (iCol - 1) * (iCardW + iGap), iRowY, iCardW, iCardH,
				flDelay + 0.1 + ((iRow - 1) * 3 + iCol) * 0.05)
		end
	end

	return vCard
end

local function CreateFullResetCard(vPage, iX, iY, iW, iH, flDelay)
	local iPad = RY(14)
	local iInnerW = iW - iPad * 2
	local vCard = CreateCard(vPage, iX, iY, iW, iH, flDelay)
	local fEyebrow, fValue = UI.Font(12, "Bold"), UI.Font(32, "Bold")
	local fDesc = UI.Font(15, "Medium")
	local iBoxY, iBoxH = RY(422), RY(88)

	vCard.PaintContent = function(self, w, h)
		local iTotal = math.Round(GetDisplayTotalEV())

		UI.DrawBanner(RNDX, self, iPad, iPad, iInnerW, RY(300), {
			theme = "purple",
			illustration = "reset",
			illuX = (iInnerW - RY(372)) / 2,
			illuY = RY(10),
			illuW = RY(372),
			illuH = RY(280),
			ballX = iInnerW - RY(70),
			ballY = RY(70),
			ballSize = RY(200)
		})

		draw.SimpleText("Reset complet", UI.Font(30, "Bold"), w / 2, RY(352), C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		UI.DrawWrapped("Remet tous les EV à zéro pour repartir d’une page blanche.", fDesc, w / 2,
			RY(380), iInnerW - RY(40), C.textSoft, 1.3, TEXT_ALIGN_CENTER)

		RNDX.Draw(RY(22), iPad, iBoxY, iInnerW, iBoxH, C.surface)
		draw.SimpleText("AVANT", fEyebrow, w / 2 - RY(100), iBoxY + RY(22), C.textSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(iTotal .. " EV", fValue, w / 2 - RY(100), iBoxY + RY(56), C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("APRÈS", fEyebrow, w / 2 + RY(100), iBoxY + RY(22), C.textSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("0 EV", fValue, w / 2 + RY(100), iBoxY + RY(56), C.brandStrong, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		surface.SetDrawColor(C.brandStrong)
		surface.SetMaterial(UI.Mat("icons/arrow"))
		surface.DrawTexturedRect(w / 2 - RY(15), iBoxY + RY(46), RY(30), RY(18))

		UI.DrawTag(RNDX, "+" .. iTotal .. " POINTS À REDISTRIBUER", w / 2, RY(530), C.purple, TEXT_ALIGN_CENTER, 12)

		local fInfo = UI.Font(12, "SemiBold")
		local sInfo = "Action définitive, appliquée immédiatement"
		local iInfoW = Argon:GetTextWidth(sInfo, fInfo) + RY(24)
		local iInfoX = w / 2 - iInfoW / 2

		RNDX.DrawMaterial(0, iInfoX, h - RY(46), RY(16), RY(16), C.ink, UI.Mat("icons/info"))
		draw.SimpleText(sInfo, fInfo, iInfoX + RY(24), h - RY(38), C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local vButton = UI.CreateButton(vCard, {
		text = "Tout réinitialiser",
		style = "purple",
		price = GetPrices().reset_ev_all,
		w = iInnerW,
		x = iPad,
		y = RY(664),
		onClick = function()
			if GetTotalEV() <= 0 then return end

			ConfirmPurchase("Tout réinitialiser", GetPrices().reset_ev_all, "purple", function()
				Aeris.Shop:ResetEV()
			end)
		end
	})
	vButton.Think = function(self)
		self:SetEnabled(GetTotalEV() > 0)
	end

	return vCard
end

Aeris.Shop:RegisterPage("reset", function(vPage)
	ResetDisplay()
	vPage.Think = UpdateDisplay

	CreateHeader(vPage, "Reset EV", "Redistribuez les points d’effort de votre Pokémon")

	local iX, iY, iW, iH = UI.ContentRect()
	local iGap, iTop = RY(24), RY(112)
	local iFullW = RY(560)
	local iEVW = iW - iFullW - iGap

	CreateEVCard(vPage, iX, iY + iTop, iEVW, iH - iTop, 0.06)
	CreateFullResetCard(vPage, iX + iEVW + iGap, iY + iTop, iFullW, iH - iTop, 0.12)
end)

UI.Stats = {
	Colors = STAT_COLORS,
	Names = STAT_NAMES,
	Short = STAT_SHORT,
	UpdateDisplay = UpdateDisplay,
	ResetDisplay = ResetDisplay,
	GetDisplayIV = GetDisplayIV,
	GetDisplayEV = GetDisplayEV,
	GetDisplayTotalEV = GetDisplayTotalEV,
	GetIVRank = GetIVRank,
	GetRadarPoint = GetRadarPoint,
	DrawPolygonFan = DrawPolygonFan,
	PaintPokemonBadge = PaintPokemonBadge,
	PaintCardHeader = PaintCardHeader,
	PaintNatureGrid = PaintNatureGrid,
	CreateCard = CreateCard
}

