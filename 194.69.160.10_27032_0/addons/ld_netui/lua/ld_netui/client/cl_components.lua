-- oink.industries
-- lua source: addons/ld_netui/lua/ld_netui/client/cl_components.lua
-- LDNet kit · components · A.R.O.S. · .cursor/DESIGN_NET.md
LDNet = LDNet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local Lerp, FrameTime = Lerp, FrameTime
local floor = math.floor
local max = math.max
local min = math.min

local function hoverStep(pnl, speed, target)
	pnl._hover = Lerp(FrameTime() * (speed or 14), pnl._hover or 0, target or 0)
end

-- Precomputed paints (no Color() in Paint)
local PC = {
	primaryIdle  = Color(72, 148, 148, 55),
	primaryDis   = Color(72, 148, 148, 22),
	closeHover   = Color(72, 148, 148, 40),
	secIdle      = Color(34, 40, 48, 255),
	secHover     = Color(42, 50, 60, 255),
	secDis       = Color(28, 33, 40, 255),
	ghostIdle    = Color(0, 0, 0, 0),
	ghostHover   = Color(220, 230, 240, 10),
	dangerIdle   = Color(194, 59, 59, 40),
	dangerHover  = Color(194, 59, 59, 70),
	toggleOn     = Color(72, 148, 148, 200),
	toggleOff    = Color(40, 46, 54, 255),
	knob         = Color(230, 232, 234, 255),
	track        = Color(16, 19, 24, 255),
	fillTeal     = Color(72, 148, 148, 220),
	chipTealBg   = Color(72, 148, 148, 28),
	chipOkBg     = Color(63, 158, 110, 28),
	chipWarnBg   = Color(212, 160, 23, 28),
	chipErrBg    = Color(194, 59, 59, 28),
	chipInfoBg   = Color(72, 148, 148, 28),
	chipMutedBg  = Color(100, 108, 118, 28),
	edgeTeal     = Color(72, 148, 148, 90),
	edgeMuted    = Color(48, 54, 62, 255),
}

local function paintRoundFill(r, w, h, fill, edge)
	draw.RoundedBox(r, 0, 0, w, h, edge or PC.edgeMuted)
	if w > 4 and h > 4 then
		draw.RoundedBox(max(1, r - 1), 1, 1, w - 2, h - 2, fill)
	end
end

local CHIP_BG = {
	teal = PC.chipTealBg,
	ok = PC.chipOkBg,
	warn = PC.chipWarnBg,
	err = PC.chipErrBg,
	danger = PC.chipErrBg,
	info = PC.chipInfoBg,
	muted = PC.chipMutedBg,
}

--------------------------------------------------------------------
-- Close button (teal soft hover)
--------------------------------------------------------------------
function LDNet.CloseButton(parent, onClick)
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
		local r = floor(math.min(w, h) * 0.5)
		if hv > 0.01 then
			draw.RoundedBox(r, 0, 0, w, h, PC.closeHover)
		else
			draw.RoundedBox(r, 0, 0, w, h, PC.edgeMuted)
			draw.RoundedBox(max(1, r - 1), 1, 1, w - 2, h - 2, C.panel)
		end

		local pad = floor(w * 0.30)
		local xa = floor(Lerp(hv, 150, 230))
		local cr = floor(Lerp(hv, 230, 96))
		local cg = floor(Lerp(hv, 232, 176))
		local cb = floor(Lerp(hv, 234, 176))
		surface.SetDrawColor(cr, cg, cb, xa)
		local thick = math.max(2, S(2))
		for t = 0, thick - 1 do
			surface.DrawLine(pad + t, pad, w - pad + t, h - pad)
			surface.DrawLine(w - pad - t, pad, pad - t, h - pad)
		end
		return true
	end

	btn.DoClick = function()
		LDNet.PlaySfx("click")
		if onClick then onClick() end
	end

	return btn
end

--------------------------------------------------------------------
-- Button: primary | secondary | ghost | danger
--------------------------------------------------------------------
function LDNet.Button(parent, label, variant, onClick)
	variant = variant or "secondary"
	local btn = vgui.Create("DButton", parent)
	btn:SetText("")
	btn:SetCursor("hand")
	if btn.SetPaintBackground then btn:SetPaintBackground(false) end
	if btn.SetPaintBackgroundEnabled then btn:SetPaintBackgroundEnabled(false) end
	btn.PaintBackground = function() end
	btn._label = label or "Bouton"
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
		local r = S(12)
		local font = self._font or "LDN.Subhead"
		local bg, border, fg

		if self._variant == "primary" then
			if disabled then
				paintRoundFill(r, w, h, PC.primaryDis, PC.edgeTeal)
				fg = C.disabled
			else
				paintRoundFill(r, w, h, PC.primaryIdle, PC.edgeTeal)
				fg = C.text
			end
		elseif self._variant == "danger" then
			bg = hv > 0.5 and PC.dangerHover or PC.dangerIdle
			paintRoundFill(r, w, h, bg, C.dangerSoft)
			fg = disabled and C.disabled or C.text
		elseif self._variant == "ghost" then
			bg = hv > 0.5 and PC.ghostHover or C.panel
			paintRoundFill(r, w, h, bg, PC.edgeMuted)
			fg = disabled and C.disabled or C.text
		else
			bg = disabled and PC.secDis or (hv > 0.5 and PC.secHover or PC.secIdle)
			paintRoundFill(r, w, h, bg, PC.edgeMuted)
			fg = disabled and C.disabled or C.text
		end

		draw.SimpleText(self._label, font, w * 0.5, h * 0.5, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end

	btn.DoClick = function(self)
		if not self:IsEnabled() then return end
		LDNet.PlaySfx("click")
		if onClick then onClick(self) end
	end

	return btn
end

--------------------------------------------------------------------
-- Card
--------------------------------------------------------------------
function LDNet.Card(parent)
	local card = vgui.Create("DPanel", parent)
	card._hover = 0

	card.Think = function(self)
		hoverStep(self, 12, self:IsHovered() and 1 or 0)
	end

	card.Paint = function(self, w, h)
		LDNet.PaintCard(0, 0, w, h, S(14))
		if self._hover > 0.01 then
			draw.RoundedBox(S(14), 0, 0, w, h, C.hover)
		end
	end

	return card
end

--------------------------------------------------------------------
-- Text entry
--------------------------------------------------------------------
function LDNet.Input(parent, placeholder)
	local wrap = vgui.Create("DPanel", parent)
	if wrap.SetPaintBackground then wrap:SetPaintBackground(false) end
	if wrap.SetPaintBackgroundEnabled then wrap:SetPaintBackgroundEnabled(false) end
	wrap.PaintBackground = function() end
	wrap._focused = false

	wrap.Paint = function(self, w, h)
		local r = S(10)
		local edge = self._focused and PC.edgeTeal or PC.edgeMuted
		paintRoundFill(r, w, h, C.inset, edge)
		return true
	end

	local entry = vgui.Create("DTextEntry", wrap)
	entry:Dock(FILL)
	entry:DockMargin(S(10), S(6), S(10), S(6))
	entry:SetFont("LDN.Body")
	entry:SetTextColor(C.text)
	entry:SetCursorColor(C.tealBright)
	entry:SetHighlightColor(C.tealSoft)
	entry:SetPlaceholderText(placeholder or "")
	entry:SetPlaceholderColor(C.dim)
	entry:SetDrawBackground(false)
	if entry.SetPaintBackground then entry:SetPaintBackground(false) end
	if entry.SetPaintBackgroundEnabled then entry:SetPaintBackgroundEnabled(false) end
	entry.PaintBackground = function() end
	entry:SetDrawLanguageID(false)
	-- Coupe le menu Derma "Language / Couper / Coller" au clic droit
	entry.OpenMenu = function() end
	entry.DoRightClick = function() end

	entry.OnGetFocus = function() wrap._focused = true end
	entry.OnLoseFocus = function() wrap._focused = false end

	wrap.Entry = entry
	return wrap
end

--------------------------------------------------------------------
-- List row
--------------------------------------------------------------------
function LDNet.ListRow(parent, title, subtitle, onSelect, opts)
	opts = opts or {}
	local clickSound = opts.clickSound
	if clickSound == nil then clickSound = "click" end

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
		local r = S(10)
		if self._selected then
			draw.RoundedBox(r, 0, 0, w, h, C.tealSoft)
			surface.SetDrawColor(C.teal)
			surface.DrawRect(S(4), S(8), S(3), h - S(16))
		elseif self._hover > 0.01 then
			surface.SetDrawColor(220, 230, 240, floor(10 * self._hover))
			draw.RoundedBox(r, 0, 0, w, h, C.hover)
		end

		local pad = S(16) + (self._selected and S(4) or 0)
		draw.SimpleText(self._title, "LDN.Body", pad, h * 0.38, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if self._subtitle and self._subtitle ~= "" then
			draw.SimpleText(self._subtitle, "LDN.Caption", pad, h * 0.68, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		return true
	end

	row.DoClick = function(self)
		if clickSound and clickSound ~= "" then
			LDNet.PlaySfx(clickSound)
		end
		if onSelect then onSelect(self) end
	end

	return row
end

--------------------------------------------------------------------
-- Scrollbar
--------------------------------------------------------------------
--[[
killBg — coupe le fond Derma si les methodes existent (pas toujours sur DScrollPanel).
@param pnl Panel
]]
local function killBg(pnl)
	if not IsValid(pnl) then return end
	if pnl.SetPaintBackground then pnl:SetPaintBackground(false) end
	if pnl.SetPaintBackgroundEnabled then pnl:SetPaintBackgroundEnabled(false) end
	pnl.PaintBackground = function() end
end

function LDNet.StyleScroll(scroll)
	killBg(scroll)
	scroll.Paint = scroll.Paint or function() return true end
	local canvas = scroll.GetCanvas and scroll:GetCanvas()
	if IsValid(canvas) then
		killBg(canvas)
		canvas.Paint = function() return true end
	end

	local bar = scroll:GetVBar()
	bar:SetWide(S(5))
	bar:SetHideButtons(true)
	killBg(bar)

	bar.Paint = function(_, w, h)
		surface.SetDrawColor(C.white10)
		surface.DrawRect(w - S(4), 0, S(4), h)
		return true
	end

	bar.btnGrip.Paint = function(_, w, h)
		draw.RoundedBox(S(2), w - S(4), 0, S(4), h, C.thumb)
		return true
	end

	bar.btnUp.Paint = function() return true end
	bar.btnDown.Paint = function() return true end
end

--------------------------------------------------------------------
-- Chip
--------------------------------------------------------------------
function LDNet.Chip(parent, text, col, bgKey)
	local chip = vgui.Create("DPanel", parent)
	chip._text = text
	chip._col = col or C.teal
	chip._bg = CHIP_BG[bgKey or "teal"] or PC.chipTealBg

	chip.Paint = function(self, w, h)
		local r = floor(h * 0.5)
		draw.RoundedBox(r, 0, 0, w, h, self._bg)
		draw.SimpleText(self._text, "LDN.Caption", w * 0.5, h * 0.5, self._col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	return chip
end

--------------------------------------------------------------------
-- Tab bar (teal underline)
--------------------------------------------------------------------
function LDNet.TabBar(parent, tabs, onChange)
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
			surface.SetDrawColor(C.teal)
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
			draw.SimpleText(self._name, "LDN.Subhead", w * 0.5, h * 0.5 - S(1), fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return true
		end

		t.DoClick = function(self)
			bar._active = self._index
			syncUnderline()
			LDNet.PlaySfx("click")
			if onChange then onChange(self._index, self._name) end
		end

		surface.SetFont("LDN.Subhead")
		local tw = surface.GetTextSize(name)
		t:SetWide(tw + S(28))
		bar._tabs[i] = t
	end

	bar.PerformLayout = function()
		syncUnderline()
	end

	bar.SetActive = function(self, idx)
		self._active = idx
		syncUnderline()
	end

	return bar
end

--------------------------------------------------------------------
-- Rail (left nav with labels)
--------------------------------------------------------------------
--[[
Rail gauche optionnel.
@param parent Panel
@param items table { {id, label, hint?, default?}, {section="..."}, ... }
@param onSelect function(id, label)
@return Panel
]]
function LDNet.Rail(parent, items, onSelect)
	local wrap = vgui.Create("DPanel", parent)
	wrap._active = nil
	wrap._rows = {}

	wrap.Paint = function(self, w, h)
		draw.RoundedBox(S(12), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.sep)
		surface.DrawRect(w - 1, S(12), 1, max(0, h - S(24)))
	end

	local scroll = vgui.Create("DScrollPanel", wrap)
	scroll:Dock(FILL)
	scroll:DockMargin(S(10), S(12), S(10), S(12))
	LDNet.StyleScroll(scroll)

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
			sec:DockMargin(S(8), S(12), S(6), S(4))
			sec:SetTall(S(18))
			sec.Paint = function(_, w, h)
				draw.SimpleText(it.section, "LDN.CaptionB", 0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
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
			row._selected = false
			row._hover = 0
			wrap._rows[#wrap._rows + 1] = row

			row.Think = function(self)
				hoverStep(self, 14, self:IsHovered() and 1 or 0)
			end

			row.Paint = function(self, w, h)
				local hv = self._hover
				local r = S(10)
				if self._selected then
					draw.RoundedBox(r, 0, 0, w, h, C.tealSoft)
					surface.SetDrawColor(C.teal)
					surface.DrawRect(S(3), S(8), S(3), h - S(16))
				elseif hv > 0.01 then
					draw.RoundedBox(r, 0, 0, w, h, C.hover)
				end

				local tx = S(14)
				draw.SimpleText(self._label, "LDN.Body", tx, self._hint and h * 0.36 or h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if self._hint then
					draw.SimpleText(self._hint, "LDN.Caption", tx, h * 0.68, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				return true
			end

			row.DoClick = function(self)
				LDNet.PlaySfx("click")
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
-- Toggle
--------------------------------------------------------------------
function LDNet.Toggle(parent, label, defaultOn, onChange)
	local row = vgui.Create("DButton", parent)
	row:SetText("")
	row._on = defaultOn and true or false
	row._knob = row._on and 1 or 0
	row._label = label or "Toggle"

	row.Think = function(self)
		self._knob = Lerp(FrameTime() * 14, self._knob, self._on and 1 or 0)
	end

	row.Paint = function(self, w, h)
		draw.SimpleText(self._label, "LDN.Body", 0, h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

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
		LDNet.PlaySfx("click")
		if onChange then onChange(self._on) end
	end

	return row
end

--------------------------------------------------------------------
-- Progress
--------------------------------------------------------------------
function LDNet.Progress(parent, label, value, fillCol)
	local bar = vgui.Create("DPanel", parent)
	bar._label = label or "Progression"
	bar._value = math.Clamp(value or 0.45, 0, 1)
	bar._display = bar._value
	bar._fill = fillCol or PC.fillTeal

	bar.Think = function(self)
		self._display = Lerp(FrameTime() * 6, self._display, self._value)
	end

	bar.SetValue = function(self, v)
		self._value = math.Clamp(v, 0, 1)
	end

	bar.Paint = function(self, w, h)
		local right = math.floor(self._display * 100) .. "%"
		draw.SimpleText(self._label, "LDN.Caption", 0, S(2), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(right, "LDN.Caption", w, S(2), C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		local th = S(8)
		local ty = S(18)
		draw.RoundedBox(S(6), 0, ty, w, th, PC.track)
		local fw = w * self._display
		if fw > 0.5 then
			draw.RoundedBox(S(6), 0, ty, math.max(S(2), fw), th, self._fill)
		end
	end

	return bar
end

--------------------------------------------------------------------
-- Footer badge
--------------------------------------------------------------------
function LDNet.FooterBadge(parent, text)
	local badge = vgui.Create("DPanel", parent)
	badge._text = text or ""
	badge.Paint = function(self, w, h)
		local label = self._text
		local accent = self._accent or C.teal
		surface.SetFont("LDN.CaptionB")
		local tw = surface.GetTextSize(label)
		local bw, bh = tw + S(18), S(18)
		local bx, by = 0, floor((h - bh) * 0.5)
		draw.RoundedBox(floor(bh * 0.5), bx, by, bw, bh, C.inset)
		surface.SetDrawColor(accent)
		surface.DrawRect(bx + S(2), by + S(4), S(2), bh - S(8))
		draw.SimpleText(label, "LDN.CaptionB", bx + S(10), by + bh * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	badge.SetText = function(self, t)
		self._text = t or ""
		surface.SetFont("LDN.CaptionB")
		local tw = surface.GetTextSize(self._text)
		self:SetWide(tw + S(18))
	end
	badge:SetText(text or "")
	return badge
end

--------------------------------------------------------------------
-- Confirm modal
--------------------------------------------------------------------
function LDNet.Confirm(parent, title, body, onYes, onNo, yesLabel)
	local scrim = vgui.Create("DPanel", parent)
	scrim:Dock(FILL)
	scrim:SetZPos(200)
	scrim.Paint = function(_, w, h)
		surface.SetDrawColor(C.scrim)
		surface.DrawRect(0, 0, w, h)
	end
	LDNet.PlaySfx("appear", 0.32)

	local box = vgui.Create("DPanel", scrim)
	box:SetSize(S(420), S(210))
	box.PerformLayout = function(self)
		local pw, ph = scrim:GetSize()
		self:SetPos((pw - self:GetWide()) * 0.5, (ph - self:GetTall()) * 0.5)
	end
	box.Paint = function(_, w, h)
		LDNet.PaintCard(0, 0, w, h, S(16))
		surface.SetDrawColor(C.teal)
		surface.DrawRect(S(16), S(14), S(28), S(3))
		draw.SimpleText(title or "Confirmer", "LDN.Headline", S(20), S(28), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.DrawText(body or "", "LDN.Body", S(20), S(64), C.muted, TEXT_ALIGN_LEFT)
	end

	local actions = vgui.Create("DPanel", box)
	actions:Dock(BOTTOM)
	actions:SetTall(S(48))
	actions:DockMargin(S(16), 0, S(16), S(12))
	actions.Paint = function() end

	local no = LDNet.Button(actions, "Annuler", "secondary", function()
		scrim:Remove()
		if onNo then onNo() end
	end)
	no:Dock(RIGHT)
	no:SetWide(S(110))

	local yes = LDNet.Button(actions, yesLabel or "Confirmer", "primary", function()
		LDNet.PlaySfx("validate", 0.4)
		scrim:Remove()
		if onYes then onYes() end
	end)
	yes:Dock(RIGHT)
	yes:SetWide(S(120))
	yes:DockMargin(0, 0, S(8), 0)

	return scrim
end

--------------------------------------------------------------------
-- Toast
--------------------------------------------------------------------
LDNet._Toasts = LDNet._Toasts or {}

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
			cur = LDNet.Truncate(word, font, maxW)
		end
	end
	if cur ~= "" then lines[#lines + 1] = cur end
	if #lines == 0 then lines[1] = text end
	return lines, lineH
end

--[[
Toast coin ecran.
@param text string
@param kind string? "info"|"ok"|"warn"|"err"
@param dur number?
]]
function LDNet.Toast(text, kind, dur)
	kind = kind or "info"
	dur = dur or 2.8
	local col = C.info
	if kind == "ok" then col = C.ok
	elseif kind == "warn" then col = C.warn
	elseif kind == "err" then col = C.err end

	local padX = S(16)
	local padY = S(10)
	local toastW = S(320)
	local font = "LDN.Body"
	local lines, lineH = toastWrapLines(text or "Toast", font, toastW - padX * 2)
	if #lines > 4 then
		local kept = {}
		for i = 1, 3 do kept[i] = lines[i] end
		kept[4] = LDNet.Truncate(lines[4] .. " …", font, toastW - padX * 2)
		lines = kept
	end
	local toastH = math.max(S(44), padY * 2 + #lines * lineH)

	local toast = vgui.Create("DPanel")
	toast:SetSize(toastW, toastH)
	toast:SetDrawOnTop(true)
	toast:SetMouseInputEnabled(false)
	toast._life = dur
	toast._lines = lines
	toast._col = col
	-- Nouvel element a l'ecran
	if kind == "ok" then
		LDNet.PlaySfx("validate", 0.28)
	else
		LDNet.PlaySfx("appear", 0.28)
	end
	toast:SetAlpha(0)
	toast:AlphaTo(255, 0.12, 0)

	local stack = 0
	for _, t in ipairs(LDNet._Toasts) do
		if IsValid(t) then stack = stack + t:GetTall() + S(8) end
	end
	toast:SetPos(ScrW() - toastW - S(24), S(24) + stack)
	LDNet._Toasts[#LDNet._Toasts + 1] = toast

	toast.Paint = function(self, w, h)
		draw.RoundedBox(S(14), 0, 0, w, h, C.card)
		surface.SetDrawColor(self._col)
		surface.DrawRect(S(2), S(10), S(3), h - S(20))
		local y = padY
		for _, line in ipairs(self._lines) do
			draw.SimpleText(line, font, padX + S(4), y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			y = y + lineH
		end
	end

	toast.Think = function(self)
		self._life = self._life - FrameTime()
		if self._life <= 0 and not self._fading then
			self._fading = true
			self:AlphaTo(0, 0.15, 0, function()
				if IsValid(self) then self:Remove() end
			end)
		end
	end

	toast.OnRemove = function(self)
		for i = #LDNet._Toasts, 1, -1 do
			if LDNet._Toasts[i] == self then
				table.remove(LDNet._Toasts, i)
			end
		end
	end

	return toast
end

--------------------------------------------------------------------
-- Auth gate (boot login : username prefill + MDP auto)
--------------------------------------------------------------------

--[[
Nom agent par defaut pour le champ username.
@return string
]]
local function defaultAgentId()
	local ply = LocalPlayer()
	if not IsValid(ply) then return "AGENT.LOCAL" end
	local nick = ply:Nick() or "agent"
	nick = string.gsub(nick, "%s+", ".")
	nick = string.upper(string.sub(nick, 1, 18))
	local sid = ply:SteamID64() or ""
	local tail = string.sub(sid, -4)
	if tail ~= "" then
		return nick .. "." .. tail
	end
	return nick
end

--[[
LDNet.AuthGate — overlay login : username deja rempli, MDP tape vite, puis onDone.
@param parent Panel
@param opts table?
@param onDone function?
@return Panel overlay
]]
function LDNet.AuthGate(parent, opts, onDone)
	opts = opts or {}
	LDNet.CreateFonts()

	local username = opts.username or defaultAgentId()
	local secret = opts.password or "AROS-SECURE"
	local charDelay = opts.charDelay or 0.045
	local hold = opts.hold or 0.18
	local fade = opts.fade or 0.2

	local overlay = vgui.Create("DPanel", parent)
	overlay:Dock(FILL)
	overlay:SetZPos(200)
	overlay:SetMouseInputEnabled(true)
	overlay:SetKeyboardInputEnabled(true)
	overlay._phase = "type"
	overlay._typed = 0

	local scrim = Color(C.screen.r, C.screen.g, C.screen.b, 245)
	overlay.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, scrim)
	end

	local cardW = S(420)
	local cardH = S(280)
	local card = vgui.Create("DPanel", overlay)
	card:SetSize(cardW, cardH)
	card.Paint = function(_, w, h)
		LDNet.PaintCard(0, 0, w, h, S(16))
		draw.SimpleText(LDNet.Brand.wordmark, "LDN.Subhead", S(28), S(22), C.tealBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Session agent", "LDN.Caption", S(28), S(44), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	card.PerformLayout = function(self)
		local pw, ph = overlay:GetWide(), overlay:GetTall()
		self:SetPos(floor((pw - cardW) * 0.5), floor((ph - cardH) * 0.42))
	end

	local function fieldLabel(parentPnl, text, y)
		local lab = vgui.Create("DPanel", parentPnl)
		lab:SetPos(S(28), y)
		lab:SetSize(cardW - S(56), S(16))
		lab.Paint = function()
			draw.SimpleText(text, "LDN.CaptionB", 0, 0, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	fieldLabel(card, "IDENTIFIANT", S(72))
	local userWrap = LDNet.Input(card, "")
	userWrap:SetPos(S(28), S(90))
	userWrap:SetSize(cardW - S(56), S(40))
	userWrap.Entry:SetText(username)
	userWrap.Entry:SetEditable(false)
	userWrap.Entry:SetCursorColor(Color(0, 0, 0, 0))

	fieldLabel(card, "MOT DE PASSE", S(142))
	local passWrap = LDNet.Input(card, "")
	passWrap:SetPos(S(28), S(160))
	passWrap:SetSize(cardW - S(56), S(40))
	passWrap.Entry:SetEditable(false)
	passWrap.Entry:SetCursorColor(Color(0, 0, 0, 0))

	local status = vgui.Create("DPanel", card)
	status:SetPos(S(28), S(218))
	status:SetSize(cardW - S(56), S(36))
	status._msg = "Connexion securisee..."
	status._ok = false
	status.Paint = function(self, w, h)
		local col = self._ok and C.ok or C.dim
		draw.SimpleText(self._msg, "LDN.Mono", 0, h * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if not self._ok then
			local pulse = 0.5 + 0.5 * math.sin(CurTime() * 8)
			surface.SetDrawColor(C.teal.r, C.teal.g, C.teal.b, floor(80 + pulse * 100))
			surface.DrawRect(w - S(10), floor(h * 0.5) - S(4), S(8), S(8))
		end
	end

	local timerId = "LDNet.AuthGate." .. tostring(overlay)

	local function finishOk()
		if not IsValid(overlay) or overlay._phase == "done" then return end
		overlay._phase = "ok"
		status._ok = true
		status._msg = "Acces accorde"
		LDNet.PlaySfx("validate", 0.22)

		timer.Simple(hold, function()
			if not IsValid(overlay) then return end
			overlay._phase = "done"
			overlay:SetMouseInputEnabled(false)
			overlay:AlphaTo(0, fade, 0, function()
				if IsValid(overlay) then overlay:Remove() end
				if onDone then onDone() end
			end)
		end)
	end

	local function typeNext()
		if not IsValid(overlay) or not IsValid(passWrap) then
			timer.Remove(timerId)
			return
		end
		overlay._typed = overlay._typed + 1
		local n = min(overlay._typed, #secret)
		passWrap.Entry:SetText(string.rep("*", n))
		if n < #secret then
			LDNet.PlaySfx("click", 0.06)
		else
			timer.Remove(timerId)
			status._msg = "Verification..."
			timer.Simple(0.12, finishOk)
		end
	end

	LDNet.PlaySfx("appear", 0.3)
	overlay:SetAlpha(0)
	overlay:AlphaTo(255, 0.12, 0, function()
		if not IsValid(overlay) then return end
		timer.Create(timerId, charDelay, #secret, typeNext)
	end)

	overlay.OnRemove = function()
		timer.Remove(timerId)
	end

	overlay:InvalidateLayout(true)
	return overlay
end

