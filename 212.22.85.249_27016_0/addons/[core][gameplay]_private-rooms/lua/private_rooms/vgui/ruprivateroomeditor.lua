-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/vgui/ruprivateroomeditor.lua
---@class RuPrivateRoomEditor : PANEL, CLibLego
---@field preview DImage
---@field name DLabel
---@field privateBtn DImageButton
---@field description RuPrivateRoomEditorTextField
---@field maxPlayers RuPrivateRoomEditorTextField
---@field ownerName DLabel
---@field changeOwner DImageButton
---@field god DCheckBoxLabel
---@field leave DImageButton
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

PANEL.IsRow = false

function PANEL:SetReadOnly(readOnly)
	self.description:SetReadOnly(readOnly)
	self.maxPlayers:SetReadOnly(readOnly)
	self.privateBtn:SetEnabled(not readOnly)
	self.changeOwner:SetVisible(not readOnly)
	self.god:SetEnabled(not readOnly)
end

---@param room ru_private_room
function PANEL:SetRoom(room)
	self:RequestResize()
	self:SetReadOnly(room:GetRoomOwner() ~= LocalPlayer())

	self.preview:SetImage(room:GetRoomConfig().preview)

	self.name:SetText(room:GetRoomConfig().name)

	self.description:SetValue(room:GetDescription())

	self.maxPlayers:SetValue(tostring(room:GetMaxPlayers()))

	self.god:SetChecked(room:GetForceGod())

	self.privateBtn:SetImage(room:GetPrivate() and "icon16/lock.png" or "icon16/world.png")
	self.privateBtn:SetTooltip(
		room:GetPrivate() and "Сделать публичным" or "Сделать приватным"
	)

	if room:GetOwnerSteamID64() then
		steamworks.RequestPlayerInfo(room:GetOwnerSteamID64() --[[@cast -?]], function(nick)
			self.ownerName:SetText("Владелец:" .. nick)
		end)
	end

	---@diagnostic disable-next-line: unused
	---@param newDesc string
	function self.description:OnApply(newDesc)
		room:RequestModifyDescription(newDesc, function(err)
			if err == "too_long" then
				notification.AddLegacy("Описание слишком длинное!", NOTIFY_ERROR, 10)
			end
		end)
	end

	---@diagnostic disable-next-line: unused
	---@param newMax integer
	function self.maxPlayers:OnApply(newMax)
		room:RequestModifyMaxPlayers(newMax)
	end

	---@diagnostic disable-next-line: undefined-field
	function self.changeOwner.DoClick()
		local menu = DermaMenu()

		local cnt = 0

		for _, ply in player.Iterator() do
			---@cast ply Player

			if ply ~= LocalPlayer() and ply:GetPrivateRoom() == room then
				cnt = cnt + 1

				menu:AddOption(ply:Nick(), function()
					room:RequestModifyOwner(ply, function(err)
						if not IsValid(ply) then
							notification.AddLegacy("Игрок уже вышел!", NOTIFY_ERROR, 5)
						elseif err == "not_in_room" then
							notification.AddLegacy(
								"Сначала дайте доступ к комнате игроку "
									.. ply:Nick()
									.. " чтобы передать ему права",
								NOTIFY_ERROR,
								10
							)
						end
					end)
				end)
			end
		end

		if cnt == 0 then
			menu:AddOption("Вы один."):SetEnabled(false)
		end

		menu:Open()
	end

	---@diagnostic disable-next-line: unused, undefined-field
	function self.god:OnChange(checked)
		room:RequestModifyForceGod(checked)
	end

	---@diagnostic disable-next-line: undefined-field
	function self.privateBtn.DoClick()
		room:RequestModifyPrivate(not room:GetPrivate())
	end

	---@diagnostic disable-next-line: undefined-field
	function self.leave.DoClick()
		local function leave()
			room:RequestLeave()
		end

		if room:GetRoomOwner() ~= LocalPlayer() then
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

	---@param changedRoom ru_private_room
	---@param name PrivateRooms.ChangedNetvarName
	---@param newValue any
	hook.Add("PrivateRoomNetvarChanged", self, function(_, changedRoom, name, newValue)
		if not self:IsVisible() then
			return
		end

		if room ~= changedRoom then
			return
		end

		if not IsValid(room) then
			return
		end

		if name == "RoomOwner" then
			self:SetReadOnly(newValue ~= LocalPlayer())

			if IsValid(newValue) then
				steamworks.RequestPlayerInfo(room:GetOwnerSteamID64() --[[@cast -?]], function(nick)
					self.ownerName:SetText("Владелец:" .. nick)
				end)
			end
		elseif name == "Description" then
			self.description:SetValue(newValue)
		elseif name == "MaxPlayers" then
			self.maxPlayers:SetValue(tostring(newValue))
		elseif name == "ForceGod" then
			self.god:SetChecked(newValue)
		elseif name == "Private" then
			self.privateBtn:SetImage(newValue and "icon16/lock.png" or "icon16/world.png")
			self.privateBtn:SetTooltip(
				newValue and "Сделать публичным" or "Сделать приватным"
			)
		end
	end)

	hook.Add("PrivateRoomPlayerSlotAllowedChanged", self, function(_, changedRoom)
		if room == changedRoom then
			-- TODO:
		end
	end)
end

---@param dark boolean
function PANEL:SetDark(dark)
	self.name:SetDark(dark)
	self.description:SetDark(dark)
	self.maxPlayers:SetDark(dark)
	self.ownerName:SetDark(dark)
	self.god:SetDark(dark)
end

---@protected
function PANEL:PerformLayout(w, h)
	self.Spacing = ScreenScale(2)

	for _, panel in ipairs({ self.name, self.ownerName, self.god }) do
		panel:SetFont(surface.QuickFont("Roboto", math.max(12, ScreenScaleH(6))))
	end

	CLibLego.PerformLayout(self, w, h)
end

---@private
function PANEL:Init()
	self:AddElements({
		{ "DImage", Key = "preview", Rules = { InheritLength = { CrossAxisProportion = 1 } } },
		{
			"row",
			Key = "infoRow",
			Elements = {
				{
					"column",
					Spacing = 4,
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
					Elements = {
						{ "DLabel", Key = "name", Rules = { InheritLength = { SizeToContents = true } } },
						{ "DImageButton", 16, Key = "privateBtn", Rules = { Pos = { Y = 0.5, H = 16 } } },
					},
				},
				{
					"RuPrivateRoomEditorTextField",
					Key = "description",
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
				},
				{
					"RuPrivateRoomEditorTextField",
					Key = "maxPlayers",
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
				},
				{ "DCheckBoxLabel", Key = "god", Rules = { InheritLength = true } },
				{
					"column",
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
					Elements = {
						{
							"DLabel",
							Key = "ownerName",
							Rules = { InheritLength = { SizeToContents = true }, Pos = { Y = 0.5 } },
						},
						{ "DImageButton", 16, Key = "changeOwner", Rules = { Pos = { Y = 0.5, H = 16 } } },
					},
				},
			},
		},
		{ "DImageButton", 24, Key = "leave" },
	})

	self.description:SetLabel("Описание:")
	self.maxPlayers:SetLabel("Макс. игроков:")

	self.maxPlayers:SetNumeric("integer")

	self.changeOwner:SetImage("icon16/group_key.png")
	self.changeOwner:SetTooltip("Передать владельца комнаты")

	self.god:SetText("Режим бога")

	self.leave:SetStretchToFit(false)
	self.leave:SetPaintBackground(true)
	self.leave:SetIcon("icon16/door_out.png")
	self.leave:SetTooltip("Выйти из комнаты")
end

vgui.Register("RuPrivateRoomEditor", PANEL, "CLibLego")

