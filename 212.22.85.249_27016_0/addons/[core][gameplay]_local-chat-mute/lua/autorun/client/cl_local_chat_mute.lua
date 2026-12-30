-- oink.industries
-- lua source: addons/[core][gameplay]_local-chat-mute/lua/autorun/client/cl_local_chat_mute.lua
---@class Player
---@field _isLocalChatMuted? boolean

local PHRASES = {
	"бла-бла-бла",
	"играет на " .. GetHostName(),
	"мычит",
	"в муте",
	"...",
	"что-то пиздаболит",
	"что-то галаголит",
	"пытается что-то сказать",
	"предпочитает молчать",
	"игнорируется",
	"не имеет права голоса",
	"находится у тебя в муте",
}

---@type true?
local IGNORE_NEXT_CALL

hook.Add("OnPlayerChat", "LocalChatMute", function(speaker, text, ...)
	if IGNORE_NEXT_CALL then
		return
	end

	if not speaker._isLocalChatMuted then
		return
	end

	text = "<140,140,140>*" .. PHRASES[math.random(#PHRASES)] .. "*"

	if CustomChat and CustomChat.lastReceivedMessage then
		CustomChat.lastReceivedMessage.text = text
	end

	IGNORE_NEXT_CALL = true
	hook.Run("OnPlayerChat", speaker, text, ...)
	IGNORE_NEXT_CALL = nil

	return true
end, PRE_HOOK_RETURN)

