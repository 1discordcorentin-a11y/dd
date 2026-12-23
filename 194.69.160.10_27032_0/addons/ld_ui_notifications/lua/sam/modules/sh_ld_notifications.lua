-- oink.industries
-- lua source: addons/ld_ui_notifications/lua/sam/modules/sh_ld_notifications.lua
-- SAM · ld_ui_notifications (panel admin + reload)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_Notify_Admin")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_Notify_Admin", "LockDown", "admin")
	end
end

if command.get_command and command.get_command("ld_notify") then
	return
end

command.set_category("LockDown")

command.new("ld_notify")
	:Aliases("ldnotify", "ld_notify_admin")
	:SetPermission("LD_Notify_Admin", "admin")
	:Help("Ouvre le panneau admin des notifications LockDown")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		ply:SendLua([[RunConsoleCommand("ld_notify_admin")]])
	end)
:End()

command.new("ld_notify_reload")
	:SetPermission("LD_Notify_Admin", "admin")
	:Help("Recharge la config notifications depuis le disque")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_notify_reload"]
		if fn then
			fn(ply)
		elseif IsValid(ply) then
			ply:ChatPrint("[ld_notify] reload indisponible")
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a recharge les notifications.", { A = ply })
		end
	end)
:End()

