-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_main.lua
local Phone = Aeris.Phone
local CFG = Phone.Config
local KIND = Phone.KIND
local STATE = Phone.CALL_STATE
local POSE = Phone.POSE

local STOW_DELAY = 0.28
local TOGGLE_DELAY = 0.35
local MAX_MESSAGES = 800
local MESSAGE_DELAY = 0.55
local READ_DELAY = 0.15
local SETTINGS_DELAY = 0.3

Phone.State = Phone.State or nil
Phone.Call = Phone.Call or {state = STATE.NONE}
Phone.iThreadsVersion = Phone.iThreadsVersion or 0

function Phone:PlaySound(sName, flVolume, iPitch)
	LocalPlayer():EmitSound(CFG.Sounds[sName], 0, iPitch or 100, flVolume or 0.6)
end

function Phone:IsHolding()
	return self:GetWeapon(LocalPlayer()) ~= nil
end

function Phone:IsUsing()
	return self.iPose ~= POSE.LOWERED and self:IsHolding()
end

function Phone:SetPose(iPose)
	if self.iPose == iPose then return end

	self.iPose = iPose
	net.Start("Aeris:Phone:Pose")
	net.WriteUInt(iPose, 3)
	net.SendToServer()
	hook.Run("Aeris:Phone:PoseChanged", iPose)
end

local function SendToggle()
	net.Start("Aeris:Phone:Toggle")
	net.SendToServer()
end

function Phone:TakeOut()
	if self:IsHolding() or (self.flNextToggle or 0) > RealTime() then return end
	if Aeris.Houses.Furniture.IsUsingKeys() then return end

	if Aeris.Academy.Pen:IsActive() then
		notification.AddLegacy("Posez d'abord la craie.", NOTIFY_ERROR, 4)
		return
	end

	self.flNextToggle = RealTime() + TOGGLE_DELAY
	SendToggle()
end

function Phone:Stow()
	if not self:IsHolding() or (self.flNextToggle or 0) > RealTime() then return end

	self.flNextToggle = RealTime() + STOW_DELAY + TOGGLE_DELAY
	self.bStowing = true
	self:SetPose(POSE.LOWERED)
	self:PlaySound("Close", 0.4)
	timer.Simple(STOW_DELAY, function()
		if self:IsHolding() then SendToggle() end
	end)
end

function Phone:Raise()
	if self:IsHolding() and not self.bStowing then self:SetPose(POSE.USE) end
end

function Phone:Lower()
	if self:IsHolding() then self:SetPose(POSE.LOWERED) end
end

Aeris.Bind:RegisterAction("aeris_phone_toggle", function()
	if Phone:IsHolding() then
		Phone:Stow()
	else
		Phone:TakeOut()
	end
end)

function Phone:GetToggleKey()
	return Aeris.Bind:GetBindValue(CFG.BindConVar, KEY_G)
end

function Phone:GetName(sNumber)
	local tState = self.State
	if not tState then return "" end

	return tState.contacts["n" .. sNumber] or self:FormatNumber(sNumber)
end

function Phone:IsContact(sNumber)
	return self.State.contacts["n" .. sNumber] ~= nil
end

function Phone:GetContacts()
	local tList = {}
	for sKey, sName in pairs(self.State.contacts) do
		tList[#tList + 1] = {number = string.sub(sKey, 2), name = sName}
	end

	table.sort(tList, function(a, b)
		return string.lower(a.name) < string.lower(b.name)
	end)

	return tList
end

function Phone:GetPeer(tMessage)
	return tMessage.from == self.State.number and tMessage.to or tMessage.from
end

local function IsUnread(tMessage)
	return tMessage.to == Phone.State.number and not tMessage.read
end

local function BuildThreads()
	local tByNumber, tList = {}, {}

	for _, tMessage in ipairs(Phone.State.messages) do
		local sPeer = Phone:GetPeer(tMessage)
		local tThread = tByNumber[sPeer]
		if not tThread then
			tThread = {number = sPeer, messages = {}, unread = 0}
			tByNumber[sPeer] = tThread
			tList[#tList + 1] = tThread
		end

		tThread.messages[#tThread.messages + 1] = tMessage
		tThread.last = tMessage
		if IsUnread(tMessage) then tThread.unread = tThread.unread + 1 end
	end

	table.sort(tList, function(a, b)
		return a.last.id > b.last.id
	end)

	return {list = tList, byNumber = tByNumber, version = Phone.iThreadsVersion}
end

function Phone:GetThreads()
	if not self.tThreads or self.tThreads.version ~= self.iThreadsVersion then self.tThreads = BuildThreads() end

	return self.tThreads
end

function Phone:Touch()
	self.iThreadsVersion = self.iThreadsVersion + 1
end

function Phone:CountUnread(fnFilter)
	local iCount = 0
	for _, tMessage in ipairs(self.State.messages) do
		if IsUnread(tMessage) and fnFilter(tMessage) then iCount = iCount + 1 end
	end

	return iCount
end

function Phone:MarkRead(sPeer)
	local tThread = self:GetThreads().byNumber[sPeer]
	if not tThread or tThread.unread == 0 or (self.flNextRead or 0) > RealTime() then return end

	self.flNextRead = RealTime() + READ_DELAY

	for _, tMessage in ipairs(tThread.messages) do
		if IsUnread(tMessage) then tMessage.read = true end
	end

	self:Touch()
	net.Start("Aeris:Phone:Read")
	net.WriteString(sPeer)
	net.SendToServer()
end

function Phone:SendMessage(sTo, sText, sPhoto)
	local flSendAt = math.max(self.flNextMessage or 0, RealTime())
	self.flNextMessage = flSendAt + MESSAGE_DELAY
	timer.Simple(flSendAt - RealTime(), function()
		net.Start("Aeris:Phone:Message")
		net.WriteString(sTo)
		net.WriteString(sText)
		net.WriteString(sPhoto or "")
		net.SendToServer()
	end)
end

function Phone:SaveContact(sNumber, sName)
	net.Start("Aeris:Phone:Contact")
	net.WriteString(sNumber)
	net.WriteString(sName)
	net.SendToServer()
end

function Phone:SaveSettings()
	local tState = self.State
	timer.Create("aeris/phone/save-settings", SETTINGS_DELAY, 1, function()
		if self.State ~= tState then return end

		net.Start("Aeris:Phone:Settings")
		net.WriteUInt(tState.case, 8)
		net.WriteUInt(tState.wallpaper, 8)
		net.WriteUInt(tState.ringtone, 8)
		net.WriteBool(tState.silent)
		net.SendToServer()
	end)
end

function Phone:StartCall(sNumber)
	net.Start("Aeris:Phone:CallStart")
	net.WriteString(sNumber)
	net.SendToServer()
end

function Phone:AnswerCall(bAccept)
	net.Start("Aeris:Phone:CallAnswer")
	net.WriteBool(bAccept)
	net.SendToServer()
end

function Phone:EndCall()
	net.Start("Aeris:Phone:CallEnd")
	net.SendToServer()
end

function Phone:SendEmergency(sText)
	net.Start("Aeris:Phone:Emergency")
	net.WriteString(sText)
	net.SendToServer()
end

function Phone:Alert(sText)
	notification.AddLegacy(sText, NOTIFY_HINT, 5)
end

net.Receive("Aeris:Phone:Sync", function()
	if not net.ReadBool() then
		Phone.State = nil
		Phone.Call = {state = STATE.NONE}
		return
	end

	local iLength = net.ReadUInt(32)
	Phone.State = util.JSONToTable(util.Decompress(net.ReadData(iLength)))
	Phone:Touch()
	hook.Run("Aeris:Phone:Loaded")

	local iUnread = Phone:CountUnread(function(tMessage)
		return tMessage.kind ~= KIND.CALL
	end)
	if iUnread == 0 then return end

	Phone:Alert("Motisma : " .. iUnread .. (iUnread > 1 and " messages non lus" or " message non lu"))
end)

local function DescribeMessage(tMessage)
	if tMessage.kind == KIND.PHOTO then return "Photo" end

	return tMessage.body
end

local function NotifyMessage(tMessage)
	local bUsing = Phone:IsUsing()
	Phone:PlaySound(Phone.State.silent and "Vibrate" or "Message", 0.5)
	if bUsing and Phone.Screen:IsThreadOpen(tMessage.from) then return Phone:MarkRead(tMessage.from) end
	if bUsing then return Phone.Screen:ShowBanner(tMessage) end

	if tMessage.kind == KIND.CALL then
		Phone:Alert("Appel manqué : " .. Phone:GetName(tMessage.from))
	else
		Phone:Alert(Phone:GetName(tMessage.from) .. " : " .. DescribeMessage(tMessage))
	end
end

net.Receive("Aeris:Phone:Message", function()
	local tMessage = {
		id = net.ReadUInt(32),
		from = net.ReadString(),
		to = net.ReadString(),
		body = net.ReadString(),
		photo = net.ReadString(),
		kind = net.ReadUInt(2),
		at = net.ReadUInt(32),
		read = net.ReadBool(),
	}

	local tState = Phone.State
	if not tState then return end

	tState.messages[#tState.messages + 1] = tMessage
	if #tState.messages > MAX_MESSAGES then table.remove(tState.messages, 1) end

	Phone:Touch()
	hook.Run("Aeris:Phone:MessageAdded", tMessage)
	if IsUnread(tMessage) then NotifyMessage(tMessage) end
end)

net.Receive("Aeris:Phone:Read", function()
	local sPeer = net.ReadString()
	if not Phone.State then return end

	for _, tMessage in ipairs(Phone.State.messages) do
		if tMessage.to == sPeer then tMessage.read = true end
	end
end)

net.Receive("Aeris:Phone:Contact", function()
	local sNumber, sName = net.ReadString(), net.ReadString()
	if not Phone.State then return end

	Phone.State.contacts["n" .. sNumber] = sName ~= "" and sName or nil
end)

net.Receive("Aeris:Phone:Share", function()
	Phone.Share = {name = net.ReadString(), expires = CurTime() + CFG.ShareTimeout}
	Phone:PlaySound("Message", 0.5)
end)

function Phone:AnswerShare(bAccept)
	self.Share = nil
	net.Start("Aeris:Phone:ShareAnswer")
	net.WriteBool(bAccept)
	net.SendToServer()
end

function Phone:GetShare()
	local tShare = self.Share
	if tShare and tShare.expires > CurTime() then return tShare end
end

net.Receive("Aeris:Phone:Emergency", function()
	Phone.flNextEmergency = CurTime() + net.ReadUInt(12)
end)

local function StopDialing()
	timer.Remove("aeris/phone/dial")
end

local function StartDialing()
	Phone:PlaySound("Dial", 0.35)
	timer.Create("aeris/phone/dial", 3, 0, function()
		Phone:PlaySound("Dial", 0.35)
	end)
end

net.Receive("Aeris:Phone:CallState", function()
	local iState, sPeer, sReason = net.ReadUInt(2), net.ReadString(), net.ReadString()
	if not Phone.State then return end

	StopDialing()
	Phone.Call = {state = iState, number = sPeer, reason = sReason, since = CurTime()}

	if iState == STATE.OUTGOING then StartDialing() end
	if iState == STATE.INCOMING and Phone.State.silent then Phone:PlaySound("Vibrate", 0.6) end
	if iState == STATE.NONE then Phone:PlaySound("Hangup", 0.4) end
	hook.Run("Aeris:Phone:CallChanged", Phone.Call)
end)

function Phone:IsInCall()
	return self.Call.state ~= STATE.NONE
end

hook.Add("Think", "aeris/phone/follow-weapon", function()
	local bHolding = Phone:IsHolding()
	if bHolding == (Phone.bHolding or false) then return end

	Phone.bHolding = bHolding
	Phone.bStowing = false
	Phone.iPose = bHolding and POSE.USE or POSE.LOWERED
	if bHolding then Phone:PlaySound("Open", 0.4) end
	hook.Run("Aeris:Phone:HoldChanged", bHolding)
	hook.Run("Aeris:Phone:PoseChanged", Phone.iPose)
end)

