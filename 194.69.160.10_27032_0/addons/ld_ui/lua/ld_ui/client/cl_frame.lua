-- oink.industries
-- lua source: addons/ld_ui/lua/ld_ui/client/cl_frame.lua
-- LDUI kit · Frame shell · LockDown · .cursor/DESIGN.md
-- LDUI.Frame(opts) — EditablePanel + blur/glass + header/close + open anim
LDUI = LDUI or {}

local S = function(v) return LDUI.S(v) end
local C = LDUI.C
local Lerp, FrameTime = Lerp, FrameTime
local floor = math.floor

--[[
opts:
  title, overline          string
  dept                     "admin"|"logistique"|"secu"|"recherche"|nil  (bande couleur)
  accent                   Color?  overrides dept stripe (ex: C.staffAccent en éditeur)
  wFrac, hFrac             default 0.55 / 0.62
  minW, minH, maxW, maxH   unscaled @1080 (passed through S)
  draggable                bool (header drag)
  dragHandle               bool (bevel grip) default false
  showClose                bool default true
  onClose                  function
  footerH                  number? unscaled, 0 = no footer
  noOpenAnim               bool
  menuIdle                 bool  default true — watch idle + sync overlay (ld_menu_idle)
  bevel                    bool  HG+BD silhouette via PaintBevel (vs rounded glass)
  bevelCut                 number? unscaled cut @1080 (default 14)
  noSheen                  bool  skip top glass gradient (terminal / matte shells)
returns frame with: ._header ._content ._footer  methods: Close() SetAccent(col) SetOverline/SetTitle
]]

local function resolveAccent(opts)
	if opts.accent then return opts.accent end
	if opts.dept and C.dept[opts.dept] then return C.dept[opts.dept] end
	return C.red
end

function LDUI.CloseFrame(fr)
	if not IsValid(fr) or fr._closing then return end
	fr._closing = true
	fr._opening = false
	fr._closeT = 0
	-- Couper input immédiatement (évite Popup mouse=Y pendant le fade / si Remove stall)
	if fr.SetMouseInputEnabled then fr:SetMouseInputEnabled(false) end
	if fr.SetKeyboardInputEnabled then fr:SetKeyboardInputEnabled(false) end
	local startW, startH = fr:GetWide(), fr:GetTall()
	local startX, startY = fr:GetPos()
	local endW = floor(startW * 0.96)
	local endH = floor(startH * 0.96)
	local endY = startY + S(12)

	-- DModelPanel ignore l'alpha : masquer avant le fade
	local function hideModels(pnl)
		if not IsValid(pnl) then return end
		if pnl.ClassName == "DModelPanel" then
			pnl:SetVisible(false)
			if pnl.SetModel then pnl:SetModel("") end
		end
		for _, ch in ipairs(pnl:GetChildren()) do
			hideModels(ch)
		end
	end
	hideModels(fr)

	if IsValid(fr._content) then fr._content:AlphaTo(0, 0.06, 0) end
	if IsValid(fr._header) then fr._header:AlphaTo(0, 0.06, 0) end
	if IsValid(fr._footer) then fr._footer:AlphaTo(0, 0.05, 0) end

	fr.Think = function(self)
		if not self._closing then return end
		self._closeT = math.min(1, self._closeT + FrameTime() / 0.12)
		local e = LDUI.EaseInCubic(self._closeT)
		local w = floor(Lerp(e, startW, endW))
		local h = floor(Lerp(e, startH, endH))
		local x = startX + floor((startW - w) * 0.5)
		local y = floor(Lerp(e, startY, endY))
		self:SetSize(w, h)
		self:SetPos(x, y)
		self:SetAlpha(floor(Lerp(e, 255, 0)))
		self._deptWipe = 1 - e
		if self._closeT >= 1 then
			self._closing = false
			if IsValid(self) then self:Remove() end
		end
	end
end

function LDUI.Frame(opts)
	opts = opts or {}
	LDUI.CreateFonts()

	local wFrac = opts.wFrac or 0.55
	local hFrac = opts.hFrac or 0.62
	local minW = S(opts.minW or 720)
	local minH = S(opts.minH or 480)
	local maxW = S(opts.maxW or 1400)
	local maxH = S(opts.maxH or 1000)

	local fw = math.Clamp(floor(ScrW() * wFrac), minW, maxW)
	local fh = math.Clamp(floor(ScrH() * hFrac), minH, maxH)
	local yBias = S(opts.yBias or 0) -- négatif = remonte le menu
	local endX = floor((ScrW() - fw) * 0.5)
	local endY = math.Clamp(floor((ScrH() - fh) * 0.5) + yBias, S(8), math.max(S(8), ScrH() - fh - S(8)))

	local startW = floor(fw * 0.97)
	local startH = floor(fh * 0.97)
	local startY = endY + S(14)

	local fr = vgui.Create("EditablePanel")
	fr:SetSize(opts.noOpenAnim and fw or startW, opts.noOpenAnim and fh or startH)
	fr:SetPos(floor((ScrW() - fr:GetWide()) * 0.5), opts.noOpenAnim and endY or startY)
	fr:MakePopup()
	fr:SetKeyboardInputEnabled(true)
	fr._lduiFrame = true
	-- Menu idle (watch pose + sync overlay): default on; opts.menuIdle = false to opt out
	fr._lduiMenuIdle = opts.menuIdle ~= false
	fr._opening = not opts.noOpenAnim
	fr._openT = opts.noOpenAnim and 1 or 0
	fr._deptWipe = opts.noOpenAnim and 1 or 0
	fr._opts = opts
	fr._accent = resolveAccent(opts)
	fr._title = opts.title or "LOCKDOWN"
	fr._overline = opts.overline or "CLEARANCE // …"

	LDUI._LiveFrames = LDUI._LiveFrames or setmetatable({}, { __mode = "k" })
	LDUI._LiveFrames[fr] = true
	hook.Run("LDUI.FrameCreated", fr)

	if not opts.noOpenAnim then
		fr:SetAlpha(0)
	end

	local glassR = S(8)
	local deptBarH = S(3)
	local useBevel = opts.bevel == true
	local bevelCutU = opts.bevelCut or 14

	fr.Paint = function(self, w, h)
		-- Charte: 1 blur racine (pas multi-blur)
		local layers = 1
		local wipe = self._deptWipe or 1
		local barX = 0
		if useBevel then
			local cutPx = S(bevelCutU)
			LDUI.PaintBlurBevel(self, layers, cutPx)
			local cut = LDUI.PaintBevel(0, 0, w, h, cutPx, C.surface, C.border)
			barX = cut or 0
			if not opts.noSheen then
				surface.SetMaterial(LDUI.Mat.gradDown)
				surface.SetDrawColor(C.white10)
				surface.DrawTexturedRect(barX + 1, 1, math.max(0, w - barX - 2), S(22))
			end
			surface.SetDrawColor(self._accent)
			surface.DrawRect(barX, 0, floor((w - barX) * wipe), deptBarH)
		else
			LDUI.PaintBlur(self, layers)
			LDUI.PaintGlass(self, w, h, glassR)
			surface.SetDrawColor(self._accent)
			surface.DrawRect(0, 0, floor(w * wipe), deptBarH)
		end
	end

	local headerH = S(48)
	local header = vgui.Create("DPanel", fr)
	header:Dock(TOP)
	header:SetTall(headerH)
	header:DockPadding(S(16), 0, S(8), 0)
	if not opts.noOpenAnim then header:SetAlpha(0) end
	header.Paint = function(_, w, h)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, h - 1, w, 1)
		local textX = (opts.draggable or opts.dragHandle) and S(16) or S(16)
		draw.SimpleText(fr._overline, "LD.Overline", textX, S(10), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(fr._title, "LD.Subhead", textX, S(24), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	fr._header = header

	if opts.draggable ~= false then
		header.OnMousePressed = function(self, code)
			if code ~= MOUSE_LEFT then return end
			self._drag = { gui.MouseX() - fr.x, gui.MouseY() - fr.y }
			self:MouseCapture(true)
		end
		header.OnMouseReleased = function(self)
			self._drag = nil
			self:MouseCapture(false)
		end
		header.Think = function(self)
			if self._drag and not fr._opening and not fr._closing then
				fr:SetPos(
					math.Clamp(gui.MouseX() - self._drag[1], 0, ScrW() - fr:GetWide()),
					math.Clamp(gui.MouseY() - self._drag[2], 0, ScrH() - fr:GetTall())
				)
			end
		end
	end

	if opts.dragHandle then
		LDUI.DragHandle(fr)
	end

	if opts.showClose ~= false then
		local close = LDUI.CloseButton(header, function()
			fr:Close()
		end)
		close:Dock(RIGHT)
		close:SetWide(S(32))
		close:DockMargin(S(8), S(8), S(10), S(8))
		fr._close = close
	end

	local footerH = opts.footerH
	if footerH == nil then footerH = 32 end
	if footerH > 0 then
		local footer = vgui.Create("DPanel", fr)
		footer:Dock(BOTTOM)
		footer:SetTall(S(footerH))
		if not opts.noOpenAnim then footer:SetAlpha(0) end
		footer.Paint = function(_, w, h)
			surface.SetDrawColor(C.border)
			surface.DrawRect(0, 0, w, 1)
		end
		fr._footer = footer
	end

	local content = vgui.Create("DPanel", fr)
	content:Dock(FILL)
	content:DockPadding(S(16), S(12), S(16), S(16))
	if not opts.noOpenAnim then content:SetAlpha(0) end
	content.Paint = function() end
	fr._content = content

	fr.Close = function(self)
		if opts.onClose then opts.onClose(self) end
		LDUI.CloseFrame(self)
	end

	fr.SetAccent = function(self, col)
		self._accent = col or C.red
	end

	fr.SetTitle = function(self, t)
		self._title = t or self._title
	end

	fr.SetOverline = function(self, t)
		self._overline = t or self._overline
	end

	fr.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then
			gui.HideGameUI()
			self:Close()
		end
	end

	local hookId = "LDUI.FrameResize." .. tostring(fr)
	hook.Add("OnScreenSizeChanged", hookId, function()
		if not IsValid(fr) then
			hook.Remove("OnScreenSizeChanged", hookId)
			return
		end
		if fr._opening or fr._closing then return end
		LDUI.CreateFonts()
		local nw = math.Clamp(floor(ScrW() * wFrac), minW, maxW)
		local nh = math.Clamp(floor(ScrH() * hFrac), minH, maxH)
		fr:SetSize(nw, nh)
		fr:Center()
	end)

	fr.OnRemove = function(self)
		hook.Remove("OnScreenSizeChanged", hookId)
		if IsValid(self._ldDragGrip) then
			self._ldDragGrip:Remove()
		end
		hook.Run("LDUI.FrameRemoved", self)
		if opts.onRemove then opts.onRemove(self) end
	end

	if opts.noOpenAnim then
		fr:SetSize(fw, fh)
		fr:SetPos(endX, endY)
		fr:SetAlpha(255)
		return fr
	end

	fr.Think = function(self)
		if self._closing then return end
		if not self._opening then return end

		self._openT = math.min(1, self._openT + FrameTime() / 0.14)
		local e = LDUI.EaseOutCubic(self._openT)
		local w = floor(Lerp(e, startW, fw))
		local h = floor(Lerp(e, startH, fh))
		self:SetSize(w, h)
		self:SetPos(floor((ScrW() - w) * 0.5), floor(Lerp(e, startY, endY)))
		self:SetAlpha(floor(Lerp(math.min(1, e * 1.25), 0, 255)))
		self._deptWipe = e

		if self._openT >= 1 then
			self._opening = false
			self:SetSize(fw, fh)
			self:SetPos(endX, endY)
			self:SetAlpha(255)
			self._deptWipe = 1
			self:InvalidateLayout(true)
			self.Think = nil
			if IsValid(self._header) then self._header:AlphaTo(255, 0.08, 0) end
			if IsValid(self._content) then self._content:AlphaTo(255, 0.1, 0) end
			if IsValid(self._footer) then self._footer:AlphaTo(255, 0.08, 0.02) end
		end
	end

	return fr
end

