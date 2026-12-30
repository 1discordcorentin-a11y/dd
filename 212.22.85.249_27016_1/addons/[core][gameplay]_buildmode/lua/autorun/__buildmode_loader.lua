-- oink.industries
-- lua source: addons/[core][gameplay]_buildmode/lua/autorun/__buildmode_loader.lua
CLib.Require("chat/addtext")
CLib.Require("include/wildcard")

CLib.IncludeWildcard({
	"build_mode/init_*.lua",
	"build_mode/*.lua",
	"build_mode/features/*.lua",
}, { absolute = true })
