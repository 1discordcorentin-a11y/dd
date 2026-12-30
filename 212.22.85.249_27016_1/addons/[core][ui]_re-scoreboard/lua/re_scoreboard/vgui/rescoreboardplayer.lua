-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardplayer.lua
---@class ReScoreboardPlayer : PANEL, CLibLego
---@field voiceChart ReScoreboardVoiceVolumeChart
---@field avatar AvatarImage
---@field userGroup DImage
---@field prefix ReScoreboardPlayerPrefix
---@field nick ReScoreboardLabel
---@field tags ReScoreboardPlayerTags
---@field roomAt DLabel
---@field roomIcon DImage
---@field room DLabel
---@field roomTooltip DPanel
---@field roomPreview RuPrivateRoomPreview
---@field playTimeIcon DImage
---@field playTime DLabel
---@field killsIcon DImage
---@field kills DLabel
---@field deathsIcon DImage
---@field deaths DLabel
---@field pingIcon DImage
---@field ping DLabel
---@field chatMute DImageButton
---@field chatMuteTooltip ReScoreboardTooltip
---@field voiceVolume ReScoreboardVoiceVolume
---
---@field tooltipCanvas CLibLego
---
---@field persistData ReScoreboardPlayer.PersistData
---
---@field main ReScoreboardMain
---@field player Player
---@field bgColor Color
---@field bgOverrideColor? Color
local PANEL = {}

PANEL.bgColor = Color(230, 230, 230) --[[@as Color]]

---@class ReScoreboardPlayer.PersistData
---@field userGroup? string
---@field nickColor? Color
---@field chatMuted? boolean
---@field voiceMuted? boolean
---@field room? ru_private_room

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

PANEL.IsRow = false

function PANEL:SetPlayer(ply)
	self.player = ply
	self.voiceVolume.player = ply

	self.voiceChart:SetPlayer(ply)
	self.avatar:SetPlayer(ply, 128)

	if IsValid(self.prefix) then
		self.prefix:SetPlayer(ply)
	end

	if IsValid(self.tags) then
		self.tags:SetPlayer(ply)
	end

	if ply == LocalPlayer() then
		if IsValid(self.chatMute) then
			self:ReplaceElement("chatMute", "*space*")
		end

		self:ReplaceElement("voiceVolume", "*space*")
	elseif IsValid(self.chatMute) then
		---@diagnostic disable-next-line: undefined-field, unused
		function self.chatMute:DoClick()
			ply._isLocalChatMuted = not ply._isLocalChatMuted

			if math.random() > 0.5 then
				ReScoreboard:sayRandomFormatted(
					ply._isLocalChatMuted and ReScoreboard.muteMsgs or ReScoreboard.unmuteMsgs,
					ply
				)
			end
		end
	end
end

---@param main ReScoreboardMain
---@param ply Player
function PANEL:Setup(main, ply)
	self.main = main

	if IsValid(self.prefix) then
		self.prefix.main = main
		self.prefix.bgColor = self.bgColor
	end

	self:SetPlayer(ply)
end

function PANEL:OpenQuickActionsMenu()
	if not PAM then
		return
	end

	local cmds = {
		{ "tpto", "Телепортироваться", "icon16/arrow_turn_right.png" },
		{ "tphere", "Телепортировать к себе", "icon16/arrow_down.png" },
		{ "freezeprops", "Заморозить пропы", "icon16/brick_link.png" },
		{ "removeprops", "Удалить пропы", "icon16/brick_delete.png" },
		{ "mute", "Выдать мут", "icon16/keyboard_mute.png" },
		{ "unmute", "Снять мут", "icon16/keyboard_add.png" },
		{ "gag", "Выдать гаг", "icon16/sound_mute.png" },
		{ "ungag", "Снять гаг", "icon16/sound_add.png" },
	}

	local anyCommandsAvailable = false

	for _, cmd in ipairs(cmds) do
		if PAM.syncedCommands[cmd[1]] then
			anyCommandsAvailable = true

			break
		end
	end

	local menu = DermaMenu()

	if not anyCommandsAvailable then
		menu:AddOption("Ни одна команда недоступна :("):SetEnabled(false)
	else
		local ply = self.player

		for _, cmd in ipairs(cmds) do
			local syncedCmd = PAM.syncedCommands[cmd[1]]

			if syncedCmd then
				local firstArgOpts = syncedCmd
					.args
					[1]--[[@cast -?]]
					.opts
				---@cast firstArgOpts PAM.PlayerArgumentOpts

				local multiple = firstArgOpts.multiple

				menu:AddOption(cmd[2], function()
					PAM:requestCommandExecute(cmd[1], multiple and { { ply } } or { ply })
				end):SetIcon(cmd[3])
			end
		end
	end

	menu:Open()
end

function PANEL:OnMousePressed(mouse)
	if mouse == MOUSE_LEFT then
		self.main:ShowPlayerProfile(self.player)
	elseif mouse == MOUSE_RIGHT then
		self:OpenQuickActionsMenu()
	end
end

---@protected
function PANEL:Think()
	if not IsValid(self.player) then
		return
	end

	-- set background color
	do
		if self.player:IsSuperAdmin() then
			self.bgOverrideColor = Color(240, 230, 255)
		elseif self.player:IsAdmin() then
			self.bgOverrideColor = Color(230, 255, 230)
		elseif self.player:GetUserGroup() == "vip" then
			self.bgOverrideColor = Color(255, 255, 230)
		end

		if IsValid(self.prefix) then
			self.prefix.bgColor = self.bgOverrideColor or self.bgColor
		end
	end

	if self.persistData.userGroup ~= self.player:GetUserGroup() then
		local userGroup = self.player:GetUserGroup()
		self.persistData.userGroup = userGroup

		if userGroup == "user" then
			self.userGroup:SetVisible(false)
		else
			self.userGroup:SetVisible(true)

			self.userGroup:SetImage(ReScoreboard.userGroupInfo[userGroup][1])
			self.userGroup:SetTooltipDelay(0)
			self.userGroup:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
			self.userGroup:SetTooltipPanel(
				self.userGroup
					:Add("ReScoreboardTooltip")
					:SetText(ReScoreboard.userGroupInfo[userGroup][2])
					:SetIcon(ReScoreboard.userGroupInfo[userGroup][1])
			)
		end

		self:RequestResize()
	end

	if CustomChat then
		local parts = CustomChat.Tags.byId[self.player:SteamID()]

		if parts then
			local nickColor

			for _, part in ipairs(parts) do
				if part[1] == "NAME_COL" then
					nickColor = Color(part[2], part[3], part[4])

					break
				end
			end

			if self.persistData.nickColor ~= nickColor then
				self.persistData.nickColor = nickColor

				self.nick:SetTextColor(nickColor)

				if ReScoreboard:colorBlendsWith(nickColor, Color(233, 233, 233), 2) < 1 then
					self.nick.drawShadow = {
						color = ReScoreboard:colorContrast(nickColor, Color(233, 233, 233), 4.5),
						font = self.main.fontMdShadow,
						passes = 3,
					}
				else
					self.nick.drawShadow = nil
				end
			end
		end
	end

	if self.nick:GetText() ~= self.player:Nick() then
		self.nick:SetText(self.player:Nick())

		self:RequestResize()
	end

	if IsValid(self.playTime) then
		self.playTime:SetText(("%d ч."):format(self.player:GetTotalPlayTime() / 60 / 60))
	end

	self.kills:SetText(tostring(self.player:Frags()))
	self.deaths:SetText(tostring(self.player:Deaths()))

	do
		local ping = self.player:Ping()

		local clr

		if ping >= 150 then
			clr = Color(150, 50, 50)
		elseif ping >= 100 then
			clr = Color(170, 100, 40)
		elseif ping >= 70 then
			clr = Color(150, 150, 50)
		elseif ping >= 40 then
			clr = Color(125, 150, 50)
		else
			clr = Color(50, 150, 60)
		end

		self.ping:SetText(tostring(ping))
		self.ping:SetTextColor(clr)
	end

	if IsValid(self.chatMute) and self.persistData.chatMuted ~= (self.player._isLocalChatMuted == true) then
		self.persistData.chatMuted = self.player._isLocalChatMuted == true

		self.chatMute:SetImage(self.player._isLocalChatMuted and "icon16/comment_delete.png" or "icon16/comment.png")

		self.chatMuteTooltip:SetText(
			self.player._isLocalChatMuted and "Размутить текстовый чат"
				or "Замутить текстовый чат"
		)
	end

	if IsValid(self.room) and self.persistData.room ~= self.player:GetPrivateRoom() then
		self.persistData.room = self.player:GetPrivateRoom()

		self:RequestResize()

		if not IsValid(self.persistData.room) then
			self.roomAt:Hide()
			self.room:Hide()
			self.roomIcon:Hide()
		else
			---@cast self.persistData.room -?

			self.roomAt:Show()
			self.room:Show()
			self.roomIcon:Show()

			local cfg = self.persistData.room:GetRoomConfig()

			if cfg.size == "small" then
				self.roomIcon:SetImage("icon16/package.png")
			elseif cfg.size == "medium" then
				self.roomIcon:SetImage("icon16/map.png")
			else --if cfg.size == "large" then
				self.roomIcon:SetImage("icon16/world.png")
			end

			self.roomPreview:SetRoom(self.persistData.room)

			self.room:SetText(cfg.name)
		end
	end
end

---@protected
function PANEL:PerformLayout(w, h)
	self.Spacing = ScreenScale(2)

	self.tooltipCanvas.Spacing = ScreenScaleH(1)

	for _, label in pairs({ self.nick, self.roomAt, self.room, self.kills, self.deaths, self.ping, self.playTime }) do
		if IsValid(label) then
			label:SetFont(self.main.fontMd)
		end
	end

	CLibLego.PerformLayout(self, w, h)
end

function PANEL:PaintOver(w, h)
	if self:IsHovered() then
		RNDX.Rect(0, 0, w, h):Rad(4, 4, 4, 4):Color(255, 255, 255, 80):Draw()
	end
end

---@protected
function PANEL:Paint(w, h)
	if cvars.Number("developer") >= 2 then
		surface.SetDrawColor(0, 0, 255)
		surface.DrawRect(0, 0, w, h)
	end

	RNDX.Rect(0, 0, w, h):Rad(4, 4, 4, 4):Color(self.bgOverrideColor or self.bgColor):Draw()
end

---@private
function PANEL:Init()
	self.persistData = {}

	self:SetCursor("hand")

	self.voiceChart = self:Add("ReScoreboardVoiceVolumeChart")
	self.voiceChart:Dock(FILL)
	self.voiceChart:SetZPos(-100)

	self:AddElements({
		{ "AvatarImage", Key = "avatar", Rules = { InheritLength = { CrossAxisProportion = 1 }, Padding = 2 } },
		{
			"DImage",
			16,
			Key = "userGroup",
			Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } },
		},
	})

	if CustomChat then
		self:AddElements({
			{
				"ReScoreboardPlayerPrefix",
				Key = "prefix",
				Rules = { InheritLength = { SizeToContents = { X = true } } },
			},
		})

		self.prefix:SetMouseInputEnabled(false)
	end

	self:AddElements({
		{ "ReScoreboardLabel", Key = "nick", Rules = { InheritLength = { SizeToContents = { X = true } } } },
	})

	if PrivateRooms then
		self:AddElements({
			{ "DLabel", Key = "roomAt", Rules = { InheritLength = { SizeToContents = { X = true } } } },
			{ "DImage", 16, Key = "roomIcon", Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } } },
			{ "DLabel", Key = "room", Rules = { InheritLength = { SizeToContents = { X = true } } } },
		})

		self.roomAt:SetText("@")

		-- HACK: yeah this is fucking horrible
		do
			local row = self

			self.roomTooltip = vgui.Create("DPanel")

			---@diagnostic disable-next-line: unused
			function self.roomTooltip:GetContentSize()
				return row.roomPreview:GetContentSize(), math.max(72, ScreenScaleH(36))
			end

			function self.roomTooltip:SizeToContents()
				self:SetSize(self:GetContentSize())
			end
		end

		self.roomPreview = self.roomTooltip:Add("RuPrivateRoomPreview") --[[@as RuPrivateRoomPreview]]
		self.roomPreview:Dock(FILL --[[@as DOCK]])
		self.roomPreview:SetDark(true)
		self.roomPreview.action:Hide()

		self.roomIcon:SetMouseInputEnabled(false)

		self.room:SetTooltipDelay(0)
		self.room:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
		self.room:SetMouseInputEnabled(true)
		self.room:SetDark(true)
		self.room:SetTooltipPanel(self.roomTooltip)
	end

	if PlayerTags then
		self:AddElements({
			{
				"ReScoreboardPlayerTags",
				Key = "tags",
				Rules = { InheritLength = { SizeToContents = { X = true } } },
			},
		})
	end

	self:AddElements({ "*space*" })

	if
		FindMetaTable("Player")--[[@as Player]]
			.GetTotalPlayTime
	then
		self:AddElements({
			{ "DImage", 16, Key = "playTimeIcon", Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } } },
			{ "DLabel", 96, Key = "playTime" },
		})

		self.playTimeIcon:SetImage("icon16/clock.png")
	end

	self:AddElements({
		{ "DImage", 16, Key = "killsIcon", Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } } },
		{ "DLabel", 48, Key = "kills" },
		{ "DImage", 16, Key = "deathsIcon", Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } } },
		{ "DLabel", 48, Key = "deaths" },
		{ "DImage", 16, Key = "pingIcon", Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } } },
		{ "DLabel", 48, Key = "ping" },
	})

	self.killsIcon:SetImage("icon16/gun.png")
	self.deathsIcon:SetImage("games/16/pvkii.png")
	self.pingIcon:SetImage("icon16/ipod_cast.png")

	if (hook.GetTable().OnPlayerChat or {}).LocalChatMute then
		self:AddElements({
			{
				"DImageButton",
				24,
				Key = "chatMute",
				Rules = { Pos = { X = 0.5, Y = 0.5, W = 24, H = 24 }, Padding = 2 },
			},
		})

		self.chatMuteTooltip = self.chatMute
			:Add("ReScoreboardTooltip")
			:SetIcon("gui/lmb.png")
			:SetDrawIconOutline(true)
			:PlaceOn(self.chatMute, "right")

		self.chatMute:SetTooltipDelay(0)
		self.chatMute:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
		self.chatMute:SetTooltipPanel(self.chatMuteTooltip)
	end

	self:AddElements({
		{
			"ReScoreboardVoiceVolume",
			Key = "voiceVolume",
			Rules = { InheritLength = { CrossAxisProportion = 1 }, Padding = 2 },
		},
	})

	self.avatar:SetMouseInputEnabled(false)
	self.userGroup:SetMouseInputEnabled(true)

	for _, label in pairs({ self.nick, self.roomAt, self.kills, self.deaths, self.ping, self.playTime }) do
		if IsValid(label) then
			label:SetMouseInputEnabled(false)
			label:SetDark(true)
		end
	end

	self:SetTooltipDelay(0)
	self:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")

	do
		self.tooltipCanvas = self:Add("CLibLego") --[[@as CLibLego]]
		self.tooltipCanvas.AutoStretch = "both"
		---@diagnostic disable-next-line: inject-field
		self.tooltipCanvas.placeOn = { panel = self, side = "left" }
		self.tooltipCanvas:AddElements({
			{
				self
					:Add("ReScoreboardTooltip")--[[@as ReScoreboardTooltip]]
					:SetIcon("gui/lmb.png")
					:SetDrawIconOutline(true)
					:SetText("Открыть профиль"),
				Rules = { InheritLength = { SizeToContents = true }, Pos = { X = 1 } },
			},
			{
				self
					:Add("ReScoreboardTooltip")--[[@as ReScoreboardTooltip]]
					:SetIcon("gui/rmb.png")
					:SetDrawIconOutline(true)
					:SetText("Быстрые команды"),
				Rules = { InheritLength = { SizeToContents = true }, Pos = { X = 1 } },
			},
		})

		-- HACK: size it before auto stretch
		self.tooltipCanvas:InvalidateChildren(true)
		self.tooltipCanvas:InvalidateLayout(true)

		self:SetTooltipPanel(self.tooltipCanvas)
	end
end

vgui.Register("ReScoreboardPlayer", PANEL, "CLibLego")

