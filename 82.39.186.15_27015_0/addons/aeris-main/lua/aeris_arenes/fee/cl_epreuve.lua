-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/fee/cl_epreuve.lua
local CONFIG = include("aeris_arenes/fee/sh_epreuve.lua")
local NOTICE = CONFIG.NOTICE
local SOUND_DIR = "pokemon/ballonlea_fee/"
local MESSAGE_TIME = 6
local COLOR_BOX = Color(250, 250, 250)
local COLOR_SHADOW = Color(0, 0, 0, 90)
local COLOR_INK = Color(30, 30, 30)
local COLOR_PILL = Color(55, 55, 60)
local COLOR_PILL_TEXT = Color(255, 255, 255)
local DIALOG = {x = 0.16, y = 0.73, w = 0.68, h = 0.14, padding = 0.04}
local CHOICES = {w = 0.2, row = 0.052, padding = 0.011, gap = 0.009}
local SHADOW_OFFSET = 0.004
local CHEVRON_SIZE = 0.012
local CHEVRON_THICKNESS = 0.007
local KEYS_UP = {[KEY_UP] = true, [KEY_W] = true}
local KEYS_DOWN = {[KEY_DOWN] = true, [KEY_S] = true}
local KEYS_CONFIRM = {[KEY_ENTER] = true, [KEY_PAD_ENTER] = true, [KEY_SPACE] = true, [KEY_E] = true}

local scrW, scrH = ScrW(), ScrH()
local panel
local message = {text = "", untilTime = 0}

local function createFonts()
	surface.CreateFont("AerisAreneFee.Dialog", {font = "Roboto", size = math.Round(scrH * 0.031), weight = 600})
end
createFonts()

local function dialogRect()
	return scrW * DIALOG.x, scrH * DIALOG.y, scrW * DIALOG.w, scrH * DIALOG.h
end

local function choicesRect(count)
	local dx, dy, dw = dialogRect()
	local w = scrW * CHOICES.w
	local h = count * scrH * CHOICES.row + 2 * scrH * CHOICES.padding

	return dx + dw - w - scrW * CHOICES.gap, dy - h - scrH * CHOICES.gap, w, h
end

local function rowRect(count, index)
	local x, y, w = choicesRect(count)
	local rowH = scrH * CHOICES.row

	return x, y + scrH * CHOICES.padding + (index - 1) * rowH, w, rowH
end

local function roundedBox(x, y, w, h, color)
	local radius = math.floor(math.min(w, h) * 0.45)
	local offset = scrH * SHADOW_OFFSET
	draw.RoundedBox(radius, x, y + offset, w, h, COLOR_SHADOW)
	draw.RoundedBox(radius, x, y, w, h, color)
end

local function drawDialog(text)
	local x, y, w, h = dialogRect()
	roundedBox(x, y, w, h, COLOR_BOX)
	surface.SetFont("AerisAreneFee.Dialog")
	local _, textH = surface.GetTextSize(text)
	draw.DrawText(text, "AerisAreneFee.Dialog", x + scrW * DIALOG.padding, y + (h - textH) * 0.5, COLOR_INK)
end

local function drawChevron(cx, cy)
	local size, thick = scrH * CHEVRON_SIZE, scrH * CHEVRON_THICKNESS
	local left, right = cx - size * 0.5, cx + size * 0.5
	draw.NoTexture()
	surface.SetDrawColor(COLOR_INK)
	surface.DrawPoly({
		{x = left, y = cy - size},
		{x = left + thick, y = cy - size},
		{x = right + thick, y = cy},
		{x = right, y = cy},
	})
	surface.DrawPoly({
		{x = right, y = cy},
		{x = right + thick, y = cy},
		{x = left + thick, y = cy + size},
		{x = left, y = cy + size},
	})
end

local function drawChoices(answers, selected)
	local count = #answers
	local x, y, w, h = choicesRect(count)
	roundedBox(x, y, w, h, COLOR_BOX)
	for i, answer in ipairs(answers) do
		local rx, ry, rw, rh = rowRect(count, i)
		local textX, textY = rx + rw * 0.14, ry + rh * 0.5
		local textColor = COLOR_INK
		if i == selected then
			local pillH = rh * 0.86
			local pillX = rx + rw * 0.08
			draw.RoundedBox(math.floor(pillH * 0.5), pillX, textY - pillH * 0.5, rw * 0.88, pillH, COLOR_PILL)
			drawChevron(pillX, textY)
			textColor = COLOR_PILL_TEXT
		end
		draw.SimpleText(answer, "AerisAreneFee.Dialog", textX, textY, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function closePanel()
	if IsValid(panel) then panel:Remove() end
end

local function say(text)
	message.text = text
	message.untilTime = RealTime() + MESSAGE_TIME
end

local function sendAnswer(choice)
	net.Start("aeris/arenes/fee/epreuve/answer")
	net.WriteUInt(choice, 2)
	net.SendToServer()
	closePanel()
end

local function rowAt(count, mx, my)
	for i = 1, count do
		local x, y, w, h = rowRect(count, i)
		if mx >= x and mx <= x + w and my >= y and my <= y + h then return i end
	end
end

local function openQuestion(round)
	closePanel()
	local question = CONFIG.QUESTIONS[round]
	local count = #question.answers
	panel = vgui.Create("DPanel")
	panel:SetSize(scrW, scrH)
	panel:SetPos(0, 0)
	panel:MakePopup()
	panel.selected = 1
	panel.Paint = function(self)
		drawDialog(question.text)
		drawChoices(question.answers, self.selected)
	end
	panel.OnCursorMoved = function(self, mx, my)
		self.selected = rowAt(count, mx, my) or self.selected
	end
	panel.OnMousePressed = function(_, button)
		if button ~= MOUSE_LEFT then return end

		local row = rowAt(count, gui.MousePos())
		if row then sendAnswer(row) end
	end
	panel.OnKeyCodePressed = function(self, key)
		if KEYS_UP[key] then self.selected = math.max(1, self.selected - 1) end
		if KEYS_DOWN[key] then self.selected = math.min(count, self.selected + 1) end
		if KEYS_CONFIRM[key] then sendAnswer(self.selected) end
	end
end

net.Receive("aeris/arenes/fee/epreuve/question", function()
	local round = net.ReadUInt(3)
	openQuestion(round)
end)

net.Receive("aeris/arenes/fee/epreuve/result", function()
	local round, choice = net.ReadUInt(3), net.ReadUInt(2)
	local question = CONFIG.QUESTIONS[round]
	if not question or not question.answers[choice] then return end

	local correct = question.correct[choice]
	surface.PlaySound(SOUND_DIR .. (correct and "bonne_reponse.wav" or "mauvaise_reponse.wav"))
	say(question.replies[choice])
	closePanel()
end)

local NOTICE_HANDLERS = {
	[NOTICE.FINISHED] = function(value)
		surface.PlaySound(SOUND_DIR .. "arrivee.wav")
		say(string.format("Mission réussie !\nBonnes réponses du premier coup : %d / %d", value, CONFIG.ROUNDS))
	end,
}

net.Receive("aeris/arenes/fee/epreuve/notice", function()
	local kind, value = net.ReadUInt(3), net.ReadUInt(3)
	local handler = NOTICE_HANDLERS[kind]
	if handler then handler(value) end
end)

hook.Add("HUDPaint", "aeris/arenes/fee/quiz-hud", function()
	if IsValid(panel) or RealTime() > message.untilTime then return end

	drawDialog(message.text)
end)

hook.Add("OnScreenSizeChanged", "aeris/arenes/fee/quiz-fonts", function()
	scrW, scrH = ScrW(), ScrH()
	createFonts()
end)

