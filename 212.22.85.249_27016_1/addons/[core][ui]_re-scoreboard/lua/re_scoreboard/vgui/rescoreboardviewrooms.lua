-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardviewrooms.lua
---@class ReScoreboardViewRooms : PANEL, CLibLego
---@field editor CLibLego
---@field settings RuPrivateRoomEditor
---@field allowList RuPrivateRoomPlayerAllowList
---@field list RuPrivateRoomList
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

---@param dark boolean
function PANEL:SetDark(dark)
	self.settings:SetDark(dark)
	self.allowList:SetDark(dark)
	self.list:SetDark(dark)
end

---@protected
function PANEL:PerformLayout(w, h)
	self.Spacing = ScreenScaleH(8)

	self.editor.Spacing = ScreenScale(4)
	self.ElementStateByKey.editor.Length = math.min(192, ScreenScaleH(96))

	CLibLego.PerformLayout(self, w, h)
end

---@protected
function PANEL:Think()
	local wantedEditorVisibility = self.settings:IsVisible() and self.allowList:IsVisible()

	if self.editor:IsVisible() ~= wantedEditorVisibility then
		self.editor:SetVisible(wantedEditorVisibility)

		self:RequestResize()
	end
end

---@private
function PANEL:Init()
	self:AddElements({
		{
			"column",
			Key = "editor",
			Elements = {
				{ "RuPrivateRoomEditor", Key = "settings" },
				{ "RuPrivateRoomPlayerAllowList", Key = "allowList" },
			},
		},
		{ "RuPrivateRoomList", Key = "list" },
	})

	local lpRoom = LocalPlayer():GetPrivateRoom()

	if IsValid(lpRoom) then
		---@cast lpRoom -?

		self.settings:SetRoom(lpRoom)
		self.allowList:SetRoom(lpRoom)
	else
		self.settings:Hide()
		self.allowList:Hide()
	end

	---@param ply Player
	---@param newRoom ru_private_room
	hook.Add("PlayerPrivateRoomChanged", self, function(_, ply, newRoom)
		if ply ~= LocalPlayer() then
			return
		end

		self:RequestResize()

		if not IsValid(newRoom) then
			self.settings:Hide()
			self.allowList:Hide()
		else
			self.settings:Show()
			self.settings:SetRoom(newRoom)

			self.allowList:Show()
			self.allowList:SetRoom(newRoom)
		end
	end)

	hook.Add("PostCleanupMap", self, function()
		timer.Simple(0, function()
			if IsValid(self) then
				self.settings:Hide()
				self.allowList:Hide()
			end
		end)
	end)
end

vgui.Register("ReScoreboardViewRooms", PANEL, "CLibLego")

