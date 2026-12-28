-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/duel/client/cl_ranking.lua
local CFG = Aeris.Duel.Config

local CARD_W, CARD_H = 1020, 648
local CARD_SCALE = 0.4
local HEADER_H = 132
local FOOTER_H = 56
local PAD = 28
local ROW_GAP = 8
local MEDAL_SIZE = 58
local BOARD_BOTTOM = 175
local BOARD_HALF_DEPTH = 5
local FRAME_BORDER = 7
local FACE_GAP = 0.6
local POST_X = 150
local POST_HALF = 6
local POST_SINK = 60
local DRAW_DISTANCE = 3200
local FADE_DISTANCE = 500
local FREE_NAME = "Place libre"
local RULE_TEXT = "Une victoire comptée par jour contre le même adversaire"

local COLOR_FRAME = Color(11, 34, 82)
local MEDALS = {Color(242, 176, 30), Color(158, 173, 191), Color(201, 128, 74)}

local HALF_W, HALF_H = CARD_W * CARD_SCALE / 2, CARD_H * CARD_SCALE / 2
local BOARD_CENTER = Vector(0, 0, BOARD_BOTTOM + HALF_H)
local FRAME_MAXS = Vector(HALF_W + FRAME_BORDER, BOARD_HALF_DEPTH, HALF_H + FRAME_BORDER)
local POST_MINS = Vector(-POST_HALF, -POST_HALF, -POST_SINK)
local POST_MAXS = Vector(POST_HALF, POST_HALF, BOARD_BOTTOM - FRAME_BORDER)

local tRankings = {}
local tBases = {}

net.Receive("Aeris.Duel:Ranking", function()
	local iTerrain = net.ReadUInt(4)
	local tRows = {}
	for i = 1, net.ReadUInt(4) do
		tRows[i] = {name = net.ReadString(), wins = net.ReadUInt(16)}
	end
	tRankings[iTerrain] = tRows
end)

local function drawText(sText, iSize, sWeight, iX, iY, cColor, iAlign)
	draw.SimpleText(sText, Aeris.HUD.Font(iSize, sWeight), iX, iY, cColor, iAlign, TEXT_ALIGN_CENTER)
end

local function drawRow(iRank, tRow, iX, iY, iW, iH)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local iCY, iMedal = iY + iH / 2, RY(MEDAL_SIZE)
	local iNameX = iX + iH + RY(12)
	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Surface)
	RNDX.DrawCircle(iX + iH / 2, iCY, iMedal, MEDALS[iRank] or color_white)
	drawText(iRank, 30, "Bold", iX + iH / 2, iCY, MEDALS[iRank] and color_white or tColors.Muted, TEXT_ALIGN_CENTER)
	if not tRow then return drawText(FREE_NAME, 36, "Medium", iNameX, iCY, tColors.Muted, TEXT_ALIGN_LEFT) end

	local sWins = tRow.wins .. (tRow.wins > 1 and " victoires" or " victoire")
	local iWinsW = Argon:GetTextWidth(sWins, Aeris.HUD.Font(36, "Bold"))
	local iNameW = iW - iH - iWinsW - RY(70)
	drawText(Aeris.Police.UI.Fit(tRow.name, Aeris.HUD.Font(39, "Bold"), iNameW), 39, "Bold", iNameX, iCY, tColors.Text,
		TEXT_ALIGN_LEFT)
	drawText(sWins, 36, "Bold", iX + iW - RY(32), iCY, tColors.Brand, TEXT_ALIGN_RIGHT)
end

local function drawCard(sTerrain, tRows)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local iW, iH, iPad, iHeader = RY(CARD_W), RY(CARD_H), RY(PAD), RY(HEADER_H)
	surface.SetDrawColor(color_white)
	surface.DrawRect(0, 0, iW, iH)
	surface.SetDrawColor(tColors.Brand)
	surface.DrawRect(0, 0, iW, iHeader)
	drawText("Classement des duels", 52, "ExtraBold", iW / 2, iHeader * 0.36, color_white, TEXT_ALIGN_CENTER)
	drawText(sTerrain, 32, "SemiBold", iW / 2, iHeader * 0.75, color_white, TEXT_ALIGN_CENTER)

	local iTop = iHeader + RY(ROW_GAP * 2)
	local iStep = (iH - iTop - RY(FOOTER_H)) / CFG.Ranking.Size
	for iRank = 1, CFG.Ranking.Size do
		drawRow(iRank, tRows[iRank], iPad, iTop + (iRank - 1) * iStep, iW - iPad * 2, iStep - RY(ROW_GAP))
	end
	drawText(RULE_TEXT, 23, "Medium", iW / 2, iH - RY(FOOTER_H / 2), tColors.Muted, TEXT_ALIGN_CENTER)
end

local function drawBoard(iTerrain, tTerrain, vEye)
	local vBase = tBases[tTerrain]
	if not vBase then
		vBase = Aeris.Duel:ToWorld(tTerrain, tTerrain.board or CFG.Ranking.BoardOffset)
		tBases[tTerrain] = vBase
	end

	local flFade = math.Clamp((DRAW_DISTANCE - vEye:Distance(vBase)) / FADE_DISTANCE, 0, 1)
	if flFade == 0 then return end

	local aBoard = Angle(0, (tTerrain.ang or angle_zero).yaw + (tTerrain.boardYaw or 0), 0)
	local vPost = aBoard:Forward() * POST_X
	local vCenter = vBase + BOARD_CENTER
	COLOR_FRAME.a = 255 * flFade
	render.SetColorMaterial()
	if not tTerrain.boardMounted then
		render.DrawBox(vBase - vPost, aBoard, POST_MINS, POST_MAXS, COLOR_FRAME)
		render.DrawBox(vBase + vPost, aBoard, POST_MINS, POST_MAXS, COLOR_FRAME)
	end
	render.DrawBox(vCenter, aBoard, -FRAME_MAXS, FRAME_MAXS, COLOR_FRAME)

	local bFront = WorldToLocal(vEye, angle_zero, vBase, aBoard).y < 0
	local aFace = Angle(0, aBoard.yaw + (bFront and 0 or 180), 90)
	local vCorner = vCenter - aFace:Forward() * HALF_W - aFace:Right() * HALF_H
		+ aFace:Up() * (BOARD_HALF_DEPTH + FACE_GAP)
	surface.SetAlphaMultiplier(flFade)
	cam.Start3D2D(vCorner, aFace, CARD_SCALE / RY(1))
		drawCard(tTerrain.name, tRankings[iTerrain] or {})
	cam.End3D2D()
	surface.SetAlphaMultiplier(1)
end

hook.Add("PostDrawTranslucentRenderables", "aeris/duel/draw-rankings", function(bDepth, bSkybox)
	if bDepth or bSkybox or not Argon.RNDX then return end

	local vEye = EyePos()
	for iTerrain, tTerrain in ipairs(Aeris.Duel:GetTerrains()) do
		drawBoard(iTerrain, tTerrain, vEye)
	end
end)

