-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/client/dodge.lua
local CFG = Aeris.Fight.Config.Dodge
local TEXT = "Esquivé !"
local TEXT_TIME = 0.9
local TEXT_RISE = 40
local TEXT_FALLBACK_Y = 0.62
local PILL_W, PILL_H = 130, 40

local isDodgeRequested = false
local dodger
local dodgedAt = 0

Aeris.Bind:RegisterAction(CFG.BindID, function()
	if gui.IsGameUIVisible() or vgui.CursorVisible() then return end

	isDodgeRequested = true
end)

hook.Add("CreateMove", "aeris/fight/dodge", function(cmd)
	if not isDodgeRequested or cmd:CommandNumber() == 0 then return end

	isDodgeRequested = false
	cmd:AddKey(Aeris.Fight.DodgeButton)
end)

net.Receive("Aeris.Fight:PerfectDodge", function()
	dodger = net.ReadEntity()
	dodgedAt = RealTime()
end)

local function getTextPosition()
	if dodger == LocalPlayer() and not dodger:ShouldDrawLocalPlayer() then
		return ScrW() / 2, ScrH() * TEXT_FALLBACK_Y, true
	end

	local screen = (dodger:GetPos() + Vector(0, 0, dodger:OBBMaxs().z)):ToScreen()

	return screen.x, screen.y, screen.visible
end

hook.Add("HUDPaint", "aeris/fight/perfect-dodge", function()
	local progress = (RealTime() - dodgedAt) / TEXT_TIME
	local RNDX = Argon.RNDX
	if progress >= 1 or not RNDX or not IsValid(dodger) or not Aeris.HUD.ShouldDraw() then return end

	local x, y, isVisible = getTextPosition()
	if not isVisible then return end

	local colors = Aeris.HUD.Colors
	local w, h = RY(PILL_W), RY(PILL_H)
	y = y - RY(TEXT_RISE) * math.ease.OutCubic(progress)
	surface.SetAlphaMultiplier(math.min(1, (1 - progress) * 3))
	RNDX.DrawShadows(h / 2, x - w / 2, y - h / 2, w, h, colors.Shadow, RY(6), RY(14))
	RNDX.Draw(h / 2, x - w / 2, y - h / 2, w, h, colors.Brand)
	draw.SimpleText(TEXT, Aeris.HUD.Font(18, "Bold"), x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end)

