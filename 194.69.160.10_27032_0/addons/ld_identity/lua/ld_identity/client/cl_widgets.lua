-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_widgets.lua
-- LD_Identity · custom painted inputs / buttons (no LDUI)
LD_Identity = LD_Identity or {}

local T = LD_Identity.Theme
local S = function(v) return LD_Identity.S(v) end

--[[ TextField(parent, opts) — painted DTextEntry.
	opts: placeholder, value, numeric, onChange, font
	@return panel
]]
function LD_Identity.TextField(parent, opts)
	opts = opts or {}
	LD_Identity.EnsureFonts()

	local wrap = vgui.Create("DPanel", parent)
	wrap:SetTall(S(36))
	wrap:SetMouseInputEnabled(true)
	wrap:SetKeyboardInputEnabled(true)
	wrap.Paint = function(self, w, h)
		draw.RoundedBox(S(3), 0, 0, w, h, opts.bg or T.InputBg)
		LD_Identity.DrawOutlined(0, 0, w, h, opts.border or T.InputBorder, 1)
	end

	local entry = vgui.Create("DTextEntry", wrap)
	entry:Dock(FILL)
	entry:DockMargin(S(8), S(4), S(8), S(4))
	entry:SetFont(opts.font or "LD_Identity.Mono")
	entry:SetText(tostring(opts.value or ""))
	entry:SetDrawLanguageID(false)
	entry:SetUpdateOnType(true)
	entry:SetPaintBackground(false)
	entry:SetEditable(true)
	entry:SetEnabled(true)
	entry:SetMouseInputEnabled(true)
	entry:SetKeyboardInputEnabled(true)
	entry:SetTextColor(opts.ink or T.Ink)
	entry:SetCursorColor(opts.ink or T.Ink)
	entry:SetHighlightColor(Color(180, 160, 100, 120))
	entry:SetAllowNonAsciiCharacters(false)
	if opts.numeric then
		entry:SetNumeric(true)
	end
	if opts.maxLength then
		entry:SetMaximumCharCount(opts.maxLength)
	end
	if opts.placeholder then
		entry:SetPlaceholderText(opts.placeholder)
	end
	if isfunction(opts.onChange) then
		entry.OnValueChange = function(_, val)
			opts.onChange(val)
		end
		entry.OnChange = function(self)
			opts.onChange(self:GetValue())
		end
	end

	-- Clicking the chrome focuses the entry (Derma sometimes eats the hit)
	wrap.OnMousePressed = function()
		if entry:IsEnabled() then
			entry:RequestFocus()
			entry:SelectAllText()
		end
	end

	wrap.Entry = entry
	function wrap:GetValue()
		return entry:GetValue()
	end
	function wrap:SetValue(v)
		entry:SetText(tostring(v or ""))
	end
	function wrap:RequestFocus()
		entry:SetEditable(true)
		entry:SetEnabled(true)
		entry:SetMouseInputEnabled(true)
		entry:SetKeyboardInputEnabled(true)
		entry:RequestFocus()
		entry:SelectAllText()
	end

	return wrap
end

--[[ Button(parent, label, opts) — painted action button.
	opts: onClick, enabled, variant ("primary"|"ghost"|"danger")
	@return panel
]]
function LD_Identity.Button(parent, label, opts)
	opts = opts or {}
	LD_Identity.EnsureFonts()

	local btn = vgui.Create("DButton", parent)
	btn:SetText("")
	btn:SetTall(S(36))
	btn._label = tostring(label or "OK")
	btn._hover = 0
	btn._enabled = opts.enabled ~= false
	btn._variant = opts.variant or "primary"

	btn.Paint = function(self, w, h)
		local enabled = self._enabled
		local hover = self._hover
		local bg, fg
		if self._variant == "ghost" then
			bg = Color(0, 0, 0, math.floor(20 + 40 * hover))
			fg = enabled and (opts.ink or T.Ink) or T.InkMuted
			draw.RoundedBox(S(3), 0, 0, w, h, bg)
			LD_Identity.DrawOutlined(0, 0, w, h, opts.border or T.InputBorder, 1)
		elseif self._variant == "danger" then
			local base = T.RedStamp
			bg = Color(base.r, base.g, base.b, enabled and math.floor(200 + 40 * hover) or 100)
			fg = T.BtnText
			draw.RoundedBox(S(3), 0, 0, w, h, bg)
		else
			local base = opts.bg or T.Btn
			local hv = opts.bgHover or T.BtnHover
			local r = Lerp(hover, base.r, hv.r)
			local g = Lerp(hover, base.g, hv.g)
			local b = Lerp(hover, base.b, hv.b)
			bg = Color(r, g, b, enabled and 255 or 120)
			fg = T.BtnText
			draw.RoundedBox(S(3), 0, 0, w, h, bg)
		end
		draw.SimpleText(self._label, "LD_Identity.Btn", w * 0.5, h * 0.5, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	btn.Think = function(self)
		local target = (self:IsHovered() and self._enabled) and 1 or 0
		self._hover = Lerp(FrameTime() * 14, self._hover, target)
	end

	btn.DoClick = function(self)
		if not self._enabled then return end
		if isfunction(opts.onClick) then opts.onClick(self) end
	end

	function btn:SetEnabledState(on)
		self._enabled = on and true or false
		self:SetCursor(on and "hand" or "arrow")
	end

	function btn:SetLabel(t)
		self._label = tostring(t or "")
	end

	btn:SetEnabledState(btn._enabled)
	return btn
end

