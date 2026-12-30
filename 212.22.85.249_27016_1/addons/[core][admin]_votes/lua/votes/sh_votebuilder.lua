-- oink.industries
-- lua source: addons/[core][admin]_votes/lua/votes/sh_votebuilder.lua
CLib.Require("vgui/lego")

if SERVER then
	return
end

---@class VoteBuilder : PANEL, CLibLego
---@field errorLabel DLabel
---@field playerList DListView
---@field playerListTitle DLabel
---@field voteFor DComboBox
---@field reasonTitle DLabel
---@field reason DTextEntry
---@field startVoteButton DButton
---
---@field playerToLine { [Player]?: DListView_Line }
---@field choiceNameToVote { [string]: integer }
local PANEL = {}

function PANEL:UpdatePlayers()
	self.playerList:Clear()
	self.playerList:ClearSelection()

	self.playerToLine = {}

	for _, ply in player.Iterator() do
		---@cast ply Player

		if ply ~= LocalPlayer() and not ply:IsAdmin() then
			local avatar = self:Add("AvatarImage") --[[@as AvatarImage]]
			avatar:SetPlayer(ply, 128)
			---@diagnostic disable-next-line: undefined-field
			function avatar.ApplySchemeSettings() end

			local line = self.playerList:AddLine(avatar, ply:Nick(), ply:GetUserGroup())
			---@diagnostic disable-next-line: inject-field
			line.player = ply

			self.playerToLine[ply] = line
		end
	end
end

---@param ply Player
function PANEL:SelectPlayer(ply)
	self.playerList:SelectItem(assert(self.playerToLine[ply]))
end

---@param text string
function PANEL:Error(text)
	self.errorLabel:SetText(text)
	self.errorLabel:SetVisible(true)
end

---@diagnostic disable-next-line: unused
function PANEL:OnVoteStart()
	-- for override
end

function PANEL:StartVote()
	local _, voteId = self.voteFor:GetSelected()

	if not voteId then
		surface.PlaySound("buttons/button8.wav")

		return self:Error("Выберите предмет голосования")
	end

	local reason = self
		.reason
		:GetValue()--[[@as string]]
		:Trim()

	if utf8.len(reason) < 4 then
		surface.PlaySound("buttons/button8.wav")

		return self:Error("Причина должна быть длинее 4 символов!")
	end

	local for_ = Votes.for_[voteId]

	local targetPlayer

	if for_.targetPlayer then
		local _, line = self.playerList:GetSelectedLine()

		if not line then
			surface.PlaySound("buttons/button8.wav")

			return self:Error("Выберите игрока")
		end

		---@diagnostic disable-next-line: undefined-field
		targetPlayer = line.player --[[@as Player]]

		if not IsValid(targetPlayer) then
			surface.PlaySound("buttons/button8.wav")

			self:UpdatePlayers()

			return self:Error("Игрок стал недоступен")
		end
	end

	net.Start("vote_start")
	net.WriteUInt(voteId, Votes.VOTE__BITS)
	if IsValid(targetPlayer) then
		net.WritePlayer(targetPlayer --[[@cast -?]])
	end
	net.WriteString(reason)
	net.SendToServer()

	self:OnVoteStart()
end

function PANEL:Init()
	---@param text string
	---@param key? string
	---@return CLibLego.Element<DLabel>
	local function label(text, key)
		local element = {
			"DLabel",
			Key = key,
			Rules = { InheritLength = true },
			---@param pnl DLabel
			OnSetup = function(pnl)
				pnl:SetText(text)
			end,
		} --[[@as CLibLego.Element<DLabel>]]

		return element
	end

	local builder = self

	self:AddElements({
		{ "DLabel", 42, Key = "errorLabel" },
		label("1. Выберите предмет голосования"),
		{ "DComboBox", Key = "voteFor", Rules = { InheritLength = true } },
		label("2. Выберите игрока", "playerListTitle"),
		{ "DListView", Key = "playerList" },
		label("3. Укажите причину", "reasonTitle"),
		{ "DTextEntry", Key = "reason", Rules = { InheritLength = true } },
		{ "DButton", Key = "startVoteButton", Rules = { InheritLength = true } },
	})

	self.choiceNameToVote = {}

	self.errorLabel:SetTextColor(Color(255, 100, 100))
	self.errorLabel:SetFont("DermaLarge")
	self.errorLabel:SetContentAlignment(5 --[[ center ]])
	self.errorLabel:SetVisible(false)

	self.playerListTitle:SetEnabled(false)

	self.playerList:SetMultiSelect(false)
	self.playerList:SetDataHeight(32)
	self.playerList:SetEnabled(false)
	do
		local avatarCol = self.playerList:AddColumn("") --[[@as DListView_Column]]
		avatarCol:SetMinWidth(32)
		avatarCol:SetMaxWidth(32)

		self.playerList:AddColumn("Имя")

		self.playerList:AddColumn("Привилегия")
	end

	-- VoteFor
	do
		for id, for_ in pairs(Votes.for_) do
			---@cast for_ Votes.For

			self.voteFor:AddChoice(for_.name, id, false, for_.icon) --[[@as integer]]

			self.choiceNameToVote[for_.name] = id
		end

		---@diagnostic disable-next-line: unused, undefined-field
		function self.voteFor:OnSelect(_, _, id)
			local for_ = Votes.for_[id]

			builder.playerList:SetEnabled(for_.targetPlayer == true)
			builder.playerListTitle:SetEnabled(for_.targetPlayer == true)
		end

		---@diagnostic disable-next-line: unused, undefined-field
		---@param menu DMenu
		function self.voteFor:OnMenuOpened(menu)
			for _, opt in ipairs(menu:GetCanvas():GetChildren()) do
				---@cast opt DMenuOption

				local for_ = Votes.for_[builder.choiceNameToVote[opt:GetText()]] --[[@as Votes.For]]

				local plyCnt = player.GetCount() - 1

				if for_.targetPlayer then
					plyCnt = plyCnt - 1
				end

				if plyCnt <= for_.minPlayers then
					opt:SetEnabled(false)
					opt:SetTooltip(
						"Нужно "
							.. plyCnt
							.. " игроков минимум! (не включая тебя и цель голосования)"
					)
				end
			end
		end
	end

	-- reason
	do
		local EXAMPLE_REASONS = {
			"читер",
			"сильно лагает",
			"он гриферит",
			"ломает мои постройки",
			"кидается флешкой",
			"кидается трубкой",
			"проп килл",
			"*адекватная причина*",
		}

		self.reason:SetPlaceholderText(
			"*введите причину* пример: " .. EXAMPLE_REASONS[math.random(#EXAMPLE_REASONS)]
		)

		self.reason:SetMaximumCharCount(Votes.REASON_MAX_LENGTH)
	end

	self.startVoteButton:SetText("Начать голосование")
	---@diagnostic disable-next-line: unused, undefined-field
	function self.startVoteButton:DoClick()
		builder:StartVote()
	end

	self:UpdatePlayers()
end

vgui.Register("VoteBuilder", PANEL, "CLibLego")

concommand.Add("vote_builder", function()
	local fr = vgui.Create("DFrame")
	fr:SetSize(600, 400)
	fr:SetTitle("Запуск голосования")
	fr:SetScreenLock(true)
	fr:SetSizable(true)
	fr:Center()
	fr:MakePopup()

	fr:Add("VoteBuilder"):Dock(FILL)
end)

