-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/voicemode.lua
local COLOR_WHITE_KEY = Color(255, 255, 255, 255 * 0.22)
local BAR_HEIGHTS = {6, 12, 8}
local BAR_SPEED = 12
local BAR_MIN_RATIO = 0.4

local function DrawVoiceBars(RNDX, iX, iCY, cColor, bSpeaking)
	local iBarW, iGap = RY(3), RY(2)

	for i = 1, #BAR_HEIGHTS do
		local flRatio = 1
		if bSpeaking then
			flRatio = BAR_MIN_RATIO + math.abs(math.sin(CurTime() * BAR_SPEED + i))
		end

		local iBarH = RY(BAR_HEIGHTS[i]) * flRatio
		RNDX.Draw(iBarW / 2, iX + (i - 1) * (iBarW + iGap), iCY - iBarH / 2, iBarW, iBarH, cColor)
	end
end

hook.Add("HUDPaint", "Aeris.HUD.VoiceMode", function()
	if not Aeris.HUD.ShouldDraw() then return end
	if IsValid(Aeris.NPC.vDialog) then return end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or pLocal:GetCharacterType() ~= "pokemon" then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local tColors = Aeris.HUD.Colors
	local bPokemonOnly = pLocal:GetNWBool("bPokemonTalkMode", false)
	local sLabel = bPokemonOnly and "Pokémon seulement" or "Tout le monde"
	local sBind = Aeris.Bind:GetBindValue("aeris_pokemon_talkmode", KEY_P):upper()
	local sLabelFont, sKeyFont = Aeris.HUD.Font(10, "Bold"), Aeris.HUD.Font(9, "Bold")

	local iPad, iGap = RY(10), RY(8)
	local iBarsW, iKeyH = RY(13), RY(18)
	local iLabelW = Argon:GetTextWidth(sLabel, sLabelFont)
	local iKeyW = math.max(iKeyH, Argon:GetTextWidth(sBind, sKeyFont) + RY(8))

	local iX, iY, iH = RY(40), RY(154), RY(28)
	local iW = iPad + iBarsW + iGap + iLabelW + iGap + iKeyW + RY(5)
	local iCY = iY + iH / 2
	local cText = bPokemonOnly and color_white or tColors.Text

	RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(6), RY(14))
	RNDX.Draw(iH / 2, iX, iY, iW, iH, bPokemonOnly and tColors.Brand or tColors.Panel)

	DrawVoiceBars(RNDX, iX + iPad, iCY, bPokemonOnly and color_white or tColors.Brand,
		pLocal.DRPIsTalking or pLocal:IsSpeaking())

	local iLabelX = iX + iPad + iBarsW + iGap
	draw.SimpleText(sLabel, sLabelFont, iLabelX, iCY, cText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local iKeyX = iLabelX + iLabelW + iGap
	RNDX.Draw(RY(6), iKeyX, iCY - iKeyH / 2, iKeyW, iKeyH, bPokemonOnly and COLOR_WHITE_KEY or tColors.Surface)
	draw.SimpleText(sBind, sKeyFont, iKeyX + iKeyW / 2, iCY, bPokemonOnly and color_white or tColors.Brand,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

