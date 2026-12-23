-- oink.industries
-- lua source: addons/ld_ui/lua/ld_ui/client/cl_components.lua
﻿-- LDUI kit · components · .cursor/DESIGN.md
LDUI = LDUI or {}

local S = function(v) return LDUI.S(v) end
local C = LDUI.C
local FrameTime = FrameTime
local Lerp = Lerp
local abs = math.abs

-- Hover Lerp with early-out (skip when settled)
local function hoverStep(self, rate, goal)
	local hv = self._hover
	if abs(hv - goal) < 0.001 then
		if hv ~= goal then self._hover = goal end
		return goal
	end
	hv = Lerp(FrameTime() * rate, hv, goal)
	self._hover = hv
	return hv
end

LDUI.HoverStep = hoverStep

local PC = { -- paint cache, no Color() in Paint
	primaryIdle   = Color(194, 59, 59, 215),
	primaryDis    = Color(194, 59, 59, 90),
	goldIdle      = Color(196, 168, 140, 200),
	goldHover     = Color(214, 188, 162, 235),
	goldDis       = Color(196, 168, 140, 70),
	goldBorder    = Color(196, 168, 140, 180),
	goldFg        = Color(18, 14, 12),
	secIdle       = Color(255, 248, 240, 10),
	secHover      = Color(194, 59, 59, 28),
	secDis        = Color(255, 248, 240, 4),
	secBorder     = Color(255, 248, 240, 55),
	secBorderHov  = Color(194, 59, 59, 160),
	secBorderDis  = Color(255, 248, 240, 22),
	ghostIdle     = Color(255, 245, 235, 0),
	ghostHover    = Color(255, 245, 235, 8),
	borderIdle    = Color(255, 248, 240, 12),
	borderHover   = Color(255, 248, 240, 24),
	staffIdle     = Color(200, 200, 200, 28),
	staffHover    = Color(200, 200, 200, 55),
	staffBorder   = Color(200, 200, 200, 120),
	okIdle        = Color(63, 158, 110, 200),
	okHover       = Color(63, 158, 110, 235),
	chipAdminBg   = Color(194, 59, 59, 40),
	chipOkBg      = Color(63, 158, 110, 40),
	chipWarnBg    = Color(212, 160, 23, 40),
	chipInfoBg    = Color(59, 111, 160, 40),
	chipRecherche = Color(63, 168, 160, 40),
	chipGoldBg    = Color(196, 168, 140, 40),
	chipStaffBg   = Color(200, 200, 200, 28),
	chipScpBg     = Color(160, 36, 42, 40),
	chipClassDBg  = Color(210, 110, 36, 40),
	chipFimBg     = Color(176, 176, 184, 32),
	chipO5Bg      = Color(160, 160, 160, 28),
	toggleOff     = Color(255, 248, 240, 18),
	toggleOn      = Color(194, 59, 59, 220),
	knob          = Color(236, 234, 230),
	track         = Color(8, 7, 6, 200),
	fillOk        = Color(63, 158, 110, 220),
	fillWarn      = Color(212, 160, 23, 220),
	fillRed       = Color(194, 59, 59, 220),
	segIdle       = Color(255, 248, 240, 6),
	segActive     = Color(194, 59, 59, 40),
}

local CHIP_BG = {
	red = PC.chipAdminBg,
	ok = PC.chipOkBg,
	warn = PC.chipWarnBg,
	info = PC.chipInfoBg,
	gold = PC.chipGoldBg,
	recherche = PC.chipRecherche,
	staff = PC.chipStaffBg,
	scp = PC.chipScpBg,
	classd = PC.chipClassDBg,
	fim = PC.chipFimBg,
	o5 = PC.chipO5Bg,
}

-- Mutable scratch colors (never allocate inside Paint)
local SCRATCH = Color(0, 0, 0, 255)
local SCRATCH2 = Color(0, 0, 0, 255)

-- Diagonal hatch overlay for disabled controls (\\ direction, dark)
local function paintHatch(w, h)
	local step = S(7)
	local thick = math.max(2, S(2))
	local span = w + h
	surface.SetDrawColor(8, 7, 6, 120)
	for x = -h, span, step do
		for t = 0, thick - 1 do
			surface.DrawLine(x + h + t, 0, x + t, h)
		end
	end
end

--------------------------------------------------------------------
-- Button: primary | secondary | ghost | gold | staff | ok
--------------------------------------------------------------------
function LDUI.Button(parent, label, variant, onClick)
	variant = variant or "secondary"
	local btn = vgui.Create("DButton", parent)
	btn:SetText("")
	btn:SetCursor("hand")
	btn._label = label or "BUTTON"
	btn._variant = variant
	btn._hover = 0

	btn.Think = function(self)
		local enabled = self:IsEnabled()
		local cur = enabled and "hand" or "arrow"
		if self._cursor ~= cur then
			self._cursor = cur
			self:SetCursor(cur)
		end
		hoverStep(self, 16, (enabled and self:IsHovered()) and 1 or 0)
	end

	btn.Paint = function(self, w, h)
		local hv = self._hover
		local disabled = not self:IsEnabled()
		local r = S(6)
		local bg, border, fg
		local outline = 1
		local font = self._font or "LD.Subhead"

		if self._variant == "primary" then
			if disabled then
				bg = PC.primaryDis
				border = C.redFocus
				fg = C.disabled
			else
				draw.RoundedBox(r, 0, 0, w, h, PC.primaryIdle)
				surface.SetDrawColor(255, 248, 240, math.floor(18 + hv * 50))
				surface.DrawOutlinedRect(0, 0, w, h, 1)
				if hv > 0.02 then
					surface.SetDrawColor(255, 248, 240, math.floor(hv * 200))
					surface.DrawRect(S(8), h - S(3), w - S(16), S(2))
				end
				draw.SimpleText(self._label, font, w * 0.5, h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				return true
			end
		elseif self._variant == "gold" then
			bg = disabled and PC.goldDis or (hv > 0.5 and PC.goldHover or PC.goldIdle)
			border = PC.goldBorder
			fg = disabled and C.disabled or PC.goldFg
		elseif self._variant == "ok" then
			bg = hv > 0.5 and PC.okHover or PC.okIdle
			border = C.ok
			fg = C.text
		elseif self._variant == "staff" then
			bg = hv > 0.5 and PC.staffHover or PC.staffIdle
			border = PC.staffBorder
			fg = disabled and C.disabled or C.staffAccent
		elseif self._variant == "ghost" then
			bg = hv > 0.5 and PC.ghostHover or PC.ghostIdle
			border = hv > 0.5 and PC.borderHover or PC.borderIdle
			fg = disabled and C.disabled or C.text
		else
			bg = disabled and PC.secDis or (hv > 0.5 and PC.secHover or PC.secIdle)
			border = disabled and PC.secBorderDis or (hv > 0.5 and PC.secBorderHov or PC.secBorder)
			fg = disabled and C.disabled or C.text
			outline = 2
		end

		draw.RoundedBox(r, 0, 0, w, h, bg)
		if disabled then
			paintHatch(w, h)
		end
		surface.SetDrawColor(border)
		surface.DrawOutlinedRect(0, 0, w, h, outline)
		draw.SimpleText(self._label, font, w * 0.5, h * 0.5, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end

	btn.DoClick = function(self)
		if not self:IsEnabled() then return end
		surface.PlaySound("ui/buttonclick.wav")
		if onClick then onClick(self) end
	end

	return btn
end

--------------------------------------------------------------------
-- Compact ghost header button (Caption)
--------------------------------------------------------------------
function LDUI.GhostButton(parent, label, onClick)
	local btn = LDUI.Button(parent, label, "ghost", onClick)
	btn._font = "LD.Caption"
	return btn
end

--------------------------------------------------------------------
-- Drag handle — biseau rouge hors fenêtre (haut-gauche, grip évident)
--------------------------------------------------------------------
function LDUI.DragHandle(frame, _)
	local gw = S(11)
	local gh = S(64)
	local oy = S(36)
	local bevel = S(6)
	local poly = {
		{x = 0, y = bevel},
		{x = bevel, y = 0},
		{x = 0, y = 0},
		{x = 0, y = 0},
		{x = bevel, y = 0},
		{x = 0, y = 0},
	}

	local grip = vgui.Create("DButton", vgui.GetWorldPanel())
	grip:SetText("")
	grip:SetSize(gw, gh)
	grip:SetCursor("sizeall")
	grip:SetTooltip("Glisser pour déplacer")
	grip:SetMouseInputEnabled(true)
	grip:SetKeyboardInputEnabled(false)
	grip:SetPaintBackground(false)
	grip:SetZPos(32767)
	grip._hover = 0
	grip._dragging = false
	grip._lastFX, grip._lastFY = -1, -1
	frame._ldDragGrip = grip

	local function syncPos(force)
		if not IsValid(frame) or not IsValid(grip) then return end
		local fx, fy = frame:GetPos()
		if not force and fx == grip._lastFX and fy == grip._lastFY then return end
		grip._lastFX, grip._lastFY = fx, fy
		grip:SetPos(fx - gw, fy + oy)
	end
	syncPos(true)

	grip.Think = function(self)
		if not IsValid(frame) then
			self:Remove()
			return
		end
		local vis = frame:IsVisible()
		if self:IsVisible() ~= vis then self:SetVisible(vis) end
		if not vis then return end

		hoverStep(self, 12, (self:IsHovered() or self._dragging) and 1 or 0)

		if self._dragging then
			local mx, my = gui.MousePos()
			frame:SetPos(
				math.Clamp(mx - self._dx, -frame:GetWide() + S(80), ScrW() - S(40)),
				math.Clamp(my - self._dy, 0, ScrH() - S(40))
			)
			syncPos(true)
		else
			syncPos(false)
		end
	end

	grip.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end
		self._dragging = true
		local mx, my = gui.MousePos()
		local fx, fy = frame:GetPos()
		self._dx = mx - fx
		self._dy = my - fy
		self:MouseCapture(true)
		frame:MoveToFront()
	end

	grip.OnMouseReleased = function(self, code)
		if code ~= MOUSE_LEFT then return end
		self._dragging = false
		self:MouseCapture(false)
	end

	grip.Paint = function(self, w, h)
		poly[1].x, poly[1].y = 0, bevel
		poly[2].x, poly[2].y = bevel, 0
		poly[3].x, poly[3].y = w, 0
		poly[4].x, poly[4].y = w, h
		poly[5].x, poly[5].y = bevel, h
		poly[6].x, poly[6].y = 0, h - bevel
		surface.SetDrawColor(194, 59, 59, 255)
		draw.NoTexture()
		surface.DrawPoly(poly)

		local lw = math.max(1, S(2))
		local pad = S(10)
		surface.SetDrawColor(255, 248, 240, math.floor(Lerp(self._hover, 170, 230)))
		surface.DrawRect(math.floor((w - lw) * 0.5), pad, lw, h - pad * 2)
		return true
	end

	grip.DoClick = function() end

	return grip
end

--------------------------------------------------------------------
-- Close button — cadre filaire blanc (coins épais) + croix
--------------------------------------------------------------------
local function paintCornerFrame(w, h, a, corner)
	-- Thin full outline
	surface.SetDrawColor(255, 248, 240, a)
	surface.DrawOutlinedRect(0, 0, w, h, 1)

	-- Thicker corner brackets
	local c = corner or S(8)
	local t = math.max(2, S(2))
	surface.SetDrawColor(255, 248, 240, math.min(255, a + 40))
	-- TL
	surface.DrawRect(0, 0, c, t)
	surface.DrawRect(0, 0, t, c)
	-- TR
	surface.DrawRect(w - c, 0, c, t)
	surface.DrawRect(w - t, 0, t, c)
	-- BL
	surface.DrawRect(0, h - t, c, t)
	surface.DrawRect(0, h - c, t, c)
	-- BR
	surface.DrawRect(w - c, h - t, c, t)
	surface.DrawRect(w - t, h - c, t, c)
end

function LDUI.CloseButton(parent, onClick)
	local btn = vgui.Create("DButton", parent)
	btn:SetText("")
	btn:SetCursor("hand")
	btn:SetTooltip("Fermer")
	btn._hover = 0

	btn.Think = function(self)
		hoverStep(self, 14, self:IsHovered() and 1 or 0)
	end

	btn.Paint = function(self, w, h)
		local hv = self._hover

		if hv > 0.01 then
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = 194, 59, 59, math.floor(hv * 28)
			draw.RoundedBox(0, 1, 1, w - 2, h - 2, SCRATCH)
		end

		local frameA = math.floor(Lerp(hv, 40, 95))
		paintCornerFrame(w, h, frameA, S(7))

		-- Cross
		local pad = math.floor(w * 0.32)
		local x1, y1 = pad, pad
		local x2, y2 = w - pad, h - pad
		local xa = math.floor(Lerp(hv, 150, 220))
		-- Idle: blanc chaud · Hover: rouge
		local cr = math.floor(Lerp(hv, 236, 194))
		local cg = math.floor(Lerp(hv, 232, 59))
		local cb = math.floor(Lerp(hv, 226, 59))
		surface.SetDrawColor(cr, cg, cb, xa)
		local thick = math.max(2, S(2))
		for t = 0, thick - 1 do
			surface.DrawLine(x1 + t, y1, x2 + t, y2)
			surface.DrawLine(x2 - t, y1, x1 - t, y2)
		end
		return true
	end

	btn.DoClick = function()
		surface.PlaySound("ui/buttonclick.wav")
		if onClick then onClick() end
	end

	return btn
end

--------------------------------------------------------------------
-- Card with optional dept stripe
--------------------------------------------------------------------
function LDUI.Card(parent, deptKey)
	local card = vgui.Create("DPanel", parent)
	card._hover = 0
	card._dept = deptKey and C.dept[deptKey] or nil

	card.Think = function(self)
		hoverStep(self, 12, self:IsHovered() and 1 or 0)
	end

	card.Paint = function(self, w, h)
		local r = S(6)
		draw.RoundedBox(r, 0, 0, w, h, C.card)
		surface.SetDrawColor(255, 248, 240, math.floor(14 + self._hover * 18))
		surface.DrawOutlinedRect(0, 0, w, h, 1)

		if self._dept then
			surface.SetDrawColor(self._dept)
			surface.DrawRect(0, S(6), S(3), h - S(12))
		end
	end

	return card
end

--------------------------------------------------------------------
-- Text entry wrapper
--------------------------------------------------------------------
function LDUI.Input(parent, placeholder)
	local wrap = vgui.Create("DPanel", parent)
	wrap._focused = false

	wrap.Paint = function(self, w, h)
		local r = S(4)
		draw.RoundedBox(r, 0, 0, w, h, C.void)
		surface.SetDrawColor(self._focused and C.redFocus or C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local entry = vgui.Create("DTextEntry", wrap)
	entry:Dock(FILL)
	entry:DockMargin(S(10), S(6), S(10), S(6))
	entry:SetFont("LD.Body")
	entry:SetTextColor(C.text)
	entry:SetCursorColor(C.red)
	entry:SetHighlightColor(C.redSoft)
	entry:SetPlaceholderText(placeholder or "")
	entry:SetPlaceholderColor(C.dim)
	entry:SetDrawBackground(false)
	entry:SetPaintBackground(false)
	entry:SetDrawLanguageID(false)

	entry.OnGetFocus = function() wrap._focused = true end
	entry.OnLoseFocus = function() wrap._focused = false end

	wrap.Entry = entry
	return wrap
end

--------------------------------------------------------------------
-- List row
--------------------------------------------------------------------
function LDUI.ListRow(parent, title, subtitle, onSelect, opts)
	opts = opts or {}
	local clickSound = opts.clickSound
	if clickSound == nil then clickSound = "ui/buttonclick.wav" end

	local row = vgui.Create("DButton", parent)
	row:SetText("")
	row._title = title
	row._subtitle = subtitle
	row._selected = false
	row._hover = 0

	row.Think = function(self)
		hoverStep(self, 14, self:IsHovered() and 1 or 0)
	end

	row.Paint = function(self, w, h)
		if self._selected then
			surface.SetDrawColor(C.redSoft)
			surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(C.red)
			surface.DrawRect(0, 0, S(2), h)
		elseif self._hover > 0.01 then
			surface.SetDrawColor(255, 248, 240, math.floor(8 * self._hover))
			surface.DrawRect(0, 0, w, h)
		end

		local pad = S(14) + (self._selected and S(6) or 0)
		draw.SimpleText(self._title, "LD.Body", pad, h * 0.38, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if self._subtitle and self._subtitle ~= "" then
			draw.SimpleText(self._subtitle, "LD.Caption", pad, h * 0.68, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		return true
	end

	row.DoClick = function(self)
		if clickSound and clickSound ~= "" then
			surface.PlaySound(clickSound)
		end
		if onSelect then onSelect(self) end
	end

	return row
end

--------------------------------------------------------------------
-- Thin scrollbar
--------------------------------------------------------------------
function LDUI.StyleScroll(scroll)
	local bar = scroll:GetVBar()
	bar:SetWide(S(5))
	bar:SetHideButtons(true)

	bar.Paint = function(_, w, h)
		surface.SetDrawColor(C.white10)
		surface.DrawRect(w - S(4), 0, S(4), h)
	end

	bar.btnGrip.Paint = function(_, w, h)
		draw.RoundedBox(S(2), w - S(4), 0, S(4), h, C.thumb)
	end

	bar.btnUp.Paint = function() end
	bar.btnDown.Paint = function() end
end

--------------------------------------------------------------------
-- Chip / badge
--------------------------------------------------------------------
function LDUI.Chip(parent, text, col, bgKey)
	local chip = vgui.Create("DPanel", parent)
	chip._text = text
	chip._col = col or C.red
	chip._bg = CHIP_BG[bgKey or "red"] or PC.chipAdminBg

	chip.Paint = function(self, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, self._bg)
		surface.SetDrawColor(self._col.r, self._col.g, self._col.b, 160)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText(self._text, "LD.Caption", w * 0.5, h * 0.5, self._col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return chip
end

--------------------------------------------------------------------
-- Tab bar (underline active + animated slide)
--------------------------------------------------------------------
function LDUI.TabBar(parent, tabs, onChange)
	local bar = vgui.Create("DPanel", parent)
	bar._tabs = {}
	bar._active = 1
	bar._ulineX = 0
	bar._ulineW = 0
	bar._targetX = 0
	bar._targetW = 0

	bar.Paint = function(self, w, h)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, h - 1, w, 1)

		self._ulineX = Lerp(FrameTime() * 14, self._ulineX, self._targetX)
		self._ulineW = Lerp(FrameTime() * 14, self._ulineW, self._targetW)
		if self._ulineW > 1 then
			surface.SetDrawColor(C.red)
			surface.DrawRect(self._ulineX, h - S(2), self._ulineW, S(2))
		end
	end

	local function syncUnderline()
		local t = bar._tabs[bar._active]
		if not IsValid(t) then return end
		bar._targetX = t:GetX() + S(4)
		bar._targetW = t:GetWide() - S(8)
		if bar._ulineW < 1 then
			bar._ulineX = bar._targetX
			bar._ulineW = bar._targetW
		end
	end

	for i, name in ipairs(tabs) do
		local t = vgui.Create("DButton", bar)
		t:SetText("")
		t._name = name
		t._index = i
		t:Dock(LEFT)
		t:DockMargin(0, 0, S(4), 0)

		t.Paint = function(self, w, h)
			local active = bar._active == self._index
			local fg = active and C.text or C.muted
			draw.SimpleText(self._name, "LD.Subhead", w * 0.5, h * 0.5 - S(1), fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return true
		end

		t.DoClick = function(self)
			bar._active = self._index
			syncUnderline()
			surface.PlaySound("ui/buttonclick.wav")
			if onChange then onChange(self._index, self._name) end
		end

		surface.SetFont("LD.Subhead")
		local tw = surface.GetTextSize(name)
		t:SetWide(tw + S(28))
		bar._tabs[i] = t
	end

	bar.PerformLayout = function()
		syncUnderline()
	end

	return bar
end

--------------------------------------------------------------------
-- Toggle switch
--------------------------------------------------------------------
function LDUI.Toggle(parent, label, defaultOn, onChange)
	local row = vgui.Create("DButton", parent)
	row:SetText("")
	row._on = defaultOn and true or false
	row._knob = row._on and 1 or 0
	row._label = label or "Toggle"

	row.Think = function(self)
		self._knob = Lerp(FrameTime() * 14, self._knob, self._on and 1 or 0)
	end

	row.Paint = function(self, w, h)
		draw.SimpleText(self._label, "LD.Body", 0, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local tw, th = S(44), S(22)
		local tx, ty = w - tw, (h - th) * 0.5
		draw.RoundedBox(S(11), tx, ty, tw, th, self._on and PC.toggleOn or PC.toggleOff)
		local kw = S(16)
		local kx = tx + S(3) + (tw - kw - S(6)) * self._knob
		draw.RoundedBox(S(8), kx, ty + S(3), kw, kw, PC.knob)
		return true
	end

	row.DoClick = function(self)
		self._on = not self._on
		surface.PlaySound("ui/buttonclick.wav")
		if onChange then onChange(self._on) end
	end

	return row
end

--------------------------------------------------------------------
-- Progress bar (value 0-1, optional animated)
--------------------------------------------------------------------
function LDUI.Progress(parent, label, value, fillCol)
	local bar = vgui.Create("DPanel", parent)
	bar._label = label or "PROGRESS"
	bar._value = math.Clamp(value or 0.45, 0, 1)
	bar._display = bar._value
	bar._fill = fillCol or PC.fillRed
	bar._shimmer = 0

	-- optional: bar._snap = true → pas de lerp sur la largeur (valeur = temps réel), shimmer seul
	bar.Think = function(self)
		if self._snap then
			self._display = self._value
		else
			self._display = Lerp(FrameTime() * 6, self._display, self._value)
		end
		self._shimmer = (self._shimmer + FrameTime() * 0.7) % 1
	end

	bar.SetValue = function(self, v)
		self._value = math.Clamp(v, 0, 1)
		if self._snap then self._display = self._value end
	end

	-- optional: bar._right = "texte" | function(self) -> string  (défaut: "NN%")
	-- optional: bar._labelCol = Color (défaut: C.muted)
	-- optional: bar._compact = true → barre centrée verticalement, sans label (badge à côté)
	bar.Paint = function(self, w, h)
		local right = self._right
		if isfunction(right) then right = right(self) end
		if right == nil then right = math.floor(self._display * 100) .. "%" end

		local th = S(8)
		local ty
		if self._compact then
			ty = math.floor((h - th) * 0.5)
			draw.SimpleText(right, "LD.Caption", w, h * 0.5, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			surface.SetFont("LD.Caption")
			local rw = select(1, surface.GetTextSize(right)) + S(12)
			w = math.max(S(40), w - rw)
		else
			draw.SimpleText(self._label, "LD.Caption", 0, S(2), self._labelCol or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(right, "LD.Caption", w, S(2), C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			ty = S(18)
		end

		draw.RoundedBox(S(4), 0, ty, w, th, PC.track)
		local fw = w * self._display
		if fw > 0.5 then
			fw = math.max(S(2), fw)
			draw.RoundedBox(S(4), 0, ty, fw, th, self._fill)
			-- Soft shimmer only (pas d'anim de largeur)
			local sx = fw * self._shimmer - S(24)
			if fw > S(8) then
				surface.SetMaterial(LDUI.Mat.gradDown)
				surface.SetDrawColor(255, 248, 240, 18)
				surface.DrawTexturedRect(math.max(0, sx), ty, S(24), th)
			end
		end
	end

	return bar
end

--------------------------------------------------------------------
-- Footer badge (void + bande rouge) — même format que showcase bas-droite
--------------------------------------------------------------------
function LDUI.FooterBadge(parent, text)
	local badge = vgui.Create("DPanel", parent)
	badge._text = text or ""
	-- optional: badge._accent = Color (défaut: C.red)
	badge.Paint = function(self, w, h)
		local label = self._text
		local accent = self._accent or C.red
		surface.SetFont("LD.Overline")
		local tw = surface.GetTextSize(label)
		local bw, bh = tw + S(18), S(18)
		local bx, by = 0, math.floor((h - bh) * 0.5)
		draw.RoundedBox(S(4), bx, by, bw, bh, C.void)
		surface.SetDrawColor(accent)
		surface.DrawRect(bx, by + S(4), S(2), bh - S(8))
		draw.SimpleText(label, "LD.Overline", bx + S(10), by + bh * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	badge.SetText = function(self, t)
		self._text = t or ""
		surface.SetFont("LD.Overline")
		local tw = surface.GetTextSize(self._text)
		self:SetWide(tw + S(18))
	end
	badge:SetText(text or "")
	return badge
end

--------------------------------------------------------------------
-- Segmented control
--------------------------------------------------------------------
function LDUI.Segmented(parent, options, onChange)
	local wrap = vgui.Create("DPanel", parent)
	wrap._active = 1
	wrap._opts = options or {}

	wrap.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local n = #wrap._opts
	for i, name in ipairs(wrap._opts) do
		local b = vgui.Create("DButton", wrap)
		b:SetText("")
		b._i = i
		b._name = name
		b:Dock(LEFT)

		b.Paint = function(self, w, h)
			local active = wrap._active == self._i
			if active then
				draw.RoundedBox(S(4), S(3), S(3), w - S(6), h - S(6), PC.segActive)
				surface.SetDrawColor(C.redFocus)
				surface.DrawOutlinedRect(S(3), S(3), w - S(6), h - S(6), 1)
			end
			draw.SimpleText(self._name, "LD.Caption", w * 0.5, h * 0.5, active and C.text or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return true
		end

		b.DoClick = function(self)
			wrap._active = self._i
			surface.PlaySound("ui/buttonclick.wav")
			if onChange then onChange(self._i, self._name) end
		end
	end

	wrap.PerformLayout = function(self, w, h)
		local cw = math.floor(w / math.max(n, 1))
		for _, child in ipairs(self:GetChildren()) do
			child:SetWide(cw)
			child:SetTall(h)
		end
	end

	return wrap
end

--------------------------------------------------------------------
-- Accordion item
--------------------------------------------------------------------
function LDUI.Accordion(parent, title, bodyText)
	local item = vgui.Create("DPanel", parent)
	item._open = false
	item._anim = 0
	item._title = title
	item._body = bodyText or ""
	item._closedH = S(44)
	item._openH = S(110)

	item.Think = function(self)
		self._anim = Lerp(FrameTime() * 10, self._anim, self._open and 1 or 0)
		local h = Lerp(self._anim, self._closedH, self._openH)
		if math.abs(self:GetTall() - h) > 0.5 then
			self:SetTall(h)
			if self:GetParent() then
				self:GetParent():InvalidateLayout(true)
			end
		end
	end

	local head = vgui.Create("DButton", item)
	head:SetText("")
	head:Dock(TOP)
	head:SetTall(S(44))
	head.Paint = function(_, w, h)
		draw.SimpleText(item._title, "LD.Subhead", S(14), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local chev = item._open and "▾" or "▸"
		draw.SimpleText(chev, "LD.Subhead", w - S(16), h * 0.5, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, h - 1, w, 1)
		return true
	end
	head.DoClick = function()
		item._open = not item._open
		surface.PlaySound("ui/buttonclick.wav")
	end

	item.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.card)
		if self._anim > 0.05 then
			SCRATCH2.r, SCRATCH2.g, SCRATCH2.b = C.muted.r, C.muted.g, C.muted.b
			SCRATCH2.a = math.floor(self._anim * 255)
			draw.DrawText(self._body, "LD.Body", S(14), S(52), SCRATCH2, TEXT_ALIGN_LEFT)
		end
	end

	item:SetTall(item._closedH)
	return item
end

--------------------------------------------------------------------
-- Stepper / wizard dots
--------------------------------------------------------------------
function LDUI.Stepper(parent, steps, active)
	local row = vgui.Create("DPanel", parent)
	row._steps = steps or {"A", "B", "C"}
	row._active = active or 1

	row.Paint = function(self, w, h)
		local n = #self._steps
		local gap = S(8)
		local totalW = w - S(8)
		local stepW = math.floor((totalW - gap * (n - 1)) / n)
		local y = h * 0.5

		for i, name in ipairs(self._steps) do
			local x = (i - 1) * (stepW + gap)
			local done = i < self._active
			local cur = i == self._active
			local col = cur and C.red or (done and C.ok or C.dim)

			surface.SetDrawColor(col)
			surface.DrawRect(x, y - S(1), stepW, S(2))
			draw.SimpleText(tostring(i) .. "  " .. name, "LD.Caption", x, y - S(14), cur and C.text or C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	row.SetActive = function(self, i)
		self._active = math.Clamp(i, 1, #self._steps)
	end

	return row
end

--------------------------------------------------------------------
-- Menu icons — pictos simples / reconnaissables (grille 12×12)
--------------------------------------------------------------------
local function icoCol(col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
end

local function icoCut()
	surface.SetDrawColor(C.inset)
end

local WARN_TRI = {{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0}}
local SHIELD_POLY = {
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
	{x = 0, y = 0}, {x = 0, y = 0},
}
local BOLT_POLY = {
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
	{x = 0, y = 0}, {x = 0, y = 0}, {x = 0, y = 0},
}

local function icoStrokePoly(poly)
	for i = 1, #poly do
		local a = poly[i]
		local b = poly[i % #poly + 1]
		surface.DrawLine(a.x, a.y, b.x, b.y)
	end
end

function LDUI.PaintMenuIcon(kind, cx, cy, col)
	local u = math.max(1, S(1))
	local s = u * 12
	local x = math.floor(cx - s * 0.5)
	local y = math.floor(cy - s * 0.5)
	icoCol(col)

	if kind == "user" then
		surface.DrawRect(x + u * 4, y + u * 1, u * 4, u * 4)
		surface.DrawRect(x + u * 2, y + u * 6, u * 8, u * 5)
	elseif kind == "alert" then
		surface.DrawRect(x + u * 5, y + u * 1, u * 2, u * 1)
		surface.DrawRect(x + u * 3, y + u * 3, u * 6, u * 5)
		surface.DrawRect(x + u * 2, y + u * 8, u * 8, u * 2)
		surface.DrawRect(x + u * 5, y + u * 10, u * 2, u * 1)
	elseif kind == "warn" then
		WARN_TRI[1].x, WARN_TRI[1].y = x + u * 6, y + u * 1
		WARN_TRI[2].x, WARN_TRI[2].y = x + u * 11, y + u * 10
		WARN_TRI[3].x, WARN_TRI[3].y = x + u * 1, y + u * 10
		draw.NoTexture()
		surface.DrawPoly(WARN_TRI)
		icoCut()
		surface.DrawRect(x + u * 5, y + u * 4, u * 2, u * 3)
		surface.DrawRect(x + u * 5, y + u * 8, u * 2, u * 1)
		icoCol(col)
	elseif kind == "cross" then
		-- croix medicale fine (bras 2u, outline)
		local t = math.max(2, u * 2)
		local vx, vy = x + u * 5, y + u * 1
		local hx, hy = x + u * 2, y + u * 5
		surface.DrawRect(vx, vy, t, u * 10)
		surface.DrawRect(hx, hy, u * 8, t)
		surface.SetDrawColor(col.r, col.g, col.b, math.floor((col.a or 255) * 0.55))
		surface.DrawOutlinedRect(vx, vy, t, u * 10, 1)
		surface.DrawOutlinedRect(hx, hy, u * 8, t, 1)
		icoCol(col)
	elseif kind == "sector" then
		-- cible
		surface.DrawOutlinedRect(x + u * 1, y + u * 1, u * 10, u * 10, u * 2)
		surface.DrawRect(x + u * 5, y + u * 0, u * 2, u * 12)
		surface.DrawRect(x + u * 0, y + u * 5, u * 12, u * 2)
	elseif kind == "box" then
		-- cube / conteneur
		surface.DrawOutlinedRect(x + u * 1, y + u * 2, u * 10, u * 9, u * 2)
		surface.DrawRect(x + u * 1, y + u * 2, u * 10, u * 2)
	elseif kind == "list" then
		surface.DrawRect(x + u * 0, y + u * 2, u * 2, u * 2)
		surface.DrawRect(x + u * 3, y + u * 2, u * 9, u * 2)
		surface.DrawRect(x + u * 0, y + u * 5, u * 2, u * 2)
		surface.DrawRect(x + u * 3, y + u * 5, u * 9, u * 2)
		surface.DrawRect(x + u * 0, y + u * 8, u * 2, u * 2)
		surface.DrawRect(x + u * 3, y + u * 8, u * 9, u * 2)
	elseif kind == "gear" then
		surface.DrawRect(x + u * 5, y + u * 0, u * 2, u * 12)
		surface.DrawRect(x + u * 0, y + u * 5, u * 12, u * 2)
		surface.DrawRect(x + u * 2, y + u * 2, u * 2, u * 2)
		surface.DrawRect(x + u * 8, y + u * 2, u * 2, u * 2)
		surface.DrawRect(x + u * 2, y + u * 8, u * 2, u * 2)
		surface.DrawRect(x + u * 8, y + u * 8, u * 2, u * 2)
		icoCut()
		surface.DrawRect(x + u * 5, y + u * 5, u * 2, u * 2)
		icoCol(col)
	elseif kind == "radio" then
		-- talkie
		surface.DrawRect(x + u * 5, y + u * 0, u * 2, u * 3)
		surface.DrawRect(x + u * 3, y + u * 3, u * 6, u * 8)
		icoCut()
		surface.DrawRect(x + u * 4, y + u * 5, u * 4, u * 1)
		surface.DrawRect(x + u * 4, y + u * 7, u * 4, u * 1)
		icoCol(col)
	elseif kind == "file" then
		surface.DrawRect(x + u * 2, y + u * 1, u * 8, u * 10)
		icoCut()
		surface.DrawRect(x + u * 7, y + u * 1, u * 3, u * 3)
		surface.DrawRect(x + u * 4, y + u * 5, u * 4, u * 1)
		surface.DrawRect(x + u * 4, y + u * 7, u * 4, u * 1)
		icoCol(col)
	elseif kind == "home" then
		-- toit + corps + porte
		surface.DrawRect(x + u * 5, y + u * 1, u * 2, u * 2)
		surface.DrawRect(x + u * 3, y + u * 3, u * 6, u * 2)
		surface.DrawRect(x + u * 2, y + u * 5, u * 8, u * 6)
		icoCut()
		surface.DrawRect(x + u * 5, y + u * 7, u * 2, u * 4)
		icoCol(col)
	elseif kind == "search" then
		surface.DrawOutlinedRect(x + u * 1, y + u * 1, u * 7, u * 7, u * 2)
		surface.DrawRect(x + u * 7, y + u * 7, u * 4, u * 2)
	elseif kind == "lock" then
		surface.DrawOutlinedRect(x + u * 3, y + u * 1, u * 6, u * 5, u * 2)
		surface.DrawRect(x + u * 2, y + u * 5, u * 8, u * 6)
		icoCut()
		surface.DrawRect(x + u * 5, y + u * 7, u * 2, u * 2)
		icoCol(col)
	elseif kind == "shield" then
		-- bouclier pointe (poly + stroke)
		SHIELD_POLY[1].x, SHIELD_POLY[1].y = x + u * 2, y + u * 1
		SHIELD_POLY[2].x, SHIELD_POLY[2].y = x + u * 10, y + u * 1
		SHIELD_POLY[3].x, SHIELD_POLY[3].y = x + u * 10, y + u * 6
		SHIELD_POLY[4].x, SHIELD_POLY[4].y = x + u * 6, y + u * 11
		SHIELD_POLY[5].x, SHIELD_POLY[5].y = x + u * 2, y + u * 6
		draw.NoTexture()
		surface.SetDrawColor(col.r, col.g, col.b, math.floor((col.a or 255) * 0.35))
		surface.DrawPoly(SHIELD_POLY)
		icoCol(col)
		icoStrokePoly(SHIELD_POLY)
		-- nervure centrale
		surface.DrawLine(x + u * 6, y + u * 2, x + u * 6, y + u * 9)
	elseif kind == "clock" then
		surface.DrawOutlinedRect(x + u * 1, y + u * 1, u * 10, u * 10, u * 2)
		surface.DrawRect(x + u * 5, y + u * 3, u * 2, u * 4)
		surface.DrawRect(x + u * 5, y + u * 5, u * 4, u * 2)
	elseif kind == "chat" then
		surface.DrawRect(x + u * 1, y + u * 2, u * 10, u * 6)
		surface.DrawRect(x + u * 3, y + u * 8, u * 3, u * 2)
	elseif kind == "power" then
		-- eclair (poly compact)
		BOLT_POLY[1].x, BOLT_POLY[1].y = x + u * 7, y + u * 0
		BOLT_POLY[2].x, BOLT_POLY[2].y = x + u * 3, y + u * 6
		BOLT_POLY[3].x, BOLT_POLY[3].y = x + u * 5, y + u * 6
		BOLT_POLY[4].x, BOLT_POLY[4].y = x + u * 4, y + u * 12
		BOLT_POLY[5].x, BOLT_POLY[5].y = x + u * 9, y + u * 5
		BOLT_POLY[6].x, BOLT_POLY[6].y = x + u * 6, y + u * 5
		draw.NoTexture()
		surface.DrawPoly(BOLT_POLY)
		surface.SetDrawColor(col.r, col.g, col.b, math.floor((col.a or 255) * 0.7))
		icoStrokePoly(BOLT_POLY)
		icoCol(col)
	elseif kind == "map" then
		surface.DrawRect(x + u * 0, y + u * 2, u * 4, u * 8)
		surface.DrawRect(x + u * 4, y + u * 1, u * 4, u * 8)
		surface.DrawRect(x + u * 8, y + u * 3, u * 4, u * 8)
	elseif kind == "info" then
		-- i d'information (point + haste, sans cadre)
		surface.DrawRect(x + u * 5, y + u * 2, u * 2, u * 2)
		surface.DrawRect(x + u * 5, y + u * 5, u * 2, u * 5)
	else -- dashboard / grid
		surface.DrawRect(x + u * 1, y + u * 1, u * 4, u * 4)
		surface.DrawRect(x + u * 7, y + u * 1, u * 4, u * 4)
		surface.DrawRect(x + u * 1, y + u * 7, u * 4, u * 4)
		surface.DrawRect(x + u * 7, y + u * 7, u * 4, u * 4)
	end
end


--------------------------------------------------------------------
-- Vertical menu (sidebar)
--------------------------------------------------------------------
function LDUI.VerticalMenu(parent, items, onSelect, opts)
	opts = opts or {}
	local clickSound = opts.clickSound
	if clickSound == nil then clickSound = "ui/buttonclick.wav" end

	local wrap = vgui.Create("DPanel", parent)
	wrap._active = nil
	wrap._rows = {}

	wrap.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local scroll = vgui.Create("DScrollPanel", wrap)
	scroll:Dock(FILL)
	scroll:DockMargin(S(6), S(8), S(6), S(8))
	LDUI.StyleScroll(scroll)

	local function selectRow(row)
		for _, r in ipairs(wrap._rows) do
			r._selected = false
		end
		row._selected = true
		wrap._active = row._id
		if onSelect then onSelect(row._id, row._label) end
	end

	for _, it in ipairs(items or {}) do
		if it.section then
			local sec = vgui.Create("DPanel", scroll)
			sec:Dock(TOP)
			sec:DockMargin(S(6), S(10), S(6), S(4))
			sec:SetTall(S(18))
			sec.Paint = function(_, w, h)
				draw.SimpleText(it.section, "LD.Overline", 0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		else
			local row = vgui.Create("DButton", scroll)
			row:SetText("")
			row:Dock(TOP)
			row:DockMargin(0, 0, 0, S(2))
			row:SetTall(S(40))
			row._id = it.id
			row._label = it.label or it.id
			row._hint = it.hint
			row._badge = it.badge
			row._icon = it.icon or "dot"
			row._selected = false
			row._hover = 0
			wrap._rows[#wrap._rows + 1] = row

			row.Think = function(self)
				hoverStep(self, 14, self:IsHovered() and 1 or 0)
			end

			row.Paint = function(self, w, h)
				local hv = self._hover
				if self._selected then
					surface.SetDrawColor(C.redSoft)
					surface.DrawRect(0, 0, w, h)
					surface.SetDrawColor(C.red)
					surface.DrawRect(0, 0, S(2), h)
				elseif hv > 0.01 then
					surface.SetDrawColor(255, 248, 240, math.floor(8 * hv))
					surface.DrawRect(0, 0, w, h)
				end

				local ix = S(18)
				local icol = self._selected and C.red or C.text
				LDUI.PaintMenuIcon(self._icon, ix, h * 0.5, icol)

				local tx = S(34)
				draw.SimpleText(self._label, "LD.Body", tx, self._hint and h * 0.36 or h * 0.5, self._selected and C.text or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if self._hint then
					draw.SimpleText(self._hint, "LD.Caption", tx, h * 0.68, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end

				if self._badge then
					surface.SetFont("LD.Caption")
					local tw = surface.GetTextSize(self._badge)
					local bw, bh = tw + S(12), S(16)
					local bx = w - bw - S(10)
					local by = (h - bh) * 0.5
					draw.RoundedBox(S(4), bx, by, bw, bh, C.redSoft)
					surface.SetDrawColor(C.redFocus)
					surface.DrawOutlinedRect(bx, by, bw, bh, 1)
					draw.SimpleText(self._badge, "LD.Caption", bx + bw * 0.5, by + bh * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return true
			end

			row.DoClick = function(self)
				if clickSound and clickSound ~= "" then
					surface.PlaySound(clickSound)
				end
				selectRow(self)
			end

			if it.default then
				selectRow(row)
			end
		end
	end

	wrap.GetActive = function(self) return self._active end
	wrap.SetActive = function(self, id)
		for _, r in ipairs(self._rows) do
			if r._id == id then
				selectRow(r)
				return
			end
		end
	end

	return wrap
end

--------------------------------------------------------------------
-- Compact vertical rail (icônes seules)
--------------------------------------------------------------------
function LDUI.VerticalRail(parent, items, onSelect)
	local rail = vgui.Create("DPanel", parent)
	rail._active = nil
	rail._btns = {}

	rail.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	for i, it in ipairs(items or {}) do
		local b = vgui.Create("DButton", rail)
		b:SetText("")
		b:Dock(TOP)
		b:DockMargin(S(6), i == 1 and S(8) or S(4), S(6), 0)
		b:SetTall(S(36))
		b._id = it.id
		b._icon = it.icon or "dot"
		b._tip = it.label
		b._selected = false
		b._hover = 0
		b:SetTooltip(it.label or it.id)
		rail._btns[i] = b

		b.Think = function(self)
			hoverStep(self, 14, self:IsHovered() and 1 or 0)
		end

		b.Paint = function(self, w, h)
			if self._selected then
				draw.RoundedBox(S(4), 0, 0, w, h, C.redSoft)
				surface.SetDrawColor(C.red)
				surface.DrawRect(0, S(6), S(2), h - S(12))
			elseif self._hover > 0.01 then
				surface.SetDrawColor(255, 248, 240, math.floor(10 * self._hover))
				surface.DrawRect(0, 0, w, h)
			end
			local col = self._selected and C.red or C.text
			LDUI.PaintMenuIcon(self._icon, w * 0.5, h * 0.5, col)
			return true
		end

		b.DoClick = function(self)
			for _, o in ipairs(rail._btns) do o._selected = false end
			self._selected = true
			rail._active = self._id
			surface.PlaySound("ui/buttonclick.wav")
			if onSelect then onSelect(self._id, self._tip) end
		end

		if it.default then
			b._selected = true
			rail._active = b._id
		end
	end

	return rail
end

--------------------------------------------------------------------
-- Icon gallery (montre le set d'icônes menu)
--------------------------------------------------------------------
function LDUI.IconGallery(parent, icons, onPick)
	local wrap = vgui.Create("DPanel", parent)
	wrap.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local list = icons or {
		"grid", "home", "user", "alert", "warn", "cross", "search", "shield", "lock",
		"box", "list", "file", "gear", "radio", "chat", "clock", "map", "power", "sector",
		"info",
	}

	local grid = vgui.Create("DIconLayout", wrap)
	grid:Dock(FILL)
	grid:DockMargin(S(8), S(8), S(8), S(8))
	grid:SetSpaceX(S(6))
	grid:SetSpaceY(S(6))

	for _, kind in ipairs(list) do
		local cell = grid:Add("DButton")
		cell:SetText("")
		cell:SetSize(S(56), S(52))
		cell:SetTooltip(kind)
		cell._kind = kind
		cell._hover = 0
		cell.Think = function(self)
			hoverStep(self, 14, self:IsHovered() and 1 or 0)
		end
		cell.Paint = function(self, w, h)
			draw.RoundedBox(S(4), 0, 0, w, h, C.card)
			surface.SetDrawColor(255, 248, 240, math.floor(14 + self._hover * 20))
			surface.DrawOutlinedRect(0, 0, w, h, 1)
			LDUI.PaintMenuIcon(self._kind, w * 0.5, h * 0.38, self._hover > 0.5 and C.red or C.text)
			draw.SimpleText(self._kind, "LD.Caption", w * 0.5, h - S(10), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return true
		end
		cell.DoClick = function(self)
			surface.PlaySound("ui/buttonclick.wav")
			if onPick then onPick(self._kind) end
		end
	end

	return wrap
end

--------------------------------------------------------------------
-- Checkbox
--------------------------------------------------------------------
function LDUI.Checkbox(parent, label, defaultOn, onChange)
	local row = vgui.Create("DButton", parent)
	row:SetText("")
	row._on = defaultOn and true or false
	row._label = label or "Option"
	row._hover = 0

	row.Think = function(self)
		hoverStep(self, 14, self:IsHovered() and 1 or 0)
	end

	row.Paint = function(self, w, h)
		local box = S(18)
		local y = (h - box) * 0.5
		draw.RoundedBox(S(4), 0, y, box, box, C.void)
		if self._on then
			surface.SetDrawColor(C.redFocus)
		else
			surface.SetDrawColor(255, 248, 240, math.floor(20 + self._hover * 20))
		end
		surface.DrawOutlinedRect(0, y, box, box, 1)
		if self._on then
			surface.SetDrawColor(C.red)
			surface.DrawRect(S(4), y + S(4), box - S(8), box - S(8))
		end
		draw.SimpleText(self._label, "LD.Body", box + S(10), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return true
	end

	row.DoClick = function(self)
		self._on = not self._on
		surface.PlaySound("ui/buttonclick.wav")
		if onChange then onChange(self._on) end
	end

	return row
end

--------------------------------------------------------------------
-- Number stepper (+ / -)
--------------------------------------------------------------------
function LDUI.NumberStepper(parent, label, value, minV, maxV, onChange)
	local wrap = vgui.Create("DPanel", parent)
	wrap._value = value or 1
	wrap._min = minV or 0
	wrap._max = maxV or 99
	wrap.Paint = function() end

	local lbl = vgui.Create("DPanel", wrap)
	lbl:Dock(LEFT)
	lbl:SetWide(S(120))
	lbl.Paint = function(_, w, h)
		draw.SimpleText(label or "VALUE", "LD.Body", 0, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local minus = LDUI.Button(wrap, "−", "secondary", function()
		wrap._value = math.max(wrap._min, wrap._value - 1)
		if onChange then onChange(wrap._value) end
	end)
	minus:Dock(LEFT)
	minus:SetWide(S(36))
	minus:DockMargin(0, 0, S(6), 0)

	local val = vgui.Create("DPanel", wrap)
	val:Dock(LEFT)
	val:SetWide(S(48))
	val.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText(tostring(wrap._value), "LD.Subhead", w * 0.5, h * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local plus = LDUI.Button(wrap, "+", "secondary", function()
		wrap._value = math.min(wrap._max, wrap._value + 1)
		if onChange then onChange(wrap._value) end
	end)
	plus:Dock(LEFT)
	plus:SetWide(S(36))
	plus:DockMargin(S(6), 0, 0, 0)

	return wrap
end

--------------------------------------------------------------------
-- Confirm modal (overlay on parent)
--------------------------------------------------------------------
-- Confirm(parent, title, body, onYes, onNo, yesLabel?)
function LDUI.Confirm(parent, title, body, onYes, onNo, yesLabel)
	local scrim = vgui.Create("DPanel", parent)
	scrim:Dock(FILL)
	scrim:SetZPos(200)
	scrim._lduiConfirm = true
	scrim._title = title or "Confirm"
	scrim.Paint = function(_, w, h)
		surface.SetDrawColor(14, 14, 14, 180)
		surface.DrawRect(0, 0, w, h)
	end

	local box = vgui.Create("DPanel", scrim)
	box:SetSize(S(420), S(210))
	box.PerformLayout = function(self)
		local pw, ph = scrim:GetSize()
		self:SetPos((pw - self:GetWide()) * 0.5, (ph - self:GetTall()) * 0.5)
	end
	box.Paint = function(_, w, h)
		draw.RoundedBox(S(8), 0, 0, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, 0, w, S(3))
		draw.SimpleText("CONFIRMATION", "LD.Overline", S(20), S(18), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(title or "Confirm", "LD.Headline", S(20), S(38), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.DrawText(body or "", "LD.Body", S(20), S(74), C.muted, TEXT_ALIGN_LEFT)
	end

	local actions = vgui.Create("DPanel", box)
	actions:Dock(BOTTOM)
	actions:SetTall(S(48))
	actions:DockMargin(S(16), 0, S(16), S(12))
	actions.Paint = function() end

	local no = LDUI.Button(actions, "ANNULER", "secondary", function()
		scrim:Remove()
		if onNo then onNo() end
	end)
	no:Dock(RIGHT)
	no:SetWide(S(110))

	local yes = LDUI.Button(actions, yesLabel or "CONFIRMER", "primary", function()
		scrim:Remove()
		if onYes then onYes() end
	end)
	yes:Dock(RIGHT)
	yes:SetWide(S(120))
	yes:DockMargin(0, 0, S(8), 0)

	return scrim
end

--------------------------------------------------------------------
-- Sync / attente motion (dot loader from showcase MOTION kit)
-- PaintSyncDots(baseX, baseY, t [, size])
-- PaintSyncBadge(x, y, w, h, t [, label]) — glass chip + label + dots
-- PaintRadarPing(cx, cy, t [, maxRad [, col]]) — concentric squares, t = 0..1 phase
--------------------------------------------------------------------
function LDUI.PaintSyncDots(baseX, baseY, t, size)
	size = size or S(8)
	local gap = size + S(6)
	for i = 0, 2 do
		local wave = math.sin((t or 0) * 4 + i * 0.7)
		local a = 80 + math.floor((wave * 0.5 + 0.5) * 160)
		local y = baseY + wave * S(4)
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, a)
		surface.DrawRect(baseX + i * gap, y, size, size)
	end
end

function LDUI.PaintRadarPing(cx, cy, t, maxRad, col)
	col = col or C.red
	maxRad = maxRad or S(42)
	local core = S(3)
	surface.SetDrawColor(col.r, col.g, col.b, 220)
	surface.DrawRect(cx - core, cy - core, core * 2, core * 2)

	for i = 0, 2 do
		local p = ((t or 0) + i * 0.33) % 1
		local rad = S(10) + p * maxRad
		local a = math.floor((1 - p) * 110)
		surface.SetDrawColor(col.r, col.g, col.b, a)
		surface.DrawOutlinedRect(cx - rad, cy - rad, rad * 2, rad * 2, 1)
	end
end

function LDUI.PaintSyncBadge(x, y, w, h, t, label)
	w = w or S(88)
	h = h or S(30)
	draw.RoundedBox(S(4), x, y, w, h, C.card)
	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(x, y, w, h, 1)
	surface.SetDrawColor(C.red)
	surface.DrawRect(x, y + S(6), S(2), h - S(12))
	draw.SimpleText(label or "AFK", "LD.Caption", x + S(10), y + h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	LDUI.PaintSyncDots(x + w - S(28), y + h * 0.5 - S(3), t, S(5))
end

-- Opt-in for non-LDUI.Frame panels that still want menu-idle treatment
LDUI._MenuIdleExtra = LDUI._MenuIdleExtra or setmetatable({}, { __mode = "k" })

function LDUI.RegisterMenuIdle(pnl, enable)
	if not IsValid(pnl) then return end
	if enable == false then
		LDUI._MenuIdleExtra[pnl] = nil
		pnl._lduiMenuIdle = false
		return
	end
	pnl._lduiMenuIdle = true
	LDUI._MenuIdleExtra[pnl] = true
end

--- Check a registered menu and its parents (Panel -> boolean).
local function isMenuIdleVisible(pnl)
	if not IsValid(pnl) or pnl._lduiMenuIdle == false then return false end
	while IsValid(pnl) do
		if not pnl:IsVisible() or pnl._closing then return false end
		pnl = pnl:GetParent()
	end
	return true
end

--- Find a visible, registered menu (-> boolean, Panel?).
function LDUI.HasMenuIdleOpen()
	if LDUI._LiveFrames then
		for fr in pairs(LDUI._LiveFrames) do
			if isMenuIdleVisible(fr) then
				return true, fr
			end
		end
	end
	if LDUI._MenuIdleExtra then
		for pnl in pairs(LDUI._MenuIdleExtra) do
			if isMenuIdleVisible(pnl) then
				return true, pnl
			end
			-- Hidden menus can be reopened; retain their registration until removal.
			if not IsValid(pnl) then LDUI._MenuIdleExtra[pnl] = nil end
		end
	end
	return false
end

--------------------------------------------------------------------
-- Toast (coin écran)
--------------------------------------------------------------------
LDUI._Toasts = LDUI._Toasts or {}

--- Découpe un texte en lignes pour un toast (wrap par mots).
-- @param text string
-- @param font string
-- @param maxW number largeur utile en px
-- @return table lignes
-- @return number hauteur d'une ligne
local function toastWrapLines(text, font, maxW)
	surface.SetFont(font)
	local _, lineH = surface.GetTextSize("Ay")
	text = tostring(text or "")
	if text == "" then return { "" }, lineH end
	if select(1, surface.GetTextSize(text)) <= maxW then
		return { text }, lineH
	end

	local lines = {}
	local cur = ""
	for word in string.gmatch(text, "%S+") do
		local candidate = (cur == "") and word or (cur .. " " .. word)
		if select(1, surface.GetTextSize(candidate)) <= maxW then
			cur = candidate
		else
			if cur ~= "" then lines[#lines + 1] = cur end
			-- Mot trop long: tronque (cas rare pour un toast)
			cur = LDUI.Truncate(word, font, maxW)
		end
	end
	if cur ~= "" then lines[#lines + 1] = cur end
	if #lines == 0 then lines[1] = text end
	return lines, lineH
end

function LDUI.Toast(text, kind, dur)
	kind = kind or "info"
	dur = dur or 2.8
	local col = C.info
	if kind == "ok" then col = C.ok
	elseif kind == "warn" then col = C.warn
	elseif kind == "err" then col = C.err end

	local padX = S(16)
	local padY = S(10)
	local toastW = S(320)
	local font = "LD.Body"
	local lines, lineH = toastWrapLines(text or "Toast", font, toastW - padX * 2)
	-- Cap à 4 lignes pour éviter un toast géant
	if #lines > 4 then
		local kept = {}
		for i = 1, 3 do kept[i] = lines[i] end
		kept[4] = LDUI.Truncate(lines[4] .. " …", font, toastW - padX * 2)
		lines = kept
	end
	local toastH = math.max(S(44), padY * 2 + #lines * lineH)

	local t = vgui.Create("DPanel")
	t:SetSize(toastW, toastH)
	t:SetMouseInputEnabled(false)
	t._lduiToast = true
	t._title = text or "Toast"
	t._life = dur
	t._col = col
	t._text = text or "Toast"
	t._lines = lines
	t._lineH = lineH
	t:SetAlpha(0)
	t:AlphaTo(255, 0.15, 0)

	local function layoutToasts()
		local y = S(24)
		for _, p in ipairs(LDUI._Toasts) do
			if IsValid(p) then
				p:SetPos(ScrW() - p:GetWide() - S(24), y)
				y = y + p:GetTall() + S(8)
			end
		end
	end

	t.Think = function(self)
		self._life = self._life - FrameTime()
		if self._life <= 0 and not self._fading then
			self._fading = true
			self:AlphaTo(0, 0.2, 0, function()
				if IsValid(self) then self:Remove() end
			end)
		end
		layoutToasts()
	end

	t.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(self._col)
		surface.DrawRect(0, S(8), S(3), h - S(16))
		local lh = self._lineH or S(16)
		local blockH = #self._lines * lh
		local y0 = (h - blockH) * 0.5
		for i, line in ipairs(self._lines) do
			draw.SimpleText(line, "LD.Body", padX, y0 + (i - 1) * lh + lh * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	t.OnRemove = function(self)
		for i = #LDUI._Toasts, 1, -1 do
			if LDUI._Toasts[i] == self then
				table.remove(LDUI._Toasts, i)
			end
		end
		layoutToasts()
	end

	table.insert(LDUI._Toasts, t)
	layoutToasts()
	return t
end


