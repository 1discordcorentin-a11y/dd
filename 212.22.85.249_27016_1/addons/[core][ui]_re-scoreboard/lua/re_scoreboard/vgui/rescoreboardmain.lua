-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardmain.lua
---@class ReScoreboardMain : PANEL, CLibLego
---@field hostName DLabel
---
---@field quickAccessRow CLibLego
---@field discordBtn DImageButton
---@field rulesBtn DButton|DImageButton
---@field voiceChannelToggleBtn DButton|DImageButton
---@field voiceChannelToggleBtnTooltip ReScoreboardTooltip
---@field gameModeToggleBtn DButton|DImageButton
---@field gameModeToggleBtnTooltip ReScoreboardTooltip
---@field createVoteBtn DButton|DImageButton
---@field roomsViewBtn DButton|DImageButton
---@field settingsViewBtn DButton
---
---@field viewLego CLibLego
---@field view DPanel
---@field backToPlayersView DButton
---@field playersView ReScoreboardViewPlayerList
---@field settingsView ReScoreboardViewSettings
---@field roomsView ReScoreboardViewRooms
---
---@field spacingSm number
---@field spacingMd number
---@field spacingLg number
---
---@field fontLg string
---@field fontLgShadow string
---@field fontLgBlur string
---@field fontMd string
---@field fontMdShadow string
---@field fontSm string
---
---@field frame ReScoreboardFrame
---@field styleKind "default"|"compact"
---
---@field openedProfile? ReScoreboardPlayerProfile
---
---@field protected _sortPlayerRowsNextThink boolean
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

---@param kind "default"|"compact"|string
function PANEL:SetStyle(kind)
	if kind ~= "default" and kind ~= "compact" then
		kind = "default"

		ErrorNoHaltWithStack("tried to set invalid view '" .. kind .. "'! fallback to 'default'")
	end
	---@cast kind -string

	self.styleKind = kind
	self:Clear()
	self:SetupStyle()
end

---@param view "players"|"settings"|"rooms"
function PANEL:SetView(view)
	self.backToPlayersView:SetVisible(view ~= "players")

	if view == "players" then
		self.settingsView:Hide()
		self.playersView:Show()

		if IsValid(self.roomsView) then
			self.roomsView:Hide()
		end

		if IsValid(self.frame) then
			-- HACK:
			self.frame:SetKeyboardInputEnabled(false)
		end

		self:SetKeyboardInputEnabled(false)
		self.view:SetPaintBackground(false)
	elseif view == "settings" then
		self.settingsView:Show()
		self.playersView:Hide()

		if IsValid(self.roomsView) then
			self.roomsView:Hide()
		end

		if IsValid(self.frame) then
			-- HACK: make text entries work
			self.frame:MakePopup()
		end

		self:SetKeyboardInputEnabled(true)
		self.view:SetPaintBackground(false)
	else --if view == "rooms" then
		self.settingsView:Hide()
		self.playersView:Hide()

		if IsValid(self.roomsView) then
			self.roomsView:Show()
		end

		if IsValid(self.frame) then
			-- HACK: make text entries work
			self.frame:MakePopup()
		end

		self:SetKeyboardInputEnabled(true)
		self.view:SetPaintBackground(true)
	end

	self.viewLego:InvalidateLayout()
end

---@param ply Player
function PANEL:ShowPlayerProfile(ply)
	if IsValid(self.openedProfile) then
		---@cast self.openedProfile -?

		self.openedProfile:Remove()
	end

	self.openedProfile = self:Add("ReScoreboardPlayerProfile") --[[@as ReScoreboardPlayerProfile]]
	self.openedProfile:Setup(self, ply)

	local row = self.playersView.plyToRow[ply]
	---@cast row -?

	local rowScrX, rowScrY = row:LocalToScreen(0, 0)
	-- HACK: have no idea why this doesn't work
	--local rowX, rowY = self:ScreenToLocal(rowScrX, rowScrY)

	self.openedProfile:SetPos(
		rowScrX,
		math.Clamp(rowScrY + row:GetTall(), 0, self:GetTall() - self.openedProfile:GetTall())
	)
end

---@protected
function PANEL:PerformLayout(w, h)
	self.spacingSm = ScreenScaleH(2)
	self.spacingMd = ScreenScaleH(4)
	self.spacingLg = ScreenScaleH(8)

	self.fontSm = ReScoreboard.fontText(math.max(12, ScreenScaleH(6)))
	self.fontMd = ReScoreboard.fontText(math.max(16, ScreenScaleH(8)))
	self.fontMdShadow = ReScoreboard.fontTextShadow(math.max(16, ScreenScaleH(8)))
	self.fontLg = ReScoreboard.fontText(math.max(24, ScreenScaleH(14)))
	self.fontLgShadow = ReScoreboard.fontTextShadow(math.max(24, ScreenScaleH(14)))
	self.fontLgBlur = ReScoreboard.fontTextBlur(math.max(24, ScreenScaleH(14)))

	self.Spacing = self.spacingLg

	self.quickAccessRow.Spacing = self.spacingSm
	self.ElementStateByKey.quickAccessRow.Length = math.max(24, ScreenScaleH(12))

	self.hostName:SetFont(self.fontLg)

	if IsValid(self.rulesBtn) then
		self.rulesBtn:SetFont(self.fontMd)
	end

	if IsValid(self.voiceChannelToggleBtn) then
		self.voiceChannelToggleBtn:SetFont(self.fontMd)
	end

	if IsValid(self.gameModeToggleBtn) then
		self.gameModeToggleBtn:SetFont(self.fontMd)
	end

	if IsValid(self.createVoteBtn) then
		self.createVoteBtn:SetFont(self.fontMd)
	end

	if IsValid(self.roomsViewBtn) then
		self.roomsViewBtn:SetFont(self.fontMd)
	end

	self.backToPlayersView:SetFont(self.fontMd)

	self.settingsView:DockMargin(self.spacingSm, self.spacingSm, self.spacingSm, self.spacingSm)

	CLibLego.PerformLayout(self, w, h)
end

---@protected
function PANEL:Think()
	if IsValid(self.voiceChannelToggleBtn) then
		if self.styleKind == "compact" then
			self.voiceChannelToggleBtnTooltip:SetText(
				LocalVoiceChat.localVoiceChatEnabled:GetBool()
						and "Переключить на глобальный войс чат"
					or "Переключить на локальный войс чат"
			)
		else
			self.voiceChannelToggleBtn:SetText(
				LocalVoiceChat.localVoiceChatEnabled:GetBool() and "Локальный войс чат"
					or "Глобальный войс чат"
			)
		end

		self.voiceChannelToggleBtn:SetIcon(
			LocalVoiceChat.localVoiceChatEnabled:GetBool() and "icon16/transmit.png" or "icon16/world.png"
		)
	end

	if BuildMode then
		if self.styleKind ~= "compact" then
			self.gameModeToggleBtn:SetText(LocalPlayer():IsInBuild() and "Строительство" or "PvP")
		end

		self.gameModeToggleBtn:SetIcon(LocalPlayer():IsInBuild() and "icon16/bricks.png" or "icon16/gun.png")

		self.gameModeToggleBtnTooltip:SetText(
			LocalPlayer():IsInBuild() and "Перейти в убивание"
				or "Перейти в строительствование"
		)
	end
end

---@protected
---@diagnostic disable-next-line: unused
function PANEL:Paint(w, h)
	if cvars.Number("developer") < 2 then
		return
	end

	surface.SetDrawColor(255, 0, 255, 50)
	surface.DrawRect(0, 0, w, h)
end

---@protected
function PANEL:SetupStyle()
	-- HACK: reset any keyboard focus
	self:SetKeyboardInputEnabled(false)

	if IsValid(self.frame) then
		self.frame:SetKeyboardInputEnabled(false)
	end

	local main = self
	local style = self.styleKind

	---@type CLibLego.Element<Panel>
	local quickAccessRow = {
		"column",
		Key = "quickAccessRow",
		Elements = (function()
			local elements = {}

			local buttonClass = style == "default" and "DButton" or "DImageButton"

			---@type CLibLego.Element.Rules
			local buttonRules = style == "compact" and { InheritLength = { CrossAxisProportion = 1 } } or {}

			local setupFn = style == "compact"
					---@param imgBtn DImageButton
					and function(imgBtn)
						imgBtn:SetStretchToFit(false)
					end
				or nil

			if Chucord then
				table.insert(
					elements,
					{ "DImageButton", Key = "discordBtn", Rules = { InheritLength = { CrossAxisProportion = 1 } } }
				)
			end

			if PAM and PAM.syncedCommands.rules ~= nil then
				table.insert(elements, { buttonClass, Key = "rulesBtn", Rules = buttonRules, OnSetup = setupFn })
			end

			if LocalVoiceChat then
				table.insert(
					elements,
					{ buttonClass, Key = "voiceChannelToggleBtn", Rules = buttonRules, OnSetup = setupFn }
				)
			end

			if BuildMode then
				table.insert(
					elements,
					{ buttonClass, Key = "gameModeToggleBtn", Rules = buttonRules, OnSetup = setupFn }
				)
			end

			if Votes then
				table.insert(elements, { buttonClass, Key = "createVoteBtn", Rules = buttonRules, OnSetup = setupFn })
			end

			if PrivateRooms then
				table.insert(elements, { buttonClass, Key = "roomsViewBtn", Rules = buttonRules, OnSetup = setupFn })
			end

			table.insert(elements, {
				"DImageButton",
				Key = "settingsViewBtn",
				Rules = { InheritLength = { CrossAxisProportion = 1 } },
				OnSetup = setupFn,
			})

			return elements
		end)(),
	}

	self:AddElements({
		{ "DLabel", Key = "hostName", Rules = { InheritLength = { SizeToContents = { Y = true } } } },
	})

	---@type CLibLego.Element<Panel>
	local viewElement = {
		"row",
		Key = "viewLego",
		Spacing = 4,
		Elements = {
			{
				"DButton",
				Key = "backToPlayersView",
				Rules = { Pos = { X = 0, W = 0.5 }, InheritLength = { SizeToContents = { Y = true } } },
			},
			{ "DPanel", Key = "view" },
		},
	}

	if style == "default" then
		self:AddElements({ quickAccessRow, viewElement })
	else
		quickAccessRow[1] = "row"

		self:AddElements({ { "column", Spacing = 4, Elements = { quickAccessRow, viewElement } } })
	end

	self.playersView = self.view:Add("ReScoreboardViewPlayerList") --[[@as ReScoreboardViewPlayerList]]
	self.playersView:Dock(FILL --[[@as DOCK]])
	self.playersView:Setup(self)

	self.settingsView = self.view:Add("ReScoreboardViewSettings") --[[@as ReScoreboardViewSettings]]
	self.settingsView:Dock(FILL --[[@as DOCK]])
	self.settingsView:Setup(self)

	if PrivateRooms then
		self.roomsView = self.view:Add("ReScoreboardViewRooms") --[[@as ReScoreboardViewRooms]]
		self.roomsView:Dock(FILL --[[@as DOCK]])
		self.roomsView:SetDark(true)
	end

	--
	-- setup elements
	--

	-- hostname
	do
		self.hostName:SetText(GetHostName())
		self.hostName:SetTextColor(color_white)
		self.hostName:SetContentAlignment(5 --[[center]])

		if RU_1 and RU_2 and RU_3 then
			---@diagnostic disable-next-line: inject-field
			function self.hostName:Paint(w, h)
				local ruClr

				local period = 30
				local t = (SysTime() % period) / period

				if t < 1 / 3 then
					ruClr = RU_1:Lerp(RU_2, (t * 3))
				elseif t < 2 / 3 then
					ruClr = RU_2:Lerp(RU_3, ((t - 1 / 3) * 3))
				else
					ruClr = RU_3:Lerp(RU_1, ((t - 2 / 3) * 3))
				end

				for _ = 1, 3 do
					draw.SimpleText(
						self:GetText(),
						main.fontLgBlur,
						w / 2,
						h / 2,
						ruClr,
						TEXT_ALIGN_CENTER,
						TEXT_ALIGN_CENTER
					)
				end
			end
		end
	end

	if IsValid(self.discordBtn) then
		self.discordBtn:SetPaintBackground(true)
		self.discordBtn:SetMaterial(Material("icon64/discord.png", "smooth mips") --[[@as IMaterial]])

		---@diagnostic disable-next-line: inject-field, undefined-field, unused
		function self.discordBtn:PaintOver(w, h)
			local oState = DisableClipping(true)

			RNDX.Rect(0, 0, w, h):Color(HSVToColor((SysTime() * 120) % 360, 1, 1)):Shadow(40):Draw()

			DisableClipping(oState)
		end

		self.discordBtn:SetTooltipDelay(0)
		self.discordBtn:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
		self.discordBtn:SetTooltipPanel(
			self.discordBtn
				:Add("ReScoreboardTooltip")
				:SetText("!!! Discord сервера Русский сервер горимод !!!")
				:SetIcon("icon64/discord.png")
		)

		---@diagnostic disable-next-line: undefined-field, unused
		function self.discordBtn:DoClick()
			---@param link string
			---@param isPublic boolean
			local function copy(link, isPublic)
				SetClipboardText(link)

				surface.PlaySound(string.format("garrysmod/save_load%d.wav", math.random(1, 4)))

				for _ = 1, 5 do
					if isPublic then
						chat.AddText(
							Color(100, 255, 100),
							"ССЫЛКА СКОПИРОВАНА В БУФЕР ОБМЕНА"
						)
					else
						chat.AddText(
							Color(0, 255, 0),
							"ЛИЧНАЯ ",
							Color(100, 255, 100),
							"ССЫЛКА СКОПИРОВАНА В БУФЕР ОБМЕНА"
						)
					end
				end
			end

			if not Chucord then
				copy(ReScoreboard.FALLBACK_INVITE, true)
			else
				surface.PlaySound(string.format("garrysmod/save_load%d.wav", math.random(1, 4)))

				for _ = 1, 3 do
					chat.AddText(Color(200, 200, 200), "Получаем ссылку для приглашения...")
				end

				Chucord:requestDiscordLink(function(code)
					if code then
						copy("discord.gg/" .. code, false)
					else
						copy(ReScoreboard.FALLBACK_INVITE, true)
					end
				end)
			end
		end
	end

	if IsValid(self.rulesBtn) then
		self.rulesBtn:SetIcon("icon16/script.png")
		self.rulesBtn:SetPaintBackground(true)

		---@diagnostic disable-next-line: undefined-field
		function self.rulesBtn.DoClick()
			PAM:requestCommandExecute("rules", {})
		end

		if style == "compact" then
			self.rulesBtn:SetTooltipDelay(0)
			self.rulesBtn:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
			self.rulesBtn:SetTooltipPanel(
				self.rulesBtn
					:Add("ReScoreboardTooltip")
					:SetText("Открыть правила")
					:SetIcon("gui/lmb.png")
					:SetDrawIconOutline(true)
			)
		else
			self.rulesBtn:SetText("Правила")
		end
	end

	if IsValid(self.voiceChannelToggleBtn) then
		self.voiceChannelToggleBtn:SetPaintBackground(true)

		if style == "compact" then
			self.voiceChannelToggleBtnTooltip =
				self.voiceChannelToggleBtn:Add("ReScoreboardTooltip"):SetIcon("gui/lmb.png"):SetDrawIconOutline(true)

			self.voiceChannelToggleBtn:SetTooltipDelay(0)
			self.voiceChannelToggleBtn:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
			self.voiceChannelToggleBtn:SetTooltipPanel(self.voiceChannelToggleBtnTooltip)
		end

		---@diagnostic disable-next-line: inject-field, unused, undefined-field
		function self.voiceChannelToggleBtn:DoClick()
			surface.PlaySound("garrysmod/content_downloaded.wav")

			LocalVoiceChat.localVoiceChatEnabled:SetBool(not LocalVoiceChat.localVoiceChatEnabled:GetBool())
		end
	end

	if IsValid(self.gameModeToggleBtn) then
		self.gameModeToggleBtn:SetPaintBackground(true)

		---@diagnostic disable-next-line: inject-field, unused, undefined-field
		function self.gameModeToggleBtn:DoClick()
			PAM:requestCommandExecute(LocalPlayer():IsInBuild() and "pvp" or "build", {}, function(err)
				if err and err.err == "in_cooldown" then
					surface.PlaySound("buttons/button11.wav")

					notification.AddLegacy(
						"Подождите "
							.. math.ceil(err.endTime - CurTime())
							.. " перед нажатием кнопки",
						NOTIFY_ERROR,
						5
					)

					return true
				end

				surface.PlaySound("garrysmod/content_downloaded.wav")
			end)
		end

		self.gameModeToggleBtnTooltip =
			self.gameModeToggleBtn:Add("ReScoreboardTooltip"):SetIcon("gui/lmb.png"):SetDrawIconOutline(true)
		self.gameModeToggleBtn:SetTooltipDelay(0)
		self.gameModeToggleBtn:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
		self.gameModeToggleBtn:SetTooltipPanel(self.gameModeToggleBtnTooltip)
	end

	if IsValid(self.createVoteBtn) then
		self.createVoteBtn:SetIcon("icon16/flag_red.png")
		self.createVoteBtn:SetConsoleCommand("vote_builder")
		self.createVoteBtn:SetPaintBackground(true)

		if style == "compact" then
			self.createVoteBtn:SetTooltipDelay(0)
			self.createVoteBtn:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
			self.createVoteBtn:SetTooltipPanel(
				self.createVoteBtn
					:Add("ReScoreboardTooltip")
					:SetText("Создать голосование")
					:SetIcon("gui/lmb.png")
					:SetDrawIconOutline(true)
			)
		else
			self.createVoteBtn:SetText("Создать голосование")
		end
	end

	if IsValid(self.roomsViewBtn) then
		self.roomsViewBtn:SetIcon("icon16/door.png")
		self.roomsViewBtn:SetConsoleCommand("ru_rooms_menu")
		self.roomsViewBtn:SetPaintBackground(true)

		if style == "compact" then
			self.roomsViewBtn:SetTooltipDelay(0)
			self.roomsViewBtn:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
			self.roomsViewBtn:SetTooltipPanel(
				self.roomsViewBtn
					:Add("ReScoreboardTooltip")
					:SetText("Комнаты")
					:SetIcon("gui/lmb.png")
					:SetDrawIconOutline(true)
			)
		else
			self.roomsViewBtn:SetText("Комнаты")
		end

		---@diagnostic disable-next-line: undefined-field
		function self.roomsViewBtn.DoClick()
			self:SetView("rooms")
		end
	end

	do
		self.settingsViewBtn:SetPaintBackground(true)
		self.settingsViewBtn:SetImage("icon16/cog.png")

		self.settingsViewBtn:SetTooltipDelay(0)
		self.settingsViewBtn:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
		self.settingsViewBtn:SetTooltipPanel(self
			.settingsViewBtn
			:Add("ReScoreboardTooltip") --[[@as ReScoreboardTooltip]]
			:SetText("Настройки сервера")
			:SetIcon("icon16/cog.png"))

		---@diagnostic disable-next-line: undefined-field
		function self.settingsViewBtn.DoClick()
			self:SetView("settings")
		end
	end

	self.backToPlayersView:SetText("Вернуться к списку игроков")
	self.backToPlayersView:SetIcon("icon16/arrow_left.png")

	---@diagnostic disable-next-line: undefined-field
	function self.backToPlayersView.DoClick()
		self:SetView("players")
	end

	self:SetView("players")
end

---@private
function PANEL:Init()
	self:SetStyle(ReScoreboard.re_scoreboard_view:GetString())

	-- HACK: Think is called before PerformLayout? Fonts are not available!
	self:InvalidateLayout(true)
end

vgui.Register("ReScoreboardMain", PANEL, "CLibLego")

