-- oink.industries
-- lua source: addons/ld_chat/lua/autorun/ld_chat_init.lua
-- LD Chat · loader · dépend de ld_ui · .cursor/DESIGN.md
LD_Chat = LD_Chat or {}

local root = "ld_chat"

local shared = {
	root .. "/shared/sh_config.lua",
	root .. "/shared/sh_net.lua",
	root .. "/shared/sh_tags.lua",
	root .. "/shared/sh_emojis.lua",
}

local server = {
	root .. "/server/sv_chat.lua",
	root .. "/server/sv_rooms.lua",
	root .. "/server/sv_admin.lua",
}

local client = {
	root .. "/client/cl_emoji_web.lua",
	root .. "/client/cl_parser.lua",
	root .. "/client/cl_history.lua",
	root .. "/client/cl_typing.lua",
	root .. "/client/cl_picker.lua",
	root .. "/client/cl_rooms.lua",
	root .. "/client/cl_input.lua",
	root .. "/client/cl_settings.lua",
	root .. "/client/cl_shell.lua",
}

if SERVER then
	for _, f in ipairs(shared) do AddCSLuaFile(f) end
	for _, f in ipairs(client) do AddCSLuaFile(f) end
end

for _, f in ipairs(shared) do include(f) end

if SERVER then
	-- PNG/VTF drops in materials/ld_chat/emojis → FastDL auto
	local n = LD_Chat.AddCustomEmojisToFastDL and LD_Chat.AddCustomEmojisToFastDL() or 0
	if n > 0 then
		MsgN(string.format("[ld_chat] %d emoji file(s) registered for FastDL", n))
	end
	for _, f in ipairs(server) do include(f) end
end

if CLIENT then
	-- Wait for the UI implementation, not just its namespace created by other addons.
	-- Returns boolean: true once all chat client files have been included.
	local function boot()
		local UI = _G.LDUI
		if not UI or not isfunction(UI.S) or not istable(UI.C)
			or not istable(UI.Mat) or not isfunction(UI.Frame)
			or not isfunction(UI.StyleScroll) then return false end
		for _, f in ipairs(client) do include(f) end
		return true
	end

	local booted = boot()
	hook.Add("InitPostEntity", "LD_Chat_Boot", function()
		hook.Remove("InitPostEntity", "LD_Chat_Boot")
		if not booted and not boot() then
			ErrorNoHalt("[ld_chat] LDUI missing or incomplete - enable addon ld_ui.\n")
			return
		end
		if isfunction(LD_Chat.OnClientReady) then
			LD_Chat.OnClientReady()
		end
	end)
end

