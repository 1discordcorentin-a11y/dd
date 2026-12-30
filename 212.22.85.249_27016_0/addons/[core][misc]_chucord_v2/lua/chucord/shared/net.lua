-- oink.industries
-- lua source: addons/[core][misc]_chucord_v2/lua/chucord/shared/net.lua
---@type string
Chucord.NET_LINK = "Chucord_Link"

---@type string
Chucord.NET_EMOJIS = "Chucord_Emojis"

if SERVER then
	util.AddNetworkString(Chucord.NET_LINK)
	util.AddNetworkString(Chucord.NET_EMOJIS)
end

