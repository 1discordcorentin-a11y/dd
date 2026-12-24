-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/vgui/cl_base.lua
--[[-------------------------------------------

    Suggestions - give your players a voice!

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

	UI: LockDown LDUI (.cursor/DESIGN.md)

--]]-------------------------------------------
local SC = Suggestions.Client
local SL = Suggestions.Languages
local UI = _G.LDUI

--[[ Build into parent (hub host or Frame._content). Returns root panel. ]]
function Suggestions.Client.BuildPanel(parent)
	if not UI or not IsValid(parent) then return nil end

	UI.CreateFonts()

	local S = UI.S
	local C = UI.C

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root:DockPadding(S(4), S(4), S(4), S(4))
	root._embedded = true
	root._hubEmbedded = LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen() or false
	root.Paint = function() end

	local left = vgui.Create("DPanel", root)
	left:Dock(LEFT)
	left:SetWide(S(300))
	left:DockMargin(0, 0, S(12), 0)
	left.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end
	root.LeftSide = left

	local filter = left:Add("Suggestions:Filter")
	filter:Dock(TOP)
	filter:DockMargin(S(8), S(8), S(8), S(4))
	filter.Root = root
	root.Filter = filter

	local submit = UI.Button(left, SL:GetPhrase("Submit"), "primary", function()
		-- Keep hub open underneath; OpenSubmit uses its own Frame
		SC.OpenSubmit(root, false)
	end)
	submit:Dock(BOTTOM)
	submit:SetTall(S(36))
	submit:DockMargin(S(8), S(8), S(8), S(8))
	root.SubmitBtn = submit

	local list = left:Add("Suggestions:List")
	list:Dock(FILL)
	list:DockMargin(S(6), S(4), S(6), S(4))
	list.Root = root
	root.List = list

	local details = root:Add("Suggestions:Details")
	details:Dock(FILL)
	details.Root = root
	root.Details = details

	root.ShowDetails = function(self, tblData)
		self.Details:SetUp(tblData)
	end

	root.HideDetails = function(self)
		if IsValid(self.Details) then
			self.Details:ClearView()
		end
	end

	root.Refresh = function(self)
		if IsValid(self.Details) and self.Details:IsVisible() and self.Details.intID then
			for _, v in ipairs(SC.Data or {}) do
				if v.intID == self.Details.intID then
					self.Details:SetUp(v)
					break
				end
			end
		end
		if IsValid(self.List) then
			self.List:Populate()
		end
	end

	root.Close = function(self)
		if LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen() and LD_Hub.GetRoute and LD_Hub.GetRoute() == "suggestions" then
			LD_Hub.Close()
		elseif IsValid(self) then
			self:Remove()
		end
	end

	root.OnRemove = function()
		SC.ClearActiveMenu()
	end

	return root
end

function Suggestions.Client.OpenMenu()
	if not UI then return end

	-- Prefer hub consolidation
	if LD_Hub and LD_Hub.Open and not (LD_Hub.GetRoute and LD_Hub.GetRoute() == "suggestions" and LD_Hub.IsOpen and LD_Hub.IsOpen()) then
		LD_Hub.Open("suggestions")
		return LD_Hub.GetFrame()
	end

	UI.CreateFonts()

	local fr = UI.Frame({
		title = SL:GetPhrase("Suggestions Menu"),
		overline = "SITE // SUGGESTIONS",
		wFrac = 0.58,
		hFrac = 0.64,
		minW = 760,
		minH = 500,
		maxW = 1200,
		maxH = 820,
		footerH = 0,
		draggable = true,
		onClose = function()
			SC.ClearActiveMenu()
		end,
		onRemove = function()
			SC.ClearActiveMenu()
		end,
	})

	local panel = SC.BuildPanel(fr._content)
	-- Bridge Frame methods used elsewhere
	fr.LeftSide = panel.LeftSide
	fr.Filter = panel.Filter
	fr.SubmitBtn = panel.SubmitBtn
	fr.List = panel.List
	fr.Details = panel.Details
	fr.ShowDetails = function(self, d) panel:ShowDetails(d) end
	fr.HideDetails = function(self) panel:HideDetails() end
	fr.Refresh = function(self) panel:Refresh() end

	return fr
end

