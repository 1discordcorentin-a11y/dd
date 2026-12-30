-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardplayerprofile.lua
---@class ReScoreboardPlayerProfile : PANEL, CLibLego
---
---@field steamIdBtn DButton
---@field steamId64Btn DButton
---@field avatar AvatarImage
---@field avatarButton DButton
---
---@field prefix ReScoreboardPlayerPrefix
---
---@field nickLego CLibLego
---@field nick ReScoreboardLabel
---@field tags ReScoreboardPlayerTags
---
---@field statRow1Lego CLibLego
---@field statRow2Lego CLibLego
---
---@field userGroup DLabel
---@field userGroupLabel DLabel
---
---@field playTime DLabel
---@field playTimeLabel DLabel
---
---@field kd DLabel
---@field kdLabel DLabel
---
---@field props DLabel
---@field propsLabel DLabel
---
---@field sf DLabel
---@field sfLabel DLabel
---
---@field e2 DLabel
---@field e2Label DLabel
---
---@field main ReScoreboardMain
---@field player Player
local PANEL = {}

PANEL.PutSpacingAtStart = true
PANEL.PutSpacingAtEnd = true

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

function PANEL:SetPlayer(ply)
	self.avatar:SetPlayer(ply, 256)

	if IsValid(self.prefix) then
		self.prefix:SetPlayer(ply)
	end

	self.nick:SetText(ply:Nick())

	if IsValid(self.tags) then
		self.tags:SetPlayer(ply)
	end

	self.userGroup:SetText((ReScoreboard.userGroupInfo[ply:GetUserGroup()] or { nil, "нет" })[2])

	---@diagnostic disable-next-line: inject-field
	function self.avatarButton:DoClick()
		ply:ShowProfile()

		ReScoreboard:sayRandomFormatted(ReScoreboard.openProfileMsgs, ply)
	end

	local sid, sid64 = ply:SteamID(), ply:SteamID64()

	---@diagnostic disable-next-line: inject-field
	function self.steamIdBtn:DoClick()
		SetClipboardText(sid)

		chat.AddText(Color(100, 255, 100), "Скопировано!")
	end

	---@diagnostic disable-next-line: inject-field
	function self.steamId64Btn:DoClick()
		SetClipboardText(sid64)

		chat.AddText(Color(100, 255, 100), "Скопировано!")
	end

	self.player = ply
end

function PANEL:Setup(main, ply)
	self.main = main

	if IsValid(self.prefix) then
		self.prefix.main = main
	end

	self:SetPlayer(ply)

	self:InvalidateChildren(true)
	self:InvalidateLayout(true)
	self:SizeToContentsY(12)
end

---@return CLibLego.Element
local function stat(icon, label, key)
	return {
		"row",
		100,
		Elements = {
			{
				"DImage",
				24,
				Key = key .. "Icon",
				Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } },
				---@param img DImage
				OnSetup = function(img)
					img:SetImage(icon)
				end,
			},
			{
				"DLabel",
				Key = key .. "Label",
				Rules = { InheritLength = { SizeToContents = { Y = true } } },
				---@param labelPnl DLabel
				OnSetup = function(labelPnl)
					labelPnl:SetContentAlignment(5 --[[ center ]])
					labelPnl:SetText(label)
				end,
			},
			{
				"DLabel",
				Key = key,
				Rules = { InheritLength = { SizeToContents = { Y = true } } },
				---@param labelPnl DLabel
				OnSetup = function(labelPnl)
					labelPnl:SetContentAlignment(5 --[[ center ]])
				end,
			},
		},
		---@param pnl PANEL
		OnSetup = function(pnl)
			function pnl:Paint(w, h)
				RNDX.Rect(0, 0, w, h):Rad(2):Color(0, 0, 0, 20):Draw()
				RNDX.Rect(0, 0, w, h):Rad(2):Shadow(4):Color(0, 0, 0, 20):Draw()
			end
		end,
	}
end

local oldMousePressed = true

---@protected
function PANEL:Think()
	do
		local mousePressed = input.IsMouseDown(MOUSE_LEFT)

		if mousePressed and not oldMousePressed and not self:IsHovered() and not self:IsChildHovered() then
			self:Remove()
		end

		oldMousePressed = mousePressed
	end

	if not IsValid(self.player) then
		return self:Remove()
	end

	self.avatarButton:SetVisible(self.avatar:IsHovered() or self.avatarButton:IsHovered())

	-- play time
	if IsValid(self.playTime) then
		local totalPlayTime = self.player:GetTotalPlayTime()

		local text

		if
			totalPlayTime > 60 * 60 --[[hour]]
		then
			local hours = math.floor(totalPlayTime / 60 / 60)

			text = ("%d ч."):format(hours)
		else
			local minutes = math.floor(totalPlayTime / 60) % 60

			text = ("%d м."):format(minutes)
		end

		self.playTime:SetText(text)
	end

	self.kd:SetText(
		("%.2f"):format(self.player:Deaths() == 0 and self.player:Frags() or self.player:Frags() / self.player:Deaths())
	)

	-- props count
	do
		local cnt = 0

		for _, ent in ents.Iterator() do
			if ent:CPPIGetOwner() == self.player then
				cnt = cnt + 1
			end
		end

		self.props:SetText(tostring(cnt))
	end

	-- sf count
	if IsValid(self.sf) then
		local cnt = 0

		for _, ent in ents.Iterator() do
			if ent:GetClass() == "starfall_processor" and ent:CPPIGetOwner() == self.player then
				cnt = cnt + 1
			end
		end

		self.sf:SetText(tostring(cnt))
	end

	-- e2 count
	if IsValid(self.e2) then
		local cnt = 0

		for _, ent in ents.Iterator() do
			if ent:GetClass() == "gmod_wire_expression2" and ent:CPPIGetOwner() == self.player then
				cnt = cnt + 1
			end
		end

		self.e2:SetText(tostring(cnt))
	end
end

---@protected
function PANEL:PerformLayout(w, h)
	self.Spacing = self.main.spacingMd

	self.nickLego.Spacing = self.main.spacingSm

	self.statRow1Lego.Spacing = self.main.spacingSm
	self.statRow2Lego.Spacing = self.main.spacingSm

	-- we use pairs below because some elements might be nil

	for _, label in pairs({ self.nick, self.kd, self.playTime, self.props, self.e2, self.sf }) do
		if IsValid(label) then
			label:SetFont(self.main.fontMd)
		end
	end

	for _, label in pairs({
		self.avatarButton,
		self.userGroup,
		self.userGroupLabel,
		self.kdLabel,
		self.playTimeLabel,
		self.propsLabel,
		self.e2Label,
		self.sfLabel,
		self.steamIdBtn,
		self.steamId64Btn,
	}) do
		if IsValid(label) then
			label:SetFont(self.main.fontSm)
		end
	end

	CLibLego.PerformLayout(self, w, h)
end

---@protected
function PANEL:Paint(w, h)
	RNDX.Rect(0, 0, w, h):Rad(4, 4, 4, 4):Color(255, 255, 255):Draw()

	local oState = DisableClipping(true)
	RNDX.Rect(0, 0, w, h):Rad(4, 4, 4, 4):Shadow(8):Color(0, 0, 0, 100):Draw()
	DisableClipping(oState)
end

---@private
function PANEL:Init()
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self:RequestFocus()
	self:SetSize(350, 450)
	self:SetZPos(10000)

	self:AddElements({
		{
			"column",
			128,
			Spacing = 4,
			Rules = { InheritLength = { SizeToContents = { Y = true } }, Padding = 4 },
			Elements = {
				"*space*",
				{
					"AvatarImage",
					128,
					Key = "avatar",
					Rules = { Pos = { X = 0.5, Y = 0.5, W = 128, H = 128 } },
				},
				{
					"row",
					Spacing = 2,
					Elements = {
						"*space*",
						{
							"DButton",
							Key = "steamIdBtn",
							Rules = { InheritLength = { SizeToContents = { Y = true } } },
						},
						{
							"DButton",
							Key = "steamId64Btn",
							Rules = { InheritLength = { SizeToContents = { Y = true } } },
						},
						"*space*",
					},
				},
			},
		},
	})

	if CustomChat then
		self:AddElements({
			{
				"ReScoreboardPlayerPrefix",
				Key = "prefix",
				Rules = { InheritLength = { SizeToContents = true }, Pos = { Y = 0.5 } },
			},
		})
	end

	self:AddElements({
		{
			"column",
			Key = "nickLego",
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = (function()
				local elements = {
					"*space*",
					{ "ReScoreboardLabel", Key = "nick", Rules = { InheritLength = { SizeToContents = true } } },
				}

				if PlayerTags then
					table.insert(elements, {
						"ReScoreboardPlayerTags",
						Key = "tags",
						Rules = { InheritLength = { SizeToContents = { X = true } } },
					})
				end

				table.insert(elements, "*space*")

				return elements
			end)(),
		},
		{
			"column",
			Key = "statRow1Lego",
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = (function()
				local elements = {
					"*space*",
					stat("icon16/ruby.png", "Привилегия", "userGroup"),
				}

				if
					FindMetaTable("Player")--[[@as Player]]
						.GetTotalPlayTime
				then
					table.insert(elements, stat("icon16/resultset_next.png", "Время игры", "playTime"))
				end

				table.Add(elements, {
					stat("icon16/gun.png", "КД", "kd"),
					"*space*",
				})

				return elements
			end)(),
		},
		{
			"column",
			Key = "statRow2Lego",
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = (function()
				local elements = {
					"*space*",
					stat("icon16/bricks.png", "Пропов", "props"),
				}

				if SF ~= nil then
					table.insert(elements, stat("icon16/star.png", "SF", "sf"))
				end

				if E2Lib ~= nil then
					table.insert(elements, stat("vgui/e2logo", "E2", "e2"))
				end

				table.insert(elements, "*space*")

				return elements
			end)(),
		},
	})

	self.steamIdBtn:SetText("SteamID")
	self.steamId64Btn:SetText("SteamID64")

	do
		self.avatarButton = self.avatar:Add("DButton")
		self.avatarButton:Dock(FILL)
		self.avatarButton:SetText("Профиль")
		self.avatarButton:SetTextColor(color_white)
		self.avatarButton:SetContentAlignment(5)

		---@diagnostic disable-next-line: inject-field
		function self.avatarButton:Paint(w, h)
			surface.SetDrawColor(0, 0, 0, 100)
			surface.DrawRect(0, 0, w, h)
		end
	end

	self.nick:SetContentAlignment(5 --[[center]])

	if IsValid(self.prefix) then
		self.prefix.bgColor = color_white
	end

	-- we use pairs because some elements might be nil
	for _, label in pairs({
		self.nick,
		self.userGroup,
		self.userGroupLabel,
		self.kd,
		self.kdLabel,
		self.playTime,
		self.playTimeLabel,
		self.props,
		self.propsLabel,
		self.sf,
		self.sfLabel,
		self.e2,
		self.e2Label,
	}) do
		if IsValid(label) then
			label:SetDark(true)
		end
	end
end

vgui.Register("ReScoreboardPlayerProfile", PANEL, "CLibLego")

