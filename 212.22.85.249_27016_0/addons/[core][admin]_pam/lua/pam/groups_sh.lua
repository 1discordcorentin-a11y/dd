-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/groups_sh.lua
PAM.adminPowerLevel = PAM.adminPowerLevel or 100.0
PAM.superAdminPowerLevel = PAM.superAdminPowerLevel or 1337.0

function PAM:determineGlobalAdminPowerLevels()
	local determinedAdmin = false
	local determinedSuperAdmin = false

	for _, group in pairs(SERVER and self.groups or self.syncedGroups) do
		---@cast group PAM.Group|PAM.SyncedGroup

		if not determinedAdmin and group.name == "admin" then
			self.adminPowerLevel = group.powerLevel

			determinedAdmin = true
		elseif not determinedSuperAdmin and group.name == "superadmin" then
			self.superAdminPowerLevel = group.powerLevel

			determinedSuperAdmin = true
		end

		if determinedAdmin and determinedSuperAdmin then
			break
		end
	end
end

