-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/seats/client/cl_main.lua
local CHECK_DELAY = 0.1
local FADE_TIME = 0.15
local SCREEN_HEIGHT = 0.72
local MOUSE_KEYS = {
	MOUSE1 = "Clic gauche",
	MOUSE2 = "Clic droit"
}
local SIT_HINTS = {
	{bind = "+use", text = "S'asseoir"}
}
local SEATED_HINTS = {
	{bind = "+attack2", text = "Changer de pose"},
	{bind = "+use", text = "Se lever"}
}

local nextCheck = 0
local shown = 0
local visibleHints
local hints

function Aeris.Seats.IsUsePress()
	local binding = input.LookupBinding("+use")
	if not binding or not input.IsButtonDown(input.GetKeyCode(binding)) then return false end

	local ply = LocalPlayer()

	return Aeris.Seats.IsSeated(ply) or Aeris.Seats.FindPlace(ply) ~= nil
end

local function getHints()
	local isHidden = not Aeris.HUD.ShouldDraw() or vgui.CursorVisible() or IsValid(Aeris.NPC.vDialog)
	if isHidden or Aeris.Houses.Furniture.IsPlacing() then return end

	local ply = LocalPlayer()
	local isSeated = Aeris.Seats.IsSeated(ply)
	local eatHint = isSeated and Aeris.Restaurant.GetEatHint(ply)
	if eatHint then return {{bind = "+attack", text = eatHint}, SEATED_HINTS[2]} end

	local seatedHints = isSeated and SEATED_HINTS or nil
	local otherHints = hook.Run("Aeris:Seats:Hints", ply, seatedHints)
	if otherHints or seatedHints then return otherHints or seatedHints end

	return Aeris.Seats.FindPlace(ply) and SIT_HINTS or nil
end

local function getKeyLabel(bind)
	local key = string.upper(input.LookupBinding(bind) or "?")

	return MOUSE_KEYS[key] or key
end

local function getKeyWidth(label, font)
	return math.max(RY(36), Argon:GetTextWidth(label, font) + RY(20))
end

local function drawHints(list, alpha)
	local colors = Aeris.HUD.Colors
	local keyFont, textFont = Aeris:Font(21, "Bold"), Aeris:Font(21, "SemiBold")
	local pad, gap, height = RY(8), RY(12), RY(52)

	local width = pad
	for _, hint in ipairs(list) do
		width = width + getKeyWidth(getKeyLabel(hint.bind), keyFont) + Argon:GetTextWidth(hint.text, textFont) + gap * 2
	end

	local x, y = (ScrW() - width) / 2, ScrH() * SCREEN_HEIGHT + RY(10) * (1 - alpha)
	local centerY = y + height / 2

	surface.SetAlphaMultiplier(alpha)
	Argon.RNDX.DrawShadows(RY(16), x, y + RY(3), width, height, colors.Shadow, RY(10), RY(20))
	Argon.RNDX.Draw(RY(16), x, y, width, height, colors.Panel)

	x = x + pad
	for _, hint in ipairs(list) do
		local label = getKeyLabel(hint.bind)
		local keyWidth = getKeyWidth(label, keyFont)
		Argon.RNDX.Draw(RY(10), x, y + pad, keyWidth, height - pad * 2, colors.Brand)
		draw.SimpleText(
			label, keyFont, x + keyWidth / 2, centerY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
		)
		x = x + keyWidth + gap
		draw.SimpleText(hint.text, textFont, x, centerY, colors.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + Argon:GetTextWidth(hint.text, textFont) + gap
	end
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "aeris/seats/hint", function()
	if not Argon or not Argon.RNDX then return end

	if RealTime() >= nextCheck then
		nextCheck = RealTime() + CHECK_DELAY
		hints = getHints()
	end

	shown = math.Approach(shown, hints and 1 or 0, FrameTime() / FADE_TIME)
	visibleHints = hints or visibleHints
	if shown > 0 then drawHints(visibleHints, shown) end
end)

hook.Add("PrePlayerDraw", "aeris/seats/face-seat", function(ply)
	local pose = Aeris.Seats.GetPose(ply)
	if not pose then return end

	ply:SetRenderAngles(Angle(pose.pitch or 0, ply:GetNWFloat(Aeris.Seats.NW_YAW), 0))
	ply:InvalidateBoneCache()
	ply:SetupBones()
end)

