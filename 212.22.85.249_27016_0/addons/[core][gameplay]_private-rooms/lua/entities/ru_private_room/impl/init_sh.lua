-- oink.industries
-- lua source: addons/[core][gameplay]_private-rooms/lua/entities/ru_private_room/impl/init_sh.lua
---@class (partial) ru_private_room : ent_clib_trigger_shared
---@field GetId fun(self: ru_private_room): integer
---@field SetId fun(self: ru_private_room, id: integer)
---@field GetPlayers1AllowedBits fun(self: ru_private_room): integer
---@field SetPlayers1AllowedBits fun(self: ru_private_room, bits: integer)
---@field GetPlayers2AllowedBits fun(self: ru_private_room): integer
---@field SetPlayers2AllowedBits fun(self: ru_private_room, bits: integer)
---@field GetPlayers3AllowedBits fun(self: ru_private_room): integer
---@field SetPlayers3AllowedBits fun(self: ru_private_room, bits: integer)
---@field GetPrivate fun(self: ru_private_room): boolean
---@field SetPrivate fun(self: ru_private_room, private: boolean)
---@field GetForceGod fun(self: ru_private_room): boolean
---@field SetForceGod fun(self: ru_private_room, force: boolean)
---@field GetRoomOwner fun(self: ru_private_room): Player
---@field SetRoomOwner fun(self: ru_private_room, owner: Player)
---@field GetSpawnPos fun(self: ru_private_room): Vector
---@field SetSpawnPos fun(self: ru_private_room, pos: Vector)
---@field GetMaxPlayers fun(self: ru_private_room): integer
---@field SetMaxPlayers fun(self: ru_private_room, max: integer)
---@field GetDescription fun(self: ru_private_room): string
---@field SetDescription fun(self: ru_private_room, desc: string)
---@field GetOwnerAccountID fun(self: ru_private_room): integer
---@field SetOwnerAccountID fun(self: ru_private_room, id: integer)
local ENT = ENT

ENT.Base = "ent_clib_trigger_shared"

ENT.IsRuPrivateRoom = true

---@alias PrivateRooms.ChangedNetvarName
---| "Private"
---| "MaxPlayers"
---| "Description"
---| "RoomOwner"
---| "OwnerAccountID"
---| "ForceGod"

---@type ent_clib_trigger.Filter
ENT.Filter = { IncludePlayers = true, IncludeEntities = true }

---@return PrivateRooms.RoomConfig
function ENT:GetRoomConfig()
	return PrivateRooms.configs[self:GetId()]
end

---@return boolean
function ENT:IsOccupied()
	if CLIENT then
		return self:GetOwnerAccountID() ~= 0
	else
		return self.ownerSid64 ~= nil
	end
end

---@return string?
function ENT:GetOwnerSteamID()
	if not self:IsOccupied() then
		return
	end

	local accountId = self:GetOwnerAccountID()

	local y = bit.band(accountId, 1)
	local z = bit.rshift(accountId, 1)

	-- convert to uint
	accountId = bit.band(accountId, 0xFFFFFFFF) --[[@as integer]]

	return "STEAM_0:" .. y .. ":" .. z
end

---@return string?
function ENT:GetOwnerSteamID64()
	local sid = self:GetOwnerSteamID()

	return sid and util.SteamIDTo64(sid) or nil
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", "Id")
	self:NetworkVar("Int", "Players1AllowedBits")
	self:NetworkVar("Int", "Players2AllowedBits")
	self:NetworkVar("Int", "Players3AllowedBits")
	self:NetworkVar("Bool", "Private")
	self:NetworkVar("Bool", "ForceGod")
	self:NetworkVar("Int", "MaxPlayers")
	self:NetworkVar("String", "Description")
	self:NetworkVar("Entity", "RoomOwner")
	self:NetworkVar("Int", "OwnerAccountID")

	if SERVER then
		self:SetId(0)
		self:SetPlayers1AllowedBits(0)
		self:SetPlayers2AllowedBits(0)
		self:SetPlayers3AllowedBits(0)
		self:SetPrivate(false)
		self:SetForceGod(false)
		self:SetMaxPlayers(0)
		self:SetDescription("")

		self:SetRoomOwner(NULL)
		self:SetOwnerAccountID(0)
	end

	if CLIENT then
		for i = 1, 3 do
			local addBits = (i - 1) * 32

			self:NetworkVarNotify("Players" .. i .. "AllowedBits", function(_, _, oldBits, newBits)
				for j = 0, 31 do
					local newCurBit = bit.band(newBits, bit.lshift(1, j))
					local changed = bit.band(oldBits, bit.lshift(1, j)) ~= newCurBit

					if changed then
						local slot = j + addBits + 1

						self:OnPlayerSlotAllowedChanged(slot, Entity(slot), newCurBit ~= 0)
					end
				end
			end)
		end
	end

	self:NetworkVarNotify("Private", self.OnNetworkVarChanged)
	self:NetworkVarNotify("MaxPlayers", self.OnNetworkVarChanged)
	self:NetworkVarNotify("Description", self.OnNetworkVarChanged)
	self:NetworkVarNotify("RoomOwner", self.OnNetworkVarChanged)
	self:NetworkVarNotify("OwnerAccountID", self.OnNetworkVarChanged)
	self:NetworkVarNotify("ForceGod", self.OnNetworkVarChanged)
end

---@protected
---@param name string
---@param old any
---@param new any
function ENT:OnNetworkVarChanged(name, old, new)
	if cvars.Bool("developer") then
		print("PrivateRoomNetvarChanged", self, name, old, "->", new)
	end

	if CLIENT then
		-- HACK: fields are not being updated in this call
		timer.Simple(0, function()
			if IsValid(self) then
				hook.Run("PrivateRoomNetvarChanged", self, name, new, old)
			end
		end)
	else
		hook.Run("PrivateRoomNetvarChanged", self, name, new, old)
	end
end

---@protected
---@param slot integer
---@param ply Player
---@param allowed boolean
function ENT:OnPlayerSlotAllowedChanged(slot, ply, allowed)
	if cvars.Bool("developer") then
		print("PrivateRoomPlayerSlotAllowedChanged", self, slot, ply, allowed)
	end

	if SERVER then
		self:SV_OnPlayerSlotAllowedChanged(slot, ply, allowed)
	else
		self:CL_OnPlayerSlotAllowedChanged(slot, ply, allowed)
	end

	if CLIENT then
		-- HACK: fields are not being updated in this call
		timer.Simple(0, function()
			if IsValid(self) then
				hook.Run("PrivateRoomPlayerSlotAllowedChanged", self, slot, ply, allowed)
			end
		end)
	else
		hook.Run("PrivateRoomPlayerSlotAllowedChanged", self, slot, ply, allowed)
	end
end

