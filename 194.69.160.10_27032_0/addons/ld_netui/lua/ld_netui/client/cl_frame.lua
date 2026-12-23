-- oink.industries
-- lua source: addons/ld_netui/lua/ld_netui/client/cl_frame.lua
-- LDNet kit · Tablet shell · A.R.O.S. · .cursor/DESIGN_NET.md
LDNet = LDNet or {}

local S = function(v) return LDNet.S(v) end
local C = LDNet.C
local floor = math.floor
local max = math.max
local Lerp, FrameTime = Lerp, FrameTime

-- Client ConVar archive : tilt chassis + reflet (defaut OFF, bouton status)
CreateClientConVar("ldnet_tilt", "0", true, false, "LDNet tablet tilt+sheen (0/1)")

--[[
LDNet.IsTiltEnabled — preference joueur (ConVar ldnet_tilt).
@return boolean
]]
function LDNet.IsTiltEnabled()
	local cv = GetConVar("ldnet_tilt")
	return cv and cv:GetBool() or false
end

--[[
LDNet.SetTiltPref — ecrit la preference locale (persiste).
@param on boolean
]]
function LDNet.SetTiltPref(on)
	RunConsoleCommand("ldnet_tilt", on and "1" or "0")
end

--[[
Ferme la tablette avec anim courte.
@param fr Panel
]]
function LDNet.CloseTablet(fr)
	if not IsValid(fr) or fr._closing then return end
	fr._closing = true
	fr._opening = false
	fr._closeT = 0
	if fr.SetMouseInputEnabled then fr:SetMouseInputEnabled(false) end
	if fr.SetKeyboardInputEnabled then fr:SetKeyboardInputEnabled(false) end

	local startW, startH = fr:GetWide(), fr:GetTall()
	local startX, startY = fr:GetPos()
	local endW = floor(startW * 0.98)
	local endH = floor(startH * 0.98)
	local endY = startY + S(8)

	if IsValid(fr._screenRoot) then fr._screenRoot:AlphaTo(0, 0.06, 0) end
	LDNet.PlaySfx("click", 0.3)

	fr.Think = function(self)
		if not self._closing then return end
		self._closeT = math.min(1, self._closeT + FrameTime() / 0.12)
		local e = LDNet.EaseInCubic(self._closeT)
		local w = floor(Lerp(e, startW, endW))
		local h = floor(Lerp(e, startH, endH))
		local x = startX + floor((startW - w) * 0.5)
		local y = floor(Lerp(e, startY, endY))
		self:SetSize(w, h)
		self:SetPos(x, y)
		self:SetAlpha(floor(Lerp(e, 255, 0)))
		if self._closeT >= 1 then
			self._closing = false
			if IsValid(self) then self:Remove() end
		end
	end
end

--[[
LDNet.Tablet(opts) — shell appareil A.R.O.S. (tablette paysage, home a droite).
opts:
  title        string?  contexte app (integre dans la status, pas de bande Headline)
  agentName    string?  nom affiche status (defaut LocalPlayer Nick)
  accreditation string? label droit (defaut "Accreditation")
  clearance    number|string?  legacy (non affiche status)
  wFrac,hFrac  default 0.88 / 0.90
  minW,minH,maxW,maxH  unscaled @1080
  showClose    bool default true
  onClose      function
  noOpenAnim   bool
  sheen        bool default true (si tilt pref ON)
  tilt         bool? false = force off + cache le bouton; sinon ConVar ldnet_tilt
  tiltAmount   number? amplitude deplacement chassis px @1080 (default 5)
  showTiltToggle bool default true — bouton status haut-droite
returns tablet: ._header ._content ._screenRoot  Close() SetTitle SetClearance
]]
function LDNet.Tablet(opts)
	opts = opts or {}
	LDNet.CreateFonts()

	local tiltLockedOff = opts.tilt == false
	local tiltEnabled = (not tiltLockedOff) and LDNet.IsTiltEnabled()

	local wFrac = opts.wFrac or 0.88
	local hFrac = opts.hFrac or 0.90
	local minW = S(opts.minW or 900)
	local minH = S(opts.minH or 560)
	local maxW = S(opts.maxW or 1800)
	local maxH = S(opts.maxH or 1200)
	-- Deplacement discret du panneau entier
	local bodyAmt = S(opts.tiltAmount or 5)

	local fw = math.Clamp(floor(ScrW() * wFrac), minW, maxW)
	local fh = math.Clamp(floor(ScrH() * hFrac), minH, maxH)
	local endX = floor((ScrW() - fw) * 0.5)
	local endY = math.Clamp(floor((ScrH() - fh) * 0.5), S(8), math.max(S(8), ScrH() - fh - S(8)))

	local startW = floor(fw * 0.985)
	local startH = floor(fh * 0.985)
	local startY = endY + S(10)

	local fr = vgui.Create("EditablePanel")
	fr:SetSize(opts.noOpenAnim and fw or startW, opts.noOpenAnim and fh or startH)
	fr:SetPos(floor((ScrW() - fr:GetWide()) * 0.5), opts.noOpenAnim and endY or startY)
	fr:MakePopup()
	fr:SetKeyboardInputEnabled(true)
	fr._ldnetTablet = true
	fr._opening = not opts.noOpenAnim
	fr._openT = opts.noOpenAnim and 1 or 0
	fr._opts = opts
	fr._title = opts.title
	fr._clearance = opts.clearance
	fr._agentName = opts.agentName
	fr._accreditation = opts.accreditation or "Accréditation"
	fr._inset = { x = 0, y = 0, w = 0, h = 0 }
	fr._restX, fr._restY = endX, endY
	fr._tiltX, fr._tiltY = 0, 0
	fr._tiltEnabled = tiltEnabled

	if not opts.noOpenAnim then
		fr:SetAlpha(0)
	end

	local deviceOpts = {
		camera = true,
		home = true,
		record = opts.record ~= false,
		sheen = false,
		tiltX = 0,
		tiltY = 0,
	}

	local function syncDeviceFx(self)
		local on = self._tiltEnabled
		deviceOpts.tiltX = on and self._tiltX or 0
		deviceOpts.tiltY = on and self._tiltY or 0
		deviceOpts.sheen = on and (opts.sheen ~= false)
	end

	fr.Paint = function(self, w, h)
		syncDeviceFx(self)
		local ix, iy, iw, ih = LDNet.PaintDevice(0, 0, w, h, deviceOpts)
		self._inset.x, self._inset.y, self._inset.w, self._inset.h = ix, iy, iw, ih
	end

	-- Sheen + bezel en un seul stencil (coins ecran arrondis)
	fr.PaintOver = function(self, w, h)
		syncDeviceFx(self)
		deviceOpts._panel = self
		LDNet.PaintDeviceOverlay(0, 0, w, h, deviceOpts)
	end

	local screen = vgui.Create("DPanel", fr)
	screen:SetPaintBackground(false)
	screen.Paint = function() end
	fr._screenRoot = screen

	-- Soft status bar (OS tablet)
	local statusH = S((LDNet.Space and LDNet.Space.statusH) or 44)
	local statusBg = Color(C.panel.r, C.panel.g, C.panel.b, 120)
	local statusPadX = S(20)
	local header = vgui.Create("DPanel", screen)
	header:Dock(TOP)
	header:SetTall(statusH)
	header:DockPadding(statusPadX, 0, S(12), 0)
	if not opts.noOpenAnim then header:SetAlpha(0) end
	header.Paint = function(_, w, h)
		local r = math.min(LDNet.GetDeviceMetrics().screenRadius, h)
		draw.RoundedBoxEx(r, 0, 0, w, h, statusBg, true, true, false, false)
		surface.SetDrawColor(C.sep)
		surface.DrawRect(r, h - 1, max(0, w - r * 2), 1)

		local brand = LDNet.Brand.wordmark
		local tx = statusPadX
		local midY = h * 0.5
		local brandLogo = LDNet.IconMat and LDNet.IconMat("aros")
		local logoSz = S(18)
		if brandLogo then
			surface.SetMaterial(brandLogo)
			surface.SetDrawColor(255, 255, 255, 230)
			surface.DrawTexturedRect(floor(tx), floor(midY - logoSz * 0.5), logoSz, logoSz)
			tx = tx + logoSz + S(8)
		end
		draw.SimpleText(brand, "LDN.Subhead", tx, midY, C.tealBright, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		surface.SetFont("LDN.Subhead")
		local bw = select(1, surface.GetTextSize(brand))
		local cursor = tx + bw

		-- Contexte app (ex. "Kit UI") : chip discrete, pas une 2e Headline
		local appTitle = fr._title
		if appTitle and appTitle ~= "" then
			surface.SetFont("LDN.CaptionB")
			local tw = select(1, surface.GetTextSize(appTitle))
			local ch = S(22)
			local cw = tw + S(16)
			local chipX = cursor + S(12)
			local chipY = floor((h - ch) * 0.5)
			draw.RoundedBox(floor(ch * 0.5), chipX, chipY, cw, ch, C.inset)
			draw.SimpleText(appTitle, "LDN.CaptionB", chipX + cw * 0.5, midY, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cursor = chipX + cw
		end

		-- Heure centree (status tablette)
		draw.SimpleText(os.date("%H:%M"), "LDN.Mono", w * 0.5, midY, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		-- Cluster status droite : wifi + cloche + signal
		local statusIcons = {
			"bell",
			"wifi",
			"signal-bars",
		}
		local iconSz = S(16)
		local gap = S(8)
		local rightReserve = S(78) -- close + tilt
		if fr._tiltBtn and IsValid(fr._tiltBtn) then
			rightReserve = S(110)
		end
		local ix = w - rightReserve - (#statusIcons * (iconSz + gap))
		if LDNet.IconMat then
			for _, name in ipairs(statusIcons) do
				local mat = LDNet.IconMat(name)
				if mat then
					surface.SetMaterial(mat)
					surface.SetDrawColor(C.muted.r, C.muted.g, C.muted.b, 210)
					surface.DrawTexturedRect(floor(ix), floor(midY - iconSz * 0.5), iconSz, iconSz)
				end
				ix = ix + iconSz + gap
			end
		end

		-- Nom + Accréditation + niveau numerique (ex. Accréditation 3)
		local agentName = fr._agentName
		if not agentName or agentName == "" then
			local ply = LocalPlayer()
			agentName = (IsValid(ply) and ply:Nick()) or "Agent"
		end
		local acc = fr._accreditation or "Accréditation"
		local clr = fr._clearance
		local lvl = ""
		if clr ~= nil and clr ~= "" then
			local n = tonumber(clr)
			lvl = " " .. (n and tostring(floor(n)) or tostring(clr))
		end
		local label = agentName .. "  ·  " .. acc .. lvl
		surface.SetFont("LDN.CaptionB")
		local tw = select(1, surface.GetTextSize(label))
		local cw, ch = tw + S(18), S(24)
		local cx = cursor + S(14)
		local cy = floor((h - ch) * 0.5)
		draw.RoundedBox(floor(ch * 0.5), cx, cy, cw, ch, C.tealSoft)
		draw.SimpleText(label, "LDN.CaptionB", cx + cw * 0.5, cy + ch * 0.5, C.tealBright, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	fr._header = header

	if opts.showClose ~= false then
		local close = LDNet.CloseButton(header, function()
			fr:Close()
		end)
		close:Dock(RIGHT)
		close:SetWide(S(30))
		close:DockMargin(S(8), S(7), S(4), S(7))
		fr._close = close
	end

	-- Toggle tilt+reflet (haut droite, preference ConVar ldnet_tilt)
	if not tiltLockedOff and opts.showTiltToggle ~= false then
		local fxBtn = vgui.Create("DButton", header)
		fxBtn:SetText("")
		fxBtn:SetCursor("hand")
		fxBtn:SetTooltip("Effet 3D / reflet (souris)")
		fxBtn:Dock(RIGHT)
		fxBtn:SetWide(S(30))
		fxBtn:DockMargin(S(4), S(7), S(2), S(7))
		fxBtn._hover = 0
		fxBtn.Think = function(self)
			local target = self:IsHovered() and 1 or 0
			self._hover = Lerp(math.min(1, FrameTime() * 14), self._hover, target)
		end
		fxBtn.Paint = function(self, w, h)
			local on = fr._tiltEnabled
			local hv = self._hover
			local r = floor(math.min(w, h) * 0.5)
			if on then
				draw.RoundedBox(r, 0, 0, w, h, C.tealSoft)
			elseif hv > 0.01 then
				draw.RoundedBox(r, 0, 0, w, h, C.hover)
			end
			local col = on and C.tealBright or C.muted
			local a = floor(Lerp(hv, on and 220 or 160, 255))
			surface.SetDrawColor(col.r, col.g, col.b, a)
			-- Pictogramme "inclinaison" : losange leger
			local cx, cy = w * 0.5, h * 0.5
			local s1, s2 = S(5), S(3)
			surface.DrawLine(cx, cy - s1, cx + s2, cy)
			surface.DrawLine(cx + s2, cy, cx, cy + s1)
			surface.DrawLine(cx, cy + s1, cx - s2, cy)
			surface.DrawLine(cx - s2, cy, cx, cy - s1)
			if on then
				surface.DrawLine(cx - s2 - 1, cy + 1, cx + s2 + 1, cy - 1)
			end
			return true
		end
		fxBtn.DoClick = function()
			LDNet.PlaySfx("click")
			fr:SetTiltEnabled(not fr._tiltEnabled)
		end
		fr._tiltBtn = fxBtn
	end

	-- Zone kiosk : consumers Dock dans ._content (Page / Rail / Pad)
	-- Titres de page = LDNet.PageHeader dans le contenu (pas de bande shell)
	local content = vgui.Create("DPanel", screen)
	content:Dock(FILL)
	content:DockPadding(0, 0, 0, 0)
	if not opts.noOpenAnim then content:SetAlpha(0) end
	content.Paint = function() end
	fr._content = content

	-- Home button (bezel droit) — quitte la tablette
	local homeBtn = vgui.Create("DButton", fr)
	homeBtn:SetText("")
	homeBtn:SetCursor("hand")
	homeBtn:SetTooltip("Accueil — fermer")
	homeBtn:SetZPos(100)
	homeBtn.Paint = function() return true end
	homeBtn.DoClick = function()
		LDNet.PlaySfx("click")
		fr:Close()
	end
	fr._homeBtn = homeBtn

	local function syncHomeBtn()
		if not IsValid(fr) or not IsValid(homeBtn) then return end
		local m = LDNet.GetDeviceMetrics()
		local w, h = fr:GetWide(), fr:GetTall()
		local hit = max(m.homeOuter + S(8), S(36))
		local hx = w - floor(m.bezelR * 0.5) - floor(hit * 0.5)
		local hy = floor(h * 0.5) - floor(hit * 0.5)
		homeBtn:SetSize(hit, hit)
		homeBtn:SetPos(hx, hy)
	end

	local function syncScreenInset()
		if not IsValid(fr) or not IsValid(screen) then return end
		local m = LDNet.GetDeviceMetrics()
		local w, h = fr:GetWide(), fr:GetTall()
		local ix = m.bezelL
		local iy = m.bezelT
		local iw = max(1, w - m.bezelL - m.bezelR)
		local ih = max(1, h - m.bezelT - m.bezelB)
		screen:SetPos(ix, iy)
		screen:SetSize(iw, ih)
		syncHomeBtn()
	end

	--[[
	applyBodyTilt — deplace le panneau entier depuis _restX/_restY (effet carte).
	]]
	local function applyBodyTilt(self)
		if self._opening or self._closing then return end
		local ox, oy = 0, 0
		if self._tiltEnabled then
			ox = floor(self._tiltX * bodyAmt)
			oy = floor(self._tiltY * bodyAmt)
		end
		self:SetPos(self._restX + ox, self._restY + oy)
	end

	--[[
	updateTilt — souris vs centre au repos, lerp doux.
	Source : ConVar ldnet_tilt (sauf opts.tilt == false).
	]]
	local function updateTilt(self)
		local want = (not tiltLockedOff) and LDNet.IsTiltEnabled()
		self._tiltEnabled = want
		if not want then
			if self._tiltX ~= 0 or self._tiltY ~= 0 then
				self._tiltX, self._tiltY = 0, 0
			end
			return
		end
		local mx, my = gui.MousePos()
		local cx = self._restX + self:GetWide() * 0.5
		local cy = self._restY + self:GetTall() * 0.5
		local halfW = max(1, self:GetWide() * 0.5)
		local halfH = max(1, self:GetTall() * 0.5)
		local tx = math.Clamp((mx - cx) / halfW, -1, 1)
		local ty = math.Clamp((my - cy) / halfH, -1, 1)
		local k = math.min(1, FrameTime() * 10)
		self._tiltX = Lerp(k, self._tiltX, tx)
		self._tiltY = Lerp(k, self._tiltY, ty)
	end

	fr.PerformLayout = function()
		syncScreenInset()
	end

	fr.Close = function(self)
		if opts.onClose then opts.onClose(self) end
		LDNet.CloseTablet(self)
	end

	fr.SetTitle = function(self, t)
		self._title = t
	end

	fr.SetClearance = function(self, lvl)
		self._clearance = lvl
	end

	fr.SetAgentName = function(self, name)
		self._agentName = name
	end

	fr.SetAccreditation = function(self, label)
		self._accreditation = label or "Accréditation"
	end

	--[[
	SetTiltEnabled — coupe/reactive tilt+reflet et persiste (ConVar).
	@param on boolean
	]]
	fr.SetTiltEnabled = function(self, on)
		if tiltLockedOff then return end
		LDNet.SetTiltPref(on)
		self._tiltEnabled = on and true or false
		if not self._tiltEnabled then
			self._tiltX, self._tiltY = 0, 0
			applyBodyTilt(self)
		end
	end

	fr.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then
			gui.HideGameUI()
			self:Close()
		end
	end

	local hookId = "LDNet.TabletResize." .. tostring(fr)
	hook.Add("OnScreenSizeChanged", hookId, function()
		if not IsValid(fr) then
			hook.Remove("OnScreenSizeChanged", hookId)
			return
		end
		if fr._opening or fr._closing then return end
		LDNet.CreateFonts()
		local nw = math.Clamp(floor(ScrW() * wFrac), minW, maxW)
		local nh = math.Clamp(floor(ScrH() * hFrac), minH, maxH)
		fr:SetSize(nw, nh)
		fr._restX = floor((ScrW() - nw) * 0.5)
		fr._restY = math.Clamp(floor((ScrH() - nh) * 0.5), S(8), math.max(S(8), ScrH() - nh - S(8)))
		applyBodyTilt(fr)
		syncScreenInset()
	end)

	fr.OnRemove = function(self)
		hook.Remove("OnScreenSizeChanged", hookId)
		if opts.onRemove then opts.onRemove(self) end
	end

	syncScreenInset()

	local function idleThink(pnl)
		if pnl._closing then return end
		updateTilt(pnl)
		applyBodyTilt(pnl)
		syncScreenInset()
	end

	if opts.noOpenAnim then
		fr:SetSize(fw, fh)
		fr._restX, fr._restY = endX, endY
		fr:SetPos(endX, endY)
		fr:SetAlpha(255)
		syncScreenInset()
		fr.Think = idleThink
		return fr
	end

	fr.Think = function(self)
		if self._closing then return end
		if not self._opening then return end

		self._openT = math.min(1, self._openT + FrameTime() / 0.14)
		local e = LDNet.EaseOutCubic(self._openT)
		local w = floor(Lerp(e, startW, fw))
		local h = floor(Lerp(e, startH, fh))
		self:SetSize(w, h)
		self:SetPos(floor((ScrW() - w) * 0.5), floor(Lerp(e, startY, endY)))
		self:SetAlpha(floor(Lerp(math.min(1, e * 1.25), 0, 255)))

		if self._openT >= 1 then
			self._opening = false
			self:SetSize(fw, fh)
			self._restX, self._restY = endX, endY
			self:SetPos(endX, endY)
			self:SetAlpha(255)
			self:InvalidateLayout(true)
			syncScreenInset()
			self.Think = idleThink
			if IsValid(self._header) then self._header:AlphaTo(255, 0.08, 0) end
			if IsValid(self._content) then self._content:AlphaTo(255, 0.1, 0) end
		end
	end

	return fr
end

