-- oink.industries
-- lua source: addons/ld_armurerie/lua/ld_armurerie/client/cl_lockpick.lua
-- LockDown Armurerie - client lockpick minigame (circular skill-check)
if not CLIENT then return end

local NET = LDArmory.NET
local S = function(v) return (LDUI and LDUI.S and LDUI.S(v)) or math.floor(v * ScrH() / 1080) end

local C = {
	void = Color(8, 9, 12, 240),
	surface = Color(22, 24, 28, 245),
	card = Color(30, 32, 36, 255),
	border = Color(255, 255, 255, 18),
	text = Color(240, 242, 246, 255),
	muted = Color(168, 172, 182, 255),
	dim = Color(108, 112, 122, 255),
	ok = Color(120, 168, 110, 255),
	warn = Color(210, 170, 80, 255),
	err = Color(194, 59, 59, 255),
	accent = Color(194, 59, 59, 255),
	zone = Color(196, 168, 140, 220),
	needle = Color(240, 242, 246, 255),
}

local active -- {root, ent, seed, pins, pin, angle, speed, zoneStart, zoneSize, flashing}

--- Deterministic float in [0,1) from seed + salt.
--- @param seed number
--- @param salt number
--- @return number
local function rand01(seed, salt)
	local n = (seed * 1103515245 + salt * 12345) % 2147483647
	return (n % 10000) / 10000
end

--- Build pin parameters (zone arc + needle speed).
--- @param seed number
--- @param pin number 1-based
--- @param total number
--- @return number zoneStart deg, number zoneSize deg, number speed deg/s
local function pinParams(seed, pin, total)
	local zoneSize = math.Approach(48, 18, (pin - 1) * (30 / math.max(total - 1, 1)))
	local zoneStart = rand01(seed, pin * 17) * (360 - zoneSize)
	local speed = 140 + rand01(seed, pin * 31) * 100 + (pin - 1) * 18
	if rand01(seed, pin * 7) > 0.5 then speed = -speed end
	return zoneStart, zoneSize, speed
end

--- Angle in zone? (degrees, wrapped).
local function inZone(angle, zoneStart, zoneSize)
	angle = angle % 360
	local a0 = zoneStart % 360
	local a1 = (zoneStart + zoneSize) % 360
	if a0 <= a1 then return angle >= a0 and angle <= a1 end
	return angle >= a0 or angle <= a1
end

local function finish(success, failedAttempt)
	if not active then return end
	local root = active.root
	active = nil
	net.Start(NET.LOCKPICK_DONE)
	net.WriteBool(success == true)
	net.WriteBool(failedAttempt == true)
	net.SendToServer()
	if IsValid(root) then root:Remove() end
end

local function advancePin()
	if not active then return end
	active.pin = active.pin + 1
	if active.pin > active.pins then
		finish(true)
		return
	end
	local zs, zsize, spd = pinParams(active.seed, active.pin, active.pins)
	active.zoneStart, active.zoneSize, active.speed = zs, zsize, spd
	active.angle = rand01(active.seed, active.pin * 99) * 360
	active.flash = CurTime() + 0.2
end

--- Open the lockpick UI for a locker.
--- @param ent Entity
--- @param seed number
--- @param pins number
function LDArmory.OpenLockpick(ent, seed, pins)
	if IsValid(LDArmory._lockpick) then LDArmory._lockpick:Remove() end
	if IsValid(LDArmory._shop) then LDArmory._shop:Remove() end

	pins = math.Clamp(tonumber(pins) or LDArmory.LOCKPICK_PINS, 2, 6)
	seed = tonumber(seed) or 1

	local root = vgui.Create("EditablePanel")
	root:SetSize(ScrW(), ScrH())
	root:SetPos(0, 0)
	root:MakePopup()
	root:SetKeyboardInputEnabled(true)
	LDArmory._lockpick = root

	local zs, zsize, spd = pinParams(seed, 1, pins)
	active = {
		root = root,
		ent = ent,
		seed = seed,
		pins = pins,
		pin = 1,
		angle = rand01(seed, 3) * 360,
		speed = spd,
		zoneStart = zs,
		zoneSize = zsize,
		flash = 0,
		busy = false,
	}

	-- Blur 1x on root only (LDUI.PaintBlur expects a panel, not x/y/w/h).
	root.Paint = function(self, w, h)
		if LDUI and LDUI.PaintBlur then
			LDUI.PaintBlur(self, 1)
		else
			surface.SetDrawColor(0, 0, 0, 180)
			surface.DrawRect(0, 0, w, h)
		end
	end

	local panelW, panelH = S(420), S(480)
	local panel = vgui.Create("DPanel", root)
	panel:SetSize(panelW, panelH)
	panel:Center()
	panel.Paint = function(_, w, h)
		if LDUI and LDUI.PaintBevel then
			LDUI.PaintBevel(0, 0, w, h, S(14), C.surface, C.border)
		else
			surface.SetDrawColor(C.surface)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(C.border)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
		end
		surface.SetDrawColor(C.accent)
		surface.DrawRect(0, 0, S(3), h)

		draw.SimpleText("INTRUSION", "LD.Overline", S(24), S(18), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Crochetage", "LD.Display", S(24), S(36), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if not active then return end
		draw.SimpleText(string.format("Goujon %d / %d", active.pin, active.pins), "LD.Caption", w - S(24), S(22), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		draw.SimpleText("ESPACE ou CLIC  ·  zone claire", "LD.Caption", w * 0.5, h - S(28), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local dial = vgui.Create("DPanel", panel)
	dial:SetSize(S(280), S(280))
	dial:SetPos((panelW - S(280)) * 0.5, S(100))
	dial.Paint = function(_, w, h)
		if not active then return end
		local cx, cy = w * 0.5, h * 0.5
		local r = math.min(w, h) * 0.42
		local thick = S(14)

		-- Ring background
		surface.SetDrawColor(C.void)
		draw.NoTexture()
		local segs = 64
		for i = 0, segs - 1 do
			local a0 = math.rad(i / segs * 360 - 90)
			local a1 = math.rad((i + 1) / segs * 360 - 90)
			local inner = r - thick
			surface.DrawPoly({
				{x = cx + math.cos(a0) * inner, y = cy + math.sin(a0) * inner},
				{x = cx + math.cos(a0) * r, y = cy + math.sin(a0) * r},
				{x = cx + math.cos(a1) * r, y = cy + math.sin(a1) * r},
				{x = cx + math.cos(a1) * inner, y = cy + math.sin(a1) * inner},
			})
		end

		-- Sweet zone
		local zoneCol = (active.flash or 0) > CurTime() and C.ok or C.zone
		surface.SetDrawColor(zoneCol)
		local z0 = active.zoneStart
		local z1 = active.zoneStart + active.zoneSize
		local steps = math.max(8, math.floor(active.zoneSize / 4))
		for i = 0, steps - 1 do
			local t0 = z0 + (z1 - z0) * (i / steps)
			local t1 = z0 + (z1 - z0) * ((i + 1) / steps)
			local a0 = math.rad(t0 - 90)
			local a1 = math.rad(t1 - 90)
			local inner = r - thick
			surface.DrawPoly({
				{x = cx + math.cos(a0) * inner, y = cy + math.sin(a0) * inner},
				{x = cx + math.cos(a0) * r, y = cy + math.sin(a0) * r},
				{x = cx + math.cos(a1) * r, y = cy + math.sin(a1) * r},
				{x = cx + math.cos(a1) * inner, y = cy + math.sin(a1) * inner},
			})
		end

		-- Outer/inner outline
		local function ringOutline(radius, col)
			surface.SetDrawColor(col)
			for i = 0, segs - 1 do
				local a0 = math.rad(i / segs * 360 - 90)
				local a1 = math.rad((i + 1) / segs * 360 - 90)
				surface.DrawLine(
					cx + math.cos(a0) * radius, cy + math.sin(a0) * radius,
					cx + math.cos(a1) * radius, cy + math.sin(a1) * radius
				)
			end
		end
		ringOutline(r, C.border)
		ringOutline(r - thick, C.border)

		-- Needle
		local ang = math.rad(active.angle - 90)
		local nx = cx + math.cos(ang) * (r - thick * 0.15)
		local ny = cy + math.sin(ang) * (r - thick * 0.15)
		surface.SetDrawColor(C.needle)
		surface.DrawLine(cx, cy, nx, ny)
		local tip = S(5)
		surface.DrawRect(nx - tip * 0.5, ny - tip * 0.5, tip, tip)

		-- Center hub
		local hub = S(18)
		surface.SetDrawColor(C.card)
		surface.DrawRect(cx - hub * 0.5, cy - hub * 0.5, hub, hub)
		surface.SetDrawColor(C.accent)
		surface.DrawRect(cx - S(2), cy - hub * 0.5, S(3), hub)

		if inZone(active.angle, active.zoneStart, active.zoneSize) then
			draw.SimpleText("·", "LD.Caption", cx, cy, C.ok, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	dial.Think = function()
		if not active or active.busy then return end
		local dt = FrameTime()
		active.angle = (active.angle + active.speed * dt) % 360
		if IsValid(active.ent) and LocalPlayer():GetPos():DistToSqr(active.ent:GetPos()) > (200 * 200) then
			finish(false)
		end
	end

	local function attempt()
		if not active or active.busy then return end
		active.busy = true
		local hit = inZone(active.angle, active.zoneStart, active.zoneSize)
		if hit then
			surface.PlaySound("buttons/button14.wav")
			active.flash = CurTime() + 0.25
			timer.Simple(0.15, function()
				if not active then return end
				active.busy = false
				advancePin()
			end)
		else
			active.flash = CurTime() + 0.3
			timer.Simple(0.35, function()
				finish(false, true)
			end)
		end
	end

	root.OnKeyCodePressed = function(_, key)
		if key == KEY_ESCAPE then
			finish(false)
		elseif key == KEY_SPACE or key == KEY_E then
			attempt()
		end
	end

	local clicker = vgui.Create("DButton", dial)
	clicker:Dock(FILL)
	clicker:SetText("")
	clicker.Paint = function() end
	clicker.DoClick = attempt

	local cancel = vgui.Create("DButton", panel)
	cancel:SetText("")
	cancel:SetSize(S(36), S(36))
	cancel:SetPos(panelW - S(48), S(12))
	cancel.Paint = function(self, w, h)
		w = w or self:GetWide()
		h = h or self:GetTall()
		surface.SetDrawColor(self:IsHovered() and C.card or C.void)
		surface.DrawRect(0, 0, w, h)
		draw.SimpleText("x", "LD.Caption", w * 0.5, h * 0.45, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	cancel.DoClick = function() finish(false) end

	root.OnRemove = function()
		if active and active.root == root then active = nil end
		if LDArmory._lockpick == root then LDArmory._lockpick = nil end
	end
end

net.Receive(NET.LOCKPICK_START, function()
	local ent = net.ReadEntity()
	local seed = net.ReadUInt(16)
	local pins = net.ReadUInt(3)
	LDArmory.OpenLockpick(ent, seed, pins)
end)

net.Receive(NET.LOCKPICK_CANCEL, function()
	if active then
		local root = active.root
		active = nil
		if IsValid(root) then root:Remove() end
	elseif IsValid(LDArmory._lockpick) then
		LDArmory._lockpick:Remove()
	end
end)

