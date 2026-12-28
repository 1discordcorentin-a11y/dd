-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/mini_events/client/cl_respawn.lua
local DEATH = Aeris.MiniEvents.Config.Death

local CARD_W, CARD_H, CARD_Y, CARD_RADIUS = 460, 150, 0.3, 28
local BAR_W, BAR_H = 380, 8
local COLOR_KO = Color(229, 72, 77)

local function drawText(sText, iSize, sWeight, iY, cColor)
	draw.SimpleText(
		sText, Aeris.HUD.Font(iSize, sWeight), ScrW() / 2, iY, cColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
end

hook.Add("HUDPaint", "aeris/mini_events/draw-respawn", function()
	local pLocal = LocalPlayer()
	local flRespawnAt = pLocal:GetNWFloat("Aeris.MiniEvents:RespawnAt", 0)
	if flRespawnAt == 0 then return end

	local flLeft = math.max(flRespawnAt - CurTime(), 0)
	if flLeft == 0 and pLocal:Alive() then return end

	local RNDX = Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() then return end

	local tColors = Aeris.HUD.Colors
	local iW, iH = RY(CARD_W), RY(CARD_H)
	local iX, iY = (ScrW() - iW) / 2, ScrH() * CARD_Y
	local sText = flLeft > 0 and "Tu reviens dans " .. math.ceil(flLeft) .. " s" or "Clique pour revenir"

	RNDX.DrawShadows(RY(CARD_RADIUS), iX, iY, iW, iH, tColors.Shadow, RY(14), RY(30))
	RNDX.Draw(RY(CARD_RADIUS), iX, iY, iW, iH, tColors.Panel)
	drawText("K.O. pendant l'event", 16, "Medium", iY + RY(34), tColors.Muted)
	drawText(sText, 28, "ExtraBold", iY + RY(76), flLeft > 0 and COLOR_KO or tColors.Brand)

	local iBarW, iBarH = RY(BAR_W), RY(BAR_H)
	local iBarX, iBarY = (ScrW() - iBarW) / 2, iY + iH - RY(28)
	RNDX.Draw(iBarH / 2, iBarX, iBarY, iBarW, iBarH, tColors.Surface)
	RNDX.Draw(iBarH / 2, iBarX, iBarY, math.max(iBarW * (1 - flLeft / DEATH.Delay), iBarH), iBarH, tColors.Brand)
end)

