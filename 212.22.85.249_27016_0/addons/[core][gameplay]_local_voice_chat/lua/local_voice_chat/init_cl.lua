-- oink.industries
-- lua source: addons/[core][gameplay]_local_voice_chat/lua/local_voice_chat/init_cl.lua
LocalVoiceChat.localVoiceChatEnabled = CreateClientConVar(LocalVoiceChat.CL_ENABLE_CVAR_NAME, "0", false, true)

---@type Player[]?
LocalVoiceChat.lastRecvSync = LocalVoiceChat.lastRecvSync or nil

net.Receive("LocalVoiceChat_Sync", function()
	local count = net.ReadUInt(8)
	local listeners = {}

	for _ = 1, count do
		local ply = net.ReadPlayer()

		if IsValid(ply) then
			listeners[#listeners + 1] = ply
		end
	end

	if IsValid(LocalVoiceChat.popup) then
		LocalVoiceChat.popup:SetPlayers(listeners)
	else
		LocalVoiceChat.lastRecvSync = listeners
	end
end)

---@type boolean?
local oSpeakState

hook.Add("Tick", "LocalVoiceChat", function()
	if not LocalVoiceChat.localVoiceChatEnabled:GetBool() then
		if IsValid(LocalVoiceChat.popup) then
			LocalVoiceChat.popup:Close()
		end

		return
	end

	local speaking = LocalPlayer():IsSpeaking()

	if speaking == oSpeakState then
		return
	end

	if cvars.Bool("developer") then
		print("speaking state changed: new", speaking, "old", tostring(oSpeakState))
	end

	oSpeakState = speaking

	if speaking then
		if not IsValid(LocalVoiceChat.popup) then
			LocalVoiceChat.popup = vgui.Create("LocalVoiceChatPopup")
		end

		if LocalVoiceChat.lastRecvSync then
			LocalVoiceChat.popup:SetPlayers(LocalVoiceChat.lastRecvSync)
			LocalVoiceChat.lastRecvSync = nil
		else
			LocalVoiceChat.popup:SetPlayers({})
		end
	else
		if IsValid(LocalVoiceChat.popup) then
			LocalVoiceChat.popup:Close()
		end
	end
end)

if IsValid(LocalVoiceChat.popup) then
	LocalVoiceChat.popup:Remove()
end

