-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/vgui/cl_list.lua
﻿--[[-------------------------------------------

    Suggestions - give your players a voice!

    Licensed to 76561198111699194
	Version: 1.0.2

	By: SaturdaysHeroes & Djuk

	UI: LockDown LDUI (.cursor/DESIGN.md)

--]]-------------------------------------------
local SC = Suggestions.Client
local SL = Suggestions.Languages
local UI = _G.LDUI

local PANEL = {}

function PANEL:Init()
	if not UI then return end
	UI.StyleScroll(self)

	self.tblSuggestions = {}
	self.tblFilters = {"Active"}

	self:Populate()
end

function PANEL:AddSuggestion(tblData)
	local row = self:Add("Suggestions:SuggestionPanel")
	row:SetUp(tblData)
	row.List = self
	row.Root = self.Root
	row.intID = #self.tblSuggestions + 1
	self.tblSuggestions[#self.tblSuggestions + 1] = row
end

function PANEL:SetActive(intKey)
	for id, panel in ipairs(self.tblSuggestions) do
		panel.bActive = (id == intKey)
		if panel.bActive and IsValid(self.Root) then
			self.Root:ShowDetails(panel.tblData)
		end
	end
end

function PANEL:Populate()
	self:Clear()
	self.tblSuggestions = {}

	local data = SC.Data or {}
	table.SortByMember(data, "intUpvotes")

	for _, val in ipairs(data) do
		if not table.HasValue(self.tblFilters, val.strState) then continue end
		self:AddSuggestion(val)
	end
end

function PANEL:Paint() end

vgui.Register("Suggestions:List", PANEL, "DScrollPanel")

--------------------------------------------------------------------
local ROW = {}

function ROW:Init()
	if not UI then return end
	self:SetText("")
	self:Dock(TOP)
	self:SetTall(UI.S(56))
	self:DockMargin(UI.S(4), UI.S(4), UI.S(4), 0)
	self.bActive = false
	self._hover = 0
end

function ROW:Think()
	UI.HoverStep(self, 14, (self.bActive or self:IsHovered()) and 1 or 0)
end

function ROW:Paint(intW, intH)
	local S = UI.S
	local C = UI.C
	local PC = SC.PC
	local hv = self._hover
	local accent = C.muted
	local soft = PC.mutedSoft

	if self.strState == "Accepted" then
		accent, soft = C.ok, PC.okSoft
	elseif self.strState == "Denied" then
		accent, soft = C.err, PC.errSoft
	end

	draw.RoundedBox(S(6), 0, 0, intW, intH, C.card)
	surface.SetDrawColor(255, 248, 240, math.floor(12 + hv * 18))
	surface.DrawOutlinedRect(0, 0, intW, intH, 1)

	if self.bActive or hv > 0.4 then
		surface.SetDrawColor(soft)
		surface.DrawRect(0, 0, intW, intH)
	end

	surface.SetDrawColor(accent)
	surface.DrawRect(0, S(8), S(3), intH - S(16))

	if not self.tblData then return true end

	local mats = SC.Materials
	local voteA = math.floor(140 + hv * 80)

	surface.SetDrawColor(C.ok.r, C.ok.g, C.ok.b, voteA)
	surface.SetMaterial(mats["UpVote"])
	surface.DrawTexturedRect(S(14), S(12), S(28), S(28))
	draw.SimpleText(tostring(self.intUpVotes), "LD.Caption", S(28), S(40), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	surface.SetDrawColor(C.err.r, C.err.g, C.err.b, voteA)
	surface.SetMaterial(mats["DownVote"])
	surface.DrawTexturedRect(intW - S(42), S(12), S(28), S(28))
	draw.SimpleText(tostring(self.intDownVotes), "LD.Caption", intW - S(28), S(40), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local title = UI.Truncate(self.strTitle or "", "LD.Body", intW - S(120))
	draw.SimpleText(title, "LD.Body", intW * 0.5, intH * 0.42, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local stateLabel = SL:GetPhrase(self.strState or "Active")
	draw.SimpleText(stateLabel, "LD.Overline", intW * 0.5, intH * 0.72, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return true
end

function ROW:SetUp(tblData)
	self.tblData = tblData
	self.strTitle = tblData.strTitle
	self.intUpVotes = tblData.intUpvotes
	self.intDownVotes = tblData.intDownvotes
	self.strState = tblData.strState
	self.tblAttachments = tblData.tblAttachments
end

function ROW:DoClick()
	surface.PlaySound("ui/buttonclick.wav")
	if IsValid(self.List) then
		self.List:SetActive(self.intID)
	end
end

vgui.Register("Suggestions:SuggestionPanel", ROW, "DButton")

--------------------------------------------------------------------
local FILTER = {}

function FILTER:Init()
	if not UI then return end
	self:SetTall(UI.S(36))
	self.tblFilters = {"Active", "Accepted", "Denied"}
	self.Buttons = {}

	for _, typ in ipairs(self.tblFilters) do
		local btn = self:Add("Suggestions:FilterButton")
		btn:SetName(typ)
		btn:SetActive(typ == "Active")
		btn.FilterBar = self
		self.Buttons[#self.Buttons + 1] = btn
	end
end

function FILTER:Paint(intW, intH)
	local S = UI.S
	local C = UI.C
	draw.RoundedBox(S(6), 0, 0, intW, intH, C.void)
	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(0, 0, intW, intH, 1)
end

vgui.Register("Suggestions:Filter", FILTER, "DPanel")

--------------------------------------------------------------------
local FBTN = {}
AccessorFunc(FBTN, "filter_name", "Name")
AccessorFunc(FBTN, "filter_active", "Active")

function FBTN:Init()
	self:Dock(LEFT)
	self:DockMargin(UI.S(4), UI.S(4), UI.S(2), UI.S(4))
	self:SetText("")
	self._hover = 0
end

function FBTN:Think()
	UI.HoverStep(self, 14, (self:GetActive() or self:IsHovered()) and 1 or 0)
end

function FBTN:Paint(intW, intH)
	local S = UI.S
	local C = UI.C
	local active = self:GetActive()
	local hv = self._hover

	if active then
		draw.RoundedBox(S(4), S(2), S(2), intW - S(4), intH - S(4), SC.PC.redSoft)
		surface.SetDrawColor(C.redFocus)
		surface.DrawOutlinedRect(S(2), S(2), intW - S(4), intH - S(4), 1)
	elseif hv > 0.02 then
		surface.SetDrawColor(255, 248, 240, math.floor(8 * hv))
		surface.DrawRect(S(2), S(2), intW - S(4), intH - S(4))
	end

	local label = SL:GetPhrase(self:GetName() or "")
	draw.SimpleText(label, "LD.Caption", intW * 0.5, intH * 0.5, active and C.text or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return true
end

function FBTN:PerformLayout()
	local parent = self:GetParent()
	if not IsValid(parent) then return end
	self:SetWide(math.floor(parent:GetWide() / 3) - UI.S(8))
end

function FBTN:DoClick()
	surface.PlaySound("ui/buttonclick.wav")
	self:ChangeState(not self:GetActive())
end

function FBTN:ChangeState(bActive)
	local bar = self.FilterBar
	if not IsValid(bar) then return end

	local scroll
	local root = bar.Root
	if IsValid(root) and IsValid(root.List) then
		scroll = root.List
	end
	if not IsValid(scroll) then return end

	self:SetActive(bActive)
	if bActive then
		table.insert(scroll.tblFilters, self:GetName())
	else
		table.RemoveByValue(scroll.tblFilters, self:GetName())
	end
	scroll:Populate()
end

vgui.Register("Suggestions:FilterButton", FBTN, "DButton")

