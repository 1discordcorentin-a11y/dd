-- oink.industries
-- lua source: addons/[core][misc]_image_stickers_extra_whitelist/lua/autorun/client/image_stickers_extra_whitelist_cl.lua
local TYPE_SIMPLE = 1
local TYPE_PATTERN = 2
local TYPE_BLACKLIST = 3

---@type { [1]: 1|2|3, [2]: string }[]
local WHITELIST_EX = {
	{ TYPE_SIMPLE, "static1.e621.net" },
	{ TYPE_SIMPLE, "wimg.rule34.xxx" },
	{ TYPE_SIMPLE, "encrypted-tbn0.gstatic.com" },
	{ TYPE_SIMPLE, "avatars.mds.yandex.net" },
	{ TYPE_SIMPLE, "i.pinimg.com" },
	{ TYPE_SIMPLE, "c.pxhere.com" },
	{ TYPE_SIMPLE, "cdn.donmai.us" },
	{ TYPE_SIMPLE, "img4.gelbooru.com" },
	{ TYPE_SIMPLE, "i.pximg.net" },
	{ TYPE_SIMPLE, "i.ibb.co.com" },
	{ TYPE_SIMPLE, "images.steamusercontent.com" },
	{ TYPE_SIMPLE, "cdn.discordapp.com" },
	{ TYPE_SIMPLE, "files.catbox.moe" },
	{ TYPE_SIMPLE, "n.uguu.se" },
	{ TYPE_PATTERN, "sun%d+-%d+%.vkuserphoto%.ru" },
	{ TYPE_SIMPLE, "github.com" },
}

---@param list { [1]: 1|2|3, [2]: string }[]
---@param type 1|2|3
local function addNoDupe(list, type, url)
	for _, entry in ipairs(list) do
		if entry[2] == url then
			return
		end
	end

	table.insert(list, { type, url })
end

local function load()
	local _, rebuild = debug.getupvalue(ImageStickers.URLWhitelist.ResetToDefaults, 3)
	local _, gurl = debug.getupvalue(rebuild, 3)

	for _, entry in ipairs(WHITELIST_EX) do
		addNoDupe(gurl.default_entries, entry[1], entry[2])
	end

	rebuild()
end

timer.Simple(0, load)

