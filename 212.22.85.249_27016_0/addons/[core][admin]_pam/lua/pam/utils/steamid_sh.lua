-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/utils/steamid_sh.lua
---@param steamId string
---@return "32"|"64"|nil
function PAM.utils.determineSteamIdFormat(steamId)
	if steamId:match("^STEAM_%d:%d:%d+$") then
		return "32"
	elseif steamId:match("^7656%d%d%d%d%d%d%d%d%d%d%d%d*$") then
		return "64"
	end
end

---@param v Player|string
---@return string?
function PAM.utils.toSteamId64(v)
	if type(v) == "string" then
		local format = PAM.utils.determineSteamIdFormat(v)

		if format == "32" then
			return util.SteamIDTo64(v)
		elseif format == "64" then
			return v
		end
	else
		return v:SteamID64()
	end
end

---@param v Player|string
---@return string?
function PAM.utils.toSteamId32(v)
	if type(v) == "string" then
		local format = PAM.utils.determineSteamIdFormat(v)

		if format == "32" then
			return v
		elseif format == "64" then
			return util.SteamIDTo64(v)
		end
	else
		return v:SteamID()
	end
end

