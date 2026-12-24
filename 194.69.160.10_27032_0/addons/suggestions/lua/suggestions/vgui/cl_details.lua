-- oink.industries
-- lua source: addons/suggestions/lua/suggestions/vgui/cl_details.lua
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

local PANEL = {}

function PANEL:Init()
	if not UI then return end
	local S = UI.S
	local C = UI.C

	self:Dock(FILL)
	self._hasData = false

	self.Header = self:Add("DPanel")
	self.Header:Dock(TOP)
	self.Header:SetTall(S(56))
	self.Header:DockMargin(S(12), S(12), S(12), 0)
	self.Header.Paint = function(this, intW, intH)
		if not self.tblData then return end

		local accent = select(1, SC.StateAccent(self.strState))
		draw.SimpleText(UI.Truncate(self.strTitle or "", "LD.Subhead", intW - S(120)), "LD.Subhead", intW * 0.5, S(8), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText(SL:GetPhrase("Status") .. " // " .. SL:GetPhrase(self.strState or "Active"), "LD.Overline", intW * 0.5, S(34), accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	self.UpVote = self.Header:Add("DButton")
	self.UpVote:SetSize(S(36), S(36))
	self.UpVote:SetPos(0, S(10))
	self.UpVote:SetText("")
	self.UpVote._hover = 0
	self.UpVote.Think = function(this)
		UI.HoverStep(this, 14, this:IsHovered() and 1 or 0)
	end
	self.UpVote.Paint = function(this, intW, intH)
		local a = math.floor(150 + this._hover * 80)
		surface.SetDrawColor(C.ok.r, C.ok.g, C.ok.b, a)
		surface.SetMaterial(SC.Materials["UpVote"])
		surface.DrawTexturedRect(0, 0, intW, intH)
		draw.SimpleText(tostring(self.intUpVotes or 0), "LD.Caption", intW * 0.5, intH * 0.55, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end
	self.UpVote.DoClick = function()
		if not self.intID then return end
		surface.PlaySound("ui/buttonclick.wav")
		net.Start("Suggestions.Upvote")
			net.WriteUInt(self.intID, 12)
		net.SendToServer()
	end

	self.DownVote = self.Header:Add("DButton")
	self.DownVote:SetSize(S(36), S(36))
	self.DownVote:SetText("")
	self.DownVote._hover = 0
	self.DownVote.Think = function(this)
		UI.HoverStep(this, 14, this:IsHovered() and 1 or 0)
	end
	self.DownVote.Paint = function(this, intW, intH)
		local a = math.floor(150 + this._hover * 80)
		surface.SetDrawColor(C.err.r, C.err.g, C.err.b, a)
		surface.SetMaterial(SC.Materials["DownVote"])
		surface.DrawTexturedRect(0, 0, intW, intH)
		draw.SimpleText(tostring(self.intDownVotes or 0), "LD.Caption", intW * 0.5, intH * 0.55, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end
	self.DownVote.PerformLayout = function(this)
		this:SetPos(self.Header:GetWide() - S(36), S(10))
	end
	self.DownVote.DoClick = function()
		if not self.intID then return end
		surface.PlaySound("ui/buttonclick.wav")
		net.Start("Suggestions.Downvote")
			net.WriteUInt(self.intID, 12)
		net.SendToServer()
	end

	self.Footer = self:Add("Suggestions:Footer")
	self.Footer:Dock(BOTTOM)
	self.Footer:DockMargin(S(8), 0, S(8), S(8))
	self.Footer.Details = self

	self.Attachments = self:Add("Suggestions:Attachments")
	self.Attachments:Dock(BOTTOM)
	self.Attachments:DockMargin(S(8), 0, S(8), S(4))
	self.Attachments.Details = self

	self.Meta = self:Add("DPanel")
	self.Meta:Dock(BOTTOM)
	self.Meta:SetTall(S(28))
	self.Meta:DockMargin(S(16), 0, S(16), S(4))
	self.Meta.Paint = function(_, intW, intH)
		if not self.tblData then return end
		draw.SimpleText(SL:GetPhrase("By") .. "  " .. (self.strCreatorName or "?"), "LD.Caption", 0, intH * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local scroll = vgui.Create("DScrollPanel", self)
	scroll:Dock(FILL)
	scroll:DockMargin(S(12), S(8), S(12), S(8))
	UI.StyleScroll(scroll)
	self.Scroll = scroll

	self.Desc = scroll:Add("DLabel")
	self.Desc:Dock(TOP)
	self.Desc:SetAutoStretchVertical(true)
	self.Desc:SetContentAlignment(7)
	self.Desc:SetText("")
	self.Desc:SetFont("LD.Body")
	self.Desc:SetTextColor(C.text)
	self.Desc:SetWrap(true)

	self:SetContentVisible(false)
end

function PANEL:Paint(intW, intH)
	local S = UI.S
	local C = UI.C
	local accent = select(1, SC.StateAccent(self.strState))

	draw.RoundedBox(S(6), 0, 0, intW, intH, C.inset)
	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(0, 0, intW, intH, 1)

	if not self._hasData then
		draw.SimpleText(SL:GetPhrase("Empty"), "LD.Body", intW * 0.5, intH * 0.5, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	surface.SetDrawColor(accent)
	surface.DrawRect(0, 0, S(3), intH)
end

function PANEL:SetContentVisible(b)
	if IsValid(self.Header) then self.Header:SetVisible(b) end
	if IsValid(self.Scroll) then self.Scroll:SetVisible(b) end
	if IsValid(self.Meta) then self.Meta:SetVisible(b) end
	if IsValid(self.Footer) then self.Footer:SetVisible(b) end
	if IsValid(self.Attachments) then self.Attachments:SetVisible(b) end
end

function PANEL:ClearView()
	self._hasData = false
	self.tblData = nil
	self.intID = nil
	self:SetContentVisible(false)
end

function PANEL:SetUp(tblData)
	self._hasData = true
	self.tblData = tblData
	self.intID = tblData.intID
	self.strTitle = tblData.strTitle
	self.strDesc = tblData.strDescription
	self.intUpVotes = tblData.intUpvotes
	self.intDownVotes = tblData.intDownvotes
	self.strState = tblData.strState
	self.strCreatorName = tblData.strAuthor
	self.strCreatorSID64 = tblData.strSID64
	self.tblAttachments = tblData.tblAttachments or {}

	self:SetContentVisible(true)
	self.Desc:SetText(self.strDesc or "")
	self.Footer.Root = self.Root
	self.Footer:CreateButtons()
	self.Attachments:AddAttachmentList(self.tblAttachments)
end

vgui.Register("Suggestions:Details", PANEL, "DPanel")

--------------------------------------------------------------------
local ATTS = {}
AccessorFunc(ATTS, "attachment_list", "AttachmentList")

function ATTS:Init()
	self:SetTall(UI.S(40))
end

function ATTS:AddAttachmentList(tblAttachments)
	tblAttachments = tblAttachments or {}
	if #tblAttachments == 0 then
		self:SetVisible(false)
		return
	end

	self:SetVisible(true)
	self:Clear()

	for intID, strLink in ipairs(tblAttachments) do
		self:AddAttachment(intID, strLink)
	end
end

function ATTS:AddAttachment(intID, strLink)
	local btn = self:Add("Suggestions:Attachment")
	btn:SetLink(strLink)
	btn:SetID(intID)
	btn.Details = self.Details or self:GetParent()
end

vgui.Register("Suggestions:Attachments", ATTS, "EditablePanel")

--------------------------------------------------------------------
local ATT = {}
AccessorFunc(ATT, "attachment_link", "Link")
AccessorFunc(ATT, "attachment_id", "ID")

function ATT:Init()
	self:SetText("")
	self:Dock(LEFT)
	self:DockMargin(UI.S(4), UI.S(4), UI.S(4), UI.S(4))
	self._hover = 0
end

function ATT:Think()
	UI.HoverStep(self, 14, self:IsHovered() and 1 or 0)
end

function ATT:Paint(intW, intH)
	local S = UI.S
	local C = UI.C
	local hv = self._hover

	draw.RoundedBox(S(4), 0, 0, intW, intH, C.void)
	surface.SetDrawColor(255, 248, 240, math.floor(14 + hv * 20))
	surface.DrawOutlinedRect(0, 0, intW, intH, 1)
	draw.SimpleText(SL:GetPhrase("Attachment") .. " #" .. tostring(self:GetID() or 0), "LD.Caption", intW * 0.5, intH * 0.5, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return true
end

function ATT:PerformLayout()
	local details = self.Details
	local n = (IsValid(details) and details.tblAttachments and #details.tblAttachments) or 1
	self:SetWide(math.floor(self:GetParent():GetWide() / math.max(n, 1)) - UI.S(10))
end

function ATT:DoClick()
	surface.PlaySound("ui/buttonclick.wav")
	gui.OpenURL(self:GetLink())
end

vgui.Register("Suggestions:Attachment", ATT, "DButton")

--------------------------------------------------------------------
local FOOT = {}

function FOOT:Init()
	self:SetTall(UI.S(44))
	self.tblButtons = {}
end

function FOOT:CreateButtons()
	local details = self.Details
	if not IsValid(details) or not details.strCreatorSID64 then return end

	self.tblButtons = {}
	self:Clear()

	local isStaff = SC.IsStaff()
	local isOwner = LocalPlayer():SteamID64() == details.strCreatorSID64
	local root = self.Root or details.Root

	local actions = {
		{
			name = "Accept",
			variant = "ok",
			visible = isStaff,
			run = function()
				net.Start("Suggestions.Accept")
					net.WriteUInt(details.intID, 12)
				net.SendToServer()
			end,
		},
		{
			name = "Edit",
			variant = "secondary",
			visible = isOwner or isStaff,
			run = function()
				if not IsValid(root) then return end
				root:SetVisible(false)
				SC.OpenSubmit(root, true, details.intID, {
					details.strTitle,
					details.strDesc,
					details.tblAttachments,
				})
			end,
		},
		{
			name = "Deny",
			variant = "primary",
			visible = isStaff,
			confirm = true,
			run = function()
				net.Start("Suggestions.Deny")
					net.WriteUInt(details.intID, 12)
				net.SendToServer()
			end,
		},
		{
			name = "Remove",
			variant = "primary",
			visible = isOwner or isStaff,
			confirm = true,
			run = function()
				net.Start("Suggestions.Remove")
					net.WriteUInt(details.intID, 12)
				net.SendToServer()
				if IsValid(root) and root.HideDetails then
					root:HideDetails()
				end
			end,
		},
	}

	for _, action in ipairs(actions) do
		if not action.visible then continue end

		local btn = UI.Button(self, SL:GetPhrase(action.name), action.variant, function()
			if action.confirm and IsValid(root) then
				UI.Confirm(root, SL:GetPhrase(action.name), SL:GetPhrase(action.name) .. " ?", function()
					action.run()
				end)
			else
				action.run()
			end
		end)
		btn:Dock(LEFT)
		btn:DockMargin(UI.S(4), UI.S(4), UI.S(4), UI.S(4))
		self.tblButtons[#self.tblButtons + 1] = btn
	end

	if #self.tblButtons == 0 then
		self:SetVisible(false)
	else
		self:SetVisible(true)
	end
end

function FOOT:PerformLayout(intW)
	self.intW = intW
	self:CalculateButtonsSizes()
end

function FOOT:CalculateButtonsSizes()
	if #self.tblButtons == 0 or not self.intW then return end
	local intWide = math.floor(self.intW / #self.tblButtons) - UI.S(10)
	for _, button in ipairs(self.tblButtons) do
		button:SetWide(intWide)
	end
end

vgui.Register("Suggestions:Footer", FOOT, "EditablePanel")

