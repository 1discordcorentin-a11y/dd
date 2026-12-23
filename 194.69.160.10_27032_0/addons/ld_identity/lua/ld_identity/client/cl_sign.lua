-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_sign.lua
-- LD_Identity · mouse signature pad
LD_Identity = LD_Identity or {}

local T = LD_Identity.Theme
local S = function(v) return LD_Identity.S(v) end

--[[ SignaturePad(parent, opts)
	opts: ink Color, lineWidth
	Methods: HasInk(), Clear(), GetStrokeCount()
	@return panel
]]
function LD_Identity.SignaturePad(parent, opts)
	opts = opts or {}
	LD_Identity.EnsureFonts()

	local pad = vgui.Create("DPanel", parent)
	pad:SetTall(S(110))
	pad._strokes = {} -- { {x,y}, ... } segments as polylines
	pad._current = nil
	pad._drawing = false
	pad._ink = opts.ink or Color(20, 24, 40)
	pad._lineW = opts.lineWidth or 2
	pad._onChange = opts.onChange
	local background = opts.background or Color(255, 255, 255, 160)
	local guide = opts.digital and pad._ink or T.InkMuted

	pad.Paint = function(self, w, h)
		draw.RoundedBox(S(2), 0, 0, w, h, background)
		LD_Identity.DrawOutlined(0, 0, w, h, T.InputBorder, 1)
		-- Signature line
		surface.SetDrawColor(guide)
		surface.DrawLine(S(12), h - S(18), w - S(12), h - S(18))
		draw.SimpleText(opts.digital and ">_" or "x", "LD_Identity.Small", S(14), h - S(20), guide, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		surface.SetDrawColor(self._ink)
		for _, stroke in ipairs(self._strokes) do
			for i = 2, #stroke do
				local a, b = stroke[i - 1], stroke[i]
				surface.DrawLine(a.x, a.y, b.x, b.y)
				-- thicken slightly
				if self._lineW > 1 then
					surface.DrawLine(a.x, a.y + 1, b.x, b.y + 1)
				end
			end
		end
		if self._current and #self._current > 1 then
			for i = 2, #self._current do
				local a, b = self._current[i - 1], self._current[i]
				surface.DrawLine(a.x, a.y, b.x, b.y)
				if self._lineW > 1 then
					surface.DrawLine(a.x, a.y + 1, b.x, b.y + 1)
				end
			end
		end

		if not self:HasInk() then
			draw.SimpleText(opts.digital and "Tracez votre empreinte numérique" or "Signez ici avec la souris", "LD_Identity.Small", w * 0.5, h * 0.4, guide, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	pad.OnMousePressed = function(self, mc)
		if mc ~= MOUSE_LEFT then return end
		self._drawing = true
		self:MouseCapture(true)
		local mx, my = self:CursorPos()
		self._current = { { x = mx, y = my } }
	end

	pad.OnMouseReleased = function(self, mc)
		if mc ~= MOUSE_LEFT then return end
		self._drawing = false
		self:MouseCapture(false)
		if self._current and #self._current > 1 then
			self._strokes[#self._strokes + 1] = self._current
		end
		self._current = nil
		if isfunction(self._onChange) then self._onChange(self) end
	end

	pad.OnCursorMoved = function(self, x, y)
		if not self._drawing or not self._current then return end
		local last = self._current[#self._current]
		if not last or (math.abs(last.x - x) + math.abs(last.y - y)) >= 2 then
			self._current[#self._current + 1] = { x = x, y = y }
		end
	end

	function pad:HasInk()
		if self._current and #self._current > 3 then return true end
		for _, s in ipairs(self._strokes) do
			if #s > 3 then return true end
		end
		return false
	end

	function pad:GetStrokeCount()
		return #self._strokes
	end

	function pad:Clear()
		self._strokes = {}
		self._current = nil
		self._drawing = false
		if isfunction(self._onChange) then self._onChange(self) end
	end

	return pad
end

