-- oink.industries
-- lua source: addons/[core][admin]_votes/lua/votes/cl_main.lua
---@type DFrame?
Votes.frame = Votes.frame or nil

Votes.vote_use_keys = CreateClientConVar("vote_use_keys", "0", true, true)
Votes.vote_hide_after_vote = CreateClientConVar("vote_hide_after_vote", "0", true, true)

---@param for_ Votes.For
---@param canVote boolean
---@param reason string
---@param endTime number
---@param sndToPlay string
---@param initiatorIsPlayer boolean
---@param initiatorSid64? string
---@param initiatorNick? string
---@param targetSid64? string
---@param targetNick? string
local function showWindow(
	for_,
	canVote,
	reason,
	endTime,
	sndToPlay,
	initiatorIsPlayer,
	initiatorSid64,
	initiatorNick,
	targetSid64,
	targetNick
)
	local popup = vgui.Create("VotePopup")
	popup:SetWide(300)
	popup:InitVote(for_, canVote, reason)
	popup:SetUseFunctionalKeys(Votes.vote_use_keys:GetBool())
	popup.endTime = endTime

	if targetSid64 and targetNick then
		popup:SetTarget(targetSid64, targetNick)
	end

	local _, popupWantedH = popup:GetContentSize()

	Votes.frame = vgui.Create("DFrame")
	Votes.frame:SetTitle("Голосование!")
	Votes.frame:SetSize(300, popupWantedH + 80)
	Votes.frame:SetX(-Votes.frame:GetWide())
	Votes.frame:CenterVertical()
	Votes.frame:SetScreenLock(true)
	Votes.frame:ShowCloseButton(false)
	Votes.frame:SetDeleteOnClose(false)

	function Votes.frame:OnClose()
		---@cast self -?

		self:Show()

		self:MoveTo(-self:GetWide(), self:GetY(), 0.6, 0, 0.3, function()
			self:Remove()
		end)
	end

	popup:SetParent(Votes.frame)
	popup:Dock(FILL --[[@as DOCK]])

	if initiatorIsPlayer then
		popup:SetInitiator(initiatorSid64 --[[@cast -?]], initiatorNick --[[@cast -?]])
	else
		popup:SetServerInitiator()
	end

	---@diagnostic disable-next-line: unused
	function popup:OnVoted()
		Votes.frame:SetMouseInputEnabled(false)

		if Votes.vote_hide_after_vote:GetBool() then
			Votes.frame:Close()
		end
	end

	---@diagnostic disable-next-line: unused
	function popup:OnStartVoteStage()
		if canVote and not Votes.vote_use_keys:GetBool() then
			Votes.frame:MakePopup()
			Votes.frame:SetKeyboardInputEnabled(false)
		end
	end

	Votes.frame.popup = popup

	Votes.frame:MoveTo(0, Votes.frame:GetY(), 0.6, 0, 0.3)

	surface.PlaySound(sndToPlay)
end

net.Receive("vote_start", function()
	if IsValid(Votes.frame) then
		Votes
			.frame--[[@cast -?]]
			:Remove()
	end

	local for_ = Votes.for_[
		net.ReadUInt(Votes.VOTE__BITS) --[[@as integer]]
	] --[[@as Votes.For]]

	local canVote = net.ReadBool()
	local endTime = net.ReadDouble()
	local reason = net.ReadString()
	local sndToPlay = Votes.TRIGGER_SOUND[
		net.ReadUInt(8) --[[@as integer]]
	]

	local initiatorIsPlayer = net.ReadBool()
	local initiatorSid64, initiatorNick

	if initiatorIsPlayer then
		initiatorSid64 = net.ReadUInt64()
		initiatorNick = net.ReadString()
	end

	local targetSid64, targetNick

	if for_.targetPlayer then
		targetSid64 = net.ReadUInt64()
		targetNick = net.ReadString()
	end

	showWindow(
		for_,
		canVote,
		reason,
		endTime,
		sndToPlay,
		initiatorIsPlayer,
		initiatorSid64,
		initiatorNick,
		targetSid64,
		targetNick
	)
end)

net.Receive("vote", function()
	if not IsValid(Votes.frame) then
		return
	end
	---@cast Votes.frame -?

	local yes = net.ReadBool()
	local newCounter = net.ReadUInt(8) --[[@as integer]]

	local sndList = yes and Votes.YES_SOUND or Votes.NO_SOUND
	local sndToPlay = sndList[
		net.ReadUInt(8) --[[@as integer]]
	]

	Votes.frame.popup:SetCount(yes, newCounter)

	surface.PlaySound(sndToPlay)
end)

net.Receive("vote_end", function()
	local success = net.ReadBool()

	local frame = Votes.frame

	if not IsValid(frame) then
		return
	end
	---@cast frame -?

	frame.popup:SetResult(success)

	frame:SetKeyboardInputEnabled(false)

	timer.Simple(5, function()
		if IsValid(frame) then
			---@cast frame -?

			frame:Close()
		end
	end)

	do
		local sndList = success and Votes.SUCCESS_SOUND or Votes.FAILURE_SOUND
		local sndToPlay = sndList[
			net.ReadUInt(8) --[[@as integer]]
		]

		surface.PlaySound(sndToPlay)
	end
end)

concommand.Add("__vote_test_popup", function()
	showWindow(
		Votes.for_[Votes.VOTE_TOOL],
		true,
		string.rep("test ", 24),
		CurTime() + Votes.PREPARE_DURATION + 5,
		"garrysmod/save_load2.wav",
		true,
		LocalPlayer():SteamID64(),
		LocalPlayer():Nick(),
		LocalPlayer():SteamID64(),
		LocalPlayer():Nick()
	)

	local frame = Votes.frame

	timer.Simple(10, function()
		if IsValid(frame) then
			---@cast frame -?

			frame:Remove()
		end
	end)
end)

