-- oink.industries
-- lua source: addons/[core][ui]_motd/lua/autorun/__motd_loader.lua
CLib.Require("include/wildcard")

CLib.IncludeWildcard({ "motd/init_*.lua", "motd/*.lua" }, { absolute = true })
CLib.IncludeWildcard("motd/vgui/*.lua", { absolute = true, defaultIncluder = CLib.IncludeClient })

