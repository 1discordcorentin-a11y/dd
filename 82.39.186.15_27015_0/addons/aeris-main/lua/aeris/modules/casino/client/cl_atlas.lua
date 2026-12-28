-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/client/cl_atlas.lua
local Casino = Aeris.Casino
local Atlas = {}
Casino.Atlas = Atlas

local AUTO_MIPMAP = 2
local TEXTURE_FLAGS = bit.bor(4, 8, 16, 8192)
local SYMBOL = 256
local CARD_W, CARD_H = 146, 204
local PAGE_W, PAGE_H = 1024, 512
local PER_ROW = 7
local BACK_CELL = 13
local RANK_NAMES = {"A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R"}
local STAR_POINTS = 5

local COLOR_GOLD = Color(250, 190, 40)
local COLOR_GOLD_DARK = Color(156, 96, 12)
local COLOR_RED = Color(216, 28, 44)
local COLOR_RED_DARK = Color(140, 12, 28)
local COLOR_GREEN = Color(52, 140, 62)
local COLOR_INK = Color(26, 28, 38)
local COLOR_SHINE = Color(255, 255, 255, 120)
local COLOR_CARD = Color(253, 253, 250)
local COLOR_CARD_EDGE = Color(196, 200, 210)
local COLOR_BACK = Color(28, 86, 190)
local COLOR_BACK_LIGHT = Color(92, 150, 240)

local rtSymbols = GetRenderTargetEx("aeris_casino_symbols", SYMBOL * 4, SYMBOL, RT_SIZE_LITERAL,
	MATERIAL_RT_DEPTH_NONE, TEXTURE_FLAGS, AUTO_MIPMAP, IMAGE_FORMAT_RGBA8888)

local function createMaterial(name, target)
	return CreateMaterial(name, "UnlitGeneric", {
		["$basetexture"] = target:GetName(),
		["$translucent"] = 1,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$nocull"] = 1
	})
end

Atlas.Symbols = createMaterial("aeris_casino_symbols", rtSymbols)
Atlas.CARD_RATIO = CARD_H / CARD_W

surface.CreateFont("Aeris.Casino.Seven", {font = "Campton Bold", size = 250, weight = 0})
surface.CreateFont("Aeris.Casino.Rank", {font = "Campton Bold", size = 62, weight = 0})
surface.CreateFont("Aeris.Casino.Face", {font = "Campton Bold", size = 130, weight = 0})

local function drawPoly(color, points)
	draw.NoTexture()
	surface.SetDrawColor(color)
	surface.DrawPoly(points)
end

local function drawDisc(x, y, radius, color)
	Argon.RNDX.DrawCircle(x, y, radius * 2, color)
end

local function drawStar(x, y, radius, color)
	for point = 0, STAR_POINTS - 1 do
		local angle = math.rad(point * 360 / STAR_POINTS - 90)
		local side = math.rad(180 / STAR_POINTS)
		local inner = radius * 0.46
		drawPoly(color, {
			{x = x, y = y},
			{x = x + math.cos(angle - side) * inner, y = y + math.sin(angle - side) * inner},
			{x = x + math.cos(angle) * radius, y = y + math.sin(angle) * radius},
			{x = x + math.cos(angle + side) * inner, y = y + math.sin(angle + side) * inner}
		})
	end
end

local function drawStem(fromX, fromY, toX, toY)
	drawPoly(COLOR_GREEN, {
		{x = fromX - 6, y = fromY},
		{x = fromX + 6, y = fromY},
		{x = toX + 6, y = toY},
		{x = toX - 6, y = toY}
	})
end

local SYMBOLS = {
	function(x, y)
		for offset = 0, 7 do
			local angle = offset * math.pi / 4
			draw.SimpleText("7", "Aeris.Casino.Seven", x + math.cos(angle) * 9, y + math.sin(angle) * 9, COLOR_GOLD,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText("7", "Aeris.Casino.Seven", x, y, COLOR_RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end,
	function(x, y)
		drawStar(x, y + 8, 118, COLOR_GOLD_DARK)
		drawStar(x, y + 8, 98, COLOR_GOLD)
	end,
	function(x, y, clipX)
		drawDisc(x, y, 104, COLOR_INK)
		drawDisc(x, y, 94, color_white)
		render.SetScissorRect(clipX, 0, clipX + SYMBOL, y, true)
		drawDisc(x, y, 94, COLOR_RED)
		render.SetScissorRect(0, 0, 0, 0, false)
		surface.SetDrawColor(COLOR_INK)
		surface.DrawRect(x - 96, y - 8, 192, 16)
		drawDisc(x, y, 32, COLOR_INK)
		drawDisc(x, y, 20, color_white)
	end,
	function(x, y)
		drawStem(x + 22, y - 96, x - 54, y + 30)
		drawStem(x + 22, y - 96, x + 54, y + 40)
		for _, side in ipairs({{-54, 48}, {54, 56}}) do
			drawDisc(x + side[1], y + side[2], 50, COLOR_RED_DARK)
			drawDisc(x + side[1], y + side[2], 45, COLOR_RED)
			drawDisc(x + side[1] - 15, y + side[2] - 16, 11, COLOR_SHINE)
		end
	end
}

local function drawHeart(x, y, size, color)
	local radius = size * 0.27
	drawDisc(x - radius * 0.93, y - size * 0.16, radius, color)
	drawDisc(x + radius * 0.93, y - size * 0.16, radius, color)
	drawPoly(color, {
		{x = x - size * 0.485, y = y - size * 0.03},
		{x = x - radius, y = y - size * 0.16},
		{x = x + radius, y = y - size * 0.16},
		{x = x + size * 0.485, y = y - size * 0.03},
		{x = x, y = y + size * 0.5}
	})
end

local function drawFoot(x, y, size, color)
	drawPoly(color, {
		{x = x, y = y},
		{x = x + size * 0.2, y = y + size * 0.5},
		{x = x - size * 0.2, y = y + size * 0.5}
	})
end

local SUITS = {
	{color = COLOR_INK, draw = function(x, y, size, color)
		local radius = size * 0.25
		drawDisc(x - radius * 0.95, y + size * 0.12, radius, color)
		drawDisc(x + radius * 0.95, y + size * 0.12, radius, color)
		drawPoly(color, {
			{x = x, y = y - size * 0.5},
			{x = x + size * 0.46, y = y + size * 0.02},
			{x = x + radius, y = y + size * 0.15},
			{x = x - radius, y = y + size * 0.15},
			{x = x - size * 0.46, y = y + size * 0.02}
		})
		drawFoot(x, y, size, color)
	end},
	{color = COLOR_RED, draw = drawHeart},
	{color = COLOR_INK, draw = function(x, y, size, color)
		local radius = size * 0.23
		drawDisc(x, y - size * 0.24, radius, color)
		drawDisc(x - size * 0.24, y + size * 0.1, radius, color)
		drawDisc(x + size * 0.24, y + size * 0.1, radius, color)
		drawDisc(x, y, radius * 0.6, color)
		drawFoot(x, y - size * 0.05, size, color)
	end},
	{color = COLOR_RED, draw = function(x, y, size, color)
		drawPoly(color, {
			{x = x, y = y - size * 0.5},
			{x = x + size * 0.38, y = y},
			{x = x, y = y + size * 0.5},
			{x = x - size * 0.38, y = y}
		})
	end}
}

local pages = {}
for suit = 1, #SUITS do
	local name = "aeris_casino_cards_" .. suit
	local target = GetRenderTargetEx(name, PAGE_W, PAGE_H, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, TEXTURE_FLAGS,
		AUTO_MIPMAP, IMAGE_FORMAT_RGBA8888)
	pages[suit] = {target = target, material = createMaterial(name, target)}
end

local function getCell(index)
	return index % PER_ROW * CARD_W, math.floor(index / PER_ROW) * CARD_H
end

local function drawCard(suit, rank)
	local x, y = getCell(rank - 1)
	Argon.RNDX.Draw(14, x + 1, y + 1, CARD_W - 2, CARD_H - 2, COLOR_CARD_EDGE)
	Argon.RNDX.Draw(12, x + 3, y + 3, CARD_W - 6, CARD_H - 6, COLOR_CARD)
	draw.SimpleText(RANK_NAMES[rank], "Aeris.Casino.Rank", x + 38, y + 36, suit.color, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
	suit.draw(x + 38, y + 84, 36, suit.color)
	if rank > 10 then
		draw.SimpleText(RANK_NAMES[rank], "Aeris.Casino.Face", x + 88, y + 134, suit.color, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
	else
		suit.draw(x + 88, y + 134, 88, suit.color)
	end
end

local function drawBack()
	local x, y = getCell(BACK_CELL)
	local centerX, centerY = x + CARD_W / 2, y + CARD_H / 2
	Argon.RNDX.Draw(14, x + 1, y + 1, CARD_W - 2, CARD_H - 2, COLOR_CARD_EDGE)
	Argon.RNDX.Draw(12, x + 3, y + 3, CARD_W - 6, CARD_H - 6, COLOR_CARD)
	Argon.RNDX.Draw(8, x + 12, y + 12, CARD_W - 24, CARD_H - 24, COLOR_BACK)
	Argon.RNDX.DrawOutlined(6, x + 18, y + 18, CARD_W - 36, CARD_H - 36, COLOR_BACK_LIGHT, 3)
	drawDisc(centerX, centerY, 38, COLOR_BACK_LIGHT)
	surface.SetDrawColor(COLOR_BACK)
	surface.DrawRect(centerX - 38, centerY - 4, 76, 8)
	drawDisc(centerX, centerY, 14, COLOR_BACK)
	drawDisc(centerX, centerY, 8, COLOR_BACK_LIGHT)
end

local function drawIn(target, width, height, paint)
	render.PushRenderTarget(target, 0, 0, width, height)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(255, 255, 255, 0)
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE,
		BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	cam.Start2D()
	ProtectedCall(paint)
	cam.End2D()
	render.OverrideBlend(false)
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end

local isDrawn = false
local hadFocus = true

local function paintAll()
	isDrawn = true
	drawIn(rtSymbols, SYMBOL * 4, SYMBOL, function()
		for symbol, paint in ipairs(SYMBOLS) do
			paint((symbol - 0.5) * SYMBOL, SYMBOL / 2, (symbol - 1) * SYMBOL)
		end
	end)
	for suit, page in ipairs(pages) do
		drawIn(page.target, PAGE_W, PAGE_H, function()
			for rank = 1, #RANK_NAMES do
				drawCard(SUITS[suit], rank)
			end
			drawBack()
		end)
	end
end

hook.Add("HUDPaintBackground", "aeris/casino/paint-atlas", function()
	if system.HasFocus() ~= hadFocus then
		hadFocus = not hadFocus
		isDrawn = isDrawn and not hadFocus
	end
	if not isDrawn and Atlas.IsWanted then paintAll() end
end)

hook.Add("OnScreenSizeChanged", "aeris/casino/repaint-atlas", function()
	isDrawn = false
end)

function Atlas.DrawSymbol(symbol, x, y, size, top, bottom)
	top, bottom = top or y, bottom or y + size
	local from, to = math.max(y, top), math.min(y + size, bottom)
	if to <= from then return end

	local left, right = (symbol - 1) / #SYMBOLS, symbol / #SYMBOLS
	surface.SetMaterial(Atlas.Symbols)
	surface.DrawTexturedRectUV(x, from, size, to - from, left, (from - y) / size, right, (to - y) / size)
end

function Atlas.DrawCard(card, x, y, width, height)
	local isHidden = card == 0
	local cellX, cellY = getCell(isHidden and BACK_CELL or Casino.Blackjack.GetRank(card) - 1)
	surface.SetMaterial(pages[isHidden and 1 or Casino.Blackjack.GetSuit(card)].material)
	surface.DrawTexturedRectUV(x, y, width, height, cellX / PAGE_W, cellY / PAGE_H, (cellX + CARD_W) / PAGE_W,
		(cellY + CARD_H) / PAGE_H)
end

