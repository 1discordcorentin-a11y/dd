-- oink.industries
-- lua source: addons/ld_hub/lua/sam/modules/sh_ld_hub.lua
-- SAM · ld_hub (ouvrir terminal / voir tous les onglets)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_Hub_AllTabs")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_Hub_AllTabs", "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_hub") then
	return
end

command.set_category("LockDown")

command.new("ld_hub")
	:SetPermission("LD_Hub_AllTabs", "superadmin")
	:Help("Ouvre le terminal Hub LockDown (tous onglets si droit AllTabs)")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		ply:SendLua([[RunConsoleCommand("ld_hub")]])
	end)
:End()

