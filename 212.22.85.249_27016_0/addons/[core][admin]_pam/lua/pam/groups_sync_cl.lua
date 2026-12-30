-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/groups_sync_cl.lua
---@class PAM.SyncedGroup
---@field name string
---@field powerLevel number

---@type { [string]?: PAM.SyncedGroup }
PAM.syncedGroups = PAM.syncedGroups or {}

---@diagnostic disable-next-line: unused
function PAM:requestGroupsSync()
	net.Start("pam_groups_sync")
	net.SendToServer()
end

---@return PAM.SyncedGroup
---@diagnostic disable-next-line: unused
function PAM:readGroup()
	local name = net.ReadString()
	local powerLevel = net.ReadDouble()

	if cvars.Bool("developer") then
		print("read group", name, "; power level", powerLevel)
	end

	return { name = name, powerLevel = powerLevel }
end

net.Receive("pam_groups_sync", function()
	local fullSync = net.ReadBool()

	if fullSync then
		PAM.syncedGroups = {}
	end

	local cnt = net.ReadUInt(16)

	if cvars.Bool("developer") then
		print("got pam_groups_sync. count", cnt, "; full sync?", fullSync)
	end

	for _ = 1, cnt do
		local group = PAM:readGroup()

		PAM.syncedGroups[group.name] = group
	end

	PAM:determineGlobalAdminPowerLevels()

	hook.Run("PAM_GroupsSynced", fullSync, cnt)

	if cvars.Bool("developer") then
		print("groups synced!")
	end
end)

hook.Add("InitPostEntity", "PAM_SyncGroups", function()
	PAM:requestGroupsSync()
end)

