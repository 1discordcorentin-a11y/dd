-- oink.industries
-- lua source: addons/[core][misc]_chucord_v2/lua/chucord/client/emoji_sync_cl.lua
--- Puts the emoji list the server sends into a "Discord" category in CustomChat. Emoji ids are the
--- Discord names, so `:name:` resolves the same way in game chat and in Discord.

local CATEGORY_NAME = "Discord"

local CDN_URL = "https://cdn.discordapp.com/emojis/"

language.Add("custom_chat.Discord", "Discord")

---@type { name: string, id: string, animated: boolean }[]?
Chucord.emojiList = Chucord.emojiList or nil

---@type table?
Chucord.emojiCustomChatCategory = Chucord.emojiCustomChatCategory or nil

---@param name string
---@return table?
---@return integer?
local function findCategory(name)
	for i, candidate in ipairs(CustomChat.emojiCategories) do
		if candidate.name == name then
			return candidate, i
		end
	end
end

---@param emoji { name: string, id: string, animated: boolean }
---@return string
local function emojiUrl(emoji)
	return CDN_URL .. emoji.id .. (emoji.animated and ".gif" or ".png")
end

---@param list { name: string, id: string, animated: boolean }[]
local function apply(list)
	Chucord.emojiCustomChatCategory = Chucord.emojiCustomChatCategory or findCategory(CATEGORY_NAME)

	-- A refresh has to unregister the previous entries first, or an emoji deleted in Discord keeps
	-- resolving to a dead url.
	if Chucord.emojiCustomChatCategory ~= nil then
		for _, item in ipairs(Chucord.emojiCustomChatCategory.items) do
			if CustomChat.emojis[item.id] == item then
				CustomChat.emojis[item.id] = nil
			end
		end
	end

	local items = {}

	for _, emoji in ipairs(list) do
		local existing = CustomChat.emojis[emoji.name]

		-- AddEmojiCategory overwrites unconditionally, unlike AddCustomEmoji, so a guild emoji
		-- named like a stock one would shadow it.
		if existing == nil or not existing.isBuiltIn then
			items[#items + 1] = { id = emoji.name, url = emojiUrl(emoji) }
		end
	end

	if Chucord.emojiCustomChatCategory == nil then
		CustomChat.AddEmojiCategory(CATEGORY_NAME, items)
		local categoryIdx = #CustomChat.emojiCategories
		Chucord.emojiCustomChatCategory = CustomChat.emojiCategories[categoryIdx]

		table.remove(CustomChat.emojiCategories, categoryIdx)
		table.insert(CustomChat.emojiCategories, 2, Chucord.emojiCustomChatCategory)

		return
	end

	Chucord.emojiCustomChatCategory.items = items

	for _, item in ipairs(items) do
		CustomChat.emojis[item.id] = item
	end
end

--- CustomChat may still be loading when the first list arrives, so the list is held until both
--- sides exist.
local function tryApply()
	if not CustomChat or Chucord.emojiList == nil then
		return
	end

	local list = Chucord.emojiList

	Chucord.emojiList = nil

	apply(list)
end

hook.Add("InitPostEntity", "Chucord_EmojiSyncRequest", function()
	net.Start(Chucord.NET_EMOJIS)
	net.SendToServer()
end)

net.Receive(Chucord.NET_EMOJIS, function()
	local count = net.ReadUInt(16)

	Chucord.emojiList = {}

	for i = 1, count do
		Chucord.emojiList[i] = { name = net.ReadString(), id = net.ReadUInt64(), animated = net.ReadBool() }
	end

	tryApply()
end)

tryApply()

