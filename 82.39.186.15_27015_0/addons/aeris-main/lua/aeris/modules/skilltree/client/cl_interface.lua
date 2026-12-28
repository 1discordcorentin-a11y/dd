-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/skilltree/client/cl_interface.lua
local UI = Aeris.Shop.UI
local RNDX = UI.RNDX
local Draw = UI.Draw
local C = UI.Colors

local MAX_SLOTS = 4
local NODE_COUNT = 8
local NODE_W = 176
local CANVAS_W = 1104
local HOVER_SPEED = 12
local TAB_SPEED = 14
local BADGE_SPEED = 9
local ENTER_STAGGER = 0.08
local LINK_SAMPLES = 40
local DOT_GAP = 10
local PULSE_SPEED = 4
local FLASH_DURATION = 0.6
local DETAIL_FADE = 0.25
local DISC_POP = 0.4
local BREATH_SPEED = 0.6
local PREVIEW_TYPE = "fire"
local PREVIEW_LEVEL = 5
local DRAG_NAME = "Aeris:Skilltree:Attack"
local RESERVED_TEXT = "Cette interface est disponible seulement pour les Pokémon. "
	.. "Incarnez un Pokémon pour débloquer et assigner ses attaques."
local TIP_TEXT = "Astuce · glissez un nœud sur un emplacement, ou faites un clic droit pour l'équiper."

local NODE_LAYOUT = {
	{22, 300, 0}, {317, 100, 1}, {317, 300, 1}, {317, 500, 1},
	{612, 100, 2}, {612, 300, 2}, {612, 500, 2}, {907, 300, 3}
}
local NODE_LINKS = {{1, 2}, {1, 3}, {1, 4}, {2, 5}, {3, 6}, {4, 7}, {5, 8}, {6, 8}, {7, 8}}

local DAMAGE_KEYS = {"Damage", "ExplosionDamage", "TickDamage", "DPS"}
local DURATION_KEYS = {"Duration", "AttackDuration", "ChargeDuration", "StunDuration"}
local UPPER_ACCENTS = {["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["à"] = "À", ["ç"] = "Ç", ["ô"] = "Ô"}

local cInk8 = ColorAlpha(C.ink, 255 * 0.08)
local cLockedBg = ColorAlpha(color_white, 255 * 0.55)
local cDisabledDisc = Color(138, 155, 176)
local cDisabledIcon = Color(255, 255, 255, 255 * 0.75)
local cGreenSoft = ColorAlpha(C.green, 255 * 0.16)
local cBrandSoft = ColorAlpha(C.brand, 255 * 0.12)
local cBrandDash = ColorAlpha(C.brand, 255 * 0.6)
local cMutedLink = ColorAlpha(C.muted, 255 * 0.6)
local cShadowFloat = Color(0, 0, 0, 255 * 0.3)
local cWatermark = Color(255, 255, 255, 255 * 0.12)
local cCountActive = Color(255, 255, 255, 255 * 0.85)

local tTypeColors = {}

local function GetTypeColors(sType)
	if tTypeColors[sType] then return tTypeColors[sType] end

	local tType = Aeris.Config.PokemonTypes[sType] or {}
	local cBase = tType.color1 or C.muted
	local sName = tType.name or sType or "?"
	local tColors = {
		base = cBase,
		light = cBase:Lerp(color_white, 0.35),
		dark = cBase:Lerp(color_black, 0.4),
		soft = ColorAlpha(cBase, 255 * 0.16),
		name = sName,
		upper = (string.upper(sName):gsub("\195[\128-\191]", UPPER_ACCENTS))
	}
	tTypeColors[sType] = tColors

	return tColors
end


local function FormatValue(nValue)
	if nValue == math.floor(nValue) then return tostring(nValue) end

	return string.format("%.1f", nValue)
end

local function FindStat(tAttack, tKeys)
	for _, sKey in ipairs(tKeys) do
		if isnumber(tAttack[sKey]) then return tAttack[sKey] end
	end
end

local function GetAttackStats(tAttack)
	local nDamage = FindStat(tAttack, DAMAGE_KEYS)
	local nCooldown = isnumber(tAttack.Cooldown) and tAttack.Cooldown or nil
	local nDuration = FindStat(tAttack, DURATION_KEYS)

	return {
		{"DÉGÂTS", nDamage and FormatValue(nDamage) or "—"},
		{"RECHARGE", nCooldown and FormatValue(nCooldown) .. " s" or "—"},
		{"DURÉE", nDuration and FormatValue(nDuration) .. " s" or "—"}
	}
end

local function GetAttackSummary(tAttack)
	local tParts = {}
	local nDamage = FindStat(tAttack, DAMAGE_KEYS)
	if nDamage then tParts[#tParts + 1] = "Dégâts " .. FormatValue(nDamage) end
	if isnumber(tAttack.Cooldown) then tParts[#tParts + 1] = "Recharge " .. FormatValue(tAttack.Cooldown) .. " s" end

	return table.concat(tParts, " · ")
end

local function GetSlot(tState, sId)
	for i = 1, MAX_SLOTS do
		if tState.loadout[i] == sId then return i end
	end
end

local function CountEquipped(tState)
	local iCount = 0
	for i = 1, MAX_SLOTS do
		if tState.loadout[i] then iCount = iCount + 1 end
	end

	return iCount
end

local function CountUnlocked(tNodes)
	local iCount = 0
	for i = 1, NODE_COUNT do
		if tNodes[i] and tNodes[i].unlocked then iCount = iCount + 1 end
	end

	return iCount
end

local function BuildTypeNodes(tState, sType, iLevelMultiplier)
	local tNodes = {}
	local tSkills = Aeris.Skilltree.Config.Skills[sType] or {}

	for i = 1, math.min(#tSkills, NODE_COUNT) do
		local tAttack = Aeris.Fight.Attacks[tSkills[i].id]
		if not tAttack then continue end

		local iNeeded = tSkills[i].level_needed * iLevelMultiplier
		tNodes[i] = {attack = tAttack, level = iNeeded, unlocked = tState.level >= iNeeded, isNew = tSkills[i].is_new}
		tState.nodesById[tAttack.ID] = tNodes[i]
	end

	return tNodes
end

local function ReadSyncedLoadout(tState)
	local tSynced = LocalPlayer().AerisSkilltreeLoadout or {}
	tState.synced = tSynced

	for i = 1, MAX_SLOTS do
		local sId = tSynced[i]
		tState.loadout[i] = (sId and sId ~= "" and Aeris.Fight.Attacks[sId]) and sId or nil
	end
end

local function BuildState(bPreview)
	local pLocal = LocalPlayer()
	local tPokemon = not bPreview and pLocal:GetCharacterPokemon() or nil
	local tTypes = {PREVIEW_TYPE}
	if tPokemon then
		tTypes = istable(tPokemon.type) and tPokemon.type or {tPokemon.type}
	end

	local tState = {
		preview = tPokemon == nil,
		types = tTypes,
		typeIndex = 1,
		level = tPokemon and pLocal:GetAerisPokemonLevel() or PREVIEW_LEVEL,
		pokemonId = tPokemon and tPokemon.id,
		pokemonName = tPokemon and tPokemon.name,
		loadout = {},
		flash = {},
		nodes = {},
		nodesById = {}
	}

	local iDualMultiplier = Aeris.Skilltree.Config.DualTypeLevelMultiplier or 2
	for i, sType in ipairs(tTypes) do
		tState.nodes[sType] = BuildTypeNodes(tState, sType, i == 1 and 1 or iDualMultiplier)
	end

	local tFirst = tState.nodes[tTypes[1]][1]
	if tState.preview then
		tState.loadout[1] = tFirst and tFirst.attack.ID
	else
		ReadSyncedLoadout(tState)
	end
	tState.selected = tState.loadout[1] or (tFirst and tFirst.attack.ID)

	return tState
end

local function SaveLoadout(tState)
	if tState.preview then return end

	timer.Create("Aeris.Skilltree:SaveLoadout", 0.3, 1, function()
		local tToSend = {}
		for i = 1, MAX_SLOTS do
			tToSend[i] = tState.loadout[i] or ""
		end
		Aeris.Skilltree:SendLoadout(tToSend)
	end)
end

local function SelectAttack(tState, sId)
	if tState.selected == sId then return end

	tState.selected = sId
	if tState.OnSelect then tState.OnSelect() end
end

local function SetSlot(tState, iSlot, sId)
	local tNode = tState.nodesById[sId]
	if not tNode or not tNode.unlocked then return end

	local iOld = GetSlot(tState, sId)
	if iOld then
		tState.loadout[iOld] = tState.loadout[iSlot]
		tState.flash[iOld] = RealTime()
	end

	tState.loadout[iSlot] = sId
	tState.flash[iSlot] = RealTime()
	SaveLoadout(tState)
end

local function EquipAttack(tState, sId)
	if GetSlot(tState, sId) then return end

	for i = 1, MAX_SLOTS do
		if not tState.loadout[i] then
			SetSlot(tState, i, sId)
			return
		end
	end
end

local function UnequipSlot(tState, iSlot)
	if not tState.loadout[iSlot] then return end

	tState.loadout[iSlot] = nil
	tState.flash[iSlot] = RealTime()
	SaveLoadout(tState)
end


local function DrawDisc(cx, cy, iSize, iBorder, tColors, mIcon, iIcon, bDisabled)
	if iSize < 1 then return end

	RNDX.DrawCircle(cx, cy, iSize, color_white)

	local iInner = iSize - iBorder * 2
	if bDisabled then
		RNDX.DrawCircle(cx, cy, iInner, cDisabledDisc)
	else
		Draw.VerticalGradient(RNDX, iInner / 2, cx - iInner / 2, cy - iInner / 2, iInner, iInner, tColors.light, tColors.base,
			RNDX.SHAPE_CIRCLE)
	end

	if mIcon then
		RNDX.DrawMaterial(0, cx - iIcon / 2, cy - iIcon / 2, iIcon, iIcon, bDisabled and cDisabledIcon or color_white, mIcon)
	end
end

local function DrawDiscShadow(cx, cy, iSize)
	Draw.Shadow(RNDX, iSize / 2, cx - iSize / 2, cy - iSize / 2, iSize, iSize, C.shadowCard, RY(4), RY(4))
end

local function DrawStatusPill(sText, cx, y, cBg, cText, mIcon)
	local sFont = UI.Font(13, "Bold")
	local iIcon = mIcon and RY(12) or 0
	local iGap = mIcon and RY(4) or 0
	local iPadX = RY(10)
	local iW = Argon:GetTextWidth(sText, sFont) + iIcon + iGap + iPadX * 2
	local iH = draw.GetFontHeight(sFont) + RY(6)
	local x = cx - iW / 2

	RNDX.Draw(iH / 2, x, y, iW, iH, cBg)
	if mIcon then
		RNDX.DrawMaterial(0, x + iPadX, y + iH / 2 - iIcon / 2, iIcon, iIcon, cText, mIcon)
	end
	draw.SimpleText(sText, sFont, x + iPadX + iIcon + iGap, y + iH / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return iH
end

local function GetTypePillHeight(bSmall)
	return draw.GetFontHeight(UI.Font(13, "Bold")) + (bSmall and RY(8) or RY(14))
end

local function DrawTypePill(sType, x, cy, iAlignX, bSmall)
	local tColors = GetTypeColors(sType)
	local sFont = UI.Font(13, "Bold")
	local iPadX = bSmall and RY(10) or RY(14)
	local iDot, iGap = RY(10), RY(8)
	local iW = iPadX * 2 + iDot + iGap + Argon:GetTextWidth(tColors.upper, sFont)
	local iH = GetTypePillHeight(bSmall)
	if iAlignX == TEXT_ALIGN_RIGHT then x = x - iW end

	RNDX.Draw(iH / 2, x, cy - iH / 2, iW, iH, tColors.soft)
	RNDX.DrawCircle(x + iPadX + iDot / 2, cy, iDot, tColors.base)
	draw.SimpleText(tColors.upper, sFont, x + iPadX + iDot + iGap, cy, tColors.dark, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return iW
end

local function DrawKeyBadge(cx, cy, iSize, sText, cColor)
	if iSize < 1 then return end

	RNDX.DrawCircle(cx, cy, iSize, color_white)
	RNDX.DrawCircle(cx, cy, iSize - RY(6), cColor)
	draw.SimpleText(sText, UI.Font(18, "Bold"), cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawCardHeader(cTop, cBottom, mIcon, sTitle, sSubtitle)
	local iPad, iSize, iIcon = RY(28), RY(60), RY(36)
	Draw.VerticalGradient(RNDX, RY(16), iPad, iPad, iSize, iSize, cTop, cBottom)
	RNDX.DrawMaterial(0, iPad + (iSize - iIcon) / 2, iPad + (iSize - iIcon) / 2, iIcon, iIcon, color_white, mIcon)

	local iTextX = iPad + iSize + RY(16)
	draw.SimpleText(sTitle, UI.Font(22, "Bold"), iTextX, iPad + RY(31), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sSubtitle, UI.Font(14, "SemiBold"), iTextX, iPad + RY(31), C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end


local function BuildLinkPath(x1, y1, x2, y2)
	local tPoints = {}
	local flHalf = (x2 - x1) / 2
	local flDist = 0
	local flPrevX, flPrevY

	for i = 0, LINK_SAMPLES do
		local t = i / LINK_SAMPLES
		local u = 1 - t
		local a, b, c, d = u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t
		local x = a * x1 + b * (x1 + flHalf) + c * (x2 - flHalf) + d * x2
		local y = (a + b) * y1 + (c + d) * y2

		if flPrevX then
			flDist = flDist + math.sqrt((x - flPrevX) ^ 2 + (y - flPrevY) ^ 2)
		end
		tPoints[#tPoints + 1] = {x = x, y = y, d = flDist}
		flPrevX, flPrevY = x, y
	end

	return tPoints, flDist
end

local function PointAt(tPoints, flDist, iStart)
	for i = iStart, #tPoints - 1 do
		local tA, tB = tPoints[i], tPoints[i + 1]
		if flDist <= tB.d then
			local flFrac = (flDist - tA.d) / math.max(tB.d - tA.d, 0.001)
			return tA.x + (tB.x - tA.x) * flFrac, tA.y + (tB.y - tA.y) * flFrac, i
		end
	end

	local tLast = tPoints[#tPoints]

	return tLast.x, tLast.y, #tPoints - 1
end

local function BuildSolidQuads(tPoints, iThick)
	local tQuads = {}
	local flHalf = iThick / 2

	for i = 1, #tPoints - 1 do
		local tA, tB = tPoints[i], tPoints[i + 1]
		local dx, dy = tB.x - tA.x, tB.y - tA.y
		local flLen = math.max(math.sqrt(dx * dx + dy * dy), 0.001)
		local ux, uy = dx / flLen * flHalf, dy / flLen * flHalf

		tQuads[i] = {
			d = tB.d,
			{x = tA.x - ux + uy, y = tA.y - uy - ux},
			{x = tB.x + ux + uy, y = tB.y + uy - ux},
			{x = tB.x + ux - uy, y = tB.y + uy + ux},
			{x = tA.x - ux - uy, y = tA.y - uy + ux}
		}
	end

	return tQuads
end

local function DrawSolidLink(tLink, flLimit, cColor)
	draw.NoTexture()
	surface.SetDrawColor(cColor)
	for _, tQuad in ipairs(tLink.quads) do
		if tQuad.d > flLimit then break end
		surface.DrawPoly(tQuad)
	end
end

local function DrawDottedLink(tLink, flLimit, flOffset, iGap, iDot, cColor)
	local iIndex = 1
	local flDist = flOffset % iGap
	local x, y

	while flDist <= flLimit do
		x, y, iIndex = PointAt(tLink.points, flDist, iIndex)
		RNDX.DrawCircle(x, y, iDot, cColor)
		flDist = flDist + iGap
	end
end

local function GetLinkStyle(tFrom, tTo)
	local bFrom = tFrom ~= nil and tFrom.unlocked
	if bFrom and tTo and tTo.unlocked then return "solid" end
	if bFrom then return "active" end

	return "idle"
end

local function PaintLinks(vCanvas, tColors)
	local iGap, iDot = RY(DOT_GAP), RY(4)

	for _, tLink in ipairs(vCanvas.Links) do
		if tLink.style == "solid" then
			DrawSolidLink(tLink, tLink.length, tColors.base)
		elseif tLink.style == "active" then
			DrawDottedLink(tLink, tLink.length, 0, iGap, iDot, tColors.base)
		else
			DrawDottedLink(tLink, tLink.length, 0, iGap, iDot, cMutedLink)
		end
	end
end


local function PaintNodeFrame(vNode, tNode, tColors, w, y, h, bSelected, iSlot)
	local iRadius = RY(22)

	if not tNode then
		Draw.Dashed(0, y, w, h, iRadius, RY(2), C.muted)
		return
	end

	if not tNode.unlocked then
		RNDX.Draw(iRadius, 0, y, w, h, cLockedBg)
		if bSelected then RNDX.DrawOutlined(iRadius, 0, y, w, h, tColors.base, RY(4)) end
		return
	end

	local iLift = vNode.Hover * RY(4)
	if bSelected then
		local flPulse = (math.sin(RealTime() * PULSE_SPEED) + 1) / 2
		local cGlow = ColorAlpha(tColors.base, 255 * (0.35 + 0.3 * flPulse))
		Draw.Shadow(RNDX, iRadius, 0, y, w, h, cGlow, RY(2), RY(14) + flPulse * RY(10))
	else
		Draw.Shadow(RNDX, iRadius, 0, y, w, h, iSlot and cShadowFloat or C.shadowCard, RY(4) + iLift, RY(4) + iLift * 2)
	end

	RNDX.Draw(iRadius, 0, y, w, h, color_white)

	local iBorder = bSelected and RY(4) or (iSlot and RY(3) or 0)
	if iBorder > 0 then
		RNDX.DrawOutlined(iRadius, 0, y, w, h, tColors.base, iBorder)
	elseif vNode.Hover > 0.01 then
		RNDX.DrawOutlined(iRadius, 0, y, w, h, ColorAlpha(tColors.base, 255 * 0.5 * vNode.Hover), RY(2))
	end
end

local function PaintNodePill(tNode, cx, y, tColors, bSelected, iSlot)
	if not tNode then return DrawStatusPill("BIENTÔT", cx, y, cInk8, C.muted) end
	if not tNode.unlocked then
		return DrawStatusPill("NIV. " .. tNode.level, cx, y, cInk8, C.textSoft, Argon:Material("aeris/skilltree/lock.png"))
	end
	if bSelected then return DrawStatusPill("SÉLECTIONNÉ", cx, y, tColors.base, color_white) end
	if iSlot then return DrawStatusPill("ÉQUIPÉ", cx, y, tColors.soft, tColors.dark) end

	return DrawStatusPill("DÉBLOQUÉ", cx, y, cGreenSoft, C.green)
end

local function CreateNode(vCanvas, tState, iIndex, tNode, tColors, iX, iCenterY, flDelay)
	local sName = tNode and tNode.attack.Name or (iIndex == NODE_COUNT and "Attaque ultime" or "Attaque à venir")
	local sFont = UI.Font(16, "Bold")
	local tLines = UI.WrapText(sName, sFont, RY(NODE_W - 24))
	local iLineH = draw.GetFontHeight(sFont)
	local iPillH = draw.GetFontHeight(UI.Font(13, "Bold")) + RY(6)
	local iNameY = RY(14 + 84 + 8)
	local iH = iNameY + #tLines * iLineH + RY(8) + iPillH + RY(14)
	local mIcon = tNode and Argon:Material(tNode.attack.Icon) or Argon:Material("aeris/skilltree_v2/unknown.png")

	local vNode = vCanvas:Add("Aeris:Button")
	vNode:SetText("")
	vNode:SetSize(RY(NODE_W), iH)
	vNode:SetPos(iX, iCenterY - iH / 2)
	vNode.Hover = 0
	vNode.Badge = 0
	vNode.AttackData = tNode and tNode.attack
	UI.AnimateIn(vNode, flDelay)

	vNode.Paint = function(self, w, h)
		local sId = tNode and tNode.attack.ID
		local bSelected = sId ~= nil and tState.selected == sId
		local iSlot = sId and GetSlot(tState, sId)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, HOVER_SPEED)
		self.Badge = UI.Approach(self.Badge, iSlot and 1 or 0, BADGE_SPEED)
		self.LastSlot = iSlot or self.LastSlot

		local old = DisableClipping(true)
		local y = -math.Round(self.Hover * RY(4))
		PaintNodeFrame(self, tNode, tColors, w, y, h, bSelected, iSlot)

		local bDisabled = not tNode or not tNode.unlocked
		local iDiscY = y + RY(14 + 42)
		local flBob = bSelected and math.sin(RealTime() * 3) * RY(2) or 0
		if not bDisabled then DrawDiscShadow(w / 2, iDiscY + flBob, RY(84)) end
		DrawDisc(w / 2, iDiscY + flBob, RY(84), RY(4), tColors, mIcon, tNode and RY(52) or RY(44), bDisabled)

		for i, sLine in ipairs(tLines) do
			draw.SimpleText(sLine, sFont, w / 2, y + iNameY + (i - 1) * iLineH, C.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
		PaintNodePill(tNode, w / 2, y + iNameY + #tLines * iLineH + RY(8), tColors, bSelected, iSlot)

		if tNode and tNode.isNew then DrawStatusPill("NOUVEAU", w / 2, y - iPillH / 2, C.brand, color_white) end
		if self.Badge > 0.01 and self.LastSlot then
			DrawKeyBadge(w - RY(19), y + RY(7), RY(34) * UI.EaseOutBack(self.Badge), self.LastSlot, tColors.base)
		end
		DisableClipping(old)
	end

	if not tNode then
		vNode:SetMouseInputEnabled(false)
		return vNode
	end

	vNode.DoClick = function()
		SelectAttack(tState, tNode.attack.ID)
	end

	if tNode.unlocked then
		vNode:Droppable(DRAG_NAME)
		vNode.DoRightClick = function()
			EquipAttack(tState, tNode.attack.ID)
			SelectAttack(tState, tNode.attack.ID)
		end
	end

	return vNode
end


local function PaintLegend(vCanvas, w, h, tColors, tNodes)
	local sFont, sBold = UI.Font(14, "SemiBold"), UI.Font(14, "Bold")
	local cy = h - RY(30)
	local x = RY(24)

	for _, tEntry in ipairs({{"Débloqué", C.green}, {"Équipé", tColors.base}, {"Verrouillé", C.muted}}) do
		RNDX.DrawCircle(x + RY(5), cy, RY(10), tEntry[2])
		draw.SimpleText(tEntry[1], sFont, x + RY(16), cy, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + RY(16) + Argon:GetTextWidth(tEntry[1], sFont) + RY(18)
	end

	local iUnlocked = CountUnlocked(tNodes)
	local iBarW, iBarH = RY(160), RY(10)
	local iBarX = w - RY(24) - iBarW
	vCanvas.Fill = UI.Approach(vCanvas.Fill, iUnlocked / NODE_COUNT, 4)

	RNDX.Draw(iBarH / 2, iBarX, cy - iBarH / 2, iBarW, iBarH, C.border)
	if vCanvas.Fill > 0.005 then
		RNDX.Draw(iBarH / 2, iBarX, cy - iBarH / 2, math.max(iBarH, iBarW * vCanvas.Fill), iBarH, tColors.base)
	end

	local sCount = string.format("%d / %d %s", iUnlocked, NODE_COUNT, iUnlocked > 1 and "débloquées" or "débloquée")
	draw.SimpleText(sCount, sBold, iBarX - RY(18), cy, C.ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function CreateCanvas(vCard, tState, x, y, w, h)
	local vCanvas = vCard:Add("DPanel")
	vCanvas:SetPos(x, y)
	vCanvas:SetSize(w, h)
	vCanvas.Nodes = {}
	vCanvas.Links = {}
	vCanvas.Fill = 0

	function vCanvas:Build(sType)
		for _, vNode in ipairs(self.Nodes) do vNode:Remove() end

		local tNodes = tState.nodes[sType]
		local tColors = GetTypeColors(sType)
		local iOffX = (w - RY(CANVAS_W)) / 2
		self.Type, self.Colors, self.Built = sType, tColors, RealTime()
		self.Nodes, self.Links = {}, {}

		for i, tPos in ipairs(NODE_LAYOUT) do
			self.Nodes[i] = CreateNode(self, tState, i, tNodes[i], tColors, iOffX + RY(tPos[1]), RY(tPos[2]),
				tPos[3] * ENTER_STAGGER)
		end

		for i, tPair in ipairs(NODE_LINKS) do
			local tFrom, tTo = NODE_LAYOUT[tPair[1]], NODE_LAYOUT[tPair[2]]
			local tPoints, flLength = BuildLinkPath(iOffX + RY(tFrom[1] + NODE_W), RY(tFrom[2]),
				iOffX + RY(tTo[1]), RY(tTo[2]))

			self.Links[i] = {
				points = tPoints,
				length = flLength,
				quads = BuildSolidQuads(tPoints, RY(4)),
				style = GetLinkStyle(tNodes[tPair[1]], tNodes[tPair[2]])
			}
		end
	end

	vCanvas.Paint = function(self, w, h)
		RNDX.Draw(RY(22), 0, 0, w, h, C.surface)
		PaintLinks(self, self.Colors)
		PaintLegend(self, w, h, self.Colors, tState.nodes[self.Type])
	end

	return vCanvas
end

local function CreateTypeTabs(vCard, tState, vCanvas, iRight, iCenterY)
	local sFont, sCountFont = UI.Font(18, "Bold"), UI.Font(13, "Bold")
	local iPad, iDot, iGap, iInset = RY(18), RY(10), RY(8), RY(6)
	local iSegH = draw.GetFontHeight(sFont) + RY(20)
	local tSegments, iTotalW = {}, iInset

	for i, sType in ipairs(tState.types) do
		local tColors = GetTypeColors(sType)
		local sCount = CountUnlocked(tState.nodes[sType]) .. "/" .. NODE_COUNT
		local iW = iPad * 2 + iDot + iGap * 2 + Argon:GetTextWidth(tColors.name, sFont)
			+ Argon:GetTextWidth(sCount, sCountFont)

		tSegments[i] = {type = sType, colors = tColors, count = sCount, x = iTotalW, w = iW}
		iTotalW = iTotalW + iW + iInset
	end

	local vTabs = vCard:Add("DPanel")
	vTabs:SetSize(iTotalW, iSegH + iInset * 2)
	vTabs:SetPos(iRight - iTotalW, iCenterY - vTabs:GetTall() / 2)
	vTabs.IndicatorX, vTabs.IndicatorW = tSegments[1].x, tSegments[1].w
	vTabs.Paint = function(self, w, h)
		local tActive = tSegments[tState.typeIndex]
		local flDelta = math.min(FrameTime() * TAB_SPEED, 1)
		self.IndicatorX = Lerp(flDelta, self.IndicatorX, tActive.x)
		self.IndicatorW = Lerp(flDelta, self.IndicatorW, tActive.w)

		RNDX.Draw(h / 2, 0, 0, w, h, C.surface)
		Draw.Shadow(RNDX, iSegH / 2, self.IndicatorX, iInset, self.IndicatorW, iSegH, C.shadowCard, RY(2), RY(4))
		RNDX.Draw(iSegH / 2, self.IndicatorX, iInset, self.IndicatorW, iSegH, tActive.colors.base)
	end

	for i, tSegment in ipairs(tSegments) do
		local vSegment = vTabs:Add("Aeris:Button")
		vSegment:SetText("")
		vSegment:SetPos(tSegment.x, iInset)
		vSegment:SetSize(tSegment.w, iSegH)
		vSegment.Active = i == 1 and 1 or 0
		vSegment.Hover = 0
		vSegment.Paint = function(self, w, h)
			self.Active = UI.Approach(self.Active, tState.typeIndex == i and 1 or 0, TAB_SPEED)
			self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, HOVER_SPEED)

			local cText = C.textSoft:Lerp(C.ink, self.Hover):Lerp(color_white, self.Active)
			local cCount = C.muted:Lerp(cCountActive, self.Active)
			local cDot = tSegment.colors.base:Lerp(color_white, self.Active)
			local iTextX = iPad + iDot + iGap

			RNDX.DrawCircle(iPad + iDot / 2, h / 2, iDot, cDot)
			draw.SimpleText(tSegment.colors.name, sFont, iTextX, h / 2, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(tSegment.count, sCountFont, w - iPad, h / 2, cCount, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		vSegment.ClickSound = "common_tab"
		vSegment.DoClick = function()
			if tState.typeIndex == i then return end

			tState.typeIndex = i
			vCanvas:Build(tSegment.type)
		end
	end
end

local function CreateTreeCard(vRoot, tState, x, y, w, h)
	local vCard = vRoot:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(w, h)
	vCard.Paint = function(self, w, h)
		local sType = tState.types[tState.typeIndex]
		local tColors = GetTypeColors(sType)

		UI.DrawCard(RNDX, 0, 0, w, h)
		DrawCardHeader(tColors.light, tColors.base, Argon:Material("aeris/skilltree/types/" .. sType .. ".png"),
			"Arbre de talents", NODE_COUNT .. " attaques par type · sélectionnez un nœud pour le détailler")

		if #tState.types == 1 then
			DrawTypePill(sType, w - RY(28), RY(58), TEXT_ALIGN_RIGHT)
		end
	end

	local vCanvas = CreateCanvas(vCard, tState, RY(28), RY(104), w - RY(56), h - RY(132))
	vCanvas:Build(tState.types[1])

	if #tState.types > 1 then
		CreateTypeTabs(vCard, tState, vCanvas, w - RY(28), RY(58))
	end

	UI.AnimateIn(vCard, 0.06)
end


local function PaintFilledSlot(vSlot, tState, tAttack, iSlot, w, h, flFlash)
	local tColors = GetTypeColors(tAttack.Type)
	local cy = h / 2
	local iDiscX = RY(14 + 34 + 16 + 32)
	local iTextX = iDiscX + RY(32 + 16)
	local flSlide = (1 - UI.Ease(1 - flFlash)) * RY(12)

	RNDX.Draw(RY(16), 0, 0, w, h, C.surface)
	if flFlash > 0 then
		RNDX.Draw(RY(16), 0, 0, w, h, ColorAlpha(tColors.base, 255 * 0.3 * flFlash))
	end

	if tState.selected == tAttack.ID then
		RNDX.DrawOutlined(RY(16), 0, 0, w, h, tColors.base, RY(2))
	elseif vSlot.Hover > 0.01 then
		RNDX.DrawOutlined(RY(16), 0, 0, w, h, ColorAlpha(tColors.base, 255 * 0.5 * vSlot.Hover), RY(2))
	end

	DrawKeyBadge(RY(14 + 17), cy, RY(34), iSlot, tColors.base)
	DrawDiscShadow(iDiscX - flSlide, cy, RY(64))
	DrawDisc(iDiscX - flSlide, cy, RY(64), RY(3), tColors, Argon:Material(tAttack.Icon), RY(40))
	draw.SimpleText(tAttack.Name, UI.Font(18, "Bold"), iTextX + flSlide, cy + RY(1), C.ink,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(GetAttackSummary(tAttack), UI.Font(14, "SemiBold"), iTextX + flSlide, cy + RY(1), C.textSoft,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function PaintEmptySlot(vSlot, iSlot, w, h, flFlash)
	local cy = h / 2
	local iDiscX = RY(14 + 34 + 16 + 32)
	local iTextX = iDiscX + RY(32 + 16)
	local bDragging = dragndrop.IsDragging()
	local cDash = cBrandDash

	if bDragging then
		local flPulse = (math.sin(RealTime() * 6 + iSlot) + 1) / 2
		cDash = ColorAlpha(C.brand, 255 * (0.6 + 0.4 * flPulse))
		RNDX.Draw(RY(16), 0, 0, w, h, ColorAlpha(C.brand, 255 * (0.04 + 0.08 * vSlot.Hover)))
	end
	if flFlash > 0 then
		RNDX.Draw(RY(16), 0, 0, w, h, ColorAlpha(C.brand, 255 * 0.15 * flFlash))
	end

	Draw.Dashed(0, 0, w, h, RY(16), RY(2), cDash)
	RNDX.DrawCircle(RY(14 + 17), cy, RY(34), cInk8)
	draw.SimpleText(iSlot, UI.Font(18, "Bold"), RY(14 + 17), cy, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	RNDX.DrawCircle(iDiscX, cy, RY(64) * (1 + 0.08 * vSlot.Hover), cBrandSoft)
	draw.SimpleText("+", UI.Font(22, "Bold"), iDiscX, cy, C.brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Emplacement libre", UI.Font(18, "Bold"), iTextX, cy + RY(1), C.textSoft,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText("Sélectionnez un nœud puis « Équiper »", UI.Font(14, "SemiBold"), iTextX, cy + RY(1), C.muted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function CreateRemoveButton(vSlot, tState, iSlot)
	local mClose = Argon:Material("aeris/shop_v2/icons/close.png")
	local iSize = RY(40)

	local vRemove = vSlot:Add("Aeris:Button")
	vRemove:SetText("")
	vRemove:SetSize(iSize, iSize)
	vRemove:SetPos(vSlot:GetWide() - RY(18) - iSize, vSlot:GetTall() / 2 - iSize / 2)
	vRemove.Hover = 0
	vRemove.Paint = function(self, w, h)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, HOVER_SPEED)

		local iIcon = RY(14)
		Draw.Shadow(RNDX, h / 2, 0, 0, w, h, C.shadowCard, RY(4), RY(4))
		RNDX.DrawCircle(w / 2, h / 2, w, color_white)
		surface.SetDrawColor(C.textSoft:Lerp(C.red, self.Hover))
		surface.SetMaterial(mClose)
		surface.DrawTexturedRectRotated(w / 2, h / 2, iIcon, iIcon, self.Hover * 90)
	end
	vRemove.ClickSound = "common_remove"
	vRemove.DoClick = function()
		UnequipSlot(tState, iSlot)
	end

	return vRemove
end

local function CreateSlot(vCard, tState, iSlot, x, y, w, h, flDelay)
	local vSlot = vCard:Add("Aeris:Button")
	vSlot:SetText("")
	vSlot:SetPos(x, y)
	vSlot:SetSize(w, h)
	vSlot.Hover = 0
	UI.AnimateIn(vSlot, flDelay)

	local vRemove = CreateRemoveButton(vSlot, tState, iSlot)

	vSlot.Think = function()
		vRemove:SetVisible(tState.loadout[iSlot] ~= nil)
	end

	vSlot.Paint = function(self, w, h)
		local sId = tState.loadout[iSlot]
		local tAttack = sId and Aeris.Fight.Attacks[sId]
		local flFlash = 1 - math.Clamp((RealTime() - (tState.flash[iSlot] or 0)) / FLASH_DURATION, 0, 1)
		self.Hover = UI.Approach(self.Hover, (self:IsHovered() or vRemove:IsHovered()) and 1 or 0, HOVER_SPEED)

		if tAttack then
			PaintFilledSlot(self, tState, tAttack, iSlot, w, h, flFlash)
		else
			PaintEmptySlot(self, iSlot, w, h, flFlash)
		end
	end

	vSlot:Receiver(DRAG_NAME, function(_, tPanels, bDropped)
		if not bDropped then return end

		local vPanel = tPanels[1]
		if not IsValid(vPanel) or not vPanel.AttackData then return end

		SetSlot(tState, iSlot, vPanel.AttackData.ID)
		SelectAttack(tState, vPanel.AttackData.ID)
	end)

	vSlot.DoClick = function()
		local sId = tState.loadout[iSlot]
		if sId then SelectAttack(tState, sId) end
	end

	vSlot.DoRightClick = function()
		UnequipSlot(tState, iSlot)
	end
end

local function GetDetailAction(tState)
	local sId = tState.selected
	local tNode = sId and tState.nodesById[sId]
	if not tNode then return "Équiper", false end
	if GetSlot(tState, sId) then return "Retirer", true end
	if not tNode.unlocked then return "Niv. " .. tNode.level, false end
	if CountEquipped(tState) >= MAX_SLOTS then return "Complet", false end

	return "Équiper", not tState.preview
end

local function PaintDetailStats(tAttack, x, y, w)
	local iGap, iH = RY(10), RY(64)
	local iBoxW = (w - iGap * 2) / 3

	for i, tStat in ipairs(GetAttackStats(tAttack)) do
		local iBoxX = x + (i - 1) * (iBoxW + iGap)
		RNDX.Draw(RY(12), iBoxX, y, iBoxW, iH, color_white)
		draw.SimpleText(tStat[1], UI.Font(13, "Bold"), iBoxX + RY(14), y + RY(8), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(tStat[2], UI.Font(22, "Bold"), iBoxX + RY(14), y + iH - RY(6), C.ink, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM)
	end

	return iH
end

local function CreateDetail(vCard, tState, x, y, w, h)
	local vDetail = vCard:Add("DPanel")
	vDetail:SetPos(x, y)
	vDetail:SetSize(w, h)
	vDetail.Changed = RealTime()

	local vButton = UI.CreateButton(vDetail, {
		text = "Équiper",
		style = "primary",
		font = 16,
		onClick = function()
			local sId = tState.selected
			local iSlot = sId and GetSlot(tState, sId)
			if iSlot then
				UnequipSlot(tState, iSlot)
			elseif sId then
				EquipAttack(tState, sId)
			end
		end
	})

	vDetail.Think = function(self)
		local sLabel, bEnabled = GetDetailAction(tState)
		vButton:SetVisible(tState.selected ~= nil)
		if self.ButtonLabel == sLabel and self.ButtonEnabled == bEnabled then return end

		self.ButtonLabel, self.ButtonEnabled = sLabel, bEnabled
		vButton.Label = sLabel
		vButton:SetEnabled(bEnabled)
		vButton:SetWide(math.max(RY(100), vButton:GetContentWidth()))
		vButton:SetPos(w - RY(20) - vButton:GetWide(), RY(20))
	end

	tState.OnSelect = function()
		vDetail.Changed = RealTime()
		vDetail:SetAlpha(0)
		vDetail:SetPos(x, y + RY(10))
		vDetail:MoveTo(x, y, DETAIL_FADE, 0, 0.3)
		vDetail:AlphaTo(255, DETAIL_FADE)
	end

	vDetail.Paint = function(self, w, h)
		RNDX.Draw(RY(22), 0, 0, w, h, C.surface)

		local tAttack = tState.selected and Aeris.Fight.Attacks[tState.selected]
		if not tAttack then
			draw.SimpleText("Sélectionnez un nœud pour voir ses détails", UI.Font(16, "SemiBold"), w / 2, h / 2, C.muted,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		local tColors = GetTypeColors(tAttack.Type)
		local iPad = RY(20)
		local cy = RY(18 + 28)
		local flPop = UI.EaseOutBack(math.Clamp((RealTime() - self.Changed) / DISC_POP, 0, 1))
		local iPillH = GetTypePillHeight(true)
		local iTextX = iPad + RY(70)

		DrawDisc(iPad + RY(28), cy, RY(56) * flPop, RY(3), tColors, Argon:Material(tAttack.Icon), RY(36) * flPop)
		draw.SimpleText(tAttack.Name, UI.Font(22, "Bold"), iTextX, cy, C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		DrawTypePill(tAttack.Type, iTextX, cy + RY(4) + iPillH / 2, TEXT_ALIGN_LEFT, true)

		local sDescFont = UI.Font(14, "SemiBold")
		local iDescY = RY(84)
		local iDescH = UI.DrawWrapped(tAttack.Description or "", sDescFont, iPad, iDescY, w - iPad * 2, C.textSoft, 1.15)
		local iStatsY = math.max(h - RY(124), iDescY + iDescH + RY(8))
		local iStatsH = PaintDetailStats(tAttack, iPad, iStatsY, w - iPad * 2)

		local sTipFont = UI.Font(12, "Medium")
		if iStatsY + iStatsH + RY(8) + draw.GetFontHeight(sTipFont) <= h - RY(8) then
			draw.SimpleText(TIP_TEXT, sTipFont, iPad, h - RY(14), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end
	end
end

local function CreateAssignCard(vRoot, tState, x, y, w, h)
	local mShield = Argon:Material("aeris/skilltree_v2/shield.png")
	local cShieldTop = C.brand:Lerp(color_white, 0.3)

	local vCard = vRoot:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(w, h)
	vCard.Bump = 0
	vCard.Paint = function(self, w, h)
		UI.DrawCard(RNDX, 0, 0, w, h)
		DrawCardHeader(cShieldTop, C.brand, mShield, "Assignation d’attaques",
			"Jusqu’à " .. MAX_SLOTS .. " attaques actives en combat")

		local iCount = CountEquipped(tState)
		if self.Count ~= iCount then
			self.Count, self.Bump = iCount, 1
		end
		self.Bump = UI.Approach(self.Bump, 0, 5)

		local sFont = UI.Font(18, "Bold")
		local sText = iCount .. " / " .. MAX_SLOTS
		local iPillW, iPillH = Argon:GetTextWidth(sText, sFont) + RY(32), RY(38)
		local iPillX = w - RY(28) - iPillW
		RNDX.Draw(iPillH / 2, iPillX, RY(39), iPillW, iPillH, C.surface:Lerp(C.brand, self.Bump * 0.25))
		draw.SimpleText(sText, sFont, iPillX + iPillW / 2, RY(39) + iPillH / 2, C.brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local iSlotW, iSlotH, iSlotGap = w - RY(56), RY(92), RY(10)
	for i = 1, MAX_SLOTS do
		CreateSlot(vCard, tState, i, RY(28), RY(104) + (i - 1) * (iSlotH + iSlotGap), iSlotW, iSlotH, 0.12 + i * 0.05)
	end

	local iDetailY = RY(104) + MAX_SLOTS * (iSlotH + iSlotGap) + RY(6)
	CreateDetail(vCard, tState, RY(28), iDetailY, iSlotW, h - iDetailY - RY(28))

	UI.AnimateIn(vCard, 0.12)
end


local function PaintPokemonChip(tState, iRight, cy)
	local fName, fSub = UI.Font(18, "Bold"), UI.Font(13, "Bold")
	local tNames = {}
	for i, sType in ipairs(tState.types) do
		tNames[i] = GetTypeColors(sType).name
	end

	local sName = tState.pokemonName or "?"
	local sSub = string.format("Nv. %d · %s", tState.level, table.concat(tNames, " · "))
	local iTextW = math.max(Argon:GetTextWidth(sName, fName), Argon:GetTextWidth(sSub, fSub))
	local iH, iAvatar = RY(60), RY(48)
	local iW = RY(8) + iAvatar + RY(12) + iTextW + RY(20)
	local x = iRight - iW
	local iAvatarX = x + RY(8) + iAvatar / 2

	RNDX.Draw(iH / 2, x, cy - iH / 2, iW, iH, C.surface)
	RNDX.DrawCircle(iAvatarX, cy, iAvatar, color_white)
	Aeris.PokemonIcon:Draw(RNDX, tState.pokemonId, iAvatarX - RY(20), cy - RY(20), RY(40), RY(40))
	draw.SimpleText(sName, fName, x + RY(68), cy + RY(2), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sSub, fSub, x + RY(68), cy + RY(2), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	return x
end

local function CreateBanner(vRoot, tState)
	local iX, iY, iW = UI.ContentRect()
	local iTagH = draw.GetFontHeight(UI.Font(13, "Bold")) + RY(12)

	local vBanner = vRoot:Add("DPanel")
	vBanner:SetPos(iX, iY)
	vBanner:SetSize(iW, RY(92))
	vBanner.Paint = function(self, w, h)
		UI.DrawCard(RNDX, 0, 0, w, h, color_white, RY(24))
		UI.DrawPageTitle(RY(16), RY(14), "Attaques", "Débloquez et maîtrisez de nouvelles attaques", 30)

		if tState.preview then
			UI.DrawTag(RNDX, "RÉSERVÉ AUX JOUEURS POKÉMON", w - RY(16), h / 2 - iTagH / 2, C.purple, TEXT_ALIGN_RIGHT, 13)
			return
		end

		local iRight = PaintPokemonChip(tState, w - RY(16), h / 2) - RY(16)
		for i = #tState.types, 1, -1 do
			iRight = iRight - DrawTypePill(tState.types[i], iRight, h / 2, TEXT_ALIGN_RIGHT) - RY(8)
		end
	end

	UI.AnimateIn(vBanner, 0)
end

local function PaintBackground(tState, w, h)
	local tTop = GetTypeColors(tState.types[1])
	local tBottom = GetTypeColors(tState.types[2] or tState.types[1])
	local flBreath = math.sin(RealTime() * BREATH_SPEED)

	Draw.VerticalGradient(RNDX, 0, 0, 0, w, h, tTop.light, tBottom.base:Lerp(color_black, 0.08))
	UI.DrawPokeball(RNDX, RY(190), RY(1010), RY(900) * (1 + flBreath * 0.015), cWatermark)
	UI.DrawPokeball(RNDX, w - RY(110), RY(130), RY(620) * (1 - flBreath * 0.02), cWatermark)
end

local function OpenUnlockTab()
	local vBar = IsValid(Aeris.vMainFrame) and Aeris.vMainFrame.vTabsBar
	if not IsValid(vBar) then return end

	for _, vButton in ipairs(vBar.Buttons) do
		if vButton.TabID == "unlock" then
			vButton:DoClick()
			return
		end
	end
end

local function CreateSkilltreeInterface(vContent)
	if not Argon or not Argon.RNDX then return end

	local tState = BuildState(not UI.PlayerIsPokemon())

	local vRoot = vContent:Add("DPanel")
	vRoot:SetSize(vContent:GetSize())
	vRoot.Paint = function(_, w, h)
		PaintBackground(tState, w, h)
	end
	vRoot.Think = function()
		if tState.preview or LocalPlayer().AerisSkilltreeLoadout == tState.synced then return end

		ReadSyncedLoadout(tState)
	end

	CreateBanner(vRoot, tState)

	local iX, iY, iW, iH = UI.ContentRect()
	local iTop, iGap, iAssignW = RY(112), RY(24), RY(640)
	CreateTreeCard(vRoot, tState, iX, iY + iTop, iW - iAssignW - iGap, iH - iTop)
	CreateAssignCard(vRoot, tState, iX + iW - iAssignW, iY + iTop, iAssignW, iH - iTop)

	if tState.preview then
		UI.CreateReservedOverlay(vRoot, RESERVED_TEXT, OpenUnlockTab)
	end
end

Aeris.tMainFrameTabs = Aeris.tMainFrameTabs or {}
Aeris.tMainFrameTabs["skilltree"] = {
	name = "Attaques",
	icon = "aeris/inventory_v2/star.png",
	func = CreateSkilltreeInterface,
	order = 2
}

