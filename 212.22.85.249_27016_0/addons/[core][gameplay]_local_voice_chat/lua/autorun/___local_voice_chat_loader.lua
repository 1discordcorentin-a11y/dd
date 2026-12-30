-- oink.industries
-- lua source: addons/[core][gameplay]_local_voice_chat/lua/autorun/___local_voice_chat_loader.lua
CLib.Require("include/wildcard")

CLib.IncludeWildcard("local_voice_chat/*.lua", { absolute = true })
