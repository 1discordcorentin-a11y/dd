-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/private_rooms/player_sh.lua
---@class (partial) Player
---@field GetPrivateRoom fun(self: Player): ru_private_room?
---@field SetPrivateRoom fun(self: Player, room: ru_private_room?)

---@param ply Player
hook.Add("PvpPlayerSetupDataTables", "PrivateRooms_SetupNetvars", function(ply)
	ply:NetworkVar("Entity", "PrivateRoom")

	if SERVER then
		ply:SetPrivateRoom(NULL)
	end

	ply:NetworkVarNotify("PrivateRoom", function(_, _, old, new)
		if CLIENT then
			-- HACK: fields are not being updated in this call
			timer.Simple(0, function()
				if IsValid(ply) then
					hook.Run("PlayerPrivateRoomChanged", ply, new, old)
				end
			end)
		else
			hook.Run("PlayerPrivateRoomChanged", ply, new, old)
		end
	end)
end)

