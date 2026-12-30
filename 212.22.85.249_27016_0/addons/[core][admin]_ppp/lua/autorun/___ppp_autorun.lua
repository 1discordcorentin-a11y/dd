-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/autorun/___ppp_autorun.lua
print("loading PPP...")

CLib.Require("include/wildcard")
CLib.Require("chat/addtext")
CLib.Require("surface/fonts")

CLib.IncludeWildcard({
	"ppp/*_init.lua",
	"ppp/*.lua",
	"ppp/utils/*.lua",
	"ppp/core/*.lua",
	"ppp/features/*.lua",
	"ppp/features/*/*_init.lua",
	"ppp/features/*/*.lua",
}, { absolute = true })

print("loaded PPP!")

