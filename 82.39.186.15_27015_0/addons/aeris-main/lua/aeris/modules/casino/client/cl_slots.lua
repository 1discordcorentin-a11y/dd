-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/client/cl_slots.lua
local Casino = Aeris.Casino
local CFG = Casino.Config.Slots
local Atlas, Shapes = Casino.Atlas, Casino.Shapes

local SCREEN_ORIGIN = Vector(7.15, -19, 68)
local SCREEN_RIGHT = Vector(0, 1, 0)
local SCREEN_NORMAL = Vector(24, 0, 3):GetNormalized()
local SCALE = 0.05
local WINDOW_X, WINDOW_Y = 57, 45
local WINDOW_W, WINDOW_H = 196, 392
local WINDOW_STEP = 227
local ROW_H = 131
local SYMBOL_SIZE = 118
local LINE_H = 5
local SHADE_H = 90
local SHOW_TIME = 25
local TURNS = {3, 4, 5}
local GHOSTS = 3
local GHOST_SPEED = 14
local STOP_PITCH = 90

local MAT_TOP = Material("vgui/gradient-u")
local MAT_BOTTOM = Material("vgui/gradient-d")
local COLOR_PAPER = Color(255, 248, 238)
local COLOR_LINE = Color(224, 40, 44)
local COLOR_WIN = Color(255, 196, 40)
local COLOR_SHADE = Color(40, 20, 10, 150)

local View = {Config = CFG}
Casino.Views.slots = View

function View.Read(station)
	local previous = station.stops
	station.start = net.ReadFloat()
	station.bet = net.ReadUInt(Casino.MONEY_BITS)
	station.stops = {}
	for reel = 1, #CFG.StopTimes do
		station.stops[reel] = net.ReadUInt(Casino.STOP_BITS)
	end
	station.previous = previous or station.stops
	station.heard = CurTime() - station.start > CFG.PayDelay and #CFG.StopTimes or 0
	station.reward = Casino.Slots.GetMultiplier(station.stops) * station.bet
end

function View.IsSpinning(station)
	return CurTime() - station.start < CFG.PayDelay
end

local function getPosition(station, reel)
	local stop = station.stops[reel]
	local fraction = math.Clamp((CurTime() - station.start) / CFG.StopTimes[reel], 0, 1)
	if fraction == 1 then return stop, 0 end

	local size = #CFG.Strip
	local distance = TURNS[reel] * size + (station.previous[reel] - stop) % size
	local left = (1 - fraction) ^ 2

	return stop + distance * left, 2 * distance * (1 - fraction) / CFG.StopTimes[reel]
end

local function drawRow(position, row, x, shift, alpha)
	local size = #CFG.Strip
	local symbol = CFG.Strip[(row - 1) % size + 1]
	local centerY = WINDOW_Y + WINDOW_H / 2 + (row - position + shift) * ROW_H
	surface.SetDrawColor(255, 255, 255, alpha)
	Atlas.DrawSymbol(symbol, x + (WINDOW_W - SYMBOL_SIZE) / 2, centerY - SYMBOL_SIZE / 2, SYMBOL_SIZE, WINDOW_Y,
		WINDOW_Y + WINDOW_H)
end

local function drawReel(station, reel)
	local x = WINDOW_X + (reel - 1) * WINDOW_STEP
	local position, speed = getPosition(station, reel)
	surface.SetDrawColor(COLOR_PAPER)
	surface.DrawRect(x, WINDOW_Y, WINDOW_W, WINDOW_H)

	local ghosts = speed > GHOST_SPEED and GHOSTS or 1
	for row = math.floor(position) - 2, math.ceil(position) + 2 do
		for ghost = 1, ghosts do
			drawRow(position, row, x, (ghost - 1) / GHOSTS * 0.6, ghosts > 1 and 110 or 255)
		end
	end

	surface.SetDrawColor(COLOR_SHADE)
	surface.SetMaterial(MAT_TOP)
	surface.DrawTexturedRect(x, WINDOW_Y, WINDOW_W, SHADE_H)
	surface.SetMaterial(MAT_BOTTOM)
	surface.DrawTexturedRect(x, WINDOW_Y + WINDOW_H - SHADE_H, WINDOW_W, SHADE_H)
end

local function drawWin()
	local pulse = 0.5 + 0.5 * math.sin(CurTime() * 9)
	surface.SetDrawColor(COLOR_WIN.r, COLOR_WIN.g, COLOR_WIN.b, 120 + 135 * pulse)
	surface.DrawOutlinedRect(WINDOW_X - 6, WINDOW_Y + (WINDOW_H - ROW_H) / 2, WINDOW_STEP * 2 + WINDOW_W + 12, ROW_H, 9)
end

local function playSounds(station)
	local elapsed = CurTime() - station.start
	local isMine = Casino:GetOpened() == station
	for reel = station.heard + 1, #CFG.StopTimes do
		if elapsed < CFG.StopTimes[reel] then return end

		station.heard = reel
		Casino:PlayAt(station, "stop", 0.4, STOP_PITCH + reel * 8)
		if reel == #CFG.StopTimes and station.reward > station.bet then
			Casino:PlayAt(station, "win", isMine and 0.6 or 0.3)
		end
	end
end

function View.Draw(station)
	if not station.stops then return end

	local isOpened = Casino:GetOpened() == station
	if not isOpened and CurTime() - station.start > SHOW_TIME then return end

	Atlas.IsWanted = true
	playSounds(station)
	Shapes.StartPlane(station, SCREEN_ORIGIN, SCREEN_RIGHT, SCREEN_NORMAL, SCALE)
	for reel = 1, #CFG.StopTimes do
		drawReel(station, reel)
	end
	surface.SetDrawColor(COLOR_LINE)
	surface.DrawRect(WINDOW_X - 8, WINDOW_Y + (WINDOW_H - LINE_H) / 2, WINDOW_STEP * 2 + WINDOW_W + 16, LINE_H)
	if station.reward > 0 and not View.IsSpinning(station) and CurTime() - station.start < SHOW_TIME then drawWin() end
	cam.End3D2D()
end

function View.GetStatus(station)
	if CurTime() - station.start > SHOW_TIME then return "Choisissez votre mise" end
	if View.IsSpinning(station) then return "Les rouleaux tournent…" end
	if station.reward > station.bet then return "Gagné : " .. Aeris:FormatMoney(station.reward) .. " Coins", "good" end
	if station.reward > 0 then return "Mise rendue" end

	return "Perdu, retentez votre chance", "bad"
end

function View.BuildBar(bar, station)
	local kit = Casino.Kit
	local bet = CFG.Bets[1]
	kit.AddChips(bar, CFG.Bets, function() return bet end, function(value)
		bet = value
	end)

	local idle, ready = {label = "Lancer"}, {label = "Lancer"}
	ready.run = function()
		Casino:PlayAt(station, "chip", 0.5)
		net.Start("Aeris:Casino:Act")
		net.WriteUInt(bet, Casino.MONEY_BITS)
		net.SendToServer()
	end
	kit.AddButton(bar, 1, function()
		local action = not View.IsSpinning(station) and kit.CanAfford(bet) and ready or idle
		action.price = bet

		return action
	end)
end

function View.PaintRules(x, y, width)
	local iconSize, rowHeight = RY(30), RY(38)
	local colors = Aeris.NPC.UI.Colors
	for symbol, reward in ipairs(CFG.Symbols) do
		surface.SetDrawColor(color_white)
		for i = 1, 3 do
			Atlas.DrawSymbol(symbol, x + (i - 1) * RY(36), y, iconSize)
		end
		draw.SimpleText("mise × " .. reward.three, Aeris:Font(19, "Bold"), x + width, y + iconSize / 2, colors.Text,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		y = y + rowHeight
	end

	return y + RY(6)
end

