-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/vgui/ruprivateroomlist.lua
---@class RuPrivateRoomList : PANEL, DScrollPanel
---@field canvas CLibLego
---
---@field previews { [ru_private_room]?: RuPrivateRoomPreview }
---@field dark boolean
local PANEL = {}

PANEL.dark = false

local DScrollPanel = baseclass.Get("DScrollPanel") --[[@as PANEL]]

---@param dark boolean
function PANEL:SetDark(dark)
	self.dark = dark

	self:Update()
end

function PANEL:Update()
	self.canvas:Clear()

	self.previews = {}

	PrivateRooms:rebuildList()

	---@type CLibLego?
	local row

	for _, room in ipairs(PrivateRooms.list) do
		---@type CLibLego.Element.Panel<RuPrivateRoomPreview>
		local element = {
			"RuPrivateRoomPreview",
			Rules = { InheritLength = { CrossAxis = true } },
			---@param preview RuPrivateRoomPreview
			OnSetup = function(preview)
				preview:SetRoom(room)
				preview:SetDark(self.dark)

				self.previews[room] = preview
			end,
		}

		if not row then
			-- left

			self.canvas:AddElements({
				{
					"column",
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
					Spacing = 4,
					Elements = { element },
					OnSetup = function(newRow)
						row = newRow
					end,
				},
			})
		else
			-- right

			row:AddElements({ element })

			row = nil
		end
	end

	if row then
		row:AddElements({ "*space*" })
	end

	self:InvalidateLayout()
end

---@protected
function PANEL:Think()
	if #PrivateRooms.configs == #PrivateRooms.list then
		return
	end

	self:Rebuild()
end

---@protected
function PANEL:PerformLayout(w, h)
	for _, preview in pairs(self.previews) do
		---@cast preview RuPrivateRoomPreview

		preview:SetTall(math.max(64, ScreenScaleH(32)))
		preview:DockMargin(0, 0, 0, ScreenScaleH(4))
	end

	DScrollPanel.PerformLayout(self, w, h)
end

---@private
function PANEL:Init()
	self.canvas = self:Add("CLibLego") --[[@as CLibLego]]
	self.canvas.AutoStretch = true
	self.canvas.Spacing = 4
	self.canvas:Dock(TOP --[[@as DOCK]])

	self:Update()

	---@param room ru_private_room
	hook.Add("OnEntityCreated", self, function(_, room)
		timer.Simple(0, function()
			if IsValid(room) and room.IsRuPrivateRoom then
				self:Update()
			end
		end)
	end)
end

vgui.Register("RuPrivateRoomList", PANEL, "DScrollPanel")

