-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/vgui/ruprivateroomplayerallowlist.lua
---@class RuPrivateRoomPlayerAllowList : PANEL, CLibLego
---@field search DTextEntry
---@field scroll DScrollPanel
---@field update DButton
---
---@field canvas CLibLego
---
---@field plyToRow { [Player]?: CLibLego }
---@field room ru_private_room
---@field dark boolean
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

PANEL.dark = false

PANEL.IsRow = true

---@param needle string
function PANEL:Search(needle)
	needle = needle:lower()

	for ply, row in pairs(self.plyToRow) do
		---@cast ply Player
		---@cast row CLibLego

		local visible = IsValid(ply)
			and (
				needle == ""
				or ply:Nick():lower():find(needle) ~= nil
				or ply:SteamID64():find(needle) ~= nil
				or ply:SteamID():lower():find(needle) ~= nil
			)

		row:SetVisible(visible)
	end

	self.canvas:RequestResize()
end

---@param dark boolean
function PANEL:SetDark(dark)
	self.dark = dark

	self:Rebuild()
end

---@param room ru_private_room
function PANEL:SetRoom(room)
	self.room = room

	self:Rebuild()
end

function PANEL:Rebuild()
	local list = self

	self.canvas:Clear()

	self.plyToRow = {}

	self:RequestResize()

	if not IsValid(self.room) then
		return
	end

	for _, ply in player.Iterator() do
		---@cast ply Player

		if ply ~= LocalPlayer() then
			---@type DImage
			local img

			---@type CLibLego
			local row

			local function update()
				local allowed = list.room:IsPlayerSlotAllowed(ply)

				img:SetImage(allowed and "icon16/accept.png" or "icon16/stop_cross.png")

				row:SetTooltip(
					allowed and "Запретить заходить в комнату"
						or "Разрешить заходить в комнату"
				)
			end

			self.canvas:AddElementsAndExportTo({
				{
					"column",
					Spacing = 4,
					Key = ply,
					Elements = {
						{
							"DImage",
							16,
							Rules = { Pos = { H = 16, Y = 0.5 } },
							---@param img_ DImage
							OnSetup = function(img_)
								img = img_

								img_:SetMouseInputEnabled(false)

								hook.Add("PrivateRoomPlayerSlotAllowedChanged", img_, function(_, room, _, updatedPly)
									if list:IsVisible() and room == list.room and ply == updatedPly then
										update()
									end
								end)
							end,
						},
						{
							"AvatarImage",
							Rules = { InheritLength = { CrossAxisProportion = 1 } },
							---@param avatar AvatarImage
							OnSetup = function(avatar)
								avatar:SetMouseInputEnabled(false)
								avatar:SetPlayer(ply, 128)
							end,
						},
						{
							"DLabel",
							---@param label DLabel
							OnSetup = function(label)
								label:SetMouseInputEnabled(false)
								label:SetText(ply:Nick())
								label:SetDark(list.dark)
							end,
						},
					},
					---@param row_ CLibLego
					OnSetup = function(row_)
						row = row_
						list.plyToRow[ply] = row_

						row_:SetCursor("hand")

						---@diagnostic disable-next-line: unused
						function row_:OnMousePressed(mouse)
							if mouse == MOUSE_LEFT then
								list.room:RequestAllowPlayer(ply, not list.room:IsPlayerSlotAllowed(ply))
							end

							return true
						end
					end,
				},
			}, self)

			update()
		end
	end

	self:Search(self.search:GetValue())
end

---@protected
function PANEL:PerformLayout(w, h)
	self.canvas.Spacing = ScreenScaleH(2)

	for ply in pairs(self.plyToRow) do
		self.ElementStateByKey[ply].Length = math.min(32, ScreenScaleH(16))
	end

	for _, panel in ipairs({ self.search, self.update }) do
		panel:SetFont(surface.QuickFont("Roboto", math.max(12, ScreenScaleH(6))))
	end

	CLibLego.PerformLayout(self, w, h)
end

---@private
function PANEL:Init()
	self.plyToRow = {}

	self:AddElements({
		{ "DTextEntry", Key = "search", Rules = { InheritLength = true } },
		{ "DScrollPanel", Key = "scroll" },
		{ "DButton", Key = "update", Rules = { InheritLength = true } },
	})

	self.search:SetPlaceholderText("поиск...")

	---@diagnostic disable-next-line: undefined-field
	function self.search.OnChange()
		self:Search(self.search:GetValue())
	end

	self.canvas = self.scroll:Add("CLibLego") --[[@as CLibLego]]
	self.canvas:Dock(TOP --[[@as DOCK]])
	self.canvas.AutoStretch = true

	self.update:SetText("Обновить")
	self.update:SetIcon("icon16/arrow_refresh.png")

	---@diagnostic disable-next-line: undefined-field
	function self.update.DoClick()
		self:Rebuild()
	end
end

vgui.Register("RuPrivateRoomPlayerAllowList", PANEL, "CLibLego")

