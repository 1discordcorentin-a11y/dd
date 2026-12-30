-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/entities/ru_private_room/impl/slots_sh.lua
---@class (partial) ru_private_room
local ENT = ENT

---@param slot integer|Player
---@return boolean
function ENT:IsPlayerSlotAllowed(slot)
	if type(slot) ~= "number" then
		slot = slot:EntIndex() --[[@as integer]] - 1
	end

	local bits

	if slot <= 31 then
		bits = self:GetPlayers1AllowedBits()
	elseif slot <= 63 then
		bits = self:GetPlayers2AllowedBits()
	else
		bits = self:GetPlayers3AllowedBits()
	end

	slot = slot % 32

	return bit.band(bits, bit.lshift(1, slot)) ~= 0
end

---@return Player[]
function ENT:CollectAllAllowedPlayers()
	local allowed = {}

	for _, ply in player.Iterator() do
		---@cast ply Player

		if self:IsPlayerSlotAllowed(ply) then
			table.insert(allowed, ply)
		end
	end

	return allowed
end

---@return integer
function ENT:CountAllowedPlayers()
	local count = 0

	for _, bits in ipairs({
		self:GetPlayers1AllowedBits(),
		self:GetPlayers2AllowedBits(),
		self:GetPlayers3AllowedBits(),
	}) do
		for i = 0, 31 do
			if bit.band(bits, bit.lshift(1, i)) ~= 0 then
				count = count + 1
			end
		end
	end

	return count
end

---@return Player[]
function ENT:CollectAllJoinedPlayers()
	local allowed = {}

	for _, ply in player.Iterator() do
		---@cast ply Player

		if ply:GetPrivateRoom() == self then
			table.insert(allowed, ply)
		end
	end

	return allowed
end

---@return integer
function ENT:CountJoinedPlayers()
	local count = 0

	for _, ply in player.Iterator() do
		---@cast ply Player

		if ply:GetPrivateRoom() == self then
			count = count + 1
		end
	end

	return count
end

