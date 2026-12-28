-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/ticketalert.lua
local FADE_TIME = 0.6
local ALERT_SOUND = "buttons/button17.wav"
local CARD_W, CARD_H = 720, 210
local BACKGROUND = Color(11, 34, 82, 170)

local fStart = 0
local sStaff = ""

net.Receive("Aeris.Admin:TicketAlert", function()
	sStaff = net.ReadString()
	fStart = RealTime()
	surface.PlaySound(ALERT_SOUND)
end)

hook.Add("DrawOverlay", "aeris/admin/draw-ticket-alert", function()
	local fDuration = Aeris.Admin.Config.TicketAlertDuration
	local fElapsed = RealTime() - fStart
	if fStart == 0 or fElapsed >= fDuration then return end

	local tColors = Aeris.HUD.Colors
	local iW, iH = RY(CARD_W), RY(CARD_H)
	local iX, iY = (ScrW() - iW) / 2, (ScrH() - iH) / 2
	local iCenterX = ScrW() / 2
	local sFont = Aeris:Font(22, "Medium")
	local sText = Aeris.Police.UI.Fit(sStaff, sFont, RY(CARD_W - 330)) .. " s'occupe de ton ticket."

	surface.SetAlphaMultiplier(math.Clamp(math.min(fElapsed, fDuration - fElapsed) / FADE_TIME, 0, 1))
	surface.SetDrawColor(BACKGROUND)
	surface.DrawRect(0, 0, ScrW(), ScrH())
	Argon.RNDX.Draw(RY(28), iX, iY, iW, iH, color_white)
	Aeris:DrawAlertBadge(iCenterX, iY)
	draw.SimpleText("Mets-toi à l'écart du RP", Aeris:Font(46, "Bold"), iCenterX, iY + RY(68), tColors.Text,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(sText, sFont, iCenterX, iY + RY(120), tColors.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Attends qu'il vienne te voir.", sFont, iCenterX, iY + RY(152), tColors.Muted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end)

