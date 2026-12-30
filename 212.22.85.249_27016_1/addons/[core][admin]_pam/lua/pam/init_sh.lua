-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/init_sh.lua
--[[
    Primitive Admin Module

    Author: chuwurny
]]

PAM = PAM or {}

PAM.utils = PAM.utils or {}

PAM.loading = false

---@diagnostic disable-next-line: unused
function PAM:loadUtils()
	print("loading utils...")

	CLib.IncludeWildcard("utils/*.lua")

	print("utils loaded!")
end

---@diagnostic disable-next-line: unused
function PAM:loadModules()
	print("loading modules...")

	CLib.IncludeWildcard({ "modules/*", "modules/*/init_*.lua", "modules/*/*.lua" })

	print("modules loaded!")
end

function PAM:init()
	print("PAM loading...")

	hook.Run("PAM_PreInit")

	self.loading = true

	self:loadUtils()

	self:loadArgs()
	self:buildArgsIndices()
	self:identifyArgs()

	self:loadModules()

	if SERVER then
		self:loadCommands()

		self:initPermissionsSql()
		self:setupPermissions()

		self:initGroupsSql()
		self:setupGroups()
		self:loadUserGroups()
	end

	hook.Run("PAM_PostInit")

	self.loading = false

	print("PAM loaded!")
end

timer.Simple(0, function()
	PAM:init()
end)

if CLIENT then
	concommand.Add("pam_reload_cl", function()
		PAM:init()
	end)
else
	concommand.Add("pam_reload_sv", function(caller)
		if IsValid(caller) and not caller:IsSuperAdmin() then
			return
		end

		for _, ply in player.Iterator() do
			---@cast ply Player

			ply._PAM_commandsSynced = nil
			ply._PAM_groupsSynced = nil
		end

		PAM:init()

		BroadcastLua("PAM:init()\nPAM:requestCommandsSync()\nPAM:requestGroupsSync()")
	end)
end

