-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/core/cl_query_owner.lua
--[[
    Purpose: Cache ownership to not overwhelm client with many data

    Author: chuwurny

    08.08.2026
]]

---@type { [Entity]: { SteamId64: string?, Player?: Player, LastQuery: number }|"wait" }
PPP.ownershipCache = PPP.ownershipCache or setmetatable({}, { __mode = "k" })

---@param ent Entity
---@return { SteamId64: string?, Player?: Player }|PPP.CPPI_DEFER
function PPP:QueryOwner(ent)
	local entry = self.ownershipCache[ent]

	if entry == "wait" then
		return CPPI.CPPI_DEFER
	elseif not entry then
		self:RequestOwner(ent)

		return CPPI.CPPI_DEFER
	elseif (entry.LastQuery + self.ppp_cache_live_time:GetFloat()) < CurTime() then
		if entry.LastQuery ~= 0 then
			self:RequestOwner(ent)
		end

		return CPPI.CPPI_DEFER
	end

	return entry
end

---@param ent Entity
---@diagnostic disable-next-line: unused
function PPP:RequestOwner(ent)
	local entry = self.ownershipCache[ent]

	if not entry then
		self.ownershipCache[ent] = "wait"
	elseif entry ~= "wait" then
		entry.LastQuery = 0
	end

	net.Start("ppp_query_owner")
	net.WriteEntity(ent)
	net.SendToServer()
end

net.Receive("ppp_query_owner", function()
	local ent = net.ReadEntity()

	if not IsValid(ent) then
		return
	end

	local ownerId = net.ReadBool() and net.ReadUInt64() or nil

	PPP.ownershipCache[ent] =
		{ LastQuery = CurTime(), Player = ownerId and player.GetBySteamID64(ownerId) or NULL, SteamId64 = ownerId }
end)

