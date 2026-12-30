-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/core/sh_uniqueid_compatibility.lua
--[[
    Purpose: (required by CPPI) Compatibility with deprecated UniqueID

    Author: chuwurny

    08.08.2026
]]

---@param uid string
---@return boolean
---@diagnostic disable-next-line: unused
function PPP:IsUniqueId(uid)
	return #uid == 10 or #uid ~= 17
end

---@param uid string
---@return string?
function PPP:UniqueIdToSteamId64(uid)
	if not self:IsUniqueId(uid) then
		return uid
	else
		local ply = player.GetByUniqueID(uid)

		if not IsValid(ply) then
			return nil
		end
        ---@cast ply Player

		return ply:SteamID64()
	end
end

