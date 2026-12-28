-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/client/hint.lua
local CHECK_DELAY = 0.1
local FADE_TIME = 0.15
local FOLLOW_RATE = 14
local MARGIN_X = 0.25
local MARGIN_Y = 0.08
local HEAD_OFFSET = 24
local SMALL_NAME_OFFSET = 22
local FALLBACK_HEIGHT = 0.72
local LABEL = "Interagir"

local flNextCheck = 0
local flShown = 0
local flX, flY
local pTarget
local sKey, sName

local function findTarget()
	if not Aeris.HUD.ShouldDraw() or vgui.CursorVisible() or IsValid(Aeris.NPC.vDialog) then return end
	if IsValid(Aeris.Interaction.vFrame) or Aeris.Houses.Furniture.IsPlacing() then return end
	if Aeris.Interaction.IsBusy(LocalPlayer()) then return end

	return Aeris.Interaction.GetTargetPlayer()
end

local function updateTarget()
	if RealTime() < flNextCheck then return end

	flNextCheck = RealTime() + CHECK_DELAY
	sKey = input.LookupBinding("+menu_context")
	pTarget = sKey and findTarget()
	if not pTarget then return end

	sKey = sKey:upper()
	sName = pTarget:Nick()
end

local function getAnchor()
	local flTop = pTarget:OBBMaxs().z
	if Aeris.Fight.IsPokemonPlayer(pTarget) then
		local _, vModelMaxs = pTarget:GetModelBounds()
		flTop = math.min(flTop, vModelMaxs.z + SMALL_NAME_OFFSET)
	end

	return pTarget:GetPos() + Vector(0, 0, flTop + HEAD_OFFSET)
end

local function updatePosition(iW, iH)
	if IsValid(pTarget) then
		local tScreen = getAnchor():ToScreen()
		local flToX = tScreen.visible and tScreen.x or ScrW() / 2
		local flToY = tScreen.visible and tScreen.y or ScrH() * FALLBACK_HEIGHT
		local flStep = flX and math.min(FrameTime() * FOLLOW_RATE, 1) or 1
		flX, flY = Lerp(flStep, flX or 0, flToX), Lerp(flStep, flY or 0, flToY)
	end

	local iMarginX, iMarginY = ScrW() * MARGIN_X, ScrH() * MARGIN_Y

	return math.Clamp(flX - iW / 2, iMarginX, ScrW() - iMarginX - iW),
		math.Clamp(flY - iH / 2, iMarginY, ScrH() - iMarginY - iH)
end

local function drawHint()
	local tColors = Aeris.HUD.Colors
	local sKeyFont, sLabelFont, sNameFont = Aeris:Font(18, "Bold"), Aeris:Font(18, "SemiBold"), Aeris:Font(18, "Bold")
	local iPad, iGap, iH = RY(7), RY(10), RY(44)
	local iKeyH = iH - iPad * 2
	local iKeyW = math.max(iKeyH, Argon:GetTextWidth(sKey, sKeyFont) + RY(16))
	local iLabelW, iNameW = Argon:GetTextWidth(LABEL, sLabelFont), Argon:GetTextWidth(sName, sNameFont)
	local iW = iPad + iKeyW + iGap + iLabelW + RY(6) + iNameW + RY(16)
	local iX, iY = updatePosition(iW, iH)
	local iCenterY = iY + iH / 2

	surface.SetAlphaMultiplier(flShown)
	Argon.RNDX.DrawShadows(RY(14), iX, iY + RY(3), iW, iH, tColors.Shadow, RY(8), RY(16))
	Argon.RNDX.Draw(RY(14), iX, iY, iW, iH, tColors.Panel)
	Argon.RNDX.Draw(RY(9), iX + iPad, iY + iPad, iKeyW, iKeyH, tColors.Brand)
	draw.SimpleText(
		sKey, sKeyFont, iX + iPad + iKeyW / 2, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)

	iX = iX + iPad + iKeyW + iGap
	draw.SimpleText(LABEL, sLabelFont, iX, iCenterY, tColors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(
		sName, sNameFont, iX + iLabelW + RY(6), iCenterY, tColors.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "aeris/interaction/hint", function()
	if not Argon or not Argon.RNDX then return end

	updateTarget()
	flShown = math.Approach(flShown, IsValid(pTarget) and 1 or 0, FrameTime() / FADE_TIME)
	if flShown > 0 then
		drawHint()
	else
		flX, flY = nil, nil
	end
end)

