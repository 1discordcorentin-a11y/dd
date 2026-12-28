-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/marker.lua
local SCREEN_MARGIN = 90
local DOT_SIZE = 14
local UNITS_TO_METERS = 0.01905

local function getScreenPos(vPos)
	local tScreen = vPos:ToScreen()
	local iCX, iCY = ScrW() / 2, ScrH() / 2
	local fX, fY = tScreen.x - iCX, tScreen.y - iCY
	if EyeAngles():Forward():Dot(vPos - EyePos()) < 0 then
		fX, fY = -fX, math.abs(fY) + iCY
	end

	local fScale = math.max(math.abs(fX) / (iCX - RY(SCREEN_MARGIN)), math.abs(fY) / (iCY - RY(SCREEN_MARGIN)), 1)

	return iCX + fX / fScale, iCY + fY / fScale
end

function Aeris.HUD.GetMeters(fUnits)
	return math.Round(fUnits * UNITS_TO_METERS)
end

function Aeris.HUD.DrawMarker(vPos, sLabel, fDistance, cBack)
	local RNDX = Argon.RNDX
	local sText = sLabel .. " · " .. Aeris.HUD.GetMeters(fDistance) .. " m"
	local sFont = Aeris.HUD.Font(13, "Bold")
	local iW, iH = Argon:GetTextWidth(sText, sFont) + RY(28), RY(34)
	local iX, iY = getScreenPos(vPos)

	RNDX.DrawShadows(iH / 2, iX - iW / 2, iY - iH / 2, iW, iH, Aeris.HUD.Colors.Shadow, RY(8), RY(18))
	RNDX.Draw(iH / 2, iX - iW / 2, iY - iH / 2, iW, iH, cBack)
	draw.SimpleText(sText, sFont, iX, iY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	RNDX.DrawCircle(iX, iY + iH / 2 + RY(12), RY(DOT_SIZE), color_white)
	RNDX.DrawCircle(iX, iY + iH / 2 + RY(12), RY(DOT_SIZE - 5), cBack)
end

