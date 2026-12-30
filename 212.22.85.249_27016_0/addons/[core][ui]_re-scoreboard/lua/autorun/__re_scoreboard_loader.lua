-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/autorun/__re_scoreboard_loader.lua
CLib.Require("include/wildcard")
CLib.Require("vgui/lego")
CLib.Require("surface/fonts")

local function load()
	CLib.IncludeWildcard({ "re_scoreboard/init_*.lua", "re_scoreboard/*.lua" }, { absolute = true })
	CLib.IncludeWildcard("re_scoreboard/vgui/*", { absolute = true, defaultIncluder = CLib.IncludeClient })
end

if CLIENT then
	concommand.Add("re_scoreboard_reload", load)
end

load()

