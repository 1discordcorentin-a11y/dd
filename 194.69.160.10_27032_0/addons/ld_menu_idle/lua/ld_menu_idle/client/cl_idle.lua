-- oink.industries
-- lua source: addons/ld_menu_idle/lua/ld_menu_idle/client/cl_idle.lua
-- LD Menu Idle · local HUD AFK + world dots above heads for nearby players
LD_MenuIdle = LD_MenuIdle or {}

-- Clear residual bone manip / gestures from removed anim feature
do
	local zero = Angle(0, 0, 0)
	local boneNames = {
		"ValveBiped.Bip01_L_UpperArm",
		"ValveBiped.Bip01_L_Forearm",
		"ValveBiped.Bip01_L_Hand",
		"ValveBiped.Bip01_R_UpperArm",
		"ValveBiped.Bip01_Head1",
		"ValveBiped.Bip01_Spine2",
	}
	for _, ply in ipairs(player.GetAll()) do
		if not IsValid(ply) then continue end
		ply._ldAfkBlend = nil
		ply._ldAfkPosing = nil
		ply._ldAfkBoneCache = nil
		ply._ldMenuIdlePlayed = nil
		for i = 1, #boneNames do
			local id = ply:LookupBone(boneNames[i])
			if id then ply:ManipulateBoneAngles(id, zero) end
		end
		ply:AnimResetGestureSlot(GESTURE_SLOT_GRENADE)
		ply:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
	end
end

local localActive = false
local hudAlpha = 0
local nextRefresh = 0
local nextSend = 0
local nextRetry = 0
local sentActive = false
local forcePending = false

--- Coalesce transitions and renew an open menu, at most twice per second (boolean, boolean? -> nil).
local function setActive(want, force)
	want = not not want
	localActive = want
	forcePending = forcePending or force == true
	local now = RealTime()
	if now < nextSend then return end
	local me = LocalPlayer()
	if not IsValid(me) then return end
	if not forcePending and sentActive == want and (not want or now < nextRefresh) then
		-- Resync promptly if the server cleared the state (e.g. on spawn).
		if now < nextRetry or LD_MenuIdle.IsActive(me) == want then return end
	end
	sentActive = want
	forcePending = false
	nextSend = now + 0.5
	nextRetry = now + 5
	nextRefresh = now + LD_MenuIdle.RefreshInterval

	net.Start("LD.MenuIdle")
		net.WriteBool(want)
	net.SendToServer()
end

local function isEscapeMenuOpen()
	if gui.IsGameUIVisible() then
		return true
	end

	local escape = _G.LD_3DEscape
	local esc = escape and escape.Menu
	if esc and esc.IsOpen and esc:IsOpen() then
		return true
	end

	return false
end

local function detectMenu()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return false end
	if isEscapeMenuOpen() then
		return true
	end

	local UI = _G.LDUI
	if UI and UI.HasMenuIdleOpen and UI.HasMenuIdleOpen() then
		return true
	end

	return false
end

hook.Add("LDUI.FrameCreated", "LD.MenuIdle", function(fr)
	if IsValid(fr) and fr._lduiMenuIdle ~= false then
		setActive(detectMenu())
	end
end)

hook.Add("LDUI.FrameRemoved", "LD.MenuIdle", function()
	timer.Simple(0, function()
		setActive(detectMenu())
	end)
end)

timer.Create("LD.MenuIdle.Poll", LD_MenuIdle.PollInterval or 0.08, 0, function()
	setActive(detectMenu())
end)

--------------------------------------------------------------------
-- World: rectangular glass + biseaux + sync dots
--------------------------------------------------------------------
local bevelPoly = {
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
}

local function paintBevelRect(x, y, w, h, bevel, fill, border)
	local b = math.min(bevel or 6, math.floor(math.min(w, h) * 0.45))
	bevelPoly[1].x, bevelPoly[1].y = x + b, y
	bevelPoly[2].x, bevelPoly[2].y = x + w - b, y
	bevelPoly[3].x, bevelPoly[3].y = x + w, y + b
	bevelPoly[4].x, bevelPoly[4].y = x + w, y + h - b
	bevelPoly[5].x, bevelPoly[5].y = x + w - b, y + h
	bevelPoly[6].x, bevelPoly[6].y = x + b, y + h
	bevelPoly[7].x, bevelPoly[7].y = x, y + h - b
	bevelPoly[8].x, bevelPoly[8].y = x, y + b

	draw.NoTexture()
	surface.SetDrawColor(fill)
	surface.DrawPoly(bevelPoly)

	if border then
		surface.SetDrawColor(border)
		for i = 1, 8 do
			local a = bevelPoly[i]
			local n = bevelPoly[i % 8 + 1]
			surface.DrawLine(a.x, a.y, n.x, n.y)
		end
	end
end

local function paintWorldDots(t)
	local UI = _G.LDUI
	local C = UI and UI.C
	local w = LD_MenuIdle.OverlayW or 96
	local h = LD_MenuIdle.OverlayH or 36
	local bevel = LD_MenuIdle.OverlayBevel or 6
	local x, y = -w * 0.5, -h

	local fill = C and C.card or Color(26, 26, 26, 210)
	local border = C and C.border or Color(255, 248, 240, 14)
	paintBevelRect(x, y, w, h, bevel, fill, border)

	local dot = LD_MenuIdle.WorldDotSize or 9
	local gap = LD_MenuIdle.WorldDotGap or 10
	local totalW = dot * 3 + gap * 2
	local baseX = -totalW * 0.5
	local baseY = y + h * 0.5 - dot * 0.5
	local r, g, b = 194, 59, 59
	if C then r, g, b = C.red.r, C.red.g, C.red.b end

	for i = 0, 2 do
		local wave = math.sin((t or 0) * 4 + i * 0.7)
		local a = 80 + math.floor((wave * 0.5 + 0.5) * 160)
		surface.SetDrawColor(r, g, b, a)
		surface.DrawRect(baseX + i * (dot + gap), baseY + wave * 2.5, dot, dot)
	end
end

--- Resolve the rendered head; reject stale bone positions outside the model (Player -> Vector).
local function headPos(ply)
	local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
	local bone = ply:LookupBone("ValveBiped.Bip01_Head1")
	if bone then
		local m = ply:GetBoneMatrix(bone)
		if m then
			local pos = m:GetTranslation()
			local offset = ply:WorldToLocal(pos)
			if offset.x >= mins.x - 16 and offset.x <= maxs.x + 16
				and offset.y >= mins.y - 16 and offset.y <= maxs.y + 16
				and offset.z >= mins.z and offset.z <= maxs.z + 16 then
				return pos + Vector(0, 0, LD_MenuIdle.OverlayZ or 14)
			end
		end
	end
	return ply:LocalToWorld(Vector((mins.x + maxs.x) * 0.5, (mins.y + maxs.y) * 0.5, maxs.z))
		+ Vector(0, 0, LD_MenuIdle.OverlayZ or 14)
end

-- Render only after this player's model and bones have actually been drawn.
hook.Remove("PostDrawTranslucentRenderables", "LD.MenuIdle.Overlay")
hook.Add("PostPlayerDraw", "LD.MenuIdle.Overlay", function(ply)
	local me = LocalPlayer()
	if not IsValid(me) then return end
	if not IsValid(ply) or ply:IsDormant() or ply:GetNoDraw() or not ply:Alive() then return end
	if not LD_MenuIdle.IsActive(ply) then return end
	if ply == me and GetViewEntity() == me and not ply:ShouldDrawLocalPlayer() then return end

	local maxDist = LD_MenuIdle.OverlayDist or 600
	local maxDistSqr = maxDist * maxDist
	local scale = LD_MenuIdle.OverlayScale or 0.07
	local eye = EyePos()

	local pos = headPos(ply)
	if eye:DistToSqr(pos) > maxDistSqr then return end

	local ang = (pos - eye):Angle()
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	cam.Start3D2D(pos, ang, scale)
		paintWorldDots(RealTime())
	cam.End3D2D()
end)

--------------------------------------------------------------------
-- Local player: AFK badge bottom-right
--------------------------------------------------------------------
hook.Add("HUDPaint", "LD.MenuIdle.Hud", function()
	-- LD_AFK owns the corner badge when the player is truly AFK (XP warning)
	if LD_AFK and LD_AFK.IsAFK and LD_AFK.IsAFK(LocalPlayer()) then
		hudAlpha = Lerp(FrameTime() * 10, hudAlpha, 0)
		return
	end

	local want = localActive and not gui.IsGameUIVisible()
	hudAlpha = Lerp(FrameTime() * 10, hudAlpha, want and 1 or 0)
	if hudAlpha < 0.01 then return end

	local UI = _G.LDUI
	if not UI or not UI.C then return end

	local S, C = UI.S, UI.C
	local w, h = S(LD_MenuIdle.HudW or 120), S(LD_MenuIdle.HudH or 36)
	local x = ScrW() - w - S(24)
	local y = ScrH() - h - S(24)
	local label = LD_MenuIdle.OverlayLabel or "AFK"

	surface.SetAlphaMultiplier(hudAlpha)
	draw.RoundedBox(S(4), x, y, w, h, C.card)
	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(x, y, w, h, 1)
	surface.SetDrawColor(C.red)
	surface.DrawRect(x, y + S(6), S(2), h - S(12))
	draw.SimpleText(label, "LD.Body", x + S(10), y + h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	-- Sync dots: sit just after the label (more left than default right-edge)
	local dotsX = x + S(LD_MenuIdle.HudDotsX or 52)
	if UI.PaintSyncDots then
		UI.PaintSyncDots(dotsX, y + h * 0.5 - S(3), RealTime(), S(5))
	end
	surface.SetAlphaMultiplier(1)
end)

hook.Add("InitPostEntity", "LD.MenuIdle", function()
	setActive(detectMenu(), true)
end)

hook.Add("OnReloaded", "LD.MenuIdle", function()
	setActive(detectMenu(), true)
end)

