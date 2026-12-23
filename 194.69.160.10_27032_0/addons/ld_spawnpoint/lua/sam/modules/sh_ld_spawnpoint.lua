-- oink.industries
-- lua source: addons/ld_spawnpoint/lua/sam/modules/sh_ld_spawnpoint.lua
-- SAM · ld_spawnpoint (gestion spawns)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("ld_spawnpoint_manage")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("ld_spawnpoint_manage", "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_spm") then
	return
end

command.set_category("LockDown")

command.new("ld_spm")
	:Aliases("ld_spawnpoint")
	:SetPermission("ld_spawnpoint_manage", "superadmin")
	:Help("Ouvre le gestionnaire de points de spawn")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		ply:SendLua([[RunConsoleCommand("ld_spm")]])
	end)
:End()

command.new("ld_spm_reload")
	:Aliases("ld_spawnpoint_reload")
	:SetPermission("ld_spawnpoint_manage", "superadmin")
	:Help("Recharge les spawns depuis la base SQLite")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_spm_reload"]
		if not fn then
			if IsValid(ply) then ply:ChatPrint("[ld_spawnpoint] Rechargement indisponible.") end
			return
		end
		if fn(ply) and IsValid(ply) then
			ply:sam_send_message("{A} a rechargé les spawns.", { A = ply })
		end
	end)
:End()

