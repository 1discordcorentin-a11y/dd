-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_typing.lua
-- LD Chat · typing indicators
LD_Chat = LD_Chat or {}

local NET = LD_Chat.NET

LD_Chat.Typing = LD_Chat.Typing or {} -- [ply] = { until = t, channel = ch }

local lastSent = false
local lastChannel = "global"
local lastPulse = 0

function LD_Chat.SetLocalTyping(isTyping, channel)
	channel = channel or "global"
	local now = CurTime()
	if isTyping then
		local pulseInterval = math.min(2, (LD_Chat.Config.TypingTimeout or 4) * 0.6)
		if lastSent and lastChannel == channel and (now - lastPulse) < pulseInterval then
			return
		end
		lastPulse = now
		lastSent = true
		lastChannel = channel
		net.Start(NET.TYPING)
		net.WriteBool(true)
		net.WriteString(lastChannel)
		net.SendToServer()
	else
		if not lastSent then return end
		lastSent = false
		net.Start(NET.TYPING)
		net.WriteBool(false)
		net.WriteString(lastChannel)
		net.SendToServer()
	end
end

net.Receive(NET.TYPING, function()
	local ply = net.ReadEntity()
	local typing = net.ReadBool()
	local channel = net.ReadString()
	if not IsValid(ply) or ply == LocalPlayer() then return end

	if typing then
		LD_Chat.Typing[ply] = { until_t = CurTime() + (LD_Chat.Config.TypingTimeout or 4), channel = channel }
	else
		LD_Chat.Typing[ply] = nil
	end
end)

function LD_Chat.GetTypingLabel(channel)
	local names = {}
	local now = CurTime()
	for ply, data in pairs(LD_Chat.Typing) do
		if not IsValid(ply) or (data.until_t or 0) < now then
			LD_Chat.Typing[ply] = nil
		elseif (data.channel or "global") == channel then
			names[#names + 1] = ply:Nick()
		end
	end
	if #names == 0 then return "" end
	if #names == 1 then return names[1] .. " ecrit…" end
	if #names == 2 then return names[1] .. " et " .. names[2] .. " ecrivent…" end
	return names[1] .. " et " .. (#names - 1) .. " autres ecrivent…"
end

hook.Add("Think", "LD_Chat_TypingTimeout", function()
	local now = CurTime()
	for ply, data in pairs(LD_Chat.Typing) do
		if not IsValid(ply) or (data.until_t or 0) < now then
			LD_Chat.Typing[ply] = nil
		end
	end
end)

