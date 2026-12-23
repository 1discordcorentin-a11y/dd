-- oink.industries
-- lua source: addons/scp_career/lua/autorun/client/cl_scpc_sam.lua
--[[
	CLIENT — commandes SCP Career visibles dans le menu SAM Commands.
	Doit re-register si absent + wrap open_menu (onglet = client + HasPermission).
]]

local function register()
	local S = _G.sam
	if not (S and S.command and S.command.new and S.command.new_argument) then return false end

	local function isRegistered()
		local command = S.command.get_command("scpc_addlevel")
		return command and command:HasArg("scpc_department") and S.command.get_command("scpc_bypass")
			and S.command.get_command("scpc_addtime_id")
	end

	if isRegistered() then return true end

	-- Le module partagé fournit aussi les formulaires utilisés par SAM côté client.
	local path = "sam/modules/sh_scpc_career.lua"
	if file.Exists(path, "LUA") then
		include(path)
	end
	return isRegistered()
end

local function boot()
	if register() then return end
	local n = 0
	timer.Create("SCPC_SAM_ClientCmds", 0.25, 120, function()
		n = n + 1
		local ready = register()
		if ready or n >= 120 then
			timer.Remove("SCPC_SAM_ClientCmds")
			if not ready then
				ErrorNoHalt("[SCPC] SAM Career: echec enregistrement client apres 30s\n")
			end
		end
	end)
end

hook.Add("InitPostEntity", "SCPC_SAM_ClientCmds", boot)
timer.Simple(0, boot)

-- Re-check a l'ouverture du menu SAM
do
	local function wrap()
		local S = _G.sam
		if not (S and S.menu and S.menu.open_menu) then return end
		if S.menu._ld_scpc_wrapped then return end
		S.menu._ld_scpc_wrapped = true
		local old = S.menu.open_menu
		S.menu.open_menu = function(...)
			register()
			return old(...)
		end
	end
	hook.Add("InitPostEntity", "SCPC_SAM_WrapMenu", wrap)
	timer.Simple(1, wrap)
	timer.Simple(5, wrap)
end

