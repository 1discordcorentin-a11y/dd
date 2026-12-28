-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/evolution/client/interface.lua
local UI, Draw, C, RNDX
local MAT

local WINDOW_W = 1720
local WINDOW_H = 1050
local PANEL_Y = 150
local PANEL_H = 860
local ALTAR_X = 40
local ALTAR_W = 1036
local DETAIL_X = 1100
local DETAIL_W = 580
local DETAIL_PAD = 28
local HERO_H = 250
local CENTER_X = 518
local CENTER_Y = 430
local ORBIT = 290
local SINGLE_CENTER_X = 330
local SINGLE_ORBIT = 400
local SOCLE = 220
local LINK_START = 112
local NODE = 128
local NODE_SELECTED = 150
local BADGE = 36
local CONDITION_Y = 575
local CONDITION_H = 80
local CONDITION_GAP = 12
local CTA_Y = 731
local CTA_H = 65
local KEPT_TEXT = "Conservés : niveau, XP, nature, EV et tokens"
local HINT_TEXT = "Clique sur une évolution pour voir ses conditions"

local OPEN_FADE = 0.2
local OPEN_DELAY = 0.1
local NODE_POP = 0.45
local NODE_STAGGER = 0.06
local LINK_REVEAL = 0.5
local SWAP_DURATION = 0.4
local SELECT_SPEED = 10
local HOVER_SPEED = 12
local BAR_SPEED = 4
local COLOR_SPEED = 6
local FLOAT_SPEED = 2
local PULSE_SPEED = 2.5
local RING_SPEED = 0.04
local CHEVRON_SPEED = 5
local SHIMMER_PERIOD = 2.4
local ENERGY_SPEED = 0.8
local ENERGY_DOTS = 3
local DOT_SPACING = 16
local DASH_SPACING = 22
local DIAGONAL = math.sqrt(0.5)

local LABEL_ABOVE_DY = -0.3

local ALTAR_STARS = {{121, 161, 22}, {938, 138, 16}, {973, 623, 26}, {77, 567, 14}, {769, 809, 18}, {256, 796, 12}}
local HERO_STARS = {{69, 179, 18}, {451, 81, 22}, {476, 196, 12}}

local C_GREEN = Color(47, 191, 113)
local C_GREEN_SOFT = Color(221, 245, 232)
local C_GREEN_TEXT = Color(31, 138, 82)
local C_RED = Color(229, 72, 77)
local C_RED_SOFT = Color(253, 228, 229)
local C_RED_TEXT = Color(201, 53, 58)
local C_GRAY = Color(124, 146, 173)
local C_GRAY_SOFT = Color(233, 238, 245)
local C_BRAND = Color(28, 123, 236)
local C_BRAND_SOFT = Color(28, 123, 236, 255 * 0.12)
local C_TEXT_SOFT = Color(74, 101, 133)
local C_LOCKED_BG = Color(238, 243, 249)
local C_RING_LOCKED = Color(124, 146, 173, 255 * 0.35)
local C_IMAGE_LOCKED = Color(190, 200, 215, 255 * 0.6)
local C_LINK_LOCKED = Color(124, 146, 173, 255 * 0.45)
local C_TRACK = Color(124, 146, 173, 255 * 0.2)
local C_RING = Color(92, 177, 253)
local C_RING_DOT = Color(92, 177, 253, 255 * 0.35)
local C_RING_LINE = Color(92, 177, 253, 255 * 0.3)
local C_SOCLE_TOP = Color(91, 187, 246)
local C_SOCLE_BOTTOM = Color(25, 128, 244)
local C_SKY = Color(131, 210, 252)
local C_SURFACE_HEAD = Color(228, 238, 253)
local C_FIELD = Color(223, 223, 223)
local C_CARD = Color(254, 254, 254)
local C_WINDOW_SHADOW = Color(11, 34, 82, 255 * 0.18)
local C_DECOR = Color(92, 177, 253, 255 * 0.09)
local C_HERO_CIRCLE = Color(255, 255, 255, 255 * 0.14)
local C_WHITE_25 = Color(255, 255, 255, 255 * 0.25)
local C_CTA_SHADOW = Color(0, 0, 0, 255 * 0.49)
local C_CLOSE_HOVER = Color(228, 53, 46)

local TYPE_COLORS = {
	neutral = Color(168, 167, 122),
	fire = Color(238, 129, 48),
	water = Color(59, 142, 234),
	plant = Color(122, 199, 76),
	electrik = Color(242, 193, 46),
	ice = Color(150, 217, 214),
	fight = Color(194, 46, 40),
	poison = Color(163, 62, 161),
	ground = Color(226, 191, 101),
	air = Color(169, 143, 243),
	psychic = Color(249, 85, 135),
	insect = Color(166, 185, 26),
	rock = Color(182, 161, 54),
	ghost = Color(115, 87, 151),
	dragon = Color(111, 53, 252),
	dark = Color(112, 87, 70),
	steel = Color(183, 183, 206),
	fairy = Color(238, 153, 172)
}

local STATES = {
	available = {badge = C_GREEN, icon = "check", pillBg = C_GREEN_SOFT, pillText = C_GREEN_TEXT, legend = "Disponible"},
	item = {badge = C_RED, icon = "!", pillBg = C_RED_SOFT, pillText = C_RED_TEXT, legend = "Objet manquant",
		locked = true},
	level = {badge = C_GRAY, icon = "lock", pillBg = C_GRAY_SOFT, pillText = C_TEXT_SOFT, legend = "Niveau insuffisant",
		locked = true},
	unlocked = {badge = C_BRAND, icon = "check", pillBg = C_BRAND_SOFT, pillText = C_BRAND, legend = "Débloquée"}
}
local LEGEND_ORDER = {"available", "item", "level", "unlocked"}
local VOWELS = {a = true, e = true, i = true, o = true, u = true, y = true, h = true}
local UTF8_LEAD_ACCENT = 195

local cSparkle = Color(255, 255, 255)
local cPulse = Color(255, 255, 255)
local cChevron = Color(28, 123, 236)
local cHeroImage = Color(255, 255, 255)

local function LoadMaterials()
	if MAT then return end

	MAT = {
		glow = Argon:Material("aeris/evolution/glow.png"),
		altar = Argon:Material("aeris/evolution/altar_bg.png"),
		check = Argon:Material("aeris/evolution/check.png"),
		lock = Argon:Material("aeris/evolution/lock.png"),
		close = Argon:Material("aeris/close_icon.png")
	}
end

local function Progress(flStart, flDuration)
	return math.Clamp((RealTime() - flStart) / flDuration, 0, 1)
end

local function ApproachColor(cCurrent, cTarget)
	cCurrent.r = UI.Approach(cCurrent.r, cTarget.r, COLOR_SPEED)
	cCurrent.g = UI.Approach(cCurrent.g, cTarget.g, COLOR_SPEED)
	cCurrent.b = UI.Approach(cCurrent.b, cTarget.b, COLOR_SPEED)
end

local function WithDe(sName)
	local bAccent = string.byte(sName, 1) == UTF8_LEAD_ACCENT
	if bAccent or VOWELS[string.lower(string.sub(sName, 1, 1))] then return "d’" .. sName end

	return "de " .. sName
end

local function DrawImage(mMat, cx, cy, iSize, cColor)
	if not mMat then return end

	RNDX.DrawMaterial(0, cx - iSize / 2, cy - iSize / 2, iSize, iSize, cColor or color_white, mMat)
end

local function DrawGlow(cx, cy, iSize, cColor, flAlpha)
	surface.SetMaterial(MAT.glow)
	surface.SetDrawColor(cColor.r, cColor.g, cColor.b, flAlpha)
	surface.DrawTexturedRect(cx - iSize / 2, cy - iSize / 2, iSize, iSize)
end

local function DrawLine(x1, y1, x2, y2, iThick, cColor, flAlpha)
	local flLen = math.Distance(x1, y1, x2, y2)
	if flLen < 1 then return end

	draw.NoTexture()
	surface.SetDrawColor(cColor.r, cColor.g, cColor.b, flAlpha or cColor.a)
	surface.DrawTexturedRectRotated((x1 + x2) / 2, (y1 + y2) / 2, flLen, iThick, math.deg(math.atan2(y1 - y2, x2 - x1)))
end

local function DrawDashedLine(x1, y1, x2, y2, iThick, cColor)
	local flLen = math.Distance(x1, y1, x2, y2)
	if flLen < 1 then return end

	local flDx, flDy = (x2 - x1) / flLen, (y2 - y1) / flLen
	local iDash, iGap = RY(4), RY(10)
	for flPos = 0, flLen - iDash, iDash + iGap do
		local flEnd = flPos + iDash
		DrawLine(x1 + flDx * flPos, y1 + flDy * flPos, x1 + flDx * flEnd, y1 + flDy * flEnd, iThick, cColor)
	end
end

local function GetPillHeight(sFont, iPadY, iIcon)
	return math.max(draw.GetFontHeight(sFont), iIcon or 0) + iPadY * 2
end

local function DrawPill(sText, sFont, x, cy, iAlignX, cBg, cText, iPadX, iPadY, mIcon, iIcon)
	local iIconW = mIcon and iIcon + RY(4) or 0
	local w = iPadX * 2 + iIconW + Argon:GetTextWidth(sText, sFont)
	local h = GetPillHeight(sFont, iPadY, mIcon and iIcon)

	if iAlignX == TEXT_ALIGN_CENTER then
		x = x - w / 2
	elseif iAlignX == TEXT_ALIGN_RIGHT then
		x = x - w
	end

	RNDX.Draw(h / 2, x, cy - h / 2, w, h, cBg)
	if mIcon then
		RNDX.DrawMaterial(0, x + iPadX, cy - iIcon / 2, iIcon, iIcon, color_white, mIcon)
	end
	draw.SimpleText(sText, sFont, x + iPadX + iIconW, cy, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return w
end

local function DrawTwoLines(sTop, sBottom, x, cy)
	local sTopFont, sBottomFont = UI.Font(16, "Bold"), UI.Font(13, "Medium")
	local iTopH = draw.GetFontHeight(sTopFont)
	local y = cy - (iTopH + draw.GetFontHeight(sBottomFont)) / 2

	draw.SimpleText(sTop, sTopFont, x, y, C.ink)
	draw.SimpleText(sBottom, sBottomFont, x, y + iTopH, C.muted)

	return math.max(Argon:GetTextWidth(sTop, sTopFont), Argon:GetTextWidth(sBottom, sBottomFont))
end

local function DrawSparkles(tStars, cColor, flAlpha)
	local flTime = RealTime()
	cSparkle.r, cSparkle.g, cSparkle.b = cColor.r, cColor.g, cColor.b
	for i, tStar in ipairs(tStars) do
		local flTwinkle = 0.55 + 0.45 * math.sin(flTime * 2 + i * 1.7)
		cSparkle.a = flAlpha * flTwinkle
		UI.DrawSparkle(RY(tStar[1]), RY(tStar[2]), RY(tStar[3]) * (0.85 + 0.15 * flTwinkle), cSparkle,
			flTime * 12 + i * 30)
	end
end

local function DrawDottedRing(cx, cy, flRadius, flRot)
	local iCount = math.floor(2 * math.pi * flRadius / RY(DOT_SPACING))
	local iDot = math.max(RY(3), 2)

	surface.SetDrawColor(C_RING_DOT)
	for i = 1, iCount do
		local flAngle = flRot + i / iCount * 2 * math.pi
		local x, y = cx + math.cos(flAngle) * flRadius, cy + math.sin(flAngle) * flRadius
		surface.DrawRect(x - iDot / 2, y - iDot / 2, iDot, iDot)
	end
end

local function DrawDashedRing(cx, cy, flRadius, flRot)
	local iCount = math.floor(2 * math.pi * flRadius / RY(DASH_SPACING))
	local iDash, iThick = RY(10), math.max(RY(2), 1)

	draw.NoTexture()
	surface.SetDrawColor(C_RING_LINE)
	for i = 1, iCount do
		local flAngle = flRot + i / iCount * 2 * math.pi
		local x, y = cx + math.cos(flAngle) * flRadius, cy + math.sin(flAngle) * flRadius
		surface.DrawTexturedRectRotated(x, y, iThick, iDash, -math.deg(flAngle))
	end
end

local function GetState(tEntry, iLevel)
	if Aeris.PC.PlayerHasUnlockedPokemon(LocalPlayer(), tEntry.id) then return "unlocked" end
	if tEntry.level and iLevel < tEntry.level then return "level" end
	if tEntry.item and tEntry.item.have < tEntry.item.need then return "item" end

	return "available"
end

local function BuildNodePill(tEntry, iLevel)
	if tEntry.state == "unlocked" then return "Débloquée" end

	local bShowLevel = tEntry.level and (tEntry.state == "level" or not tEntry.item)
	if bShowLevel and tEntry.state == "level" then return ("Nv. %d/%d"):format(iLevel, tEntry.level) end
	if bShowLevel then return "Nv. " .. tEntry.level end
	if tEntry.item then return ("%d/%d"):format(tEntry.item.have, tEntry.item.need), tEntry.item.mat end

	return "Libre"
end

local function BuildConditions(tEntry, tFrom)
	if tEntry.state == "unlocked" then
		return {{
			mat = MAT.check, matColor = C_BRAND, title = "Forme déjà débloquée",
			sub = "Tu peux reprendre cette forme à tout moment", pill = "Débloquée", ok = true
		}}
	end

	local tConditions = {}
	if tEntry.level then
		local bOk = tFrom.level >= tEntry.level
		tConditions[#tConditions + 1] = {
			label = "Nv", title = "Niveau " .. tEntry.level,
			sub = ("Ton %s est niveau %d"):format(tFrom.name, tFrom.level),
			progress = math.min(tFrom.level / tEntry.level, 1), color = tEntry.color,
			pill = bOk and "Atteint" or "Encore " .. (tEntry.level - tFrom.level), ok = bOk
		}
	end

	local tItem = tEntry.item
	if tItem then
		tConditions[#tConditions + 1] = {
			mat = tItem.mat, title = ("%s ×%d"):format(tItem.name, tItem.need),
			sub = "Retiré du sac lors de l’évolution", pill = tItem.have .. " en sac", ok = tItem.have >= tItem.need
		}
	end

	if #tConditions == 0 then
		tConditions[1] = {mat = MAT.check, matColor = C_BRAND, title = "Aucune condition",
			sub = "Cette évolution est libre", pill = "Libre", ok = true}
	end

	return tConditions
end

local function BuildTexts(tEntry, tFrom)
	local tItem = tEntry.item
	local sMethod = "sans condition"
	if tEntry.level and tItem then
		sMethod = "par niveau et " .. tItem.name
	elseif tEntry.level then
		sMethod = "par niveau"
	elseif tItem then
		sMethod = "par " .. tItem.name
	end

	tEntry.subtitle = ("Évolution %s · %s"):format(WithDe(tFrom.name), sMethod)
	tEntry.targetSub = tEntry.state == "level" and ("Nv. %d requis"):format(tEntry.level) or "Nv. " .. tFrom.level
	tEntry.canAct = tEntry.state == "available" or tEntry.state == "unlocked"

	if tEntry.state == "unlocked" then
		tEntry.cta = "Changer de forme"
		tEntry.caption = "Forme déjà débloquée · aucun objet ne sera consommé"
	elseif tEntry.state == "level" then
		tEntry.cta = ("Niveau %d requis"):format(tEntry.level)
		tEntry.caption = "Gagne de l’XP en combat pour débloquer cette évolution"
	elseif tEntry.state == "item" then
		tEntry.cta = "Objet manquant"
		tEntry.caption = ("Trouve %s ×%d pour débloquer cette évolution"):format(tItem.name, tItem.need)
	else
		tEntry.cta = "Faire évoluer " .. tFrom.name
		tEntry.caption = tItem and ("Action définitive · %d %s sera retiré de ton sac"):format(tItem.need, tItem.name)
			or "Action définitive · ta progression est conservée"
	end
end

local function BuildEvolution(tEvo, tFrom)
	local tPokemon = Aeris.Config.Pokemons[tEvo.to] or {}
	local tType = Aeris.Config.PokemonTypes[tPokemon.type] or {}
	local cType = TYPE_COLORS[tPokemon.type] or C_BRAND
	local tEntry = {
		id = tEvo.to,
		name = tPokemon.name or tEvo.to,
		typeName = tType.name or "?",
		color = cType,
		heroTop = cType:Lerp(color_white, 0.3),
		heroBottom = cType:Lerp(color_black, 0.1),
		mat = Argon:Material("aeris/pokemons/" .. tEvo.to .. ".png"),
		level = tEvo.level
	}

	if tEvo.item then
		local tItem = Aeris.Items[tEvo.item] or {}
		local tInventory = Aeris.Inventory.Client and Aeris.Inventory.Client.items or {}
		tEntry.item = {
			name = tItem.name or tEvo.item,
			mat = tItem.icon and Argon:Material(tItem.icon),
			have = tInventory[tEvo.item] or 0,
			need = math.max(1, tonumber(tEvo.item_count) or 1)
		}
	end

	tEntry.state = GetState(tEntry, tFrom.level)
	tEntry.pill, tEntry.pillIcon = BuildNodePill(tEntry, tFrom.level)
	tEntry.conditions = BuildConditions(tEntry, tFrom)

	local tItem = tEntry.item
	if tEntry.state == "level" then
		tEntry.ratio = tFrom.level / tEntry.level
	elseif tEntry.state == "item" then
		tEntry.ratio = tItem.have / tItem.need
	else
		tEntry.ratio = 1
	end
	BuildTexts(tEntry, tFrom)

	return tEntry
end

local function BuildLayout(iCount)
	local tLayout = {cy = RY(CENTER_Y), nodes = {}}
	if iCount == 1 then
		tLayout.cx = RY(SINGLE_CENTER_X)
		tLayout.orbit = RY(SINGLE_ORBIT)
		tLayout.nodes[1] = {x = tLayout.cx + tLayout.orbit, y = tLayout.cy, dx = 1, dy = 0}

		return tLayout
	end

	tLayout.cx = RY(CENTER_X)
	tLayout.orbit = RY(ORBIT)
	for i = 1, iCount do
		local flAngle = -math.pi / 2 + (i - 1) / iCount * 2 * math.pi
		local dx, dy = math.cos(flAngle), math.sin(flAngle)
		tLayout.nodes[i] = {x = tLayout.cx + dx * tLayout.orbit, y = tLayout.cy + dy * tLayout.orbit, dx = dx, dy = dy}
	end

	return tLayout
end

local function BuildState()
	local pLocal = LocalPlayer()
	local sFromId = pLocal:GetCharacterID() or "evoli"
	local tPokemon = Aeris.Config.Pokemons[sFromId] or {}
	local tFrom = {
		id = sFromId,
		name = tPokemon.name or sFromId,
		mat = Argon:Material("aeris/pokemons/" .. sFromId .. ".png"),
		level = pLocal:GetAerisPokemonLevel()
	}

	local tState = {from = tFrom, evolutions = {}, nodes = {}, selected = 1, bar = 0, fill = 0}
	for i, tEvo in ipairs(Aeris.Evolution.Config.Evolutions[sFromId] or {}) do
		tState.evolutions[i] = BuildEvolution(tEvo, tFrom)
	end

	for i, tEntry in ipairs(tState.evolutions) do
		if tEntry.state == "available" then
			tState.selected = i
			break
		end
	end

	local tFirst = tState.evolutions[tState.selected]
	tState.heroTop = tFirst and ColorAlpha(tFirst.heroTop, 255) or Color(255, 255, 255)
	tState.heroBottom = tFirst and ColorAlpha(tFirst.heroBottom, 255) or Color(255, 255, 255)
	tState.layout = BuildLayout(#tState.evolutions)
	tState.openTime = RealTime()
	tState.selectTime = tState.openTime

	return tState
end

local function SelectEvolution(tState, iIndex)
	if tState.selected == iIndex then return end

	tState.selected = iIndex
	tState.selectTime = RealTime()
	tState.bar = 0
end

local function PaintWindow(tState, w, h)
	local iRadius = RY(35)
	Draw.Shadow(RNDX, iRadius, 0, 0, w, h, C_WINDOW_SHADOW, RY(24), RY(48))
	RNDX.Draw(iRadius, 0, 0, w, h, C.surface)

	Argon:StencilMask(function()
		RNDX.Draw(iRadius, 0, 0, w, h, color_white)
	end, function()
		local flBreath = 1 + 0.02 * math.sin(RealTime() * 0.8)
		RNDX.DrawCircle(RY(1700), RY(-10), RY(900) * flBreath, C_DECOR)
		RNDX.DrawCircle(RY(30), RY(1070), RY(700) * (2 - flBreath), C_DECOR)
	end)

	local tFrom = tState.from
	local iCount = #tState.evolutions
	local sSubtitle = ("%s n’a pas d’évolution"):format(tFrom.name)
	if iCount == 1 then
		sSubtitle = tFrom.name .. " · 1 évolution possible"
	elseif iCount > 1 then
		sSubtitle = ("%s peut emprunter %d voies. Choisis la sienne."):format(tFrom.name, iCount)
	end

	draw.SimpleText("Autel d’évolution", UI.Font(44, "Bold"), RY(56), RY(40), C.ink)
	draw.SimpleText(sSubtitle, UI.Font(18, "Medium"), RY(56), RY(98), C.textSoft)
end

local function PaintRings(tLayout)
	local flRot = RealTime() * RING_SPEED
	local cx, cy, flOrbit = tLayout.cx, tLayout.cy, tLayout.orbit

	DrawDottedRing(cx, cy, flOrbit + RY(75), flRot)
	DrawDashedRing(cx, cy, flOrbit, -flRot * 1.5)
	RNDX.DrawCircleOutlined(cx, cy, (flOrbit - RY(85)) * 2, C_RING_LINE, math.max(RY(2), 1))
end

local function PaintEnergy(x1, y1, x2, y2, iSize)
	local flTime = RealTime()
	for k = 0, ENERGY_DOTS - 1 do
		local t = (flTime * ENERGY_SPEED + k / ENERGY_DOTS) % 1
		DrawGlow(Lerp(t, x1, x2), Lerp(t, y1, y2), iSize, color_white, 255 * 0.9 * math.sin(t * math.pi))
	end
end

local function PaintRadialLink(tState, vNode, tPos, flReveal)
	local tLayout = tState.layout
	local tEntry = vNode.Entry
	local flNodeR = RY(Lerp(vNode.Select, NODE, NODE_SELECTED)) / 2
	local x1, y1 = tLayout.cx + tPos.dx * RY(LINK_START), tLayout.cy + tPos.dy * RY(LINK_START)
	local x2, y2 = tPos.x - tPos.dx * flNodeR, tPos.y - tPos.dy * flNodeR
	x2, y2 = Lerp(flReveal, x1, x2), Lerp(flReveal, y1, y2)

	if STATES[tEntry.state].locked then
		DrawDashedLine(x1, y1, x2, y2, math.max(RY(3), 1), C_LINK_LOCKED)

		return
	end

	local iThick = Lerp(vNode.Select, RY(5), RY(8))
	DrawLine(x1, y1, x2, y2, iThick, tEntry.color, 255 * Lerp(vNode.Select, 0.5, 0.9))
	if vNode.Select > 0.5 and flReveal >= 1 then
		PaintEnergy(x1, y1, x2, y2, iThick * 2.5)
	end
end

local function PaintSingleLink(tState, vNode, flReveal)
	local tLayout = tState.layout
	local tEntry = vNode.Entry
	local iThick = RY(12)
	local x1 = tLayout.cx + RY(LINK_START)
	local x2 = tLayout.nodes[1].x - RY(Lerp(vNode.Select, NODE, NODE_SELECTED)) / 2
	local iLen = (x2 - x1) * flReveal
	local cy = tLayout.cy

	tState.fill = UI.Approach(tState.fill, tEntry.ratio * flReveal, BAR_SPEED)
	RNDX.Draw(iThick / 2, x1, cy - iThick / 2, iLen, iThick, C_TRACK)
	local iFill = iLen * tState.fill
	if iFill > iThick then
		RNDX.Draw(iThick / 2, x1, cy - iThick / 2, iFill, iThick, ColorAlpha(tEntry.color, 255 * 0.9))
		PaintEnergy(x1, cy, x1 + iFill, cy, iThick * 2)
	end

	if tEntry.state ~= "level" then return end

	local iMissing = tEntry.level - tState.from.level
	local sText = ("Encore %d niveau%s"):format(iMissing, iMissing > 1 and "x" or "")
	local sFont = UI.Font(15, "Bold")
	local iPillH = GetPillHeight(sFont, RY(6))
	DrawPill(sText, sFont, (x1 + x2) / 2, cy - RY(21) - iPillH / 2, TEXT_ALIGN_CENTER, color_white, tEntry.color, RY(14),
		RY(6))
end

local function PaintLinks(tState)
	for i, vNode in ipairs(tState.nodes) do
		local flReveal = Draw.EaseOut(Progress(tState.openTime + OPEN_DELAY + NODE_STAGGER * i, LINK_REVEAL))
		if flReveal <= 0 then continue end

		if #tState.nodes == 1 then
			PaintSingleLink(tState, vNode, flReveal)
		else
			PaintRadialLink(tState, vNode, tState.layout.nodes[i], flReveal)
		end
	end
end

local function PaintCenter(tState)
	local tLayout = tState.layout
	local tFrom = tState.from
	local cx, cy = tLayout.cx, tLayout.cy
	local flTime = RealTime()
	local flPop = UI.EaseOutBack(Progress(tState.openTime, NODE_POP))
	local flPulse = 0.85 + 0.15 * math.sin(flTime * PULSE_SPEED)

	DrawGlow(cx, cy, RY(330) * (0.95 + 0.05 * flPulse) * flPop, C_RING, 255 * 0.55 * flPulse)

	local iSocle = RY(SOCLE) * flPop
	local iInner = iSocle - RY(16) * flPop
	Draw.Shadow(RNDX, iSocle / 2, cx - iSocle / 2, cy - iSocle / 2, iSocle, iSocle, C.shadowCard, RY(4), RY(8))
	RNDX.DrawCircle(cx, cy, iSocle, color_white)
	UI.Gradient(RNDX, iInner / 2, cx - iInner / 2, cy - iInner / 2, iInner, iInner, C_SOCLE_TOP, C_SOCLE_BOTTOM)
	DrawImage(tFrom.mat, cx, cy - RY(7) + math.sin(flTime * FLOAT_SPEED) * RY(4), RY(190) * flPop)

	local sNameFont, sLevelFont = UI.Font(18, "Bold"), UI.Font(18, "SemiBold")
	local sLevel = "Nv. " .. tFrom.level
	local iNameW = Argon:GetTextWidth(tFrom.name, sNameFont)
	local iPillW = RY(32) + iNameW + RY(8) + Argon:GetTextWidth(sLevel, sLevelFont)
	local iPillH = draw.GetFontHeight(sNameFont) + RY(16)
	local x, y = cx - iPillW / 2, cy + RY(98) + (1 - flPop) * RY(20)
	RNDX.Draw(iPillH / 2, x, y, iPillW, iPillH, C.ink)
	draw.SimpleText(tFrom.name, sNameFont, x + RY(16), y + iPillH / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sLevel, sLevelFont, x + RY(24) + iNameW, y + iPillH / 2, C_SKY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintCountPill(iCount)
	local sNumberFont, sTextFont = UI.Font(16, "Bold"), UI.Font(16, "SemiBold")
	local sNumber = tostring(iCount)
	local sText = iCount > 1 and "évolutions possibles" or "évolution possible"
	local iNumberW = Argon:GetTextWidth(sNumber, sNumberFont)
	local w = RY(28) + iNumberW + RY(6) + Argon:GetTextWidth(sText, sTextFont)
	local h = draw.GetFontHeight(sTextFont) + RY(16)
	local x, y = RY(28), RY(28)

	RNDX.Draw(h / 2, x, y, w, h, color_white)
	draw.SimpleText(sNumber, sNumberFont, x + RY(14), y + h / 2, C.brand, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sText, sTextFont, x + RY(20) + iNumberW, y + h / 2, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintLegend(w)
	local sFont = UI.Font(13, "SemiBold")
	local iRowH = math.max(draw.GetFontHeight(sFont), RY(16))
	local iGap, iPadX, iPadY = RY(8), RY(16), RY(12)
	local iTextW = 0
	for _, sState in ipairs(LEGEND_ORDER) do
		iTextW = math.max(iTextW, Argon:GetTextWidth(STATES[sState].legend, sFont))
	end

	local iW = iPadX * 2 + RY(18) + iTextW
	local iH = iPadY * 2 + #LEGEND_ORDER * iRowH + (#LEGEND_ORDER - 1) * iGap
	local x, y = w - RY(28) - iW, RY(28)
	RNDX.Draw(RY(16), x, y, iW, iH, color_white)

	for i, sState in ipairs(LEGEND_ORDER) do
		local tStyle = STATES[sState]
		local iRowY = y + iPadY + (i - 1) * (iRowH + iGap) + iRowH / 2
		RNDX.DrawCircle(x + iPadX + RY(5), iRowY, RY(10), tStyle.badge)
		draw.SimpleText(tStyle.legend, sFont, x + iPadX + RY(18), iRowY, C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function PaintAltar(tState, w, h)
	RNDX.DrawMaterial(RY(28), 0, 0, w, h, color_white, MAT.altar)
	PaintRings(tState.layout)
	DrawSparkles(ALTAR_STARS, C_RING, 255 * 0.5)
	PaintLinks(tState)
	PaintCenter(tState)

	if #tState.evolutions > 0 then
		PaintCountPill(#tState.evolutions)
		PaintLegend(w)
		draw.SimpleText(HINT_TEXT, UI.Font(14, "Medium"), RY(28), h - RY(38), C.muted)
	end
end

local function DrawBadge(tStyle, bx, by, flScale, flPulse)
	if flPulse then
		cPulse.r, cPulse.g, cPulse.b, cPulse.a = tStyle.badge.r, tStyle.badge.g, tStyle.badge.b, 255 * 0.6 * (1 - flPulse)
		RNDX.DrawCircleOutlined(bx, by, RY(BADGE) * (1 + flPulse * 0.7), cPulse, math.max(RY(2), 1))
	end

	RNDX.DrawCircle(bx, by, RY(BADGE) * flScale, color_white)
	RNDX.DrawCircle(bx, by, RY(BADGE - 6) * flScale, tStyle.badge)

	if tStyle.icon == "!" then
		draw.SimpleText("!", UI.Font(20, "Bold"), bx, by, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif tStyle.icon == "lock" then
		local iW, iH = RY(16) * flScale, RY(18) * flScale
		RNDX.DrawMaterial(0, bx - iW / 2, by - iH / 2, iW, iH, color_white, MAT.lock)
	else
		DrawImage(MAT.check, bx, by, RY(20) * flScale)
	end
end

local function DrawNodeLabel(tEntry, tStyle, cx, cy, iSize, bAbove, iSlide)
	local sNameFont, sPillFont = UI.Font(17, "Bold"), UI.Font(14, "Bold")
	local iIcon = tEntry.pillIcon and RY(24)
	local iNameH = draw.GetFontHeight(sNameFont)
	local iPillH = GetPillHeight(sPillFont, RY(4), iIcon)
	local iTotal = iNameH + RY(6) + iPillH
	local y = bAbove and cy - iSize / 2 - RY(10) - iTotal - iSlide or cy + iSize / 2 + RY(10) + iSlide

	draw.SimpleText(tEntry.name, sNameFont, cx, y, tStyle.locked and C.textSoft or C.ink, TEXT_ALIGN_CENTER)
	local iPillY = y + iNameH + RY(6) + iPillH / 2
	DrawPill(tEntry.pill, sPillFont, cx, iPillY, TEXT_ALIGN_CENTER, tStyle.pillBg, tStyle.pillText, RY(10), RY(4),
		tEntry.pillIcon, iIcon)
end

local function PaintNode(vNode, tState, w, h)
	local tEntry = vNode.Entry
	local tStyle = STATES[tEntry.state]
	local flTime = RealTime()
	local flAppear = Progress(vNode.AppearAt, NODE_POP)
	if flAppear <= 0 then return end

	local flPop = UI.EaseOutBack(flAppear)
	vNode.Hover = UI.Approach(vNode.Hover, vNode:IsHovered() and 1 or 0, HOVER_SPEED)
	vNode.Select = UI.Approach(vNode.Select, tState.selected == vNode.Index and 1 or 0, SELECT_SPEED)

	local cx, cy = w / 2, h / 2
	local iSize = RY(Lerp(vNode.Select, NODE, NODE_SELECTED)) * (1 + vNode.Hover * 0.05) * flPop
	local old = DisableClipping(true)

	if vNode.Select > 0.01 then
		local flPulse = 0.85 + 0.15 * math.sin(flTime * PULSE_SPEED)
		DrawGlow(cx, cy, iSize * 1.47, tEntry.color, 255 * 0.5 * vNode.Select * flPulse)
	end

	Draw.Shadow(RNDX, iSize / 2, cx - iSize / 2, cy - iSize / 2, iSize, iSize, C.shadowCard, RY(4), RY(8))
	RNDX.DrawCircle(cx, cy, iSize, tStyle.locked and C_LOCKED_BG or color_white)
	RNDX.DrawCircleOutlined(cx, cy, iSize, tStyle.locked and C_RING_LOCKED or tEntry.color,
		Lerp(vNode.Select, RY(5), RY(8)) * flPop)

	local flFloat = tStyle.locked and 0 or math.sin(flTime * FLOAT_SPEED + vNode.Index) * RY(2)
	DrawImage(tEntry.mat, cx, cy - iSize * 0.02 + flFloat, iSize * 0.82, tStyle.locked and C_IMAGE_LOCKED or color_white)

	local flBadgePulse = tEntry.state == "available" and (flTime * 0.8 + vNode.Index * 0.13) % 1 or nil
	DrawBadge(tStyle, cx + iSize / 2 * DIAGONAL, cy - iSize / 2 * DIAGONAL, flPop, flBadgePulse)
	DrawNodeLabel(tEntry, tStyle, cx, cy, iSize, vNode.Dir < LABEL_ABOVE_DY, (1 - Draw.EaseOut(flAppear)) * RY(12))

	DisableClipping(old)
end

local function CreateNodes(vAltar, tState)
	local iSize = RY(NODE_SELECTED)
	for i, tEntry in ipairs(tState.evolutions) do
		local tPos = tState.layout.nodes[i]
		local vNode = vAltar:Add("Aeris:Button")
		vNode:SetText("")
		vNode:SetSize(iSize, iSize)
		vNode:SetPos(tPos.x - iSize / 2, tPos.y - iSize / 2)
		vNode.Entry = tEntry
		vNode.Index = i
		vNode.Dir = tPos.dy
		vNode.Hover = 0
		vNode.Select = 0
		vNode.AppearAt = tState.openTime + OPEN_DELAY + NODE_STAGGER * i
		vNode.Paint = function(self, w, h)
			PaintNode(self, tState, w, h)
		end
		vNode.DoClick = function()
			SelectEvolution(tState, i)
		end
		tState.nodes[i] = vNode
	end
end

local function PaintHero(tState, tEntry, w, h)
	local flTime = RealTime()
	ApproachColor(tState.heroTop, tEntry.heroTop)
	ApproachColor(tState.heroBottom, tEntry.heroBottom)
	UI.Gradient(RNDX, RY(22), 0, 0, w, h, tState.heroTop, tState.heroBottom)

	local cx, cy = RY(262), RY(140)
	local flBreath = 1 + 0.04 * math.sin(flTime * 1.5)
	RNDX.DrawCircle(cx, cy, RY(360) * flBreath, C_HERO_CIRCLE)
	RNDX.DrawCircle(cx, cy, RY(230) * (2 - flBreath), C_HERO_CIRCLE)
	DrawSparkles(HERO_STARS, color_white, 255 * 0.8)

	local flSwap = Progress(tState.selectTime, SWAP_DURATION)
	cHeroImage.a = 255 * math.min(flSwap * 2, 1)
	local iImage = RY(232) * (0.7 + 0.3 * UI.EaseOutBack(flSwap))
	DrawImage(tEntry.mat, cx, RY(128) + math.sin(flTime * FLOAT_SPEED) * RY(5), iImage, cHeroImage)

	local sFont = UI.Font(15, "Bold")
	local iPillH = GetPillHeight(sFont, RY(6))
	DrawPill(tEntry.typeName, sFont, RY(18), RY(18) + iPillH / 2, TEXT_ALIGN_LEFT, C_WHITE_25, color_white, RY(14), RY(6))
end

local function PaintTransformation(tState, tEntry, x, y, w, h)
	local tFrom = tState.from
	local iDisc, iImage = RY(56), RY(48)
	local cy = y + h / 2
	RNDX.Draw(RY(15), x, y, w, h, C.surface)

	local iFromX = x + RY(16)
	RNDX.DrawCircle(iFromX + iDisc / 2, cy, iDisc, color_white)
	DrawImage(tFrom.mat, iFromX + iDisc / 2, cy, iImage)
	local iFromEnd = iFromX + iDisc + RY(10)
	iFromEnd = iFromEnd + DrawTwoLines(tFrom.name, "Nv. " .. tFrom.level, iFromEnd, cy)

	local sNameFont, sSubFont = UI.Font(16, "Bold"), UI.Font(13, "Medium")
	local iTextW = math.max(Argon:GetTextWidth(tEntry.name, sNameFont), Argon:GetTextWidth(tEntry.targetSub, sSubFont))
	local iToX = x + w - RY(16) - iTextW - RY(10) - iDisc
	RNDX.DrawCircle(iToX + iDisc / 2, cy, iDisc, color_white)
	DrawImage(tEntry.mat, iToX + iDisc / 2, cy, iImage)
	DrawTwoLines(tEntry.name, tEntry.targetSub, iToX + iDisc + RY(10), cy)

	local iMid = (iFromEnd + iToX) / 2
	local flTime = RealTime()
	for k = 0, 2 do
		cChevron.a = 255 * (0.3 + 0.7 * (0.5 + 0.5 * math.sin(flTime * CHEVRON_SPEED - k * 0.9)))
		draw.SimpleText("›", UI.Font(32, "Bold"), iMid + (k - 1) * RY(8), cy, cChevron, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function PaintCondition(tCondition, x, y, w, h, flBar)
	local bOk = tCondition.ok
	local iBorder = bOk and RY(2) or math.max(RY(1.5), 1)
	RNDX.Draw(RY(15), x, y, w, h, bOk and C_GREEN or C_FIELD)
	RNDX.Draw(RY(15) - iBorder, x + iBorder, y + iBorder, w - iBorder * 2, h - iBorder * 2, color_white)

	local iBox = RY(52)
	local iBoxX, iBoxY = x + RY(14), y + h / 2 - iBox / 2
	RNDX.Draw(RY(13), iBoxX, iBoxY, iBox, iBox, C.surface)
	if tCondition.mat then
		DrawImage(tCondition.mat, iBoxX + iBox / 2, iBoxY + iBox / 2, RY(40) * (tCondition.matColor and 0.6 or 1),
			tCondition.matColor)
	else
		draw.SimpleText(tCondition.label, UI.Font(18, "Bold"), iBoxX + iBox / 2, iBoxY + iBox / 2, C.brand,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	DrawPill(tCondition.pill, UI.Font(14, "Bold"), x + w - RY(16), y + h / 2, TEXT_ALIGN_RIGHT,
		bOk and C_GREEN_SOFT or C_RED_SOFT, bOk and C_GREEN_TEXT or C_RED_TEXT, RY(12), RY(6))

	local sTitleFont, sSubFont = UI.Font(17, "Bold"), UI.Font(13, "Medium")
	local iTitleH, iSubH = draw.GetFontHeight(sTitleFont), draw.GetFontHeight(sSubFont)
	local iBlockH = iTitleH + RY(4) + iSubH + (tCondition.progress and RY(12) or 0)
	local iTextX = iBoxX + iBox + RY(14)
	local iTextY = y + h / 2 - iBlockH / 2
	draw.SimpleText(tCondition.title, sTitleFont, iTextX, iTextY, C.ink)
	draw.SimpleText(tCondition.sub, sSubFont, iTextX, iTextY + iTitleH + RY(4), C.muted)

	if not tCondition.progress then return end

	local iBarW, iBarH = RY(300), RY(8)
	local iBarY = iTextY + iBlockH - iBarH
	RNDX.Draw(iBarH / 2, iTextX, iBarY, iBarW, iBarH, C_SURFACE_HEAD)
	local iFill = iBarW * tCondition.progress * flBar
	if iFill >= 1 then
		RNDX.Draw(iBarH / 2, iTextX, iBarY, math.max(iFill, iBarH), iBarH, tCondition.color)
	end
end

local function PaintDetail(tState, tEntry, w, h)
	UI.DrawCard(RNDX, 0, 0, w, h, C_CARD)
	if not tEntry then
		draw.SimpleText("Aucune évolution", UI.Font(28, "Bold"), w / 2, h / 2 - RY(16), C.ink, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_BOTTOM)
		draw.SimpleText("Ce Pokémon a atteint sa forme finale.", UI.Font(16, "Medium"), w / 2, h / 2, C.textSoft,
			TEXT_ALIGN_CENTER)

		return
	end

	local iPad = RY(DETAIL_PAD)
	local iInnerW = w - iPad * 2
	local flSwap = Draw.EaseOut(Progress(tState.selectTime, SWAP_DURATION))
	local iSlide = (1 - flSwap) * RY(12)
	tState.bar = UI.Approach(tState.bar, 1, BAR_SPEED)

	surface.SetAlphaMultiplier(flSwap)
	draw.SimpleText(tEntry.name, UI.Font(40, "Bold"), iPad + iSlide, RY(298), C.ink)
	draw.SimpleText(tEntry.subtitle, UI.Font(16, "Medium"), iPad + iSlide, RY(350), C.textSoft)
	surface.SetAlphaMultiplier(1)

	PaintTransformation(tState, tEntry, iPad, RY(390), iInnerW, RY(84))

	local sKeptFont = UI.Font(14, "SemiBold")
	RNDX.DrawMaterial(0, iPad, RY(495), RY(16), RY(16), C.brand, MAT.check)
	draw.SimpleText(KEPT_TEXT, sKeptFont, iPad + RY(24), RY(503), C.textSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Conditions", UI.Font(18, "Bold"), iPad, RY(532), C.ink)

	for i, tCondition in ipairs(tEntry.conditions) do
		local y = RY(CONDITION_Y) + (i - 1) * RY(CONDITION_H + CONDITION_GAP)
		PaintCondition(tCondition, iPad, y, iInnerW, RY(CONDITION_H), Draw.EaseOut(tState.bar))
	end

	draw.SimpleText(tEntry.caption, UI.Font(13, "Medium"), w / 2, RY(816), C.muted, TEXT_ALIGN_CENTER)
end

local function PaintCta(vCta, tEntry, w, h)
	local bEnabled = tEntry.canAct
	vCta.Hover = UI.Approach(vCta.Hover, (bEnabled and vCta:IsHovered()) and 1 or 0, HOVER_SPEED)
	local sFont = UI.Font(20, "Bold")
	local iRadius = RY(30)

	if not bEnabled then
		RNDX.Draw(iRadius, 0, 0, w, h, C_SURFACE_HEAD)
		draw.SimpleText(tEntry.cta, sFont, w / 2, h / 2, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	local flTime = RealTime()
	local iY = -vCta.Hover * RY(2)
	local old = DisableClipping(true)
	Draw.Shadow(RNDX, iRadius, 0, iY, w, h, C_CTA_SHADOW, RY(4) + vCta.Hover * RY(2), RY(12))

	Argon:StencilMask(function()
		RNDX.Draw(iRadius, 0, iY, w, h, color_white)
	end, function()
		UI.HorizontalGradient(RNDX, 0, 0, iY, w, h, C_RING, C.brandStrong)

		local iBand = RY(180)
		local flPhase = (flTime % SHIMMER_PERIOD) / SHIMMER_PERIOD
		surface.SetMaterial(MAT.glow)
		surface.SetDrawColor(255, 255, 255, 255 * (0.3 + 0.15 * vCta.Hover))
		surface.DrawTexturedRect(-iBand + (w + iBand * 2) * flPhase - iBand / 2, iY - h / 2, iBand, h * 2)
	end)

	local iSparkle = RY(20)
	local iContentW = iSparkle + RY(10) + Argon:GetTextWidth(tEntry.cta, sFont)
	local x = w / 2 - iContentW / 2
	UI.DrawSparkle(x + iSparkle / 2, iY + h / 2, iSparkle * (1 + 0.15 * math.sin(flTime * 3)), color_white, flTime * 40)
	draw.SimpleText(tEntry.cta, sFont, x + iSparkle + RY(10), iY + h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	DisableClipping(old)
end

local function CreateDetail(vFrame, tState)
	local iPad = RY(DETAIL_PAD)
	local vDetail = vFrame:Add("EditablePanel")
	vDetail:SetSize(RY(DETAIL_W), RY(PANEL_H))
	vDetail:SetPos(RY(DETAIL_X), RY(PANEL_Y) + RY(24))
	vDetail:MoveTo(RY(DETAIL_X), RY(PANEL_Y), 0.45, 0, 0.3)
	vDetail.Paint = function(_, w, h)
		PaintDetail(tState, tState.evolutions[tState.selected], w, h)
	end

	if #tState.evolutions == 0 then return end

	local vHero = vDetail:Add("EditablePanel")
	vHero:SetPos(iPad, iPad)
	vHero:SetSize(RY(DETAIL_W) - iPad * 2, RY(HERO_H))
	vHero.Paint = function(_, w, h)
		PaintHero(tState, tState.evolutions[tState.selected], w, h)
	end

	local vCta = vDetail:Add("Aeris:Button")
	vCta:SetText("")
	vCta:SetPos(iPad, RY(CTA_Y))
	vCta:SetSize(RY(DETAIL_W) - iPad * 2, RY(CTA_H))
	vCta.Hover = 0
	vCta.Paint = function(self, w, h)
		PaintCta(self, tState.evolutions[tState.selected], w, h)
	end
	vCta.Think = function(self)
		self:SetCursor(tState.evolutions[tState.selected].canAct and "hand" or "no")
	end
	vCta.DoClick = function()
		local tEntry = tState.evolutions[tState.selected]
		if not tEntry.canAct or tState.sent then return end

		tState.sent = true
		net.Start("Aeris.Evolution:Request")
			net.WriteString(tEntry.id)
		net.SendToServer()
		vFrame:Remove()
	end
end

local function CreateCloseButton(vFrame)
	local iSize = RY(56)
	local vClose = vFrame:Add("Aeris:Button")
	vClose:SetText("")
	vClose:SetSize(iSize, iSize)
	vClose:SetPos(vFrame:GetWide() - RY(40) - iSize, RY(44))
	vClose.Hover = 0
	vClose.Paint = function(self, w, h)
		self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, HOVER_SPEED)
		UI.DrawCard(RNDX, 0, 0, w, h, color_white, RY(13))

		local iIcon = RY(26)
		local cIcon = self:IsHovered() and C_CLOSE_HOVER or C.ink
		surface.SetMaterial(MAT.close)
		surface.SetDrawColor(cIcon)
		surface.DrawTexturedRectRotated(w / 2, h / 2, iIcon, iIcon, self.Hover * 90)
	end
	vClose.DoClick = function()
		vFrame:Remove()
	end
end

function Aeris.Evolution:OpenInterface()
	if IsValid(self.vFrame) then
		self.vFrame:Remove()
	end

	RNDX = Argon.RNDX
	if not RNDX then return end

	UI = Aeris.Shop.UI
	Draw = UI.Draw
	C = UI.Colors
	LoadMaterials()

	local tState = BuildState()
	local vFrame = vgui.Create("Aeris:Frame")
	self.vFrame = vFrame
	vFrame:SetSize(RY(WINDOW_W), RY(WINDOW_H))
	vFrame:Center()
	vFrame:MakePopup()
	vFrame:SetAlpha(0)
	vFrame:AlphaTo(255, OPEN_FADE)
	Aeris:DrawBackground(vFrame)
	vFrame.Paint = function(_, w, h)
		PaintWindow(tState, w, h)
	end

	local vAltar = vFrame:Add("EditablePanel")
	vAltar:SetPos(RY(ALTAR_X), RY(PANEL_Y))
	vAltar:SetSize(RY(ALTAR_W), RY(PANEL_H))
	vAltar.Paint = function(_, w, h)
		PaintAltar(tState, w, h)
	end

	CreateNodes(vAltar, tState)
	CreateDetail(vFrame, tState)
	CreateCloseButton(vFrame)
end

Aeris.Bind:RegisterAction("evolution_menu_open", function()
	if IsValid(Aeris.Evolution.vFrame) then
		Aeris.Evolution.vFrame:Remove()
		return
	end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or pLocal:GetCharacterType() ~= "pokemon" then return end

	Aeris.Evolution:OpenInterface()
end)

