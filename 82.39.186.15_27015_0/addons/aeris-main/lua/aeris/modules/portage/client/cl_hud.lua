-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/portage/client/cl_hud.lua
local PANEL_BOTTOM = 210
local PANEL_H = 62
local PAD, GAP = 12, 18
local KEY_H = 32
local BAR_W, BAR_H = 240, 8
local BAR_GAP = 12
local BAR_RATE = 16
local LABEL_SPACING = 0.1

local COLOR_TRACK = Color(11, 34, 82, 255 * 0.12)
local COLOR_STRUGGLE = Color(236, 132, 48)

local flShown = 0

local function getJumpKey()
	local sKey = input.LookupBinding("+jump") or ""

	return sKey == "SPACE" and "ESPACE" or string.upper(sKey)
end

local function getContent(ply)
	local pPokemon = Aeris.Portage:GetPokemon(ply)
	if pPokemon then
		local tKeys = {{key = "CLIC GAUCHE", text = "Lancer"}, {key = "CLIC DROIT", text = "Poser"}}

		return pPokemon, "VOUS PORTEZ", pPokemon:Nick(), tKeys
	end

	local pCarried = Aeris.Interaction.GetCarriedTrainer(ply)
	if pCarried then return pCarried, "VOUS PORTEZ", pCarried:Nick(), {{key = "CLIC DROIT", text = "Poser"}} end

	local pTrainer = Aeris.Portage:GetTrainer(ply)
	if pTrainer then return ply, "DANS LES BRAS DE", pTrainer:Nick(), {{key = getJumpKey(), text = "Se débattre"}} end
end

local function getKeysWidth(tKeys, sKeyFont, sTextFont)
	local iW = 0
	for _, tKey in ipairs(tKeys) do
		tKey.keyW = Argon:GetTextWidth(tKey.key, sKeyFont) + RY(18)
		tKey.w = tKey.keyW + RY(8) + Argon:GetTextWidth(tKey.text, sTextFont)
		iW = iW + RY(GAP) + tKey.w
	end

	return iW
end

local function drawKeys(RNDX, tKeys, iX, iCY, sKeyFont, sTextFont)
	local tColors = Aeris.HUD.Colors
	local iKeyH = RY(KEY_H)
	for _, tKey in ipairs(tKeys) do
		iX = iX + RY(GAP)
		RNDX.Draw(RY(10), iX, iCY - iKeyH / 2, tKey.keyW, iKeyH, tColors.Surface)
		draw.SimpleText(tKey.key, sKeyFont, iX + tKey.keyW / 2, iCY, tColors.Brand, TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		draw.SimpleText(tKey.text, sTextFont, iX + tKey.keyW + RY(8), iCY, tColors.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		iX = iX + tKey.w
	end
end

local function drawStruggle(RNDX, iY)
	local iW, iH = RY(BAR_W), RY(BAR_H)
	local iPad = RY(6)
	local iX = (ScrW() - iW) / 2
	RNDX.Draw(iH, iX - iPad, iY - iPad, iW + iPad * 2, iH + iPad * 2, Aeris.HUD.Colors.Panel)
	RNDX.Draw(iH / 2, iX, iY, iW, iH, COLOR_TRACK)
	if flShown > 0 then RNDX.Draw(iH / 2, iX, iY, math.max(iW * flShown, iH), iH, COLOR_STRUGGLE) end
end

hook.Add("HUDPaint", "aeris/portage/panel", function()
	local RNDX = Argon and Argon.RNDX
	if not RNDX or Aeris.HUD.ShouldDraw() == false then return end

	local pPokemon, sLabel, sName, tKeys = getContent(LocalPlayer())
	if not pPokemon then
		flShown = 0
		return
	end

	local tColors = Aeris.HUD.Colors
	local sLabelFont, sNameFont = Aeris.HUD.Font(10, "Bold"), Aeris.HUD.Font(16, "Bold")
	local sKeyFont, sTextFont = Aeris.HUD.Font(12, "Bold"), Aeris.HUD.Font(14, "SemiBold")
	local iLabelW = Aeris.HUD.DrawSpacedText(sLabel, sLabelFont, 0, 0, nil, LABEL_SPACING)
	local iNameW = math.max(Argon:GetTextWidth(sName, sNameFont), iLabelW)
	local iH, iPad = RY(PANEL_H), RY(PAD * 2)
	local iW = iPad * 2 + iNameW + getKeysWidth(tKeys, sKeyFont, sTextFont)
	local iX, iY = (ScrW() - iW) / 2, ScrH() - RY(PANEL_BOTTOM)
	local iCY = iY + iH / 2

	RNDX.DrawShadows(iH / 2, iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(iH / 2, iX, iY, iW, iH, tColors.Panel)
	Aeris.HUD.DrawSpacedText(sLabel, sLabelFont, iX + iPad, iCY - RY(20), tColors.Muted, LABEL_SPACING)
	draw.SimpleText(sName, sNameFont, iX + iPad, iCY + RY(8), tColors.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	drawKeys(RNDX, tKeys, iX + iPad + iNameW, iCY, sKeyFont, sTextFont)

	local flStruggle = math.min(Aeris.Portage:GetStruggle(pPokemon), 1)
	flShown = Lerp(math.min(FrameTime() * BAR_RATE, 1), flShown, flStruggle)
	if pPokemon == LocalPlayer() or flShown > 0.01 then drawStruggle(RNDX, iY - RY(BAR_GAP + BAR_H)) end
end)

