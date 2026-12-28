-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/client/cl_blackjack.lua
local Casino = Aeris.Casino
local CFG = Casino.Config.Blackjack
local Blackjack = Casino.Blackjack
local Atlas, Shapes = Casino.Atlas, Casino.Shapes

local IDLE, PLAYING, DONE = 0, 1, 2
local DEAL, HIT, STAND, DOUBLE = 0, 1, 2, 3
local ACTION_BITS = 2

local TABLE_Z = 34.45
local RIGHT, UP = Vector(0, 1, 0), Vector(0, 0, 1)
local CARD_WIDTH = 6.4
local CARD_SCALE = 0.05
local CARD_STEP = 6.8
local HAND_WIDTH = 24
local LABEL_GAP = 1.5
local FLY_TIME = 0.42
local FLIP_TIME = 0.3
local FLY_HEIGHT = 5
local SHOE = Vector(-18, 26, TABLE_Z + 1)
local PLAYER_ROW, DEALER_ROW = 8.5, -11
local CHIPS = Vector(19.5, 0, TABLE_Z)
local CHIP_RADIUS = 1.5
local SHOW_TIME = 12
local LATE = 3

local LIGHT_MIN = 0.92

local COLOR_SHADOW = Color(0, 0, 0, 70)

local View = {Config = CFG}
Casino.Views.blackjack = View

local function readCards()
	local cards = {}
	for i = 1, net.ReadUInt(Casino.HAND_BITS) do
		cards[i] = net.ReadUInt(Casino.CARD_BITS)
	end

	return cards
end

local function queue(station, isLate)
	station.lastAt = isLate and 0 or math.max(CurTime(), station.lastAt + CFG.CardTime)

	return station.lastAt
end

local function addCard(station, side, index, card, isLate)
	local shown = station.shown[side]
	if not card or shown[index] then return end

	shown[index] = {card = card, at = queue(station, isLate)}
end

local function reveal(station, card, isLate)
	local hidden = station.shown.dealer[2]
	if not hidden or hidden.card > 0 or card == 0 then return end

	hidden.card = card
	hidden.flipAt = queue(station, isLate)
end

function View.Read(station)
	station.phase = net.ReadUInt(Casino.PHASE_BITS)
	local start = net.ReadFloat()
	station.deadline = net.ReadFloat()
	station.bet = net.ReadUInt(Casino.MONEY_BITS)
	station.player = net.ReadEntity()

	local player, dealer = readCards(), readCards()
	local isLate = false
	if start ~= station.start then
		station.start = start
		station.lastAt = 0
		station.shown = {player = {}, dealer = {}}
		isLate = CurTime() - start > LATE
	end
	station.isPast = isLate and station.phase == DONE

	for i = 1, 2 do
		addCard(station, "player", i, player[i], isLate)
		addCard(station, "dealer", i, i == 2 and dealer[2] and 0 or dealer[i], isLate)
	end
	for i = 3, #player do
		addCard(station, "player", i, player[i], isLate)
	end
	if station.phase == DONE then
		reveal(station, dealer[2] or 0, isLate)
		station.hand = {player = player, dealer = dealer}
	end
	for i = 3, #dealer do
		addCard(station, "dealer", i, dealer[i], isLate)
	end
	station.readyAt = station.lastAt + FLY_TIME
	station.isAnnounced = isLate
end

local function isReady(station)
	return CurTime() >= (station.readyAt or 0)
end

local function isOver(station)
	return station.phase == DONE and CurTime() > station.readyAt + SHOW_TIME
end

local function getOffset(index, count)
	local step = math.min(CARD_STEP, count > 1 and (HAND_WIDTH - CARD_WIDTH) / (count - 1) or CARD_STEP)

	return (index - (count + 1) / 2) * step
end

local function getFlip(shown)
	local now = CurTime()
	if shown.card == 0 then return 0 end
	if shown.flipAt then return math.Clamp((now - shown.flipAt) / FLIP_TIME, 0, 1) end

	return math.Clamp((now - shown.at - FLY_TIME * 0.35) / FLIP_TIME, 0, 1)
end

local function drawCard(station, shown, target, order, light)
	if CurTime() < shown.at then return end
	if not shown.isHeard then
		shown.isHeard = true
		Casino:PlayAt(station, "card", 0.5)
	end

	local fly = math.ease.OutCubic(math.Clamp((CurTime() - shown.at) / FLY_TIME, 0, 1))
	local flip = getFlip(shown)
	local lift = math.sin(fly * math.pi) * FLY_HEIGHT + math.sin(flip * math.pi) * CARD_WIDTH / 2
	local pos = LerpVector(fly, SHOE, target) + Vector(0, 0, lift + order * 0.03)
	local width = CARD_WIDTH / CARD_SCALE
	local height = width * Atlas.CARD_RATIO

	if lift < 0.1 then
		Shapes.StartPlane(station, pos - Vector(0, 0, 0.02), RIGHT, UP, CARD_SCALE)
		surface.SetDrawColor(COLOR_SHADOW)
		surface.DrawRect(-width / 2 + 5, -height / 2 + 5, width - 4, height - 4)
		cam.End3D2D()
	end

	local tilt = math.rad(flip * 180)
	local isFront = flip > 0.5
	local side = isFront and -1 or 1
	local right = Vector(0, math.cos(tilt) * side, math.sin(tilt) * side)
	local normal = Vector(0, -math.sin(tilt) * side, math.cos(tilt) * side)
	local tint = 255 * math.max(light, LIGHT_MIN)
	Shapes.StartPlane(station, pos, right, normal, CARD_SCALE)
	surface.SetDrawColor(tint, tint, tint)
	Atlas.DrawCard(isFront and shown.card or 0, -width / 2, -height / 2, width, height)
	cam.End3D2D()
end

local function drawHand(station, side, row, light)
	local cards = station.shown[side]
	for i, shown in ipairs(cards) do
		drawCard(station, shown, Vector(row, getOffset(i, #cards), TABLE_Z), i, light)
	end
end

function View.Draw(station)
	if not station.shown or station.phase == IDLE or station.isPast then return end
	if isOver(station) then return end

	Atlas.IsWanted = true
	local light = Shapes.GetLight(station)
	drawHand(station, "dealer", DEALER_ROW, light)
	drawHand(station, "player", PLAYER_ROW, light)
	if station.phase == PLAYING or not isReady(station) or Blackjack.GetPayout(station.hand, station.bet) > 0 then
		Shapes.DrawStack(Casino:ToWorld(station, CHIPS), station.bet, CHIP_RADIUS, light)
	end
end

local function isMine(station)
	return station.player == LocalPlayer() and not station.isPast
end

function View.IsPlaying(station)
	return station.phase == PLAYING and isMine(station)
end

local function getVisibleTotal(station, side)
	local cards = {}
	for _, shown in ipairs(station.shown[side]) do
		if CurTime() > shown.at + FLY_TIME and getFlip(shown) == 1 then cards[#cards + 1] = shown.card end
	end

	return Blackjack.GetTotal(cards)
end

local function drawTotal(station, side, row, label)
	local total = getVisibleTotal(station, side)
	if total == 0 then return end

	local edge = getOffset(1, #station.shown[side]) - CARD_WIDTH / 2 - LABEL_GAP
	local screen = Casino:ToWorld(station, Vector(row, edge, TABLE_Z)):ToScreen()
	local font, text = Aeris:Font(22, "Bold"), label .. " : " .. total
	local width, height = Argon:GetTextWidth(text, font) + RY(28), RY(38)
	local colors = Aeris.NPC.UI.Colors
	local color = total > 21 and colors.Danger or colors.Brand
	Argon.RNDX.Draw(height / 2, screen.x - width, screen.y - height / 2, width, height, color)
	draw.SimpleText(text, font, screen.x - width / 2, screen.y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function View.PaintOverlay(station)
	if not station.shown or station.phase == IDLE or station.isPast then return end
	if isOver(station) then return end

	drawTotal(station, "dealer", DEALER_ROW, "Croupier")
	drawTotal(station, "player", PLAYER_ROW, "Vous")
end

function View.Think(station)
	if station.isAnnounced or station.phase ~= DONE or not isReady(station) or not isMine(station) then return end

	station.isAnnounced = true
	Casino:PlayAt(station, Blackjack.GetPayout(station.hand, station.bet) > station.bet and "win" or "lose", 0.5)
end

local function getResult(station)
	local payout = Blackjack.GetPayout(station.hand, station.bet)
	if payout == station.bet then return "Égalité, mise rendue" end
	if payout > 0 then
		local label = Blackjack.IsNatural(station.hand.player) and "Blackjack" or "Gagné"

		return label .. " : " .. Aeris:FormatMoney(payout) .. " Coins", "good"
	end
	if Blackjack.GetTotal(station.hand.player) > 21 then return "Vous dépassez 21, perdu", "bad" end

	return "Le croupier gagne", "bad"
end

function View.GetStatus(station)
	if station.phase == IDLE or isOver(station) or not isMine(station) then return "Choisissez votre mise" end
	if not isReady(station) then return "Distribution…" end
	if station.phase == DONE then return getResult(station) end

	return "À vous de jouer : " .. math.max(math.ceil(station.deadline - CurTime()), 0) .. " s"
end

local function act(action, bet)
	net.Start("Aeris:Casino:Act")
	net.WriteUInt(action, ACTION_BITS)
	net.WriteUInt(bet or 0, Casino.MONEY_BITS)
	net.SendToServer()
end

local function addChoice(bar, station, slot, label, action, canUse)
	local idle, ready = {label = label}, {label = label, soft = slot > 1}
	ready.run = function()
		act(action)
	end

	local button = Casino.Kit.AddButton(bar, slot, function()
		return isReady(station) and canUse() and ready or idle
	end)
	button.ShouldShow = function()
		return View.IsPlaying(station)
	end
end

function View.BuildBar(bar, station)
	local kit = Casino.Kit
	local bet = math.max(CFG.MinBet, 500)
	local values = {}
	for i, chip in ipairs(Casino.Config.Chips) do
		values[i] = chip.value
	end

	local function isBetting()
		return not View.IsPlaying(station)
	end

	kit.AddChips(bar, values, nil, function(value)
		bet = bet + value > CFG.MaxBet and value or bet + value
	end, isBetting)

	local idle, ready = {label = "Distribuer"}, {label = "Distribuer"}
	ready.run = function()
		Casino:PlayAt(station, "chip", 0.5)
		act(DEAL, bet)
	end
	kit.AddButton(bar, 1, function()
		local isPaid = station.phase ~= DONE or station.isPast or CurTime() > station.readyAt + CFG.PayDelay
		local action = isPaid and kit.CanAfford(bet) and ready or idle
		action.price = bet

		return action
	end).ShouldShow = isBetting

	local clear = {label = "Effacer", soft = true, run = function()
		bet = CFG.MinBet
	end}
	kit.AddButton(bar, 2, clear).ShouldShow = isBetting

	addChoice(bar, station, 1, "Tirer", HIT, function() return true end)
	addChoice(bar, station, 2, "Rester", STAND, function() return true end)
	addChoice(bar, station, 3, "Doubler", DOUBLE, function()
		return #station.shown.player == 2 and kit.CanAfford(station.bet)
	end)
end

