-- oink.industries
-- lua source: addons/[core][misc]_player-tags/lua/autorun/player_tags_sh.lua
PlayerTags = PlayerTags or {}

---@class PlayerTags.TagInfo
---@field id string
---@field name string
---@field icon string

PlayerTags.TAG_THE_RUSSIAN = bit.lshift(1, 0)
PlayerTags.TAG_NAIVE = bit.lshift(1, 1)
PlayerTags.TAG_DRACHOMEN = bit.lshift(1, 2)
PlayerTags.TAG_THANKS_FOR_SERVICE = bit.lshift(1, 3)
PlayerTags.TAG_SUPPORTER = bit.lshift(1, 4)

---@type { [integer]?: PlayerTags.TagInfo }
PlayerTags.info = {
	[PlayerTags.TAG_THE_RUSSIAN] = {
		id = "rus",
		name = "Более Русский чем Россия!",
		icon = "flags16/ru.png",
	},
	[PlayerTags.TAG_NAIVE] = {
		id = "naive",
		name = "Слишком наивный для этого мира...",
		icon = "icon16/weather_sun.png",
	},
	[PlayerTags.TAG_DRACHOMEN] = {
		id = "drachomen",
		name = "Драчомен спермострелов",
		icon = "icon16/fire.png",
	},
	[PlayerTags.TAG_THANKS_FOR_SERVICE] = {
		id = "past_admin",
		name = "Почётная награда за верную службу администратором Русского сервера",
		icon = "icon16/medal_gold_1.png",
	},
	[PlayerTags.TAG_SUPPORTER] = { id = "supporter", name = "Поддержал сервер", icon = "icon16/heart.png" },
}

---@type integer[]
PlayerTags.ALL = table.GetKeys(PlayerTags.info)

---@class Player
---@field GetPlayerTags fun(self: Player): integer
---@field SetPlayerTags fun(self: Player, tags: integer)
local PLAYER = FindMetaTable("Player")

---@param ... integer
---@return boolean
function PLAYER:HasPlayerTag(...)
	local mask = bit.band(...)

	return bit.band(self:GetPlayerTags(), mask) == mask
end

---@param ply Player
hook.Add("PvpPlayerSetupDataTables", "PlayerTags", function(ply)
	ply:NetworkVar("Int", "PlayerTags")

	if SERVER then
		ply:SetPlayerTags(0)
	end
end)

