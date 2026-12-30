-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/entities/ru_private_room/impl/init_cl.lua
---@class (partial) ru_private_room
local ENT = ENT

---@param callback? fun(err?: ru_private_room.RentError)
function ENT:RequestRent(callback)
	net.Start("private_room_rent")
	net.WriteEntity(self)
	net.SendToServer()

	if callback then
		assert(net.Receivers.private_room_rent == nil, "already has callback")

		net.Receive("private_room_rent", function()
			net.Receivers.private_room_rent = nil

			callback((net.ReadBool() and net.ReadString() or nil) --[[@as ru_private_room.RentError]])
		end)
	end
end

---@param callback? fun(err?: ru_private_room.JoinError)
function ENT:RequestJoin(callback)
	net.Start("private_room_join")
	net.WriteEntity(self)
	net.SendToServer()

	if callback then
		assert(net.Receivers.private_room_join == nil, "already has callback")

		net.Receive("private_room_join", function()
			net.Receivers.private_room_join = nil

			callback((net.ReadBool() and net.ReadString() or nil) --[[@as ru_private_room.JoinError]])
		end)
	end
end

---@param max 0|integer
function ENT:RequestModifyMaxPlayers(max)
	net.Start("private_room_modify")
	net.WriteEntity(self)
	net.WriteUInt(0 --[[ max players ]], 4)
	net.WriteUInt(max, 8)
	net.SendToServer()
end

---@param state boolean
function ENT:RequestModifyPrivate(state)
	net.Start("private_room_modify")
	net.WriteEntity(self)
	net.WriteUInt(1 --[[ private ]], 4)
	net.WriteBool(state)
	net.SendToServer()
end

---@param state boolean
function ENT:RequestModifyForceGod(state)
	net.Start("private_room_modify")
	net.WriteEntity(self)
	net.WriteUInt(2 --[[ force god ]], 4)
	net.WriteBool(state)
	net.SendToServer()
end

---@param desc string
---@param callback? fun(err?: "too_long")
function ENT:RequestModifyDescription(desc, callback)
	net.Start("private_room_modify")
	net.WriteEntity(self)
	net.WriteUInt(3 --[[ description ]], 4)
	net.WriteString(desc)
	net.SendToServer()

	if callback then
		assert(net.Receivers.private_room_modify == nil, "already has callback")

		net.Receive("private_room_modify", function()
			net.Receivers.private_room_modify = nil

			callback((net.ReadBool() and net.ReadString() or nil) --[[@as "too_long"?]])
		end)
	end
end

---@param newOwner Player
---@param callback? fun(err?: "not_in_room")
function ENT:RequestModifyOwner(newOwner, callback)
	net.Start("private_room_modify")
	net.WriteEntity(self)
	net.WriteUInt(4 --[[ transfer owner ]], 4)
	net.WritePlayer(newOwner)
	net.SendToServer()

	if callback then
		assert(net.Receivers.private_room_modify == nil, "already has callback")

		net.Receive("private_room_modify", function()
			net.Receivers.private_room_modify = nil

			callback((net.ReadBool() and net.ReadString() or nil) --[[@as "not_in_room"?]])
		end)
	end
end

---@param target Player
---@param allow boolean
function ENT:RequestAllowPlayer(target, allow)
	net.Start("private_room_modify")
	net.WriteEntity(self)
	net.WriteUInt(5 --[[ set allow ]], 4)
	net.WritePlayer(target)
	net.WriteBool(allow)
	net.SendToServer()
end

function ENT:RequestLeave()
	net.Start("private_room_leave")
	net.WriteEntity(self)
	net.SendToServer()
end

