-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/client/cl_hud.lua
local STATES = Aeris.Balloon.States

local CHECK_DELAY = 0.1
local FADE_TIME = 0.15
local SCREEN_HEIGHT = 0.72
local RIDE_HEIGHT = 0.86
local CURTAIN_TIME = 0.55
local CURTAIN_FULL = 0.25
local MIST = 70

local nextCheck, shown = 0, 0
local hint, visibleHint
local curtain

local function getKey(binding)
	return string.upper(input.LookupBinding(binding) or "?")
end

local function getRideHint(balloon)
	local goal = Aeris.Balloon.GetDock(balloon:GetLine(), 3 - balloon:GetDock()).label
	if balloon:GetState() == STATES.FLYING then
		local left = math.ceil(Aeris.Balloon.GetTimeLeft(balloon))

		return {height = RIDE_HEIGHT, {text = goal .. ", arrivée dans " .. left .. " s"}}
	end

	local left = math.max(math.ceil(balloon:GetStamp() - CurTime()), 0)

	return {
		height = RIDE_HEIGHT,
		{text = "Départ dans " .. left .. " s"},
		{key = getKey("+use"), text = "Partir maintenant"},
		{key = getKey("+jump"), text = "Descendre"}
	}
end

local function getDockHint(line, index)
	local balloon = Aeris.Balloon.GetBalloon(line)
	if not balloon then return end

	local isHere = balloon:GetDock() == index
	if balloon:GetState() ~= STATES.FLYING then
		local goal = Aeris.Balloon.GetDock(line, 3 - index).label
		local text = isHere and "Monter à bord, vers : " .. goal or "Appeler le taxi volant"

		return {height = SCREEN_HEIGHT, {key = getKey("+use"), text = text}}
	end

	local status, detail = Aeris.Balloon.GetStatus(line, index)
	local text = isHere and detail or "Le taxi volant arrive" .. status:sub(7)
	local parts = {height = SCREEN_HEIGHT, {text = text}}
	if isHere then parts[2] = {key = getKey("+use"), text = "Le rappeler"} end

	return parts
end

local function getHint()
	if not Aeris.HUD.ShouldDraw() or vgui.CursorVisible() then return end

	local ply = LocalPlayer()
	local ride = Aeris.Balloon.GetRide(ply)
	if ride then return getRideHint(ride) end
	if not ply:Alive() or ply:InVehicle() then return end

	local line, index = Aeris.Balloon.FindDock(ply)

	return line and getDockHint(line, index)
end

local function measure(parts, keyFont, textFont)
	local total = RY(8)
	for _, part in ipairs(parts) do
		part.keyWidth = part.key and math.max(RY(36), Argon:GetTextWidth(part.key, keyFont) + RY(20)) or 0
		part.textWidth = Argon:GetTextWidth(part.text, textFont)
		total = total + part.keyWidth + part.textWidth + RY(28)
	end

	return total
end

local function drawHint(parts, alpha)
	local colors, RNDX = Aeris.HUD.Colors, Argon.RNDX
	local keyFont, textFont = Aeris:Font(21, "Bold"), Aeris:Font(21, "SemiBold")
	local width, height, pad = measure(parts, keyFont, textFont), RY(52), RY(8)
	local x, y = (ScrW() - width) / 2, ScrH() * parts.height + RY(10) * (1 - alpha)
	local middle = y + height / 2

	surface.SetAlphaMultiplier(alpha)
	RNDX.DrawShadows(RY(16), x, y + RY(3), width, height, colors.Shadow, RY(10), RY(20))
	RNDX.Draw(RY(16), x, y, width, height, colors.Panel)
	x = x + pad
	for _, part in ipairs(parts) do
		if part.key then
			RNDX.Draw(RY(10), x, y + pad, part.keyWidth, height - pad * 2, colors.Brand)
			draw.SimpleText(
				part.key, keyFont, x + part.keyWidth / 2, middle, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)
		end
		x = x + part.keyWidth + RY(12)
		Aeris.Balloon.DrawText(part.text, textFont, x, middle, colors.Ink, TEXT_ALIGN_LEFT)
		x = x + part.textWidth + RY(16)
	end
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "aeris/balloon/hint", function()
	if not Aeris.Balloon.GetMap() or not Argon.RNDX then return end

	if RealTime() >= nextCheck then
		nextCheck = RealTime() + CHECK_DELAY
		hint = getHint()
	end

	shown = math.Approach(shown, hint and 1 or 0, FrameTime() / FADE_TIME)
	visibleHint = hint or visibleHint
	if shown > 0 then drawHint(visibleHint, shown) end
end)

hook.Add("HUDPaintBackground", "aeris/balloon/cloud-veil", function()
	local ride = Aeris.Balloon.GetRide(LocalPlayer())
	local amount = ride and Aeris.Balloon.GetCloud(ride) or 0
	if amount <= 0 then
		curtain = nil
		return
	end

	local w, h = ScrW(), ScrH()
	surface.SetDrawColor(235, 243, 252, amount * MIST)
	surface.DrawRect(0, 0, w, h)

	local _, _, gap = Aeris.Balloon.GetLeg(ride:GetLine(), ride:GetDock(), Aeris.Balloon.GetFlightTime(ride))
	local cover = math.Clamp((CURTAIN_TIME - gap) / (CURTAIN_TIME - CURTAIN_FULL), 0, 1)
	curtain = curtain or Aeris.Travel.Sky:Create(false)
	Aeris.Travel.Sky:DrawCurtain(curtain, cover, w, h)
end)

