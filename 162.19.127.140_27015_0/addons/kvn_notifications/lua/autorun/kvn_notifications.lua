-- oink.industries
-- lua source: addons/kvn_notifications/lua/autorun/kvn_notifications.lua



local PARTAGE = { "kvn_notifs/sh_config.lua", "kvn_notifs/sh_textes.lua" }
local CLIENT_ = { "kvn_notifs/cl_icones.lua", "kvn_notifs/cl_notifs.lua" }

if SERVER then
	for _, f in ipairs(PARTAGE) do AddCSLuaFile(f) include(f) end
	for _, f in ipairs(CLIENT_) do AddCSLuaFile(f) end
	include("kvn_notifs/sv_notifs.lua")
else
	for _, f in ipairs(PARTAGE) do include(f) end
	for _, f in ipairs(CLIENT_) do include(f) end
end

