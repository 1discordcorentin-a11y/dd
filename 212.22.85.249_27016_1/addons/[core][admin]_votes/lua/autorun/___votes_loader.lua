-- oink.industries
-- lua source: addons/[core][admin]_votes/lua/autorun/___votes_loader.lua
CLib.Require("include/wildcard")
CLib.Require("chat/addtext")

CLib.IncludeWildcard({
	"votes/*_main.lua",
	"votes/*.lua",
	"votes/handlers/*.lua",
}, { absolute = true })
