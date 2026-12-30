-- oink.industries
-- lua source: addons/[core][gameplay]_local_voice_chat/lua/local_voice_chat/player_sh.lua
---@class (partial) Player
---@field GetLocalVoiceState fun(self: Player): boolean
---@field SetLocalVoiceState fun(self: Player, state: boolean)

---@param ply Player
hook.Add("PvpPlayerSetupDataTables", "LocalVoiceChat_SetupNetvars", function(ply)
	ply:NetworkVar("Bool", "LocalVoiceState")

	if SERVER then
        ply:SetLocalVoiceState(false)
	end
end)

