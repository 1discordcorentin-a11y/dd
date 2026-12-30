-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/utils/sh_isowner.lua
---@param who string|Player
---@param target Entity
---@return boolean
---@diagnostic disable-next-line: unused
function PPP:IsOwner(who, target)
	if not target.PPP then
		return false
	end

	local sid64

	if type(who) == "string" then
		sid64 = who
	else
		sid64 = who:SteamID64()
	end

	return target.PPP.OwnerId64 == sid64
end

