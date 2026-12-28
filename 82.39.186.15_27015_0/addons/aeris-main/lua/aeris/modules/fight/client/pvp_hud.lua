-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/pvp_hud.lua
local COMBAT_TIME = 30
local PILL_W, PILL_H = 250, 62
local PILL_Y = 24
local ICON_SIZE, ICON_IMAGE = 44, 22
local PAD = 9
local TEXT_X = PAD + ICON_SIZE + 12
local TEXT_RIGHT = 22
local BAR_H = 6
local SHOW_SPEED = 10
local HIDDEN_ALPHA = 0.01

local COLOR_COMBAT = Color(229, 72, 77)
local COLOR_TRACK = Color(229, 72, 77, 40)
local MAT_COMBAT = Material("aeris/weaponselector/fight.png", "noclamp smooth")

local flVisibility = 0

local function drawPill(RNDX, flLeft)
	local tColors = Aeris.HUD.Colors
	local iW, iH = RY(PILL_W), RY(PILL_H)
	local iX = ScrW() / 2 - iW / 2
	local iY = Lerp(flVisibility, -iH, RY(PILL_Y + (Aeris.HUD.iTopInset or 0)))
	local iIcon, iImage = RY(ICON_SIZE), RY(ICON_IMAGE)
	local iIconX, iCY = iX + RY(PAD) + iIcon / 2, iY + iH / 2
	local iTextX, iRight = iX + RY(TEXT_X), iX + iW - RY(TEXT_RIGHT)

	RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(8), RY(18))
	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)
	RNDX.DrawCircle(iIconX, iCY, iIcon, COLOR_COMBAT)
	RNDX.DrawMaterial(0, iIconX - iImage / 2, iCY - iImage / 2, iImage, iImage, color_white, MAT_COMBAT)

	local iTextY = iCY - RY(8)
	draw.SimpleText("En combat", Aeris.HUD.Font(15, "Bold"), iTextX, iTextY, tColors.Text, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	draw.SimpleText(math.ceil(flLeft) .. " s", Aeris.HUD.Font(15, "Bold"), iRight, iTextY, COLOR_COMBAT,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local iBarW, iBarH, iBarY = iRight - iTextX, RY(BAR_H), iCY + RY(10)
	local iFill = math.max(iBarH, iBarW * flLeft / COMBAT_TIME)
	RNDX.Draw(iBarH / 2, iTextX, iBarY, iBarW, iBarH, COLOR_TRACK)
	RNDX.Draw(iBarH / 2, iTextX, iBarY, iFill, iBarH, COLOR_COMBAT)
end

hook.Add("HUDPaint", "Aeris.Fight:PVPHUD", function()
	local RNDX = Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() then return end

	local ply = LocalPlayer()
	if Aeris.Duel:IsFighting(ply) then
		flVisibility = 0

		return
	end

	flVisibility = Lerp(math.min(1, FrameTime() * SHOW_SPEED), flVisibility, ply:InPVP() and 1 or 0)
	if flVisibility < HIDDEN_ALPHA then return end

	local flLeft = ply:GetNW2Float("Aeris:LastDamageTime", 0) + COMBAT_TIME - CurTime()
	surface.SetAlphaMultiplier(flVisibility)
	drawPill(RNDX, math.Clamp(flLeft, 0, COMBAT_TIME))
	surface.SetAlphaMultiplier(1)
end)

