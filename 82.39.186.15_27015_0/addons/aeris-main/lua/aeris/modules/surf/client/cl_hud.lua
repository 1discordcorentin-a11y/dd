-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/surf/client/cl_hud.lua
local Surf = Aeris.Surf
local CFG = Surf.Config

local UNITS_TO_KMH = 0.068
local LABEL_SPACING = 0.1
local FILL_SMOOTH = 10
local COLOR_SEPARATOR = Color(0, 0, 0, 255 * 0.1)
local COLOR_BAR = Color(11, 34, 82, 255 * 0.12)
local COLOR_WAVE = Color(242, 140, 30)
local KEYS = {
	{key = "ESPACE", label = "Sauter"},
	{key = "CTRL", label = "Ranger"},
}

local fill = 0

local function drawKey(RNDX, x, centerY, entry)
	local colors = Aeris.HUD.Colors
	local keyFont, labelFont = Aeris.HUD.Font(14, "Bold"), Aeris.HUD.Font(17, "Bold")
	local size = RY(32)
	local width = math.max(size, Argon:GetTextWidth(entry.key, keyFont) + RY(16))
	RNDX.Draw(RY(10), x, centerY - size / 2, width, size, colors.Surface)
	draw.SimpleText(entry.key, keyFont, x + width / 2, centerY, colors.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(entry.label, labelFont, x + width + RY(8), centerY, colors.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function getKeyWidth(entry)
	local keyWidth = math.max(RY(32), Argon:GetTextWidth(entry.key, Aeris.HUD.Font(14, "Bold")) + RY(16))

	return keyWidth + RY(8) + Argon:GetTextWidth(entry.label, Aeris.HUD.Font(17, "Bold"))
end

local function drawSpeed(RNDX, x, centerY, width, speed)
	local colors = Aeris.HUD.Colors
	local barHeight = RY(6)
	local text = tostring(math.floor(speed * UNITS_TO_KMH))
	draw.SimpleText(text, Aeris.HUD.Font(30, "Bold"), x, centerY - RY(8), colors.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local unitFont = Aeris.HUD.Font(13, "Bold")
	local unitWidth = Aeris.HUD.DrawSpacedText("KM/H", unitFont, 0, 0, nil, LABEL_SPACING)
	Aeris.HUD.DrawSpacedText("KM/H", unitFont, x + width - unitWidth, centerY - RY(12), colors.Muted, LABEL_SPACING)
	RNDX.Draw(barHeight / 2, x, centerY + RY(14), width, barHeight, COLOR_BAR)
	local color = speed > CFG.CruiseSpeed * 1.05 and COLOR_WAVE or colors.Brand
	RNDX.Draw(barHeight / 2, x, centerY + RY(14), math.max(width * fill, barHeight), barHeight, color)
end

function Surf.DrawHud()
	local RNDX = Argon and Argon.RNDX
	local ply = LocalPlayer()
	if not RNDX or not Surf:GetBoard(ply) or Aeris.HUD.ShouldDraw() == false then return end

	local speed = ply:GetVelocity():Length2D()
	fill = Lerp(FrameTime() * FILL_SMOOTH, fill, math.Clamp(speed / CFG.MaxSpeed, 0, 1))

	local pad, gap, speedWidth, height = RY(22), RY(18), RY(120), RY(72)
	local width = pad * 2 + speedWidth
	for _, entry in ipairs(KEYS) do width = width + gap + getKeyWidth(entry) end
	width = width + gap

	local x, y = (ScrW() - width) / 2, ScrH() - RY(40) - height
	local centerY = y + height / 2
	RNDX.DrawShadows(height / 2, x, y, width, height, Aeris.HUD.Colors.Shadow, RY(10), RY(24))
	RNDX.Draw(height / 2, x, y, width, height, Aeris.HUD.Colors.Panel)
	drawSpeed(RNDX, x + pad, centerY, speedWidth, speed)

	local keyX = x + pad + speedWidth + gap
	RNDX.Draw(0, keyX, centerY - RY(16), RY(2), RY(32), COLOR_SEPARATOR)
	keyX = keyX + gap
	for _, entry in ipairs(KEYS) do
		drawKey(RNDX, keyX, centerY, entry)
		keyX = keyX + getKeyWidth(entry) + gap
	end
end

