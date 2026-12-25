-- oink.industries
-- lua source: lua/zph/cl_voice_calls.lua
ZPH.Voice = ZPH.Voice or { state = "idle", peer = nil, started = 0 }
-- Вхідний дзвінок - картка запрошення зліва (cl_invites): F2 відповісти, F1 відхилити.
local function CloseIncomingFrame()
	ZPH.CloseInvite("call")
end

local function ShowIncomingFrame(caller, video)
	ZPH.ShowInvite({
		id = "call", seconds = 30,
		title = video and "Incoming FaceTime" or "Incoming call",
		sub = IsValid(caller) and caller:Nick() or "Player",
		asset = video and "zph/apps/ios_facetime.png" or "zph/apps/ios_phone.png",
		onAccept = function()
			if ZPH.AnswerVoiceCall(true) then
				ZPH.TakeOutPhone(function() ZPH.OpenApp(video and "facetime" or "dialer") end)
			end
		end,
		onDecline = function() ZPH.AnswerVoiceCall(false) end,
	})
end

local function StopLocalVoice()
	if permissions and permissions.EnableVoiceChat then permissions.EnableVoiceChat(false) end
end

local function Changed()
	if IsValid(ZPH.App) and (ZPH.App.AppId == "dialer" or ZPH.App.AppId == "facetime") and ZPH.App.Refresh then
		ZPH.App:Refresh()
	end
end

local function ClearVoice(reason, quiet)
	StopLocalVoice()
	CloseIncomingFrame()
	ZPH.PendingVoiceCall = nil
	ZPH.PendingVoiceVideo = nil
	ZPH.Voice.state = "idle"
	ZPH.Voice.peer = nil
	ZPH.Voice.video = false
	ZPH.Voice.started = 0
	if reason and reason ~= "" and not quiet then ZPH.Notify(reason, "", "info") end
	Changed()
end

function ZPH.CallPlayer(ply, video)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if ply == LocalPlayer() then ZPH.Notify("You cannot call yourself", "", "err") return false end
	if ZPH.Voice.state ~= "idle" or IsValid(ZPH.PendingVoiceCall) then
		ZPH.Notify("Line is busy", "End your current call first", "err")
		return false
	end
	ZPH.Voice.state = "outgoing"
	ZPH.Voice.peer = ply
	ZPH.Voice.video = video == true
	ZPH.Voice.started = CurTime()
	net.Start("ZPH_Voice_Request")
		net.WriteEntity(ply)
		net.WriteBool(ZPH.Voice.video)
	net.SendToServer()
	Changed()
	return true
end

function ZPH.AnswerVoiceCall(accept)
	local caller = ZPH.PendingVoiceCall
	if not IsValid(caller) then return false end
	net.Start("ZPH_Voice_Answer")
		net.WriteEntity(caller)
		net.WriteBool(accept and true or false)
	net.SendToServer()
	ZPH.PendingVoiceCall = nil
	if accept then
		ZPH.Voice.state = "connecting"
		ZPH.Voice.peer = caller
		ZPH.Voice.video = ZPH.PendingVoiceVideo == true
		ZPH.Voice.started = CurTime()
	else
		ZPH.Voice.state = "idle"
		ZPH.Voice.peer = nil
		ZPH.Voice.video = false
		ZPH.Voice.started = 0
	end
	ZPH.PendingVoiceVideo = nil
	Changed()
	return true
end

function ZPH.EndVoiceCall()
	if ZPH.Voice.state == "idle" and not IsValid(ZPH.PendingVoiceCall) then return end
	net.Start("ZPH_Voice_Stop")
	net.SendToServer()
	ClearVoice(nil, true)
end

net.Receive("ZPH_Voice_Incoming", function()
	local caller = net.ReadEntity()
	local video = net.ReadBool()
	if not IsValid(caller) or not caller:IsPlayer() then return end
	if ZPH.Voice.state ~= "idle" or IsValid(ZPH.PendingVoiceCall) then
		net.Start("ZPH_Voice_Answer")
			net.WriteEntity(caller)
			net.WriteBool(false)
		net.SendToServer()
		return
	end
	ZPH.PendingVoiceCall = caller
	ZPH.PendingVoiceVideo = video
	ShowIncomingFrame(caller, video)
	ZPH.Notify(video and "Incoming FaceTime" or "Incoming Call", caller:Nick() .. " is calling", "warn")
	Changed()
end)

net.Receive("ZPH_Voice_Status", function()
	local state = net.ReadString()
	local peer = net.ReadEntity()
	local reason = net.ReadString()
	local video = net.ReadBool()
	if state == "active" then
		CloseIncomingFrame()
		ZPH.PendingVoiceCall = nil
		ZPH.PendingVoiceVideo = nil
		ZPH.Voice.state = "active"
		ZPH.Voice.peer = IsValid(peer) and peer or nil
		ZPH.Voice.video = video
		ZPH.Voice.started = CurTime()
		if permissions and permissions.EnableVoiceChat then permissions.EnableVoiceChat(true) end
		ZPH.Notify("Call connected", IsValid(peer) and peer:Nick() or "", "ok")
		Changed()
		return
	end

	if state == "ended" or state == "idle" then
		local current = ZPH.Voice.peer == peer or ZPH.PendingVoiceCall == peer
		if current or ZPH.Voice.state ~= "idle" or IsValid(ZPH.PendingVoiceCall) then
			ClearVoice(reason, reason == "Call ended" or reason == "Call declined")
		end
	end
end)

hook.Add("ShutDown", "ZPH_StopVoiceTransmit", StopLocalVoice)

