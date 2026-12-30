-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/touch_permission/cl_init.lua
---@type { [string]: PPP.TouchPermission }
PPP.touchPermissionsCache = PPP.touchPermissionsCache or {}

PPP.ppp_default_touch_permission = CreateConVar(
	"ppp_default_touch_permission",
	tostring(PPP.touchPermissionToInt["alter"]),
	{ FCVAR_ARCHIVE, FCVAR_USERINFO },
	nil,
	PPP.TOUCH_PERMISSION_MIN_INT,
	PPP.TOUCH_PERMISSION_MAX_INT
)

---@return PPP.TouchPermission
function PPP:GetDefaultTouchPermission()
	return self.intToTouchPermission[
		self.ppp_default_touch_permission:GetInt() --[[@as integer]]
	] or self.defaultTouchPermission
end

---@param target Player
---@param touchPerm PPP.TouchPermission
function PPP:RequestSetTouchPermission(target, touchPerm)
	net.Start("ppp_touch_permissions_sync")
	net.WritePlayer(target)
	net.WriteUInt(self.touchPermissionToInt[touchPerm], self.touchPermissionBits)
	net.SendToServer()
end

---@param target Player|string
---@param default? PPP.TouchPermission
---@return PPP.TouchPermission
function PPP:GetTouchPermission(target, default)
	default = default or self:GetDefaultTouchPermission()

	---@type string
	local targetSid64

	if type(target) == "string" then
		targetSid64 = target
	else
		targetSid64 = target:SteamID64()
	end

	return self.touchPermissionsCache[targetSid64] or default
end

net.Receive("ppp_touch_permissions_sync", function()
	local cnt = net.ReadUInt(32)

	for _ = 1, cnt do
		local targetSid64 = net.ReadUInt64()

		local touchPerm = PPP.intToTouchPermission[
			net.ReadUInt(PPP.touchPermissionBits) --[[@as integer]]
		]

		PPP.touchPermissionsCache[targetSid64] = touchPerm

		hook.Run("PPP_TouchPermissionSynced", targetSid64, touchPerm)
	end
end)

