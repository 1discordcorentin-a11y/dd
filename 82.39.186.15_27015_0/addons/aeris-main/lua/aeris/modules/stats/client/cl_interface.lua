-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/stats/client/cl_interface.lua
function surface.DrawPolyOutlined(vertices, thickness)
	if not istable(vertices) or #vertices < 2 then return end

	thickness = math.max(math.floor(thickness or 1), 1)

	for i = 1, #vertices do
		local pointA = vertices[i]
		local pointB = vertices[i % #vertices + 1]

		local deltaX = pointB.x - pointA.x
		local deltaY = pointB.y - pointA.y
		local length = math.sqrt(deltaX * deltaX + deltaY * deltaY)

		if length == 0 then continue end

		local normalX = -deltaY / length
		local normalY = deltaX / length

		local offsetStart = -(thickness - 1) * 0.5

		for lineIndex = 0, thickness - 1 do
			local offset = offsetStart + lineIndex

			surface.DrawLine(
				math.Round(pointA.x + normalX * offset),
				math.Round(pointA.y + normalY * offset),
				math.Round(pointB.x + normalX * offset),
				math.Round(pointB.y + normalY * offset)
			)
		end
	end
end

local UI = Aeris.Shop.UI
local RNDX = UI.RNDX
local Draw = UI.Draw
local C = UI.Colors
local S = UI.Stats

local RADAR_LEVELS = {1, 0.75, 0.5, 0.25}
local RADAR_INTRO = 0.9
local RADAR_VALUE_MARGIN = 0.08
local HOVER_SPEED = 10
local TAB_SPEED = 14
local TAB_SLIDE = 24
local TAB_DURATION = 0.25
local FLASH_DURATION = 0.6
local EV_STEP_DEFAULT = 10
local EV_STEP_FAST = 10

local cGreenSoft = ColorAlpha(C.green, 255 * 0.14)
local cBrandSoft = ColorAlpha(C.brandStrong, 255 * 0.22)
local cRadarFill = ColorAlpha(C.surface, 255 * 0.7)
local cNeutralPill = ColorAlpha(C.textSoft, 255 * 0.9)

local GRID_LAYOUT = {}

local function RefreshLayout()
	GRID_LAYOUT.labelW = RY(58)
	GRID_LAYOUT.labelX = 0
	GRID_LAYOUT.gap = RY(6)
	GRID_LAYOUT.cellH = RY(58)
	GRID_LAYOUT.headerH = RY(20)
	GRID_LAYOUT.rowsY = RY(26)
	GRID_LAYOUT.upColor = C.green
end

local function GetData()
	return Aeris.Stats.Data or {}
end

local function GetConfig()
	return Aeris.Stats.Config
end

local function GetIVMax(sStat)
	return GetConfig().Stats[sStat].iv_max or 31
end

local function GetEVMax(sStat)
	return GetConfig().Stats[sStat].ev_max or 252
end

local function Approach(flValue, bTarget, flSpeed)
	return UI.Approach(flValue or 0, bTarget and 1 or 0, flSpeed or HOVER_SPEED)
end

local function IsHoveringRect(vPanel, x, y, w, h)
	local iMouseX, iMouseY = vPanel:CursorPos()

	return iMouseX >= x and iMouseX <= x + w and iMouseY >= y and iMouseY <= y + h
end


local function GetStatBonus(sStat)
	local tCombat = GetConfig().Combat or {}
	local flIVMult = Aeris.Stats:LerpStatMultiplier(S.GetDisplayIV(sStat), GetIVMax(sStat),
		tCombat.IVMultMax and tCombat.IVMultMax[sStat] or 1)
	local flEVMult = Aeris.Stats:LerpStatMultiplier(S.GetDisplayEV(sStat), GetEVMax(sStat),
		tCombat.EVMultMax and tCombat.EVMultMax[sStat] or 1)
	local flNature = Aeris.Stats:GetNatureMultiplier(GetData().nature, sStat)

	return flIVMult * flEVMult * flNature - 1
end

local function GetStatBonusMax(sStat)
	local tCombat = GetConfig().Combat or {}
	local flIV = tCombat.IVMultMax and tCombat.IVMultMax[sStat] or 1
	local flEV = tCombat.EVMultMax and tCombat.EVMultMax[sStat] or 1

	return math.max(flIV * flEV * (1 + (GetConfig().NatureBonus or 0.1)) - 1, 0.01)
end

local function FormatBonus(flBonus)
	local iPercent = math.Round(flBonus * 100)

	return (iPercent >= 0 and "+" or "−") .. math.abs(iPercent) .. " %"
end


local function CreateHeader(vRoot, bPokemon)
	local iX, iY, iW = UI.ContentRect()
	local vHeader = vRoot:Add("DPanel")
	vHeader:SetPos(iX, iY)
	vHeader:SetSize(iW, RY(92))

	local sTag = "RÉSERVÉ AUX JOUEURS POKÉMON"
	local iTagH = draw.GetFontHeight(UI.Font(12, "Bold")) + RY(12)

	vHeader.Paint = function(self, w, h)
		UI.DrawCard(RNDX, 0, 0, w, h)
		UI.DrawPageTitle(RY(16), RY(14), "Statistiques", "Nature, IV et EV de votre Pokémon", 28)

		local iRight = bPokemon and S.PaintPokemonBadge(w - RY(16), h / 2) or w - RY(16)
		UI.DrawTag(RNDX, sTag, iRight - (bPokemon and RY(16) or 0), h / 2 - iTagH / 2, C.purple, TEXT_ALIGN_RIGHT, 12)
	end

	UI.AnimateIn(vHeader, 0)
end


local function PaintCurrentNature(x, y, w, h)
	local CFG = GetConfig()
	local tNature = Aeris.Stats:GetNature(GetData().nature) or {}
	local sName = tNature.name or "?"
	local fName = UI.Font(36, "Bold")
	local bNeutral = tNature.up == tNature.down
	local iPadX = RY(20)

	RNDX.Draw(RY(22), x, y, w, h, C.surface)
	draw.SimpleText("NATURE ACTUELLE", UI.Font(12, "Bold"), x + iPadX, y + RY(16), C.textSoft,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(sName, fName, x + iPadX, y + h - RY(14), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	local sPill, sEffect = "NEUTRE", "Aucun effet"
	if not bNeutral then
		local sUp, sDown = S.Short[tNature.up], S.Short[tNature.down]
		sPill = string.upper("+" .. sUp .. "  −" .. sDown)
		sEffect = string.format("+%d %% %s · −%d %% %s", math.Round((CFG.NatureBonus or 0.1) * 100), sUp,
			math.Round((CFG.NatureMalus or 0.1) * 100), sDown)
	end

	local fPill = UI.Font(12, "Bold")
	local iPillX = x + iPadX + Argon:GetTextWidth(sName, fName) + RY(10)
	local iPillY = y + h - RY(14) - draw.GetFontHeight(fName) / 2 - (draw.GetFontHeight(fPill) + RY(12)) / 2
	Draw.Pill(RNDX, sPill, fPill, iPillX, iPillY, RY(12), RY(6), cNeutralPill, color_white)

	draw.SimpleText("EFFET", UI.Font(12, "Bold"), x + w - iPadX, y + RY(30), C.textSoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	draw.SimpleText(sEffect, UI.Font(18, "Bold"), x + w - iPadX, y + h - RY(22), C.ink,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

local function PaintCurrentGlow(x, y, w)
	local tNature = Aeris.Stats:GetNature(GetData().nature)
	if not tNature then return end

	local tOrder = GetConfig().StatOrder
	local iRow, iCol
	for i, sStat in ipairs(tOrder) do
		if sStat == tNature.up then iRow = i end
		if sStat == tNature.down then iCol = i end
	end
	if not iRow or not iCol then return end

	local L = GRID_LAYOUT
	local iCellW = (w - L.labelW - L.gap * 4) / 5
	local iX = x + L.labelW + (iCol - 1) * (iCellW + L.gap)
	local iY = y + L.rowsY + (iRow - 1) * (L.cellH + L.gap)
	local flPulse = (math.sin(RealTime() * 3) + 1) / 2
	local iGrow = RY(2) + flPulse * RY(3)

	RNDX.DrawOutlined(RY(14) + iGrow, iX - iGrow, iY - iGrow, iCellW + iGrow * 2, L.cellH + iGrow * 2,
		ColorAlpha(C.green, 255 * (0.25 + 0.35 * (1 - flPulse))), RY(2))
end

local function CreateNatureCard(vRoot, iX, iY, iW, iH, flDelay)
	local iPad = RY(28)
	local vCard = S.CreateCard(vRoot, iX, iY, iW, iH, flDelay)

	vCard.PaintContent = function(self, w, h)
		S.PaintCardHeader("icons/leaf", cGreenSoft, C.green, "Nature", "Influence légèrement les stats")
		PaintCurrentNature(iPad, RY(111), w - iPad * 2, RY(95))
		S.PaintNatureGrid(self, iPad, RY(226), w - iPad * 2, GRID_LAYOUT)
		PaintCurrentGlow(iPad, RY(226), w - iPad * 2)

		draw.SimpleText("POUR CHANGER DE NATURE", UI.Font(12, "Bold"), iPad, h - iPad - RY(44), C.muted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Boutique › Rerolls", UI.Font(18, "Bold"), iPad, h - iPad - RY(26), C.ink,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local vButton = UI.CreateButton(vCard, {
		text = "Ouvrir la boutique",
		style = "secondary",
		font = 16,
		onClick = function()
			Aeris.Shop:OpenShop("rerolls")
		end
	})
	vButton:SetPos(iW - iPad - vButton:GetWide(), iH - iPad - vButton:GetTall())
end


local function PaintRadar(iCX, iCY, flRadius, flIntro)
	local GetRadarPoint = S.GetRadarPoint
	local tOrder = GetConfig().StatOrder
	local iCount = #tOrder
	local fName, fValue = UI.Font(13, "Bold"), UI.Font(20, "Bold")
	local tValue = {}

	for iLevel, flScale in ipairs(RADAR_LEVELS) do
		local tRing = {}
		for i = 1, iCount do
			local px, py = GetRadarPoint(iCX, iCY, i, iCount, flRadius * flScale)
			tRing[i] = {x = px, y = py}
		end

		if iLevel == 1 then
			S.DrawPolygonFan(iCX, iCY, tRing, cRadarFill)
		end
		surface.SetDrawColor(C.border)
		surface.DrawPolyOutlined(tRing, RY(1.5))
	end

	for i, sStat in ipairs(tOrder) do
		local flRatio = math.Clamp(GetStatBonus(sStat) / GetStatBonusMax(sStat), 0, 1) * flIntro
		local flDist = flRadius * (RADAR_VALUE_MARGIN + flRatio * (1 - RADAR_VALUE_MARGIN))
		local px, py = GetRadarPoint(iCX, iCY, i, iCount, flDist)
		local ox, oy = GetRadarPoint(iCX, iCY, i, iCount, flRadius)

		tValue[i] = {x = px, y = py}
		surface.SetDrawColor(C.border)
		surface.DrawLine(iCX, iCY, ox, oy)
	end

	S.DrawPolygonFan(iCX, iCY, tValue, cBrandSoft)
	surface.SetDrawColor(C.brandStrong)
	surface.DrawPolyOutlined(tValue, RY(2))

	for i, sStat in ipairs(tOrder) do
		local lx, ly = GetRadarPoint(iCX, iCY, i, iCount, flRadius + RY(38))
		local iDot = RY(14) * flIntro

		RNDX.DrawCircle(tValue[i].x, tValue[i].y, iDot, color_white)
		RNDX.DrawCircle(tValue[i].x, tValue[i].y, iDot * 0.65, S.Colors[sStat])
		draw.SimpleText(S.Names[sStat], fName, lx, ly, C.textSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(FormatBonus(GetStatBonus(sStat)), fValue, lx, ly - RY(2), C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

local function PaintBonusBars(vPanel, x, y, w, tHover)
	local iRowH, iGap = RY(33), RY(6)
	local fText = UI.Font(14, "SemiBold")

	for i, sStat in ipairs(GetConfig().StatOrder) do
		local iY = y + (i - 1) * (iRowH + iGap)
		local iCY = iY + iRowH / 2
		local flBonus = GetStatBonus(sStat)
		local flFill = math.Clamp(flBonus / GetStatBonusMax(sStat), 0, 1)
		local sValue = FormatBonus(flBonus)
		local iBarX = x + RY(14) + RY(10) + RY(12) + RY(70) + RY(12)
		local iBarW = x + w - RY(14) - RY(54) - iBarX

		tHover[sStat] = Approach(tHover[sStat], IsHoveringRect(vPanel, x, iY, w, iRowH))
		local iLift = tHover[sStat] * RY(4)

		RNDX.Draw(RY(14), x, iY, w, iRowH, C.surface)
		if tHover[sStat] > 0.01 then
			RNDX.Draw(RY(14), x, iY, w, iRowH, ColorAlpha(C.brandStrong, 255 * 0.08 * tHover[sStat]))
		end

		RNDX.DrawCircle(x + RY(19) + iLift, iCY, RY(10) + tHover[sStat] * RY(3), S.Colors[sStat])
		draw.SimpleText(S.Names[sStat], fText, x + RY(36) + iLift, iCY, C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		RNDX.Draw(RY(4), iBarX, iCY - RY(4), iBarW, RY(8), color_white)
		if flFill > 0.005 then
			RNDX.Draw(RY(4), iBarX, iCY - RY(4), math.max(RY(8), iBarW * flFill), RY(8), S.Colors[sStat])
		end
		draw.SimpleText(sValue, fText, x + w - RY(14), iCY, C.ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function CreatePreviewCard(vRoot, iX, iY, iW, iH, flDelay)
	local iPad = RY(28)
	local vCard = S.CreateCard(vRoot, iX, iY, iW, iH, flDelay)
	local flOpened = RealTime() + flDelay
	local tHover = {}

	vCard.PaintContent = function(self, w, h)
		S.PaintCardHeader("icons/dice", C.surface, C.brandStrong, "Aperçu", "Bonus final : IV × EV × nature")

		local flIntro = UI.EaseOutBack(math.Clamp((RealTime() - flOpened) / RADAR_INTRO, 0, 1))
		PaintRadar(w / 2, RY(304), RY(120), flIntro)
		PaintBonusBars(self, iPad, RY(520), w - iPad * 2, tHover)
	end
end


local function PaintBigValue(iRight, iCenterY, sValue, cValue, sPill)
	local fValue, fPill = UI.Font(40, "Bold"), UI.Font(13, "Bold")
	local iPillW = Draw.Pill(RNDX, sPill, fPill, iRight, iCenterY - RY(15), RY(12), RY(6), C.brand, color_white,
		TEXT_ALIGN_RIGHT)

	draw.SimpleText(sValue, fValue, iRight - iPillW - RY(10), iCenterY, cValue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function PaintStatRow(x, y, w, h, sStat, flHover, flFlash)
	local iCY = y + h / 2

	RNDX.Draw(RY(14), x, y, w, h, C.surface)
	if flHover > 0.01 then
		RNDX.Draw(RY(14), x, y, w, h, ColorAlpha(C.brandStrong, 255 * 0.06 * flHover))
	end
	if flFlash > 0 then
		RNDX.Draw(RY(14), x, y, w, h, ColorAlpha(S.Colors[sStat], 255 * 0.25 * flFlash))
	end

	RNDX.DrawCircle(x + RY(25), iCY, RY(10) + flHover * RY(3), S.Colors[sStat])
	draw.SimpleText(S.Names[sStat], UI.Font(17, "SemiBold"), x + RY(42) + flHover * RY(4), iCY, C.ink,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintStatBar(x, iCY, w, flFill, cColor)
	RNDX.Draw(RY(4), x, iCY - RY(4), w, RY(8), color_white)
	if flFill > 0.005 then
		RNDX.Draw(RY(4), x, iCY - RY(4), math.max(RY(8), w * flFill), RY(8), cColor)
	end
end

local function PaintTotalBox(x, y, w, h, iValue, sSuffix, sEyebrow, flFill)
	local fValue = UI.Font(30, "Bold")
	local iPadX = RY(20)
	local iBaseY = y + RY(14) + draw.GetFontHeight(fValue)

	RNDX.Draw(RY(16), x, y, w, h, C.surface)
	draw.SimpleText(iValue, fValue, x + iPadX, y + RY(10), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(sSuffix, UI.Font(16, "Bold"), x + iPadX + Argon:GetTextWidth(iValue, fValue) + RY(4),
		iBaseY - RY(10), C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sEyebrow, UI.Font(13, "Bold"), x + w - iPadX, iBaseY - RY(10), C.muted,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

	local iBarY = y + h - RY(14) - RY(12)
	RNDX.Draw(RY(6), x + iPadX, iBarY, w - iPadX * 2, RY(12), color_white)
	if flFill > 0.005 then
		RNDX.Draw(RY(6), x + iPadX, iBarY, math.max(RY(12), (w - iPadX * 2) * flFill), RY(12), C.brand)
	end
end

local function PaintFooterNote(x, y, sTitle, sSub)
	draw.SimpleText(sTitle, UI.Font(18, "Bold"), x, y, C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	draw.SimpleText(sSub, UI.Font(13, "Bold"), x, y + RY(24), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function GetIVPotential()
	local flTotal, iMax = 0, 0

	for _, sStat in ipairs(GetConfig().StatOrder) do
		flTotal = flTotal + S.GetDisplayIV(sStat)
		iMax = iMax + GetIVMax(sStat)
	end

	return flTotal, iMax
end

local function BuildIVTab(vTab, w, h)
	local iPad = RY(28)
	local tHover = {}
	local iRowH, iRowGap = RY(60), RY(14)
	local iBoxH = RY(88)
	local iFooterY = h - iPad - RY(52)
	local iBoxY = iFooterY - RY(16) - iBoxH

	vTab.Paint = function(self, tw)
		local flTotal, iMax = GetIVPotential()
		local flRatio = iMax > 0 and flTotal / iMax or 0
		S.PaintCardHeader("icons/dice", C.surface, C.brandStrong, "Valeurs individuelles",
			"Fixées à la naissance · lecture seule")
		PaintBigValue(tw - iPad, iPad + RY(30), math.Round(flRatio * 100) .. " %", C.green,
			"RANG " .. S.GetIVRank(flRatio))

		for i, sStat in ipairs(GetConfig().StatOrder) do
			local iY = RY(110) + (i - 1) * (iRowH + iRowGap)
			local iMaxIV = GetIVMax(sStat)
			local flIV = S.GetDisplayIV(sStat)
			local iIV = math.Round(flIV)
			local iBarX = iPad + RY(144)

			tHover[sStat] = Approach(tHover[sStat], IsHoveringRect(self, iPad, iY, tw - iPad * 2, iRowH))
			PaintStatRow(iPad, iY, tw - iPad * 2, iRowH, sStat, tHover[sStat], 0)
			PaintStatBar(iBarX, iY + iRowH / 2, tw - iPad - RY(84) - iBarX, flIV / iMaxIV, S.Colors[sStat])
			draw.SimpleText(iIV .. " / " .. iMaxIV, UI.Font(17, "Bold"), tw - iPad - RY(20), iY + iRowH / 2,
				iIV >= iMaxIV and C.green or C.ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		PaintTotalBox(iPad, iBoxY, tw - iPad * 2, iBoxH, math.Round(flTotal), " / " .. iMax .. " points d’IV",
			"POTENTIEL GÉNÉTIQUE", flRatio)
		PaintFooterNote(iPad, iFooterY + RY(4), "Les IV ne se modifient pas ici", "Relance-les dans Boutique › Rerolls")
	end

	local vButton = UI.CreateButton(vTab, {
		text = "Reroll en boutique",
		style = "secondary",
		font = 16,
		onClick = function()
			Aeris.Shop:OpenShop("rerolls")
		end
	})
	vButton:SetPos(w - iPad - vButton:GetWide(), iFooterY)
end

local function GetEVRoom(sStat)
	local tData = GetData()
	local CFG = GetConfig()
	local iCurrent = tData.evs and tData.evs[sStat] or 0
	local iStatRoom = GetEVMax(sStat) - iCurrent
	local iTotalRoom = (CFG.EVTotalMax or 630) - Aeris.Stats:GetTotalEV(tData.evs)
	local iCost = math.max(1, CFG.Costs and CFG.Costs.upgrade_ev or 1)
	local iPointsRoom = math.floor((tData.ev_points or 0) / iCost)

	return math.max(0, math.min(iStatRoom, iTotalRoom, iPointsRoom))
end

local function CreateStepButton(vParent, sLabel, iDir, fnStep)
	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetSize(RY(32), RY(32))
	vButton.Hover = 0
	vButton.Paint = function(self, w, h)
		self.Hover = Approach(self.Hover, self:IsHovered())
		local flPress = self:IsDown() and 0.9 or 1
		local iS = w * flPress

		RNDX.Draw(RY(8), (w - iS) / 2, (h - iS) / 2, iS, iS, C.surface:Lerp(C.brandStrong, self.Hover))
		draw.SimpleText(sLabel, UI.Font(18, "Bold"), w / 2, h / 2, C.ink:Lerp(color_white, self.Hover),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	vButton.DoClick = function()
		fnStep(iDir * (input.IsShiftDown() and EV_STEP_FAST or 1))
	end

	return vButton
end

local function CreateEVRow(vTab, sStat, x, y, w, h, tState)
	local vRow = vTab:Add("DPanel")
	vRow:SetPos(x, y)
	vRow:SetSize(w, h)
	vRow.Hover = 0
	vRow.Amount = EV_STEP_DEFAULT
	vRow.Flash = 0

	local iButtonW = RY(104)
	local iQtyW, iQtyH = RY(116), RY(40)
	local iQtyX = w - RY(12) - iButtonW - RY(12) - iQtyW

	local function Step(iDelta)
		vRow.Amount = math.Clamp(vRow.Amount + iDelta, 1, math.max(1, GetEVRoom(sStat)))
	end

	vRow.Paint = function(self, rw, rh)
		local iMaxEV = GetEVMax(sStat)
		local flEV = S.GetDisplayEV(sStat)
		local iEV = math.Round(flEV)
		local fValue = UI.Font(17, "Bold")
		local iBarX = RY(144)
		local iValueR = iQtyX - RY(12)
		local iBarW = iValueR - Argon:GetTextWidth("000 / " .. iMaxEV, fValue) - RY(12) - iBarX

		self.Hover = Approach(self.Hover, self:IsHovered() or self:IsChildHovered())
		self.Flash = math.max(0, 1 - (RealTime() - (tState.flash[sStat] or 0)) / FLASH_DURATION)

		PaintStatRow(0, 0, rw, rh, sStat, self.Hover, UI.Ease(self.Flash))
		PaintStatBar(iBarX, rh / 2, iBarW, flEV / iMaxEV, S.Colors[sStat])
		draw.SimpleText(iEV .. " / " .. iMaxEV, fValue, iValueR, rh / 2, iEV >= iMaxEV and C.green or C.ink,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		RNDX.Draw(RY(12), iQtyX, rh / 2 - iQtyH / 2, iQtyW, iQtyH, color_white)
	end

	local fQty = UI.Font(16, "Bold")
	local vEntry = vRow:Add("DTextEntry")
	vEntry:SetPos(iQtyX + RY(38), h / 2 - RY(16))
	vEntry:SetSize(iQtyW - RY(76), RY(32))
	vEntry:SetNumeric(true)
	vEntry:SetFont(fQty)
	vEntry:SetTextColor(C.ink)
	vEntry:SetCursorColor(C.ink)
	vEntry:SetPaintBackground(false)
	vEntry.Paint = function(self, ew, eh)
		local iTW = Argon:GetTextWidth(self:GetText(), fQty)
		self:SetTextInset(math.max(RY(2), (ew - iTW) / 2), 0)
		self:DrawTextEntryText(self:GetTextColor(), self:GetHighlightColor(), self:GetCursorColor())
	end
	vEntry.OnChange = function(self)
		local iVal = tonumber(self:GetText())
		if iVal then vRow.Amount = math.max(1, math.floor(iVal)) end
	end
	vEntry.Think = function(self)
		if self:HasFocus() then return end
		local sShown = tostring(math.min(vRow.Amount, math.max(1, GetEVRoom(sStat))))
		if self:GetText() ~= sShown then self:SetText(sShown) end
	end

	vRow.OnMouseWheeled = function(_, iDelta)
		Step(iDelta)

		return true
	end

	local vMinus = CreateStepButton(vRow, "−", -1, Step)
	vMinus:SetPos(iQtyX + RY(4), h / 2 - RY(16))
	local vPlus = CreateStepButton(vRow, "+", 1, Step)
	vPlus:SetPos(iQtyX + iQtyW - RY(36), h / 2 - RY(16))

	local vAdd = UI.CreateButton(vRow, {
		text = "Ajouter",
		style = "primary",
		font = 16,
		w = iButtonW,
		x = w - RY(12) - iButtonW,
		y = h / 2 - RY(26),
		onClick = function()
			local iAmount = math.min(vRow.Amount, GetEVRoom(sStat))
			if iAmount < 1 then return end

			net.Start("Aeris.Stats:UpgradeEV")
			net.WriteString(sStat)
			net.WriteUInt(iAmount, 16)
			net.SendToServer()

			tState.flash[sStat] = RealTime()
		end
	})
	vAdd.Think = function(self)
		self:SetEnabled(GetEVRoom(sStat) > 0)
	end
end

local function BuildEVTab(vTab, w, h)
	local iPad = RY(28)
	local iRowH, iRowGap = RY(64), RY(8)
	local iBoxH = RY(88)
	local iFooterY = h - iPad - RY(52)
	local iBoxY = iFooterY - RY(16) - iBoxH
	local tState = {flash = {}, points = nil}
	local iTotalMax = GetConfig().EVTotalMax or 630

	vTab.Paint = function(self, tw)
		local iPoints = UI.CountTo(tState, "points", GetData().ev_points or 0)
		local flTotal = S.GetDisplayTotalEV()

		S.PaintCardHeader("icons/dice", C.surface, C.brandStrong, "Valeurs d’effort", "Investis tes points dans chaque stat")
		PaintBigValue(tw - iPad, iPad + RY(30), UI.FormatNumber(iPoints), C.brand, "POINTS DISPO")
		PaintTotalBox(iPad, iBoxY, tw - iPad * 2, iBoxH, math.Round(flTotal), " / " .. iTotalMax .. " EV utilisés",
			"TOTAL EV", flTotal / iTotalMax)

		local iMaxStat = GetEVMax(GetConfig().StatOrder[1])
		PaintFooterNote(iPad, iFooterY + RY(4), "1 point = 1 EV",
			"Max " .. iMaxStat .. " par stat · " .. iTotalMax .. " au total")
	end

	for i, sStat in ipairs(GetConfig().StatOrder) do
		CreateEVRow(vTab, sStat, iPad, RY(106) + (i - 1) * (iRowH + iRowGap), w - iPad * 2, iRowH, tState)
	end

	local vButton = UI.CreateButton(vTab, {
		text = "Reset EV en boutique",
		style = "secondary",
		font = 16,
		onClick = function()
			Aeris.Shop:OpenShop("reset")
		end
	})
	vButton:SetPos(w - iPad - vButton:GetWide(), iFooterY)
end

local TABS = {
	{id = "iv", label = "IV · Valeurs individuelles", build = BuildIVTab},
	{id = "ev", label = "EV · Valeurs d’effort", build = BuildEVTab}
}

local function CreateDetailCard(vRoot, iX, iY, iW, iH, flDelay)
	local iPad = RY(28)
	local vCard = S.CreateCard(vRoot, iX, iY, iW, iH, flDelay)
	local iTabsH = RY(56)
	local iTabsW = iW - iPad * 2
	local iSegW = (iTabsW - RY(6) * 3) / #TABS
	local iContentY = iPad + iTabsH + RY(14) - iPad

	vCard.ActiveIndex = 1
	vCard.SliderX = 0
	vCard.Segments = {}

	local function OpenTab(iIndex, iDirection)
		vCard.ActiveIndex = iIndex

		local vOld = vCard.vTab
		if IsValid(vOld) then
			vOld:SetMouseInputEnabled(false)
			vOld:MoveTo(-TAB_SLIDE * iDirection, iContentY, TAB_DURATION, 0, 0.4)
			vOld:AlphaTo(0, TAB_DURATION * 0.7, 0, function()
				if IsValid(vOld) then vOld:Remove() end
			end)
		end

		local iTabH = iH - iContentY
		local vTab = vCard:Add("DPanel")
		vTab:SetSize(iW, iTabH)
		vTab:SetPos(TAB_SLIDE * iDirection, iContentY)
		vTab:SetAlpha(iDirection == 0 and 255 or 0)
		vTab:MoveTo(0, iContentY, TAB_DURATION, 0, 0.4)
		vTab:AlphaTo(255, TAB_DURATION)
		vCard.vTab = vTab

		TABS[iIndex].build(vTab, iW, iTabH)

		for _, vSegment in ipairs(vCard.Segments) do
			vSegment:MoveToFront()
		end
	end

	vCard.PaintContent = function(self, w, h)
		local flTarget = (self.ActiveIndex - 1) * (iSegW + RY(6))
		self.SliderX = UI.Approach(self.SliderX, flTarget, TAB_SPEED)

		RNDX.Draw(RY(30), iPad, iPad, iTabsW, iTabsH, C.surface)
		RNDX.Draw(RY(24), iPad + RY(6) + self.SliderX, iPad + RY(6), iSegW, iTabsH - RY(12), C.brand)

		for i, tTab in ipairs(TABS) do
			local iSegX = iPad + RY(6) + (i - 1) * (iSegW + RY(6))
			local flActive = 1 - math.Clamp(math.abs(self.SliderX - (i - 1) * (iSegW + RY(6))) / iSegW, 0, 1)
			draw.SimpleText(tTab.label, UI.Font(17, "Bold"), iSegX + iSegW / 2, iPad + iTabsH / 2,
				C.textSoft:Lerp(color_white, flActive), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	for i in ipairs(TABS) do
		local vSegment = vCard:Add("Aeris:Button")
		vSegment:SetText("")
		vSegment:SetPos(iPad + RY(6) + (i - 1) * (iSegW + RY(6)), iPad + RY(6))
		vSegment:SetSize(iSegW, iTabsH - RY(12))
		vSegment.Hover = 0
		vSegment.Paint = function(self, w, h)
			self.Hover = Approach(self.Hover, self:IsHovered() and vCard.ActiveIndex ~= i)
			if self.Hover > 0.01 then
				RNDX.Draw(RY(24), 0, 0, w, h, ColorAlpha(C.brandStrong, 255 * 0.08 * self.Hover))
			end
		end
		vSegment.DoClick = function()
			if vCard.ActiveIndex == i then return end

			OpenTab(i, i > vCard.ActiveIndex and 1 or -1)
		end
		vCard.Segments[i] = vSegment
	end

	OpenTab(1, 0)
end


local function CreateStatsInterface(vContent)
	if not Argon or not Argon.RNDX then return end

	RefreshLayout()
	S.ResetDisplay()

	local bPokemon = UI.PlayerIsPokemon()
	local vRoot = vContent:Add("DPanel")
	vRoot:SetSize(vContent:GetSize())
	vRoot:SetPaintBackground(false)
	vRoot.Think = S.UpdateDisplay

	CreateHeader(vRoot, bPokemon)

	local iX, iY, iW, iH = UI.ContentRect()
	local iGap, iTop = RY(24), RY(112)
	local iNatureW, iPreviewW = RY(560), RY(520)
	local iDetailW = iW - iNatureW - iPreviewW - iGap * 2
	local iCardY, iCardH = iY + iTop, iH - iTop

	CreateNatureCard(vRoot, iX, iCardY, iNatureW, iCardH, 0.06)
	CreatePreviewCard(vRoot, iX + iNatureW + iGap, iCardY, iPreviewW, iCardH, 0.12)
	CreateDetailCard(vRoot, iX + iNatureW + iPreviewW + iGap * 2, iCardY, iDetailW, iCardH, 0.18)

	if not bPokemon then
		UI.CreateReservedOverlay(vRoot, "Cette interface est disponible seulement pour les Pokémon. "
			.. "Incarne un Pokémon pour consulter sa nature, ses IV et répartir ses EV.", function()
			if IsValid(Aeris.vMainFrame) then Aeris.vMainFrame:Remove() end
		end)
	end
end

Aeris.tMainFrameTabs = Aeris.tMainFrameTabs or {}
Aeris.tMainFrameTabs["stats"] = {
	name = "Statistiques",
	icon = "aeris/shop_v2/icons/chart.png",
	func = CreateStatsInterface,
	order = 3
}

hook.Add("PlayerButtonDown", "Aeris.Stats:OpenMenu", function(pPlayer, iButton)
	if pPlayer ~= LocalPlayer() then return end
	if string.upper(input.GetKeyName(iButton)) ~= Aeris.Bind:GetBindValue("aeris_stats_menu_key") then return end
	if pPlayer:GetCharacterType() ~= "pokemon" then return end

	Aeris:OpenMainFrame("stats")
end)

