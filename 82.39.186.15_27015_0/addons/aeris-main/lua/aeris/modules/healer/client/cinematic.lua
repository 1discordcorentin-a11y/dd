-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/healer/client/cinematic.lua
Aeris.Healer.Cinematic = Aeris.Healer.Cinematic or {}

local CINEMATIC = Aeris.Healer.Cinematic
local CFG = Aeris.Healer.Config
local Smooth = Aeris.Healer.Scene.Smooth

local WIPE_CLOSE = 0.4
local WIPE_HOLD = 0.12
local WIPE_OPEN = 0.45
local SKIP_DELAY = 1
local CAMERA_MARGIN = 5
local PANEL_MARGIN = 36
local PANEL_RADIUS = 22
local PANEL_PADDING = 22
local PANEL_HEADER = 48
local COLUMNS = 3
local CELL_W, CELL_H = 256, 78
local CELL_GAP_X, CELL_GAP_Y = 20, 10
local CELL_ICON = 72
local TYPEWRITER_CPS = 50
local BUBBLE_W, BUBBLE_H = 860, 156
local HEAL_CARD_DELAY = 0.3
local HEAL_CARD_STEP = 0.22
local HEAL_CARD_TIME = 1.1
local UP = Vector(0, 0, 1)

local COLOR_WIPE = Color(28, 123, 236)
local COLOR_WIPE_DARK = Color(20, 98, 200)
local COLOR_WHITE = Color(249, 250, 253)
local COLOR_WHITE_DARK = Color(231, 242, 253)
local COLOR_INK = Color(11, 34, 82)
local COLOR_ACCENT = Color(221, 247, 28)
local COLOR_TRACK = Color(11, 34, 82, 30)
local COLOR_DONE = Color(47, 191, 113)

local function GetTeamCards(tPatients)
	local tCards = {}

	for _, tPatient in ipairs(tPatients) do
		local pPokemon = tPatient.pPokemon
		if not IsValid(pPokemon) then continue end

		local sId = pPokemon:GetCharacterID()
		local tPokemon = Aeris.Config.Pokemons[sId]
		tCards[#tCards + 1] = {
			sId = sId,
			sName = tPokemon and tPokemon.name or sId,
			iLevel = pPokemon:GetAerisPokemonLevel(),
			bFainted = tPatient.bFainted,
			iHealth = tPatient.iHealth,
			iMaxHealth = tPatient.iMaxHealth,
		}
	end

	return tCards
end

function CINEMATIC:IsActive()
	return self.bCamera == true
end

function CINEMATIC:Wipe(fnClosed)
	self.flWipe = RealTime()
	self.fnClosed = fnClosed
end

function CINEMATIC:Start(tScene)
	self.tScene = tScene
	self.tCards = GetTeamCards(tScene.tPatients)
	self.bEnding = false
	self.iHealth = LocalPlayer():Health()

	self:Wipe(function()
		Aeris.NPC:CloseDialogNow()
		Aeris.NPC.bDialogCamera = true
		self.bCamera = true
		self.tShot = nil

		local vecEyes = LocalPlayer():EyePos()
		LocalPlayer():SetEyeAngles(Angle(0, (tScene.vecHome - vecEyes):Angle().y, 0))
	end)
end

function CINEMATIC:Finish()
	if self.bEnding then return end

	self.bEnding = true
	local tScene = self.tScene
	self:Wipe(function()
		self:Abort(tScene)
		Aeris.Healer.Scene:Release(tScene)
	end)
end

function CINEMATIC:Abort(tScene)
	if self.tScene ~= tScene then return end

	if self.bCamera then Aeris.NPC.bDialogCamera = false end
	self.bCamera = false
	self.tScene = nil
	self.tShot = nil
	if self.bEnding then return end

	self.flWipe = nil
	self.fnClosed = nil
end

local function GetClearance(vecLook, vecCam)
	return util.TraceHull({
		start = vecLook,
		endpos = vecCam,
		mins = Vector(-CAMERA_MARGIN, -CAMERA_MARGIN, -CAMERA_MARGIN),
		maxs = Vector(CAMERA_MARGIN, CAMERA_MARGIN, CAMERA_MARGIN),
		mask = MASK_SOLID_BRUSHONLY,
	})
end

local function PickSide(vecLook, vecCenter, vecSide, vecOffset)
	local trRight = GetClearance(vecLook, vecCenter + vecSide + vecOffset)
	local trLeft = GetClearance(vecLook, vecCenter - vecSide + vecOffset)

	return trLeft.Fraction > trRight.Fraction and -1 or 1
end

local function GetPeople(tScene)
	local vecPlayer = tScene.pPlayer:GetPos()
	local vecDir = tScene.vecHome - vecPlayer
	vecDir.z = 0
	local flDistance = vecDir:Length()
	vecDir:Normalize()

	return vecPlayer, vecDir, vecDir:Cross(UP), flDistance
end

local SHOTS = {
	give = {
		flFov = 46,
		fnSetup = function(tScene, tShot)
			local vecPlayer, vecDir, vecSide, flDistance = GetPeople(tScene)
			tShot.vecCenter = vecPlayer + vecDir * flDistance * 0.5
			tShot.vecOffset = vecSide * (flDistance * 0.6 + 88) - vecDir * 34
			tShot.iSide = PickSide(tShot.vecCenter + UP * 46, tShot.vecCenter, tShot.vecOffset, UP * 54)
		end,
		fnView = function(_, tShot, flAge)
			local flPush = 1 - math.min(flAge, 4) * 0.045
			local vecLook = tShot.vecCenter + UP * 45

			return tShot.vecCenter + tShot.vecOffset * tShot.iSide * flPush + UP * 55, vecLook
		end,
	},
	walk = {
		flFov = 52,
		fnSetup = function(tScene, tShot)
			local vecDir = tScene.vecStand - tScene.vecHome
			vecDir.z = 0
			vecDir:Normalize()
			tShot.vecCenter = LerpVector(0.6, tScene.vecHome, tScene.vecStand)
			tShot.vecOffset = vecDir:Cross(UP) * 105 + vecDir * 45
			tShot.iSide = PickSide(tShot.vecCenter + UP * 46, tShot.vecCenter, tShot.vecOffset, UP * 52)
		end,
		fnView = function(tScene, tShot)
			local vecLook = LerpVector(0.7, tShot.vecCenter, tScene.vecNurse) + UP * 43

			return tShot.vecCenter + tShot.vecOffset * tShot.iSide + UP * 50, vecLook
		end,
	},
	place = {
		flFov = 47,
		fnView = function(tScene, _, flAge)
			local eMachine = tScene.eMachine

			return eMachine:LocalToWorld(Vector(11 - flAge, 58 - flAge * 2, 70 - flAge)),
				eMachine:LocalToWorld(Vector(24, 6, 44))
		end,
	},
	heal = {
		flFov = 44,
		bHideNurse = true,
		fnView = function(tScene, _, flAge)
			local eMachine = tScene.eMachine
			local vecCam = Vector(76 - flAge * 4, 8.7 - 14 + flAge * 5, 66 - flAge)

			return eMachine:LocalToWorld(vecCam), eMachine:LocalToWorld(Vector(4, 8.7, 31))
		end,
	},
	back = {
		flFov = 48,
		fnSetup = function(tScene, tShot)
			local vecPlayer, vecDir, vecSide = GetPeople(tScene)
			tShot.vecCenter = vecPlayer - vecDir * 52
			tShot.vecOffset = vecSide * 36
			tShot.iSide = PickSide(vecPlayer + UP * 56, tShot.vecCenter, tShot.vecOffset, UP * 64)
		end,
		fnView = function(tScene, tShot, flAge)
			local _, vecDir = GetPeople(tScene)
			local vecCam = tShot.vecCenter + tShot.vecOffset * tShot.iSide + vecDir * math.min(flAge, 5) * 3

			return vecCam + UP * 63, LerpVector(0.55, tScene.vecHome, tScene.vecNurse) + UP * 47
		end,
	},
}

local function GetShotName(tTimes, flTime)
	if flTime < tTimes.turn + 0.25 then return "give" end
	if flTime < tTimes.arrive then return "walk" end
	if flTime < tTimes.drawerIn + 0.15 then return "place" end
	if flTime < tTimes.collect then return "heal" end

	return "back"
end

local function UpdateShot(tScene, flTime)
	local sName = GetShotName(tScene.tTimes, flTime)
	local tShot = CINEMATIC.tShot
	if tShot and tShot.sName == sName then return tShot end

	tShot = {sName = sName, tDef = SHOTS[sName], flStart = flTime}
	if tShot.tDef.fnSetup then tShot.tDef.fnSetup(tScene, tShot) end
	tScene.bHideNurse = tShot.tDef.bHideNurse == true
	if IsValid(tScene.eNurse) then tScene.eNurse:SetNoDraw(tScene.bHideNurse) end
	CINEMATIC.tShot = tShot

	return tShot
end

hook.Add("CalcView", "Aeris.Healer:Cinematic", function(pPlayer)
	local tScene = CINEMATIC.tScene
	if not CINEMATIC.bCamera or not tScene or not IsValid(tScene.eMachine) or pPlayer ~= LocalPlayer() then return end

	local flTime = CurTime() - tScene.flStart
	local tShot = UpdateShot(tScene, flTime)
	local vecCam, vecLook = tShot.tDef.fnView(tScene, tShot, flTime - tShot.flStart)
	local tr = GetClearance(vecLook, vecCam)
	if tr.Hit and not tr.StartSolid then vecCam = tr.HitPos end

	return {
		origin = vecCam,
		angles = (vecLook - vecCam):Angle(),
		fov = tShot.tDef.flFov,
		drawviewer = true,
	}
end)

hook.Add("CreateMove", "Aeris.Healer:Cinematic", function(cmd)
	local tScene = CINEMATIC.tScene
	if not tScene then return end

	if cmd:KeyDown(IN_JUMP) and CurTime() - tScene.flStart > SKIP_DELAY then CINEMATIC:Finish() end
	cmd:ClearButtons()
	cmd:ClearMovement()
end)

hook.Add("InputMouseApply", "Aeris.Healer:Cinematic", function()
	if CINEMATIC.bCamera then return true end
end)

hook.Add("PrePlayerDraw", "Aeris.Healer:Cinematic", function(pPlayer)
	if CINEMATIC.bCamera and pPlayer ~= LocalPlayer() then return true end
end)

hook.Add("HUDShouldDraw", "Aeris.Healer:Cinematic", function()
	if CINEMATIC.bCamera then return false end
end)

local fnShouldDraw = Aeris.HUD.ShouldDraw

function Aeris.HUD.ShouldDraw()
	if CINEMATIC.bCamera then return false end

	return fnShouldDraw()
end

local function UpdateWipe()
	if not CINEMATIC.flWipe then return end

	local flAge = RealTime() - CINEMATIC.flWipe
	if flAge >= WIPE_CLOSE and CINEMATIC.fnClosed then
		local fnClosed = CINEMATIC.fnClosed
		CINEMATIC.fnClosed = nil
		fnClosed()
	end

	if flAge > WIPE_CLOSE + WIPE_HOLD + WIPE_OPEN then CINEMATIC.flWipe = nil end
end

hook.Add("Think", "Aeris.Healer:Cinematic", function()
	UpdateWipe()

	local tScene = CINEMATIC.tScene
	if not tScene or CINEMATIC.bEnding then return end

	local pLocal = LocalPlayer()
	local bAttacked = pLocal:Health() < CINEMATIC.iHealth
	if not pLocal:Alive() or pLocal:InPVP() or bAttacked then
		CINEMATIC:Abort(tScene)
		Aeris.Healer.Scene:Release(tScene)
		return
	end

	if CurTime() - tScene.flStart >= tScene.tTimes.stop then CINEMATIC:Finish() end
end)

local function DrawWipe(w, h)
	if not CINEMATIC.flWipe then return end

	local flAge = RealTime() - CINEMATIC.flWipe
	local flClosed = Smooth(flAge, 0, WIPE_CLOSE) - Smooth(flAge, WIPE_CLOSE + WIPE_HOLD, WIPE_OPEN)
	if flClosed <= 0 then return end

	local RNDX = Argon.RNDX
	local flHalf = h * 0.5
	local flOffset = (1 - flClosed) * (flHalf + h * 0.18)
	local flBand = h * 0.035
	local flTop, flBottom = flHalf - flOffset, flHalf + flOffset
	local flRadius = h * 0.13

	surface.SetDrawColor(COLOR_WIPE)
	surface.DrawRect(0, flTop - flHalf, w, flHalf)
	surface.SetDrawColor(COLOR_WIPE_DARK)
	surface.DrawRect(0, flTop - h * 0.09, w, h * 0.09)
	surface.SetDrawColor(COLOR_WHITE)
	surface.DrawRect(0, flBottom, w, flHalf + 1)
	surface.SetDrawColor(COLOR_WHITE_DARK)
	surface.DrawRect(0, flBottom, w, h * 0.07)
	surface.SetDrawColor(COLOR_INK)
	surface.DrawRect(0, flTop - flBand, w, flBand)
	surface.DrawRect(0, flBottom, w, flBand)

	local flButton = math.Clamp((flClosed - 0.55) / 0.45, 0, 1)
	if flButton <= 0 then return end

	RNDX.DrawCircle(w * 0.5, flHalf, flRadius * 2 * flButton, COLOR_INK)
	RNDX.DrawCircle(w * 0.5, flHalf, flRadius * 1.42 * flButton, COLOR_WHITE)
	RNDX.DrawCircle(w * 0.5, flHalf, flRadius * 0.95 * flButton, COLOR_INK)
	RNDX.DrawCircle(w * 0.5, flHalf, flRadius * 0.82 * flButton, flClosed > 0.98 and COLOR_ACCENT or COLOR_WHITE)
end

local function DrawPanel(iX, iY, iW, iH)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	RNDX.DrawShadows(RY(PANEL_RADIUS), iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(PANEL_RADIUS), iX, iY, iW, iH, tColors.Panel)
end

local function DrawPill(sText, iRight, iCenterY, colBack)
	local sFont = Aeris.HUD.Font(13, "SemiBold")
	local iW, iH = Argon:GetTextWidth(sText, sFont) + RY(20), draw.GetFontHeight(sFont) + RY(6)

	Argon.RNDX.Draw(iH / 2, iRight - iW, iCenterY - iH / 2, iW, iH, colBack)
	draw.SimpleText(sText, sFont, iRight - iW / 2, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawCell(tCard, iX, iY, flHealed)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local iIcon, iPad = RY(CELL_ICON), RY(7)
	local iCenterX, iCenterY = iX + iIcon / 2, iY + RY(CELL_H) / 2
	local iHealth = Lerp(flHealed, tCard.iHealth, tCard.iMaxHealth)
	local flRatio = math.Clamp(iHealth / tCard.iMaxHealth, 0, 1)
	local colHealth = Aeris.HUD.GetHealthColor(flRatio)
	local bFainted = tCard.bFainted and flHealed <= 0

	RNDX.DrawCircle(iCenterX, iCenterY, iIcon, tColors.Surface)
	RNDX.DrawCircleOutlined(iCenterX, iCenterY, iIcon, flHealed >= 1 and COLOR_DONE or COLOR_TRACK, RY(3))
	Aeris.PokemonIcon:Draw(
		RNDX,
		tCard.sId,
		iCenterX - iIcon / 2 + iPad,
		iCenterY - iIcon / 2 + iPad,
		iIcon - iPad * 2,
		iIcon - iPad * 2,
		ColorAlpha(color_white, bFainted and 110 or 255)
	)

	local iTextX = iX + iIcon + RY(12)
	local iBarW, iBarH = iX + RY(CELL_W) - iTextX, RY(9)
	local iBarY = iCenterY - iBarH / 2 + RY(3)
	local sSmall = Aeris.HUD.Font(12, "Medium")
	draw.SimpleText(tCard.sName, Aeris.HUD.Font(16, "SemiBold"), iTextX, iBarY - RY(5), tColors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_BOTTOM)
	draw.SimpleText("Niv. " .. tCard.iLevel, sSmall, iTextX + iBarW, iBarY - RY(6), tColors.Muted, TEXT_ALIGN_RIGHT,
		TEXT_ALIGN_BOTTOM)

	RNDX.Draw(iBarH / 2, iTextX, iBarY, iBarW, iBarH, COLOR_TRACK)
	if flRatio > 0 then RNDX.Draw(iBarH / 2, iTextX, iBarY, math.max(iBarW * flRatio, iBarH), iBarH, colHealth) end

	local sHealth = bFainted and "K.O." or math.Round(iHealth) .. " / " .. tCard.iMaxHealth .. " PV"
	draw.SimpleText(sHealth, sSmall, iTextX, iBarY + iBarH + RY(3), bFainted and colHealth or tColors.Muted)
end

local function DrawTeam(w, h, flTime, tTimes)
	local flShow = Smooth(flTime, tTimes.drawerIn + 0.1, 0.45) - Smooth(flTime, tTimes.collect - 0.35, 0.35)
	local iCount = #CINEMATIC.tCards
	if flShow <= 0 or iCount == 0 then return end

	local iColumns = math.min(iCount, COLUMNS)
	local iRows = math.ceil(iCount / COLUMNS)
	local iPad, iHeader = RY(PANEL_PADDING), RY(PANEL_HEADER)
	local iCellW, iCellH = RY(CELL_W) + RY(CELL_GAP_X), RY(CELL_H) + RY(CELL_GAP_Y)
	local iW = math.max(iColumns * iCellW - RY(CELL_GAP_X) + iPad * 2, RY(440))
	local iH = iHeader + iRows * iCellH - RY(CELL_GAP_Y) + iPad * 1.5
	local iX = (w - iW) / 2
	local iY = h - (iH + RY(PANEL_MARGIN)) * flShow
	local bDone = flTime >= tTimes.healed
	local iHealed = 0

	surface.SetAlphaMultiplier(flShow)
	DrawPanel(iX, iY, iW, iH)

	for iCard, tCard in ipairs(CINEMATIC.tCards) do
		local flStart = tTimes.heal + HEAL_CARD_DELAY + (iCard - 1) * HEAL_CARD_STEP
		local flHealed = Smooth(flTime, flStart, HEAL_CARD_TIME)
		local iRow = math.floor((iCard - 1) / COLUMNS)
		local iInRow = math.min(iCount - iRow * COLUMNS, COLUMNS)
		local iRowX = iX + (iW - iInRow * iCellW + RY(CELL_GAP_X)) / 2
		if flHealed >= 1 then iHealed = iHealed + 1 end

		DrawCell(tCard, iRowX + (iCard - 1) % COLUMNS * iCellW, iY + iHeader + iRow * iCellH + iPad * 0.5, flHealed)
	end

	local iTitleY = iY + iPad * 0.5 + iHeader / 2
	draw.SimpleText(bDone and "Équipe en pleine forme !" or "Soin en cours...", Aeris.HUD.Font(20, "SemiBold"), iX + iPad,
		iTitleY, Aeris.HUD.Colors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	DrawPill(iHealed .. " / " .. iCount, iX + iW - iPad, iTitleY, bDone and COLOR_DONE or Aeris.HUD.Colors.Brand)
	surface.SetAlphaMultiplier(1)
end

local function DrawBubble(w, h, sLine, flAge, flAlpha)
	if flAlpha <= 0 then return end

	local UI = Aeris.NPC.UI
	local iW, iH = RY(BUBBLE_W), RY(BUBBLE_H)
	local iX, iY = (w - iW) / 2, h - iH - RY(44) + RY(24) * (1 - flAlpha)
	local iPad, iNameH = RY(32), RY(42)
	local sFont = Aeris:Font(31, "Medium")
	local sLabel = DarkRP.textWrap(sLine, sFont, iW - iPad * 2)
	local sVisible = utf8.sub(sLabel, 1, math.max(math.floor(flAge * TYPEWRITER_CPS), 1))

	surface.SetAlphaMultiplier(flAlpha)
	UI.DrawPanel(RY(PANEL_RADIUS), iX, iY, iW, iH)
	UI.DrawName(Aeris.NPC.Config["ent_aeris_npc_healer"].name, iX + iPad, iY - iNameH / 2, 27, iNameH)
	for iRow, sRow in ipairs(string.Explode("\n", sVisible)) do
		draw.SimpleText(sRow, sFont, iX + iPad, iY + RY(40) + (iRow - 1) * RY(40), Aeris.HUD.Colors.Text)
	end
	surface.SetAlphaMultiplier(1)
end

local function DrawSkipHint(w)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local sKeyFont, sFont = Aeris.HUD.Font(13, "SemiBold"), Aeris.HUD.Font(15, "Medium")
	local iKeyW, iTextW = Argon:GetTextWidth("Espace", sKeyFont) + RY(18), Argon:GetTextWidth("Passer", sFont)
	local iH, iPad = RY(44), RY(8)
	local iW = iPad + iKeyW + RY(10) + iTextW + RY(18)
	local iX, iY = w - iW - RY(40), RY(40)

	RNDX.Draw(RY(14), iX, iY, iW, iH, tColors.Panel)
	RNDX.Draw(RY(8), iX + iPad, iY + iPad, iKeyW, iH - iPad * 2, tColors.Surface)
	draw.SimpleText("Espace", sKeyFont, iX + iPad + iKeyW / 2, iY + iH / 2, tColors.Brand, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
	draw.SimpleText("Passer", sFont, iX + iPad + iKeyW + RY(10), iY + iH / 2, tColors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
end

local function DrawCinematic(w, h)
	local tScene = CINEMATIC.tScene
	if not CINEMATIC.bCamera or not tScene then return end

	local flTime = CurTime() - tScene.flStart
	local tTimes = tScene.tTimes

	DrawTeam(w, h, flTime, tTimes)
	DrawBubble(w, h, CFG.Lines.give, flTime - 0.9, Smooth(flTime, 0.8, 0.2) - Smooth(flTime, tTimes.turn + 0.1, 0.2))
	DrawBubble(w, h, CFG.Lines.back, flTime - tTimes.home, Smooth(flTime, tTimes.home - 0.1, 0.2))
	DrawSkipHint(w)
end

hook.Add("DrawOverlay", "Aeris.Healer:Cinematic", function()
	local w, h = ScrW(), ScrH()
	DrawCinematic(w, h)
	DrawWipe(w, h)
end)

