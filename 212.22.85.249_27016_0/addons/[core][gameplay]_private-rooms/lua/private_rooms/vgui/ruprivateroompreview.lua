-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/vgui/ruprivateroompreview.lua
---@class RuPrivateRoomPreview : PANEL, CLibLego
---@field preview DImage
---
---@field infoRow CLibLego
---@field name DLabel
---@field status CLibLego
---@field description DLabel
---@field ownerName DLabel
---
---@field roomSizeColumn CLibLego
---@field roomSizeImage DImage
---@field roomSizeLabel DLabel
---@field playerCount DButton
---
---@field action DImageButton # join/leave
---
---@field roomId? integer
---@field room ru_private_room
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as CLibLego]]

PANEL.IsRow = false

function PANEL:SetDark(state)
	self.name:SetDark(state)
	self.description:SetDark(state)
	self.ownerName:SetDark(state)
	self.roomSizeLabel:SetDark(state)
	self.playerCount:SetDark(state)
end

function PANEL:UpdateDescripton()
	self.infoRow:RequestResize()

	self.description:SetText(self.room:GetDescription())
end

function PANEL:UpdateOwnerName()
	self.infoRow:RequestResize()

	local ownerSid64 = self.room:GetOwnerSteamID64()

	if not ownerSid64 then
		self.ownerName:SetText("свободно")
		self.ownerName:SetTextColor(Color(50, 180, 50) --[[@as Color]])
	else
		-- it's ok
		self.ownerName:SetTextColor(nil --[[@as Color]])

		steamworks.RequestPlayerInfo(ownerSid64, function(name)
			if IsValid(self) then
				self.ownerName:SetText(name)
			end
		end)
	end
end

function PANEL:UpdateAction()
	self:RequestResize()

	local lpIsInRoom = IsValid(LocalPlayer():GetPrivateRoom())

	if not self.room:IsOccupied() then
		self.action:SetImage("icon16/door.png")
		self.action:SetTooltip("Зарезервировать")
		self.action:SetEnabled(not lpIsInRoom)

		---@diagnostic disable-next-line: undefined-field
		function self.action.DoClick()
			self.room:RequestRent(function(err)
				if err == "restricted_group" then
					notification.AddLegacy(
						"У тебя нету специальной группы чтобы зарезервировать эту комнату",
						NOTIFY_ERROR,
						5
					)
				elseif err == "has_entities" then
					notification.AddLegacy(
						"Тебе нельзя зарезервировать эту комнату",
						NOTIFY_ERROR,
						5
					)
				elseif err == "hook" then
					notification.AddLegacy(
						"Тебе нельзя зарезервировать эту комнату",
						NOTIFY_ERROR,
						5
					)
				end
			end)
		end
	elseif LocalPlayer():GetPrivateRoom() == self.room then
		self.action:SetIcon("icon16/door_out.png")
		self.action:SetTooltip("Выйти")
		self.action:SetEnabled(true)

		local function leave()
			self.room:RequestLeave()
		end

		---@diagnostic disable-next-line: undefined-field
		function self.action.DoClick()
			if self.room:GetRoomOwner() ~= LocalPlayer() then
				leave()
			else
				Derma_Query(
					"Ты владелец этой комнаты. Ты действительно хочешь выйти?",
					"Выход из комнаты",
					"Выйти",
					leave,
					"Остаться"
				)
			end
		end
	else
		self.action:SetIcon("icon16/door_in.png")
		self.action:SetTooltip("Войти")
		self.action:SetEnabled(
			(not self.room:GetPrivate() or self.room:IsPlayerSlotAllowed(LocalPlayer())) and not lpIsInRoom
		)

		---@diagnostic disable-next-line: undefined-field
		function self.action.DoClick()
			self.room:RequestJoin(function(err)
				if err == "hook" then
					notification.AddLegacy("Тебе нельзя зайти в эту комнату", NOTIFY_ERROR, 5)
				elseif err == "not_allowed" then
					notification.AddLegacy(
						"Тебе не разрешали заходить в эту комнату",
						NOTIFY_ERROR,
						5
					)
				elseif err == "max_players" then
					notification.AddLegacy("Комната переполнена", NOTIFY_ERROR, 5)
				end
			end)
		end
	end
end

function PANEL:UpdatePlayersCount()
	self.roomSizeColumn:RequestResize()

	local joinedCnt = self.room:CountJoinedPlayers()
	local allowedCnt = self.room:CountAllowedPlayers() - joinedCnt
	local max = self.room:GetMaxPlayers() == 0 and "∞" or self.room:GetMaxPlayers()

	if allowedCnt == 0 then
		self.playerCount:SetText(("%d/%s"):format(joinedCnt, max))
	else
		self.playerCount:SetText(("%d+%d/%s"):format(joinedCnt, allowedCnt, max))
	end
end

function PANEL:UpdateStatus()
	self.status:RequestResize()
	self.status:Clear()

	---@type { [1]: string, [2]: string }[]
	local statuses = {}

	if self.room:GetForceGod() then
		table.insert(statuses, { "icon16/heart.png", "Бессмертие" })
	end

	if self.room:GetPrivate() then
		table.insert(statuses, { "icon16/lock.png", "Приватная" })
	end

	for _, status in ipairs(statuses) do
		self.status:AddElements({
			{
				"DImage",
				16,
				Rules = { Pos = { H = 16, Y = 0.5 } },
				---@param img DImage
				OnSetup = function(img)
					img:SetMouseInputEnabled(true)
					img:SetImage(status[1])
					img:SetTooltipDelay(0)
					img:SetTooltip(status[2])
				end,
			},
		})
	end
end

---@param room ru_private_room
function PANEL:SetRoom(room)
	self.roomId = room:GetId()
	self.room = room

	local cfg = room:GetRoomConfig()

	if cfg.size == "small" then
		self.roomSizeImage:SetImage("icon16/package.png")
		self.roomSizeLabel:SetText("Маленькая")
	elseif cfg.size == "medium" then
		self.roomSizeImage:SetImage("icon16/map.png")
		self.roomSizeLabel:SetText("Средняя")
	else --if cfg.size == "large" then
		self.roomSizeImage:SetImage("icon16/world.png")
		self.roomSizeLabel:SetText("Большая")
	end

	self.preview:SetImage(cfg.preview)
	self.name:SetText(cfg.name)

	self:UpdateDescripton()
	self:UpdateOwnerName()
	self:UpdatePlayersCount()
	self:UpdateStatus()
	self:UpdateAction()

	---@param changedRoom ru_private_room
	---@param name PrivateRooms.ChangedNetvarName
	hook.Add("PrivateRoomNetvarChanged", self, function(_, changedRoom, name)
		if room ~= changedRoom then
			return
		end

		if not IsValid(room) then
			return
		end

		if name == "RoomOwner" then
			self:UpdateOwnerName()
			self:UpdateAction()
		elseif name == "Description" then
			self:UpdateDescripton()
		elseif name == "MaxPlayers" then
			self:UpdatePlayersCount()
		elseif name == "ForceGod" or name == "Private" then
			self:UpdateStatus()
		end
	end)

	hook.Add("PrivateRoomPlayerSlotAllowedChanged", self, function(_, changedRoom)
		if not IsValid(room) then
			return
		end

		if room == changedRoom then
			self:UpdatePlayersCount()
			self:UpdateAction()
		end
	end)

	---@param new ru_private_room
	---@param old ru_private_room
	hook.Add("PlayerPrivateRoomChanged", self, function(_, _, new, old)
		if not IsValid(room) then
			return
		end

		if new == self.room or old == self.room then
			self:UpdatePlayersCount()
		end

		self:UpdateAction()
	end)

	---@diagnostic disable-next-line: undefined-field
	function self.playerCount.DoClick()
		local menu = DermaMenu()

		local players = room:CollectAllAllowedPlayers()

		if #players == 0 then
			menu:AddOption("Нет игроков"):SetEnabled(false)
		else
			for _, ply in ipairs(players) do
				---@cast ply Player

				if IsValid(ply) then
					local opt = menu:AddOption(ply:Nick())
					opt:SetEnabled(false)

					if room:GetRoomOwner() == ply then
						opt:SetIcon("icon16/star.png")
					elseif ply:GetPrivateRoom() == self.room then
						opt:SetIcon("icon16/house.png")
					else
						opt:SetIcon("icon16/accept.png")
					end
				end
			end
		end

		menu:Open()
	end
end

function PANEL:PerformLayout(w, h)
	self.Spacing = ScreenScale(1)
	self.infoRow.Spacing = self.Spacing
	self.roomSizeColumn.Spacing = self.Spacing

	for _, label in ipairs({ self.name, self.playerCount }) do
		label:SetFont(surface.QuickFont("Roboto", math.max(14, ScreenScaleH(7))))
	end

	for _, label in ipairs({ self.description, self.ownerName, self.roomSizeLabel }) do
		label:SetFont(surface.QuickFont("Roboto", math.max(10, ScreenScaleH(5))))
	end

	CLibLego.PerformLayout(self, w, h)
end

---@protected
function PANEL:Think()
	if self.roomId == nil then
		return
	end

	if IsValid(self.room) then
		return
	end

	PrivateRooms:rebuildList()

	local newRoom = PrivateRooms.list[self.roomId]

	if not IsValid(newRoom) then
		return
	end
	---@cast newRoom -?

	print(self, "changing", self.room, "to", newRoom)

	self:SetRoom(newRoom)
end

---@private
function PANEL:Init()
	self:AddElements({
		{ "DImage", Key = "preview", Rules = { InheritLength = { CrossAxisProportion = 1 } } },
		{
			"row",
			Key = "infoRow",
			Rules = { InheritLength = { SizeToContents = { X = true } } },
			Elements = {
				{
					"column",
					Spacing = 4,
					Rules = { InheritLength = { SizeToContents = true } },
					Elements = {
						{ "DLabel", Key = "name", Rules = { InheritLength = { SizeToContents = true } } },
						{
							"column",
							Key = "status",
							Elements = {},
							Rules = { InheritLength = { SizeToContents = true } },
						},
					},
				},
				{ "DLabel", Key = "description", Rules = { InheritLength = { SizeToContents = true } } },
				{ "DLabel", Key = "ownerName", Rules = { InheritLength = { SizeToContents = true } } },
				"*space*",
				{
					"column",
					Key = "roomSizeColumn",
					Rules = { InheritLength = { SizeToContents = true }, Pos = { Y = 1 } },
					Elements = {
						{ "DImage", 16, Key = "roomSizeImage", Rules = { Pos = { Y = 0.5, H = 16 } } },
						{
							"DLabel",
							Key = "roomSizeLabel",
							Rules = { InheritLength = { SizeToContents = true }, Pos = { Y = 0.5 } },
						},
						"*space*",
						{
							"DButton",
							Key = "playerCount",
							Rules = { InheritLength = { SizeToContents = true } },
						},
					},
				},
			},
		},
		"*space*",
		{ "DImageButton", 24, Key = "action" },
	})

	self.action:SetStretchToFit(false)
	self.action:SetPaintBackground(true)

	self.preview:SetImage("icon16/map.png")
	self.name:SetText("*room name*")
	self.description:SetText("*room description*")
	self.ownerName:SetText("*owner name*")
	self.roomSizeImage:SetImage("icon16/arrow_inout.png")
	self.roomSizeLabel:SetText("*room size*")
	self.playerCount:SetText("9/11")
end

vgui.Register("RuPrivateRoomPreview", PANEL, "CLibLego")

