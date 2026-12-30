-- oink.industries
-- lua source: addons/[core][misc]_chucord_v2/lua/autorun/chucord_init.lua
---@class Chucord
Chucord = Chucord or {}

CLib.Require("chat/addtext")
CLib.Require("include/wildcard")

CLib.IncludeWildcard("chucord/shared/*.lua", { absolute = true, defaultIncluder = CLib.IncludeShared })

if SERVER then
	CLib.IncludeWildcard({
		"chucord/config.lua",
		"chucord/*.lua",
		"chucord/features/*.lua",
		"chucord/commands/*.lua",
	}, { absolute = true, defaultIncluder = CLib.IncludeServer })
end

CLib.IncludeWildcard("chucord/client/*.lua", { absolute = true, defaultIncluder = CLib.IncludeClient })

