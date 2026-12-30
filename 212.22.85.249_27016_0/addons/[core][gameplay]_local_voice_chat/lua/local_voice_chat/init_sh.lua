-- oink.industries
-- lua source: addons/[core][gameplay]_local_voice_chat/lua/local_voice_chat/init_sh.lua
---@class LocalVoiceChat
---@field CL_ENABLE_CVAR_NAME string # Name of the replicated client convar storing whether local voice chat is enabled.
---@field localVoiceChatEnabled ConVar # Client-side convar (replicated as userinfo) holding the player's preference.
---@field LOCAL_RANGE number # Maximum distance (in units) a local voice chat can be heard from.
---@field cache table<Player, Player[]> # [talker] = listeners that can hear the talker.
---@field popup LocalVoiceChatPopup? # Currently shown popup panel.
---@field lastRecvSync Player[]? # Last received listener list, applied once the popup exists.
LocalVoiceChat = LocalVoiceChat or {}

LocalVoiceChat.CL_ENABLE_CVAR_NAME = "tea_local_voice_chat"
LocalVoiceChat.LOCAL_RANGE = 1000 ^ 2

CLib.IncludeWildcard("vgui/*.lua", { defaultIncluder = CLib.IncludeClient })

