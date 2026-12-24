-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_input.lua
-- LD Chat · send helpers + reply + history
LD_Chat = LD_Chat or {}

local NET = LD_Chat.NET

LD_Chat.ReplyTarget = nil
LD_Chat.SendHistory = LD_Chat.SendHistory or {}
LD_Chat._HistIndex = 0
LD_Chat.SpeakMode = LD_Chat.SpeakMode or "hrp"
LD_Chat.ActiveChannel = LD_Chat.ActiveChannel or "general"

function LD_Chat.SetReplyTarget(msg)
	if msg and msg.channel ~= LD_Chat.ActiveChannel then
		local channel = msg.channel
		local roomId = LD_Chat.ParseRoomId(channel)
		if roomId and not LD_Chat.GetRoom(roomId) then return end
		if channel == "dept" and msg.deptCategory ~= LD_Chat.GetDepartmentCategory(LocalPlayer()) then return end
		if channel == "admin" and not LD_Chat.CanUseAdminChat(LocalPlayer()) then return end
		LD_Chat.SetActiveChannel(channel)
	end
	LD_Chat.ReplyTarget = msg
	hook.Run("LD_Chat_ReplyChanged", msg)
end

function LD_Chat.ClearReply()
	LD_Chat.ReplyTarget = nil
	hook.Run("LD_Chat_ReplyChanged", nil)
end

hook.Add("LD_Chat_ChannelChanged", "LD_Chat_ClearChannelReply", function(channel)
	if LD_Chat.ReplyTarget and LD_Chat.ReplyTarget.channel ~= channel then
		LD_Chat.ClearReply()
	end
end)

function LD_Chat.SetSpeakMode(mode)
	LD_Chat.SpeakMode = mode or "hrp"
	hook.Run("LD_Chat_SpeakModeChanged", LD_Chat.SpeakMode)
end

function LD_Chat.PushSendHistory(text)
	if not text or text == "" then return end
	local h = LD_Chat.SendHistory
	if h[#h] == text then return end
	h[#h + 1] = text
	while #h > 40 do table.remove(h, 1) end
	LD_Chat._HistIndex = #h + 1
end

function LD_Chat.HistoryNavigate(dir)
	local h = LD_Chat.SendHistory
	if #h == 0 then return nil end
	LD_Chat._HistIndex = math.Clamp((LD_Chat._HistIndex or (#h + 1)) + dir, 1, #h + 1)
	if LD_Chat._HistIndex > #h then return "" end
	return h[LD_Chat._HistIndex]
end

function LD_Chat.SendChat(text, kind)
	kind = kind or "chat"
	local channel = LD_Chat.ActiveChannel or "general"
	if channel == "dept" and not LD_Chat.GetDepartmentCategory(LocalPlayer()) then
		LD_Chat.SetActiveChannel("general")
		return
	end
	local replyTo = LD_Chat.ReplyTarget and LD_Chat.ReplyTarget.id or ""
	local mode = LD_Chat.SpeakMode or "hrp"
	local historyText

	if kind ~= "gif" then
		local maxLen = LD_Chat.GetMaxMessageLength and LD_Chat.GetMaxMessageLength() or 160
		text = string.Trim(tostring(text or ""))
		-- Route // messages through the existing global HRP mode for this send only.
		if kind == "chat" and string.StartWith(text, "//") then
			historyText = text
			text = string.Trim(string.sub(text, 3))
			channel = "general"
			mode = "hrp"
			replyTo = ""
		end
		if #text > maxLen then
			text = string.sub(text, 1, maxLen)
		end
		local lp = LocalPlayer()
		if not (LD_Chat.CanBypassLineLimit and LD_Chat.CanBypassLineLimit(lp)) then
			local maxLines = LD_Chat.GetMaxMessageLines and LD_Chat.GetMaxMessageLines() or 4
			if LD_Chat.ClampMessageLines then
				text = LD_Chat.ClampMessageLines(text, maxLines)
			end
		end
		if text == "" then return end
	end

	if channel == "global" then channel = "general" end
	if channel == "team" then channel = "dept" end

	local roomId = LD_Chat.ParseRoomId and LD_Chat.ParseRoomId(channel)
	if roomId then
		LD_Chat.SendPM(roomId, text, kind, replyTo)
	else
		net.Start(NET.SEND)
		net.WriteString(channel)
		net.WriteString(mode)
		net.WriteString(kind)
		net.WriteString(text or "")
		net.WriteString(replyTo)
		net.SendToServer()
	end

	-- Command output comes from the server; never echo the raw command locally.
	local commandPrefix = (GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.chatCommandPrefix) or "/"
	local isChatCommand = not roomId and string.sub(text or "", 1, 1) == commandPrefix
	-- Optimistic local echo so the open window updates immediately
	if kind ~= "gif" and not isChatCommand and LD_Chat.PushMessage and LD_Chat.NewMessageId then
		local lp = LocalPlayer()
		local echoId = "tmp_" .. LD_Chat.NewMessageId()
		local echo = {
			id = echoId,
			channel = roomId and LD_Chat.RoomChannel(roomId) or channel,
			authorEnt = lp,
			authorName = IsValid(lp) and lp:Nick() or "?",
			authorSteam = IsValid(lp) and lp:SteamID64() or "",
			usergroup = IsValid(lp) and lp:GetUserGroup() or "",
			title = IsValid(lp) and lp:GetNW2String("ld_chat_title", "") or "",
			text = text or "",
			replyTo = replyTo or "",
			replyPreview = "",
			stamp = os.time(),
			kind = kind or "chat",
			mode = roomId and "pm" or mode,
			deptCategory = "",
		}
		if channel == "dept" then
			echo.deptCategory = LD_Chat.GetDepartmentCategory(lp) or ""
		end
		LD_Chat._pendingEcho = { id = echoId, text = echo.text, channel = echo.channel, t = CurTime() }
		LD_Chat.PushMessage(echo)
	end

	if kind == "chat" then
		LD_Chat.PushSendHistory(historyText or text)
	end
	LD_Chat.ClearReply()
	LD_Chat.SetLocalTyping(false, channel)
end

