-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/key_hints.lua
local HINTS_BOTTOM = 40

function Aeris.HUD.DrawKeyHints(tHints)
	local RNDX = Argon.RNDX
	if not RNDX or not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local tColors = Aeris.HUD.Colors
	local sKeyFont, sTextFont = Aeris.HUD.Font(12, "Bold"), Aeris.HUD.Font(13, "Bold")
	local iPad, iGap, iSpace = RY(14), RY(10), RY(24)
	local iH, iKeyH = RY(52), RY(30)

	local iW = iPad * 2 + iSpace * (#tHints - 1)
	for _, tHint in ipairs(tHints) do
		tHint.keyW = math.max(iKeyH, Argon:GetTextWidth(tHint.key, sKeyFont) + RY(18))
		tHint.width = tHint.keyW + iGap + Argon:GetTextWidth(tHint.text, sTextFont)
		iW = iW + tHint.width
	end

	local iX, iY = (ScrW() - iW) / 2, ScrH() - iH - RY(HINTS_BOTTOM)
	local iCY = iY + iH / 2
	RNDX.DrawShadows(RY(18), iX, iY, iW, iH, tColors.Shadow, RY(8), RY(20))
	RNDX.Draw(RY(18), iX, iY, iW, iH, tColors.Panel)

	iX = iX + iPad
	for _, tHint in ipairs(tHints) do
		RNDX.Draw(RY(10), iX, iCY - iKeyH / 2, tHint.keyW, iKeyH, tColors.Brand)
		draw.SimpleText(tHint.key, sKeyFont, iX + tHint.keyW / 2, iCY, color_white, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		draw.SimpleText(tHint.text, sTextFont, iX + tHint.keyW + iGap, iCY, tColors.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		iX = iX + tHint.width + iSpace
	end
end

