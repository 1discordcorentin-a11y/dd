-- oink.industries
-- lua source: addons/sam-169/lua/sam/modules/scp.lua
-- LockDown SCP — commandes SAM (categorie "SCP")
-- Charge comme darkrp.lua ; aussi force-include depuis darkrp.lua cote client.

if not sam or not sam.command or not sam.command.new then return end
if sam.command.get_command("scpkc") then return end

local command = sam.command

command.set_category("SCP")

command.new("scpkc")
	:Aliases("scpkc_menu", "ld_keycards")
	:SetPermission("SCPKC_Admin", "admin")
	:Help("Ouvre le menu admin des keycards SCP")
	:DisableNotify()
	:OnExecute(function(ply)
		if IsValid(ply) then
			if SCPKC and SCPKC.OpenConfigMenu then
				SCPKC.OpenConfigMenu(ply)
			else
				ply:SendLua([[RunConsoleCommand("scpkc_menu")]])
			end
		end
	end)
:End()

command.new("scpr")
	:Aliases("scpr_config", "ld_radio")
	:SetPermission("SCPR_Admin", "admin")
	:Help("Ouvre le configurateur radio SCP (canaux / jobs)")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		if SCPR and SCPR.OpenEditor then
			SCPR.OpenEditor(ply)
		else
			local fn = concommand.GetTable()["scpr_config"]
			if fn then fn(ply) end
		end
	end)
:End()

command.new("scpc_edit")
	:Aliases("scpc", "scpc_menu")
	:SetPermission("SCPC_Admin", "superadmin")
	:Help("Ouvre l'editeur d'arbre de carriere SCP")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		if SCPC and SCPC.OpenMenu then
			SCPC.OpenMenu(ply, true)
		else
			ply:SendLua([[RunConsoleCommand("scpc_menu")]])
		end
	end)
:End()

command.new("ld_notify")
	:Aliases("ldnotify", "ld_notify_admin")
	:SetPermission("LD_Notify_Admin", "admin")
	:Help("Ouvre le panneau admin des notifications LockDown")
	:DisableNotify()
	:OnExecute(function(ply)
		if IsValid(ply) then
			ply:SendLua([[RunConsoleCommand("ld_notify_admin")]])
		end
	end)
:End()

command.new("ld_chat_admin")
	:Aliases("ldchat")
	:SetPermission("LD_Chat_Admin", "admin")
	:Help("Droit canal Admin ld_chat (attribuer via rangs SAM)")
	:DisableNotify()
	:OnExecute(function(ply)
		if IsValid(ply) then
			ply:ChatPrint("[ld_chat] Droit canal Admin actif sur votre rang.")
		end
	end)
:End()

