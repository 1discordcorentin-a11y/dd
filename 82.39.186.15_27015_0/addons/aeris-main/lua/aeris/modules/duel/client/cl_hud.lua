-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/duel/client/cl_hud.lua
local CFG = Aeris.Duel.Config
local STATES = Aeris.Duel.STATES
local ENDINGS = Aeris.Duel.ENDINGS
local DRAW = Aeris.Duel.DRAW

local CARD_W, CARD_H = 760, 92
local CARD_RADIUS = 24
local FIGHTER_Y, WATCHER_Y = 24, 126
local CLOCK_SIZE = 84
local SIDE_PAD = 28
local BAR_H = 14
local HEALTH_SPEED = 8
local TIME_WARNING = 20
local FIGHT_TIME = 1.2
local HINT_Y = 126
local HINT_CHECK = 0.3
local LINE_WIDTH = 5
local LINE_LIFT = 3
local FADE_SPEED = 4

local COLOR_WARNING = Color(229, 72, 77)
local COLOR_WINNER = Color(47, 191, 113)
local COLOR_LINE = Color(92, 177, 253, 220)
local COLOR_TRACK = Color(11, 34, 82, 30)

local ENDING_TEXTS = {
	[ENDINGS.Knockout] = "Adversaire hors de combat",
	[ENDINGS.Forfeit] = "Abandon",
	[ENDINGS.Exit] = "Sortie du terrain",
	[ENDINGS.Disconnect] = "Déconnexion",
	[ENDINGS.Character] = "Changement de personnage",
	[ENDINGS.Timeout] = "Temps écoulé, victoire aux points de vie",
	[ENDINGS.Unavailable] = "Pokémon indisponible",
}

local tHealth = {}
local iHintTerrain
local iLastSecond

local function drawText(sText, iSize, sWeight, iX, iY, cColor, iAlignX, iAlignY)
	draw.SimpleText(sText, Aeris.HUD.Font(iSize, sWeight), iX, iY, cColor, iAlignX, iAlignY or TEXT_ALIGN_CENTER)
end

local function drawPill(RNDX, sText, iY, cBack, cText, iSize)
	local iW = Argon:GetTextWidth(sText, Aeris.HUD.Font(iSize, "Bold")) + RY(44)
	local iH = RY(iSize + 26)
	RNDX.DrawShadows(iH / 2, ScrW() / 2 - iW / 2, iY, iW, iH, Aeris.HUD.Colors.Shadow, RY(8), RY(18))
	RNDX.Draw(iH / 2, ScrW() / 2 - iW / 2, iY, iW, iH, cBack)
	drawText(sText, iSize, "Bold", ScrW() / 2, iY + iH / 2, cText, TEXT_ALIGN_CENTER)
end

local function getHealth(tSide)
	local pFighter = tSide.fighter
	if IsValid(pFighter) == false then return 0 end

	local flTarget = math.Clamp(pFighter:Health() / math.max(pFighter:GetMaxHealth(), 1), 0, 1)
	tHealth[pFighter] = Lerp(math.min(1, FrameTime() * HEALTH_SPEED), tHealth[pFighter] or flTarget, flTarget)

	return tHealth[pFighter]
end

local function drawSide(RNDX, tSide, iX, iY, iW, bRight, bLocal)
	local tColors = Aeris.HUD.Colors
	local iAlign = bRight and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT
	local iOther = bRight and TEXT_ALIGN_LEFT or TEXT_ALIGN_RIGHT
	local iNameX, iOtherX = bRight and iX + iW or iX, bRight and iX or iX + iW
	local flHealth = getHealth(tSide)
	local sDetail = "Niv. " .. tSide.level .. (tSide.trainerName and " · " .. tSide.trainerName or "")
	local sNameFont = Aeris.HUD.Font(16, "Bold")

	drawText(Aeris.Police.UI.Fit(tSide.name, sNameFont, iW - RY(70)), 16, "Bold", iNameX, iY + RY(24),
		bLocal and tColors.Brand or tColors.Text, iAlign)
	drawText(math.ceil(flHealth * 100) .. " %", 14, "Bold", iOtherX, iY + RY(24), tColors.Text, iOther)

	local iBarH = RY(BAR_H)
	local iBarY = iY + RY(41)
	local iFill = flHealth > 0 and math.max(iBarH, iW * flHealth) or 0
	RNDX.Draw(iBarH / 2, iX, iBarY, iW, iBarH, COLOR_TRACK)
	RNDX.Draw(iBarH / 2, bRight and iX + iW - iFill or iX, iBarY, iFill, iBarH, Aeris.HUD.GetHealthColor(flHealth))
	drawText(Aeris.Police.UI.Fit(sDetail, Aeris.HUD.Font(13, "Medium"), iW), 13, "Medium", iNameX, iY + RY(72),
		tColors.Muted, iAlign)
end

local function drawCard(RNDX, tDuel, iSide)
	local tColors = Aeris.HUD.Colors
	local iW, iH = RY(CARD_W), RY(CARD_H)
	local iX, iY = ScrW() / 2 - iW / 2, RY(iSide and FIGHTER_Y or WATCHER_Y)
	local iClock, iPad = RY(CLOCK_SIZE), RY(SIDE_PAD)
	local iSideW = (iW - iClock) / 2 - iPad * 2
	local iLeft = iSide or 1

	RNDX.DrawShadows(RY(CARD_RADIUS), iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(CARD_RADIUS), iX, iY, iW, iH, tColors.Panel)
	drawSide(RNDX, tDuel.sides[iLeft], iX + iPad, iY, iSideW, false, iSide ~= nil)
	drawSide(RNDX, tDuel.sides[DRAW - iLeft], iX + iW - iPad - iSideW, iY, iSideW, true, false)

	local iLeftTime = math.max(0, math.ceil(tDuel.stateEnd - CurTime()))
	local bFight = tDuel.state == STATES.Fight
	local bWarning = bFight and iLeftTime <= TIME_WARNING
	local iCX, iCY = ScrW() / 2, iY + iH / 2
	RNDX.DrawCircle(iCX, iCY, iClock + RY(8), tColors.Surface)
	RNDX.DrawCircle(iCX, iCY, iClock, bWarning and COLOR_WARNING or tColors.Brand)
	drawText(bFight and string.FormattedTime(iLeftTime, "%01i:%02i") or "VS", 20, "Bold", iCX, iCY, color_white,
		TEXT_ALIGN_CENTER)

	return iY + iH
end

local function drawBigText(sText, cColor, flAlpha)
	surface.SetAlphaMultiplier(flAlpha)
	drawText(sText, 90, "ExtraBold", ScrW() / 2 + RY(3), ScrH() * 0.36 + RY(4), Aeris.HUD.Colors.Ink, TEXT_ALIGN_CENTER)
	drawText(sText, 90, "ExtraBold", ScrW() / 2, ScrH() * 0.36, cColor, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function drawCountdown(tDuel)
	local flLeft = tDuel.stateEnd - CurTime()
	local iSecond = math.max(1, math.ceil(flLeft))
	if iSecond ~= iLastSecond then
		iLastSecond = iSecond
		Aeris:PlaySound("common_select", 0.8)
	end

	drawBigText(tostring(iSecond), color_white, math.Clamp(0.35 + flLeft % 1, 0, 1))
end

local function getResultTitle(tDuel, iSide)
	if tDuel.winner == DRAW then return "Match nul", Aeris.HUD.Colors.Brand end
	if iSide == tDuel.winner then return "Victoire !", COLOR_WINNER end
	if iSide then return "Défaite", COLOR_WARNING end

	return tDuel.sides[tDuel.winner].name .. " remporte le duel", Aeris.HUD.Colors.Brand
end

local function getEndingText(tDuel, iSide)
	if tDuel.text then return tDuel.text end
	if tDuel.winner == DRAW and tDuel.ending == ENDINGS.Timeout then return "Temps écoulé, points de vie égaux" end
	if tDuel.ending == ENDINGS.Knockout and iSide and iSide ~= tDuel.winner then
		return "Hors de combat, tes points de vie sont rendus"
	end

	return ENDING_TEXTS[tDuel.ending]
end

local function drawResult(RNDX, tDuel, iSide)
	local tColors = Aeris.HUD.Colors
	local flLeft = tDuel.stateEnd - CurTime()
	local sTitle, cTitle = getResultTitle(tDuel, iSide)
	local sText = getEndingText(tDuel, iSide)
	local iTitleW = Argon:GetTextWidth(sTitle, Aeris.HUD.Font(38, "ExtraBold"))
	local iW = math.max(RY(520), iTitleW + RY(100), Argon:GetTextWidth(sText, Aeris.HUD.Font(16, "Medium")) + RY(100))
	local iH = RY(150)
	local iX, iY = ScrW() / 2 - iW / 2, ScrH() * 0.3

	surface.SetAlphaMultiplier(math.Clamp(math.min(CFG.ResultTime - flLeft, flLeft) * FADE_SPEED, 0, 1))
	RNDX.DrawShadows(RY(28), iX, iY, iW, iH, tColors.Shadow, RY(14), RY(30))
	RNDX.Draw(RY(28), iX, iY, iW, iH, tColors.Panel)
	RNDX.Draw(RY(3), ScrW() / 2 - RY(40), iY + iH - RY(20), RY(80), RY(6), cTitle)
	drawText(sTitle, 38, "ExtraBold", ScrW() / 2, iY + RY(54), cTitle, TEXT_ALIGN_CENTER)
	drawText(sText, 16, "Medium", ScrW() / 2, iY + RY(102), tColors.Text, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function drawFightInfo(RNDX, tDuel, iSide, iBottom)
	local flSinceStart = (tDuel.timeLimit or CFG.TimeLimit) - (tDuel.stateEnd - CurTime())
	if flSinceStart < FIGHT_TIME then
		drawBigText("COMBAT !", Aeris.HUD.Colors.BrandLight, 1 - flSinceStart / FIGHT_TIME)
	end
	if not iSide then return end

	local flExit = Aeris.Duel.flExitEnd - CurTime()
	if flExit > 0 and tDuel.sides[iSide].fighter == LocalPlayer() then
		return drawPill(RNDX, "Reviens sur le terrain : " .. math.ceil(flExit) .. " s", iBottom + RY(14),
			COLOR_WARNING, color_white, 20)
	end

	drawPill(RNDX, "!forfait pour arrêter le duel", iBottom + RY(12), Aeris.HUD.Colors.Panel,
		Aeris.HUD.Colors.Muted, 13)
end

function Aeris.Duel.DrawFight(RNDX, tDuel, iSide)
	local iBottom = drawCard(RNDX, tDuel, iSide)
	if tDuel.state == STATES.Countdown then return drawCountdown(tDuel) end
	if tDuel.state == STATES.Result then return drawResult(RNDX, tDuel, iSide) end

	drawFightInfo(RNDX, tDuel, iSide, iBottom)
end

timer.Create("aeris/duel/check-hint", HINT_CHECK, 0, function()
	local pLocal = LocalPlayer()
	if IsValid(pLocal) == false or pLocal:Alive() == false or not pLocal:GetCharacterType() then
		iHintTerrain = nil
	else
		iHintTerrain = Aeris.Duel:GetTerrainAt(pLocal:GetPos())
	end
end)

hook.Add("HUDPaint", "aeris/duel/draw-hud", function()
	local RNDX = Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() then return end

	local tDuel, _, iSide = Aeris.Duel:GetShown()
	if tDuel then return Aeris.Duel.DrawFight(RNDX, tDuel, iSide) end
	if not iHintTerrain or LocalPlayer():InPVP() then return end

	drawPill(RNDX, Aeris.Duel:GetTerrains()[iHintTerrain].name .. " : écris !duel pour défier un joueur", RY(HINT_Y),
		Aeris.HUD.Colors.Panel, Aeris.HUD.Colors.Text, 12)
end)

hook.Add("PostDrawTranslucentRenderables", "aeris/duel/draw-limits", function(bDepth, bSkybox)
	if bDepth or bSkybox or next(Aeris.Duel.Current) == nil then return end

	local tDuel, iTerrain = Aeris.Duel:GetShown()
	if not tDuel then return end

	local tTerrain = Aeris.Duel:GetTerrains()[iTerrain]
	local vHalf = tTerrain.half or CFG.HalfSize
	local flX, flY = vHalf.x, vHalf.y
	local vFirst = Aeris.Duel:ToWorld(tTerrain, Vector(-flX, -flY, LINE_LIFT))
	local vSecond = Aeris.Duel:ToWorld(tTerrain, Vector(flX, -flY, LINE_LIFT))
	local vThird = Aeris.Duel:ToWorld(tTerrain, Vector(flX, flY, LINE_LIFT))
	local vFourth = Aeris.Duel:ToWorld(tTerrain, Vector(-flX, flY, LINE_LIFT))

	render.SetColorMaterial()
	render.DrawBeam(vFirst, vSecond, LINE_WIDTH, 0, 1, COLOR_LINE)
	render.DrawBeam(vSecond, vThird, LINE_WIDTH, 0, 1, COLOR_LINE)
	render.DrawBeam(vThird, vFourth, LINE_WIDTH, 0, 1, COLOR_LINE)
	render.DrawBeam(vFourth, vFirst, LINE_WIDTH, 0, 1, COLOR_LINE)
end)

