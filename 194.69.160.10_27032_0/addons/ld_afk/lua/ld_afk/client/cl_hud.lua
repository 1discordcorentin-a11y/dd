-- oink.industries
-- lua source: addons/ld_afk/lua/ld_afk/client/cl_hud.lua
-- LD AFK · danger HUD (vignette + bevel + radar ping + exit outro)
LD_AFK = LD_AFK or {}

local hudAlpha = 0
local overlayT = 0
local radarT = 0
local iconCol = Color(194, 59, 59, 255)
local fillCol = Color(26, 26, 26, 210)
local borderCol = Color(194, 59, 59, 180)
local radarCol = Color(194, 59, 59, 255)

hook.Add("HUDPaint", "LD.AFK.Hud", function()
	local me = LocalPlayer()
	local afk = IsValid(me) and LD_AFK.IsAFK(me)
	local menuOpen = gui.IsGameUIVisible()

	local exiting = LD_AFK._ClientExiting == true
	local exitEase = LD_AFK._ClientExitEase or 0

	local want = (afk or exiting) and not menuOpen

	local targetAlpha = 0
	if afk and not menuOpen then
		targetAlpha = 1
	elseif exiting and not menuOpen then
		targetAlpha = 1 - exitEase
	end
	hudAlpha = Lerp(FrameTime() * (exiting and 14 or 10), hudAlpha, targetAlpha)
	if hudAlpha < 0.01 and not exiting then return end
	if hudAlpha < 0.01 then return end

	local UI = _G.LDUI
	if not UI or not UI.C then return end

	overlayT = overlayT + FrameTime()
	local radarSpeed = exiting and 1.8 or 0.55
	radarT = (radarT + FrameTime() * radarSpeed) % 1

	local S, C, Mat = UI.S, UI.C, UI.Mat
	local sw, sh = ScrW(), ScrH()
	local dread = (LD_AFK.GetHorrorIntensity and LD_AFK.GetHorrorIntensity()) or 0
	local pulse = 0.5 + 0.5 * math.sin(overlayT * (2.4 + dread * 1.8))
	local flash = 0.5 + 0.5 * math.sin(overlayT * (5.2 + dread * 2.5))
	local slideX = exiting and math.floor(exitEase * S(110)) or 0

	local accent = C.red
	if exiting then
		accent = C.ok or C.red
	end

	surface.SetAlphaMultiplier(hudAlpha)

	-- Edge vignette (fades / shrinks on exit)
	if Mat and not exiting then
		local edge = S((LD_AFK.VignetteW or 220) * (1 + dread * 0.35))
		local va = math.floor(22 + pulse * 34 + dread * 28)
		local r, g, b = C.red.r, C.red.g, C.red.b

		if Mat.gradLeft then
			surface.SetMaterial(Mat.gradLeft)
			surface.SetDrawColor(r, g, b, va)
			surface.DrawTexturedRect(0, 0, edge, sh)
		end
		if Mat.gradRight then
			surface.SetMaterial(Mat.gradRight)
			surface.SetDrawColor(r, g, b, va)
			surface.DrawTexturedRect(sw - edge, 0, edge, sh)
		end
		if Mat.gradUp then
			surface.SetMaterial(Mat.gradUp)
			surface.SetDrawColor(r, g, b, math.floor(va * 0.7))
			surface.DrawTexturedRect(0, 0, sw, edge)
		end
		if Mat.gradDown then
			surface.SetMaterial(Mat.gradDown)
			surface.SetDrawColor(r, g, b, math.floor(va * 0.85))
			surface.DrawTexturedRect(0, sh - edge, sw, edge)
		end
	elseif Mat and exiting then
		local edge = S((LD_AFK.VignetteW or 220) * (1 - exitEase))
		local va = math.floor((22 + pulse * 34) * (1 - exitEase))
		if edge > 1 and va > 0 then
			local r, g, b = C.red.r, C.red.g, C.red.b
			if Mat.gradLeft then
				surface.SetMaterial(Mat.gradLeft)
				surface.SetDrawColor(r, g, b, va)
				surface.DrawTexturedRect(0, 0, edge, sh)
			end
			if Mat.gradRight then
				surface.SetMaterial(Mat.gradRight)
				surface.SetDrawColor(r, g, b, va)
				surface.DrawTexturedRect(sw - edge, 0, edge, sh)
			end
		end
	end

	local w, h = S(LD_AFK.HudW or 280), S(LD_AFK.HudH or 78)
	local x = sw - w - S(24) + slideX
	local y = sh - h - S(24)
	local overline = exiting and (LD_AFK.HudExitOverline or "FIN // AFK") or (LD_AFK.HudOverline or "ALERTE // AFK")
	local label = exiting and (LD_AFK.HudExitLabel or "STATUT RÉTABLI") or (LD_AFK.HudLabel or "STATUT DANGEREUX")
	local hint = exiting and (LD_AFK.HudExitHint or "Pénalité XP levée") or (LD_AFK.HudHint or "Pénalité XP active — bougez pour annuler")

	fillCol.r, fillCol.g, fillCol.b, fillCol.a = C.card.r, C.card.g, C.card.b, C.card.a
	borderCol.r, borderCol.g, borderCol.b = accent.r, accent.g, accent.b
	borderCol.a = math.floor(110 + pulse * 120)

	if UI.PaintBevel then
		UI.PaintBevel(x, y, w, h, S(8), fillCol, borderCol)
	else
		draw.RoundedBox(S(4), x, y, w, h, C.card)
		surface.SetDrawColor(borderCol.r, borderCol.g, borderCol.b, borderCol.a)
		surface.DrawOutlinedRect(x, y, w, h, 1)
	end

	surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(10 + pulse * 18))
	surface.DrawRect(x + 1, y + 1, w - 2, h - 2)

	surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(180 + flash * 75))
	surface.DrawRect(x, y + S(8), S(3), h - S(16))

	local iconX = x + S(28)
	local iconY = y + S(28)
	iconCol.r, iconCol.g, iconCol.b = accent.r, accent.g, accent.b
	iconCol.a = math.floor(150 + flash * 105)
	if UI.PaintMenuIcon then
		UI.PaintMenuIcon(exiting and "shield" or "warn", iconX, iconY, iconCol)
	end

	local textX = x + S(48)
	draw.SimpleText(overline, "LD.Overline", textX, y + S(16), accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(label, "LD.Body", textX, y + S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(hint, "LD.Caption", textX, y + h - S(16), C.muted or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	radarCol.r, radarCol.g, radarCol.b = accent.r, accent.g, accent.b
	radarCol.a = 255
	local pingRad = S(exiting and (28 + exitEase * 36) or 28)
	if UI.PaintRadarPing then
		UI.PaintRadarPing(x + w - S(36), y + h * 0.5, radarT, pingRad, radarCol)
	end

	surface.SetAlphaMultiplier(1)
end)

