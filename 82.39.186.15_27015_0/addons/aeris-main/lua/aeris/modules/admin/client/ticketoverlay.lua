-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/ticketoverlay.lua
local TICKET_STATE = Aeris.Admin.Config.TicketState
local CLOSED_DISPLAY_TIME = 6
local ANIM_SPEED = 8
local PULSE_SPEED = 4
local STAFF_REFRESH_DELAY = 1
local TAKEN_SOUND = "buttons/button15.wav"
local CARD_W, CARD_MARGIN, CARD_Y = 320, 40, 372
local PAD = 16
local REASON_Y, REASON_FONT = 56, 16
local BAR_H, FOOTER_H = 32, 42

local tTicket = {
	state = TICKET_STATE.NONE
}
local fProgress = 0
local iStaffOnDuty = 0

local function getName(pPlayer)
	if not IsValid(pPlayer) then return "un staff" end

	return pPlayer:getDarkRPVar("rpname") or pPlayer:Nick()
end

local function formatDuration(fSeconds)
	local iSeconds = math.max(math.floor(fSeconds), 0)

	return string.format("%02d:%02d", math.floor(iSeconds / 60), iSeconds % 60)
end

local function isVisible()
	if tTicket.state == TICKET_STATE.NONE then return false end
	if tTicket.state ~= TICKET_STATE.CLOSED then return true end

	return CurTime() - tTicket.closedAt < CLOSED_DISPLAY_TIME
end

local function getStateStyle()
	local tColors = Aeris.Police.UI.Colors
	if tTicket.state == TICKET_STATE.WAITING then
		return {
			badge = "En attente",
			bg = tColors.goldSoft,
			fg = tColors.goldDark,
			info = "Position dans la file : #" .. tTicket.position
		}
	end

	if tTicket.state == TICKET_STATE.TAKEN then
		return {
			badge = "Pris en charge",
			bg = tColors.surface,
			fg = tColors.brand,
			info = "Pris par " .. tTicket.adminName
		}
	end

	return {
		badge = "Fermé",
		bg = tColors.greenSoft,
		fg = tColors.green,
		info = "Fermé par " .. tTicket.adminName
	}
end

local function getPulse()
	if tTicket.state ~= TICKET_STATE.WAITING then return 1 end

	return 0.5 + math.abs(math.sin(CurTime() * PULSE_SPEED)) * 0.5
end

local function drawOverlay(x, y, w, h)
	local RNDX = Argon.RNDX
	local UI = Aeris.Police.UI
	local tColors = Aeris.HUD.Colors
	local tStyle = getStateStyle()
	local sSmallFont, sInfoFont = Aeris:Font(14, "Medium"), Aeris:Font(17, "Bold")
	local iPad = RY(PAD)

	RNDX.DrawShadows(RY(20), x, y, w, h, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(20), x, y, w, h, tColors.Panel)
	draw.SimpleText("Mon ticket", Aeris:Font(20, "Bold"), x + iPad, y + RY(30), tColors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	local iTagW = Aeris.Admin.DrawPill(tStyle.badge, x + w - iPad, y + RY(30), tStyle.bg, tStyle.fg)
	RNDX.DrawCircle(x + w - iPad - iTagW - RY(12), y + RY(30), RY(9), ColorAlpha(tStyle.fg, 255 * getPulse()))

	draw.DrawText(tTicket.wrappedReason, Aeris:Font(REASON_FONT, "Medium"), x + iPad, y + RY(REASON_Y),
		tColors.Muted)

	local iBarY = y + RY(REASON_Y) + tTicket.reasonH + RY(10)
	RNDX.Draw(RY(10), x + iPad, iBarY, w - iPad * 2, RY(BAR_H), tStyle.bg)
	draw.SimpleText(UI.Fit(tStyle.info, sInfoFont, w - iPad * 2 - RY(20)), sInfoFont, x + w / 2,
		iBarY + RY(BAR_H) / 2, tStyle.fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local iBottom = y + h - RY(12)
	local fEnd = tTicket.closedAt or CurTime()
	local sDuration = "Ouvert depuis " .. formatDuration(fEnd - tTicket.startTime)
	draw.SimpleText("Staffs en service : " .. iStaffOnDuty, sSmallFont, x + iPad, iBottom, tColors.Muted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(sDuration, sSmallFont, x + w - iPad, iBottom, tColors.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

net.Receive("Aeris.Admin:TicketStatus", function()
	local iState = net.ReadUInt(2)
	local sReason = net.ReadString()
	local fStartTime = net.ReadFloat()
	local pAdmin = net.ReadEntity()
	local iPosition = net.ReadUInt(8)

	local bJustTaken = iState == TICKET_STATE.TAKEN and tTicket.state ~= TICKET_STATE.TAKEN
	if bJustTaken then
		surface.PlaySound(TAKEN_SOUND)
	end

	local sFont = Aeris:Font(REASON_FONT, "Medium")
	local sWrapped = DarkRP.textWrap(sReason:gsub("%s+", " "), sFont, RY(CARD_W - PAD * 2))
	local _, iBreaks = string.gsub(sWrapped, "\n", "")

	tTicket = {
		state = iState,
		wrappedReason = sWrapped,
		reasonH = (iBreaks + 1) * draw.GetFontHeight(sFont),
		startTime = fStartTime,
		adminName = getName(pAdmin),
		position = iPosition,
		closedAt = iState == TICKET_STATE.CLOSED and CurTime() or nil
	}
end)

timer.Create("Aeris.Admin:TicketOverlayStaffCount", STAFF_REFRESH_DELAY, 0, function()
	if tTicket.state == TICKET_STATE.NONE then return end

	iStaffOnDuty = Aeris.Admin:GetStaffCount()
end)

hook.Add("HUDPaint", "Aeris.Admin:TicketOverlay", function()
	local fTarget = isVisible() and 1 or 0
	fProgress = Lerp(FrameTime() * ANIM_SPEED, fProgress, fTarget)
	Aeris.Admin.ticketOverlayProgress = fProgress
	if fProgress < 0.01 then return end

	local iW = RY(CARD_W)
	local iMargin = RY(CARD_MARGIN)
	local iH = RY(REASON_Y) + tTicket.reasonH + RY(10 + BAR_H + FOOTER_H)
	local iX = ScrW() - iW - iMargin + (1 - fProgress) * (iW + iMargin)

	local vAdminTickets = Aeris.Admin.vTickets
	if IsValid(vAdminTickets) and vAdminTickets:IsVisible() then
		iX = iX - iW - RY(12)
	end

	surface.SetAlphaMultiplier(fProgress)
	drawOverlay(iX, RY(CARD_Y), iW, iH)
	surface.SetAlphaMultiplier(1)
end)

