-- oink.industries
-- lua source: addons/warning_system/lua/warning_system_7452/client/vgui/main_menu.lua
-- Warning System · LDUI shell (standalone Frame or ld_hub embed)
local UI = _G.LDUI

local ICON_KIND = {
	my_warnings = "warn",
	online_players = "user",
	offline_players = "search",
	settings = "gear",
	statistics = "grid",
}

local PATH_TO_KIND = {
	["materials/warning_system/warning.png"] = "warn",
	["materials/warning_system/error.png"] = "alert",
	["materials/warning_system/calendar.png"] = "clock",
	["materials/warning_system/chart.png"] = "grid",
	["materials/warning_system/cog.png"] = "gear",
	["materials/warning_system/user.png"] = "user",
	["materials/warning_system/search.png"] = "search",
	["materials/warning_system/cross.png"] = "cross",
	["materials/warning_system/arrow_forward.png"] = "arrow",
	["warning_system/warning.png"] = "warn",
	["warning_system/error.png"] = "alert",
	["warning_system/calendar.png"] = "clock",
	["warning_system/chart.png"] = "grid",
	["warning_system/cog.png"] = "gear",
	["warning_system/user.png"] = "user",
	["warning_system/search.png"] = "search",
	["warning_system/cross.png"] = "cross",
	["warning_system/arrow_forward.png"] = "arrow",
}

function WarningSystem7452em.ResolveIconKind(pathOrKind)
	if not pathOrKind then return "warn" end
	if isstring(pathOrKind) then
		if PATH_TO_KIND[pathOrKind] then return PATH_TO_KIND[pathOrKind] end
		if pathOrKind == "warn" or pathOrKind == "user" or pathOrKind == "search"
			or pathOrKind == "gear" or pathOrKind == "grid" or pathOrKind == "cross"
			or pathOrKind == "alert" or pathOrKind == "clock" or pathOrKind == "power"
			or pathOrKind == "arrow" then
			return pathOrKind
		end
	end
	return "warn"
end

function WarningSystem7452em:ApplyLDUITheme()
	if not UI or not UI.C then return end
	local C = UI.C
	self.CFG = self.CFG or {}
	self.CFG.theme = {
		Main = C.red,
		Primary = C.surface or C.bg,
		Secondary = C.inset,
		Tertiary = C.raised or C.card,
		Red = C.red,
		Orange = C.warn,
		Yellow = C.gold,
		Green = C.ok,
		Texts = C.text,
		Texts2 = C.muted,
	}
end

--[[ Build into parent (hub host or Frame._content). Returns root panel. ]]
function WarningSystem7452em.BuildPanel(parent)
	if not IsValid(parent) then return nil end

	if UI then
		UI.CreateFonts()
		WarningSystem7452em:ApplyLDUITheme()
	end

	local S = UI and UI.S or function(v) return v end
	local C = UI and UI.C or {
		inset = Color(20, 20, 20, 235),
		border = Color(255, 248, 240, 14),
		text = color_white,
		muted = Color(150, 150, 150),
		red = Color(194, 59, 59),
		hover = Color(255, 248, 240, 6),
	}

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root:DockPadding(0, 0, 0, 0)
	root._embedded = true
	root._hubEmbedded = LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen() or false
	root.Paint = function() end

	-- Left category rail
	local side = vgui.Create("DPanel", root)
	side:Dock(LEFT)
	side:SetWide(S(220))
	side:DockMargin(0, 0, S(10), 0)
	side.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end
	root.pnlSidebar = side

	local sideHead = vgui.Create("DPanel", side)
	sideHead:Dock(TOP)
	sideHead:SetTall(S(52))
	sideHead:DockMargin(S(10), S(10), S(10), S(4))
	sideHead.Paint = function(_, w, h)
		draw.SimpleText("CLEARANCE // DISCIPLINE", "LD.Overline", 0, S(4), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Avertissements", "LD.Subhead", 0, S(22), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local sideScroll = vgui.Create("DScrollPanel", side)
	sideScroll:Dock(FILL)
	sideScroll:DockMargin(S(8), S(4), S(8), S(8))
	if UI and UI.StyleScroll then UI.StyleScroll(sideScroll) end
	root.pnlSidebar.pnlScroll = sideScroll

	-- Right column: title strip + content
	local right = vgui.Create("DPanel", root)
	right:Dock(FILL)
	right.Paint = function() end

	local titleBar = vgui.Create("DPanel", right)
	titleBar:Dock(TOP)
	titleBar:SetTall(S(40))
	titleBar:DockMargin(0, 0, 0, S(8))
	titleBar.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText(root.sActive or "", "LD.Subhead", S(14), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	root.pnlTitle = titleBar

	local content = vgui.Create("DPanel", right)
	content:Dock(FILL)
	content.Paint = function() end
	root.pnlContent = content

	local loader = vgui.Create("DPanel", right)
	loader:SetVisible(false)
	loader.Paint = function(self, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		for i = 0, 2 do
			local bounce = math.Clamp(math.sin((CurTime() - 0.3 * i) * 4), 0, 1) * S(14)
			draw.RoundedBox(S(3), w * 0.5 - i * S(16) + S(10), h * 0.5 + S(2) - bounce, S(8), S(8), C.text)
		end
	end
	root.pnlLoader = loader

	root.pnlActive = nil
	root.sActive = nil
	root.tNextCall = nil

	local function layoutLoader()
		if not IsValid(loader) or not IsValid(content) then return end
		local x, y = content:GetPos()
		loader:SetPos(x, y)
		loader:SetSize(content:GetWide(), content:GetTall())
	end

	right.PerformLayout = function()
		layoutLoader()
	end

	-- Category buttons
	for catId, cat in SortedPairsByMemberValue(WarningSystem7452em.Categories or {}, "Order") do
		if not cat:isAllowed(LocalPlayer()) then continue end

		local kind = cat.iconKind or ICON_KIND[catId] or WarningSystem7452em.ResolveIconKind(cat.icon)

		local btn = vgui.Create("DButton", sideScroll)
		btn:Dock(TOP)
		btn:SetTall(S(40))
		btn:DockMargin(0, 0, 0, S(4))
		btn:SetText("")
		btn:SetCursor("hand")
		btn.sText = cat.title
		btn._catId = catId
		btn._iconKind = kind
		btn._hover = 0

		btn.Think = function(self)
			local goal = (root.pnlActive == self or self:IsHovered()) and 1 or 0
			self._hover = Lerp(FrameTime() * 14, self._hover, goal)
		end

		btn.Paint = function(self, w, h)
			local active = root.pnlActive == self
			local hv = self._hover
			if active or hv > 0.02 then
				draw.RoundedBox(S(5), 0, 0, w, h, Color(C.red.r, C.red.g, C.red.b, math.floor(18 + hv * 40)))
			end
			if active then
				surface.SetDrawColor(C.red)
				surface.DrawRect(0, S(8), S(3), h - S(16))
			end

			local icol = active and C.text or C.muted
			if UI and UI.PaintMenuIcon then
				UI.PaintMenuIcon(self._iconKind, S(22), h * 0.5, icol)
			end
			draw.SimpleText(self.sText, "LD.Body", S(40), h * 0.5, icol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return true
		end

		btn.DoClick = function()
			surface.PlaySound("ui/buttonclick.wav")
			root:LoadContent(catId)
		end
	end

	function root:LoadContent(sPanel, ...)
		if not IsValid(self.pnlContent) then return end

		WarningSystem7452em.tLastLoaded = { sPanel, unpack({ ... } or {}) }

		local tContent = WarningSystem7452em.Categories[sPanel]
		if not tContent then return end

		self.sActive = tContent.title

		for _, child in ipairs(self.pnlSidebar.pnlScroll:GetCanvas():GetChildren()) do
			if child._catId == sPanel or child.sText == tContent.title then
				self.pnlActive = child
				break
			end
		end

		local xArgs = { ... }

		self.pnlContent:SetAlpha(255)
		self.pnlContent:AlphaTo(0, 0.08, 0, function()
			if not IsValid(self) then return end
			self.pnlContent:Clear()
			self.pnlContent.Paint = nil

			-- Ensure layout before category sizes panels absolutely
			self:InvalidateLayout(true)
			self.pnlContent:InvalidateLayout(true)

			if tContent.onLoad then
				layoutLoader()
				self.pnlLoader:SetVisible(true)
				self.pnlLoader:MoveToFront()
				self.tNextCall = {
					fCall = tContent.onOpen,
					xArgs = xArgs,
					cat = tContent,
				}
				tContent:onLoad(unpack(xArgs))
			else
				-- Defer one frame so GetWide/GetTall are valid
				timer.Simple(0, function()
					if not IsValid(self) or not IsValid(self.pnlContent) then return end
					tContent:onOpen(self.pnlContent, unpack(xArgs))
					self.pnlContent:SetAlpha(0)
					self.pnlContent:AlphaTo(255, 0.1)
				end)
			end
		end)
	end

	function root:StopLoading()
		if self.tNextCall then
			local call = self.tNextCall
			self.tNextCall = nil
			timer.Simple(0, function()
				if not IsValid(self) or not IsValid(self.pnlContent) then return end
				if call.cat and call.fCall then
					call.fCall(call.cat, self.pnlContent, unpack(call.xArgs))
				end
				self.pnlLoader:SetVisible(false)
				self.pnlContent:SetAlpha(0)
				self.pnlContent:AlphaTo(255, 0.2)
			end)
			return
		end

		self.pnlLoader:SetVisible(false)
		self.pnlContent:SetAlpha(0)
		self.pnlContent:AlphaTo(255, 0.2)
	end

	function root:Delete()
		if self._hubEmbedded and LD_Hub and LD_Hub.Close then
			LD_Hub.Close()
			return
		end
		if IsValid(self._ldFrame) then
			self._ldFrame:Close()
			return
		end
		self:Remove()
	end

	root.OnRemove = function()
		if WarningSystem7452em.Menu == root then
			WarningSystem7452em.Menu = nil
		end
	end

	WarningSystem7452em.Menu = root

	timer.Simple(0.05, function()
		if not IsValid(root) then return end
		if WarningSystem7452em.tLastLoaded then
			root:LoadContent(unpack(WarningSystem7452em.tLastLoaded))
		else
			root:LoadContent("my_warnings")
		end
	end)

	return root
end

-- Legacy vgui class kept for any external Create() calls
local PANEL = {}

function PANEL:Init()
	-- Prefer BuildPanel path; this Init is only reached if someone Create()s the class directly
	if UI then
		WarningSystem7452em:ApplyLDUITheme()
	end
	self:SetSize(math.min(ScrW() * 0.78, ScrH() * 1.2), ScrH() * 0.78)
	self:Center()
	self:MakePopup()
	self:SetAlpha(0)
	self:AlphaTo(255, 0.2)

	local host = vgui.Create("DPanel", self)
	host:Dock(FILL)
	host:DockMargin(8, 8, 8, 8)
	host.Paint = function() end

	local built = WarningSystem7452em.BuildPanel(host)
	if IsValid(built) then
		self.LoadContent = function(_, ...) built:LoadContent(...) end
		self.StopLoading = function(_) built:StopLoading() end
		self.Delete = function(_)
			self:AlphaTo(0, 0.2, 0, function()
				if IsValid(self) then self:Remove() end
			end)
		end
	end
end

function PANEL:Paint(iW, iH)
	if UI and UI.PaintBlur then
		UI.PaintBlur(self, 2)
		UI.PaintGlass(self, iW, iH, UI.S and UI.S(8) or 8)
	else
		draw.RoundedBox(8, 0, 0, iW, iH, WarningSystem7452em.CFG.theme.Primary)
	end
end

vgui.Register("WarningSystem7452em:Menu", PANEL, "EditablePanel")

