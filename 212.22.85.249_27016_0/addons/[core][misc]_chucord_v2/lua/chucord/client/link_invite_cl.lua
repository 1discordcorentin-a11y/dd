-- oink.industries
-- lua source: addons/[core][misc]_chucord_v2/lua/chucord/client/link_invite_cl.lua
local RESPONSE_TIMEOUT = 20

---@type fun(code: string|nil)|nil
local pending = nil

net.Receive(Chucord.NET_LINK, function()
	local ok = net.ReadBool()
	local code = nil

	if ok then
		code = net.ReadString()
	end

	local callback = pending
	pending = nil

	if callback ~= nil then
		callback(code)
	end
end)

--- Requests a personal one-time Discord invite link of the local player.
--- The invite is valid for one week and reused while it is still alive.
---@param callback fun(code: string|nil) # Invite code, nil when it could not be created
---@return boolean requested # false when a request is already in flight
function Chucord:requestDiscordLink(callback)
	if pending ~= nil then
		return false
	end

	pending = callback

	net.Start(self.NET_LINK)
	net.SendToServer()

	-- Never leak the callback if the server stays silent.
	timer.Simple(RESPONSE_TIMEOUT, function()
		if pending == callback then
			pending = nil

			callback(nil)
		end
	end)

	return true
end

