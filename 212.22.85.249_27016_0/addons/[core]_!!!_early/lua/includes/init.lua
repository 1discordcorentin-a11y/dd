-- oink.industries
-- lua source: addons/[core]_!!!_early/lua/includes/init.lua
include("extensions/file.lua")

include("_early/early.lua")
RunString(file.Read("lua/includes/init.lua", "GAME_WRITE"), "includes/init.lua")
include("_early/post_init.lua")
