-- oink.industries
-- lua source: addons/[core][admin]_votes/lua/votes/sh_votepopup.lua
CLib.Require("vgui/lego")
CLib.Require("surface/fonts")

if SERVER then
	return
end

---@class VotePopup : PANEL, CLibLego
---@field initiatorAvatar AvatarImage
---@field initiatorNick DLabel
---@field voteForIcon DImage
---@field voteFor DLabel
---@field reason DLabel
---@field target CLibLego
---@field targetAvatar AvatarImage
---@field targetNick DLabel
---
---@field voteControls CLibLego
---@field yesKey DLabel
---@field yes DButton
---@field noKey DLabel
---@field no DButton
---
---@field statusIcon DImage
---@field status DLabel
---@field statusValue DLabel
---
---@field endTime number
---@field voteEnded boolean
---@field canVote boolean
local PANEL = {}

PANEL.isAtVoteStage = false
PANEL.initTime = 0
PANEL.endTime = 0
PANEL.voteEnded = false
PANEL.canVote = true

function PANEL:OnStartVoteStage()
	-- for override
end

---@param for_ Votes.For
---@param can boolean
---@param reason string
function PANEL:InitVote(for_, can, reason)
	self.initTime = CurTime()

	self.voteForIcon:SetImage(for_.icon)

	self.voteFor:SetText(for_.name)
	self.voteFor:InvalidateParent()

	self.yes:SetEnabled(can)
	self.yes:SetTooltip(can and "" or "Вы не можете голосовать")

	self.no:SetEnabled(can)
	self.no:SetTooltip(can and "" or "Вы не можете голосовать")

	self.target:SetVisible(for_.targetPlayer == true)

	self.reason:SetText(reason)
	self.reason:InvalidateParent()

	self.status:SetText("Открытие голосования через ")

	self.voteControls:Hide()
	self.voteControls:RequestResize()

	self.canVote = can

	self:InvalidateLayout()
end

function PANEL:StartVoteStage()
	self.isAtVoteStage = true

	self.voteControls:Show()
	self.voteControls:RequestResize()

	self.status:SetText("Осталось времени: ")
	self.status:InvalidateParent()

	self:OnStartVoteStage()
end

---@param sid64 string
---@param nick string
function PANEL:SetInitiator(sid64, nick)
	self.initiatorAvatar:SetSteamID(sid64, 128)
	self.initiatorNick:SetText(nick)
end

function PANEL:SetServerInitiator()
	self.initiatorAvatar:SetVisible(false)
	self.initiatorNick:SetText("СЕРВЕР")
end

---@param sid64 string
---@param nick string
function PANEL:SetTarget(sid64, nick)
	self.target:SetVisible(true)
	self.targetAvatar:SetSteamID(sid64, 128)
	self.targetNick:SetText(nick)
end

---@param use boolean
function PANEL:SetUseFunctionalKeys(use)
	self.yesKey:SetVisible(use)
	self.noKey:SetVisible(use)

	if not use then
		hook.Remove("PlayerBindPress", self)
	else
		hook.Add("PlayerBindPress", self, function(_, _, bind)
			if not self.canVote then
				return
			end

			if not self.isAtVoteStage then
				return
			end

			if bind == "slot1" then
				self:Vote(true)

				hook.Remove("PlayerBindPress", self)

				return true
			elseif bind == "slot2" then
				self:Vote(false)

				hook.Remove("PlayerBindPress", self)

				return true
			end
		end)
	end

	self.voteControls:RequestResize()
end

---@param yes boolean
---@diagnostic disable-next-line: unused
function PANEL:Vote(yes)
	net.Start("vote")
	net.WriteBool(yes)
	net.SendToServer()

	self.yes:SetEnabled(false)
	self.no:SetEnabled(false)

	if yes then
		self.yesKey:SetTextColor(Color(100, 255, 100))
	else
		self.noKey:SetTextColor(Color(255, 100, 100))
	end

	self:OnVoted()
end

---@diagnostic disable-next-line: unused
function PANEL:OnVoted()
	-- for override
end

---@param yes boolean
---@param cnt integer
function PANEL:SetCount(yes, cnt)
	if yes then
		self.yes:SetText("Да (" .. cnt .. ")")
	else
		self.no:SetText("Нет (" .. cnt .. ")")
	end
end

---@param success boolean
function PANEL:SetResult(success)
	self.statusIcon:SetImage(success and "icon16/tick.png" or "icon16/cross.png")

	self.status:SetText("Результат: ")

	self.statusValue:SetText(success and "успех!" or "провал.")
	self.statusValue:SetTextColor(success and Color(100, 255, 100) or Color(255, 200, 200))

	self.status:InvalidateParent()

	self.voteEnded = true
end

---@protected
function PANEL:Think()
	if self.voteEnded then
		return
	end

	local timeLeft

	if self.isAtVoteStage then
		timeLeft = self.endTime - CurTime()
	else
		timeLeft = (self.initTime + Votes.PREPARE_DURATION) - CurTime()

		if timeLeft < 0 then
			self:StartVoteStage()
		end
	end

	self.statusValue:SetText(string.format("%d сек.", math.max(0, timeLeft)))

	self.voteFor:SetTextColor(HSVToColor(((SysTime() / 10) % 1) * 360, 0.2, 1))
end

---@private
function PANEL:Init()
	---@param text string
	---@param clr Color
	---@param sizeToContents? boolean
	---@param key? string
	---@return CLibLego.Element<DLabel>
	local function label(text, clr, sizeToContents, key)
		local element = {
			"DLabel",
			Key = key,
			---@param pnl DLabel
			OnSetup = function(pnl)
				pnl:SetText(text)
				pnl:SetTextColor(clr)
			end,
		} --[[@as CLibLego.Element<DLabel>]]

		if sizeToContents then
			element.Rules = { InheritLength = { SizeToContents = true } }
		else
			element.Rules = { InheritLength = true }
		end

		return element
	end

	---@param key string?
	---@param len number
	---@param clr Color
	---@param elements CLibLego.Element<Panel>[]
	---@return CLibLego.Element.Lego
	local function block(key, clr, elements)
		local element = {
			"column",
			Key = key,
			Spacing = 8,
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = {
				{
					"DShape",
					2,
					---@param pnl DShape
					OnSetup = function(pnl)
						pnl:SetType("Rect")
						pnl:SetColor(clr)
					end,
				} --[[@as CLibLego.Element<DShape>]],
				{
					"row",
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
					Elements = elements,
				},
			},
		}

		return element
	end

	local popup = self

	self:AddElements({
		block(nil, Color(100, 255, 100), {
			label("Начал голосование:", Color(100, 255, 100)),
			{
				"column",
				32,
				Spacing = 8,
				Elements = {
					{
						"AvatarImage",
						Key = "initiatorAvatar",
						Rules = { InheritLength = { CrossAxisProportion = 1 } },
					},
					{ "DLabel", Key = "initiatorNick" },
				},
			},
		}),
		{ "*space*", 16 },
		label("Хочет:", color_white),
		{
			"column",
			48,
			Spacing = 8,
			Elements = {
				{ "DImage", Key = "voteForIcon", 16, Rules = { Pos = { Y = 0.5, H = 16 } } },
				{ "DLabel", Key = "voteFor" },
			},
		},
		{ "*space*", 16 },
		label("По причине: ", color_white),
		{ "DLabel", 80, Key = "reason", Rules = { Padding = { Left = 8 } } },
		{ "*space*", 16 },
		block("target", Color(255, 200, 200), {
			label("Цель голосования:", Color(255, 200, 200)),
			{
				"column",
				32,
				Spacing = 8,
				Elements = {
					{ "AvatarImage", Key = "targetAvatar", Rules = { InheritLength = { CrossAxisProportion = 1 } } },
					{ "DLabel", Key = "targetNick" },
				},
			},
		}),
		"*space*",
		{
			"column",
			16,
			Spacing = 4,
			Elements = {
				{
					"DImage",
					Key = "statusIcon",
					Rules = { InheritLength = { CrossAxisProportion = 1 } },
				},
				{
					"DLabel",
					Key = "status",
					Rules = { InheritLength = { SizeToContents = { X = true } } },
				},
				{
					"DLabel",
					Key = "statusValue",
				},
			},
		},
		{ "*space*", 8 },
		{
			"column",
			Spacing = 8,
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Key = "voteControls",
			Elements = {
				label("[1]", color_white, true, "yesKey"),
				{ "DButton", Key = "yes" },
				{ "DButton", Key = "no" },
				label("[2]", color_white, true, "noKey"),
			},
		},
	})

	self.initiatorNick:SetTextColor(Color(100, 255, 100))

	self.targetNick:SetTextColor(Color(255, 200, 200))

	self.voteFor:SetTextColor(color_white)
	self.voteFor:SetContentAlignment(5 --[[ center ]])
	self.voteFor:SetWrap(true)

	self.target:SetVisible(false)

	self.statusIcon:SetImage("icon16/time.png")

	self.reason:SetFont(surface.QuickFont("Roboto Regular", 20))
	self.reason:SetContentAlignment(7 --[[ left-top ]])
	self.reason:SetWrap(true)
	self.reason:SetTextColor(color_white)

	self.yes:SetText("Да")
	self.yes:SetTextColor(Color(40, 140, 40))

	---@diagnostic disable-next-line: unused, undefined-field
	function self.yes:DoClick()
		popup:Vote(true)
	end

	self.no:SetText("Нет")
	self.no:SetTextColor(Color(200, 40, 40))

	---@diagnostic disable-next-line: unused, undefined-field
	function self.no:DoClick()
		popup:Vote(false)
	end

	self:SetUseFunctionalKeys(false)
end

vgui.Register("VotePopup", PANEL, "CLibLego")

