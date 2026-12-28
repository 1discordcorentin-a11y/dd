-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/client/cl_hud.lua
local UNITS_TO_KMH = 0.068
local LABEL_SPACING = 0.1
local FILL_LERP = 10
local TURBO_KEY = "MAJ"

local COLOR_SEPARATOR = Color(0, 0, 0, 255 * 0.1)
local COLOR_BAR_BG = Color(11, 34, 82, 255 * 0.12)
local COLOR_READY = Color(47, 191, 113)
local COLOR_BOOST = Color(242, 140, 30)

local flFill = 1

local function GetTurboState(eBike, flNow)
	local flEnd, flReady = eBike:GetTurboEnd(), eBike:GetTurboReady()

	if flNow < flEnd then
		return (flEnd - flNow) / eBike.TurboTime, COLOR_BOOST, "Turbo !"
	end

	if flNow < flReady then
		local flLeft = flReady - flNow

		return 1 - flLeft / eBike.TurboCooldown, Aeris.HUD.Colors.Brand, string.format("Recharge %.1f s", flLeft)
	end

	return 1, COLOR_READY, "Prêt"
end

local function GetLocalBike()
	local eSeat = LocalPlayer():GetVehicle()
	local eBike = IsValid(eSeat) and eSeat:GetParent()
	if not IsValid(eBike) or not eBike.IsAerisVelo then return end

	return eBike
end

hook.Add("HUDPaint", "Aeris.VeloSeller:TurboHUD", function()
	local RNDX = Argon and Argon.RNDX
	if not RNDX or not Aeris.HUD or not Aeris.HUD.ShouldDraw() then return end

	local eBike = GetLocalBike()
	if not eBike then return end

	local flTarget, cState, sState = GetTurboState(eBike, CurTime())
	flFill = Lerp(FrameTime() * FILL_LERP, flFill, math.Clamp(flTarget, 0, 1))

	local tColors = Aeris.HUD.Colors
	local sLabelFont = Aeris.HUD.Font(13, "Bold")
	local sValueFont = Aeris.HUD.Font(20, "Bold")
	local sSpeedFont = Aeris.HUD.Font(30, "Bold")
	local sSpeed = tostring(math.floor(math.abs(eBike:GetSpeed()) * UNITS_TO_KMH))

	local iPadX, iPadY, iGap = RY(20), RY(10), RY(14)
	local iKeySize, iSepW, iSepH, iBarH = RY(32), RY(2), RY(32), RY(6)
	local iUnitW = Aeris.HUD.DrawSpacedText("KM/H", sLabelFont, 0, 0, nil, LABEL_SPACING)
	local iSpeedW = math.max(Argon:GetTextWidth("888", sSpeedFont), iUnitW)
	local iColW = math.max(RY(150), Aeris.HUD.DrawSpacedText("TURBO", sLabelFont, 0, 0, nil, LABEL_SPACING))

	local sKeyFont = Aeris.HUD.Font(14, "Bold")
	local iKeyW = math.max(iKeySize, Argon:GetTextWidth(TURBO_KEY, sKeyFont) + RY(16))

	local iH = RY(60) + iPadY * 2
	local iW = iPadX * 2 + iSpeedW + iGap * 4 + iSepW * 2 + iColW + iKeyW
	local iX, iY = (ScrW() - iW) / 2, ScrH() - RY(40) - iH
	local iCY = iY + iH / 2

	RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)

	local iSpeedCX = iX + iPadX + iSpeedW / 2
	draw.SimpleText(sSpeed, sSpeedFont, iSpeedCX, iCY - RY(6), tColors.Ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	Aeris.HUD.DrawSpacedText("KM/H", sLabelFont, iSpeedCX, iCY + RY(12), tColors.Muted, LABEL_SPACING, TEXT_ALIGN_CENTER)

	local iSep1X = iX + iPadX + iSpeedW + iGap
	RNDX.Draw(0, iSep1X, iCY - iSepH / 2, iSepW, iSepH, COLOR_SEPARATOR)

	local iColX = iSep1X + iSepW + iGap
	Aeris.HUD.DrawSpacedText("TURBO", sLabelFont, iColX, iCY - RY(24), tColors.Muted, LABEL_SPACING)
	draw.SimpleText(sState, sValueFont, iColX, iCY + RY(1), cState, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local iBarY = iCY + RY(18)
	RNDX.Draw(iBarH / 2, iColX, iBarY, iColW, iBarH, COLOR_BAR_BG)
	RNDX.Draw(iBarH / 2, iColX, iBarY, math.max(iBarH, iColW * flFill), iBarH, cState)

	local iSep2X = iColX + iColW + iGap
	RNDX.Draw(0, iSep2X, iCY - iSepH / 2, iSepW, iSepH, COLOR_SEPARATOR)

	local iKeyX = iSep2X + iSepW + iGap
	RNDX.Draw(RY(10), iKeyX, iCY - iKeySize / 2, iKeyW, iKeySize, tColors.Surface)
	draw.SimpleText(TURBO_KEY, sKeyFont, iKeyX + iKeyW / 2, iCY, tColors.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

