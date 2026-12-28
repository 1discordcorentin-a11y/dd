-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/escape/client/layout.lua
local Escape = Aeris.Escape
local DISC = Escape.Config.Disc

local REFERENCE_W, REFERENCE_H = 1920, 1080

local function getScale()
	return math.min(1, ScrW() / ScrH() * REFERENCE_H / REFERENCE_W)
end

function Escape.U(iSize)
	return RY(iSize) * getScale()
end

function Escape.X(iX)
	return ScrW() / 2 + Escape.U(iX - REFERENCE_W / 2)
end

function Escape.Y(iY)
	return ScrH() / 2 + Escape.U(iY - REFERENCE_H / 2)
end

function Escape.OrbitPoint(flDegrees, iSide)
	local flAngle = math.rad(flDegrees)
	local iX = DISC.x + iSide * math.cos(flAngle) * DISC.orbit

	return Escape.X(iX), Escape.Y(DISC.y + math.sin(flAngle) * DISC.orbit)
end

function Escape.Font(iSize, sWeight)
	return Aeris.ZA.UI.Font(math.Round(iSize * getScale()), sWeight)
end

function Escape.Text(sText, iSize, sWeight, iX, iY, cColor, iAlignX)
	draw.SimpleText(sText, Escape.Font(iSize, sWeight), iX, iY, cColor, iAlignX or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function Escape.PushAlpha(flAlpha)
	local flOld = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(flOld * flAlpha)

	return flOld
end

function Escape.Progress(flTime, flDelay, flDuration)
	return math.Clamp((flTime - flDelay) / flDuration, 0, 1)
end

