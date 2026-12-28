-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bushes/client/cl_main.lua
local INDEX_BITS = Aeris.Bushes.INDEX_BITS
local CHECK_DELAY = 0.1
local FADE_TIME = 0.15
local SCREEN_HEIGHT = 0.72
local SEARCH_HINT = {text = "Fouiller le buisson", hasKey = true}
local EMPTY_HINT = {text = "Buisson déjà fouillé"}
local PROGRESS_HINT = {text = "Fouille en cours…", hasProgress = true}

local emptyUntil = {}
local searchStart, searchEnd = 0, 0
local nextCheck = 0
local shown = 0
local hint
local visibleHint

net.Receive("Aeris.Bushes:Search", function()
	searchStart = CurTime()
	searchEnd = searchStart + net.ReadFloat()
	nextCheck = 0
end)

net.Receive("Aeris.Bushes:Empty", function()
	emptyUntil[net.ReadUInt(INDEX_BITS)] = net.ReadFloat()
	nextCheck = 0
end)

local function isSearching()
	return CurTime() < searchEnd
end

local function isEmpty(index)
	return (emptyUntil[index] or 0) > CurTime()
end

function Aeris.Bushes.IsUsePress()
	local binding = input.LookupBinding("+use")
	if not binding or not input.IsButtonDown(input.GetKeyCode(binding)) then return false end
	if isSearching() then return true end

	local index = Aeris.Bushes.Find(LocalPlayer())

	return index ~= nil and not isEmpty(index)
end

local function getHint()
	local isHidden = not Aeris.HUD.ShouldDraw() or vgui.CursorVisible() or IsValid(Aeris.NPC.vDialog)
	if isHidden or Aeris.Houses.Furniture.IsPlacing() then return end
	if isSearching() then return PROGRESS_HINT end

	local index = Aeris.Bushes.Find(LocalPlayer())
	if not index then return end

	return isEmpty(index) and EMPTY_HINT or SEARCH_HINT
end

local function drawKey(x, y, width, height, label, font)
	Argon.RNDX.Draw(RY(10), x, y, width, height, Aeris.HUD.Colors.Brand)
	draw.SimpleText(
		label, font, x + width / 2, y + height / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
end

local function drawProgress(x, y, width)
	local fraction = math.Clamp(math.TimeFraction(searchStart, searchEnd, CurTime()), 0, 1)
	local height = RY(6)
	Argon.RNDX.Draw(height / 2, x, y, width, height, Aeris.HUD.Colors.Surface)
	Argon.RNDX.Draw(height / 2, x, y, math.max(height, width * fraction), height, Aeris.HUD.Colors.Brand)
end

local function drawHint(current, alpha)
	local colors = Aeris.HUD.Colors
	local keyFont, textFont = Aeris:Font(21, "Bold"), Aeris:Font(21, "SemiBold")
	local pad, gap, height = RY(8), RY(16), RY(52)
	local label = string.upper(input.LookupBinding("+use") or "?")
	local keyWidth = current.hasKey and math.max(RY(36), Argon:GetTextWidth(label, keyFont) + RY(20)) or 0
	local textWidth = Argon:GetTextWidth(current.text, textFont)
	local textOffset = current.hasKey and pad + keyWidth + gap or gap
	local width = textOffset + textWidth + gap
	local x, y = (ScrW() - width) / 2, ScrH() * SCREEN_HEIGHT + RY(10) * (1 - alpha)
	local textY = y + height / 2 - (current.hasProgress and RY(6) or 0)

	surface.SetAlphaMultiplier(alpha)
	Argon.RNDX.DrawShadows(RY(16), x, y + RY(3), width, height, colors.Shadow, RY(10), RY(20))
	Argon.RNDX.Draw(RY(16), x, y, width, height, colors.Panel)
	if current.hasKey then drawKey(x + pad, y + pad, keyWidth, height - pad * 2, label, keyFont) end
	draw.SimpleText(
		current.text, textFont, x + textOffset, textY, colors.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)
	if current.hasProgress then drawProgress(x + gap, y + height - RY(14), textWidth) end
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "aeris/bushes/hint", function()
	if not Argon or not Argon.RNDX then return end

	if RealTime() >= nextCheck then
		nextCheck = RealTime() + CHECK_DELAY
		hint = getHint()
	end

	shown = math.Approach(shown, hint and 1 or 0, FrameTime() / FADE_TIME)
	visibleHint = hint or visibleHint
	if shown > 0 then drawHint(visibleHint, shown) end
end)

