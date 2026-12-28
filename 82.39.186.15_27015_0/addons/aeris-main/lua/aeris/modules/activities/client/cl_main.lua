-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/activities/client/cl_main.lua
local Activities = Aeris.Activities
local CFG = Activities.Config
local XP_BITS = 24
local GAIN_TIME = 3
local LEVEL_UP_TIME = 5
local FADE_TIME = 0.2
local BAR_SPEED = 8
local CARD_W, CARD_H, CARD_BOTTOM = 380, 56, 40
local BADGE_SIZE = 40
local GAIN_RISE = 26
local LEVEL_UP_SOUND = "garrysmod/save_load4.wav"

local xps = {}
local idByWeapon = {}
local gain = {time = -math.huge}
local levelUpTime = -math.huge
local shown = 0
local shownBar = 0
local shownId

for _, id in ipairs(CFG.Order) do
	xps[id] = 0
	if CFG.List[id].weapon then idByWeapon[CFG.List[id].weapon] = id end
end

function Activities:GetXP(id)
	return xps[id]
end

local function registerGain(id, oldXP, newXP)
	gain = {id = id, amount = newXP - oldXP, time = RealTime()}
	if Activities:GetLevel(newXP) == Activities:GetLevel(oldXP) then return end

	levelUpTime = RealTime()
	shownBar = 0
	surface.PlaySound(LEVEL_UP_SOUND)
end

net.Receive("Aeris.Activities:Sync", function()
	local isGain = net.ReadBool()
	for _, id in ipairs(CFG.Order) do
		local xp = net.ReadUInt(XP_BITS)
		if isGain and xp > xps[id] then registerGain(id, xps[id], xp) end
		xps[id] = xp
	end
end)

function Activities:HasRecentGain()
	local showTime = levelUpTime >= gain.time and LEVEL_UP_TIME or GAIN_TIME

	return RealTime() - gain.time < showTime
end

local function getCurrentId()
	if not Aeris.HUD.ShouldDraw() or Aeris.Cooking:IsCooking() then return end
	if Activities:HasRecentGain() then return gain.id end
	if Aeris.Cooking:HasTarget() then return end

	local weapon = LocalPlayer():GetActiveWeapon()

	return IsValid(weapon) and idByWeapon[weapon:GetClass()] or nil
end

function Activities:DrawBar(x, y, width, height, fraction)
	Argon.RNDX.Draw(height / 2, x, y, width, height, Aeris.HUD.Colors.Surface)
	if fraction <= 0 then return end

	Argon.RNDX.Draw(height / 2, x, y, math.max(height, width * fraction), height, Aeris.HUD.Colors.Brand)
end

function Activities:DrawBadge(x, y, size, level)
	Argon.RNDX.DrawCircle(x + size / 2, y + size / 2, size, Aeris.HUD.Colors.Brand)
	draw.SimpleText(level, Aeris:Font(23, "Bold"), x + size / 2, y + size / 2, color_white, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)
end

local function drawGain(id, x, y)
	local progress = (RealTime() - gain.time) / GAIN_TIME
	if gain.id ~= id or progress >= 1 then return end

	local alpha = math.min(1, (1 - progress) * 2) * shown
	surface.SetAlphaMultiplier(alpha)
	draw.SimpleTextOutlined("+" .. gain.amount .. " XP", Aeris:Font(26, "Bold"), x, y - RY(GAIN_RISE) * progress,
		color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, 2, Aeris.HUD.Colors.Ink)
	surface.SetAlphaMultiplier(shown)
end

local function drawLevelUp(x, y, width, height)
	local progress = (RealTime() - levelUpTime) / LEVEL_UP_TIME
	if progress >= 1 then return end

	local pulse = math.abs(math.cos(progress * math.pi * LEVEL_UP_TIME)) * (1 - progress)
	surface.SetAlphaMultiplier(pulse * shown)
	Argon.RNDX.DrawOutlined(RY(18), x, y, width, height, Aeris.HUD.Colors.BrandLight, RY(4))
	surface.SetAlphaMultiplier(shown)
end

local function drawCard(id)
	local colors = Aeris.HUD.Colors
	local level, current, needed = Activities:GetLevel(xps[id])
	local width, height, pad, badge = RY(CARD_W), RY(CARD_H), RY(8), RY(BADGE_SIZE)
	local x, y = (ScrW() - width) / 2, ScrH() - height - RY(CARD_BOTTOM) + RY(10) * (1 - shown)
	local textX, right, textY = x + pad + badge + RY(12), x + width - RY(16), y + RY(20)

	shownBar = Lerp(math.min(FrameTime() * BAR_SPEED, 1), shownBar, current / needed)

	surface.SetAlphaMultiplier(shown)
	Argon.RNDX.DrawShadows(RY(18), x, y + RY(3), width, height, colors.Shadow, RY(10), RY(20))
	Argon.RNDX.Draw(RY(18), x, y, width, height, colors.Panel)
	Activities:DrawBadge(x + pad, y + pad, badge, level)
	draw.SimpleText(CFG.List[id].name, Aeris:Font(21, "Bold"), textX, textY, colors.Ink, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_CENTER)
	draw.SimpleText(Activities:FormatBonus(id, level), Aeris:Font(18, "SemiBold"), right, textY, colors.Muted,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	Activities:DrawBar(textX, y + height - RY(18), right - textX, RY(7), shownBar)
	drawLevelUp(x, y, width, height)
	drawGain(id, right, y - RY(4))
	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "aeris/activities/level-card", function()
	if not Argon or not Argon.RNDX then return end

	local id = getCurrentId()
	if id and id ~= shownId then
		shownId = id
		shownBar = 0
	end
	shown = math.Approach(shown, id and 1 or 0, FrameTime() / FADE_TIME)
	if shown > 0 then drawCard(shownId) end
end)

