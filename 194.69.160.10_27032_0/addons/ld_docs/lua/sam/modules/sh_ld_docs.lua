-- oink.industries
-- lua source: addons/ld_docs/lua/sam/modules/sh_ld_docs.lua
-- SAM · ld_docs (edition documents / quotes / news)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_Docs_Edit")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_Docs_Edit", "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_docs_reload") then
	return
end

command.set_category("LockDown")

command.new("ld_docs_reload")
	:SetPermission("LD_Docs_Edit", "superadmin")
	:Help("Recharge les documents LockDown depuis SQLite")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_docs_reload"]
		if fn then
			fn(ply)
		elseif IsValid(ply) then
			ply:ChatPrint("[ld_docs] reload indisponible")
		end
		if IsValid(ply) then
			ply:sam_send_message("{A} a recharge ld_docs.", { A = ply })
		end
	end)
:End()

