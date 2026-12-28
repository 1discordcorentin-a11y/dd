-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/ticketdiscret.lua
local RIGHT, TOP = 276, 40
local COMPACT_H, DETAILED_H = 32, 48
local DETAILED_W = 300
local PAD, GAP = 6, 10
local KEY_H, KEY_PAD = 20, 14
local ANIM_SPEED = 10
local MIN_VISIBILITY = 0.01
local COMMAND = "!staff"

local flVisibility, flDetail = 0, 0
local iWaiting = 0
local tLast

local function readTickets()
	local iCount, iLastIndex = 0, 0
	for iIndex, tTicket in pairs(Aeris.Admin.Tickets) do
		if tTicket.taken then continue end

		iCount = iCount + 1
		iLastIndex = math.max(iLastIndex, iIndex)
	end

	return iCount, Aeris.Admin.Tickets[iLastIndex]
end

local function canShow()
	local pLocal = LocalPlayer()

	return Aeris:IsStaff(pLocal) and not Aeris.Admin:IsOnDuty(pLocal)
end

local function getOwnerName(tTicket)
	if not IsValid(tTicket.player) then return "Inconnu" end

	return tTicket.player:getDarkRPVar("rpname") or tTicket.player:Nick()
end

local function drawCompact(RNDX, sLabel, iX, iCY, iRight, iKeyW)
	local tColors = Aeris.HUD.Colors
	local iKeyH = RY(KEY_H)

	draw.SimpleText(sLabel, Aeris.HUD.Font(10, "Bold"), iX, iCY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	RNDX.Draw(RY(6), iRight - iKeyW, iCY - iKeyH / 2, iKeyW, iKeyH, tColors.Surface)
	draw.SimpleText(COMMAND, Aeris.HUD.Font(9, "Bold"), iRight - iKeyW / 2, iCY, tColors.Brand, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

local function drawDetailed(iX, iCY, iMaxW)
	local tColors = Aeris.HUD.Colors
	local sFont = Aeris.HUD.Font(10, "Bold")
	local sTicket = getOwnerName(tLast) .. " : " .. tLast.reason

	draw.SimpleText(Aeris.Police.UI.Fit(sTicket, sFont, iMaxW), sFont, iX, iCY - RY(9), tColors.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(COMMAND .. " pour se mettre en service", Aeris.HUD.Font(9, "Medium"), iX, iCY + RY(9),
		tColors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function drawPill(RNDX)
	local tColors = Aeris.HUD.Colors
	local sLabel = iWaiting > 1 and "tickets en attente" or "ticket en attente"
	local iPad, iGap = RY(PAD), RY(GAP)
	local iBadge = RY(COMPACT_H) - iPad * 2
	local iKeyW = Argon:GetTextWidth(COMMAND, Aeris.HUD.Font(9, "Bold")) + RY(KEY_PAD)
	local iCompactW = iPad * 2 + iBadge + iGap * 2 + Argon:GetTextWidth(sLabel, Aeris.HUD.Font(10, "Bold")) + iKeyW

	local iW = Lerp(flDetail, iCompactW, RY(DETAILED_W))
	local iH = Lerp(flDetail, RY(COMPACT_H), RY(DETAILED_H))
	local iX, iY = ScrW() - RY(RIGHT) - iW, RY(TOP)
	local iCY = iY + iH / 2
	local iTextX, iRight = iX + iPad + iBadge + iGap, iX + iW - iPad

	RNDX.DrawShadows(RY(14), iX, iY, iW, iH, tColors.Shadow, RY(5), RY(12))
	RNDX.Draw(RY(14), iX, iY, iW, iH, tColors.Panel)
	RNDX.DrawCircle(iX + iPad + iBadge / 2, iCY, iBadge, tColors.Brand)
	draw.SimpleText(iWaiting, Aeris.HUD.Font(8, "Bold"), iX + iPad + iBadge / 2, iCY, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	if flDetail > 0.5 then
		drawDetailed(iTextX, iCY, RY(DETAILED_W) - iPad * 2 - iBadge - iGap * 2)
	else
		drawCompact(RNDX, sLabel, iTextX, iCY, iRight, iKeyW)
	end
end

hook.Add("HUDPaint", "aeris/admin/draw-discreet-tickets", function()
	local iCount, tTicket = 0, nil
	if canShow() then iCount, tTicket = readTickets() end
	if iCount > 0 then iWaiting, tLast = iCount, tTicket end

	local flStep = math.min(FrameTime() * ANIM_SPEED, 1)
	flVisibility = Lerp(flStep, flVisibility, iCount > 0 and 1 or 0)
	if flVisibility < MIN_VISIBILITY or not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local bRecent = os.time() - tLast.startTime < Aeris.Admin.Config.TicketDetailDuration
	flDetail = Lerp(flStep, flDetail, bRecent and 1 or 0)

	local RNDX = Argon.RNDX
	if not RNDX then return end

	surface.SetAlphaMultiplier(flVisibility)
	drawPill(RNDX)
	surface.SetAlphaMultiplier(1)
end)

net.Receive("Aeris.Admin:TicketSync", function()
	local tTickets = net.ReadTable(true)
	for _, tTicket in ipairs(tTickets) do
		tTicket.startTime = os.time() - math.floor(CurTime() - tTicket.startTime)
	end

	Aeris.Admin.Tickets = tTickets
	Aeris.Admin:ReloadTickets()
end)

hook.Add("InitPostEntity", "aeris/admin/request-tickets", function()
	net.Start("Aeris.Admin:TicketSync")
	net.SendToServer()
end)

