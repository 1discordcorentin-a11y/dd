-- oink.industries
-- lua source: addons/scp_keycards/lua/sam/modules/sh_scpkc.lua
-- SAM · scp_keycards (menu + save/load/wipe)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("SCPKC_Admin")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("SCPKC_Admin", "SCP", "admin")
	end
end

command.set_category("SCP")

-- Menu : enregistre seulement si sam_scp_permissions ne l'a pas deja fait
if not (command.get_command and command.get_command("scpkc")) then
	command.new("scpkc")
		:Aliases("scpkc_menu", "ld_keycards")
		:SetPermission("SCPKC_Admin", "admin")
		:Help("Ouvre le menu admin des keycards SCP")
		:DisableNotify()
		:OnExecute(function(ply)
			if not IsValid(ply) then return end
			if SCPKC and SCPKC.OpenConfigMenu then
				SCPKC.OpenConfigMenu(ply)
			else
				ply:SendLua([[RunConsoleCommand("scpkc_menu")]])
			end
		end)
	:End()
end

if command.get_command and command.get_command("scpkc_save") then
	return
end

command.new("scpkc_save")
	:SetPermission("SCPKC_Admin", "admin")
	:Help("Sauvegarde les acces keycards de la map")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["scpkc_save"]
		if fn then fn(ply) end
		if IsValid(ply) then
			ply:sam_send_message("{A} a sauvegarde les keycards.", { A = ply })
		end
	end)
:End()

command.new("scpkc_load")
	:SetPermission("SCPKC_Admin", "admin")
	:Help("Charge les acces keycards depuis le fichier map")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["scpkc_load"]
		if fn then fn(ply) end
		if IsValid(ply) then
			ply:sam_send_message("{A} a charge les keycards.", { A = ply })
		end
	end)
:End()

command.new("scpkc_wipe")
	:Aliases("scpkc_unlock_all")
	:SetPermission("SCPKC_Admin", "admin")
	:Help("Purge TOUS les verrous keycards de la map (irreversible)")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["scpkc_unlock_all"]
		if fn then fn(ply) end
		if IsValid(ply) then
			ply:sam_send_message("{A} a purge tous les verrous keycards.", { A = ply })
		end
	end)
:End()

