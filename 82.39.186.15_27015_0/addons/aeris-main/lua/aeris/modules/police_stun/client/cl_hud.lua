-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police_stun/client/cl_hud.lua
local CFG = Aeris.PoliceStun.Config

local COLOR_PAR = Color(242, 176, 30)
local COLOR_EDGE = Color(255, 205, 50)
local COLOR_LOCK = Color(229, 72, 77)
local GRADIENT_UP = Material("vgui/gradient-u")
local GRADIENT_DOWN = Material("vgui/gradient-d")
local GRADIENT_LEFT = Material("vgui/gradient-l")
local GRADIENT_RIGHT = Material("vgui/gradient-r")

local PANEL_BOTTOM = 112
local BADGE_DISTANCE = 1200 * 1200
local EDGE_SIZE = 0.12
local EDGE_BOLTS, EDGE_STEPS = 3, 26
local SHAKE_AMPLITUDE, SHAKE_FREQUENCY = 4, 40

local bWasLocked = false

local function drawEdges(flAlpha)
	local iW, iH = ScrW(), ScrH()
	local iEdge = iH * EDGE_SIZE
	surface.SetDrawColor(COLOR_EDGE.r, COLOR_EDGE.g, COLOR_EDGE.b, flAlpha)
	surface.SetMaterial(GRADIENT_UP)
	surface.DrawTexturedRect(0, 0, iW, iEdge)
	surface.SetMaterial(GRADIENT_DOWN)
	surface.DrawTexturedRect(0, iH - iEdge, iW, iEdge)
	surface.SetMaterial(GRADIENT_LEFT)
	surface.DrawTexturedRect(0, 0, iEdge, iH)
	surface.SetMaterial(GRADIENT_RIGHT)
	surface.DrawTexturedRect(iW - iEdge, 0, iEdge, iH)
end

local function drawEdgeBolts()
	local iW, iH = ScrW(), ScrH()
	surface.SetDrawColor(255, 246, 190, 220)

	for _ = 1, EDGE_BOLTS do
		local bSide, bFar = math.random(2) == 1, math.random(2) == 1
		local iLength, iDepth = bSide and iH or iW, bSide and iW or iH
		local iX, iY

		for i = 0, EDGE_STEPS do
			local iAlong, iAcross = iLength * i / EDGE_STEPS, math.random(0, RY(46))
			if bFar then iAcross = iDepth - iAcross end

			local iNextX, iNextY = bSide and iAcross or iAlong, bSide and iAlong or iAcross
			if iX then surface.DrawLine(iX, iY, iNextX, iNextY) end
			iX, iY = iNextX, iNextY
		end
	end
end

local function drawStatusPanel(sBadge, cBadge, sText, flLeft, flTotal)
	local RNDX, tColors = Argon.RNDX, Aeris.HUD.Colors
	local sBadgeFont, sTextFont = Aeris.HUD.Font(12, "Bold"), Aeris.HUD.Font(14, "Bold")
	local iPad, iGap = RY(16), RY(12)
	local iBadgeW, iBadgeH = Argon:GetTextWidth(sBadge, sBadgeFont) + RY(20), RY(28)
	local sTime = math.ceil(flLeft) .. " s"
	local iTimeW = Argon:GetTextWidth("00 s", sTextFont)
	local iW = iPad * 2 + iBadgeW + iGap * 2 + Argon:GetTextWidth(sText, sTextFont) + iTimeW
	local iH = RY(66)
	local iX, iY = (ScrW() - iW) / 2, ScrH() - iH - RY(PANEL_BOTTOM)
	local iCY = iY + RY(27)

	RNDX.DrawShadows(RY(18), iX, iY, iW, iH, tColors.Shadow, RY(8), RY(20))
	RNDX.Draw(RY(18), iX, iY, iW, iH, tColors.Panel)
	RNDX.Draw(RY(9), iX + iPad, iCY - iBadgeH / 2, iBadgeW, iBadgeH, cBadge)
	draw.SimpleText(sBadge, sBadgeFont, iX + iPad + iBadgeW / 2, iCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(sText, sTextFont, iX + iPad + iBadgeW + iGap, iCY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sTime, sTextFont, iX + iW - iPad, iCY, tColors.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local iBarW, iBarH = iW - iPad * 2, RY(6)
	local iBarY = iY + iH - iBarH - RY(11)
	RNDX.Draw(iBarH / 2, iX + iPad, iBarY, iBarW, iBarH, tColors.Surface)
	RNDX.Draw(iBarH / 2, iX + iPad, iBarY, math.max(iBarW * flLeft / flTotal, iBarH), iBarH, cBadge)
end

local function shakeOnLock(bLocked)
	if bLocked and not bWasLocked then
		util.ScreenShake(EyePos(), SHAKE_AMPLITUDE, SHAKE_FREQUENCY, CFG.LockLength, 100)
	end
	bWasLocked = bLocked
end

local function drawVictim(ply)
	local flLeft = Aeris.PoliceStun.GetTimeLeft(ply)
	local bLocked = Aeris.PoliceStun.IsLocked(ply)
	shakeOnLock(bLocked)

	if flLeft == 0 then
		local flImmunity = Aeris.PoliceStun.GetImmunityLeft(ply)
		if flImmunity > 0 and Aeris.HUD.ShouldDraw() and not Aeris.Interaction.IsCuffed(ply) then
			drawStatusPanel("OK", Aeris.HUD.Colors.Brand, "Résistance à la paralysie", flImmunity, CFG.ImmunityTime)
		end

		return
	end

	drawEdges(bLocked and math.Rand(70, 115) or 35 + math.sin(CurTime() * 5) * 12)
	if bLocked then drawEdgeBolts() end

	local sText = bLocked and "Paralysie : impossible de bouger !" or "Paralysie : mouvements ralentis"
	drawStatusPanel("PAR", bLocked and COLOR_LOCK or COLOR_PAR, sText, flLeft, CFG.Duration)
end

local function drawBadge(ply)
	local vHead = Aeris.Bones:GetDisplayOverheadPos(ply)
	if vHead:DistToSqr(EyePos()) > BADGE_DISTANCE then return end

	local trSight = util.TraceLine({start = EyePos(), endpos = vHead, mask = MASK_SOLID_BRUSHONLY})
	if trSight.Hit then return end

	local tScreen = vHead:ToScreen()
	if not tScreen.visible then return end

	local flLeft = Aeris.PoliceStun.GetTimeLeft(ply)
	local sText = "PAR  " .. math.ceil(flLeft) .. " s"
	local sFont = Aeris.HUD.Font(12, "Bold")
	local iW, iH = Argon:GetTextWidth(sText, sFont) + RY(24), RY(30)
	local iX, iY = tScreen.x - iW / 2, tScreen.y - iH - RY(34)
	local iBarW, iBarH = iW - RY(16), RY(4)

	Argon.RNDX.Draw(RY(10), iX, iY, iW, iH, COLOR_PAR)
	draw.SimpleText(sText, sFont, tScreen.x, iY + RY(12), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	Argon.RNDX.Draw(iBarH / 2, iX + RY(8), iY + iH - RY(8), iBarW * flLeft / CFG.Duration, iBarH, color_white)
end

hook.Add("HUDPaint", "aeris/police-stun/status", function()
	local pLocal = LocalPlayer()
	drawVictim(pLocal)

	for _, ply in player.Iterator() do
		if ply == pLocal or ply:IsDormant() or not Aeris.PoliceStun.IsParalyzed(ply) then continue end

		drawBadge(ply)
	end
end)

