-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/client/cl_roulette.lua
local Casino = Aeris.Casino
local CFG = Casino.Config.Roulette
local Roulette = Casino.Roulette
local Shapes = Casino.Shapes

local COUNT_BITS = 5
local PLAYER_BITS = 8
local BETTING, SPINNING = 1, 2

local FELT_Z = 34.45
local FELT_W, FELT_H = 120, 56
local IMAGE_W, IMAGE_H = 1000, 500
local GRID_X, GRID_Y = 323, 59
local GRID_W, GRID_ROW = 563, 82
local GRID_BOTTOM = 305
local ZERO_X = 268
local DOZEN_BOTTOM, EVEN_BOTTOM = 360, 418
local LAYOUT_LEFT, LAYOUT_TOP, LAYOUT_RIGHT, LAYOUT_BOTTOM = 262, 53, 892, 424
local LAYOUT_ORIGIN = Vector(-14.6, 20.4)
local LAYOUT_UNIT = 0.102
local PLAIN_U, PLAIN_V = 0.25, 0.98

local WHEEL_CENTER = Vector(-40, 0, 37.32)
local WHEEL_RADIUS = 16.7
local WHEEL_IMAGE = WHEEL_RADIUS / 20.4 / 2
local WHEEL_SEGMENTS = 48
local WHEEL_SPEED = 24
local WHEEL_SCALE = 0.1
local POCKET_STEP = 360 / #CFG.Wheel
local BALL_RADIUS = 0.62
local TRACK_RADIUS, POCKET_RADIUS = 17.9, 10.9
local BALL_TURNS = 9
local BALL_TIME = CFG.SpinTime - 1.2
local DROP_START, DROP_END = 0.62, 0.94
local TICK_GAP = 0.06

local CHIP_RADIUS = 1.6
local CELL_SCALE = 0.05
local RIGHT, UP = Vector(1, 0, 0), Vector(0, 0, 1)

local MAT_FELT = CreateMaterial("aeris_casino_felt", "UnlitGeneric", {
	["$basetexture"] = "models/aeris/ville/lieux/tapis_roulette",
	["$vertexcolor"] = 1
})
local MAT_WHEEL = CreateMaterial("aeris_casino_wheel", "UnlitGeneric", {
	["$basetexture"] = "models/aeris/ville/lieux/roulette",
	["$vertexcolor"] = 1,
	["$nocull"] = 1
})
local COLOR_BALL = Color(250, 250, 246)
local COLOR_BALL_SHADOW = Color(0, 0, 0, 110)
local COLOR_HOVER = Color(255, 255, 255, 70)
local COLOR_WIN = Color(255, 200, 40)
local COLOR_RED, COLOR_BLACK, COLOR_GREEN = Color(196, 30, 42), Color(26, 26, 32), Color(24, 128, 66)

local View = {Config = CFG}
Casino.Views.roulette = View

local pockets = {}
for i, number in ipairs(CFG.Wheel) do
	pockets[number] = (i - 0.5) * POCKET_STEP - 90
end

function View.GetNumberColor(number)
	if number == 0 then return COLOR_GREEN end

	return Roulette.IsRed(number) and COLOR_RED or COLOR_BLACK
end

local function getImageRect(cell)
	if cell == 0 then return ZERO_X, GRID_Y, GRID_X, GRID_BOTTOM end
	if Roulette.IsNumber(cell) then
		local column, row = math.floor((cell - 1) / 3), 2 - (cell - 1) % 3
		local width, top = GRID_W / 12, GRID_Y + row * GRID_ROW

		return GRID_X + column * width, top, GRID_X + (column + 1) * width, top + GRID_ROW
	end

	local outside = cell - Roulette.LAST_NUMBER - 1
	if outside < 3 then
		local width = GRID_W / 3

		return GRID_X + outside * width, GRID_BOTTOM, GRID_X + (outside + 1) * width, DOZEN_BOTTOM
	end

	local width = GRID_W / 6

	return GRID_X + (outside - 3) * width, DOZEN_BOTTOM, GRID_X + (outside - 2) * width, EVEN_BOTTOM
end

local rects = {}
for cell = 0, Roulette.LAST_CELL do
	local left, top, right, bottom = getImageRect(cell)
	rects[cell] = {
		left = LAYOUT_ORIGIN.x + (left - LAYOUT_LEFT) * LAYOUT_UNIT,
		right = LAYOUT_ORIGIN.x + (right - LAYOUT_LEFT) * LAYOUT_UNIT,
		top = LAYOUT_ORIGIN.y - (top - LAYOUT_TOP) * LAYOUT_UNIT,
		bottom = LAYOUT_ORIGIN.y - (bottom - LAYOUT_TOP) * LAYOUT_UNIT
	}
end

local function findCell(pos)
	for cell, rect in pairs(rects) do
		if pos.x > rect.left and pos.x < rect.right and pos.y < rect.top and pos.y > rect.bottom then return cell end
	end
end

function View.Read(station)
	local phase = station.phase
	station.phase = net.ReadUInt(Casino.PHASE_BITS)
	station.phaseStart = net.ReadFloat()
	station.phaseEnd = net.ReadFloat()
	station.number = net.ReadUInt(Casino.CELL_BITS)
	station.history = {}
	for i = 1, net.ReadUInt(COUNT_BITS) do
		station.history[i] = net.ReadUInt(Casino.CELL_BITS)
	end

	local bets = {}
	for _ = 1, net.ReadUInt(PLAYER_BITS) do
		local ply, cells = net.ReadEntity(), {}
		for _ = 1, net.ReadUInt(COUNT_BITS) do
			local cell = net.ReadUInt(Casino.CELL_BITS)
			cells[cell] = net.ReadUInt(Casino.MONEY_BITS)
		end
		bets[#bets + 1] = {ply = ply, cells = cells}
		if ply == LocalPlayer() then station.lastBets, station.draft = cells, {} end
	end

	if phase == SPINNING and station.phase ~= SPINNING then
		station.resultEnd = CurTime() + CFG.ResultTime
		station.resultBets = station.bets
		if station.lastBets then
			station.lastWin, station.lastBets = Roulette.GetPayout(station.lastBets, station.number), nil
			Casino:PlayAt(station, station.lastWin > 0 and "win" or "lose", 0.5)
		end
	elseif station.phase == BETTING and phase ~= BETTING then
		station.lastWin, station.resultEnd = nil, nil
	end
	station.bets = bets
end

local function isShowingResult(station)
	return (station.resultEnd or 0) > CurTime()
end

local function getWheelAngle()
	return CurTime() * WHEEL_SPEED % 360
end

local function drawFelt(station, light)
	Shapes.StartPlane(station, Vector(-FELT_W / 2, FELT_H / 2, FELT_Z), RIGHT, UP, CELL_SCALE)
	surface.SetMaterial(MAT_FELT)
	surface.SetDrawColor(255 * light, 255 * light, 255 * light)
	surface.DrawTexturedRectUV(0, 0, FELT_W / CELL_SCALE, FELT_H / CELL_SCALE, 0, 0, PLAIN_U, PLAIN_V)
	surface.DrawTexturedRectUV(
		(LAYOUT_ORIGIN.x + FELT_W / 2) / CELL_SCALE,
		(FELT_H / 2 - LAYOUT_ORIGIN.y) / CELL_SCALE,
		(LAYOUT_RIGHT - LAYOUT_LEFT) * LAYOUT_UNIT / CELL_SCALE,
		(LAYOUT_BOTTOM - LAYOUT_TOP) * LAYOUT_UNIT / CELL_SCALE,
		LAYOUT_LEFT / IMAGE_W, LAYOUT_TOP / IMAGE_H, LAYOUT_RIGHT / IMAGE_W, LAYOUT_BOTTOM / IMAGE_H
	)
	cam.End3D2D()
end

local function drawWheel(station, light)
	local turn = math.rad(getWheelAngle())
	local points = {}
	for i = 1, WHEEL_SEGMENTS do
		local angle = i * 2 * math.pi / WHEEL_SEGMENTS
		points[i] = {
			x = math.cos(angle) * WHEEL_RADIUS / WHEEL_SCALE,
			y = math.sin(angle) * WHEEL_RADIUS / WHEEL_SCALE,
			u = 0.5 + math.cos(angle - turn) * WHEEL_IMAGE,
			v = 0.5 + math.sin(angle - turn) * WHEEL_IMAGE
		}
	end

	Shapes.StartPlane(station, WHEEL_CENTER, RIGHT, UP, WHEEL_SCALE)
	surface.SetMaterial(MAT_WHEEL)
	surface.SetDrawColor(255 * light, 255 * light, 255 * light)
	surface.DrawPoly(points)
	cam.End3D2D()
end

local function getBall(station)
	local pocket = getWheelAngle() + pockets[station.number]
	if station.phase ~= SPINNING then return pocket, POCKET_RADIUS, 0 end

	local fraction = math.Clamp((CurTime() - station.phaseStart) / BALL_TIME, 0, 1)
	local offset = 360 * BALL_TURNS * (1 - fraction) ^ 2
	local drop = math.Clamp((fraction - DROP_START) / (DROP_END - DROP_START), 0, 1)
	local bounce = math.abs(math.sin(drop * math.pi * 3)) * (1 - drop) * 1.6

	return pocket + offset, Lerp(math.ease.InOutQuad(drop), TRACK_RADIUS, POCKET_RADIUS), bounce, offset
end

local function tick(station, offset)
	if not offset then return end

	local step = math.floor(offset / (POCKET_STEP * 4))
	if step == station.tickStep or (station.nextTick or 0) > CurTime() then return end

	station.tickStep = step
	station.nextTick = CurTime() + TICK_GAP
	Casino:PlayAt(station, "tick", 0.25, 120)
end

local function drawBall(station)
	if station.phase ~= SPINNING and #station.history == 0 then return end

	local angle, radius, bounce, offset = getBall(station)
	tick(station, offset)
	local pos = WHEEL_CENTER + Vector(math.cos(math.rad(angle)) * radius, -math.sin(math.rad(angle)) * radius, 0)
	render.SetColorMaterial()
	render.DrawQuadEasy(Casino:ToWorld(station, pos + Vector(0.15, -0.15, 0.05)), vector_up, BALL_RADIUS * 2,
		BALL_RADIUS * 2, COLOR_BALL_SHADOW, 0)
	local ball = Casino:ToWorld(station, pos + Vector(0, 0, BALL_RADIUS + bounce))
	render.DrawSphere(ball, BALL_RADIUS, 14, 14, COLOR_BALL)
end

local function drawCell(station, cell, color, alpha)
	local rect = rects[cell]
	Shapes.StartPlane(station, Vector(rect.left, rect.top, FELT_Z), RIGHT, UP, CELL_SCALE)
	local width, height = (rect.right - rect.left) / CELL_SCALE, (rect.top - rect.bottom) / CELL_SCALE
	surface.SetDrawColor(color.r, color.g, color.b, alpha * 0.35)
	surface.DrawRect(0, 0, width, height)
	surface.SetDrawColor(color.r, color.g, color.b, alpha)
	surface.DrawOutlinedRect(0, 0, width, height, 9)
	cam.End3D2D()
end

local function drawBets(station, cells, light, slot)
	local turn = math.rad(slot * 137)
	local spread = slot > 0 and 1.3 or 0
	for cell, amount in pairs(cells) do
		local rect = rects[cell]
		local pos = Vector(
			(rect.left + rect.right) / 2 + math.cos(turn) * spread,
			(rect.top + rect.bottom) / 2 + math.sin(turn) * spread,
			FELT_Z
		)
		Shapes.DrawStack(Casino:ToWorld(station, pos), amount, CHIP_RADIUS, light)
	end
end

function View.Draw(station)
	if not station.history then
		station.history, station.bets, station.phase, station.number = {}, {}, 0, 0
	end

	local light = Shapes.GetLight(station)
	drawFelt(station, light)
	drawWheel(station, light)
	drawBall(station)

	if station.hovered then drawCell(station, station.hovered, COLOR_HOVER, COLOR_HOVER.a * 2) end
	if isShowingResult(station) then
		drawCell(station, station.number, COLOR_WIN, 140 + 115 * math.sin(CurTime() * 8))
	end

	local bets = isShowingResult(station) and #station.bets == 0 and station.resultBets or station.bets
	for _, bet in ipairs(bets) do
		local slot = bet.ply == LocalPlayer() and 0 or IsValid(bet.ply) and bet.ply:EntIndex() or 1
		drawBets(station, bet.cells, light, slot)
	end
	if station.draft then drawBets(station, station.draft, light, 0) end
end

local function getDraftTotal(station)
	local total = 0
	for _, amount in pairs(station.draft or {}) do
		total = total + amount
	end

	return total
end

local function hasBet(station)
	for _, bet in ipairs(station.bets) do
		if bet.ply == LocalPlayer() then return true end
	end

	return false
end

local function canBet(station)
	return station.phase ~= SPINNING and not hasBet(station)
end

function View.GetStatus(station)
	if station.phase == SPINNING then return "Rien ne va plus…" end
	if isShowingResult(station) then
		local color = station.number == 0 and "vert" or Roulette.IsRed(station.number) and "rouge" or "noir"
		local text = "Le " .. station.number .. " " .. color
		if not station.lastWin then return text end
		if station.lastWin == 0 then return text .. " : perdu", "bad" end

		return text .. " : vous recevez " .. Aeris:FormatMoney(station.lastWin) .. " Coins", "good"
	end
	if station.phase ~= BETTING then return "Placez vos jetons sur le tapis" end

	local seconds = math.max(math.ceil(station.phaseEnd - CurTime()), 0)

	return (hasBet(station) and "Mise enregistrée, départ dans " or "Faites vos jeux : ") .. seconds .. " s"
end

local function getAimedCell(station)
	local direction = gui.ScreenToVector(input.GetCursorPos())
	local felt = Casino:ToWorld(station, Vector(0, 0, FELT_Z))
	local hit = util.IntersectRayWithPlane(Casino:GetCameraOrigin(), direction, felt, UP)

	return hit and findCell(WorldToLocal(hit, angle_zero, station.pos, station.ang))
end

local function sendDraft(station)
	net.Start("Aeris:Casino:Act")
	net.WriteUInt(table.Count(station.draft), COUNT_BITS)
	for cell, amount in pairs(station.draft) do
		net.WriteUInt(cell, Casino.CELL_BITS)
		net.WriteUInt(amount, Casino.MONEY_BITS)
	end
	net.SendToServer()
end

function View.Open(frame, station)
	station.draft = {}
	frame.OnMousePressed = function(_, button)
		local cell = canBet(station) and getAimedCell(station)
		if not cell then return end

		if button == MOUSE_RIGHT then
			station.draft[cell] = nil
			return
		end

		local draft = table.Copy(station.draft)
		draft[cell] = (draft[cell] or 0) + frame.chip
		if not Roulette.IsValid(draft) or not Casino.Kit.CanAfford(getDraftTotal({draft = draft})) then
			Casino:PlayAt(station, "lose", 0.4)
			return
		end

		station.draft = draft
		Casino:PlayAt(station, "chip", 0.5)
	end
end

function View.Think(station, frame)
	station.hovered = canBet(station) and vgui.GetHoveredPanel() == frame and getAimedCell(station) or nil
end

function View.Close(station)
	station.draft, station.hovered = nil, nil
end

function View.BuildBar(bar, station, frame)
	local kit = Casino.Kit
	local values = {}
	for i, chip in ipairs(Casino.Config.Chips) do
		values[i] = chip.value
	end
	frame.chip = values[1]
	kit.AddChips(bar, values, function() return frame.chip end, function(value)
		frame.chip = value
	end)

	local clearIdle, clear = {label = "Effacer"}, {label = "Effacer", soft = true}
	clear.run = function()
		station.draft = {}
	end
	local betIdle, bet = {label = "Miser"}, {label = "Miser"}
	bet.run = function()
		sendDraft(station)
	end

	kit.AddButton(bar, 1, function()
		local total = getDraftTotal(station)
		local action = total > 0 and canBet(station) and bet or betIdle
		action.price = total > 0 and total or nil

		return action
	end)
	kit.AddButton(bar, 2, function()
		return getDraftTotal(station) > 0 and clear or clearIdle
	end)
end

function View.PaintRules(x, y, width)
	local station = Casino:GetOpened()
	local colors = Aeris.NPC.UI.Colors
	local size = width / CFG.HistorySize
	draw.SimpleText("Derniers numéros", Aeris:Font(17, "SemiBold"), x, y + RY(8), colors.Soft, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	for i, number in ipairs(station and station.history or {}) do
		local centerX, centerY = x + (i - 0.5) * size, y + RY(38)
		Argon.RNDX.DrawCircle(centerX, centerY, size - RY(3), View.GetNumberColor(number))
		draw.SimpleText(number, Aeris:Font(17, "Bold"), centerX, centerY, color_white, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	end

	return y + RY(68)
end

