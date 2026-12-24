-- oink.industries
-- lua source: addons/ld_armurerie/lua/sam/modules/sh_ld_armurerie.lua
-- SAM · ld_armurerie (editeur / reload config)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

local PRIV = (LDArmory and LDArmory.PRIV) or "ld_armurerie_edit"

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists(PRIV)) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add(PRIV, "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_armurerie_edit") then
	return
end

command.set_category("LockDown")

command.new("ld_armurerie_edit")
	:Aliases("ld_armurerie_editor")
	:SetPermission(PRIV, "superadmin")
	:Help("Ouvre l'editeur d'armureries LockDown")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		ply:SendLua([[RunConsoleCommand("ld_armurerie_editor")]])
	end)
:End()

command.new("ld_armurerie_reload")
	:SetPermission(PRIV, "superadmin")
	:Help("Recharge la config armurerie depuis le disque")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_armurerie_reload"]
		if fn then
			fn(ply)
		elseif IsValid(ply) then
			ply:ChatPrint("[ld_armurerie] reload indisponible")
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a recharge la config armurerie.", { A = ply })
		end
	end)
:End()

command.new("ld_armurerie_savepos")
	:Aliases("ld_armurerie_savespawns")
	:SetPermission(PRIV, "superadmin")
	:Help("Sauve les positions des casiers armurerie de la map")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_armurerie_savepos"]
		if fn then
			fn(ply)
		elseif IsValid(ply) then
			ply:ChatPrint("[ld_armurerie] savepos indisponible")
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a sauve les positions armurerie.", { A = ply })
		end
	end)
:End()

