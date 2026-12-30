-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/autorun/___pam_loader.lua
CLib.Require("include/wildcard")
CLib.Require("chat/addtext")
CLib.Require("table/remove")
CLib.Require("table/hasvalue")

CLib.IncludeWildcard({ "pam/init_*.lua", "pam/*.lua" }, { absolute = true })

