-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pc/client/interface.lua
local UI, Draw, C

local LEFT_W = 360
local PREVIEW_W = 420
local COLUMN_GAP = 20
local CONTENT_H = 792
local TYPES_Y = 812
local TYPES_H = 88
local CARD_W = 122
local CARD_H = 156
local CARD_GAP = 14
local CARD_PAD = 2
local LEVEL_HEAD_H = 58
local LEVELS_PER_TAB = 10
local UNLOCK_COST = 1
local SUBTITLE = "1 point = 1 Pokémon débloqué"
local ANIM_SPEED = 12
local REVEAL_STAGGER = 0.012
local REVEAL_MAX_DELAY = 0.35
local UNLOCK_FX_TIME = 1.4
local BASE_STAT_MAX = 180
local STAT_ROW_H = 24
local BASE_STATS = {
	{id = "pv", name = "PV"},
	{id = "attack", name = "Attaque"},
	{id = "defense", name = "Défense"},
	{id = "speed", name = "Vitesse"}
}

local TYPES = {
	{id = "neutral", name = "Normal", color = Color(154, 160, 168)},
	{id = "fire", name = "Feu", color = Color(255, 138, 61)},
	{id = "water", name = "Eau", color = Color(59, 141, 224)},
	{id = "plant", name = "Plante", color = Color(63, 175, 78)},
	{id = "electrik", name = "Électrik", color = Color(240, 190, 20)},
	{id = "ice", name = "Glace", color = Color(84, 205, 196)},
	{id = "fight", name = "Combat", color = Color(224, 72, 72)},
	{id = "poison", name = "Poison", color = Color(164, 91, 214)},
	{id = "ground", name = "Sol", color = Color(217, 137, 59)},
	{id = "air", name = "Vol", color = Color(138, 168, 240)},
	{id = "psychic", name = "Psy", color = Color(242, 87, 126)},
	{id = "insect", name = "Insecte", color = Color(141, 179, 58)},
	{id = "rock", name = "Roche", color = Color(184, 160, 106)},
	{id = "ghost", name = "Spectre", color = Color(109, 91, 200)},
	{id = "dragon", name = "Dragon", color = Color(46, 91, 214)},
	{id = "dark", name = "Ténèbres", color = Color(74, 74, 85)},
	{id = "steel", name = "Acier", color = Color(90, 166, 184)},
	{id = "fairy", name = "Fée", color = Color(242, 138, 210)}
}

local TYPE_BY_ID = {}
for _, tType in ipairs(TYPES) do
	TYPE_BY_ID[tType.id] = tType
end

Aeris.PC.TypeById = TYPE_BY_ID

local STATUS_FILTERS = {
	{id = "all", name = "Tous"},
	{id = "unlocked", name = "Débloqués"},
	{id = "missing", name = "Manquants"},
	{id = "shiny", name = "Shiny"}
}

local COLOR_GREEN_SOFT = Color(47, 191, 113, 255 * 0.15)
local COLOR_MUTED_SOFT = Color(124, 146, 173, 255 * 0.15)
local COLOR_BORDER_SOFT = Color(0, 0, 0, 255 * 0.1)
local COLOR_MUTED_DARK = Color(172, 194, 217)
local COLOR_SILHOUETTE = Color(11, 34, 82, 255 * 0.14)
local COLOR_SILHOUETTE_HERO = Color(11, 34, 82, 255 * 0.45)
local COLOR_ARROW = Color(223, 223, 223)
local COLOR_GLOW = Color(255, 255, 255, 255 * 0.09)
local COLOR_FILIGRANE = Color(11, 34, 82, 255 * 0.12)
local COLOR_FLASH = Color(255, 255, 255)
local MODEL_AMBIENT = Color(220, 220, 230)
local MODEL_FRONT = Color(200, 200, 210)
local COLOR_LOCKED_HERO = Color(214, 228, 245)

local function PointMaterial()
	return Argon:Material("aeris/pokedex_v2/point.png")
end

local function PokeballMaterial()
	return Argon:Material("aeris/pokedex_v2/pokeball.png")
end

local function IsUnlocked(sPokemonId)
	return Aeris.PC.PlayerHasUnlockedPokemon(LocalPlayer(), sPokemonId)
end

local function GetTypes(tPokemon)
	local types = tPokemon.type
	if istable(types) then return types end

	return {types or "neutral"}
end

local function GetTypeColor(sType)
	local tType = TYPE_BY_ID[sType] or TYPE_BY_ID.neutral

	return tType.color
end

local function GetMaxLevel()
	return Aeris.Leveling.Config and Aeris.Leveling.Config.MaxLevel or 100
end

local function BuildCatalog()
	local tCatalog = {levels = {}, byId = {}, list = {}, others = {}, all = {}, maxHp = 1}

	for iLevel, tLevel in ipairs(Aeris.PC.Config.UnlockLevels) do
		local tEntries = {}

		for _, sId in ipairs(tLevel.pokemons or {}) do
			local tPokemon = Aeris.Config.Pokemons[sId]
			if not tPokemon then continue end

			local tEntry = {
				id = sId,
				name = tPokemon.name or sId,
				search = string.lower(tPokemon.name or sId),
				level = iLevel,
				hp = tPokemon.hp or 0,
				types = GetTypes(tPokemon)
			}

			tEntries[#tEntries + 1] = tEntry
			tCatalog.list[#tCatalog.list + 1] = tEntry
			tCatalog.byId[sId] = tEntry
			tCatalog.maxHp = math.max(tCatalog.maxHp, tEntry.hp)
		end

		tCatalog.levels[iLevel] = tEntries
	end

	for _, tEntry in ipairs(tCatalog.list) do
		tCatalog.all[#tCatalog.all + 1] = tEntry
	end

	for sId, tPokemon in pairs(Aeris.Config.Pokemons) do
		if tCatalog.byId[sId] then continue end

		local tEntry = {
			id = sId,
			name = tPokemon.name or sId,
			search = string.lower(tPokemon.name or sId),
			hp = tPokemon.hp or 0,
			types = GetTypes(tPokemon)
		}

		tCatalog.others[#tCatalog.others + 1] = tEntry
		tCatalog.byId[sId] = tEntry
		tCatalog.maxHp = math.max(tCatalog.maxHp, tEntry.hp)
	end

	table.sort(tCatalog.others, function(tA, tB) return tA.search < tB.search end)

	for _, tEntry in ipairs(tCatalog.others) do
		tCatalog.all[#tCatalog.all + 1] = tEntry
	end

	return tCatalog
end

local function CountUnlocked(tEntries, sType)
	local iUnlocked, iTotal = 0, 0

	for _, tEntry in ipairs(tEntries) do
		if sType and not table.HasValue(tEntry.types, sType) then continue end

		iTotal = iTotal + 1
		if IsUnlocked(tEntry.id) then iUnlocked = iUnlocked + 1 end
	end

	return iUnlocked, iTotal
end

local function GetEvolutionChain(sPokemonId)
	local tEvolutions = Aeris.Evolution and Aeris.Evolution.Config and Aeris.Evolution.Config.Evolutions or {}
	local tParents = {}

	for sFrom, tList in pairs(tEvolutions) do
		for _, tEvo in ipairs(tList) do
			tParents[tEvo.to] = tParents[tEvo.to] or sFrom
		end
	end

	local tChain = {sPokemonId}
	local sCurrent = tParents[sPokemonId]
	while sCurrent and #tChain < 6 do
		table.insert(tChain, 1, sCurrent)
		sCurrent = tParents[sCurrent]
	end

	local tNext = tEvolutions[sPokemonId]
	while tNext and tNext[1] and #tChain < 6 do
		tChain[#tChain + 1] = tNext[1].to
		tNext = tEvolutions[tNext[1].to]
	end

	return tChain
end

local function HitTest(tRects, x, y)
	for _, tRect in ipairs(tRects or {}) do
		if x >= tRect.x and y >= tRect.y and x <= tRect.x + tRect.w and y <= tRect.y + tRect.h then
			return tRect
		end
	end
end

local function TryUnlock(tEntry)
	local ply = LocalPlayer()
	if ply:GetAerisLevel() < tEntry.level then
		Aeris.Modals:CreateModal({
			title = "NIVEAU INSUFFISANT",
			content = "Vous devez être niveau " .. tEntry.level .. " pour débloquer ce Pokémon.",
			confirm = "OK",
			callback = function() end
		})
		return
	end

	if ply:GetAerisSkillPoints() < UNLOCK_COST then
		Aeris.Modals:CreateModal({
			title = "POINTS INSUFFISANTS",
			content = "Vous n'avez pas assez de points de compétence.",
			confirm = "OK",
			callback = function() end
		})
		return
	end

	Aeris.Modals:CreateModal({
		title = "DÉBLOQUER " .. tEntry.name:upper(),
		content = "Débloquer ce Pokémon pour " .. UNLOCK_COST .. " point de compétence ?",
		confirm = "Débloquer",
		type = "two-choices",
		second_choice_text = "Annuler",
		callback = function()
			net.Start("Aeris.PC:UnlockPokemon")
			net.WriteString(tEntry.id)
			net.SendToServer()
		end,
		second_choice_callback = function() end
	})
end

local function Reveal(vPanel, flDelay)
	local x, y = vPanel:GetPos()
	vPanel:SetAlpha(0)
	vPanel:SetPos(x, y + RY(24))
	vPanel:AlphaTo(255, 0.35, flDelay)
	vPanel:MoveTo(x, y, 0.45, flDelay, 0.3)
end

local function DrawWithSuffix(sValue, sFont, sSuffix, sSuffixFont, x, y)
	sValue = tostring(sValue)
	local iBaseline = y + draw.GetFontHeight(sFont) * 0.8
	local iSuffixY = iBaseline - draw.GetFontHeight(sSuffixFont) * 0.8 - RY(4)

	draw.SimpleText(sValue, sFont, x, y, C.ink)
	draw.SimpleText(sSuffix, sSuffixFont, x + Argon:GetTextWidth(sValue, sFont) + RY(6), iSuffixY, C.muted)
end

local function DrawCardBase(RNDX, w, h)
	Draw.Shadow(RNDX, RY(24), 0, 0, w, h, C.shadowCard, RY(4), RY(8))
	RNDX.Draw(RY(24), 0, 0, w, h, color_white)
end

local function DrawBar(RNDX, x, y, w, h, flProgress, cFill)
	RNDX.Draw(h / 2, x, y, w, h, C.surface)
	if flProgress <= 0 then return end

	RNDX.Draw(h / 2, x, y, math.max(w * flProgress, h), h, cFill)
end

local function DrawCountLine(x, y, w, sLabel, iValue, iTotal)
	local sTotal = "/ " .. UI.FormatNumber(iTotal)
	local sTotalFont = Draw.Font(13, "Bold")
	local iTotalW = Argon:GetTextWidth(sTotal, sTotalFont)

	draw.SimpleText(sLabel, Draw.Font(14, "SemiBold"), x, y + RY(19), C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sTotal, sTotalFont, x + w, y + RY(19), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(UI.FormatNumber(iValue), Draw.Font(18, "Bold"), x + w - iTotalW - RY(3), y + RY(20), C.ink,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

local function CreateLevelCard(vParent, x, y)
	local RNDX = Argon.RNDX
	local vCard = vParent:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(RY(LEFT_W), RY(158))
	vCard.State = {}

	vCard.Paint = function(self, w, h)
		if not RNDX then return end

		local ply = LocalPlayer()
		local iLevel = ply:GetAerisLevel()
		local iMax = GetMaxLevel()
		local bMax = iLevel >= iMax
		local iShown = UI.CountTo(self.State, "level", iLevel)

		DrawCardBase(RNDX, w, h)
		RNDX.DrawMaterial(0, RY(24), RY(26), RY(60), RY(60), color_white, PokeballMaterial())

		draw.SimpleText("NIVEAU GLOBAL", Draw.Font(13, "Bold"), RY(100), RY(24), C.muted)
		local sLevelFont = Draw.Font(44, "Bold")
		DrawWithSuffix(iShown, sLevelFont, "/ " .. iMax, Draw.Font(18, "Bold"), RY(100), RY(37))

		if bMax then
			Draw.Pill(RNDX, "MAX", Draw.Font(13, "Bold"), w - RY(24), RY(42), RY(12), RY(6), C.gold, color_white,
				TEXT_ALIGN_RIGHT)
		end

		local flProgress = bMax and 1 or ply:GetAerisXPProgress()
		self.State.bar = Draw.Approach(self.State.bar or 0, flProgress, ANIM_SPEED / 2)
		DrawBar(RNDX, RY(24), RY(102), w - RY(48), RY(10), self.State.bar, C.brand)

		local sXp = bMax and "EXP 0 / 0"
			or "EXP " .. UI.FormatNumber(ply:GetAerisXP()) .. " / " .. UI.FormatNumber(Aeris.Leveling:GetXPRequired(iLevel))
		local sRight = bMax and "Niveau maximum atteint" or math.floor(flProgress * 100) .. " %"
		draw.SimpleText(sXp, Draw.Font(13, "Bold"), RY(24), RY(118), C.textSoft)
		draw.SimpleText(sRight, Draw.Font(13, "Bold"), w - RY(24), RY(118), C.brand, TEXT_ALIGN_RIGHT)
	end

	return vCard
end

local function CreateProgressCard(vParent, x, y, tCatalog)
	local RNDX = Argon.RNDX
	local vCard = vParent:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(RY(LEFT_W), RY(190))
	vCard.State = {}

	vCard.Paint = function(self, w, h)
		if not RNDX then return end

		local iUnlocked, iTotal = CountUnlocked(tCatalog.list)
		local iBarW = w - RY(104)

		DrawCardBase(RNDX, w, h)
		draw.SimpleText("Progression", Draw.Font(22, "Bold"), RY(24), RY(24), C.ink)

		RNDX.Draw(RY(13), RY(24), RY(64), RY(44), RY(44), C.surface)
		RNDX.DrawMaterial(0, RY(33), RY(73), RY(26), RY(26), color_white, PokeballMaterial())
		DrawCountLine(RY(80), RY(69), iBarW, "Débloqués", UI.CountTo(self.State, "unlocked", iUnlocked), iTotal)
		self.State.bar = Draw.Approach(self.State.bar or 0, iUnlocked / math.max(iTotal, 1), ANIM_SPEED / 2)
		DrawBar(RNDX, RY(80), RY(97), iBarW, RY(6), self.State.bar, C.red)

		RNDX.Draw(RY(13), RY(24), RY(122), RY(44), RY(44), C.surface)
		RNDX.DrawMaterial(0, RY(33), RY(131), RY(26), RY(25), C.gold, Draw.Material("star"))
		DrawCountLine(RY(80), RY(127), iBarW, "Shiny", 0, iTotal)
		DrawBar(RNDX, RY(80), RY(155), iBarW, RY(6), 0, C.gold)
	end

	return vCard
end

local function CreatePointsCard(vParent, x, y, h, tCatalog)
	local RNDX = Argon.RNDX
	local vCard = vParent:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(RY(LEFT_W), h)
	vCard.State = {}

	vCard.Paint = function(self, w, h)
		if not RNDX then return end

		local iPoints = LocalPlayer():GetAerisSkillPoints()
		local iUnlocked, iTotal = CountUnlocked(tCatalog.list)
		local iRemaining = iTotal - iUnlocked
		local iMissing = math.max(iRemaining * UNLOCK_COST - iPoints, 0)
		local flProgress = iRemaining > 0 and math.min(iPoints / (iRemaining * UNLOCK_COST), 1) or 1
		local iShown = UI.CountTo(self.State, "points", iPoints)

		DrawCardBase(RNDX, w, h)
		RNDX.DrawMaterial(0, RY(24), RY(32), RY(44), RY(44), color_white, PointMaterial())
		draw.SimpleText("POINTS DE COMPÉTENCE", Draw.Font(13, "Bold"), RY(80), RY(24), C.muted)
		local sPointsFont = Draw.Font(40, "Bold")
		DrawWithSuffix(UI.FormatNumber(iShown), sPointsFont, "disponibles", Draw.Font(14, "SemiBold"), RY(80), RY(38))

		local iBoxX, iBoxW = RY(24), w - RY(48)
		RNDX.Draw(RY(15), iBoxX, RY(98), iBoxW, RY(97), C.surface)

		local tRows = {
			{"Coût d’un déblocage", UNLOCK_COST .. " point", C.ink},
			{"Pokémon restants", UI.FormatNumber(iRemaining), C.ink},
			{"Points manquants", UI.FormatNumber(iMissing), iMissing > 0 and C.red or C.green}
		}

		for i, tRow in ipairs(tRows) do
			local iRowY = RY(110) + (i - 1) * RY(27)
			draw.SimpleText(tRow[1], Draw.Font(14, "SemiBold"), iBoxX + RY(14), iRowY, C.textSoft)
			draw.SimpleText(tRow[2], Draw.Font(16, "Bold"), iBoxX + iBoxW - RY(14), iRowY, tRow[3], TEXT_ALIGN_RIGHT)
		end

		self.State.bar = Draw.Approach(self.State.bar or 0, flProgress, ANIM_SPEED / 2)
		DrawBar(RNDX, RY(24), RY(209), iBoxW, RY(10), self.State.bar, C.brand)

		local sSummary = UI.FormatNumber(iPoints) .. " / " .. UI.FormatNumber(iRemaining) .. " pour tout débloquer"
		draw.SimpleText(sSummary, Draw.Font(13, "Bold"), RY(24), RY(225), C.textSoft)
		draw.SimpleText(math.floor(flProgress * 100) .. " %", Draw.Font(13, "Bold"), w - RY(24), RY(225), C.brand,
			TEXT_ALIGN_RIGHT)

		draw.SimpleText("Gagne des points en montant de niveau.", Draw.Font(12, "Medium"), RY(24), h - RY(24), C.muted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return vCard
end

local function DrawSprite(RNDX, sPokemonId, x, y, iSize, bUnlocked, cLocked)
	Aeris.PokemonIcon:Draw(RNDX, sPokemonId, x, y, iSize, iSize, bUnlocked and color_white or cLocked)
end

local function GetUnlockButtonRect(cx, y)
	local sFont = Draw.Font(12, "Bold")
	local iContentW = Argon:GetTextWidth("Débloquer", sFont) + RY(4) + RY(14) + RY(2)
		+ Argon:GetTextWidth(tostring(UNLOCK_COST), sFont)
	local w = iContentW + RY(20)

	return {x = cx - w / 2, y = y, w = w, h = RY(32), font = sFont}
end

local function DrawUnlockButton(RNDX, tRect, flHover)
	local x, y, w, h, sFont = tRect.x, tRect.y, tRect.w, tRect.h, tRect.font
	local iTextW = Argon:GetTextWidth("Débloquer", sFont)
	local iX = x + RY(10)

	RNDX.Draw(RY(10), x, y, w, h, C.brand:Lerp(C.brandStrong, flHover))
	draw.SimpleText("Débloquer", sFont, iX, y + h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	RNDX.DrawMaterial(0, iX + iTextW + RY(4), y + h / 2 - RY(7), RY(14), RY(14), color_white, PointMaterial())
	draw.SimpleText(UNLOCK_COST, sFont, iX + iTextW + RY(20), y + h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function DrawPokemonCard(RNDX, tUI, tEntry, tCard, flAppear)
	local bUnlocked = IsUnlocked(tEntry.id)
	local bSelected = tUI.selected == tEntry.id
	local bAccessible = tEntry.level ~= nil and LocalPlayer():GetAerisLevel() >= tEntry.level
	local x, y, w, h = tCard.x, tCard.y, tCard.w, tCard.h

	tCard.hover = Draw.Approach(tCard.hover or 0, tCard.hovered and 1 or 0, ANIM_SPEED)
	tCard.select = Draw.Approach(tCard.select or 0, bSelected and 1 or 0, ANIM_SPEED)

	local flLift = (tCard.hover * 3 + (1 - Draw.EaseOut(flAppear)) * 14) * RY(1)
	y = y - flLift

	surface.SetAlphaMultiplier(flAppear)

	if bUnlocked then
		local cType = GetTypeColor(tEntry.types[1])
		Draw.VerticalGradient(RNDX, RY(16), x, y, w, h, cType:Lerp(color_white, 0.72), color_white)
		RNDX.DrawCircle(x + w - RY(18), y + RY(21), RY(10), cType)
	else
		RNDX.Draw(RY(16), x, y, w, h, C.surface)
	end

	local flBorder = math.max(tCard.select, tCard.hover * 0.8)
	if flBorder > 0.01 then
		local cBorder = bSelected and C.brand or Draw.Colors.lightBlue
		RNDX.DrawOutlined(RY(16), x, y, w, h, ColorAlpha(cBorder, 255 * flBorder), bSelected and RY(3) or RY(2.5))
	end

	local tFx = tUI.unlockFx[tEntry.id]
	local flFx = tFx and Draw.Progress(tFx, UNLOCK_FX_TIME) or 1
	local iSprite = RY(86) * (flFx < 1 and 1 + math.sin(flFx * math.pi) * 0.25 or 1)

	if flFx < 1 then
		local cRays = ColorAlpha(GetTypeColor(tEntry.types[1]), 255 * (1 - flFx))
		UI.DrawRays(x + w / 2, y + RY(71), RY(150), cRays, RealTime() * 60)
	end

	DrawSprite(RNDX, tEntry.id, x + w / 2 - iSprite / 2, y + RY(71) - iSprite / 2, iSprite, bUnlocked, COLOR_SILHOUETTE)

	local bShowButton = not bUnlocked and bAccessible and tCard.hover > 0.05
	if bShowButton then
		tCard.button = GetUnlockButtonRect(x + w / 2, y + RY(111.5))
		surface.SetAlphaMultiplier(flAppear * tCard.hover)
		DrawUnlockButton(RNDX, tCard.button, tCard.buttonHover and 1 or 0)
		surface.SetAlphaMultiplier(flAppear * (1 - tCard.hover))
	else
		tCard.button = nil
	end

	local cName = bUnlocked and C.ink or C.textSoft
	draw.SimpleText(tEntry.name, Draw.Font(14, "SemiBold"), x + w / 2, y + RY(126), cName, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	if flFx < 1 then
		surface.SetAlphaMultiplier(1 - Draw.EaseOut(flFx))
		RNDX.Draw(RY(16), x, y, w, h, COLOR_FLASH)
	end

	surface.SetAlphaMultiplier(1)
end

local function DrawLevelHeader(RNDX, w, iLevel, tEntries)
	local bOthers = iLevel == nil
	local iUnlocked, iTotal = CountUnlocked(tEntries)
	local bAccessible = not bOthers and LocalPlayer():GetAerisLevel() >= iLevel
	local cBadge = bAccessible and C.brand or C.muted
	local sTitle = bOthers and "Autres Pokémon" or "Niveau " .. iLevel

	RNDX.Draw(RY(12), RY(2), 0, RY(44), RY(44), cBadge)
	draw.SimpleText(bOthers and "+" or iLevel, Draw.Font(18, "Bold"), RY(24), RY(22), color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	local sTitleFont = Draw.Font(18, "Bold")
	local sSub = iUnlocked .. " / " .. iTotal .. (bOthers and " obtenus" or " débloqués")
	draw.SimpleText(sTitle, sTitleFont, RY(58), RY(22), C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sSub, Draw.Font(13, "Bold"), RY(58), RY(22), C.muted)

	local sTag = bAccessible and "Accessible" or (bOthers and "Non déblocable" or "Niveau " .. iLevel .. " requis")
	local sTagFont = Draw.Font(13, "Bold")
	local iTagW = Argon:GetTextWidth(sTag, sTagFont) + RY(24)
	local iTextW = math.max(Argon:GetTextWidth(sTitle, sTitleFont), Argon:GetTextWidth(sSub, sTagFont))
	local iLineX = RY(58) + iTextW + RY(12)

	RNDX.Draw(0, iLineX, RY(21), w - RY(2) - iTagW - RY(12) - iLineX, RY(2), COLOR_BORDER_SOFT)
	Draw.Pill(RNDX, sTag, sTagFont, w - RY(2), RY(8), RY(12), RY(6), bAccessible and COLOR_GREEN_SOFT or COLOR_MUTED_SOFT,
		bAccessible and C.green or C.muted, TEXT_ALIGN_RIGHT)
end

local function CreateLevelPanel(vCanvas, tUI, iLevel, tLevelEntries, tVisible, iColumns)
	local RNDX = Argon.RNDX
	local iRows = math.ceil(#tVisible / iColumns)
	local iStep = RY(CARD_H + CARD_GAP)

	local vLevel = vCanvas:Add("DPanel")
	vLevel:Dock(TOP)
	vLevel:SetTall(RY(LEVEL_HEAD_H) + iRows * iStep)
	vLevel.Level = iLevel or math.huge
	vLevel.Born = RealTime()
	vLevel.Cards = {}

	for i, tEntry in ipairs(tVisible) do
		local iCol, iRow = (i - 1) % iColumns, math.floor((i - 1) / iColumns)
		vLevel.Cards[i] = {
			entry = tEntry,
			x = RY(CARD_PAD) + iCol * RY(CARD_W + CARD_GAP),
			y = RY(LEVEL_HEAD_H + CARD_PAD) + iRow * iStep,
			w = RY(CARD_W),
			h = RY(CARD_H),
			delay = math.min((i - 1) * REVEAL_STAGGER, REVEAL_MAX_DELAY)
		}
	end

	vLevel.Think = function(self)
		local x, y = self:LocalCursorPos()
		local bInside = self:IsHovered()
		self.Hovered = bInside and HitTest(self.Cards, x, y) or nil

		for _, tCard in ipairs(self.Cards) do
			tCard.hovered = tCard == self.Hovered
			tCard.buttonHover = tCard.hovered and tCard.button and HitTest({tCard.button}, x, y) ~= nil
		end

		self:SetCursor(self.Hovered and "hand" or "arrow")
	end

	vLevel.Paint = function(self, w, h)
		if not RNDX then return end

		DrawLevelHeader(RNDX, w, iLevel, tLevelEntries)

		for _, tCard in ipairs(self.Cards) do
			local flAppear = Draw.Progress(self.Born + tCard.delay, 0.3)
			DrawPokemonCard(RNDX, tUI, tCard.entry, tCard, flAppear)
		end
	end

	vLevel.OnMousePressed = function(self, iCode)
		if iCode ~= MOUSE_LEFT or not self.Hovered then return end

		local tCard = self.Hovered
		if tCard.buttonHover then
			TryUnlock(tCard.entry)
			return
		end

		tUI.Select(tCard.entry.id)
		Aeris:PlaySound("common_decide_poke", 0.4)
	end

	return vLevel
end

local function MatchesFilters(tUI, tEntry)
	if tUI.search ~= "" and not string.find(tEntry.search, tUI.search, 1, true) then return false end
	if tUI.type and not table.HasValue(tEntry.types, tUI.type) then return false end
	if tUI.status == "shiny" then return false end
	if tUI.status == "unlocked" then return IsUnlocked(tEntry.id) end
	if tUI.status == "missing" then return not IsUnlocked(tEntry.id) end

	return true
end

local function CreateSearch(vParent, tUI, x, y, w)
	local RNDX = Argon.RNDX
	local vBox = vParent:Add("DPanel")
	vBox:SetPos(x, y)
	vBox:SetSize(w, RY(44))
	vBox.Focus = 0

	local vEntry = vBox:Add("DTextEntry")
	vEntry:SetPos(RY(37), 0)
	vEntry:SetSize(vBox:GetWide() - RY(50), vBox:GetTall())
	vEntry:SetFont(Draw.Font(14, "SemiBold"))
	vEntry:SetPaintBackground(false)
	vEntry:SetUpdateOnType(true)

	vEntry.Paint = function(self)
		self:DrawTextEntryText(C.ink, Draw.Colors.accentRing, C.ink)
	end

	vEntry.OnValueChange = function(_, sValue)
		tUI.search = string.lower(string.Trim(sValue))
		tUI.Rebuild()
	end

	vBox.Paint = function(self, w, h)
		if not RNDX then return end

		self.Focus = Draw.Approach(self.Focus, vEntry:HasFocus() and 1 or 0, ANIM_SPEED)
		RNDX.Draw(RY(12), 0, 0, w, h, C.surface:Lerp(color_white, self.Focus))
		if self.Focus > 0.01 then
			RNDX.DrawOutlined(RY(12), 0, 0, w, h, ColorAlpha(C.brand, 255 * self.Focus), RY(2))
		end

		RNDX.DrawMaterial(0, RY(14), h / 2 - RY(8), RY(16), RY(16), C.muted:Lerp(C.brand, self.Focus),
			Draw.Material("search"))
		if vEntry:GetValue() == "" then
			draw.SimpleText("Nom du Pokémon…", Draw.Font(14, "SemiBold"), RY(40), h / 2, C.muted, TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER)
		end
	end

	vBox.OnMousePressed = function()
		vEntry:RequestFocus()
	end

	return vBox
end

local function GetStatusCount(tCatalog, sStatus)
	if sStatus == "shiny" then return 0 end

	local iUnlocked, iTotal = CountUnlocked(tCatalog.all)
	if sStatus == "unlocked" then return iUnlocked end
	if sStatus == "missing" then return iTotal - iUnlocked end

	return iTotal
end

local function CreateStatusFilter(vParent, tUI, tCatalog, iRight, y)
	local RNDX = Argon.RNDX
	local sNameFont, sCountFont = Draw.Font(14, "SemiBold"), Draw.Font(12, "Medium")
	local vFilter = vParent:Add("DPanel")
	vFilter.Items = {}

	local iX = RY(4)
	for _, tFilter in ipairs(STATUS_FILTERS) do
		local sCount = tFilter.id == "shiny" and "0" or UI.FormatNumber(GetStatusCount(tCatalog, "all"))
		local iW = RY(28) + Argon:GetTextWidth(tFilter.name, sNameFont) + RY(6) + Argon:GetTextWidth(sCount, sCountFont)
		vFilter.Items[#vFilter.Items + 1] = {filter = tFilter, x = iX, y = RY(4), w = iW, h = RY(35)}
		iX = iX + iW + RY(4)
	end

	vFilter:SetSize(iX, RY(43))
	vFilter:SetPos(iRight - iX, y)

	vFilter.Think = function(self)
		local x, y = self:LocalCursorPos()
		self.Hovered = self:IsHovered() and HitTest(self.Items, x, y) or nil
		self:SetCursor(self.Hovered and "hand" or "arrow")
	end

	vFilter.Paint = function(self, w, h)
		if not RNDX then return end

		RNDX.Draw(h / 2, 0, 0, w, h, C.surface)

		for _, tItem in ipairs(self.Items) do
			if tItem.filter.id == tUI.status then
				self.PillX = Draw.Approach(self.PillX or tItem.x, tItem.x, ANIM_SPEED)
				self.PillW = Draw.Approach(self.PillW or tItem.w, tItem.w, ANIM_SPEED)
			end
		end

		RNDX.Draw(RY(17.5), self.PillX, RY(4), self.PillW, RY(35), C.brand)

		for _, tItem in ipairs(self.Items) do
			local bActive = tItem.filter.id == tUI.status
			local bHover = self.Hovered == tItem and not bActive
			local cName = bActive and color_white or (bHover and C.ink or C.textSoft)
			local cCount = bActive and C.white70 or C.muted
			local iNameW = Argon:GetTextWidth(tItem.filter.name, sNameFont)

			draw.SimpleText(tItem.filter.name, sNameFont, tItem.x + RY(14), h / 2, cName, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(UI.FormatNumber(GetStatusCount(tCatalog, tItem.filter.id)), sCountFont,
				tItem.x + RY(20) + iNameW, h / 2 + RY(1), cCount, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	vFilter.OnMousePressed = function(self, iCode)
		if iCode ~= MOUSE_LEFT or not self.Hovered then return end

		tUI.status = self.Hovered.filter.id
		tUI.Rebuild()
		Aeris:PlaySound("common_tab", 0.4)
	end

	return vFilter
end

local function CreateLevelTabs(vParent, tUI, x, y, w)
	local RNDX = Argon.RNDX
	local sFont = Draw.Font(13, "Bold")
	local iLevels = #Aeris.PC.Config.UnlockLevels
	local vTabs = vParent:Add("DPanel")
	vTabs:SetPos(x, y)
	vTabs:SetSize(w, RY(40))
	vTabs.Items = {}

	local iX = Argon:GetTextWidth("NIVEAU", sFont) + RY(8)
	for iLow = 1, iLevels, LEVELS_PER_TAB do
		local iHigh = math.min(iLow + LEVELS_PER_TAB - 1, iLevels)
		local sLabel = iLow .. "–" .. iHigh
		local iW = Argon:GetTextWidth(sLabel, sFont) + RY(22)
		vTabs.Items[#vTabs.Items + 1] = {low = iLow, high = iHigh, label = sLabel, x = iX, y = RY(4), w = iW, h = RY(32)}
		iX = iX + iW + RY(8)
	end

	vTabs.Think = function(self)
		local cx, cy = self:LocalCursorPos()
		self.Hovered = self:IsHovered() and HitTest(self.Items, cx, cy) or nil
		self:SetCursor(self.Hovered and "hand" or "arrow")
	end

	vTabs.Paint = function(self, w, h)
		if not RNDX then return end

		draw.SimpleText("NIVEAU", sFont, 0, h / 2, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local iCurrent = tUI.GetTopLevel()
		for _, tItem in ipairs(self.Items) do
			local bActive = iCurrent >= tItem.low and iCurrent <= tItem.high
			tItem.active = Draw.Approach(tItem.active or 0, bActive and 1 or 0, ANIM_SPEED)
			tItem.hover = Draw.Approach(tItem.hover or 0, self.Hovered == tItem and 1 or 0, ANIM_SPEED)

			local cBg = C.surface:Lerp(C.border, tItem.hover):Lerp(C.ink, tItem.active)
			local iLift = tItem.hover * RY(2)
			RNDX.Draw(RY(12), tItem.x, tItem.y - iLift, tItem.w, tItem.h, cBg)
			draw.SimpleText(tItem.label, sFont, tItem.x + tItem.w / 2, tItem.y + tItem.h / 2 - iLift,
				C.textSoft:Lerp(color_white, tItem.active), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		local sPoints = UI.FormatNumber(LocalPlayer():GetAerisSkillPoints())
		local sPointsFont, sLabelFont = Draw.Font(18, "Bold"), Draw.Font(13, "Bold")
		local iPointsW = Argon:GetTextWidth(sPoints, sPointsFont)
		local iPillW = RY(8) + RY(28) + RY(8) + iPointsW + RY(8) + Argon:GetTextWidth("points", sLabelFont) + RY(14)
		local iPillX = w - iPillW

		RNDX.Draw(h / 2, iPillX, 0, iPillW, h, C.ink)
		RNDX.DrawMaterial(0, iPillX + RY(8), h / 2 - RY(14), RY(28), RY(28), color_white, PointMaterial())
		draw.SimpleText(sPoints, sPointsFont, iPillX + RY(44), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("points", sLabelFont, iPillX + RY(52) + iPointsW, h / 2 + RY(1), COLOR_MUTED_DARK, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
	end

	vTabs.OnMousePressed = function(self, iCode)
		if iCode ~= MOUSE_LEFT or not self.Hovered then return end

		tUI.ScrollToLevel(self.Hovered.low, self.Hovered.high)
		Aeris:PlaySound("common_tab", 0.4)
	end

	return vTabs
end

local function SetupScrollBar(vBar)
	local RNDX = Argon.RNDX
	vBar:SetWide(RY(6))
	vBar:SetHideButtons(true)
	vBar.Paint = function() end

	vBar.btnGrip.Paint = function(self, w, h)
		if not RNDX then return end

		self.Hover = Draw.Approach(self.Hover or 0, (self:IsHovered() or self.Depressed) and 1 or 0, ANIM_SPEED)
		RNDX.Draw(w / 2, 0, 0, w, h, C.brand:Lerp(C.brandStrong, self.Hover))
	end
end

local function CreateCollection(vParent, tUI, tCatalog, x, y, w, h)
	local RNDX = Argon.RNDX
	local vCard = vParent:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(w, h)

	vCard.Paint = function(_, w, h)
		if not RNDX then return end

		DrawCardBase(RNDX, w, h)
		draw.SimpleText("Pokédex", Draw.Font(28, "Bold"), RY(24), RY(24), C.ink)
		draw.SimpleText(SUBTITLE, Draw.Font(14, "SemiBold"), RY(24), RY(60), C.muted)
	end

	local vFilter = CreateStatusFilter(vCard, tUI, tCatalog, w - RY(24), RY(29))
	local iTitleW = math.max(Argon:GetTextWidth("Pokédex", Draw.Font(28, "Bold")),
		Argon:GetTextWidth(SUBTITLE, Draw.Font(14, "SemiBold")))
	local iSearchX = RY(24) + iTitleW + RY(16)
	CreateSearch(vCard, tUI, iSearchX, RY(28.5), math.min(RY(280), vFilter:GetX() - RY(16) - iSearchX))
	CreateLevelTabs(vCard, tUI, RY(24), RY(123), w - RY(48))

	local vScroll = vCard:Add("DScrollPanel")
	vScroll:SetPos(RY(24), RY(209))
	vScroll:SetSize(w - RY(42), h - RY(209) - RY(24))
	Aeris.SetupSmoothScroll(vScroll, vScroll:GetVBar())
	SetupScrollBar(vScroll:GetVBar())

	local iGridW = vScroll:GetWide() - RY(14)
	local iColumns = math.max(math.floor((iGridW - RY(CARD_PAD * 2) + RY(CARD_GAP)) / RY(CARD_W + CARD_GAP)), 1)

	tUI.Rebuild = function()
		vScroll:Clear()
		tUI.levelPanels = {}

		for iLevel, tEntries in ipairs(tCatalog.levels) do
			local tVisible = {}
			for _, tEntry in ipairs(tEntries) do
				if MatchesFilters(tUI, tEntry) then tVisible[#tVisible + 1] = tEntry end
			end

			if #tVisible > 0 then
				tUI.levelPanels[#tUI.levelPanels + 1] = CreateLevelPanel(vScroll, tUI, iLevel, tEntries, tVisible, iColumns)
			end
		end

		local tVisibleOthers = {}
		for _, tEntry in ipairs(tCatalog.others) do
			if MatchesFilters(tUI, tEntry) then tVisibleOthers[#tVisibleOthers + 1] = tEntry end
		end

		if #tVisibleOthers > 0 then
			tUI.levelPanels[#tUI.levelPanels + 1] = CreateLevelPanel(vScroll, tUI, nil, tCatalog.others, tVisibleOthers,
				iColumns)
		end

		vScroll:SetScrollTarget(0, true)
	end

	tUI.GetTopLevel = function()
		local iScroll = vScroll:GetVBar():GetScroll()
		local iTop = 1

		for _, vLevel in ipairs(tUI.levelPanels or {}) do
			if not IsValid(vLevel) then continue end
			if vLevel:GetY() > iScroll + RY(LEVEL_HEAD_H) then break end

			iTop = vLevel.Level
		end

		return iTop
	end

	tUI.ScrollToLevel = function(iLow, iHigh)
		for _, vLevel in ipairs(tUI.levelPanels or {}) do
			if IsValid(vLevel) and vLevel.Level >= iLow and vLevel.Level <= iHigh then
				vScroll:SetScrollTarget(vLevel:GetY())
				return
			end
		end
	end

	return vCard
end

local function DrawHero(RNDX, tUI, tEntry, x, y, w, h, vModel)
	local bUnlocked = IsUnlocked(tEntry.id)
	local cType = GetTypeColor(tEntry.types[1])
	local flPop = Draw.EaseOutBack(Draw.Progress(tUI.selectTime, 0.45))
	local cx, cy = x + w / 2, y + h / 2

	if bUnlocked then
		RNDX.Draw(RY(20), x, y, w, h, cType)
		for i = 1, 6 do
			RNDX.DrawCircle(cx, cy, math.min(w, h) * (0.95 - i * 0.13), COLOR_GLOW)
		end
	else
		Draw.VerticalGradient(RNDX, RY(20), x, y, w, h, C.surface, COLOR_LOCKED_HERO)
	end

	local flBreath = 1 + math.sin(RealTime() * 1.5) * 0.02
	UI.DrawPokeball(RNDX, cx, cy, RY(300) * flBreath * (0.85 + flPop * 0.15), COLOR_FILIGRANE)

	local tFx = tUI.unlockFx[tEntry.id]
	local flFx = tFx and Draw.Progress(tFx, UNLOCK_FX_TIME) or 1
	if flFx < 1 then
		UI.DrawRays(cx, cy, RY(360), ColorAlpha(color_white, 255 * 0.6 * (1 - flFx)), RealTime() * 40)
	end

	local iSize = RY(260) * math.max(flPop, 0.01)
	local iBob = math.sin(RealTime() * 2) * RY(6)

	if IsValid(vModel.Entity) then
		local cModel = bUnlocked and color_white or COLOR_SILHOUETTE_HERO
		vModel:SetColor(cModel)
		vModel:SetAmbientLight(bUnlocked and MODEL_AMBIENT or color_white)
		vModel:SetDirectionalLight(BOX_TOP, bUnlocked and color_white or color_black)
		vModel:SetDirectionalLight(BOX_FRONT, bUnlocked and MODEL_FRONT or color_black)
		vModel:SetPos(cx - iSize / 2, cy - iSize / 2 + iBob)
		vModel:SetSize(iSize, iSize)
		vModel:PaintManual()
	else
		DrawSprite(RNDX, tEntry.id, cx - iSize / 2, cy - iSize / 2 + iBob, iSize, bUnlocked, COLOR_SILHOUETTE_HERO)
	end

	if flFx < 1 then
		surface.SetAlphaMultiplier(1 - Draw.EaseOut(flFx))
		RNDX.Draw(RY(20), x, y, w, h, COLOR_FLASH)
		surface.SetAlphaMultiplier(1)
	end

	local sFont = Draw.Font(13, "Bold")
	local sLabel = "Skins"
	local iPillW = RY(32) + Argon:GetTextWidth(sLabel, sFont) + RY(12)
	local iPillX = x + w - RY(14) - iPillW
	RNDX.Draw(RY(14), iPillX, y + RY(14), iPillW, RY(28), C.ink)
	RNDX.DrawMaterial(0, iPillX + RY(12), y + RY(21), RY(14), RY(14), color_white, Draw.Material("star"))
	draw.SimpleText(sLabel, sFont, iPillX + RY(32), y + RY(28), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	tUI.skinsRect = {x = iPillX, y = y + RY(14), w = iPillW, h = RY(28)}
end

local function DrawTypePills(RNDX, tEntry, x, y)
	local sFont = Draw.Font(13, "Bold")

	for _, sType in ipairs(tEntry.types) do
		local tType = TYPE_BY_ID[sType] or TYPE_BY_ID.neutral
		local iW = RY(28) + Argon:GetTextWidth(tType.name, sFont) + RY(14)

		RNDX.Draw(RY(14), x, y, iW, RY(28), tType.color)
		RNDX.DrawCircle(x + RY(18), y + RY(14), RY(8), color_white)
		draw.SimpleText(tType.name, sFont, x + RY(28), y + RY(14), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + iW + RY(8)
	end
end

local function DrawEvolutions(RNDX, tUI, tCatalog, x, y, w, tRects)
	draw.SimpleText("Évolutions", Draw.Font(18, "Bold"), x, y, C.ink)

	local tChain = GetEvolutionChain(tUI.selected)
	local iCount = #tChain
	local iNodeY = y + RY(32)
	local iSpacing = iCount > 1 and (w - RY(64)) / (iCount - 1) or 0

	for i, sId in ipairs(tChain) do
		local cx = iCount > 1 and x + RY(32) + (i - 1) * iSpacing or x + w / 2
		local bCurrent = sId == tUI.selected
		local bUnlocked = IsUnlocked(sId)
		local tPokemon = Aeris.Config.Pokemons[sId]
		local sName = tPokemon and tPokemon.name or sId
		local tRect = {id = sId, x = cx - RY(30), y = iNodeY, w = RY(60), h = RY(80)}
		local bHover = tRects.hovered and tRects.hovered.id == sId

		tRects[#tRects + 1] = tRect

		local iLift = bHover and not bCurrent and RY(2) or 0
		RNDX.DrawCircle(cx, iNodeY + RY(30) - iLift, RY(60), C.surface)
		if bCurrent then
			RNDX.DrawCircleOutlined(cx, iNodeY + RY(30), RY(60), C.brand, RY(3))
		end

		if bUnlocked then
			DrawSprite(RNDX, sId, cx - RY(24), iNodeY + RY(6) - iLift, RY(48), true)
		else
			draw.SimpleText("?", Draw.Font(22, "Bold"), cx, iNodeY + RY(30) - iLift, C.muted, TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER)
		end

		local cName = bCurrent and C.ink or (bUnlocked and C.textSoft or C.muted)
		draw.SimpleText(sName, Draw.Font(13, "Bold"), cx, iNodeY + RY(64), cName, TEXT_ALIGN_CENTER)

		if i < iCount then
			draw.SimpleText("›", Draw.Font(28, "Bold"), cx + iSpacing / 2, iNodeY + RY(28), COLOR_ARROW, TEXT_ALIGN_CENTER,
				TEXT_ALIGN_CENTER)
		end
	end
end

local function DrawBaseStats(RNDX, tState, tEntry, iMaxHp, x, y, w)
	local sFont = Draw.Font(13, "Bold")
	local tBase = Aeris.Stats.BaseStats[tEntry.id] or {}

	draw.SimpleText("Stats de base", Draw.Font(18, "Bold"), x, y, C.ink)

	for i, tStat in ipairs(BASE_STATS) do
		local bHp = tStat.id == "pv"
		local iValue = bHp and tEntry.hp or tBase[tStat.id] or 0
		local flProgress = math.min(iValue / (bHp and iMaxHp or BASE_STAT_MAX), 1)
		local iRowY = y + RY(37) + (i - 1) * RY(STAT_ROW_H)

		tState[tStat.id] = Draw.Approach(tState[tStat.id] or 0, flProgress, ANIM_SPEED / 2)
		draw.SimpleText(tStat.name, sFont, x, iRowY, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(UI.CountTo(tState, tStat.id .. "Value", iValue), sFont, x + RY(110), iRowY, C.ink,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		DrawBar(RNDX, x + RY(120), iRowY - RY(4), w - RY(120), RY(8), tState[tStat.id],
			Aeris.Stats.Config.Stats[tStat.id].color)
	end
end

local function CreatePreview(vParent, tUI, tCatalog, x, y, w, h)
	local RNDX = Argon.RNDX
	local vCard = vParent:Add("DPanel")
	vCard:SetPos(x, y)
	vCard:SetSize(w, h)
	vCard.State = {}
	vCard.EvoRects = {}
	vCard.Model = Draw.CreateModelPanel(vCard, RY(260))

	vCard.Think = function(self)
		local cx, cy = self:LocalCursorPos()
		self.EvoRects.hovered = self:IsHovered() and HitTest(self.EvoRects, cx, cy) or nil
		local tHover = self.EvoRects.hovered
		self.SkinsHovered = self:IsHovered() and HitTest({tUI.skinsRect}, cx, cy) ~= nil
		local bEvoHand = tHover and tHover.id ~= tUI.selected and tCatalog.byId[tHover.id]
		self:SetCursor((bEvoHand or self.SkinsHovered) and "hand" or "arrow")
	end

	vCard.Paint = function(self, w, h)
		if not RNDX then return end

		local tEntry = tCatalog.byId[tUI.selected]
		DrawCardBase(RNDX, w, h)
		if not tEntry then return end

		local bUnlocked = IsUnlocked(tEntry.id)
		local iInnerX, iInnerW = RY(24), w - RY(48)
		local iEvoY = h - RY(24) - RY(112)
		local iStatsY = iEvoY - RY(16) - RY(45) - (#BASE_STATS - 1) * RY(STAT_ROW_H)
		local iInfoY = iStatsY - RY(16) - RY(116)
		local flSlide = 1 - Draw.EaseOut(Draw.Progress(tUI.selectTime, 0.35))

		if self.ModelId ~= tEntry.id then
			self.ModelId = tEntry.id
			Draw.SetupModel(self.Model, Aeris.Config.Pokemons[tEntry.id].model)
			Aeris.ModelView:SetupEntitySequence(self.Model.Entity)
			self.Model.LayoutEntity = function(vModel, eEntity)
				eEntity:SetAngles(Angle(0, 25 + RealTime() * 20, 0))
				vModel:RunAnimation()
			end
		end

		DrawHero(RNDX, tUI, tEntry, iInnerX, RY(24), iInnerW, iInfoY - RY(16) - RY(24), self.Model)

		local iTextX = iInnerX + flSlide * RY(20)
		surface.SetAlphaMultiplier(1 - flSlide)
		draw.SimpleText(tEntry.name, Draw.Font(30, "Bold"), iTextX, iInfoY + RY(18), C.ink, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		Draw.Pill(RNDX, bUnlocked and "Débloqué" or "Verrouillé", Draw.Font(13, "Bold"), iInnerX + iInnerW, iInfoY + RY(4),
			RY(12), RY(6), bUnlocked and COLOR_GREEN_SOFT or COLOR_MUTED_SOFT, bUnlocked and C.green or C.muted,
			TEXT_ALIGN_RIGHT)
		DrawTypePills(RNDX, tEntry, iTextX, iInfoY + RY(44))
		surface.SetAlphaMultiplier(1)

		local sInfo = tEntry.level and ("Niveau " .. tEntry.level .. " · "
			.. (bUnlocked and "débloqué pour " or "à débloquer pour ") .. UNLOCK_COST .. " point")
			or "Non déblocable avec des points de compétence"
		RNDX.Draw(RY(12), iInnerX, iInfoY + RY(80), iInnerW, RY(36), C.surface)
		RNDX.DrawMaterial(0, iInnerX + RY(12), iInfoY + RY(88), RY(20), RY(20), color_white, PointMaterial())
		draw.SimpleText(sInfo, Draw.Font(13, "Bold"), iInnerX + RY(40), iInfoY + RY(98), C.textSoft, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)

		DrawBaseStats(RNDX, self.State, tEntry, tCatalog.maxHp, iInnerX, iStatsY, iInnerW)

		local tHovered = self.EvoRects.hovered
		self.EvoRects = {hovered = tHovered}
		DrawEvolutions(RNDX, tUI, tCatalog, iInnerX, iEvoY, iInnerW, self.EvoRects)
	end

	vCard.OnMousePressed = function(self, iCode)
		if iCode == MOUSE_LEFT and self.SkinsHovered then
			Aeris.Shiny:OpenInterface(tUI.selected)
			return
		end

		local tHover = self.EvoRects.hovered
		if iCode ~= MOUSE_LEFT or not tHover or not tCatalog.byId[tHover.id] then return end

		tUI.Select(tHover.id)
		Aeris:PlaySound("common_decide_poke", 0.4)
	end

	return vCard
end

local function CreateTypesBar(vParent, tUI, tCatalog, x, y, w, h)
	local RNDX = Argon.RNDX
	local vBar = vParent:Add("DPanel")
	vBar:SetPos(x, y)
	vBar:SetSize(w, h)
	vBar.Items = {}

	local iStart, iEnd = RY(210), w - RY(24)
	local iSpacing = (iEnd - iStart - RY(44)) / (#TYPES - 1)
	for i, tType in ipairs(TYPES) do
		local cx = iStart + RY(22) + (i - 1) * iSpacing
		vBar.Items[i] = {type = tType, cx = cx, x = cx - RY(26), y = RY(14), w = RY(52), h = RY(60)}
	end

	local tAll = {x = 0, y = 0, w = RY(184), h = h}

	vBar.Think = function(self)
		local cx, cy = self:LocalCursorPos()
		local bInside = self:IsHovered()
		self.Hovered = bInside and (HitTest(self.Items, cx, cy) or HitTest({tAll}, cx, cy)) or nil
		self:SetCursor(self.Hovered and "hand" or "arrow")
	end

	vBar.Paint = function(self, w, h)
		if not RNDX then return end

		DrawCardBase(RNDX, w, h)

		local tSelected = tUI.type and TYPE_BY_ID[tUI.type]
		local sTitle = tSelected and tSelected.name or "Tous"
		local sTitleFont = Draw.Font(26, "Bold")
		local iUnlocked, iTotal = CountUnlocked(tCatalog.all, tUI.type)
		local iTitleW = Argon:GetTextWidth(sTitle, sTitleFont)

		draw.SimpleText(sTitle, sTitleFont, RY(24), h / 2, tSelected and tSelected.color or C.ink, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		Draw.Pill(RNDX, iUnlocked .. " / " .. iTotal, Draw.Font(13, "Bold"), RY(36) + iTitleW, h / 2 - RY(13), RY(12), RY(5),
			C.brand, color_white)
		RNDX.Draw(0, RY(184), RY(20), RY(2), RY(48), COLOR_BORDER_SOFT)

		for _, tItem in ipairs(self.Items) do
			local bActive = tUI.type == tItem.type.id
			tItem.hover = Draw.Approach(tItem.hover or 0, self.Hovered == tItem and 1 or 0, ANIM_SPEED)
			tItem.active = Draw.Approach(tItem.active or 0, bActive and 1 or 0, ANIM_SPEED)
			tItem.dim = Draw.Approach(tItem.dim or 1, (tUI.type and not bActive) and 0.45 or 1, ANIM_SPEED)

			local flScale = 1 + tItem.hover * 0.08 + tItem.active * 0.12
			local iCircleY = RY(35) - tItem.hover * RY(2)
			local cColor = tItem.type.color

			surface.SetAlphaMultiplier(math.max(tItem.dim, tItem.hover))
			if tItem.active > 0.01 then
				RNDX.DrawCircle(tItem.cx, iCircleY, RY(46) * flScale, ColorAlpha(cColor, 255 * 0.25 * tItem.active))
			end

			RNDX.DrawCircle(tItem.cx, iCircleY, RY(36) * flScale, cColor)
			RNDX.DrawCircleOutlined(tItem.cx, iCircleY, RY(14) * flScale, color_white, RY(3))
			draw.SimpleText(tItem.type.name, Draw.Font(12, "Medium"), tItem.cx, RY(57), C.textSoft:Lerp(C.ink, tItem.active),
				TEXT_ALIGN_CENTER)
			surface.SetAlphaMultiplier(1)
		end
	end

	vBar.OnMousePressed = function(self, iCode)
		if iCode ~= MOUSE_LEFT or not self.Hovered then return end

		local sType = self.Hovered.type and self.Hovered.type.id
		tUI.type = tUI.type ~= sType and sType or nil
		tUI.Rebuild()
		Aeris:PlaySound("common_tab", 0.4)
	end

	return vBar
end

local function CreateUnlockInterface(vContent)
	UI, Draw = Aeris.Shop.UI, Aeris.Inventory.Draw
	C = UI.Colors

	local tCatalog = BuildCatalog()
	local tUI = {search = "", status = "all", selectTime = RealTime(), unlockFx = {}, known = {}}

	for _, tEntry in ipairs(tCatalog.all) do
		tUI.known[tEntry.id] = IsUnlocked(tEntry.id)
		if not tUI.selected and tUI.known[tEntry.id] then tUI.selected = tEntry.id end
	end
	tUI.selected = tUI.selected or (tCatalog.list[1] and tCatalog.list[1].id)

	tUI.Select = function(sId)
		if tUI.selected == sId then return end

		tUI.selected = sId
		tUI.selectTime = RealTime()
	end

	local x, y, w = UI.ContentRect()
	local vRoot = vContent:Add("DPanel")
	vRoot:SetPos(x, y)
	vRoot:SetSize(w, RY(TYPES_Y + TYPES_H))
	vRoot:SetPaintBackground(false)

	vRoot.Think = function()
		for _, tEntry in ipairs(tCatalog.all) do
			if tUI.known[tEntry.id] or not IsUnlocked(tEntry.id) then continue end

			tUI.known[tEntry.id] = true
			tUI.unlockFx[tEntry.id] = RealTime()
			tUI.Select(tEntry.id)
			Aeris:PlaySound("hud_pokedex_new", 0.5)
		end
	end

	local iCollectionX = RY(LEFT_W + COLUMN_GAP)
	local iCollectionW = w - RY(LEFT_W + PREVIEW_W + COLUMN_GAP * 2)

	local tBlocks = {
		CreateLevelCard(vRoot, 0, 0),
		CreateProgressCard(vRoot, 0, RY(178), tCatalog),
		CreatePointsCard(vRoot, 0, RY(388), RY(CONTENT_H - 388), tCatalog),
		CreateCollection(vRoot, tUI, tCatalog, iCollectionX, 0, iCollectionW, RY(CONTENT_H)),
		CreatePreview(vRoot, tUI, tCatalog, w - RY(PREVIEW_W), 0, RY(PREVIEW_W), RY(CONTENT_H)),
		CreateTypesBar(vRoot, tUI, tCatalog, 0, RY(TYPES_Y), w, RY(TYPES_H))
	}

	for i, vBlock in ipairs(tBlocks) do
		Reveal(vBlock, (i - 1) * 0.05)
	end

	tUI.Rebuild()
	UI.CreateDiamondBalance(vContent)
end

Aeris.tMainFrameTabs = Aeris.tMainFrameTabs or {}
Aeris.tMainFrameTabs["unlock"] = {
	name = "Pokédex",
	icon = "aeris/inventory_v2/pokeball.png",
	func = CreateUnlockInterface,
	order = 1
}

