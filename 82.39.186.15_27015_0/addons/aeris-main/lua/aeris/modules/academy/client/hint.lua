-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/academy/client/hint.lua
local Academy = Aeris.Academy
local UI = Academy.UI
local CFG = Academy.Config
local cColors = UI.Colors

local LOOK_MARGIN = 0.1
local USE_REACH = 80

local fShown = 0
local tHint

local function getHint(eBoard)
	local pPlayer = LocalPlayer()
	if Academy:CanWrite(pPlayer, eBoard) then return {icon = "craie", text = "Écrire au tableau"} end

	return {icon = "main", text = "Lever la main pour demander la craie"}
end

local function getLookedBoard()
	local pPlayer = LocalPlayer()
	if Academy.Pen:IsActive() or not pPlayer:Alive() or vgui.CursorVisible() then return end

	local tTrace = pPlayer:GetEyeTrace()
	if tTrace.StartPos:DistToSqr(tTrace.HitPos) > USE_REACH * USE_REACH then return end

	local eBoard = tTrace.Entity
	if Academy.Quizzes[eBoard] then return end
	if IsValid(eBoard) and eBoard:GetClass() == CFG.BoardClass and Academy:IsNearBoard(pPlayer, eBoard) then
		return eBoard
	end
end

hook.Add("HUDPaint", "aeris/academy/use-hint", function()
	local eBoard = getLookedBoard()
	fShown = math.Approach(fShown, eBoard and 1 or 0, FrameTime() / LOOK_MARGIN / 1.5)
	if eBoard then tHint = getHint(eBoard) end
	if fShown <= 0 or not tHint then return end

	surface.SetFont(Aeris:Font(21, "SemiBold"))
	local fText, fHeight = surface.GetTextSize(tHint.text), RY(52)
	local fWidth = fText + RY(118)
	local fX, fY = (ScrW() - fWidth) / 2, ScrH() * 0.72 + RY(10) * (1 - fShown)

	surface.SetAlphaMultiplier(fShown)
	Argon.RNDX.DrawShadows(RY(16), fX, fY + RY(3), fWidth, fHeight, cColors.shadow, RY(10), RY(20))
	Argon.RNDX.Draw(RY(16), fX, fY, fWidth, fHeight, cColors.bar)
	Argon.RNDX.Draw(RY(10), fX + RY(8), fY + RY(8), RY(36), RY(36), cColors.accent)
	UI.DrawText(
		string.upper(input.LookupBinding("+use") or "e"), 21, "Bold", fX + RY(26), fY + fHeight / 2, color_white,
		TEXT_ALIGN_CENTER
	)
	UI.DrawText(tHint.text, 21, "SemiBold", fX + RY(56), fY + fHeight / 2, cColors.navy)
	UI.DrawIcon(tHint.icon, fX + fWidth - RY(32), fY + fHeight / 2, RY(28), cColors.accent)
	surface.SetAlphaMultiplier(1)
end)

