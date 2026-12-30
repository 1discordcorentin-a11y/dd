-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/init_sh.lua
---@class PrivateRooms
PrivateRooms = PrivateRooms or {}

---@class PrivateRooms.RoomConfig
---@field name string
---@field size "small"|"medium"|"large"
---@field spawnPos Vector[]
---@field pos1 Vector
---@field pos2 Vector
---@field preview string
---@field publicByDefault boolean
---@field restrictedToGroup? { [string]?: boolean }

---@type ru_private_room[]
PrivateRooms.list = PrivateRooms.list or {}

function PrivateRooms:rebuildList()
	self.list = {}

	local zones = ents.FindByClass("ru_private_room")

	for _, zone in ipairs(zones) do
		if not zone.GetId then
			self.list = {}

			break
		end

		self.list[zone:GetId()] = zone
	end
end

if GAMEMODE then
	PrivateRooms:rebuildList()
end

hook.Add("InitPostEntity", "PrivateRooms_RebuildList", function()
	timer.Simple(0, function()
		PrivateRooms:rebuildList()
	end)
end)

CLib.IncludeWildcard("vgui/*", { defaultIncluder = CLib.IncludeClient })

