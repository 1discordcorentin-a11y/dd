-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/epreuve/client/cl_abandon_hint.lua
local COMMAND_TEXT = "!abandonner"
local LABEL_TEXT = "pour abandonner l'épreuve"
local TEXT_COLOR = Color(255, 255, 255)
local COMMAND_COLOR = Color(255, 200, 80)
local BACKGROUND_COLOR = Color(0, 0, 0, 160)
local OUTLINE_COLOR = Color(255, 255, 255, 40)

hook.Add("HUDPaint", "aeris/epreuve/abandon-hint", function()
	local pPlayer = LocalPlayer()
	if not Aeris.Epreuve.IsInTrial(pPlayer) or Aeris.PokemonCatch:IsPokemonInBall(pPlayer) then return end
	if Aeris.Bosses:IsDungeonZone(Aeris.Epreuve.GetZone(pPlayer)) then return end

	local sFont = Aeris:Font(18, "Medium")
	surface.SetFont(sFont)

	local nCommandW, nTextH = surface.GetTextSize(COMMAND_TEXT)
	local nSpace = surface.GetTextSize(" ")
	local nLabelW = surface.GetTextSize(LABEL_TEXT)

	local nPadX, nPadY = RY(16), RY(8)
	local nW = nCommandW + nSpace + nLabelW + nPadX * 2
	local nH = nTextH + nPadY * 2
	local nX = (ScrW() - nW) * 0.5
	local nY = ScrH() - nH - RY(40)

	local RNDX = Argon and Argon.RNDX
	if RNDX then
		RNDX.Draw(RY(8), nX, nY, nW, nH, BACKGROUND_COLOR, RNDX.BLUR)
		RNDX.DrawOutlined(RY(8), nX, nY, nW, nH, OUTLINE_COLOR, 1)
	end

	local nTextY = nY + nH * 0.5
	local nTextX = nX + nPadX
	draw.SimpleText(COMMAND_TEXT, sFont, nTextX, nTextY, COMMAND_COLOR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(LABEL_TEXT, sFont, nTextX + nCommandW + nSpace, nTextY, TEXT_COLOR, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
end)

