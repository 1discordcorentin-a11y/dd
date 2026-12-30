-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/touch_permission/cl_sync_on_join.lua
hook.Add("InitPostEntity", "PPP_TouchPermission_SyncAll", function()
	net.Start("ppp_touch_permissions_sync")
	net.SendToServer()
end)

