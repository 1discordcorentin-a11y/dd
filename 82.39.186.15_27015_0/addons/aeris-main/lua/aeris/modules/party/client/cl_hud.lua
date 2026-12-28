-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/party/client/cl_hud.lua
local CARD_X, CARD_W = 40, 260
local TRAINER_Y, POKEMON_Y = 250, 196
local HEADER_H, ROW_H, PAD = 36, 44, 12
local ICON_SIZE, BADGE_SIZE = 34, 18
local BAR_H = 6
local HEALTH_RATE = 8
local TITLE = "GROUPE"
local TITLE_SPACING = 0.1
local MAT_TRAINER = "aeris/police/citizen.png"

local COLOR_LEADER = Color(236, 184, 68)
local COLOR_TRACK = Color(11, 34, 82, 255 * 0.12)

local STATES = Aeris.Party.STATES
local STATE_TEXTS = {
	[STATES.Fainted] = "K.O.",
	[STATES.InBall] = "Dans sa Ball",
}

local function drawIcon(RNDX, tMember, iX, iCY)
	local tColors = Aeris.HUD.Colors
	local iSize = RY(ICON_SIZE)
	local iCX, iPad = iX + iSize / 2, RY(5)

	RNDX.DrawCircle(iCX, iCY, iSize, tColors.Surface)
	if tMember.pokemon ~= "" then
		Aeris.PokemonIcon:Draw(RNDX, tMember.pokemon, iX + iPad, iCY - iSize / 2 + iPad, iSize - iPad * 2,
			iSize - iPad * 2)
	else
		RNDX.DrawMaterial(0, iX + iPad, iCY - iSize / 2 + iPad, iSize - iPad * 2, iSize - iPad * 2, tColors.Brand,
			Argon:Material(MAT_TRAINER))
	end
	if tMember.leader then RNDX.DrawCircleOutlined(iCX, iCY, iSize, COLOR_LEADER, RY(2.5)) end

	local sFont = Aeris.HUD.Font(7, "Bold")
	local iBadgeH = RY(BADGE_SIZE)
	local iBadgeW = math.max(iBadgeH, Argon:GetTextWidth(tMember.level, sFont) + RY(8))
	local iBadgeX, iBadgeCY = iX + iSize - iBadgeW + RY(5), iCY + iSize / 2 - RY(5)
	RNDX.Draw(iBadgeH / 2, iBadgeX, iBadgeCY - iBadgeH / 2, iBadgeW, iBadgeH, tColors.Brand)
	draw.SimpleText(tMember.level, sFont, iBadgeX + iBadgeW / 2, iBadgeCY, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

local function drawMember(RNDX, tMember, iX, iY, iW)
	local tColors = Aeris.HUD.Colors
	local iCY = iY + RY(ROW_H) / 2
	drawIcon(RNDX, tMember, iX, iCY)

	local bFainted = tMember.state == STATES.Fainted
	local flRatio = bFainted and 0 or math.Clamp(tMember.health / tMember.maxHealth, 0, 1)
	tMember.shown = Lerp(math.min(FrameTime() * HEALTH_RATE, 1), tMember.shown or flRatio, flRatio)

	local iColX = iX + RY(ICON_SIZE + 14)
	local iColW = iX + iW - iColX
	local sHealth = STATE_TEXTS[tMember.state] or tMember.health .. " / " .. tMember.maxHealth
	local sHealthFont, sNameFont = Aeris.HUD.Font(10, "Bold"), Aeris.HUD.Font(12, "Bold")
	local iNameW = iColW - Argon:GetTextWidth(sHealth, sHealthFont) - RY(8)
	local iTextY, iBarY, iBarH = iCY - RY(8), iCY + RY(6), RY(BAR_H)

	draw.SimpleText(Aeris.Police.UI.Fit(tMember.name, sNameFont, iNameW), sNameFont, iColX, iTextY, tColors.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(sHealth, sHealthFont, iColX + iColW, iTextY,
		bFainted and Aeris.HUD.GetHealthColor(0) or tColors.Muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	RNDX.Draw(iBarH / 2, iColX, iBarY, iColW, iBarH, COLOR_TRACK)
	RNDX.Draw(iBarH / 2, iColX, iBarY, iColW * tMember.shown, iBarH, Aeris.HUD.GetHealthColor(tMember.shown))
end

local function drawHeader(RNDX, iX, iY, iW)
	local tColors = Aeris.HUD.Colors
	local iCY = iY + RY(HEADER_H) / 2
	local sTitleFont, sKeyFont = Aeris.HUD.Font(10, "Bold"), Aeris.HUD.Font(9, "Bold")
	local sKey = Aeris.Bind:GetBindValue("aeris_party_menu_key", KEY_F6):upper()
	local iKeyH = RY(20)
	local iKeyW = math.max(iKeyH, Argon:GetTextWidth(sKey, sKeyFont) + RY(12))

	Aeris.HUD.DrawSpacedText(TITLE, sTitleFont, iX, iCY - draw.GetFontHeight(sTitleFont) / 2, tColors.Muted,
		TITLE_SPACING)
	RNDX.Draw(RY(6), iX + iW - iKeyW, iCY - iKeyH / 2, iKeyW, iKeyH, tColors.Surface)
	draw.SimpleText(sKey, sKeyFont, iX + iW - iKeyW / 2, iCY, tColors.Brand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "aeris/party/draw-members", function()
	local tMembers = Aeris.Party.Members
	if #tMembers == 0 or not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local pLocal = LocalPlayer()
	local tColors = Aeris.HUD.Colors
	local iX, iW = RY(CARD_X), RY(CARD_W)
	local iY = RY(pLocal:GetCharacterType() == "trainer" and TRAINER_Y or POKEMON_Y)
	local iH = RY(HEADER_H + ROW_H * (#tMembers - 1) + PAD / 2)
	Aeris.Party.iHudBottom = iY + iH
	RNDX.DrawShadows(RY(18), iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(18), iX, iY, iW, iH, tColors.Panel)

	iX, iW = iX + RY(PAD), iW - RY(PAD * 2)
	drawHeader(RNDX, iX, iY, iW)
	iY = iY + RY(HEADER_H)
	for _, tMember in ipairs(tMembers) do
		if tMember.index == pLocal:EntIndex() then continue end

		drawMember(RNDX, tMember, iX, iY, iW)
		iY = iY + RY(ROW_H)
	end
end)

