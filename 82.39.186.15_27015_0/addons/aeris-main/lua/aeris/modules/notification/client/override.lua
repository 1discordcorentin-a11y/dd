-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/notification/client/override.lua
local CFG = Aeris.Notifications.Config

local RADIUS = 18
local PAD_X, PAD_Y = 10, 9
local BADGE_SIZE, ICON_SIZE = 30, 18
local TEXT_GAP, TEXT_RIGHT = 12, 18
local BAR_H, BAR_GAP = 6, 7
local COUNT_H, COUNT_PAD, COUNT_GAP = 20, 7, 10
local FONT_SIZE, COUNT_FONT_SIZE = 13, 9
local LINE_SPACING = 1.2
local SLIDE_DISTANCE = 60
local FADE_TIME = 0.3
local MOVE_RATE, PROGRESS_RATE = 14, 10
local PULSE_TIME, PULSE_SCALE = 0.3, 0.2
local LOOP_SHARE, LOOP_TIME = 0.3, 1.2

local STYLES = {
	[NOTIFY_GENERIC] = {color = Color(28, 123, 236), icon = "aeris/shop_v2/icons/info.png"},
	[NOTIFY_ERROR] = {color = Color(229, 72, 77), icon = "aeris/phone/icons/close.png"},
	[NOTIFY_UNDO] = {color = Color(139, 79, 224), icon = "aeris/phone/icons/undo.png"},
	[NOTIFY_HINT] = {color = Color(47, 191, 113), icon = "aeris/phone/icons/check.png"},
	[NOTIFY_CLEANUP] = {color = Color(242, 165, 22), icon = "aeris/phone/icons/trash.png"}
}
local COLOR_TRACK = Color(11, 34, 82, 255 * 0.12)

local notices = {}
local ticketShift = 0

local function easeOut(fraction)
	return 1 - (1 - math.Clamp(fraction, 0, 1)) ^ 3
end

local function approach(current, target, rate)
	return Lerp(1 - math.exp(-rate * RealFrameTime()), current, target)
end

local function getDuration(length)
	return math.Clamp(tonumber(length) or CFG.DefaultDuration, CFG.MinDuration, CFG.MaxDuration)
end

local function getLineHeight(font)
	return draw.GetFontHeight(font) * LINE_SPACING
end

local function wrapText(text, font, maxWidth, maxHeight)
	local lines = string.Explode("\n", DarkRP.textWrap(text, font, maxWidth))
	local maxLines = math.max(1, math.floor(maxHeight / getLineHeight(font)))
	if #lines <= maxLines then return lines end

	local last = lines[maxLines] .. "…"
	while Argon:GetTextWidth(last, font) > maxWidth do
		last = utf8.sub(last, 1, utf8.len(last) - 2) .. "…"
	end
	lines[maxLines] = last

	return {unpack(lines, 1, maxLines)}
end

local function measure(notice)
	local font = Aeris.HUD.Font(FONT_SIZE, "Medium")
	local countFont = Aeris.HUD.Font(COUNT_FONT_SIZE, "Bold")
	local countW = 0
	if notice.count > 1 then
		notice.countW = math.max(RY(COUNT_H), Argon:GetTextWidth("×" .. notice.count, countFont) + RY(COUNT_PAD * 2))
		countW = notice.countW + RY(COUNT_GAP)
	end

	local chromeW = RY(PAD_X + BADGE_SIZE + TEXT_GAP + TEXT_RIGHT) + countW
	local barH = notice.uid and RY(BAR_H + BAR_GAP) or 0
	local chromeH = RY(PAD_Y * 2) + barH
	notice.lines = wrapText(notice.text, font, RY(CFG.MaxWidth) - chromeW, RY(CFG.Bottom - CFG.Top) - chromeH)

	local textW = 0
	for _, line in ipairs(notice.lines) do
		textW = math.max(textW, Argon:GetTextWidth(line, font))
	end

	notice.barH = barH
	notice.w = math.max(RY(CFG.MinWidth), textW + chromeW)
	notice.h = math.max(RY(BADGE_SIZE), #notice.lines * getLineHeight(font)) + chromeH
	notice.screenH = ScrH()
end

local function dismiss(notice)
	notice.dieAt = math.min(notice.dieAt, RealTime())
end

local function isAlive(notice)
	return RealTime() < notice.dieAt
end

local function insert(notice)
	local index = 1
	while not notice.uid and notices[index] and notices[index].uid do
		index = index + 1
	end

	notice.count = 1
	notice.bornAt = RealTime()
	notice.pulseAt = 0
	table.insert(notices, index, notice)
end

local function addNotice(text, kind, length)
	text = string.Trim(tostring(text or ""))
	if text == "" then return end

	kind = STYLES[kind] and kind or NOTIFY_GENERIC
	Aeris:PlaySound("common_message_on", CFG.Volume)

	local dieAt = RealTime() + getDuration(length)
	for _, notice in ipairs(notices) do
		if not notice.uid and notice.text == text and notice.kind == kind and isAlive(notice) then
			notice.count = notice.count + 1
			notice.dieAt = math.max(notice.dieAt, dieAt)
			notice.pulseAt = RealTime()
			notice.lines = nil
			return
		end
	end

	insert({text = text, kind = kind, dieAt = dieAt})
end

local function findProgress(uid)
	for _, notice in ipairs(notices) do
		if notice.uid == uid and isAlive(notice) then return notice end
	end
end

local function getTicketShift()
	local shift = Aeris.Admin.ticketOverlayProgress or 0
	local tickets = Aeris.Admin.vTickets
	if IsValid(tickets) and tickets:IsVisible() and tickets:GetY() + tickets:GetTall() > RY(CFG.Top) then
		shift = 1
	end

	return shift
end

local function layout()
	local y, bottom = RY(CFG.Top), RY(CFG.Bottom)
	ticketShift = approach(ticketShift, getTicketShift(), MOVE_RATE)

	for i = #notices, 1, -1 do
		if RealTime() > notices[i].dieAt + FADE_TIME then table.remove(notices, i) end
	end

	for i, notice in ipairs(notices) do
		if not notice.lines or notice.screenH ~= ScrH() then measure(notice) end
		if i > 1 and not notice.uid and y + notice.h > bottom + 1 then dismiss(notice) end
		if isAlive(notice) then
			notice.y = approach(notice.y or y, y, MOVE_RATE)
			y = y + notice.h + RY(CFG.Gap)
		end
	end
end

local function drawBadge(RNDX, notice, x, y)
	local style = STYLES[notice.kind]
	local pulse = 1 - math.Clamp((RealTime() - notice.pulseAt) / PULSE_TIME, 0, 1)
	local size = RY(BADGE_SIZE) * (1 + pulse * PULSE_SCALE)
	local icon = RY(ICON_SIZE)
	RNDX.DrawCircle(x, y, size, style.color)
	RNDX.DrawMaterial(0, x - icon / 2, y - icon / 2, icon, icon, color_white, Argon:Material(style.icon))
end

local function drawBar(RNDX, notice, x, y, w)
	local h = RY(BAR_H)
	local start, share = 0, 0
	if notice.fraction then
		notice.shown = approach(notice.shown or 0, math.Clamp(notice.fraction, 0, 1), PROGRESS_RATE)
		share = notice.shown
	else
		local cursor = RealTime() / LOOP_TIME % 1 * (1 + LOOP_SHARE)
		start = math.max(0, cursor - LOOP_SHARE)
		share = math.min(cursor, 1) - start
	end

	RNDX.Draw(h / 2, x, y, w, h, COLOR_TRACK)
	if w * share >= 1 then
		RNDX.Draw(math.min(h, w * share) / 2, x + w * start, y, w * share, h, STYLES[notice.kind].color)
	end
end

local function drawNotice(RNDX, notice)
	local colors = Aeris.HUD.Colors
	local w, h = notice.w, notice.h
	local shown = easeOut((RealTime() - notice.bornAt) / FADE_TIME)
	local left = 1 - easeOut((RealTime() - notice.dieAt) / FADE_TIME)
	local visibility = math.min(shown, left)
	local x = ScrW() - RY(CFG.Right) - w - ticketShift * RY(CFG.TicketShift) + (1 - visibility) * RY(SLIDE_DISTANCE)
	local y = notice.y or RY(CFG.Top)
	local contentH = h - notice.barH

	surface.SetAlphaMultiplier(visibility)
	RNDX.DrawShadows(RY(RADIUS), x, y, w, h, colors.Shadow, RY(6), RY(16))
	RNDX.Draw(RY(RADIUS), x, y, w, h, colors.Panel)
	drawBadge(RNDX, notice, x + RY(PAD_X + BADGE_SIZE / 2), y + contentH / 2)

	local font = Aeris.HUD.Font(FONT_SIZE, "Medium")
	local lineH = getLineHeight(font)
	local textX = x + RY(PAD_X + BADGE_SIZE + TEXT_GAP)
	local textY = y + contentH / 2 - #notice.lines * lineH / 2
	for i, line in ipairs(notice.lines) do
		draw.SimpleText(line, font, textX, textY + (i - 0.5) * lineH, colors.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
	end

	if notice.uid then drawBar(RNDX, notice, x + RY(PAD_X + 6), y + contentH - RY(1), w - RY(PAD_X + 6) * 2) end
	if notice.count > 1 then
		local countX, countH = x + w - RY(PAD_X + 2) - notice.countW, RY(COUNT_H)
		RNDX.Draw(countH / 2, countX, y + contentH / 2 - countH / 2, notice.countW, countH, colors.Surface)
		draw.SimpleText("×" .. notice.count, Aeris.HUD.Font(COUNT_FONT_SIZE, "Bold"), countX + notice.countW / 2,
			y + contentH / 2, colors.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	surface.SetAlphaMultiplier(1)
end

notification._AddLegacy = notification._AddLegacy or notification.AddLegacy
notification.AddLegacy = addNotice

function notification.AddProgress(uid, text, fraction)
	text = tostring(text or "")
	local notice = findProgress(uid)
	if not notice then
		return insert({uid = uid, text = text, kind = NOTIFY_GENERIC, dieAt = math.huge, fraction = fraction})
	end

	if notice.text ~= text then
		notice.text = text
		notice.lines = nil
	end
	notice.fraction = fraction
end

function notification.Kill(uid)
	local notice = findProgress(uid)
	if notice then dismiss(notice) end
end

hook.Add("PostRenderVGUI", "aeris/notification/draw", function()
	local RNDX = Argon.RNDX
	if #notices == 0 or not RNDX then return end

	layout()
	for i = #notices, 1, -1 do
		if notices[i].lines then drawNotice(RNDX, notices[i]) end
	end
end)

hook.Add("Initialize", "Aeris.Notifications.DisableHints", function()
	GAMEMODE:SuppressHint("OpeningMenu")
	GAMEMODE:SuppressHint("Annoy1")
	GAMEMODE:SuppressHint("Annoy2")
end)

net.Receive("Aeris.Notifications.Add", function()
	local text = net.ReadString()
	local kind = net.ReadInt(8)
	addNotice(text, kind, net.ReadInt(32))
end)

